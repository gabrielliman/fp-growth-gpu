#!/usr/bin/env python3
"""Roda a GFPG-LLMA (Wu et al., 2019) com a mesma interface dos nossos binários.

uso: fpg_gfpg <arquivo.dat> --minsup <fração> [--out saida.txt] [--name dataset] [--no-output]
              [--variant fix|orig] [--block N] [--load-factor 1.0|1.3]

Instalado em build/fpg_gfpg por scripts/build_gfpg.sh, ao lado de
build/gfpg/gfpg_lf*. Imprime no stdout as linhas impl,dataset,minsup,etapa,tempo_ms,
a partir dos tempos que o binário mede com relógio de parede (patch
third_party/gfpg/gfpg.patch, linhas "GFPG_T <etapa>_us <µs>"):

  leitura            leitura da base (código de Borgelt, CPU)
  preprocessamento   filtragem, recodificação e ordenação das transações (CPU)
  construcao         construção da FP-tree e conversão para o formato da GPU (CPU)
  mineracao          mineração na GPU, com a alocação e a cópia H2D da árvore
  total              soma das anteriores
  inicializacao_gpu  criação do contexto CUDA (fora do total, como nos nossos binários)

A GFPG não traz os itemsets de volta para a CPU nem os escreve: o total dela
não tem etapa de saída. Depois do tempo medido, a saída é copiada da GPU
(GFPG_DUMP) e posta na forma canônica para a comparação de hash do benchmark.

Variantes: "fix" (padrão) corrige a corrida no contador do hash
(-DGFPG_FIX_RACE); "orig" é o algoritmo dos autores, que perde contagens.
Bloco e fator de carga por base seguem o README dos autores.

Os buffers de saída da GPU começam no tamanho original (200 MB + 100 MB); se
estouram (GFPG_OVERFLOW), a execução é repetida com o tamanho exato, e só a
segunda é medida (retentativas=1 no stderr).
"""
import math
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
# README dos autores: bloco do kernel_fpg_iter_gtree e fator de carga do hash por base.
PARAMS = {"accidents": (512, "1.3"), "retail": (32, "1.0"), "kosarak": (1024, "1.0"), "webdocs": (512, "1.0")}
DEFAULT_PARAMS = (512, "1.0")
STAGES = ["leitura", "preprocessamento", "construcao", "mineracao"]


def n_transactions(path):
    with open(path, "rb") as f:
        data = f.read()
    n = data.count(b"\n")
    if data and not data.endswith(b"\n") and data[data.rfind(b"\n") + 1:].strip():
        n += 1
    return n


def params_for(name):
    base = name.split("_x")[0]  # kosarak_x2, kosarak_x4, ... usam os parâmetros do kosarak
    return PARAMS.get(base, DEFAULT_PARAMS)


def run(binary, abs_sup, path, env):
    # -x: sem a poda por extensões perfeitas. Com ela, o código de Borgelt tira
    # da árvore os itens presentes em todas as transações e os reporta pela CPU;
    # a GPU da GFPG nunca os vê e perde todos os conjuntos que os contêm
    # (mushroom 0,1: 287 215 de 574 431).
    p = subprocess.run([binary, "-x", f"-s-{abs_sup}", path], capture_output=True, text=True, env=env)
    return p


def main():
    args = sys.argv[1:]
    if not args:
        print(__doc__, file=sys.stderr)
        return 1
    path = args[0]
    no_output = "--no-output" in args
    rest = [a for a in args[1:] if a != "--no-output"]
    opt = {rest[i]: rest[i + 1] for i in range(0, len(rest) - 1, 2)}
    minsup = float(opt.get("--minsup", "0.01"))
    name = opt.get("--name", os.path.splitext(os.path.basename(path))[0])
    out = None if no_output else opt.get("--out")
    variant = opt.get("--variant", "fix")
    block, lf = params_for(name)
    block = int(opt.get("--block", block))
    # GFPG_LF (ambiente) troca o fator de carga do README: com 1,3, accidents
    # perde itemsets em silêncio nos suportes reduzidos (0,2: 889 287 de 889 883).
    lf = opt.get("--load-factor", os.environ.get("GFPG_LF", lf))
    impl = "gpu_gfpg" if variant == "fix" else "gpu_gfpg_orig"
    binary = os.path.join(HERE, "gfpg", f"gfpg_lf{lf}" + ("_fix" if variant == "fix" else ""))
    n = n_transactions(path)
    abs_sup = max(1, math.ceil(minsup * n - 1e-9))

    if out:
        dump = out + ".gfpg"
    else:
        tmpdir = os.environ.get("FPG_TMP", os.path.join(os.path.dirname(HERE), "results", "tmp"))
        os.makedirs(tmpdir, exist_ok=True)
        dump = os.path.join(tmpdir, f"gfpg_{os.getpid()}.dump")
    env = dict(os.environ, GFPG_SKIP_CPU="1", GFPG_BLOCK=str(block), GFPG_DUMP=dump, CUDA_MODULE_LOADING="EAGER")
    # Retentativas (só a última execução é medida):
    # - limite de tabelas por nível da BFS (assert com c_max_remap): GFPG_CAP 1 -> 4 -> 16;
    # - estouro dos buffers de saída (GFPG_OVERFLOW): repete com o tamanho exato.
    retries = 0
    caps = [1, 4, 16]
    while True:
        p = run(binary, abs_sup, path, env)
        m = re.search(r"GFPG_OVERFLOW #pat=(\d+) nvec=(\d+)", p.stderr)
        if p.returncode == 3 and m and "GFPG_PAT_MB" not in env:
            npat, nvec = int(m.group(1)), int(m.group(2))
            env["GFPG_PAT_MB"] = str(((1 + npat * nvec) * 8 >> 20) + 2)
            env["GFPG_FREQ_MB"] = str((npat * 4 >> 20) + 2)
        elif p.returncode != 0 and re.search(r"c_max_remap|c_remap_cap", p.stdout + p.stderr) and len(caps) > 1:
            caps.pop(0)
            env["GFPG_CAP"] = str(caps[0])
        else:
            break
        retries += 1
    if p.returncode != 0:
        err = p.stdout + p.stderr
        sys.stderr.write(p.stdout[-2000:] + p.stderr[-2000:])
        for pat_err, motivo in [("c_max_remap", "limite de tabelas por nível da BFS"), ("c_remap_cap", "limite de tabelas por nível da BFS"),
                                ("illegal memory access", "acesso ilegal à memória na GPU"),
                                ("HASH_FULL", "tabela hash cheia"), ("out of memory", "memória da GPU"),
                                ("c_gtree_item_base", "mais de MAX_FI=2200 itens frequentes"),
                                ("GPUTREE_ITEM_BITS", "ids de item acima de GPUTREE_ITEM_BITS (13 bits)"), ("GFPG_OVERFLOW", "buffer de saída")]:
            if pat_err in err:
                sys.stderr.write(f"[gfpg] falha: {motivo} (GFPG_CAP={env.get('GFPG_CAP', 1)})\n")
                break
        if os.path.exists(dump):
            os.remove(dump)
        return p.returncode or 1
    t = {k: int(v) / 1e3 for k, v in re.findall(r"^GFPG_T (\w+)_us (\d+)$", p.stdout, re.M)}
    pat = re.search(r"CUDA #pat = (\d+)", p.stdout)
    if not pat or any(k not in t for k in ("leitura", "preprocessamento", "contexto", "arvore", "mineracao_gpu")):
        print("erro: tempos da GFPG não reconhecidos\n" + p.stdout[-3000:], file=sys.stderr)
        return 1
    times = {"leitura": t["leitura"], "preprocessamento": t["preprocessamento"],
             "construcao": t["arvore"] - t["contexto"], "mineracao": t["mineracao_gpu"]}
    times["total"] = sum(times[s] for s in STAGES)
    times["inicializacao_gpu"] = t["contexto"]

    # Fora do tempo medido: forma canônica (ordem de LC_ALL=C sort).
    env_sort = dict(os.environ, LC_ALL="C")
    kv = {"itemsets": pat.group(1)}
    if out:
        s = subprocess.run(["sort", "-o", out, dump], env=env_sort, capture_output=True, text=True)
        os.remove(dump)
        if s.returncode != 0:
            sys.stderr.write(s.stderr)
            return 1
    else:
        c = subprocess.run([os.path.join(HERE, "fpg_canon"), "--summary", dump], capture_output=True, text=True)
        os.remove(dump)
        if c.returncode != 0:
            sys.stderr.write(c.stderr)
            return 1
        kv.update(dict(x.split("=", 1) for x in c.stderr.split() if "=" in x))
    for stage, ms in times.items():
        print(f"{impl},{name},{minsup:g},{stage},{ms:.4f}")
    extra = " ".join(f"{k}={v}" for k, v in kv.items())
    print(f"[gfpg] {name} minsup={minsup:g} ({abs_sup}) variante={variant} bloco={block} fator={lf} "
          f"retentativas={retries} {extra}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
