#!/bin/bash
# lr10-fnxir: gli stessi passi di luce-giro4/rocket/prepara_rocket.sh (che resta com'è: involucro.py, plusarg_stub.v e le
# stesse approssimazioni), ma la conversione è converti_lr10.py, che non scioglie le memorie con più porte.
# Uso: FERMO=... DEMO=... bash prepara.sh CONFIG CARTELLA      (lo lancia converti.sh)
set -euo pipefail
QUI=$(cd "$(dirname "$0")" && pwd); CFG=$1; OUT=$2; S=${FNX_STRUMENTI:-/home/claude/strumenti}
R=$FERMO/lab/rtl-fpga/luce-giro4/rocket; C=46cb8a77c078a2ff19369894f2f8b80c55cd0037
[ -d "$DEMO" ] || git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"
[ "$(git -C "$DEMO" rev-parse HEAD)" = $C ] || git -C "$DEMO" checkout -q $C
mkdir -p "$OUT/src" && rm -f "$OUT"/src/*
cp "$DEMO/workloads/src/rocket/$CFG"/*.sv "$DEMO/workloads/src/rocket/$CFG"/*top.mems.v "$OUT/src/"
n=$( (grep -l "posedge clock or posedge reset" "$OUT"/src/* || true) | wc -l)
sed -i 's/always @(posedge clock or posedge reset)/always @(posedge clock)/' "$OUT"/src/*
echo "$CFG: file con reset asincrono resi sincroni: $n" > "$OUT/prepara.txt"
python3 -I "$R/involucro.py" "$OUT/src/DigitalTop.sv" > "$OUT/src/fnx_top.sv"
source "$S/ambiente.sh"
/usr/bin/python3.11 -I "$QUI/converti_lr10.py" verilog --top FnxTop -DPRINTF_COND=0 -DSTOP_COND=0 -DASSERT_VERBOSE_COND=0 \
  "$OUT"/src/*.sv "$R/plusarg_stub.v" "$OUT"/src/*top.mems.v -o "$OUT/dt.fnx"
sha256sum "$OUT/dt.fnx" >> "$OUT/prepara.txt"
