#!/bin/bash
# Limiti di --savable in Verilator (MISURATO il 22/12/2026 con la 5.054). Uso: savable.sh <programma verilator>
set -u
V=${1:?serve il percorso di verilator}
D=$(mktemp -d); trap 'rm -rf "$D"' EXIT; cd "$D" || exit 1
printf 'module t(input clk, output reg [7:0] q); always @(posedge clk) q <= q + 1; endmodule\n' > t.v
printf 'module u; class C; int a; endclass\n C c; initial begin c = new; c.a = 1; $finish; end endmodule\n' > u.sv
"$V" --version
prova() { echo "== $1"; shift; "$V" --cc --savable "$@" --Mdir o > log 2>&1 && echo "accettato" || grep -m1 Unsupported log; }
prova "solo --savable" t.v
prova "con --threads 4" --threads 4 t.v
prova "con --timing" --timing t.v
prova "con --coverage" --coverage t.v
prova "banco con una classe SystemVerilog" --no-timing u.sv
