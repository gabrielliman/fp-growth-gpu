#!/usr/bin/env python3
"""Relatório da saída em qualquer ordem (etapa 3.2, passo 0):
results/any_order/ -> reports/relatorio_saida_qualquer_ordem.md.

"Antes" é a rodada canônica de cada conjunto com a mesma leitura paralela
(results/raw.csv, results/low_support/raw.csv, results/large/raw.csv);
"depois" é a rodada com FPG_OUT_ORDER=any em results/any_order/<conjunto>/.

uso: relatorio_qualquer_ordem.py [saida.md]
"""
import os
import sys

import numpy as np
import pandas as pd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gpuutil import ROOT, THRESHOLD_SETS  # noqa: E402
from relatorio_fases import big, geo, num, sp, sup  # noqa: E402

ANY = os.path.join(ROOT, "results", "any_order")
SETS = [("common", "suportes padrão", os.path.join(ROOT, "results")),
        ("low", "suportes reduzidos", os.path.join(ROOT, "results", "low_support")),
        ("large", "bases grandes", os.path.join(ROOT, "results", "large"))]
IMPLS = ["seq", "cpu_omp", "gpu_static", "gpu_dynamic"]
NAMES = {"seq": "Sequencial", "cpu_omp": "OpenMP", "gpu_static": "GPU estática", "gpu_dynamic": "GPU dinâmica",
         "cpu_borgelt": "Borgelt"}


def medians(path):
    r = pd.read_csv(path)
    r = r[r.valido == 1]
    return r.groupby(["impl", "dataset", "minsup", "etapa"]).tempo_ms.median().unstack("etapa")


def main(out_path):
    L = []
    w = L.append
    w("# Saída em qualquer ordem (`--out-order any`)\n")
    w("Etapa 3.2, passo 0, de `docs/plano_proximos_passos.md`. Com `--out-order any`, as nossas implementações "
      "escrevem as linhas `i1 i2 … (suporte)` na ordem em que a mineração as produz e com os itens na ordem da "
      "busca, sem ordenar, como o Borgelt. Na GPU, a chave de ordenação e o radix sort saem do caminho: a GPU "
      "formata as linhas (subetapa `transferencia_d2h_formatacao`), copia só o texto e o host faz um `fwrite` "
      "(etapa `escrita`). A saída canônica continua o padrão e a regra de corretude.\n")
    w("**Validação.** O benchmark compara o resumo do arquivo (`fpg_canon --summary`: contagem, soma dos suportes "
      "e hash independente da ordem), calculado depois do tempo medido, com o do sequencial no mesmo modo; todas "
      "as execuções abaixo são válidas. Fora do benchmark, `fpg_canon` converte a saída para a forma canônica, "
      "igual byte a byte à do sequencial, e a suíte de testes (seção 9) confere o mesmo nas bases à mão e "
      "aleatórias, com estouros de arena e raízes emitidas no host.\n")
    w("**Antes e depois.** Antes: rodada canônica do mesmo conjunto, já com a leitura paralela (etapa 3.1). "
      "Depois: `results/any_order/<conjunto>/`. Mediana de 5 execuções na RTX 4090 do slot x16. O Borgelt não "
      "muda entre os modos e serve de controle da deriva entre as rodadas. Gerado por "
      "`scripts/relatorio_qualquer_ordem.py`; comparação completa por configuração em "
      "`results/comparacao_qualquer_ordem/`.\n")

    data = {}
    for key, label, before_dir in SETS:
        after = os.path.join(ANY, key, "raw.csv")
        if not os.path.exists(after):
            continue
        A = medians(os.path.join(before_dir, "raw.csv"))
        B = medians(after)
        runs = pd.read_csv(os.path.join(ANY, key, "runs.csv"))
        items = runs[runs.valido == 1].groupby(["dataset", "minsup"]).itemsets.max()
        configs = [(d, s) for d, v in THRESHOLD_SETS[key].items() for s in sorted(v, reverse=True)]
        data[key] = (label, A, B, items, configs)

    def M(T, i, d, s, st):
        return float(T.loc[(i, d, s)].get(st, np.nan)) if (i, d, s) in T.index else np.nan

    w("## 1. Etapa `escrita`, antes → depois\n")
    w("Na GPU, a escrita de antes é formatação + ordenação no host (a saída já chegava quase em ordem); a de "
      "depois é só o `fwrite` do texto pronto.\n")
    w("| Conjunto | " + " | ".join(NAMES[i] for i in IMPLS) + " |")
    w("| --- | " + " | ".join("---:" for _ in IMPLS) + " |")
    for key, (label, A, B, items, configs) in data.items():
        cells = []
        for i in IMPLS:
            r = [M(A, i, d, s, "escrita") / M(B, i, d, s, "escrita") for d, s in configs]
            sa = sum(M(A, i, d, s, "escrita") for d, s in configs) / 1000
            sb = sum(M(B, i, d, s, "escrita") for d, s in configs) / 1000
            cells.append(f"{sp(geo(r))} ({num(sa, 2)} → {num(sb, 2)} s)")
        w(f"| {label} | " + " | ".join(cells) + " |")
    w("\nCada célula: média geométrica da razão antes/depois e soma das medianas das configurações do conjunto.\n")

    w("## 2. Tempo total: GPU dinâmica × Borgelt\n")
    losses = {}
    for key, (label, A, B, items, configs) in data.items():
        w(f"### {label.capitalize()}\n")
        w("| Dataset | minsup | Itemsets | GPU antes | GPU depois | GPU: antes/depois | Borgelt | "
          "Borgelt / GPU antes | Borgelt / GPU depois | Sequencial depois / GPU depois |")
        w("| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
        ra, rb = [], []
        for d, s in configs:
            ga, gb = M(A, "gpu_dynamic", d, s, "total"), M(B, "gpu_dynamic", d, s, "total")
            b, q = M(B, "cpu_borgelt", d, s, "total"), M(B, "seq", d, s, "total")
            ra.append(b / ga)
            rb.append(b / gb)
            w(f"| {d} | {sup(s)} | {big(items.get((d, s), np.nan))} | {num(ga)} | {num(gb)} | {sp(ga / gb)} | "
              f"{num(b)} | {sp(b / ga)} | **{sp(b / gb)}** | {sp(q / gb)} |")
        w("")
        losses[key] = [(d, s) for (d, s), x in zip(configs, rb) if x < 1]
        w(f"GPU dinâmica mais lenta que o Borgelt ponta a ponta: **{sum(x < 1 for x in ra)} → "
          f"{sum(x < 1 for x in rb)} de {len(configs)}** configurações; razão Borgelt / GPU (média geométrica) "
          f"{sp(geo(ra))} → **{sp(geo(rb))}**.\n")

    w("## 3. Onde fica o tempo da saída na GPU agora\n")
    w("Configurações com mais itemsets do conjunto reduzido. \"Cópia\" = `transferencia_d2h` − formatação.\n")
    if "low" in data:
        label, A, B, items, configs = data["low"]
        top = sorted(configs, key=lambda c: -items.get(c, 0))[:8]
        w("| Dataset | minsup | Itemsets | Mineração | Formatação na GPU | Cópia D2H | Escrita (`fwrite`) | Total | "
          "D2H + escrita antes |")
        w("| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
        for d, s in top:
            g = lambda st: M(B, "gpu_dynamic", d, s, st)  # noqa: E731
            fmt, d2h = g("transferencia_d2h_formatacao"), g("transferencia_d2h")
            before = M(A, "gpu_dynamic", d, s, "transferencia_d2h") + M(A, "gpu_dynamic", d, s, "escrita")
            w(f"| {d} | {sup(s)} | {big(items.get((d, s), np.nan))} | {num(g('mineracao'))} | {num(fmt)} | "
              f"{num(d2h - fmt)} | {num(g('escrita'))} | {num(g('total'))} | {num(before)} |")
        w("")
    w("A formatação na GPU é pequena (uma thread por itemset). O que sobra é copiar o texto para memória "
      "paginável (sem *pinned*: ~8 GB/s quando o buffer usa páginas enormes, ≥ 32 MB, e 2–3 GB/s abaixo disso, "
      "por causa das faltas de página na primeira escrita) e gravá-lo no cache de páginas. Os dois são o alvo da "
      "etapa 3.3 (memória *pinned*).\n")

    w("## 4. Leituras\n")
    for key, (label, *_rest) in data.items():
        lo = losses.get(key, [])
        w(f"- **{label.capitalize()}:** a GPU dinâmica perde do Borgelt ponta a ponta em {len(lo)} configurações"
          + (": " + ", ".join(f"{d} {sup(s)}" for d, s in lo) if lo else "") + ".")
    w("- Onde a GPU ainda perde, o Borgelt leva poucos ms: pesam custos fixos (leitura, alocação, lançamentos), "
      "não a saída.\n- A escrita das implementações de CPU também fica mais rápida sem ordenar (seção 1), mas a "
      "mineração delas domina o total.\n")

    with open(out_path, "w") as f:
        f.write("\n".join(L) + "\n")
    print("gravado", out_path)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "reports", "relatorio_saida_qualquer_ordem.md"))
