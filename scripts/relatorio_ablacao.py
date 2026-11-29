#!/usr/bin/env python3
"""Relatório da ablação e da memória de pico, nos três conjuntos (common, low,
large): results/{,low_support/,large/}{ablacao,memoria}.csv ->
reports/relatorio_ablacao_memoria.md, results/fig_j_ablacao.png e
results/fig_k_memoria.png.

Ablação (bench.py ablacao): a GPU dinâmica com todas as otimizações ("final")
contra variantes com uma otimização desligada, no código final, todas as
configurações de cada conjunto, mediana de REPS execuções. A razão de cada
variante é variante / final, na etapa que a otimização afeta e no núcleo.

Memória (bench.py memoria): RSS de pico do host (/usr/bin/time) de todas as
implementações e pico de memória da GPU do fpg_gpu (cudaMemGetInfo, reflete o
crescimento do memory pool), uma execução por configuração.

uso: relatorio_ablacao.py [saida.md]
"""
import math
import os
import sys

import numpy as np
import pandas as pd
from matplotlib.ticker import FuncFormatter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gpuutil import ROOT, THRESHOLD_SETS  # noqa: E402
from plotstyle import COLORS, LABELS, SERIES, setup  # noqa: E402


def num(x, nd=None):
    """Número no formato brasileiro, com casas decimais adaptativas."""
    if x is None or (isinstance(x, float) and math.isnan(x)):
        return "—"
    ax = abs(x)
    if nd is None:
        nd = 0 if ax >= 100 else 1 if ax >= 10 else 2 if ax >= 1 else 3 if ax >= 0.01 else 4
    s = f"{x:,.{nd}f}"
    return s.replace(",", "X").replace(".", ",").replace("X", ".")


def sup(s):
    t = f"{s:.6f}".rstrip("0").rstrip(".") if s < 0.001 else f"{s:g}"
    return t.replace(".", ",")


def geo(xs):
    xs = np.array(xs, float)
    return float(np.exp(np.log(xs).mean()))


SETS = [("common", "suportes padrão", os.path.join(ROOT, "results")),
        ("low", "suportes reduzidos", os.path.join(ROOT, "results", "low_support")),
        ("large", "bases grandes", os.path.join(ROOT, "results", "large"))]
CORE = ["contagem", "preprocessamento", "construcao", "mineracao"]
# variante -> (descrição da otimização desligada, etapa afetada)
VARIANTES = {
    "estatica": ("fila dinâmica com blocos persistentes (→ um bloco por item raiz)", "mineracao"),
    "grain_64": ("`grain` automático (→ grain fixo 64, o padrão anterior)", "mineracao"),
    "sem_preconstrucao": ("pré-construção das árvores condicionais gigantes", "mineracao"),
    "estouros_serie": ("estouros de arena em lote (→ um por vez)", "mineracao"),
    "duas_passadas": ("passada única otimista na saída (→ contagem + escrita)", "mineracao"),
    "construcao_merge": ("ordenação da construção por radix híbrido (→ merge sort)", "construcao"),
    "contagem_v1": ("histograma por bloco em memória compartilhada (→ atomicAdd global)", "contagem"),
}
ETAPA_TXT = {"mineracao": "mineração", "construcao": "construção", "contagem": "contagem"}
IMPLS_MEM = ["seq", "cpu_borgelt", "cpu_omp", "gpu_apriori", "gpu_eclat", "gpu_static", "gpu_dynamic"]


def rr(x):
    """Razão com duas casas (as da ablação ficam perto de 1)."""
    return f"{num(x, 2)}×"


def load_ablacao():
    out = []
    for st, _, d in SETS:
        p = os.path.join(d, "ablacao.csv")
        if not os.path.exists(p):
            continue
        a = pd.read_csv(p)
        a["conjunto"] = st
        out.append(a)
    if not out:
        return None
    a = pd.concat(out)
    a["nucleo"] = a[CORE].sum(axis=1)
    return a


def load_memoria():
    out = []
    for st, _, d in SETS:
        p = os.path.join(d, "memoria.csv")
        if os.path.exists(p):
            m = pd.read_csv(p)
            m["conjunto"] = st
            out.append(m)
    return pd.concat(out) if out else None


def razoes(a):
    """DataFrame (conjunto, dataset, minsup, variante) -> razões variante/final por etapa."""
    ok = a[a.valido == 1]
    med = ok.groupby(["conjunto", "dataset", "minsup", "variante"])[CORE + ["nucleo", "total"]].median()
    fin = med.xs("final", level="variante")
    rows = []
    for (st, ds, s, var), r in med.iterrows():
        if var == "final" or (st, ds, s) not in fin.index:
            continue
        f = fin.loc[(st, ds, s)]
        et = VARIANTES[var][1]
        rows.append({"conjunto": st, "dataset": ds, "minsup": s, "variante": var, "etapa_final_ms": f[et],
                     "r_etapa": r[et] / f[et], "r_nucleo": r.nucleo / f.nucleo, "r_total": r.total / f.total,
                     "nucleo_final_ms": f.nucleo})
    return pd.DataFrame(rows)


def fig_ablacao(rz):
    plt = setup()
    vars_ = [v for v in VARIANTES if v in set(rz.variante)]
    sets = [s for s, _, _ in SETS if s in set(rz.conjunto)]
    fig, ax = plt.subplots(figsize=(11, 4.6))
    w = 0.8 / len(sets)
    for k, st in enumerate(sets):
        g = [geo(rz[(rz.conjunto == st) & (rz.variante == v)].r_nucleo) for v in vars_]
        mx = [rz[(rz.conjunto == st) & (rz.variante == v)].r_nucleo.max() for v in vars_]
        x = np.arange(len(vars_)) + (k - (len(sets) - 1) / 2) * w
        ax.bar(x, g, w * 0.92, color=SERIES[k], label=f"{dict((s, t) for s, t, _ in SETS)[st]} (média geom.)")
        ax.scatter(x, mx, marker="_", s=120, color="#0b0b0b", zorder=3,
                   label="pior configuração" if k == 0 else None)
    ax.axhline(1, color="#52514e", linewidth=1)
    ax.set_yscale("log")
    fmt = FuncFormatter(lambda v, _: f"{v:g}×".replace(".", ","))
    ax.yaxis.set_major_formatter(fmt)
    ax.yaxis.set_minor_formatter(fmt)
    ax.set_xticks(np.arange(len(vars_)), [v.replace("_", " ") for v in vars_], rotation=15)
    ax.set_ylabel("núcleo da variante / núcleo da versão final")
    ax.legend(fontsize=8, ncol=2)
    fig.suptitle("(j) Ablação: núcleo com uma otimização desligada, em razão sobre a versão final (log)",
                 x=0.01, ha="left", fontsize=11)
    fig.tight_layout()
    fig.savefig(os.path.join(ROOT, "results", "fig_j_ablacao.png"), dpi=150)
    plt.close(fig)


def fig_memoria(m):
    plt = setup()
    ok = m[(m.valido == 1)]
    sets = [s for s, _, _ in SETS if s in set(ok.conjunto)]
    fig, axes = plt.subplots(1, len(sets), figsize=(4.2 * len(sets), 4.2), squeeze=False)
    for ax, st in zip(axes.flat, sets):
        sub = ok[ok.conjunto == st]
        impls = [i for i in IMPLS_MEM if i in set(sub.impl)]
        for k, i in enumerate(impls):
            v = sub[sub.impl == i].rss_pico_MB.values
            ax.scatter(np.full(len(v), k) + np.linspace(-0.2, 0.2, len(v)), v, s=10, color=COLORS[i], alpha=0.8)
        g = sub[sub.impl == "gpu_dynamic"].mem_gpu_pico_MB.dropna().values
        if len(g):
            k = len(impls)
            ax.scatter(np.full(len(g), k) + np.linspace(-0.2, 0.2, len(g)), g, s=10, color=COLORS["gpu_dynamic"],
                       marker="^", alpha=0.8)
        ax.set_xticks(range(len(impls) + 1), [LABELS[i].split(" (")[0] for i in impls] + ["GPU dinâmica\n(VRAM)"],
                      rotation=45, ha="right", fontsize=8)
        ax.set_yscale("log")
        ax.set_title(dict((s, t) for s, t, _ in SETS)[st], loc="left")
        ax.set_ylabel("memória de pico (MB, log)")
    fig.suptitle("(k) Memória de pico: RSS do host por implementação e memória da GPU do FP-Growth em GPU",
                 x=0.01, ha="left", fontsize=11)
    fig.tight_layout()
    fig.savefig(os.path.join(ROOT, "results", "fig_k_memoria.png"), dpi=150)
    plt.close(fig)


def main(out_path):
    lines = []
    w = lines.append
    w("# Ablação e memória de pico\n")
    w("Gerado por `scripts/relatorio_ablacao.py` a partir de `ablacao.csv` e `memoria.csv` de `results/` "
      "(suportes padrão), `results/low_support/` (reduzidos) e `results/large/` (bases grandes). "
      "Mesma GPU, mesmo binário e mesma rodada para todas as variantes.\n")
    a = load_ablacao()
    if a is not None:
        n_inv = int((a.valido == 0).sum())
        reps = int(a[a.valido == 1].groupby(["conjunto", "dataset", "minsup", "variante"]).size().median())
        w("## 1. Ablação\n")
        w("A versão final é a GPU dinâmica com todas as otimizações (`fpg_gpu --mine=dynamic`, padrões). Cada "
          "variante desliga uma otimização por uma opção de linha de comando; a saída de toda execução é comparada "
          f"byte a byte com a do sequencial ({len(a)} execuções, "
          + ("nenhuma inválida" if n_inv == 0 else f"**{n_inv} inválidas**")
          + f"). Valores: mediana de {reps} execuções, depois de 1 de aquecimento. A razão é "
          "**variante / final** (> 1: a otimização ajuda), na etapa que a otimização afeta e no núcleo "
          "(contagem + pré-processamento + construção + mineração).\n")
        w("| Variante | Otimização desligada |")
        w("| --- | --- |")
        for v, (txt, _) in VARIANTES.items():
            w(f"| `{v}` | {txt} |")
        rz = razoes(a)
        for st, nome, _ in SETS:
            r = rz[rz.conjunto == st]
            if not len(r):
                continue
            n_cfg = r.groupby(["dataset", "minsup"]).ngroups
            w(f"\n### 1.{[s for s, _, _ in SETS].index(st) + 1} {nome.capitalize()} ({n_cfg} configurações)\n")
            w("| Variante | Etapa | Etapa: média geom. | Etapa: pior (configuração) | Núcleo: média geom. | "
              "Núcleo: pior | Total: média geom. | Configurações > 1,05× no núcleo | < 0,95× |")
            w("| --- | --- | ---: | --- | ---: | ---: | ---: | ---: | ---: |")
            for v in VARIANTES:
                x = r[r.variante == v]
                if not len(x):
                    continue
                worst = x.loc[x.r_etapa.idxmax()]
                w(f"| `{v}` | {ETAPA_TXT[VARIANTES[v][1]]} | {rr(geo(x.r_etapa))} | {rr(worst.r_etapa)} "
                  f"({worst.dataset} {sup(worst.minsup)}) | {rr(geo(x.r_nucleo))} | {rr(x.r_nucleo.max())} | "
                  f"{rr(geo(x.r_total))} | {int((x.r_nucleo > 1.05).sum())} | {int((x.r_nucleo < 0.95).sum())} |")
        w("\n### Onde cada otimização mais pesa (3 maiores razões no núcleo, todos os conjuntos)\n")
        w("| Variante | Conjunto | Configuração | Núcleo final (ms) | Razão no núcleo | Razão na etapa |")
        w("| --- | --- | --- | ---: | ---: | ---: |")
        for v in VARIANTES:
            x = rz[rz.variante == v].nlargest(3, "r_nucleo")
            for _, q in x.iterrows():
                w(f"| `{v}` | {q.conjunto} | {q.dataset} {sup(q.minsup)} | {num(q.nucleo_final_ms)} | "
                  f"{rr(q.r_nucleo)} | {rr(q.r_etapa)} |")
        w("\n![ablação](../results/fig_j_ablacao.png)\n")
        fig_ablacao(rz)
    m = load_memoria()
    if m is not None:
        w("## 2. Memória de pico\n")
        n_inv = int(((m.valido == 0) & (m.status != "timeout")).sum())
        w("Uma execução por implementação e configuração, com a saída validada como no benchmark "
          f"({len(m)} execuções, " + ("nenhuma inválida" if n_inv == 0 else f"**{n_inv} inválidas**") + "). "
          "**RSS** é o pico de memória residente do processo no host (`/usr/bin/time`), incluindo a saída "
          "guardada para a escrita; **VRAM** é o pico de memória da GPU do `fpg_gpu` (`cudaMemGetInfo`, reflete o "
          "crescimento do memory pool, não cada alocação). A memória de GPU do Apriori e do Eclat não é medida.\n")
        ok = m[m.valido == 1]
        for st, nome, _ in SETS:
            sub = ok[ok.conjunto == st]
            if not len(sub):
                continue
            w(f"\n### {nome.capitalize()}: RSS de pico do host (MB)\n")
            piv = sub.pivot_table(index=["dataset", "minsup"], columns="impl", values="rss_pico_MB")
            vram = sub[sub.impl == "gpu_dynamic"].set_index(["dataset", "minsup"]).mem_gpu_pico_MB
            impls = [i for i in IMPLS_MEM if i in piv.columns]
            w("| Configuração | " + " | ".join(LABELS[i].split(" (")[0] for i in impls)
              + " | VRAM GPU dinâmica |")
            w("| --- | " + " | ".join("---:" for _ in impls) + " | ---: |")
            order = [(d, s) for d, sups in THRESHOLD_SETS[st].items() for s in sorted(sups, reverse=True)]
            for d, s in order:
                if (d, s) not in piv.index:
                    continue
                cells = [num(piv.loc[(d, s), i], 0) if not np.isnan(piv.loc[(d, s), i]) else "—" for i in impls]
                vr = vram.get((d, s), np.nan)
                w(f"| {d} {sup(s)} | " + " | ".join(cells) + f" | {num(vr, 0) if vr == vr else '—'} |")
            mx = sub.groupby("impl").rss_pico_MB.max()
            w("\nMáximo do conjunto: " + "; ".join(f"{LABELS[i].split(' (')[0]} {num(mx[i], 0)} MB"
                                                   for i in impls if i in mx) + ".\n")
        w("![memória](../results/fig_k_memoria.png)\n")
        fig_memoria(m)
    with open(out_path, "w") as f:
        f.write("\n".join(lines) + "\n")
    print(out_path)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "reports", "relatorio_ablacao_memoria.md"))
