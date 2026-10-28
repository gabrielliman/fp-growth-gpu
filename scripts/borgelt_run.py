#!/usr/bin/env python3
"""Roda o fpgrowth de Borgelt com a mesma interface dos nossos binários.

uso: fpg_borgelt <arquivo.dat> --minsup <fração> [--out saida.txt] [--name dataset] [--no-output | --count-only]

Instalado em build/fpg_borgelt por scripts/build_borgelt.sh, ao lado de
build/fpgrowth_borgelt e build/fpg_canon. Imprime no stdout as linhas
impl,dataset,minsup,etapa,tempo_ms, a partir dos tempos que o próprio Borgelt
mede (patch de build_borgelt.sh: relógio de parede, resolução de 1 µs):

  leitura             "reading ..." (leitura e contagem dos itens)
  preprocessamento    "filtering, sorting and recoding items" + "sorting and reducing transactions"
  mineracao_escrita   "writing ...": o Borgelt escreve cada itemset durante a
                      mineração, então as duas fases não se separam
  total               soma das anteriores

Com --no-output o Borgelt escreve a saída em /dev/null: formata cada itemset
como texto, sem custo de disco, o equivalente ao nosso --no-output (que calcula
o hash de cada itemset). A fase "writing" vira a etapa "mineracao" e o stderr
traz só a contagem.

Com --count-only ele roda sem arquivo de saída. Nesse modo o Borgelt não
enumera os itemsets: com a poda de extensões perfeitas, conta 2^k subconjuntos
de uma vez (mushroom 0,01, 90 M itemsets, em ~13 ms). Não é comparável com o
nosso --no-output; serve só para mostrar essa vantagem quando só a contagem
interessa.

O suporte absoluto segue a nossa regra, ceil(minsup * n - 1e-9) com n contando
as transações vazias. Depois do tempo medido, a saída é convertida para a forma
canônica com fpg_canon, para que o benchmark compare o hash com o sequencial.
"""
import math
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PHASES = [("reading", "leitura"), ("filtering", "preprocessamento"), ("sorting and reducing", "preprocessamento"),
          ("writing", "mineracao_escrita")]


def n_transactions(path):
    with open(path, "rb") as f:
        data = f.read()
    n = data.count(b"\n")
    if data and not data.endswith(b"\n") and data[data.rfind(b"\n") + 1:].strip():
        n += 1
    return n


def main():
    args = sys.argv[1:]
    if not args:
        print(__doc__, file=sys.stderr)
        return 1
    path = args[0]
    no_output = "--no-output" in args
    count_only = "--count-only" in args
    rest = [a for a in args[1:] if a not in ("--no-output", "--count-only")]
    opt = {rest[i]: rest[i + 1] for i in range(0, len(rest) - 1, 2)}
    minsup = float(opt.get("--minsup", "0.01"))
    name = opt.get("--name", os.path.splitext(os.path.basename(path))[0])
    out = None if (no_output or count_only) else opt.get("--out")
    n = n_transactions(path)
    abs_sup = max(1, math.ceil(minsup * n - 1e-9))

    raw = out + ".borgelt" if out else ("/dev/null" if no_output else None)
    cmd = [os.path.join(HERE, "fpgrowth_borgelt"), "-ts", f"-s-{abs_sup}", "-v (%a)", path] + ([raw] if raw else [])
    p = subprocess.run(cmd, capture_output=True, text=True)
    if p.returncode != 0:
        sys.stderr.write(p.stderr)
        return p.returncode
    times, n_sets = {}, None
    for line in p.stderr.splitlines():
        for key, stage in PHASES:
            if line.startswith(key):
                m = re.search(r"done \[([0-9.]+)s\]", line)
                if not m:
                    print(f"erro: fase sem tempo: {line}", file=sys.stderr)
                    return 1
                times[stage] = times.get(stage, 0.0) + float(m.group(1)) * 1e3
                if key == "writing":
                    n_sets = int(re.search(r"\[(\d+) set", line).group(1))
    if len(times) != 3 or n_sets is None:
        print("erro: fases do Borgelt não reconhecidas\n" + p.stderr, file=sys.stderr)
        return 1
    if no_output or count_only:
        times["mineracao"] = times.pop("mineracao_escrita")
    times["total"] = sum(times.values())

    itemsets = n_sets
    if no_output:
        # Em /dev/null não dá para ver a saída, e o Borgelt às vezes escreve o
        # conjunto vazio (mushroom sim, kosarak não), que não faz parte da nossa
        # saída. A contagem vem do modo sem arquivo (que não o conta e não
        # enumera, então é rápido), rodado fora do tempo medido; a diferença
        # para a contagem da execução medida só pode ser o conjunto vazio.
        c = subprocess.run(cmd[:-1], capture_output=True, text=True)
        m = re.search(r"\[(\d+) set", c.stderr)
        if c.returncode != 0 or not m or n_sets - int(m.group(1)) not in (0, 1):
            print(f"erro: contagens do Borgelt incoerentes ({n_sets} com saída)\n" + c.stderr, file=sys.stderr)
            return 1
        itemsets = int(m.group(1))
    if out:
        c = subprocess.run([os.path.join(HERE, "fpg_canon"), raw, out], capture_output=True, text=True)
        os.remove(raw)
        if c.returncode != 0:
            sys.stderr.write(c.stderr)
            return c.returncode
        itemsets = int(re.search(r"itemsets=(\d+)", c.stderr).group(1))
    for stage, ms in times.items():
        print(f"cpu_borgelt,{name},{minsup:g},{stage},{ms:.4f}")
    print(f"[borgelt] {name} minsup={minsup:g} ({abs_sup}) itemsets={itemsets}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
