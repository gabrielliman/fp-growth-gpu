#!/usr/bin/env python3
"""Relatórios da etapa 3.2 (escrita), antes × depois, nos conjuntos common,
low e large.

  qualquer  passo 0, saída em qualquer ordem (--out-order any):
            results/pre_write/ -> results/any_order/;
            reports/relatorio_saida_qualquer_ordem.md
  canonica  passos 1 e 2, ordem canônica na GPU e escrita paralela no host:
            results/pre_write/ -> rodadas canônicas atuais (results/,
            results/low_support/, results/large/);
            reports/relatorio_escrita_canonica.md

"Antes" (results/pre_write/) é a rodada canônica de cada conjunto com a
leitura paralela (etapa 3.1) e a escrita anterior à etapa 3.2.

uso: relatorio_escrita.py qualquer|canonica [saida.md]
"""
import os
import sys

import numpy as np
import pandas as pd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gpuutil import ROOT, THRESHOLD_SETS  # noqa: E402
from relatorio_fases import big, geo, num, sp, sup  # noqa: E402

RES = os.path.join(ROOT, "results")
PRE = os.path.join(RES, "pre_write")
LABELS = {"common": "suportes padrão", "low": "suportes reduzidos", "large": "bases grandes"}
BEFORE = {"common": PRE, "low": os.path.join(PRE, "low_support"), "large": os.path.join(PRE, "large")}
AFTER = {
    "qualquer": {k: os.path.join(RES, "any_order", k) for k in LABELS},
    "canonica": {"common": RES, "low": os.path.join(RES, "low_support"), "large": os.path.join(RES, "large")},
}
OUT = {"qualquer": "relatorio_saida_qualquer_ordem.md", "canonica": "relatorio_escrita_canonica.md"}
NAMES = {"seq": "Sequencial", "cpu_omp": "OpenMP", "gpu_static": "GPU estática", "gpu_dynamic": "GPU dinâmica",
         "gpu_apriori": "Apriori GPU", "gpu_eclat": "Eclat GPU", "cpu_borgelt": "Borgelt"}
IMPLS = {"qualquer": ["seq", "cpu_omp", "gpu_static", "gpu_dynamic"],
         "canonica": ["seq", "cpu_omp", "gpu_apriori", "gpu_eclat", "gpu_static", "gpu_dynamic"]}


def medians(path):
    r = pd.read_csv(path)
    r = r[r.valido == 1]
    return r.groupby(["impl", "dataset", "minsup", "etapa"]).tempo_ms.median().unstack("etapa")


def intro(mode, w):
    if mode == "qualquer":
        w("# Saída em qualquer ordem (`--out-order any`)\n")
        w("Etapa 3.2, passo 0, de `docs/plano_proximos_passos.md`. Com `--out-order any`, as nossas implementações "
          "escrevem as linhas `i1 i2 … (suporte)` na ordem em que a mineração as produz e com os itens na ordem da "
          "busca, sem ordenar, como o Borgelt. Na GPU, a GPU formata as linhas (subetapa "
          "`transferencia_d2h_formatacao`), copia só o texto e o host faz um `fwrite` (etapa `escrita`). A saída "
          "canônica continua o padrão e a regra de corretude.\n")
        w("**Validação.** O benchmark compara o resumo do arquivo (`fpg_canon --summary`: contagem, soma dos "
          "suportes e hash independente da ordem), calculado depois do tempo medido, com o do sequencial no mesmo "
          "modo; todas as execuções abaixo são válidas. Fora do benchmark, `fpg_canon` converte a saída para a "
          "forma canônica, igual byte a byte à do sequencial, e a suíte de testes (seção 9) confere o mesmo nas "
          "bases à mão e aleatórias, com estouros de arena e raízes emitidas no host.\n")
        after = "`results/any_order/<conjunto>/`"
    else:
        w("# Escrita canônica: ordem na GPU e formatação paralela no host\n")
        w("Etapa 3.2, passos 1 e 2, de `docs/plano_proximos_passos.md`. **GPU:** cada passada de escrita formata as "
          "linhas canônicas na GPU (subetapa `transferencia_d2h_formatacao`); no fim, a GPU ordena todas as linhas "
          "pela ordem de bytes (radix sort por rodadas de 16 bytes, só nas linhas que ainda empatam; subetapa "
          "`transferencia_d2h_ordenacao`) e copia o texto pronto, que o host só grava (etapa `escrita`). Antes, a "
          "GPU só deixava a saída quase em ordem (chave de 16 bytes) e o host formatava e ordenava. **Host** "
          "(sequencial, OpenMP, Apriori e Eclat): formatação e ordenação em 24 threads (faixas ordenadas e "
          "fundidas duas a duas).\n")
        w("**Validação.** A saída continua idêntica, byte a byte, à do sequencial: o benchmark compara o sha256 "
          "do arquivo; todas as execuções abaixo são válidas.\n")
        after = "rodadas canônicas atuais (`results/`, `results/low_support/`, `results/large/`)"
    w(f"**Antes e depois.** Antes: rodada canônica do mesmo conjunto, já com a leitura paralela (etapa 3.1), "
      f"guardada em `results/pre_write/`. Depois: {after}. Mediana de 5 execuções na RTX 4090 do slot x16. O "
      "Borgelt não muda e serve de controle da deriva entre as rodadas. Gerado por "
      f"`scripts/relatorio_escrita.py {mode}`.\n")


def main(mode, out_path):
    L = []
    w = L.append
    intro(mode, w)
    impls = IMPLS[mode]
    data = {}
    for key, label in LABELS.items():
        after = os.path.join(AFTER[mode][key], "raw.csv")
        if not os.path.exists(after):
            continue
        A = medians(os.path.join(BEFORE[key], "raw.csv"))
        B = medians(after)
        runs = pd.read_csv(os.path.join(AFTER[mode][key], "runs.csv"))
        items = runs[runs.valido == 1].groupby(["dataset", "minsup"]).itemsets.max()
        configs = [(d, s) for d, v in THRESHOLD_SETS[key].items() for s in sorted(v, reverse=True)]
        data[key] = (label, A, B, items, configs)

    def M(T, i, d, s, st):
        return float(T.loc[(i, d, s)].get(st, np.nan)) if (i, d, s) in T.index else np.nan

    def out_cost(T, i, d, s):
        # Custo da saída: escrita e, na GPU, a transferência D2H (onde ficam a
        # formatação e a ordenação na GPU).
        return M(T, i, d, s, "escrita") + np.nan_to_num(M(T, i, d, s, "transferencia_d2h"))

    w("## 1. Custo da saída (escrita + D2H), antes → depois\n")
    w("Escrita mais, na GPU, a transferência D2H, onde ficam a formatação e a ordenação na GPU. Cada célula: média "
      "geométrica da razão antes/depois e soma das medianas das configurações do conjunto.\n")
    w("| Conjunto | " + " | ".join(NAMES[i] for i in impls) + " |")
    w("| --- | " + " | ".join("---:" for _ in impls) + " |")
    for key, (label, A, B, items, configs) in data.items():
        cells = []
        for i in impls:
            pairs = [(out_cost(A, i, d, s), out_cost(B, i, d, s)) for d, s in configs]
            pairs = [(a, b) for a, b in pairs if not np.isnan(a) and not np.isnan(b)]
            if not pairs:
                cells.append("—")
                continue
            cells.append(f"{sp(geo([a / b for a, b in pairs]))} ({num(sum(a for a, _ in pairs) / 1000, 2)} → "
                         f"{num(sum(b for _, b in pairs) / 1000, 2)} s)")
        w(f"| {label} | " + " | ".join(cells) + " |")
    w("")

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
    w("Configurações com mais itemsets do conjunto reduzido. Na saída canônica, a subetapa "
      "`transferencia_d2h_ordenacao` inclui a cópia do texto ordenado para o host (\"ordenação + cópia\"); "
      "\"resto do D2H\" = `transferencia_d2h` − formatação − ordenação + cópia (na saída em qualquer ordem, é a "
      "cópia do texto).\n")
    if "low" in data:
        label, A, B, items, configs = data["low"]
        top = sorted(configs, key=lambda c: -items.get(c, 0))[:8]
        w("| Dataset | minsup | Itemsets | Mineração | Formatação na GPU | Ordenação + cópia | Resto do D2H | "
          "Escrita (`fwrite`) | Total | D2H + escrita antes |")
        w("| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |")
        for d, s in top:
            g = lambda st: M(B, "gpu_dynamic", d, s, st)  # noqa: E731
            fmt, d2h, srt = g("transferencia_d2h_formatacao"), g("transferencia_d2h"), g("transferencia_d2h_ordenacao")
            copy = d2h - fmt - np.nan_to_num(srt)
            w(f"| {d} | {sup(s)} | {big(items.get((d, s), np.nan))} | {num(g('mineracao'))} | {num(fmt)} | "
              f"{num(srt) if not np.isnan(srt) else '—'} | {num(copy)} | {num(g('escrita'))} | {num(g('total'))} | "
              f"{num(out_cost(A, 'gpu_dynamic', d, s))} |")
        w("")
    w("A formatação e a ordenação na GPU são pequenas. O que sobra é copiar o texto para memória paginável (sem "
      "*pinned*: ~8 GB/s quando o buffer usa páginas enormes, ≥ 32 MB, e 2–3 GB/s abaixo disso, por causa das "
      "faltas de página na primeira escrita) e gravá-lo no cache de páginas. Os dois são o alvo da etapa 3.3 "
      "(memória *pinned*).\n")

    w("## 4. Leituras\n")
    for key, (label, A, B, items, configs) in data.items():
        lo = losses.get(key, [])
        w(f"- **{label.capitalize()}:** a GPU dinâmica perde do Borgelt ponta a ponta em {len(lo)} configurações"
          + (": " + ", ".join(f"{d} {sup(s)} ({num(M(B, 'gpu_dynamic', d, s, 'total'))} contra "
                              f"{num(M(B, 'cpu_borgelt', d, s, 'total'))} ms)" for d, s in lo) if lo else "") + ".")
    w("- Nas configurações em que o Borgelt leva poucos ms, o que pesa na GPU são custos fixos (leitura, alocação, "
      "lançamentos), não a saída.")
    if mode == "canonica":
        w("- Nas configurações grandes em que a GPU perde na saída canônica, a diferença é a própria ordenação "
          "canônica, que o Borgelt não faz (ele escreve na ordem da busca): compare com "
          "`reports/relatorio_saida_qualquer_ordem.md`, em que a GPU não perde nelas.")
        w("- Nas saídas pequenas, a ordenação na GPU tem um custo fixo de 0,2–0,8 ms (várias rodadas de kernels e "
          "alocações), e a escrita no host em várias threads custa 0,1–0,5 ms a mais (criação das threads): somam "
          "pouco, mas aparecem como \"pior\" nas comparações por configuração "
          "(`results/comparacao_escrita/`).\n")
    else:
        w("- A escrita das implementações de CPU também fica mais rápida sem ordenar (seção 1), mas a mineração "
          "delas domina o total.\n")

    with open(out_path, "w") as f:
        f.write("\n".join(L) + "\n")
    print("gravado", out_path)


if __name__ == "__main__":
    if len(sys.argv) < 2 or sys.argv[1] not in OUT:
        print(__doc__, file=sys.stderr)
        sys.exit(1)
    mode = sys.argv[1]
    main(mode, sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, "reports", OUT[mode]))
