#!/usr/bin/env bash
# Refaz as medições que passam pelo kernel de mineração (gpu_static, gpu_dynamic
# e os experimentos derivados) com o binário atual, mantendo as linhas das
# outras implementações (CPU, Apriori/Eclat em GPU, terceiros), que não mudam.
# Usado para trocar os resultados do artigo de 40 KB para 22 KB de memória
# compartilhada por bloco (padrão de --smem-kb).
# uso: scripts/refaz_gpu.sh [passos, padrão "main terceiros ablacao memoria escala blocks grain no_output varredura"]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
PY=${PY:-python3}
GPU=gpu_static,gpu_dynamic
dir_of() { case $1 in common) echo results ;; low) echo results/low_support ;; *) echo "results/$1" ;; esac; }

# Remove de um CSV as linhas cuja primeira coluna está na lista (vírgulas).
drop() {  # arquivo impls
  [ -f "$1" ] || return 0
  "$PY" - "$1" "$2" <<'EOF'
import csv, sys
path, impls = sys.argv[1], set(sys.argv[2].split(","))
with open(path, newline="") as f:
    rows = list(csv.reader(f))
keep = [rows[0]] + [r for r in rows[1:] if r and r[0] not in impls]
with open(path, "w", newline="") as f:
    csv.writer(f).writerows(keep)
print(f"{path}: {len(rows) - len(keep)} linhas removidas")
EOF
}

stamp() { echo "== $* $(date -u +%FT%TZ)"; }
for passo in ${1:-main terceiros ablacao memoria escala blocks grain no_output varredura}; do
  case $passo in
    main)
      for s in common low large; do
        d=$(dir_of $s); drop "$d/runs.csv" $GPU; drop "$d/raw.csv" $GPU
        stamp "main $s"; FPG_SET=$s FPG_IMPLS=$GPU "$PY" scripts/bench.py main
      done ;;
    terceiros)
      for s in common low large; do
        d=results/comparacao_gpu/$s; drop "$d/runs.csv" gpu_dynamic; drop "$d/raw.csv" gpu_dynamic
        stamp "terceiros $s"
        FPG_SET=$s FPG_IMPLS=gpu_dynamic FPG_RESULTS_DIR="$ROOT/$d" "$PY" scripts/bench.py main
      done ;;
    ablacao|escala)
      for s in common low large; do
        f=$(dir_of $s)/$([ $passo = escala ] && echo escala_blocos || echo ablacao).csv; rm -f "$f"
        stamp "$passo $s"; FPG_SET=$s "$PY" scripts/bench.py $passo
      done ;;
    memoria)
      for s in common low large; do
        drop "$(dir_of $s)/memoria.csv" $GPU
        stamp "memoria $s"; FPG_SET=$s FPG_IMPLS=$GPU "$PY" scripts/bench.py memoria
      done ;;
    blocks|grain)
      for s in common low; do
        d=$(dir_of $s); [ $passo = blocks ] && rm -rf "$d/blocks" || rm -f "$d/grain.csv"
        stamp "$passo $s"; FPG_SET=$s "$PY" scripts/bench.py $passo
      done ;;
    no_output)
      drop results/no_output/runs.csv $GPU; drop results/no_output/raw.csv $GPU
      stamp no_output; FPG_SET=no_output FPG_IMPLS=$GPU "$PY" scripts/bench.py main ;;
    varredura)
      stamp varredura; rm -f results/grain_auto/varredura.csv
      GRAINS=0,8,16,32,64,128,256,1024,auto "$PY" scripts/bench_grain.py results/grain_auto/varredura.csv ;;
    *) echo "passo desconhecido: $passo" >&2; exit 1 ;;
  esac
done
stamp fim
