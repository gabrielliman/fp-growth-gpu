#!/usr/bin/env python3
"""Tabela do estudo de ocupação (bench.py ocupacao): mineração de cada variante
relativa à configuração dos resultados do artigo (256 threads, 2 blocos/SM, 40 KB),
por configuração. O padrão atual do código é 22 KB (--smem-kb).

uso: relatorio_ocupacao.py   (lê results/{,low_support/,large/}ocupacao.csv)
"""
import csv
import math
import os
import statistics
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIRS = [("padrão", "results"), ("baixo", "results/low_support"), ("grandes", "results/large")]
BASE = "t256_s40"
ORDEM = ["t512_s40", "t256_s40", "t256_s32", "t256_s22", "t256_s16", "t256_s8", "t256_s4", "t256m3_s30", "t256m4_s22", "t128_s22", "t128m8_s10"]
DESC = {"t512_s40": "512 thr, 1 bl/SM", "t256_s40": "256 thr, 2 bl/SM, 40 KB (artigo)",
        "t256_s22": "256 thr, 2 bl/SM, 22 KB (padrão atual)", "t256_s32": "256 thr, 2 bl/SM, 32 KB", "t256_s16": "256 thr, 2 bl/SM, 16 KB",
        "t256_s8": "256 thr, 2 bl/SM, 8 KB", "t256_s4": "256 thr, 2 bl/SM, 4 KB", "t256m3_s30": "256 thr, 3 bl/SM (80 reg)",
        "t256m4_s22": "256 thr, 4 bl/SM (64 reg)", "t128_s22": "128 thr, 4 bl/SM",
        "t128m8_s10": "128 thr, 8 bl/SM (64 reg)"}


def main():
    todas = defaultdict(list)  # variante -> razões em todas as configurações
    for nome, d in DIRS:
        med = defaultdict(list)
        with open(os.path.join(ROOT, d, "ocupacao.csv")) as f:
            for r in csv.DictReader(f):
                if r["valido"] == "1":
                    med[(r["dataset"], r["minsup"], r["variante"])].append(float(r["mineracao_ms"]))
        cfgs = sorted({(k[0], k[1]) for k in med}, key=lambda c: (c[0], -float(c[1])))
        print(f"\n### Regime {nome}: mineração relativa à do artigo, 40 KB (<1 = mais rápida)\n")
        print("| base | suporte | final (ms) | " + " | ".join(DESC[v] for v in ORDEM if v != BASE) + " |")
        print("|" + "---|" * (2 + len(ORDEM)))
        for ds, s in cfgs:
            b = statistics.median(med[(ds, s, BASE)])
            cel = []
            for v in ORDEM:
                if v == BASE:
                    continue
                x = statistics.median(med[(ds, s, v)]) / b
                todas[v].append(x)
                cel.append(f"{x:.2f}")
            print(f"| {ds} | {s} | {b:.1f} | " + " | ".join(cel) + " |")
    print("\n### Todas as configurações: média geométrica, melhor e pior caso\n")
    print("| variante | geo. | mín. | máx. | configs. mais rápidas que a do artigo |")
    print("|---|---|---|---|---|")
    for v in ORDEM:
        if v == BASE:
            continue
        xs = todas[v]
        g = math.exp(sum(map(math.log, xs)) / len(xs))
        print(f"| {DESC[v]} | {g:.3f} | {min(xs):.2f} | {max(xs):.2f} | {sum(x < 0.97 for x in xs)} de {len(xs)} (>3%) |")


if __name__ == "__main__":
    main()
