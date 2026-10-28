#!/usr/bin/env bash
# Compila o fpgrowth de Borgelt (third_party/borgelt) em build/fpgrowth_borgelt.
# uso: scripts/build_borgelt.sh [diretório de build, padrão build]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/${1:-build}"
SRC="$OUT/borgelt"
rm -rf "$SRC"; mkdir -p "$SRC"
tar xzf "$ROOT/third_party/borgelt/fpgrowth-6.21.tar.gz" -C "$SRC"
# Patch só da medição (o algoritmo não muda): as fases são cronometradas com
# relógio de parede monotônico, em vez de clock() (tempo de CPU), e impressas
# com resolução de microssegundos, em vez de [%.2fs] (10 ms).
F="$SRC/fpgrowth/src/fpgrowth.c"
python3 - "$F" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
old_clock = "#define CLOCK(t)    ((t) = clock())\n"
new_clock = ("static clock_t fpg_wall (void)\n"
             "{ struct timespec ts; clock_gettime(CLOCK_MONOTONIC, &ts);\n"
             "  return (clock_t)ts.tv_sec*1000000 + (clock_t)(ts.tv_nsec/1000); }\n"
             "#define CLOCK(t)    ((t) = fpg_wall())\n")
old_sec = "#define SEC_SINCE(t)  ((double)(clock()-(t)) /(double)CLOCKS_PER_SEC)"
new_sec = "#define SEC_SINCE(t)  ((double)(fpg_wall()-(t)) /1e6)"
assert s.count(old_clock) == 1 and s.count(old_sec) == 1, "fpgrowth.c diferente do esperado"
s = s.replace(old_clock, new_clock).replace(old_sec, new_sec).replace("[%.2fs]", "[%.6fs]")
open(p, "w").write(s)
PY
# Flags do autor (-O3 -funroll-loops -DNDEBUG) mais -march=native, pelo gancho ADDFLAGS.
make -s -C "$SRC/fpgrowth/src" fpgrowth ADDFLAGS="-march=native -D_POSIX_C_SOURCE=200112L" > "$SRC/build.log" 2>&1 \
  || { cat "$SRC/build.log"; exit 1; }
cp "$SRC/fpgrowth/src/fpgrowth" "$OUT/fpgrowth_borgelt"
"$OUT/fpgrowth_borgelt" 2>&1 | grep -m1 version
# Wrapper com a interface dos nossos binários (usado pelo bench.py como cpu_borgelt).
install -m 755 "$ROOT/scripts/borgelt_run.py" "$OUT/fpg_borgelt"
