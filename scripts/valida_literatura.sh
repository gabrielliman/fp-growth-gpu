#!/usr/bin/env bash
# Confere byte a byte as reimplementações da literatura (fpg_jiang_gpu,
# fpg_arour_gpu) contra o sequencial em todas as configurações dos conjuntos
# pedidos. Só corretude: pode rodar na GPU x4 (CUDA_VISIBLE_DEVICES).
# uso: scripts/valida_literatura.sh [build-dev] ["common low"] [jiang,arour]
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
B="$ROOT/${1:-build-dev}"
SETS=${2:-common low}
ALGS=${3:-jiang,arour}
T="$ROOT/results/tmp/valida_literatura"
mkdir -p "$T"
python3 - "$ROOT/scripts" $SETS > "$T/configs.txt" <<'EOF'
import sys
sys.path.insert(0, sys.argv[1])
from gpuutil import THRESHOLD_SETS as S
seen = set()
for st in sys.argv[2:]:
    for d, v in S[st].items():
        for s in v:
            if (d, s) not in seen:
                seen.add((d, s))
                print(d, s)
EOF
ok=0; bad=0
while read -r ds s; do
  if ! "$B/fpg_seq" "$ROOT/data/$ds.dat" --minsup "$s" --out "$T/seq.txt" > /dev/null 2>&1; then
    echo "seq falhou $ds $s"; continue
  fi
  for a in ${ALGS//,/ }; do
    timeout 600 systemd-run --user --scope -q -p MemoryMax=${FPG_MEM_LIMIT:-20G} \
      "$B/fpg_${a}_gpu" "$ROOT/data/$ds.dat" --minsup "$s" --out "$T/$a.txt" > "$T/$a.csv" 2> "$T/$a.err"
    rc=$?
    if [ $rc -ne 0 ]; then
      echo "$a $ds $s FALHOU rc=$rc $(grep -E 'erro|error' "$T/$a.err" | tail -c 200)"
    elif cmp -s "$T/seq.txt" "$T/$a.txt"; then
      ok=$((ok + 1))
      echo "$a $ds $s OK $(wc -l < "$T/seq.txt") itemsets, mineracao $(grep ',mineracao,' "$T/$a.csv" | cut -d, -f5) ms"
    else
      bad=$((bad + 1)); echo "$a $ds $s DIFERENTE"
    fi
    rm -f "$T/$a.txt"
  done
done < "$T/configs.txt"
echo "== $ok idênticas, $bad diferentes"
[ $bad -eq 0 ]
