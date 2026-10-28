#!/usr/bin/env bash
# Baixa e compila o gerador IBM Quest (versão de M. Zaki, commit fixo) e gera
# as bases sintéticas grandes da etapa 2.2 do plano em data/.
#
# O código não tem licença declarada e inclui rotinas do Numerical Recipes,
# então não vai para o git (nem para third_party/): é baixado num commit fixo
# para build/ibmgen_src e compilado lá.
#
# uso: build_ibmgen.sh [base ...]   (padrão: T10I4D10M T40I10D1M)
#
# Parâmetros (Agrawal e Srikant, 1994; os mesmos do T10I4D100K do FIMI):
#   T = tamanho médio da transação, I = tamanho médio dos padrões máximos,
#   D = transações, N = 1000 itens distintos (-nitems 1), L = 2000 padrões.
# Semente fixa (-randseed padrão do gerador): rodar de novo gera a mesma base.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMMIT=e8c4b8b332a60b217112a924b62eb9a24c98e551
SRC="$ROOT/build/ibmgen_src"
GEN="$ROOT/build/ibmgen"
DATA="$ROOT/data"
TMP="$ROOT/results/tmp"
mkdir -p "$DATA" "$TMP"

if [ ! -x "$GEN" ]; then
  rm -rf "$SRC"; mkdir -p "$SRC"
  curl -fsSL --max-time 120 "https://codeload.github.com/zakimjz/IBMGenerator/tar.gz/$COMMIT" |
    tar xz -C "$SRC" --strip-components=1
  make -s -C "$SRC" gen CFLAGS="-O2 -w"
  cp "$SRC/gen" "$GEN"
fi

# nome -> parâmetros do gerador (D em milhares)
declare -A PARAMS=(
  [T10I4D10M]="-ntrans 10000 -tlen 10 -patlen 4 -nitems 1 -npats 2000"
  [T40I10D1M]="-ntrans 1000 -tlen 40 -patlen 10 -nitems 1 -npats 2000"
  [T10I4D100K_quest]="-ntrans 100 -tlen 10 -patlen 4 -nitems 1 -npats 2000"
)
BASES=("$@")
[ ${#BASES[@]} -eq 0 ] && BASES=(T10I4D10M T40I10D1M)
for b in "${BASES[@]}"; do
  [ -s "$DATA/$b.dat" ] && { echo "$b já existe"; continue; }
  [ -n "${PARAMS[$b]:-}" ] || { echo "base desconhecida: $b" >&2; exit 1; }
  echo "gerando $b: ${PARAMS[$b]}"
  # Gera em results/tmp (o gerador escreve .data, .conf e .pat ao lado do nome).
  (cd "$TMP" && "$GEN" lit ${PARAMS[$b]} -fname "$b" -ascii > /dev/null)
  # Formato do gerador: "TID TID NITEMS item...": fica só a lista de itens (FIMI).
  cut -d' ' -f4- "$TMP/$b.data" | sed 's/ *$//' > "$DATA/$b.dat.tmp"
  mv "$DATA/$b.dat.tmp" "$DATA/$b.dat"
  rm -f "$TMP/$b.data" "$TMP/$b.pat" "$TMP/$b.conf"
  wc -l "$DATA/$b.dat"
done
