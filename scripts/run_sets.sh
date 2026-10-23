#!/usr/bin/env bash
# Rodada completa: conjunto padrão e conjunto reduzido (FP-Growth + baselines).
set -e
cd "$(dirname "$0")/.."
source scripts/gpu_env.sh
PY=/mnt/scratch/nunes/fpgrowth/.venv/bin/python3
echo "== common inicio $(date)"
export FPG_SET=common
rm -f results/raw.csv results/runs.csv results/grain.csv; rm -rf results/blocks
$PY scripts/bench_build.py; $PY scripts/bench.py main; $PY scripts/bench.py grain; $PY scripts/bench.py blocks
echo "== common fim $(date)"
export FPG_SET=low
mkdir -p results/low_support
echo "== low inicio $(date)"
$PY scripts/bench_build.py
FPG_IMPLS=seq,gpu_static,gpu_dynamic $PY scripts/bench.py main
$PY scripts/bench.py grain; $PY scripts/bench.py blocks
echo "== low FP fim $(date)"
FPG_IMPLS=gpu_apriori,gpu_eclat FPG_TIMEOUT=300 $PY scripts/bench.py main
echo "== low fim $(date)"
