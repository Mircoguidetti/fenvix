#!/bin/bash
# P1 (PIANO-v4.md, phase 5): the C side of a wrapper uses only svdpi.h. It builds the files as the library that a simulator
# loads (-sv_lib) and reads the names it needs from outside: none may be a function of Verilator, and the only ones of a
# simulator are the DPI functions of IEEE 1800 annex H (svXxx), the engine's and the C and C++ libraries'.
# First the check itself is tried: a library that only includes svdpi.h must pass, one that calls Verilated::time() must stop.
# Usage: bash prova_simboli.sh WORK GEN...      GEN: a folder of genera.py (guscio_TOP.cpp)
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); G=$HERE/../g1-g2; mkdir -p "$1"; W=$(cd "$1" && pwd); shift
source "${FNX_STRUMENTI:-/home/claude/strumenti}/ambiente.sh"
INC=$(verilator --getenv VERILATOR_ROOT)/include; ENGINE=$HERE/../fase2/modello/motore.cpp
g++ -std=c++17 -O1 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$ENGINE" | cut -d' ' -f1)\"" "$ENGINE" -o "$W/libmotore.so" || exit 1
check() {   # check NAME FILE...: 0 if the library needs only what it may
  local name=$1; shift
  # only svdpi.h is in the include folder: a file that includes a header of Verilator needs -I "$INC"
  g++ -std=c++17 -O1 -shared -fPIC -I "$G" -I "$W/dpi" ${EXTRA:-} "$@" -o "$W/$name.so" 2> "$W/$name.log" || { echo "$name: does not build: $(grep -m1 error "$W/$name.log")"; return 2; }
  nm -D --undefined-only "$W/$name.so" | awk '{print $NF}' | sed 's/@.*//' | sort -u > "$W/$name.undefined"
  nm -D --defined-only "$W/libmotore.so" | awk '{print $NF}' | sort -u > "$W/engine.defined"
  local bad
  bad=$(c++filt < "$W/$name.undefined" | grep -iE '^V[a-z]*lated|verilat|^VL_|^vl_|^Vl' | head -3)
  # what is left after the engine and the libraries of the system must be DPI functions of the standard
  comm -23 "$W/$name.undefined" "$W/engine.defined" > "$W/$name.outside"
  printf 'int main(){}' | g++ -x c++ - -x none -Wl,--no-as-needed -o "$W/$name.probe" "$W/$name.so" "$W/libmotore.so" -Wl,-rpath,"$W" 2>&1 | grep -oE "undefined reference to .*" | sort -u > "$W/$name.simulator"
  local other
  other=$(sed -E "s/undefined reference to [\`']//; s/'$//" "$W/$name.simulator" | grep -vE '^sv[A-Z][A-Za-z0-9]*$' | head -3)
  if [ -n "$bad$other" ]; then echo "$name: STOP, names that are not in the standard: $(echo $bad $other)"; return 1; fi
  echo "$name: ok, $(wc -l < "$W/$name.undefined") names from outside, of the simulator: $(sed -E "s/undefined reference to [\`']//; s/'$//" "$W/$name.simulator" | tr '\n' ' ')"
}
mkdir -p "$W/dpi"; cp "$INC/vltstd/svdpi.h" "$W/dpi/"
cat > "$W/good.cpp" <<'P'
#include "svdpi.h"
extern "C" int fnx_good(const svBitVecVal *a) { return svGetScope() != nullptr ? (int)a[0] : 0; }
P
cat > "$W/bad.cpp" <<'P'
#include "svdpi.h"
#include "verilated.h"
extern "C" int fnx_bad(const svBitVecVal *a) { return (int)(a[0] + Verilated::time()); }
P
e=0
check good "$W/good.cpp" || e=1
EXTRA="-I $INC" check bad "$W/bad.cpp"; [ $? -eq 1 ] || { echo "the check does not find a function of Verilator"; e=1; }
for d in "$@"; do
  f=$(ls "$d"/guscio_*.cpp); check "$(basename "$(dirname "$d")")_$(basename "$f" .cpp)" "$f" "$G/guscio_comune.cpp" "$G/nomi.cpp" || e=1
done
echo "exit $e"; exit $e
