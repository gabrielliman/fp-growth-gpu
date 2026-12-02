#!/usr/bin/env python3
"""Relatório da comparação com as implementações de FP-Growth em GPU de terceiros.

uso: relatorio_terceiros.py [saida.md]   (padrão results/comparacao_gpu/relatorio.md)

Lê results/comparacao_gpu/<conjunto>/{raw,runs}.csv (scripts/bench_terceiros.sh)
e o log da rodada (motivo das falhas). Medianas das execuções válidas.

Métricas, cada uma com o recorte que as três implementações têm em comum:
  mineracao        etapa "mineracao" de cada uma (itemsets gerados em memória,
                   sem transferência nem escrita)
  nucleo           contagem + pré-processamento + construção + mineração
                   (GFPG: a contagem está dentro da leitura de Borgelt;
                   fpgrowth-cuda: a contagem está dentro da construção)
  total s/ saída   nosso total - transferencia_d2h - escrita; GFPG: total (não
                   traz nem escreve a saída); fpgrowth-cuda: total - escrita
  total            com a saída escrita (só nós e o fpgrowth-cuda)
"""
import csv
import math
import os
import re
import statistics
import sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BASE = os.environ.get('FPG_COMP_DIR') or os.path.join(ROOT, 'results', 'comparacao_gpu')
SETS = [("common", "suportes da literatura"), ("low", "suportes reduzidos"), ("large", "bases grandes")]
NOSSO = "gpu_dynamic"
OUTROS = [("gpu_gfpg", "GFPG-LLMA"), ("gpu_nusy", "fpgrowth-cuda"), ("gpu_jiang", "PFP-growth"),
          ("gpu_arour", "gpuFP-growth+")]
NOMES = dict([(NOSSO, "nosso")] + OUTROS + [("gpu_gfpg_orig", "GFPG-LLMA original")])


def metricas(impl, st):
    """Métricas de uma execução a partir das etapas (ms)."""
    g = st.get
    if impl == "gpu_gfpg" or impl == "gpu_gfpg_orig":
        nucleo = g("preprocessamento", 0) + g("construcao", 0) + g("mineracao", 0)
        return {"mineracao": g("mineracao"), "nucleo": nucleo, "sem_saida": g("total"), "total": None}
    if impl == "gpu_nusy":
        return {"mineracao": g("mineracao"), "nucleo": g("construcao", 0) + g("mineracao", 0),
                "sem_saida": g("total") - g("escrita", 0), "total": g("total")}
    nucleo = g("contagem", 0) + g("preprocessamento", 0) + g("construcao", 0) + g("mineracao", 0)
    return {"mineracao": g("mineracao"), "nucleo": nucleo,
            "sem_saida": g("total") - g("transferencia_d2h", 0) - g("escrita", 0), "total": g("total")}


def carregar(set_dir):
    etapas = defaultdict(dict)  # (impl, ds, s, rep) -> {etapa: ms}
    with open(os.path.join(set_dir, "raw.csv")) as f:
        for r in csv.DictReader(f):
            if r["valido"] == "1":
                etapas[(r["impl"], r["dataset"], r["minsup"], r["rep"])][r["etapa"]] = float(r["tempo_ms"])
    runs = defaultdict(list)  # (impl, ds, s) -> [linhas]
    ordem = []
    with open(os.path.join(set_dir, "runs.csv")) as f:
        for r in csv.DictReader(f):
            k = (r["impl"], r["dataset"], r["minsup"])
            if (r["dataset"], r["minsup"]) not in ordem:
                ordem.append((r["dataset"], r["minsup"]))
            runs[k].append(r)
    med = {}
    for (impl, ds, s, rep), st in etapas.items():
        med.setdefault((impl, ds, s), []).append(metricas(impl, st))
    out = {}
    for k, lst in med.items():
        out[k] = {m: (statistics.median([x[m] for x in lst]) if lst[0][m] is not None else None) for m in lst[0]}
    return out, runs, ordem


def motivos(log_path):
    """(impl, ds, float(s)) -> motivo da falha, do log do bench.py. O stderr
    que o bench.py imprime depois do status ocupa várias linhas: cada registro
    vai até a próxima linha de status."""
    res = {}
    if not os.path.exists(log_path):
        return res
    cab = re.compile(r"(\S+)\s+(\S+)\s+(\S+)\s+rep=\d+ total=\s*\S+ ms (\w+)(.*)")
    registros = []
    for line in open(log_path, errors="replace"):
        m = cab.match(line)
        if m:
            registros.append(list(m.groups()))
        elif registros:
            registros[-1][4] += "\n" + line
    for impl, ds, s, st, resto in registros:
        if st not in ("ERRO", "TIMEOUT"):
            continue
        f = re.search(r"\[(?:gfpg|nusy)\] falha: ([^\n(]+)", resto)
        if st == "TIMEOUT":
            mot = "tempo esgotado"
        elif f:
            mot = f.group(1).strip()
        elif "GPUTREE_ITEM_BITS" in resto:
            mot = "ids de item acima de GPUTREE_ITEM_BITS (13 bits)"
        elif ("out of memory" in resto or "memória da GPU" in resto or "rc=-9" in resto
              or "rc=137" in resto):
            mot = "memória"
        else:
            mot = st.lower()
        res[(impl, ds, float(s))] = mot
    return res


def fmt(ms):
    if ms is None:
        return "—"
    return f"{ms/1e3:.2f} s" if ms >= 1000 else f"{ms:.1f} ms"


def status(runs, mot, impl, ds, s):
    rs = runs.get((impl, ds, s), [])
    if not rs:
        return "não rodou"
    if any(r["valido"] == "1" for r in rs):
        return "ok"
    st = rs[-1]["status"]
    return mot.get((impl, ds, float(s)), st) if st in ("erro", "timeout") else st


def gmean(xs):
    xs = [x for x in xs if x and x > 0]
    return math.exp(sum(map(math.log, xs)) / len(xs)) if xs else None


def secao(set_name, titulo, linhas):
    d = os.path.join(BASE, set_name)
    if not os.path.exists(os.path.join(d, "runs.csv")):
        return
    med, runs, ordem = carregar(d)
    mot = motivos(os.path.join(BASE, "rodada.log"))
    linhas.append(f"\n## {set_name}: {titulo}\n")
    # status
    linhas.append("| base | suporte | itemsets | " + " | ".join(NOMES[i] for i in [NOSSO] + [o for o, _ in OUTROS]
                  + (["gpu_gfpg_orig"] if set_name == "common" else [])) + " |")
    ncol = 4 + len(OUTROS) + (1 if set_name == "common" else 0)
    linhas.append("|" + "---|" * ncol)
    for ds, s in ordem:
        its = next((r["itemsets"] for r in runs.get((NOSSO, ds, s), []) if r["valido"] == "1"), "?")
        impls = [NOSSO] + [o for o, _ in OUTROS] + (["gpu_gfpg_orig"] if set_name == "common" else [])
        linhas.append(f"| {ds} | {s} | {its} | " + " | ".join(status(runs, mot, i, ds, s) for i in impls) + " |")
    # tempos
    for metrica, nome in [("mineracao", "Mineração"), ("nucleo", "Núcleo (contagem + pré-proc. + construção + mineração)"),
                          ("sem_saida", "Total sem saída"), ("total", "Total com saída escrita")]:
        outros = [(o, n) for o, n in OUTROS if not (metrica == "total" and o == "gpu_gfpg")]
        linhas.append(f"\n### {nome}\n")
        linhas.append("| base | suporte | nosso | " + " | ".join(f"{n} | speedup" for _, n in outros) + " |")
        linhas.append("|" + "---|" * (3 + 2 * len(outros)))
        sp = defaultdict(list)
        for ds, s in ordem:
            a = med.get((NOSSO, ds, s), {}).get(metrica)
            cel = [fmt(a)]
            for o, _ in outros:
                b = med.get((o, ds, s), {}).get(metrica)
                if a and b:
                    sp[o].append(b / a)
                    cel += [fmt(b), f"{b/a:.2f}×"]
                else:
                    cel += [fmt(b) if b else status(runs, mot, o, ds, s), "—"]
            linhas.append(f"| {ds} | {s} | " + " | ".join(cel) + " |")
        gm = " · ".join(f"{n}: {gmean(sp[o]):.2f}× ({len(sp[o])} config.)" for o, n in outros if sp[o])
        if gm:
            linhas.append(f"\nMédia geométrica do speedup (tempo deles / nosso) onde os dois rodam: {gm}.")


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(BASE, "relatorio.md")
    linhas = ["# Comparação com FP-Growth em GPU de terceiros", "",
              "Gerado por `scripts/relatorio_terceiros.py` a partir de `results/comparacao_gpu/` "
              "(`scripts/bench_terceiros.sh`). Mesma GPU (RTX 4090, slot x16), mesma campanha; "
              "medianas das execuções válidas (saída idêntica à do sequencial). Speedup = tempo da outra / tempo "
              "da nossa versão dinâmica.", "",
              "- **GFPG-LLMA** (Wu et al., 2019): contagem, pré-processamento e árvore na CPU (código de Borgelt); "
              "mineração BFS na GPU; os itemsets ficam na GPU (sem transferência nem escrita). Versão com a "
              "correção da corrida no hash (`third_party/gfpg/README.md`); a original não dá saída correta.",
              "- **fpgrowth-cuda** (nusyislam, 2026): árvore e recursão na CPU com OpenMP (24 threads); "
              "contagens na GPU.",
              "- **PFP-growth** (Jiang e Meng, 2017) e **gpuFP-growth+** (Arour e Belkahla, 2014): sem código "
              "público, reimplementados a partir dos artigos (`src/baselines/literatura.cuh`). Contagem, "
              "pré-processamento, FP-tree e FP-array na CPU; mineração na GPU (PFP-growth: candidatos por níveis; "
              "gpuFP-growth+: um bloco por lista de item, projeção em profundidade).",
              "- **cuda-fp-growth** (yhf8377, 2016; desenho de Wang e Yuan 2014): não roda — falha nos próprios "
              "testes unitários e nenhuma configuração cabe nos limites (um bloco; tabela de cabeçalho em memória "
              "compartilhada). Ver `third_party/README_terceiros.md`."]
    for s, t in SETS:
        secao(s, t, linhas)
    with open(out, "w") as f:
        f.write("\n".join(linhas) + "\n")
    print(out)


if __name__ == "__main__":
    main()
