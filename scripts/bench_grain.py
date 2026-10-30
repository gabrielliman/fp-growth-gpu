#!/usr/bin/env python3
"""Etapa 4.3: varredura do --grain da mineração dinâmica em todas as configurações.

Para cada configuração dos conjuntos common, low e large (sem as réplicas x2 e
x4 do kosarak, que repetem o x8) roda `fpg_gpu --mine=dynamic --no-output
--grain G` com vários G (1 aquecimento + REPS medidas de cada, intercalando os
grains a cada repetição) e grava results/grain_auto/varredura.csv com a
mineração e as grandezas da árvore global que o host conhece antes de minerar
(itens frequentes, nós, transações). Com --grain auto (se GRAINS incluir
"auto"), mede também a regra automática; "auto/G/K" passa --grain-min G e
--fila-demanda K.

uso: bench_grain.py [saida.csv]   (GRAINS=0,8,16,...,auto,auto/8/2 para trocar a lista)
"""
import csv
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gpuutil import ROOT, THRESHOLD_SETS, gpu_env, limited, parse_csv, parse_kv  # noqa: E402

REPS = int(os.environ.get("REPS", "3"))
GRAINS = os.environ.get("GRAINS", "0,8,16,32,64,128,256,1024").split(",")
SKIP = {"kosarak_x2", "kosarak_x4"}


def configs():
    seen = []
    for st in ["common", "low", "large"]:
        for ds, sups in THRESHOLD_SETS[st].items():
            if ds in SKIP:
                continue
            for s in sups:
                if (ds, s) not in [(d, x) for _, d, x in seen]:
                    seen.append((st, ds, s))
    return seen


def main(out_path):
    env = gpu_env()
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    done = set()
    if os.path.exists(out_path):
        with open(out_path) as f:
            done = {(r["dataset"], r["minsup"]) for r in csv.DictReader(f)}
    new = not os.path.exists(out_path)
    f = open(out_path, "a", newline="")
    w = csv.writer(f)
    if new:
        w.writerow(["conjunto", "dataset", "minsup", "grain", "rep", "mineracao_ms", "itens_freq", "nos",
                    "transacoes", "tarefas", "enfileiradas", "estouros", "desbalanceamento", "grain_usado"])
    for st, ds, s in configs():
        if (ds, str(s)) in done:
            continue
        path = os.path.join(ROOT, "data", ds + ".dat")
        for rep in range(REPS + 1):  # a primeira é aquecimento
            for g in GRAINS:
                cmd = [os.path.join(ROOT, "build", "fpg_gpu"), path, "--minsup", str(s), "--mine=dynamic",
                       "--no-output", "--grain", g.split("/")[0]]
                if "/" in g:
                    _, gm, fd = g.split("/")
                    cmd += ["--grain-min", gm, "--fila-demanda", fd]
                p = subprocess.run(limited(cmd), capture_output=True, text=True, env=env)
                if p.returncode != 0:
                    print(f"falhou {ds} {s} grain={g}: {p.stderr[-300:]}", flush=True)
                    continue
                if rep == 0:
                    continue
                t, kv = parse_csv(p.stdout), parse_kv(p.stderr)
                w.writerow([st, ds, s, g, rep, t.get("mineracao", ""), kv.get("itens_freq"), kv.get("nos"),
                            kv.get("transacoes"), kv.get("tarefas"), kv.get("enfileiradas"), kv.get("estouros"),
                            kv.get("desbalanceamento"), kv.get("grain")])
                f.flush()
        print(f"{st:6s} {ds:11s} {s:<8g} feito", flush=True)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "results", "grain_auto", "varredura.csv"))
