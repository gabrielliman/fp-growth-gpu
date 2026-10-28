#!/usr/bin/env python3
"""Compara duas rodadas de benchmark (raw.csv "antes" e "depois").

uso: compare_runs.py antes.csv depois.csv [--impl gpu_dynamic] [--impl-antes X]
                     [--etapas nucleo,total] [--out comparacao.md]

Para cada configuração (dataset, minsup) e etapa, mostra a mediana antes e
depois, a razão antes/depois e se a diferença passa do ruído. "nucleo" é a
soma das medianas de contagem, pré-processamento, construção e mineração (como
no relatório por fase). Ruído: a diferença só conta como efeito se for maior
que 2x o maior intervalo interquartil das repetições das duas rodadas.

Execuções inválidas (valido=0) são listadas à parte e fazem o script terminar
com código 1: uma mudança com saída errada não segue, qualquer que seja o tempo.
"""
import argparse
import math
import sys

import numpy as np
import pandas as pd

CORE = ["contagem", "preprocessamento", "construcao", "mineracao"]
KEY = ["dataset", "minsup"]


def per_rep(df, impl, stage):
    """Série (dataset, minsup, rep) -> tempo da etapa; 'nucleo' soma as etapas do núcleo."""
    d = df[df.impl == impl]
    stages = CORE if stage == "nucleo" else [stage]
    d = d[d.etapa.isin(stages)]
    return d.groupby(KEY + ["rep"]).tempo_ms.sum()


def summary(df, impl, stage):
    """(dataset, minsup) -> (valor, iqr). O valor é a mediana (soma das medianas no núcleo)."""
    d = df[df.impl == impl]
    if stage == "nucleo":
        med = d[d.etapa.isin(CORE)].groupby(KEY + ["etapa"]).tempo_ms.median().groupby(KEY).sum()
    else:
        med = d[d.etapa == stage].groupby(KEY).tempo_ms.median()
    reps = per_rep(df, impl, stage).groupby(KEY)
    iqr = reps.quantile(0.75) - reps.quantile(0.25)
    return med, iqr


def fmt(x, nd=2):
    if x is None or (isinstance(x, float) and math.isnan(x)):
        return "—"
    return f"{x:,.{nd}f}".replace(",", "X").replace(".", ",").replace("X", ".")


def geo(xs):
    xs = [x for x in xs if x > 0 and not math.isnan(x)]
    return float(np.exp(np.mean(np.log(xs)))) if xs else float("nan")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("antes")
    ap.add_argument("depois")
    ap.add_argument("--impl", default="gpu_dynamic")
    ap.add_argument("--impl-antes", default=None, help="implementação no arquivo 'antes' (padrão: --impl)")
    ap.add_argument("--etapas", default="nucleo,total")
    ap.add_argument("--out", default=None, help="grava a tabela em Markdown neste arquivo")
    a = ap.parse_args()
    impl_b = a.impl_antes or a.impl

    raw_b, raw_a = pd.read_csv(a.antes), pd.read_csv(a.depois)
    lines = [f"Comparação `{a.antes}` ({impl_b}) → `{a.depois}` ({a.impl}). Tempos em ms (mediana); razão = "
             "antes/depois (> 1 = ficou mais rápido); \"efeito\" = diferença maior que 2× o maior IQR das "
             "repetições.\n"]

    bad = []
    for name, raw, impl in (("antes", raw_b, impl_b), ("depois", raw_a, a.impl)):
        inv = raw[(raw.impl == impl) & (raw.valido != 1)][KEY].drop_duplicates()
        bad += [(name, r.dataset, r.minsup) for r in inv.itertuples()]
    ok_b, ok_a = raw_b[raw_b.valido == 1], raw_a[raw_a.valido == 1]

    for stage in a.etapas.split(","):
        mb, ib = summary(ok_b, impl_b, stage)
        ma, ia = summary(ok_a, a.impl, stage)
        keys = sorted(set(mb.index) & set(ma.index))
        if not keys:
            lines.append(f"### {stage}\n\nSem configurações em comum.\n")
            continue
        lines += [f"### {stage}\n", "| Dataset | minsup | Antes | Depois | Razão | Diferença | Efeito |",
                  "| --- | --- | ---: | ---: | ---: | ---: | --- |"]
        ratios, sb, sa, n_eff = [], 0.0, 0.0, {"melhor": 0, "pior": 0, "ruído": 0}
        for k in keys:
            b, af = float(mb[k]), float(ma[k])
            r = b / af if af > 0 else float("nan")
            noise = 2 * max(float(ib.get(k, 0)), float(ia.get(k, 0)))
            eff = "ruído" if abs(b - af) <= noise else ("melhor" if af < b else "pior")
            n_eff[eff] += 1
            ratios.append(r)
            sb += b
            sa += af
            lines.append(f"| {k[0]} | {k[1]:g} | {fmt(b)} | {fmt(af)} | {fmt(r)}× | {fmt(af - b)} | {eff} |")
        only = sorted(set(mb.index) ^ set(ma.index))
        lines.append(f"\n**Resumo ({stage}):** {len(keys)} configurações; média geométrica da razão "
                     f"{fmt(geo(ratios))}× (mín. {fmt(min(ratios))}×, máx. {fmt(max(ratios))}×); soma "
                     f"{fmt(sb, 1)} → {fmt(sa, 1)} ms; {n_eff['melhor']} melhores, {n_eff['pior']} piores, "
                     f"{n_eff['ruído']} dentro do ruído.")
        if only:
            lines.append(f"Configurações só em uma das rodadas (fora da comparação): "
                         f"{', '.join(f'{d} {s:g}' for d, s in only)}.")
        lines.append("")

    if bad:
        lines.append("### Execuções inválidas (valido=0)\n")
        lines += [f"- {n}: {d} {s:g}" for n, d, s in bad]
        lines.append("")

    text = "\n".join(lines)
    print(text)
    if a.out:
        with open(a.out, "w") as f:
            f.write(text + "\n")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
