#!/bin/bash
# K1 from scratch, in a new folder outside the branch: files at the chosen commit, generated shell (1 and 2 FPGAs), engine
# model, cocotb 2.0.1, builds, proofs and counterproofs. Exit code 0 only if everything is as expected.
# Usage: bash lab/rtl-fpga/installa.sh   then   [OMIT=output,output] bash lab/rtl-fpga/cocotb-k1/rerun.sh NEW_FOLDER [COMMIT]
# COMMIT is where g1-g2, fase1, fase2 and contratti come from (default: the one K1 was written for). OMIT is what goes in
# genera.py --senza: by default the five mem_la_*; once the shell gives them, OMIT= (empty).
# 14 minutes on 4 cores.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(git -C "$HERE" rev-parse --show-toplevel)
[ $# -ge 1 ] || { sed -n 4p "$0"; exit 2; }
[ ! -e "$1" ] || { echo "$1 already exists"; exit 1; }
COMMIT=$(git -C "$REPO" rev-parse --verify "${2:-6db27969}^{commit}")
export OMIT=${OMIT-mem_la_read,mem_la_write,mem_la_addr,mem_la_wdata,mem_la_wstrb}
mkdir -p "$1/repo" "$1/work"; TOP=$(cd "$1" && pwd); W=$TOP/work
export FNX_STRUMENTI=${FNX_STRUMENTI:-/home/claude/strumenti}
source "$FNX_STRUMENTI/ambiente.sh"
PY=$FNX_STRUMENTI/venv/bin/python

git -C "$REPO" archive "$COMMIT" lab/rtl-fpga/g1-g2 lab/rtl-fpga/fase1 lab/rtl-fpga/fase2 docs/rtl-fpga/contratti | tar x -C "$TOP/repo"
LAB=$TOP/repo/lab/rtl-fpga; G12=$LAB/g1-g2
jobs=()
for n in 1 2; do
  "$PY" -I "$G12/genera.py" --top picorv32 --verilog "$FNX_STRUMENTI/src-picorv32/picorv32.v" -o "$W/gen$n" \
    ${OMIT:+--senza "$OMIT"} --F $n > "$W/generate-$n.log" 2>&1 & jobs+=($!)
done
bash "$LAB/fase1/banco/firmware/compila.sh" "$W/fw" > "$W/firmware.log" 2>&1
"$PY" -I "$G12/esadecimale.py" "$W/fw/firmware.bin" "$W/firmware.hex"
MODEL=$LAB/fase2/modello/motore.cpp
g++ -std=c++17 -O2 -shared -fPIC -DSORGENTE_SHA="\"$(sha256sum "$MODEL" | cut -d' ' -f1)\"" "$MODEL" -o "$W/libmotore.so"
python3 -m venv "$TOP/venv"
"$TOP/venv/bin/pip" -q install --only-binary :all: cocotb==2.0.1 find_libpython==0.5.1
for j in "${jobs[@]}"; do wait "$j" || { cat "$W"/generate-*.log; echo "genera.py stopped"; exit 1; }; done

export PYTHONDONTWRITEBYTECODE=1
"$TOP/venv/bin/python" "$HERE/k1.py" build "$W" "$G12"
"$TOP/venv/bin/python" "$HERE/k1.py" run "$W" "$G12"
{ verilator --version; "$TOP/venv/bin/python" --version; "$TOP/venv/bin/pip" freeze; sha256sum "$W"/gen?/picorv32.fnxm | sed "s#$W/##"; } > "$W/versions.txt"
"$TOP/venv/bin/python" "$HERE/k1.py" judge "$W" "$COMMIT"
