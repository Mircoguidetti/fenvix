#!/bin/bash
# How much text circt-verilog prints in 100 s with the options of converti.py (the text before each pass), without keeping
# it: the reason why the converter fills the memory on a chip of the size of Rocket (RISULTATI-g4.md, limit 1).
# Usage: bash misura_testo_convertitore.sh CHIP.sv TOP
S=${FNX_STRUMENTI:-/home/claude/strumenti}; source "$S/ambiente.sh"
timeout 100 "$S/circt/bin/circt-verilog" --ir-moore --mlir-print-debuginfo --mlir-print-ir-before-all --mlir-print-ir-module-scope \
  --mlir-disable-threading --top="$2" "$1" 2>&1 > /dev/null | awk '{ b += length($0) + 1 } /IR Dump Before/ { n++ } END { printf "%d bytes, %d prints\n", b, n }'
echo "exit of circt-verilog: ${PIPESTATUS[0]} (124: not finished in 100 s)"
