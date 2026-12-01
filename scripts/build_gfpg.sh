#!/usr/bin/env bash
# Compila a GFPG-LLMA (Wu et al., IEEE BigData 2019; third_party/gfpg) em
# build/gfpg/ e instala o wrapper build/fpg_gfpg.
# uso: scripts/build_gfpg.sh [diretório de build, padrão build]
#
# O protótipo é o fpgrowth 6.14 de Borgelt com a mineração na GPU. O
# repositório dos autores traz só util/, apriori/ e fpgrowth/; tract/ e math/
# vêm do fpgrowth 6.17 (a 6.14 não está mais no site de Borgelt; a 6.17 é a
# cópia mais próxima no Internet Archive). third_party/gfpg/gfpg.patch traz
# todas as alterações (ver third_party/gfpg/README.md).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/${1:-build}"
SRC="$OUT/gfpg/src"
COMMIT=629d738
BORGELT_URL="https://web.archive.org/web/20170913022136id_/http://borgelt.net/src/fpgrowth.tar.gz"
rm -rf "$OUT/gfpg"; mkdir -p "$SRC" "$OUT/gfpg/dl"
git clone -q https://github.com/cofiiwu/GFPG-LLMA.git "$OUT/gfpg/dl/GFPG-LLMA"
git -C "$OUT/gfpg/dl/GFPG-LLMA" checkout -q "$COMMIT"
curl -sfL --retry 3 -o "$OUT/gfpg/dl/fpgrowth-6.17.tar.gz" "$BORGELT_URL"
mkdir -p "$OUT/gfpg/dl/b617"
tar xzf "$OUT/gfpg/dl/fpgrowth-6.17.tar.gz" -C "$OUT/gfpg/dl/b617"
grep -q 'version 6.17' "$OUT/gfpg/dl/b617/fpgrowth/src/fpgrowth.c" || { echo "fpgrowth 6.17 inesperado" >&2; exit 1; }
cp -r "$OUT/gfpg/dl/GFPG-LLMA/"{apriori,fpgrowth,util} "$SRC/"
cp -r "$OUT/gfpg/dl/b617/"{math,tract} "$SRC/"
find "$SRC" -name '*.o' -delete
patch -s -p1 -d "$SRC" < "$ROOT/third_party/gfpg/gfpg.patch"
# Quatro variantes: fator de carga do hash 1.0/1.3 (README dos autores) x
# original/corrigida (-DGFPG_FIX_RACE: corrida no contador do hash).
for v in "1.0:" "1.3:" "1.0:fix" "1.3:fix"; do
  lf=${v%%:*}; fx=${v##*:}
  fl="-DHASH_LOAD_FACTOR=${lf}f"
  [ "$fx" = fix ] && fl="$fl -DGFPG_FIX_RACE"
  rm -f "$SRC/fpgrowth/src/"{gpu_fpg.o,fpgmain.o,fpgrowth}
  make -s -C "$SRC/fpgrowth/src" -f makefile fpgrowth NVFLAGS="$fl" > "$OUT/gfpg/build.log" 2>&1 \
    || { cat "$OUT/gfpg/build.log"; exit 1; }
  cp "$SRC/fpgrowth/src/fpgrowth" "$OUT/gfpg/gfpg_lf${lf}${fx:+_fix}"
done
ls "$OUT/gfpg"/gfpg_lf*
install -m 755 "$ROOT/scripts/gfpg_run.py" "$OUT/fpg_gfpg"
