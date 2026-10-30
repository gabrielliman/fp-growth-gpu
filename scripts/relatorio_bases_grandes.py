#!/usr/bin/env python3
"""Relatório das bases grandes (etapa 2.2): results/large/ ->
reports/relatorio_fases_bases_grandes.md e results/large/fig_escala_kosarak.png.

Compara as sete implementações nas bases grandes (webdocs, T10I4D10M,
T40I10D1M e kosarak replicado) e mostra como o speedup de cada etapa da GPU
sobre o sequencial muda com o tamanho da base (kosarak ×1, ×2, ×4 e ×8).

uso: relatorio_bases_grandes.py [saida.md]
"""
import os
import subprocess
import sys

import numpy as np
import pandas as pd

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gpuutil import ROOT, THRESHOLD_SETS  # noqa: E402
from plotstyle import COLORS, LABELS, SERIES, setup  # noqa: E402
from relatorio_fases import big, geo, num, sp, sup  # noqa: E402

DIR = os.path.join(ROOT, "results", "large")
IMPLS = ["seq", "cpu_borgelt", "cpu_omp", "gpu_apriori", "gpu_eclat", "gpu_static", "gpu_dynamic"]
CORE = ["contagem", "preprocessamento", "construcao", "mineracao"]
REPL = ["kosarak", "kosarak_x2", "kosarak_x4", "kosarak_x8"]
KIND = {"webdocs": "real, transações longas", "T10I4D10M": "sintética, esparsa", "T40I10D1M": "sintética, densa",
        "kosarak": "real, esparsa", "kosarak_x2": "kosarak ×2", "kosarak_x4": "kosarak ×4",
        "kosarak_x8": "kosarak ×8"}
# Etapas do pipeline na figura de escalabilidade (GPU dinâmica sobre o sequencial).
SCALE_STAGES = [("leitura", "leitura"), ("contagem", "contagem"), ("preprocessamento", "pré-processamento"),
                ("construcao", "construção"), ("mineracao", "mineração"), ("escrita", "escrita"),
                ("nucleo", "núcleo"), ("total", "total")]
# Uma cor por etapa; núcleo e total tracejados (núcleo na cor da GPU dinâmica).
SCALE_COLORS = {"leitura": SERIES[0], "contagem": SERIES[7], "preprocessamento": SERIES[2], "construcao": SERIES[3],
                "mineracao": SERIES[4], "escrita": SERIES[5], "nucleo": COLORS["gpu_dynamic"], "total": "#0b0b0b"}


def stats(d):
    """transações, itens distintos, tamanho médio (fpg_seq --stats)."""
    out = subprocess.run([os.path.join(ROOT, "build", "fpg_seq"), os.path.join(ROOT, "data", d + ".dat"), "--stats"],
                         capture_output=True, text=True).stdout.strip().splitlines()[-1].split(",")
    size = os.path.getsize(os.path.join(ROOT, "data", d + ".dat"))
    return int(out[1]), int(out[2]), float(out[3]), size


def main(out_path):
    raw = pd.read_csv(os.path.join(DIR, "raw.csv"))
    runs = pd.read_csv(os.path.join(DIR, "runs.csv"))
    ok = raw[raw.valido == 1]
    med = ok.groupby(["impl", "dataset", "minsup", "etapa"]).tempo_ms.median().unstack("etapa")
    configs = [(d, s) for d, v in THRESHOLD_SETS["large"].items() for s in sorted(v, reverse=True)]
    items = runs[runs.valido == 1].groupby(["dataset", "minsup"]).itemsets.max()
    meta = runs[(runs.impl == "gpu_dynamic") & (runs.valido == 1)].groupby(["dataset", "minsup"]).median(
        numeric_only=True)

    def M(i, d, s, st):
        if (i, d, s) not in med.index:
            return np.nan
        row = med.loc[(i, d, s)]
        if st == "nucleo":
            # Borgelt, Apriori e Eclat não separam construção e mineração; o núcleo
            # deles é tudo menos leitura e escrita (como no relatório por fase).
            if i in ("cpu_borgelt",):
                return np.nansum([row.get("preprocessamento", np.nan), row.get("mineracao_escrita", np.nan)])
            return np.nansum([row.get(c, np.nan) for c in CORE])
        return float(row.get(st, np.nan))

    L = []
    w = L.append
    w("# Bases grandes: como o ganho da GPU escala com o tamanho da base\n")
    w("Etapa 2.2 de `docs/plano_proximos_passos.md`. Gerado por `scripts/relatorio_bases_grandes.py` a partir de "
      "`results/large/` (`FPG_SET=large`); mediana de 5 execuções na RTX 4090 do slot x16. Todas as execuções têm "
      "saída idêntica à do sequencial (Borgelt: mesma contagem; ver o relatório por fase). Apriori e Eclat em GPU "
      "com limite de 300 s; as demais com 600 s. Versão da etapa 3 (leitura paralela direto para a GPU, texto da "
      "saída gerado na GPU): as CPUs e as baselines vêm da rodada consolidada da etapa 3; a GPU estática e a "
      "dinâmica, da rodada do TODO 2.13 (etapas 4.1–4.3 mais falha antecipada na construção condicional, "
      "pré-construção também nas árvores dos estouros, passada única abortável e estouros em lote; ver NOTES.md). As medidas "
      "anteriores da GPU estão em `results/pre_lote2/large/`, `results/pre_lote/large/` e `results/pre_213/large/` (e, antes da etapa 4, em `results/pre_e4/large/`).\n")

    w("## 1. Bases\n")
    w("| Base | Tipo | Transações | Itens distintos | Tamanho médio | Arquivo |")
    w("| --- | --- | ---: | ---: | ---: | ---: |")
    for d in THRESHOLD_SETS["large"]:
        n, it, avg, size = stats(d)
        w(f"| {d} | {KIND[d]} | {big(n)} | {big(it)} | {num(avg)} | {num(size / 2**20, 0)} MB |")
    w("\nwebdocs vem do repositório FIMI; T10I4D10M e T40I10D1M do gerador IBM Quest (`scripts/build_ibmgen.sh`, "
      "semente fixa); kosarak ×k é o kosarak repetido k vezes (`scripts/replicate.py`). As réplicas usam os mesmos "
      "suportes relativos, então têm os mesmos itemsets (suportes ×k, conferido com `scripts/check_replicated.py`) "
      "e **a mesma FP-tree**, só com contadores ×k: a mineração faz o mesmo trabalho em todas as réplicas, e o que "
      "cresce com k é a leitura, a contagem, o pré-processamento e a construção.\n")

    w("## 2. Tempo total (leitura → escrita), ms\n")
    w("| Base | minsup | Itemsets | " + " | ".join(LABELS[i] for i in IMPLS) + " | GPU dinâmica vs. seq. |")
    w("| --- | --- | ---: | " + " | ".join("---:" for _ in IMPLS) + " | ---: |")
    for d, s in configs:
        v = {i: M(i, d, s, "total") for i in IMPLS}
        w(f"| {d} | {sup(s)} | {big(items.get((d, s), np.nan))} | " + " | ".join(num(v[i]) for i in IMPLS)
          + f" | {sp(v['seq'] / v['gpu_dynamic'])} |")
    w("")

    w("## 3. Núcleo (contagem → mineração), ms\n")
    w("Borgelt: pré-processamento + mineração com escrita (ele não separa as duas). Apriori e Eclat: contagem, "
      "pré-processamento e mineração.\n")
    core_impls = [i for i in IMPLS if i != "cpu_borgelt"]
    w("| Base | minsup | " + " | ".join(LABELS[i] for i in core_impls)
      + " | GPU vs. seq. | GPU vs. OpenMP | GPU vs. Apriori GPU |")
    w("| --- | --- | " + " | ".join("---:" for _ in core_impls) + " | ---: | ---: | ---: |")
    ratios = {"seq": [], "cpu_omp": [], "gpu_apriori": [], "gpu_eclat": []}
    for d, s in configs:
        v = {i: M(i, d, s, "nucleo") for i in core_impls}
        g = v["gpu_dynamic"]
        for i in ratios:
            ratios[i].append(v[i] / g)
        w(f"| {d} | {sup(s)} | " + " | ".join(num(v[i]) for i in core_impls)
          + f" | {sp(v['seq'] / g)} | {sp(v['cpu_omp'] / g)} | {sp(v['gpu_apriori'] / g)} |")
    w("")
    w("| Speedup do núcleo da GPU dinâmica sobre | mín. | máx. | média geométrica | GPU mais lenta em |")
    w("| --- | ---: | ---: | ---: | ---: |")
    for i, r in ratios.items():
        w(f"| {LABELS[i]} | {sp(min(r))} | {sp(max(r))} | {sp(geo(r))} | {sum(x < 1 for x in r)} de {len(r)} |")
    w("")

    w("## 4. Onde vai o tempo da GPU dinâmica, ms\n")
    st = ["leitura", "transferencia_h2d", "contagem", "preprocessamento", "construcao", "mineracao",
          "transferencia_d2h", "escrita", "total"]
    w("| Base | minsup | " + " | ".join(st) + " | leitura + escrita / total | estouros | tarefas | pico de memória "
      "(MB) |")
    w("| --- | --- | " + " | ".join("---:" for _ in st) + " | ---: | ---: | ---: | ---: |")
    for d, s in configs:
        v = {x: M("gpu_dynamic", d, s, x) for x in st}
        io = (v["leitura"] + v["escrita"]) / v["total"]
        m = meta.loc[(d, s)]
        w(f"| {d} | {sup(s)} | " + " | ".join(num(v[x]) for x in st)
          + f" | {num(100 * io, 0)}% | {int(m.estouros)} | {big(m.tarefas)} | {num(m.mem_gpu_pico_MB, 0)} |")
    w("")

    w("## 5. Escalabilidade com o tamanho: kosarak ×1, ×2, ×4 e ×8\n")
    fig_path = scale_fig(M)
    w(f"![speedup por etapa × tamanho](../{os.path.relpath(fig_path, ROOT)})\n")
    for s in sorted(THRESHOLD_SETS["large"]["kosarak"], reverse=True):
        w(f"**minsup {sup(s)}** ({big(items.get(('kosarak', s), np.nan))} itemsets): tempo da etapa (ms), "
          "sequencial / GPU dinâmica\n")
        w("| Etapa | " + " | ".join(f"×{d.split('_x')[1] if '_x' in d else 1}" for d in REPL)
          + " | crescimento ×1 → ×8 (seq.) | crescimento ×1 → ×8 (GPU) |")
        w("| --- | " + " | ".join("---:" for _ in REPL) + " | ---: | ---: |")
        for key, name in SCALE_STAGES:
            a = [M("seq", d, s, key) for d in REPL]
            b = [M("gpu_dynamic", d, s, key) for d in REPL]
            w(f"| {name} | " + " | ".join(f"{num(x)} / {num(y)}" for x, y in zip(a, b))
              + f" | {sp(a[-1] / a[0])} | {sp(b[-1] / b[0])} |")
        w("")

    with open(out_path, "w") as f:
        f.write("\n".join(L) + "\n")
    print("gravado", out_path)


def scale_fig(M):
    plt = setup()
    sups = sorted(THRESHOLD_SETS["large"]["kosarak"], reverse=True)
    fig, axes = plt.subplots(1, len(sups), figsize=(4.2 * len(sups), 3.9), sharey=True)
    ks = [1, 2, 4, 8]
    for ax, s in zip(axes, sups):
        for key, name in SCALE_STAGES:
            y = [M("seq", d, s, key) / M("gpu_dynamic", d, s, key) for d in REPL]
            style = {"linestyle": "--"} if key in ("nucleo", "total") else {}
            ax.plot(ks, y, marker="o", markersize=4, color=SCALE_COLORS[key], label=name, **style)
        ax.axhline(1, color="#b5b4ad", linewidth=0.8)
        ax.set_xscale("log", base=2)
        ax.set_yscale("log")
        ax.set_xticks(ks, [f"×{k}" for k in ks])
        ax.set_title(f"kosarak, minsup {sup(s)}", loc="left")
        ax.set_xlabel("base replicada k vezes")
    axes[0].set_ylabel("speedup da GPU dinâmica sobre o sequencial")
    axes[-1].legend(fontsize=8, loc="center left", bbox_to_anchor=(1.0, 0.5))
    fig.suptitle("Speedup por etapa conforme a base cresce (mediana de 5)", x=0.01, ha="left", fontsize=11)
    fig.tight_layout()
    path = os.path.join(DIR, "fig_escala_kosarak.png")
    fig.savefig(path, dpi=130, bbox_inches="tight")
    plt.close(fig)
    print("gravado", path)
    return path


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "reports", "relatorio_fases_bases_grandes.md"))
