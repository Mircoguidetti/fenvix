#!/bin/bash
# FnxTop (harness.py) to FNX-IR, with the converter of lr10-fnxir (converti_lr10.py, code pinned at 8581e1fc) and the same
# definitions as its prepara.sh. Prints size, time, peak memory and fingerprint.
# Usage: bash convert.sh CONFIG OUT       e.g. BigRocket3x3CoreMeshConfig /tmp/lr10p/3x3     -> OUT/src, OUT/chip.fnx
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; DEMO=${DEMO:-/home/claude/ext/demo}
export FERMO=${FERMO:-/tmp/lr10p/pinned}
[ "$(git -C "$DEMO" rev-parse HEAD)" = 46cb8a77c078a2ff19369894f2f8b80c55cd0037 ]
[ -d "$FERMO/lab" ] || { mkdir -p "$FERMO"; git -C "$HERE/../../.." archive 8581e1fc lab/rtl-fpga | tar x -C "$FERMO"; }
rm -rf "$2/src"; mkdir -p "$2"; python3 -I "$HERE/harness.py" "$DEMO" "$1" "$2/src"
source "$S/ambiente.sh"
python3 "$FERMO/lab/rtl-fpga/fase1/rocket/misura_albero.py" --tetto "${LIMIT:-10.7}" \
  /usr/bin/python3.11 -I "$HERE/../lr10-fnxir/converti_lr10.py" verilog --top FnxTop -DPRINTF_COND=0 -DSTOP_COND=0 \
  -DASSERT_VERBOSE_COND=0 "$2"/src/*.sv "$2"/src/*.top.mems.v -o "$2/chip.fnx" > "$2/convert.log" 2>&1 && code=0 || code=$?
grep -v "  AVVISO:" "$2/convert.log" | cut -c1-600; echo "warnings: $(grep -c "  AVVISO:" "$2/convert.log" || true)"
[ $code = 0 ] && sha256sum "$2/chip.fnx"; exit $code
