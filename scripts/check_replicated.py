#!/usr/bin/env python3
"""Confere a saída de uma base replicada k vezes contra a da base original, no
mesmo suporte relativo: os mesmos itemsets, com suportes multiplicados por k.

Com n transações e suporte s, um itemset de suporte c é frequente na original
se c >= s·n, e na replicada (suporte k·c, k·n transações) se k·c >= s·k·n: a
mesma condição. Nas saídas canônicas a ordem das linhas não muda, porque o
"(" depois dos itens vem antes de qualquer dígito; a comparação é linha a linha.

uso: check_replicated.py <saida_original.txt> <saida_replicada.txt> <k>
"""
import sys


def main():
    a, b, k = sys.argv[1], sys.argv[2], int(sys.argv[3])
    n = 0
    with open(a) as fa, open(b) as fb:
        for la, lb in zip(fa, fb):
            items, sup = la.rstrip("\n").rsplit(" (", 1)
            want = f"{items} ({int(sup[:-1]) * k})"
            if want != lb.rstrip("\n"):
                print(f"DIFERENTE na linha {n + 1}: esperado '{want}', veio '{lb.rstrip()}'")
                return 1
            n += 1
        if fa.readline() or fb.readline():
            print(f"DIFERENTE: número de linhas (iguais até {n})")
            return 1
    print(f"OK {n} itemsets, suportes x{k}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
