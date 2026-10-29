#!/usr/bin/env python3
"""Etapa 4.1: ordenação das transações na construção, merge × radix.

Roda `fpg_gpu --no-mine --build-sort=merge|radix|auto` alternando os três na mesma
configuração (1 aquecimento + REPS medidas de cada), em todas as configurações
do conjunto de limiares (FPG_SET). Grava results/build_sort/<conjunto>.csv
com todas as medidas e imprime a mediana da ordenação (`construcao_sort`) e
da construção inteira, com o formato da base (transações, itens frequentes e nós
da árvore) para escolher a regra do modo auto.
"""
import os
import statistics
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gpuutil import CONFIGS, ROOT, THRESHOLD_SET, gpu_env, limited, parse_csv, parse_kv  # noqa: E402

REPS = int(os.environ.get("REPS", "5"))
SORTS = ["merge", "radix", "auto"]
STAGES = ["construcao_sort", "construcao"]


def run(cmd, env):
    p = subprocess.run(limited(cmd), capture_output=True, text=True, env=env, check=True)
    return parse_csv(p.stdout), parse_kv(p.stderr)


def main():
    env = gpu_env()
    out_dir = os.path.join(ROOT, "results", "build_sort")
    os.makedirs(out_dir, exist_ok=True)
    out_path = os.path.join(out_dir, THRESHOLD_SET + ".csv")
    rows = []
    for ds, sups in CONFIGS.items():
        path = os.path.join(ROOT, "data", ds + ".dat")
        for s in sups:
            t = {k: {e: [] for e in STAGES} for k in SORTS}
            kv = {}
            for rep in range(REPS + 1):  # a primeira é aquecimento
                for k in SORTS:
                    times, kv = run([os.path.join(ROOT, "build", "fpg_gpu"), path, "--minsup", str(s), "--no-mine",
                                     "--build-sort=" + k], env)
                    if rep == 0:
                        continue
                    for e in STAGES:
                        t[k][e].append(times.get(e, 0.0))
                        rows.append([ds, s, k, rep, e, times.get(e, 0.0), kv.get("transacoes"),
                                     kv.get("itens_freq"), kv.get("nos")])
            med = {k: {e: statistics.median(v) for e, v in t[k].items()} for k in SORTS}
            ms, rs = med["merge"]["construcao_sort"], med["radix"]["construcao_sort"]
            print(f"{ds:12s} {s:<8g} tx={kv.get('transacoes'):>9s} itens={kv.get('itens_freq'):>6s} "
                  f"sort merge={ms:8.3f} radix={rs:8.3f} ({ms / rs:5.2f}x) | construcao "
                  f"merge={med['merge']['construcao']:8.3f} radix={med['radix']['construcao']:8.3f} "
                  f"auto={med['auto']['construcao']:8.3f}", flush=True)
    with open(out_path, "w") as f:
        f.write("dataset,minsup,ordenacao,rep,etapa,tempo_ms,transacoes,itens_freq,nos\n")
        for r in rows:
            f.write(",".join(str(x) for x in r) + "\n")
    print("gravado", out_path)


if __name__ == "__main__":
    main()
