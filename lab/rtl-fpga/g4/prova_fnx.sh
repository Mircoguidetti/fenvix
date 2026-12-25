#!/bin/bash
# genera.py with --fnx and --verilog on a small chip with an `assert`: the FNX-IR has none (as one from FIRRTL), so it must
# stop and name it; with --accetta-rapporto it goes on, with the line in the report and at the top of the wrapper. The same
# chip without the assert: it must stop only when the report of the converter is missing.
# Usage: bash prova_fnx.sh WORK
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); mkdir -p "$1"; W=$(cd "$1" && pwd)
S=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$S/ambiente.sh"; PY=$S/venv/bin/python; e=0
chip() { printf 'module four (input clk, input [3:0] x, output reg [3:0] q);\n  always @(posedge clk) begin q <= x; %s end\nendmodule\n' "$1"; }
chip "" > "$W/plain.sv"; chip "assert (x != 5);" > "$W/assert.sv"; echo '{"scartate": {}, "avvisi": []}' > "$W/report.json"
g() { local n=$1; shift; "$PY" -I "$HERE/../g1-g2/genera.py" --top four -o "$W/$n" --senza-confronto "$@" > "$W/$n.log" 2>&1; }
says() { grep -q "$2" "$1" && echo "ok: $3" || { echo "NOT AS EXPECTED: $3 ($1)"; e=1; }; }
g base --verilog "$W/plain.sv" || { cat "$W/base.log"; exit 1; }
F=(--fnx "$W/base/four.fnx")
g plain "${F[@]}" --verilog "$W/plain.sv" --rapporto "$W/report.json" || { echo "NOT AS EXPECTED: the chip without assert"; e=1; }
g none "${F[@]}" --verilog "$W/plain.sv" && e=1; says "$W/none.log" "without --rapporto" "stops without the report of the converter"
g stop "${F[@]}" --verilog "$W/assert.sv" --rapporto "$W/report.json" && e=1; says "$W/stop.log" "four: DISPLAY x1, STOP x1" "stops on the assert"
chip 'if (x == 5) $writememh("o.hex", mm);' | sed 's/^  always/  reg [3:0] mm [0:3];\n  always/' > "$W/write.sv"
g write "${F[@]}" --verilog "$W/write.sv" --rapporto "$W/report.json" && e=1; says "$W/write.log" "four: WRITEMEM x1" "stops on \$writememh"
chip 'if (x == 5) hook(3);' | sed 's/^  always/  import "DPI-C" task hook(input int a);\n  always/' > "$W/dpi.sv"
g dpi "${F[@]}" --verilog "$W/dpi.sv" --rapporto "$W/report.json" && e=1; says "$W/dpi.log" "four: DPI import x1" "stops on a C function"
echo '{}' > "$W/empty.json"
g empty "${F[@]}" --verilog "$W/plain.sv" --rapporto "$W/empty.json" && e=1; says "$W/empty.log" "not a report" "stops on an empty report"
g accept "${F[@]}" --verilog "$W/assert.sv" --rapporto "$W/report.json" --accetta-rapporto || e=1
says "$W/accept/guscio_four.sv" "^// ATTENZIONE.*four: DISPLAY x1, STOP x1" "accepted: at the top of the wrapper"
says "$W/accept/guscio_four.txt" "ACCETTATO.*four: DISPLAY x1, STOP x1" "accepted: in the report"
echo "exit $e"; exit $e
