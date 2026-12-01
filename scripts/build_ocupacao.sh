#!/usr/bin/env bash
# Compila as variantes do estudo de ocupação da mineração em build-ocup/<variante>/:
# threads por bloco (FPG_MINE_BLOCK) e mínimo de blocos residentes por SM pedido
# ao compilador (FPG_MINE_MINB, que limita os registradores por thread).
# uso: scripts/build_ocupacao.sh
set -euo pipefail
mkdir -p "$(cd "$(dirname "$0")/.." && pwd)/build-ocup"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
for v in t512 t256 t256m3 t256m4 t128 t128m8; do
  t=${v#t}; t=${t%%m*}; m=0
  [[ $v == *m* ]] && m=${v##*m}
  d="$ROOT/build-ocup/$v"
  cmake -S "$ROOT" -B "$d" -DCMAKE_BUILD_TYPE=Release \
    "-DCMAKE_CUDA_FLAGS=-DFPG_MINE_BLOCK=$t -DFPG_MINE_MINB=$m" > "$d.log" 2>&1
  cmake --build "$d" -j 16 --target fpg_gpu >> "$d.log" 2>&1 || { tail -30 "$d.log"; exit 1; }
  regs=$(cuobjdump --dump-resource-usage "$d/fpg_gpu" | grep -A1 mine_dynamic_kernel | grep -o 'REG:[0-9]*' | head -1)
  echo "$v: threads=$t minB=$m $regs $(grep -ci 'warning' "$d.log") warnings"
done
