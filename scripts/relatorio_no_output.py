#!/usr/bin/env python3
"""Relatório do modo só-mineração (etapa 2.1): results/no_output/ ->
reports/relatorio_so_mineracao.md.

Compara GPU, sequencial, OpenMP e Borgelt sem o custo de guardar e escrever a
saída, validados pelo resumo da saída (summary.hpp), e mostra quanto a saída
custava nas configurações que também estão no conjunto reduzido.

uso: relatorio_no_output.py [saida.md]
"""
import os
import sys

import numpy as np
import pandas as pd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gpuutil import ROOT, THRESHOLD_SETS  # noqa: E402
from relatorio_fases import big, geo, num, sp, sup  # noqa: E402

DIR = os.path.join(ROOT, "results", "no_output")
LOW = os.path.join(ROOT, "results", "low_support")
IMPLS = ["seq", "cpu_borgelt", "cpu_omp", "gpu_static", "gpu_dynamic"]
NAMES = {"seq": "Sequencial", "cpu_borgelt": "Borgelt", "cpu_omp": "OpenMP", "gpu_static": "GPU estática",
         "gpu_dynamic": "GPU dinâmica"}
CORE = ["contagem", "preprocessamento", "construcao", "mineracao"]


def medians(path):
    r = pd.read_csv(path)
    r = r[r.valido == 1]
    return r.groupby(["impl", "dataset", "minsup", "etapa"]).tempo_ms.median().unstack("etapa")


def main(out_path):
    med = medians(os.path.join(DIR, "raw.csv"))
    runs = pd.read_csv(os.path.join(DIR, "runs.csv"))
    configs = [(d, s) for d, v in THRESHOLD_SETS["no_output"].items() for s in sorted(v, reverse=True)]
    status = runs.groupby(["impl", "dataset", "minsup"]).status.agg(lambda x: ",".join(sorted(set(x))))
    items = runs[runs.valido == 1].groupby(["dataset", "minsup"]).itemsets.max()

    def has(i, d, s):
        return (i, d, s) in med.index

    def M(i, d, s, st):
        return float(med.loc[(i, d, s)].get(st, np.nan)) if has(i, d, s) else np.nan

    def core(i, d, s):
        # O Borgelt constrói a árvore dentro da mineração; o núcleo dele é
        # pré-processamento (com a contagem, feita na leitura) + mineração.
        return sum(np.nan_to_num(M(i, d, s, c)) for c in CORE) if has(i, d, s) else np.nan

    def cell(i, d, s, v):
        return num(v) if not np.isnan(v) else status.get((i, d, s), "—")

    L = []
    w = L.append
    w("# Modo só-mineração (`--no-output`): GPU × CPU sem o custo da saída\n")
    w("Etapa 2.1 de `docs/plano_proximos_passos.md`. Todas as implementações rodam com `--no-output`: os "
      "itemsets não são guardados nem escritos e, na GPU, não são copiados para o host. A corretude é "
      "verificada pelo **resumo da saída** (número de itemsets, soma dos suportes e um hash de 64 bits "
      "independente da ordem, `src/common/summary.hpp`), comparado com o do sequencial; se o sequencial não "
      "termina em 10 min, com o do OpenMP, cuja saída é idêntica. O Borgelt escreve a saída em `/dev/null` "
      "(formata cada itemset como texto, sem custo de disco: o equivalente ao nosso hash por itemset) e é "
      "validado pela contagem (a saída completa dele é validada nas rodadas com saída). Gerado por "
      "`scripts/relatorio_no_output.py` a partir de `results/no_output/`; mediana de 5 execuções na RTX 4090 "
      "do slot x16.\n")
    w("Por que este modo: nas rodadas com saída, a escrita canônica (ordenação de dezenas de milhões de "
      "linhas) decide o tempo total, e o Borgelt, que escreve sem ordenar, vence a GPU ponta a ponta em 13 das "
      "24 configurações do conjunto reduzido. Sem a saída, sobra o que de fato se acelera: contagem, "
      "pré-processamento, construção e mineração.\n")

    w("## 1. Núcleo (contagem → mineração), ms\n")
    w("Para o Borgelt: pré-processamento + mineração (ele conta os itens durante a leitura e constrói a "
      "FP-tree dentro da mineração).\n")
    w("| Dataset | minsup | Itemsets | " + " | ".join(NAMES[i] for i in IMPLS)
      + " | GPU vs. seq. | GPU vs. Borgelt | GPU vs. OpenMP |")
    w("| --- | --- | ---: | " + " | ".join("---:" for _ in IMPLS) + " | ---: | ---: | ---: |")
    ratios = {i: [] for i in ["seq", "cpu_borgelt", "cpu_omp"]}
    for d, s in configs:
        g = core("gpu_dynamic", d, s)
        vals = {i: core(i, d, s) for i in IMPLS}
        rs = {}
        for i in ratios:
            rs[i] = vals[i] / g if not np.isnan(vals[i]) and not np.isnan(g) else np.nan
            if not np.isnan(rs[i]):
                ratios[i].append(rs[i])
        n = items.get((d, s), np.nan)
        w(f"| {d} | {sup(s)} | {big(n) if not np.isnan(n) else '—'} | "
          + " | ".join(cell(i, d, s, vals[i]) for i in IMPLS) + " | "
          + " | ".join(sp(rs[i]) if not np.isnan(rs[i]) else "—" for i in ratios) + " |")
    w("")
    w("| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |")
    w("| --- | ---: | ---: | ---: | ---: |")
    for i, v in ratios.items():
        if v:
            w(f"| {NAMES[i]} | {sp(min(v))} | {sp(max(v))} | {sp(geo(v))} | {sum(x < 1 for x in v)} de {len(v)} |")
    w("")

    w("## 2. Tempo total sem saída (leitura → mineração), ms\n")
    w("| Dataset | minsup | " + " | ".join(NAMES[i] for i in IMPLS) + " | GPU vs. Borgelt | leitura (GPU) |")
    w("| --- | --- | " + " | ".join("---:" for _ in IMPLS) + " | ---: | ---: |")
    for d, s in configs:
        vals = {i: M(i, d, s, "total") for i in IMPLS}
        g, b = vals["gpu_dynamic"], vals["cpu_borgelt"]
        w(f"| {d} | {sup(s)} | " + " | ".join(cell(i, d, s, vals[i]) for i in IMPLS) + " | "
          + (sp(b / g) if not np.isnan(b) and not np.isnan(g) else "—") + " | "
          + num(M("gpu_dynamic", d, s, "leitura")) + " |")
    w("\nNo tempo total sem saída entram a leitura (CPU, uma thread, igual em todas as nossas implementações) e, "
      "na GPU, a cópia H2D; a leitura é a próxima fase a atacar (etapa 3.1).\n")

    if any(i == "cpu_borgelt_contagem" for i in med.index.get_level_values(0)):
        w("## Nota: o Borgelt sem arquivo de saída não enumera os itemsets\n")
        w("Sem arquivo de saída (`fpg_borgelt --count-only`), o Borgelt só conta: com a poda de extensões "
          "perfeitas, k itens presentes em todas as transações de uma base condicional valem 2^k itemsets "
          "somados de uma vez, sem gerar cada um. Por isso esse modo não se compara com o nosso `--no-output`, "
          "que calcula o hash de cada itemset. Fica registrado porque é uma vantagem algorítmica real quando só "
          "a contagem interessa (a GPU poderia fazer o mesmo no modo de contagem):\n")
        w("| Dataset | minsup | Itemsets | Borgelt, só contagem (mineração, ms) | Borgelt em /dev/null (mineração, ms) |")
        w("| --- | --- | ---: | ---: | ---: |")
        for d, s in configs:
            n = items.get((d, s), np.nan)
            w(f"| {d} | {sup(s)} | {big(n) if not np.isnan(n) else '—'} | "
              f"{num(M('cpu_borgelt_contagem', d, s, 'mineracao'))} | {num(M('cpu_borgelt', d, s, 'mineracao'))} |")
        w("")

    low_raw = os.path.join(LOW, "raw.csv")
    if os.path.exists(low_raw):
        lm = medians(low_raw)
        shared = [(d, s) for d, s in configs if ("gpu_dynamic", d, s) in lm.index]
        w("## 3. Quanto a saída custa (configurações também no conjunto reduzido)\n")
        w("\"Com saída\" vem de `results/low_support/` (rodada consolidada anterior, no mesmo dia; entre rodadas há "
          "deriva de 5–15%, então só diferenças grandes contam). Na GPU, "
          "\"mineração com saída\" inclui escrever os itemsets na memória da GPU, compactá-los e ordená-los; "
          "D2H e escrita são as etapas seguintes.\n")
        w("| Dataset | minsup | GPU: mineração sem saída | GPU: mineração com saída | GPU: D2H + escrita | "
          "Seq.: mineração sem saída | Seq.: mineração com saída | Seq.: escrita | Borgelt sem saída | "
          "Borgelt com saída |")
        w("| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
        for d, s in shared:
            def L_(i, st):
                return float(lm.loc[(i, d, s)].get(st, np.nan)) if (i, d, s) in lm.index else np.nan
            w(f"| {d} | {sup(s)} | {num(M('gpu_dynamic', d, s, 'mineracao'))} | {num(L_('gpu_dynamic', 'mineracao'))} | "
              f"{num(L_('gpu_dynamic', 'transferencia_d2h') + L_('gpu_dynamic', 'escrita'))} | "
              f"{num(M('seq', d, s, 'mineracao'))} | {num(L_('seq', 'mineracao'))} | {num(L_('seq', 'escrita'))} | "
              f"{num(M('cpu_borgelt', d, s, 'total'))} | {num(L_('cpu_borgelt', 'total'))} |")
        w("")

    with open(out_path, "w") as f:
        f.write("\n".join(L) + "\n")
    print("gravado", out_path)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "reports", "relatorio_so_mineracao.md"))
