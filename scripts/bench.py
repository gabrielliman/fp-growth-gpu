#!/usr/bin/env python3
"""Fase 6: benchmarks.

Subcomandos:
Conjunto de thresholds: FPG_SET=common (padrão, results/) ou low
(results/low_support/), definidos em gpuutil.THRESHOLD_SETS.

  main    6.1/6.2/6.3/6.6/6.7  dataset × suporte × {seq, gpu estática, gpu dinâmica};
          1 aquecimento + REPS medidas; grava results/raw.csv e results/runs.csv.
  grain   6.4  dinâmica com vários --grain num suporte por dataset; results/grain.csv.
  blocks  6.5  instrumentação por bloco (estática e dinâmica); results/blocks/*.csv.
  ablacao ablação no código final: a dinâmica com todas as otimizações contra
          variantes com uma delas desligada (VARIANTES), em todas as
          configurações do conjunto; results/.../ablacao.csv.
  escala  escalabilidade da GPU: dinâmica com --blocks 1, 2, 4, ..., 256 (blocos
          persistentes da mineração) no suporte intermediário (MID); grava
          results/.../escala_blocos.csv. REPS_ESCALA medidas (padrão 3).
  memoria memória de pico: RSS do host (/usr/bin/time) de todas as
          implementações e pico da GPU do fpg_gpu, uma execução por
          configuração; results/.../memoria.csv.

Toda execução grava a saída canônica e o hash é comparado com o do sequencial
na mesma configuração; uma execução com saída diferente é marcada como inválida.
Com FPG_OUT_ORDER=any, a saída é escrita em qualquer ordem (--out-order any; o
Borgelt já escreve assim) e a comparação usa o resumo do arquivo, calculado por
fpg_canon --summary depois do tempo medido.
Cada processo roda num cgroup com limite de memória (gpuutil.limited) e sempre
na mesma GPU (a do slot PCIe x16, gpuutil.GPU_BUS); se ela estiver ocupada por
outros usuários, o script espera.
"""
import csv
import hashlib
import os
import subprocess
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gpuutil import CONFIGS, MID, NO_OUTPUT, OUT_ANY, RESULTS_DIR, ROOT, limited, parse_csv, parse_kv, wait_gpu  # noqa: E402

REPS = int(os.environ.get("REPS", "5"))
GRAINS = [0, 16, 64, 256, 1024, 4096, "auto"]
IMPLS = {
    "seq": ["fpg_seq"],
    "cpu_borgelt": ["fpg_borgelt"],       # baseline de CPU: fpgrowth de Borgelt (third_party/borgelt)
    "cpu_omp": ["fpg_omp"],               # baseline de CPU multi-thread (OpenMP, todas as threads)
    "gpu_static": ["fpg_gpu", "--mine=static"],
    "gpu_dynamic": ["fpg_gpu", "--mine=dynamic"],
    "gpu_apriori": ["fpg_apriori_gpu"],   # baseline: Apriori em GPU (estilo GPApriori)
    "gpu_eclat": ["fpg_eclat_gpu"],       # baseline: Eclat em GPU (estilo Frontier Expansion)
    # FP-Growth em GPU de terceiros (scripts/build_gfpg.sh, scripts/build_nusy.sh):
    "gpu_gfpg": ["fpg_gfpg"],             # GFPG-LLMA (Wu et al., 2019), com a correção da corrida no hash
    "gpu_gfpg_orig": ["fpg_gfpg", "--variant", "orig"],  # GFPG-LLMA como os autores publicaram
    "gpu_nusy": ["fpg_nusy"],             # fpgrowth-cuda (nusyislam): híbrido CPU (OpenMP) + GPU
    # FP-Growth em GPU da literatura sem código, reimplementados (src/baselines/literatura.cuh):
    "gpu_jiang": ["fpg_jiang_gpu"],       # PFP-growth (Jiang e Meng, 2017): ElePos por níveis na GPU
    "gpu_arour": ["fpg_arour_gpu"],       # gpuFP-growth+ (Arour e Belkahla, 2014): FP-array, um bloco por lista
}
# Ablação: cada variante desliga uma otimização da versão final (dinâmica,
# grain auto, pré-construção, estouros em lote, passada única, construção por
# radix com escolha automática, contagem por histograma em memória compartilhada).
VARIANTES = {
    "final": ["--mine=dynamic"],
    "estatica": ["--mine=static"],
    "grain_64": ["--mine=dynamic", "--grain", "64"],
    "sem_preconstrucao": ["--mine=dynamic", "--prebuild-min", "0"],
    "estouros_serie": ["--mine=dynamic", "--estouros", "serie"],
    "duas_passadas": ["--mine=dynamic", "--two-pass"],
    "construcao_merge": ["--mine=dynamic", "--build-sort", "merge"],
    "contagem_v1": ["--mine=dynamic", "--count", "v1"],
}
ETAPAS_ABL = ["leitura", "transferencia_h2d", "contagem", "preprocessamento", "construcao", "mineracao",
              "transferencia_d2h", "escrita", "total"]
# Binários que só usam a CPU (não esperam a GPU ficar livre).
CPU_BINS = {"fpg_seq", "fpg_borgelt", "fpg_omp"}
THREADS = [1, 2, 4, 8, 12, 24]
# FPG_IMPLS=seq,gpu_dynamic,... restringe as implementações do "main".
if os.environ.get("FPG_IMPLS"):
    IMPLS = {k: IMPLS[k] for k in os.environ["FPG_IMPLS"].split(",")}
# Tempo máximo por execução (s). Uma execução que passa disso é morta e
# registrada como "timeout"; as repetições restantes da configuração são puladas.
TIMEOUT = int(os.environ.get("FPG_TIMEOUT", "600"))
META = ["pci", "itemsets", "nos", "estouros", "enfileiradas", "tarefas", "desbalanceamento", "mem_construcao_MB",
        "mem_mineracao_MB", "mem_gpu_pico_MB", "blocos"]
TMP = os.path.join(ROOT, "results", "tmp")


def sha(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 22), b""):
            h.update(chunk)
    return h.hexdigest()


def summary_of_file(path):
    """Resumo "itemsets:soma_suportes:hash_saida" de uma saída em qualquer ordem."""
    p = subprocess.run([os.path.join(ROOT, "build", "fpg_canon"), "--summary", path], capture_output=True, text=True)
    if p.returncode != 0:
        return f"fpg_canon: {p.stderr.strip()[-200:]}"
    kv = dict(x.split("=", 1) for x in p.stderr.split() if "=" in x)
    return f"{kv.get('itemsets', '?')}:{kv.get('soma_suportes', '?')}:{kv.get('hash_saida', '?')}"


def run_once(impl_cmd, ds, minsup, extra=(), rss=False):
    """Roda uma vez. Devolve (tempos, kv, wall_s, sha256 da saída, status), com
    status "ok", "timeout" ou "erro". Com NO_OUTPUT, no lugar do sha256 vem o
    resumo da saída, "itemsets:soma_suportes:hash_saida"; com OUT_ANY, o mesmo
    resumo, calculado do arquivo. Com rss=True, o processo roda sob
    /usr/bin/time e kv ganha rss_pico_KB (RSS máximo do host)."""
    os.makedirs(TMP, exist_ok=True)
    out = os.path.join(TMP, "out.txt")
    sink = ["--no-output"] if NO_OUTPUT else ["--out", out]
    if OUT_ANY and not NO_OUTPUT and impl_cmd[0] != "fpg_borgelt":
        sink += ["--out-order", "any"]
    cmd = [os.path.join(ROOT, "build", impl_cmd[0]), os.path.join(ROOT, "data", ds + ".dat"),
           "--minsup", str(minsup)] + sink + impl_cmd[1:] + list(extra)
    if rss:
        cmd = ["/usr/bin/time", "-f", "rss_pico_KB=%M"] + cmd
    env = dict(os.environ)
    if impl_cmd[0] not in CPU_BINS:
        env["CUDA_VISIBLE_DEVICES"] = wait_gpu()
    t0 = time.time()
    # O timeout fica dentro do cgroup, para matar o processo de fato.
    p = subprocess.run(limited(["timeout", "--signal=KILL", str(TIMEOUT)] + cmd), capture_output=True, text=True,
                       env=env)
    wall = time.time() - t0
    if p.returncode != 0:
        if os.path.exists(out):
            os.remove(out)
        status = "timeout" if p.returncode in (124, 137) and wall >= TIMEOUT - 1 else "erro"
        return None, {}, wall, f"rc={p.returncode}: {p.stderr.strip()[-200:]}", status
    kv = parse_kv(p.stderr)
    if rss:
        for line in p.stderr.splitlines():
            if line.startswith("rss_pico_KB="):
                kv["rss_pico_KB"] = line.split("=", 1)[1]
    if NO_OUTPUT:
        digest = f"{kv.get('itemsets', '?')}:{kv.get('soma_suportes', '?')}:{kv.get('hash_saida', '?')}"
    elif OUT_ANY:
        digest = summary_of_file(out)
        os.remove(out)
    else:
        digest = sha(out)
        os.remove(out)
    return parse_csv(p.stdout), kv, wall, digest, "ok"


def same_output(impl, digest, ref):
    """Saída igual à de referência. Sem arquivo de saída, o Borgelt só informa a
    contagem de itemsets; o conteúdo dele é validado nas rodadas com saída."""
    if NO_OUTPUT and impl == "cpu_borgelt":
        return digest.split(":")[0] == ref.split(":")[0]
    return digest == ref


def open_csv(path, header):
    new = not os.path.exists(path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    f = open(path, "a", newline="")
    w = csv.writer(f)
    if new:
        w.writerow(header)
    return f, w


def done_keys(path, ncols):
    if not os.path.exists(path):
        return set()
    with open(path) as f:
        return {tuple(r[:ncols]) for r in csv.reader(f)}


def reference(ds, minsup):
    """(hash da saída de referência, status do sequencial). A referência é o
    sequencial; se ele falhar (tempo ou memória), o OpenMP, cuja saída é
    idêntica à do sequencial (validado byte a byte nas 48 configurações). Hash
    None se os dois falharem."""
    t, kv, wall, digest, status = run_once(["fpg_seq"], ds, minsup)
    if t is not None:
        return digest, "ok"
    print(f"  [referência] sequencial falhou em {ds} {minsup} ({status}): {digest}; tentando o OpenMP", flush=True)
    t, kv, wall, d2, st2 = run_once(["fpg_omp"], ds, minsup)
    if t is None:
        print(f"  [referência] OpenMP também falhou ({st2}): {d2}", flush=True)
        return None, status
    return d2, status


def cmd_main():
    raw_path = os.path.join(RESULTS_DIR, "raw.csv")
    runs_path = os.path.join(RESULTS_DIR, "runs.csv")
    done = done_keys(runs_path, 3)
    fraw, wraw = open_csv(raw_path, ["impl", "dataset", "minsup", "rep", "etapa", "tempo_ms", "valido"])
    fruns, wruns = open_csv(runs_path, ["impl", "dataset", "minsup", "rep", "valido", "wall_s"] + META + ["status"])
    for ds, sups in CONFIGS.items():
        for s in sups:
            ref = None
            seq_status = "ok"
            for impl, icmd in IMPLS.items():
                if (impl, ds, str(s)) in done:
                    continue
                if ref is None:
                    ref, seq_status = reference(ds, s)
                    if ref is None:
                        # Sem referência não há como validar: registra e segue.
                        for i2 in IMPLS:
                            wruns.writerow([i2, ds, s, 0, 0, ""] + ["" for _ in META] + ["sem_referencia"])
                        fruns.flush()
                        break
                if impl == "seq" and seq_status != "ok":
                    # O sequencial já falhou como referência; não repete o mesmo timeout.
                    wruns.writerow([impl, ds, s, 0, 0, ""] + ["" for _ in META] + [seq_status])
                    fruns.flush()
                    print(f"{impl:12s} {ds:11s} {s:<8g} {seq_status.upper()} (na referência)", flush=True)
                    continue
                for rep in range(REPS + 1):  # rep 0 = aquecimento, descartada
                    t, kv, wall, digest, status = run_once(icmd, ds, s)
                    if status == "ok" and not same_output(impl, digest, ref):
                        status = "diferente"
                    valid = int(status == "ok")
                    if rep == 0 and status == "ok":
                        continue
                    for etapa, ms in (t or {}).items():
                        wraw.writerow([impl, ds, s, rep, etapa, ms, valid])
                    wruns.writerow([impl, ds, s, rep, valid, f"{wall:.3f}"] + [kv.get(k, "") for k in META]
                                   + [status])
                    fraw.flush()
                    fruns.flush()
                    tot = (t or {}).get("total", float("nan"))
                    print(f"{impl:12s} {ds:11s} {s:<8g} rep={rep} total={tot:10.1f} ms {status.upper()}"
                          + ("" if status == "ok" else f" {digest}"), flush=True)
                    if status == "timeout":
                        break  # não repete uma configuração que já estourou o tempo


def cmd_grain():
    path = os.path.join(RESULTS_DIR, "grain.csv")
    done = done_keys(path, 3)
    f, w = open_csv(path, ["dataset", "minsup", "grain", "rep", "valido", "mineracao_ms", "total_ms", "enfileiradas",
                           "desbalanceamento"])
    for ds, s in MID.items():
        ref = None
        for g in GRAINS:
            if (ds, str(s), str(g)) in done:
                continue
            if ref is None:
                ref = reference(ds, s)[0]
            for rep in range(REPS + 1):
                t, kv, wall, digest, _ = run_once(["fpg_gpu", "--mine=dynamic"], ds, s, ["--grain", str(g)])
                valid = int(t is not None and digest == ref)
                if rep == 0:
                    continue
                t = t or {}
                w.writerow([ds, s, g, rep, valid, t.get("mineracao", ""), t.get("total", ""),
                            kv.get("enfileiradas", ""), kv.get("desbalanceamento", "")])
                f.flush()
                print(f"grain {ds:11s} {s:<8g} g={str(g):<5s} rep={rep} mine={t.get('mineracao', float('nan')):9.2f} ms "
                      f"{'OK' if valid else 'INVALIDO'}", flush=True)


def cmd_threads():
    """Escalabilidade do fpg_omp com o número de threads, nas configurações MID."""
    path = os.path.join(RESULTS_DIR, "threads.csv")
    done = done_keys(path, 3)
    f, w = open_csv(path, ["dataset", "minsup", "threads", "rep", "valido", "contagem_ms", "preprocessamento_ms",
                           "construcao_ms", "mineracao_ms", "total_ms", "carga_1min"])
    for ds, s in MID.items():
        ref = None
        for th in THREADS:
            if (ds, str(s), str(th)) in done:
                continue
            if ref is None:
                ref = reference(ds, s)[0]
            for rep in range(REPS + 1):
                load = os.getloadavg()[0]
                t, kv, wall, digest, _ = run_once(["fpg_omp"], ds, s, ["--threads", str(th)])
                valid = int(t is not None and digest == ref)
                if rep == 0:
                    continue
                t = t or {}
                w.writerow([ds, s, th, rep, valid] + [t.get(e, "") for e in
                           ("contagem", "preprocessamento", "construcao", "mineracao", "total")] + [f"{load:.2f}"])
                f.flush()
                print(f"threads {ds:11s} {s:<8g} t={th:<3d} rep={rep} mine={t.get('mineracao', float('nan')):9.2f} ms "
                      f"{'OK' if valid else 'INVALIDO'}", flush=True)


def cmd_blocks():
    os.makedirs(os.path.join(RESULTS_DIR, "blocks"), exist_ok=True)
    for ds, s in MID.items():
        ref = reference(ds, s)[0]
        for impl in ["gpu_static", "gpu_dynamic"]:
            path = os.path.join(RESULTS_DIR, "blocks", f"{impl}_{ds}.csv")
            t, kv, wall, digest, _ = run_once(["fpg_gpu", "--mine=" + impl.split("_")[1]], ds, s,
                                              ["--block-stats", path])
            print(f"blocks {impl:12s} {ds:11s} {s:<8g} desbalanceamento={kv.get('desbalanceamento')} "
                  f"{'OK' if digest == ref else 'INVALIDO'}", flush=True)


def cmd_ablacao():
    path = os.path.join(RESULTS_DIR, "ablacao.csv")
    done = done_keys(path, 3)
    f, w = open_csv(path, ["variante", "dataset", "minsup", "rep", "valido", "status"] + ETAPAS_ABL
                    + ["estouros", "itemsets"])
    for ds, sups in CONFIGS.items():
        for s in sups:
            ref = None
            for var, args in VARIANTES.items():
                if (var, ds, str(s)) in done:
                    continue
                if ref is None:
                    ref = reference(ds, s)[0]
                for rep in range(REPS + 1):  # rep 0 = aquecimento, descartada
                    t, kv, wall, digest, status = run_once(["fpg_gpu"] + args, ds, s)
                    if status == "ok" and (ref is None or digest != ref):
                        status = "diferente"
                    if rep == 0 and status == "ok":
                        continue
                    t = t or {}
                    w.writerow([var, ds, s, rep, int(status == "ok"), status] + [t.get(e, "") for e in ETAPAS_ABL]
                               + [kv.get("estouros", ""), kv.get("itemsets", "")])
                    f.flush()
                    print(f"ablacao {var:18s} {ds:11s} {s:<8g} rep={rep} total={t.get('total', float('nan')):10.1f} ms "
                          f"{status.upper()}", flush=True)
                    if status == "timeout":
                        break


def cmd_memoria():
    path = os.path.join(RESULTS_DIR, "memoria.csv")
    done = done_keys(path, 3)
    f, w = open_csv(path, ["impl", "dataset", "minsup", "valido", "status", "rss_pico_MB", "mem_gpu_pico_MB",
                           "itemsets", "total_ms"])
    for ds, sups in CONFIGS.items():
        for s in sups:
            ref = None
            for impl, icmd in IMPLS.items():
                if (impl, ds, str(s)) in done:
                    continue
                if ref is None:
                    ref = reference(ds, s)[0]
                t, kv, wall, digest, status = run_once(icmd, ds, s, rss=True)
                if status == "ok" and (ref is None or not same_output(impl, digest, ref)):
                    status = "diferente"
                rss = kv.get("rss_pico_KB", "")
                rss_mb = f"{int(rss) / 1024:.1f}" if rss else ""
                w.writerow([impl, ds, s, int(status == "ok"), status, rss_mb, kv.get("mem_gpu_pico_MB", ""),
                            kv.get("itemsets", ""), (t or {}).get("total", "")])
                f.flush()
                print(f"memoria {impl:12s} {ds:11s} {s:<8g} rss={rss_mb} MB gpu={kv.get('mem_gpu_pico_MB', '')} MB "
                      f"{status.upper()}", flush=True)


BLOCOS = [1, 2, 4, 8, 16, 32, 64, 128, 256]


def cmd_escala():
    """Mineração dinâmica limitada a N blocos persistentes (--blocks N). Até 128
    blocos há no máximo um por SM; 256 é a ocupação máxima (2 por SM)."""
    reps = int(os.environ.get("REPS_ESCALA", "3"))
    path = os.path.join(RESULTS_DIR, "escala_blocos.csv")
    done = done_keys(path, 3)
    sub = ["mineracao_preparacao", "mineracao_preconstrucao", "mineracao_passada_unica",
           "mineracao_passada_retentativa", "mineracao_passada1", "mineracao_passada2"]
    f, w = open_csv(path, ["dataset", "minsup", "blocos", "rep", "valido", "status", "mineracao_ms", "total_ms",
                           "blocos_usados", "tarefas", "enfileiradas"] + [s + "_ms" for s in sub])
    for ds, s in MID.items():
        ref = None
        for nb in BLOCOS:
            if (ds, str(s), str(nb)) in done:
                continue
            if ref is None:
                ref = reference(ds, s)[0]
            for rep in range(reps + 1):  # rep 0 = aquecimento, descartada
                t, kv, wall, digest, status = run_once(["fpg_gpu", "--mine=dynamic"], ds, s, ["--blocks", str(nb)])
                if status == "ok" and digest != ref:
                    status = "diferente"
                if rep == 0 and status == "ok":
                    continue
                t = t or {}
                w.writerow([ds, s, nb, rep, int(status == "ok"), status, t.get("mineracao", ""), t.get("total", ""),
                            kv.get("blocos", ""), kv.get("tarefas", ""), kv.get("enfileiradas", "")]
                           + [t.get(s, "") for s in sub])
                f.flush()
                print(f"escala {ds:11s} {s:<8g} blocos={nb:<4d} rep={rep} mine={t.get('mineracao', float('nan')):10.1f} ms "
                      f"{status.upper()}", flush=True)
                if status == "timeout":
                    break


# Estudo de ocupação: variantes compiladas por scripts/build_ocupacao.sh em
# build-ocup/<variante>/ (threads por bloco, mínimo de blocos por SM pedido ao
# compilador) e memória compartilhada da mineração (--smem-kb). Com 256 threads o
# kernel usa ~120 registradores, e só cabem 2 blocos por SM.
OCUPACAO = [  # (nome, variante de build, --smem-kb)
    ("t512_s40", "t512", 40),
    ("t256_s40", "t256", 40),      # padrão anterior (resultados do artigo)
    ("t256_s22", "t256", 22),      # padrão atual
    ("t256_s32", "t256", 32),
    ("t256_s16", "t256", 16),
    ("t256_s8", "t256", 8),
    ("t256_s4", "t256", 4),
    ("t256m3_s30", "t256m3", 30),
    ("t256m4_s22", "t256m4", 22),
    ("t128_s22", "t128", 22),
    ("t128m8_s10", "t128m8", 10),
]


def cmd_ocupacao():
    """Mineração dinâmica com as variantes de OCUPACAO no suporte intermediário
    (MID); grava results/.../ocupacao.csv. REPS_OCUPACAO medidas (padrão 3)."""
    reps = int(os.environ.get("REPS_OCUPACAO", "3"))
    path = os.path.join(RESULTS_DIR, "ocupacao.csv")
    done = done_keys(path, 3)
    sub = ["mineracao_preparacao", "mineracao_preconstrucao", "mineracao_passada_unica",
           "mineracao_passada_retentativa"]
    f, w = open_csv(path, ["dataset", "minsup", "variante", "rep", "valido", "status", "mineracao_ms", "total_ms",
                           "blocos", "estouros", "lotes_estouro", "tarefas", "enfileiradas"]
                    + [s + "_ms" for s in sub])
    for ds, s in MID.items():
        ref = None
        for nome, build, smem in OCUPACAO:
            if (ds, str(s), nome) in done:
                continue
            if ref is None:
                ref = reference(ds, s)[0]
            binary = os.path.join(ROOT, "build-ocup", build, "fpg_gpu")
            for rep in range(reps + 1):  # rep 0 = aquecimento, descartada
                t, kv, wall, digest, status = run_once([binary, "--mine=dynamic"], ds, s, ["--smem-kb", str(smem)])
                if status == "ok" and digest != ref:
                    status = "diferente"
                if rep == 0 and status == "ok":
                    continue
                t = t or {}
                w.writerow([ds, s, nome, rep, int(status == "ok"), status, t.get("mineracao", ""), t.get("total", ""),
                            kv.get("blocos", ""), kv.get("estouros", ""), kv.get("lotes_estouro", ""),
                            kv.get("tarefas", ""), kv.get("enfileiradas", "")] + [t.get(x, "") for x in sub])
                f.flush()
                print(f"ocupacao {ds:11s} {s:<8g} {nome:11s} rep={rep} blocos={kv.get('blocos', '?'):>4} "
                      f"mine={t.get('mineracao', float('nan')):10.1f} ms {status.upper()}", flush=True)
                if status == "timeout":
                    break


if __name__ == "__main__":
    {"main": cmd_main, "grain": cmd_grain, "blocks": cmd_blocks, "threads": cmd_threads, "ablacao": cmd_ablacao,
     "memoria": cmd_memoria, "escala": cmd_escala, "ocupacao": cmd_ocupacao}[sys.argv[1] if len(sys.argv) > 1 else "main"]()
