#!/usr/bin/env python3
"""Roda o fpgrowth-cuda de nusyislam com a mesma interface dos nossos binários.

uso: fpg_nusy <arquivo.dat> --minsup <fração> [--out saida.txt] [--name dataset] [--no-output]

Instalado em build/fpg_nusy por scripts/build_nusy.sh, ao lado de
build/nusy/fpgrowth_cuda. FP-Growth híbrido: contagem de itens e contagem de
suporte condicional na GPU, árvore e recursão na CPU com OpenMP (todas as
threads). Imprime no stdout as linhas impl,dataset,minsup,etapa,tempo_ms a
partir dos tempos que o próprio binário mede (linha "chave=valor" no stdout):

  leitura            read_s
  construcao         build_s (contagem na GPU + construção da FP-tree na CPU)
  mineracao          mine_s (recursão na CPU, contagens condicionais grandes na GPU)
  escrita            output_s
  total              total_s - gpu_init_s
  inicializacao_gpu  gpu_init_s (fora do total, como nos nossos binários)

O binário ordena os itemsets numa ordem própria; depois do tempo medido, a
saída é reordenada com LC_ALL=C sort (forma canônica) para a comparação de
hash do benchmark. Com --no-output a saída vai para um arquivo temporário (o
binário não tem modo sem saída) e o stderr traz o resumo de fpg_canon --summary.
O suporte absoluto segue a nossa regra, ceil(minsup * n - 1e-9) com n contando
as transações vazias.
"""
import math
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))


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
    rest = [a for a in args[1:] if a != "--no-output"]
    opt = {rest[i]: rest[i + 1] for i in range(0, len(rest) - 1, 2)}
    minsup = float(opt.get("--minsup", "0.01"))
    name = opt.get("--name", os.path.splitext(os.path.basename(path))[0])
    out = None if no_output else opt.get("--out")
    n = n_transactions(path)
    abs_sup = max(1, math.ceil(minsup * n - 1e-9))
    tmpdir = os.environ.get("FPG_TMP", os.path.join(os.path.dirname(HERE), "results", "tmp"))
    os.makedirs(tmpdir, exist_ok=True)
    raw = (out + ".nusy") if out else os.path.join(tmpdir, f"nusy_{os.getpid()}.txt")

    p = subprocess.run([os.path.join(HERE, "nusy", "fpgrowth_cuda"), path, str(abs_sup), raw],
                       capture_output=True, text=True)
    if p.returncode != 0:
        sys.stderr.write(p.stdout[-2000:] + p.stderr[-2000:])
        if os.path.exists(raw):
            os.remove(raw)
        return p.returncode or 1
    kv = dict(re.findall(r"(\w+)=(\S+)", p.stdout + p.stderr))
    need = ("read_s", "build_s", "mine_s", "output_s", "total_s", "gpu_init_s", "itemsets")
    if any(k not in kv for k in need):
        print("erro: tempos do fpgrowth-cuda não reconhecidos\n" + p.stdout[-2000:] + p.stderr[-2000:], file=sys.stderr)
        return 1
    ms = {k: float(kv[k]) * 1e3 for k in need[:-1]}
    times = {"leitura": ms["read_s"], "construcao": ms["build_s"], "mineracao": ms["mine_s"],
             "escrita": ms["output_s"], "total": ms["total_s"] - ms["gpu_init_s"],
             "inicializacao_gpu": ms["gpu_init_s"]}

    # Fora do tempo medido: forma canônica (ordem de LC_ALL=C sort).
    extra = {"itemsets": kv["itemsets"]}
    if out:
        s = subprocess.run(["sort", "-o", out, raw], env=dict(os.environ, LC_ALL="C"), capture_output=True, text=True)
        os.remove(raw)
        if s.returncode != 0:
            sys.stderr.write(s.stderr)
            return 1
    else:
        c = subprocess.run([os.path.join(HERE, "fpg_canon"), "--summary", raw], capture_output=True, text=True)
        os.remove(raw)
        if c.returncode != 0:
            sys.stderr.write(c.stderr)
            return 1
        extra.update(dict(x.split("=", 1) for x in c.stderr.split() if "=" in x))
    for stage, t in times.items():
        print(f"gpu_nusy,{name},{minsup:g},{stage},{t:.4f}")
    info = " ".join(f"{k}={kv[k]}" for k in ("threads", "gpu_trees", "gpu_cond_trees", "gpu_min_nodes") if k in kv)
    print(f"[nusy] {name} minsup={minsup:g} ({abs_sup}) {info} " + " ".join(f"{k}={v}" for k, v in extra.items()),
          file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
