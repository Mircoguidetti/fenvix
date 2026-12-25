#!/bin/bash
# G4: the generated wrapper against the chip in Verilator, cycle by cycle, on one Rocket of phase 1, with P0 and P1.
#   1. FIRRTL of the Rocket with its buses on the ports (FnxRocketPorte.scala), then Verilog and FNX-IR (fnx_da_firrtl.py)
#   2. the wrapper (../g1-g2/genera.py), P0 (prova_slang.py) and P1 (prova_simboli.sh)
#   3. the same bench (tb_rocket.sv) with: chip (the Verilog of firtool), chip_sync (its two registers with an asynchronous
#      reset read it at the edge, the text the wrapper is made from), wrapper, late (the wrapper one cycle late,
#      -DFNXG_RITARDO: it must differ), broken (one bit of
#      mmio_ar_bits_addr turned over in the cycle 3000 only, put by hand in the wrapper: only the lines of that
#      cycle must differ (two: a line has the outputs before an edge and after it)), mute (the value of mmio_ar_valid always 0: a chip that
#      never reads the peripherals; it must differ), and on the large one input (mem_r_valid read once a cycle, 1 ns after the
#      edge, where an output depends on it in the same cycle: it must differ, only when the inputs are turned over)
# The file of each run has one line for each cycle with two hashes of all the outputs: chip, chip_sync and wrapper must have
# the same file, and the test program must give the value that Python computes (fase1/prova_rocket.py).
# At the end the inputs that the bench cannot tell from a cut wire (prova_ingressi.py): for the results, not a pass or a fail.
# Before: installa.sh and installa-rocket.sh; pyslang==9.1.0 in $SLANG (default /home/claude/venv-slang).
# Usage: bash prova_g4.sh WORK small|big      (genera.py takes most of the time: the choice of k of the compiler)
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); G=$HERE/../g1-g2; F1=$HERE/../fase1; mkdir -p "$1"; W=$(cd "$1" && pwd)
S=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$S/ambiente.sh"; PY=$S/venv/bin/python; ENGINE=$HERE/../fase2/modello/motore.cpp
case $2 in
  small) CONFIG=FnxTinyProvaConfig; ROM=rom-prova; D=();;
  big) CONFIG=FnxDefaultProvaConfig; ROM=rom-prova64; D=(-DGRANDE);;
  *) echo "small or big"; exit 2;;
esac
die() { echo "$*"; exit 1; }
# src/ and gen/ are kept from an older run only if everything they are made from is the same
same() { [ "$(cat "$W/$1.made-from" 2> /dev/null)" = "$2" ] && echo "$1/: kept, made from the same files" || { rm -f "$W/$1.made-from"; echo "$1/: made now"; false; }; }
SRC=$(cat "$HERE/FnxRocketPorte.scala" "$HERE/fnx_da_firrtl.py" "$F1"/fnxir/*.py "$S/src-rocket/$ROM/rom.img" | sha256sum)
if ! same src "$SRC"; then
  J=$S/jdk17/jdk-17.0.13+11/bin/java; M=${COURSIER:-$HOME/.cache/coursier}/v1/https/repo1.maven.org/maven2; L=$M/org/scala-lang
  A=$S/src-rocket/rc/out/rocketchip/6.7.0/assembly.dest/out.jar; mkdir -p "$W/classes"; rm -rf "$W/fir"; mkdir "$W/fir"
  "$J" -cp "$L/scala-compiler/2.13.12/scala-compiler-2.13.12.jar:$L/scala-library/2.13.12/scala-library-2.13.12.jar:$L/scala-reflect/2.13.12/scala-reflect-2.13.12.jar" \
    scala.tools.nsc.Main -usejavacp -classpath "$A:$S/src-rocket/fnx-classi" -Xplugin:"$M/org/chipsalliance/chisel-plugin_2.13.12/6.7.0/chisel-plugin_2.13.12-6.7.0.jar" \
    -Ymacro-annotations -d "$W/classes" "$HERE/FnxRocketPorte.scala" > "$W/scala.log" 2>&1 || die "scala: $W/scala.log"
  (cd "$S/src-rocket/rc" && PATH=$S/src-dtc/dtc:$PATH FNX_BOOTROM=$S/src-rocket/$ROM/rom.img "$J" -Xmx4g -cp "$A:$S/src-rocket/fnx-classi:$W/classes" \
    freechips.rocketchip.diplomacy.Main --dir "$W/fir" --top fenvix.FnxRocketPorte --config "fenvix.$CONFIG") > "$W/chisel.log" 2>&1 || die "chisel: $W/chisel.log"
  "$PY" -I "$HERE/fnx_da_firrtl.py" "$W/fir/FnxRocketPorte.fir" "$W/fir/FnxRocketPorte.anno.json" "$W/src" > "$W/src.log" 2>&1 || die "conversion: $W/src.log"
  echo "$SRC" > "$W/src.made-from"
fi
cat "$W/src.log"
# the files that genera.py loads, from Python itself, the C++ beside them, and its inputs
LOADED=$("$PY" -I -c 'import os, sys; sys.path.insert(0, sys.argv[1]); import genera
root = os.path.realpath(sys.argv[1] + "/..")
print("\n".join(sorted({os.path.realpath(m.__file__) for m in list(sys.modules.values()) if (getattr(m, "__file__", None) or "").startswith((root, sys.argv[1]))})))' "$G")
[ "$(wc -l <<< "$LOADED")" -gt 8 ] || die "the files of genera.py could not be listed"
GEN=$(cat $LOADED "$G"/guscio_comune* "$HERE"/../fase2/modello/*.cpp "$W"/src/{chip.fnx,chip_sync.sv,rapporto.json} | sha256sum)
if ! same gen "$GEN"; then
  # the assertions of the Rocket and the index of its registers (limits 3 and 7 of RISULTATI-g4.md) are accepted here: they
  # are in the report and at the top of the wrapper
  "$PY" -I "$G/genera.py" --top FnxRocketPorte --fnx "$W/src/chip.fnx" --verilog "$W/src/chip_sync.sv" \
    --rapporto "$W/src/rapporto.json" --accetta-rapporto --senza-confronto -o "$W/gen" > "$W/gen.log" 2>&1 || die "genera.py: $(tail -1 "$W/gen.log" | cut -c1-600)"
  echo "$GEN" > "$W/gen.made-from"
fi
cat "$W/gen/guscio_FnxRocketPorte.txt" | cut -c1-600
e=0
"${SLANG:-/home/claude/venv-slang}/bin/python" -I "$HERE/prova_slang.py" FnxRocketPorte "$W/gen/guscio_FnxRocketPorte.sv" | sed 's/^/P0 /' || e=1
bash "$HERE/prova_simboli.sh" "$W/p1" "$W/gen" > "$W/p1.log" 2>&1 || e=1
sed 's/^/P1 /' "$W/p1.log"
WRAPPER=("$W/gen/guscio_FnxRocketPorte.sv" "$W/gen/guscio_FnxRocketPorte.cpp" "$G/guscio_comune.cpp" "$G/nomi.cpp" -CFLAGS "-I$G" -CFLAGS -std=c++17
         -LDFLAGS "-L$W/p1 -lmotore -Wl,-rpath,$W/p1")
run() {     # run NAME FILES...
  local n=$1; shift; echo 1 > "$W/$n.exit"
  verilator --binary -j 2 -Wno-fatal -Wno-lint -Wno-style "${D[@]}" --top-module tb -Mdir "$W/obj-$n" "$@" "$HERE/tb_rocket.sv" > "$W/build-$n.log" 2>&1 \
    || { echo "$n: does not build, $W/build-$n.log"; return 1; }
  local t0; t0=$(date +%s.%N)
  "$W/obj-$n/Vtb" "+CYCLES=$W/$n.cycles" > "$W/$n.log" 2>&1; echo $? > "$W/$n.exit"
  echo "$(date +%s.%N) - $t0" | bc > "$W/$n.seconds"
}
node() { grep -oE "^  assign $1 = fnx_n_[0-9]+;" "$W/gen/guscio_FnxRocketPorte.sv" | grep -oE 'fnx_n_[0-9]+'; }     # the value of an output
sed -E "s/^(  wire \[30:0\] $(node mmio_ar_bits_addr) = )(.*);/\1(\2) ^ {30'h0, fnx_edges == 3000};/" "$W/gen/guscio_FnxRocketPorte.sv" > "$W/broken.sv"
sed -E "s/^(  wire \[0:0\] $(node mmio_ar_valid) = ).*;/\11'b0;/" "$W/gen/guscio_FnxRocketPorte.sv" > "$W/mute.sv"
sed -E "s/^(  wire \[0:0\] fnx_n_[0-9]+ = )mem_r_valid;/  logic fnx_once = 0; always @(posedge clock) #1ns fnx_once = mem_r_valid;\n\1fnx_once;/" \
  "$W/gen/guscio_FnxRocketPorte.sv" > "$W/input.sv"
for n in broken mute $([ "$2" = big ] && echo input); do
  cmp -s "$W/$n.sv" "$W/gen/guscio_FnxRocketPorte.sv" && die "the defect $n could not be put in the wrapper"
done
RUNS="chip chip_sync wrapper late broken mute"; [ "$2" = big ] && RUNS="$RUNS input"
for n in $RUNS; do rm -rf "$W/obj-$n" "$W/$n".{cycles,log,seconds,exit}; done   # nothing of an older run
run chip "$W/src/chip.sv" & run chip_sync "$W/src/chip_sync.sv" & wait
run wrapper "${WRAPPER[@]}" & run late "${WRAPPER[@]}" -CFLAGS -DFNXG_RITARDO & wait
run broken "$W/broken.sv" "${WRAPPER[@]:1}" & run mute "$W/mute.sv" "${WRAPPER[@]:1}" & wait
[ "$2" = big ] && run input "$W/input.sv" "${WRAPPER[@]:1}"
want=$(cd "$F1" && "$PY" -c 'import sys; sys.path[:0] = [".", "fnxir", "banco"]; import prova_rocket as p; print(f"{p.controllo_atteso():08x}")')
[[ $want =~ ^[0-9a-f]{8}$ ]] || die "the value of the test program could not be computed"
for n in $RUNS; do
  [ "$(cat "$W/$n.exit")" = 0 ] && [ -s "$W/$n.cycles" ] && [ -s "$W/chip.cycles" ] || { echo "$n: DID NOT RUN"; e=1; continue; }
  d=$(diff "$W/chip.cycles" "$W/$n.cycles" | grep -c '^<')
  echo "$n: $(wc -l < "$W/$n.cycles") cycles, $d with another hash than the chip, $(cut -c1-6 "$W/$n.seconds") s, runs of the program with the right value $(grep -c "^run .*value $want" "$W/$n.log"); $(grep -h '^G4' "$W/$n.log")"
  case $n in
    late|mute|input) [ "$d" -gt 0 ] || { echo "$n: not found"; e=1; };;
    broken) x=$(diff "$W/chip.cycles" "$W/broken.cycles" | sed -n 's/^< \([0-9]*\) .*/\1/p' | tr '\n' ' '); echo "broken: cycles that differ: $(echo "$x" | cut -c1-60)"
            [ "$x" = "2999 3000 " ] || [ "$x" = "3000 3001 " ] || { echo "$n: not found, or not in that cycle alone"; e=1; };;
    *) cmp -s "$W/chip.cycles" "$W/$n.cycles" && [ "$(wc -l < "$W/$n.cycles")" -gt 20000 ] && [ "$(grep -c "^run .*value $want" "$W/$n.log")" -eq 2 ] || { echo "$n: WRONG"; e=1; };;
  esac
done
grep -h '^bits' "$W/chip.log"
"$PY" -I "$HERE/prova_ingressi.py" "$W/src/chip_sync.sv" "$W/inputs" "$2" || e=1
echo "exit $e"; exit $e
