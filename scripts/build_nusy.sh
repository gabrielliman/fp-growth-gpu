#!/usr/bin/env bash
# Compila o fpgrowth-cuda de nusyislam (https://github.com/nusyislam/fpgrowth-cuda,
# licença MIT) em build/nusy/ e instala o wrapper build/fpg_nusy.
# uso: scripts/build_nusy.sh [diretório de build, padrão build]
#
# FP-Growth híbrido: contagem de itens e contagem de suporte condicional na
# GPU; árvore e recursão na CPU (OpenMP). Compilado sem alterações, com o
# Makefile do autor (alvo "cuda": -O2, sm_89, nvcc com -ccbin g++-13).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/${1:-build}"
COMMIT=debe5dcada7df6b4dd8f61e99f2caaeb68a6ca8a
rm -rf "$OUT/nusy"; mkdir -p "$OUT/nusy"
git clone -q https://github.com/nusyislam/fpgrowth-cuda.git "$OUT/nusy/src"
git -C "$OUT/nusy/src" checkout -q "$COMMIT"
make -s -C "$OUT/nusy/src" cuda > "$OUT/nusy/build.log" 2>&1 || { cat "$OUT/nusy/build.log"; exit 1; }
cp "$OUT/nusy/src/fpgrowth_cuda" "$OUT/nusy/fpgrowth_cuda"
install -m 755 "$ROOT/scripts/nusy_run.py" "$OUT/fpg_nusy"
