#!/usr/bin/env bash
# Perfilamento com contadores de hardware (Nsight Compute) e linha do tempo com
# métricas da GPU (Nsight Systems). Os dois exigem root nesta máquina
# (RmProfilingAdminOnly=1). Rode a partir da raiz do repositório:
#
#   sudo bash scripts/perfil_root.sh [etapas]
#
# etapas (padrão: todas, nesta ordem):
#   mine   ncu --set full no kernel de mineração dinâmica, 4 configurações
#   build  ncu --set full nos kernels de contagem, pré-processamento e construção
#   saida  ncu --set full nos kernels de formatação e ordenação da saída
#   ocup   ncu (ocupação, warps, memória) nas variantes de build-ocup/ (blocos por SM)
#   gfpg   ncu --set full no kernel da GFPG-LLMA e no nosso, em chess 0,45
#   nsys   nsys com métricas da GPU: custos fixos (chess 0,8, mushroom 0,3) e
#          sobreposição leitura/H2D (kosarak 0,001, webdocs 0,1)
#
# Pré-requisitos (como usuário normal, antes): build/ compilado (cmake), e para
# "ocup" scripts/build_ocupacao.sh, para "gfpg" scripts/build_gfpg.sh.
# Variáveis: NCU, NSYS (caminhos; o nsys do Ubuntu, 2023.4, não traz o importador
# e só gera .qdstrm: aponte NSYS para uma instalação completa recente),
# FPG_GPU_BUS (padrão 00000000:01:00.0, a GPU x16 dos benchmarks), TIMEOUT_S.
#
# Saída: results/perfil/<data>/ (relatórios .ncu-rep/.nsys-rep, CSVs exportados,
# logs e info.txt); no fim os arquivos voltam para o dono do repositório.
# A GPU fica exclusiva enquanto o script roda: ele espera outros processos na
# GPU terminarem antes de cada medição, e nunca os mata.
set -uo pipefail

if [ "$(id -u)" != 0 ]; then echo "rode com sudo" >&2; exit 1; fi
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
DONO=$(stat -c %U:%G "$ROOT")
ETAPAS=${*:-mine build saida ocup gfpg nsys}
NCU=${NCU:-ncu}
NSYS=${NSYS:-nsys}
TIMEOUT_S=${TIMEOUT_S:-3600}
BUS=${FPG_GPU_BUS:-00000000:01:00.0}
OUT="$ROOT/results/perfil/$(date -u +%Y%m%dT%H%M%SZ)"
mkdir -p "$OUT"
LOG="$OUT/perfil.log"

UUID=$(nvidia-smi --query-gpu=pci.bus_id,uuid --format=csv,noheader | awk -F', ' -v b="$BUS" 'tolower($1)==tolower(b){print $2}')
IDX=$(nvidia-smi --query-gpu=pci.bus_id,index --format=csv,noheader | awk -F', ' -v b="$BUS" 'tolower($1)==tolower(b){print $2}')
[ -n "$UUID" ] || { echo "GPU $BUS não encontrada" >&2; exit 1; }
export CUDA_VISIBLE_DEVICES="$UUID"
export CUDA_MODULE_LOADING=EAGER

log() { echo "[$(date -u +%T)] $*" | tee -a "$LOG"; }

espera_gpu() {  # outros processos na GPU (de qualquer usuário): espera, nunca mata
  while nvidia-smi --query-compute-apps=gpu_uuid,pid --format=csv,noheader | grep -q "$UUID"; do
    log "GPU ocupada por outro processo; esperando 30 s"; sleep 30
  done
}

roda() {  # roda e registra o comando; falha não interrompe as outras medições
  espera_gpu
  log "\$ $*"
  timeout "$TIMEOUT_S" "$@" >> "$LOG" 2>&1
  local rc=$?
  [ $rc -eq 0 ] || log "  -> rc=$rc (ver $LOG)"
}

exporta() {  # .ncu-rep -> CSV com todas as seções (página details) e métricas brutas
  local rep="$1.ncu-rep"
  [ -f "$rep" ] || return
  "$NCU" --import "$rep" --page details --csv > "$1.details.csv" 2>> "$LOG"
  "$NCU" --import "$rep" --page raw --csv > "$1.raw.csv" 2>> "$LOG"
}

abs_sup() {  # suporte absoluto pela nossa regra: ceil(minsup*n - 1e-9), n com linhas vazias
  python3 -c "import math,sys; n=open(sys.argv[1],'rb').read().count(b'\n'); print(max(1, math.ceil(float(sys.argv[2])*n - 1e-9)))" "$1" "$2"
}

{
  echo "data: $(date -u +%FT%TZ)"
  # Como root, o git recusa repositório de outro dono ("dubious ownership").
  G=(git -c safe.directory='*' -C "$ROOT")
  echo "commit: $("${G[@]}" rev-parse --short HEAD 2>/dev/null) $("${G[@]}" status --short 2>/dev/null | wc -l) arquivos modificados"
  nvidia-smi --query-gpu=name,pci.bus_id,driver_version,clocks.max.sm,clocks.max.mem --format=csv
  "$NCU" --version | tail -1
  "$NSYS" --version 2>/dev/null
  echo "etapas: $ETAPAS"
} > "$OUT/info.txt"
log "saída em $OUT"
# Interrompido (Ctrl-C) ou não, os arquivos voltam para o dono do repositório.
trap 'chown -R "$DONO" "$OUT"; log "interrompido"; exit 130' INT TERM

GPU="$ROOT/build/fpg_gpu"
# Configurações: chess 0,45 (denso, onde a GFPG minera mais rápido), accidents 0,2
# (pré-construção), kosarak 0,001 (esparso, saída grande) e webdocs 0,1 (estouros).
CONFIGS=("chess 0.45" "accidents 0.2" "kosarak 0.001" "webdocs 0.1")
# O ncu fixa o clock no base (--clock-control base, padrão): os tempos dos
# relatórios não são comparáveis aos do benchmark, as métricas relativas sim.
NCU_FULL=("$NCU" --set full --import-source yes --target-processes all -f)

for etapa in $ETAPAS; do
  case $etapa in
  mine)
    for c in "${CONFIGS[@]}"; do set -- $c
      o="$OUT/ncu_mine_$1_$2"
      # Só o primeiro lançamento do kernel persistente (a passada única).
      roda "${NCU_FULL[@]}" -k regex:mine_dynamic_kernel --launch-count 1 -o "$o" \
        "$GPU" "data/$1.dat" --minsup "$2" --mine=dynamic --no-output
      exporta "$o"
    done ;;
  build)
    for c in "${CONFIGS[@]}"; do set -- $c
      o="$OUT/ncu_build_$1_$2"
      # Contagem, pré-processamento e construção (inclui os radix sorts do CUB).
      roda "${NCU_FULL[@]}" --launch-count 200 -o "$o" \
        "$GPU" "data/$1.dat" --minsup "$2" --mine=dynamic --no-mine
      exporta "$o"
    done ;;
  saida)
    for c in "chess 0.45" "kosarak 0.001"; do set -- $c
      o="$OUT/ncu_saida_$1_$2"
      roda "${NCU_FULL[@]}" -k "regex:text_len_kernel|text_write_kernel|canon_write_kernel|gather_lines_kernel|gather_sets_kernel|small_text_sort" \
        --launch-count 60 -o "$o" "$GPU" "data/$1.dat" --minsup "$2" --mine=dynamic --out "$OUT/tmp_saida.txt"
      rm -f "$OUT/tmp_saida.txt"
      exporta "$o"
    done ;;
  ocup)
    # Mesmas variantes do bench.py ocupacao: (variante de build, --smem-kb).
    for v in "t512 40" "t256 40" "t256 22" "t256m3 30" "t256m4 22" "t128 22" "t128m8 10"; do set -- $v
      b="$ROOT/build-ocup/$1/fpg_gpu"
      [ -x "$b" ] || { log "falta $b (rode scripts/build_ocupacao.sh)"; continue; }
      for c in "chess 0.45" "kosarak 0.001" "accidents 0.2"; do read -r ds s <<< "$c"
        o="$OUT/ncu_ocup_$1_s$2_${ds}_$s"
        roda "$NCU" -f --target-processes all -k regex:mine_dynamic_kernel --launch-count 1 \
          --section Occupancy --section LaunchStats --section SpeedOfLight --section WarpStateStats \
          --section SchedulerStats --section MemoryWorkloadAnalysis --section ComputeWorkloadAnalysis \
          -o "$o" "$b" "data/$ds.dat" --minsup "$s" --mine=dynamic --no-output --smem-kb "$2"
        exporta "$o"
      done
    done ;;
  gfpg)
    g="$ROOT/build/gfpg/gfpg_lf1.0_fix"
    [ -x "$g" ] || { log "falta $g (rode scripts/build_gfpg.sh)"; continue; }
    a=$(abs_sup data/chess.dat 0.45)
    o="$OUT/ncu_gfpg_chess_0.45"
    # Os primeiros 12 níveis da BFS (um lançamento de kernel_fpg_iter_gtree por nível).
    roda env GFPG_SKIP_CPU=1 GFPG_BLOCK=512 "${NCU_FULL[@]}" -k regex:kernel_fpg_iter_gtree --launch-count 12 \
      -o "$o" "$g" -x "-s-$a" data/chess.dat
    exporta "$o"
    # O nosso na mesma configuração já está em ncu_mine_chess_0.45 (etapa mine).
    ;;
  nsys)
    fl=(--gpu-metrics-device="$IDX")
    "$NSYS" profile --help 2>/dev/null | grep -q -- "--gpu-metrics-devices" && fl=(--gpu-metrics-devices="$IDX")
    for c in "chess 0.8" "mushroom 0.3" "kosarak 0.001" "webdocs 0.1"; do set -- $c
      o="$OUT/nsys_$1_$2"
      roda "$NSYS" profile -f true -t cuda,nvtx,osrt "${fl[@]}" --cuda-memory-usage=true -o "$o" \
        "$GPU" "data/$1.dat" --minsup "$2" --mine=dynamic --out "$OUT/tmp_nsys.txt"
      rm -f "$OUT/tmp_nsys.txt"
      if [ -f "$o.nsys-rep" ]; then
        "$NSYS" stats -f csv -o "$o" -r cuda_gpu_kern_sum,cuda_api_sum,cuda_gpu_mem_time_sum "$o.nsys-rep" >> "$LOG" 2>&1
      else
        log "  $o.nsys-rep não foi gerado (nsys sem importador?): o .qdstrm ficou em $OUT"
      fi
    done ;;
  *) log "etapa desconhecida: $etapa" ;;
  esac
done

mv /tmp/nsys-report-*.qdstrm "$OUT/" 2>/dev/null
chown -R "$DONO" "$OUT"
log "fim; resultados em $OUT"
