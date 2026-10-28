#!/usr/bin/env python3
"""Replica uma base FIMI k vezes (etapa 2.2 do plano): mesma distribuição, k vezes
o tamanho. No mesmo suporte relativo, os itemsets frequentes são os mesmos e os
suportes ficam multiplicados por k (scripts/check_replicated.py confere).

uso: replicate.py <base.dat> <k> <saida.dat>
"""
import shutil
import sys


def main():
    src, k, dst = sys.argv[1], int(sys.argv[2]), sys.argv[3]
    with open(src, "rb") as f:
        data = f.read()
    if data and not data.endswith(b"\n"):
        data += b"\n"  # a última transação não pode se juntar à primeira da cópia seguinte
    with open(dst + ".tmp", "wb") as f:
        for _ in range(k):
            f.write(data)
    shutil.move(dst + ".tmp", dst)


if __name__ == "__main__":
    main()
