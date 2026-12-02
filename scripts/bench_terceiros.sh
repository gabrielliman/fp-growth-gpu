#!/usr/bin/env bash
# Comparação com as implementações de FP-Growth em GPU de terceiros que rodam
# (third_party/gfpg, scripts/build_nusy.sh) e com as reimplementações dos
# artigos sem código (fpg_jiang_gpu, fpg_arour_gpu), na mesma GPU (FPG_GPU_BUS) e na
# mesma campanha que a nossa versão dinâmica. Grava em
# results/comparacao_gpu/<conjunto>/{raw,runs}.csv (bench.py main, retomável).
# uso: scripts/bench_terceiros.sh [conjuntos, padrão "common low large"]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PY=${PY:-python3}
for set in ${1:-common low large}; do
  impls=gpu_dynamic,gpu_gfpg,gpu_nusy,gpu_jiang,gpu_arour
  # A GFPG original só no conjunto principal: basta para documentar a corrida.
  [ "$set" = common ] && impls=gpu_dynamic,gpu_gfpg,gpu_gfpg_orig,gpu_nusy,gpu_jiang,gpu_arour
  # FPG_IMPLS restringe (por exemplo, só as que mudaram).
  impls=${FPG_IMPLS:-$impls}
  echo "== $set ($impls) $(date -u +%FT%TZ)"
  FPG_SET=$set FPG_IMPLS=$impls FPG_RESULTS_DIR="$ROOT/results/comparacao_gpu/$set" \
    "$PY" "$ROOT/scripts/bench.py" main
done
echo "== fim $(date -u +%FT%TZ)"
