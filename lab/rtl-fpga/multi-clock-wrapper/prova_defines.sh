#!/bin/bash
# genera.py -D: the wrapper is the one made with a file of `define in front of the chip (as uvm-bench-wrapper/chips.sh did), and a bench
# built without the macro, or with another value, stops. Usage: bash prova_defines.sh NEW_FOLDER
HERE=$(cd "$(dirname "$0")" && pwd); G=$HERE/../g1-g2; mkdir "$1" || exit 2; W=$(cd "$1" && pwd)
export R=$W; bad=0
ok() { if [ "$2" = "$3" ]; then echo "ok: $1"; else echo "WRONG: $1: $2, expected $3"; bad=1; fi; }
C=$HERE/chips/cond.v B=$HERE/chips/cond_tb.v
VLX="-DSTEP=3 -DADD" bash "$G/run_case.sh" same cond "$C" "$B" -DSTEP=3 -DADD > "$W/same.txt"
ok "chip and wrapper, same -D" "$(cmp <(grep ^[0-9] "$W/run-same-rtl.log") <(grep ^[0-9] "$W/run-same-gus.log") && grep -c ^[0-9] "$W/run-same-gus.log")" 22
printf '`define STEP 3\n`define ADD 1\n' > "$W/file.v"
VLX="-DSTEP=3 -DADD" bash "$G/run_case.sh" file cond "$W/file.v $C" "$B" > "$W/file.txt"
# the only difference: the check on the first line, the path of the .fnxm file in the two lines that name it
clean() { sed -E '1s/^(`ifndef [A-Z]+ FNX_GUSCIO_FERMO_the_bench_needs_the_define_[A-Z]+ `endif )+//; s#"[^"]*\.fnxm"#FNXM#; s#gen-(same|file)#gen#g; s#"[^"]*(defines-cond|/file)\.v"#DEFINES#g' "$1"; }
ok "same wrapper as with the file of \`define" "$(diff <(clean "$W/gen-same/guscio_cond.sv") <(clean "$W/gen-file/guscio_cond.sv") | tee "$W/diff.txt" | wc -l)" 0
for x in "less:-DSTEP=3" "none:" "other:-DSTEP=5 -DADD"; do
  cp -r "$W/gen-same" "$W/gen-${x%%:*}"
  VLX="${x#*:}" NOGEN=1 bash "$G/run_case.sh" "${x%%:*}" cond "$C" "$B" > "$W/${x%%:*}.txt"
  ok "a bench with '${x#*:}' stops" "$(grep -c 'gus: does not build' "$W/${x%%:*}.txt")" 1
  grep -m1 FERMO "$W/${x%%:*}.txt" | cut -c1-220
done
"${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python" -I "$G/genera.py" --top cond --verilog "$C" -o "$W/bad" -D 'F(x)=x' > "$W/bad.txt" 2>&1
ok "-D of another form" "$(grep -c 'not of the form NAME' "$W/bad.txt")" 1
printf '`define STEP 5\nmodule cond2(input clk, output reg [7:0] q); always @(posedge clk) q <= q + `STEP; endmodule\n' > "$W/cond2.v"
"${FNX_STRUMENTI:-/home/claude/strumenti}/venv/bin/python" -I "$G/genera.py" --top cond2 --verilog "$W/cond2.v" -o "$W/own" -D STEP=3 > "$W/own.txt" 2>&1
ok "-D of a macro that the chip defines itself" "$(grep -c 'the chip defines or undefines one of them itself' "$W/own.txt")" 1
exit $bad
