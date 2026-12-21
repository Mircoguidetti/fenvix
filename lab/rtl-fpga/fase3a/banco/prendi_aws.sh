#!/bin/bash
# Prende i 4 file di AWS usati dal banco, al commit fissato, e controlla che siano quelli (sha256). Non li modifica.
# Uso: bash prendi_aws.sh [cartella]   (predefinita: /home/claude/ext/aws-fpga). Stampa la cartella.
set -euo pipefail
DEST=${1:-/home/claude/ext/aws-fpga}
COMMIT=c0671419010779e0ebcc136987ba2c8fd167b063      # aws/aws-fpga ramo f2, letto il 21/12/2026
if [ ! -d "$DEST/.git" ]; then
  git clone -q --filter=blob:none --sparse https://github.com/aws/aws-fpga.git "$DEST" >&2
fi
git -C "$DEST" fetch -q origin "$COMMIT" 2>/dev/null || true
git -C "$DEST" sparse-checkout add hdk/cl/examples/cl_dram_hbm_dma/design hdk/common/lib >&2
git -C "$DEST" checkout -q "$COMMIT"
cd "$DEST"
sha256sum -c --quiet - >&2 <<SUM
8d3fa9185094bf6d39ec5f1d4aa722bc32c629c8ec52f5017123a7477eb13db3  hdk/cl/examples/cl_dram_hbm_dma/design/cl_tst.sv
d796cd4d3d684cefc5c6f360f41f87b0acbb46bcb109a25947479dbf8cfc4c39  hdk/common/lib/flop_fifo.sv
ee8326e5df9f5619faaba9166b9482119a4ed2bbc4d8d8262bdad33fdde21b48  hdk/common/lib/bram_2rw.sv
07875b8b327276319ac2e1c00910295989029a8a3d7a43f06d72bc171540cdb2  hdk/common/lib/bram_1w1r.sv
SUM
echo "$DEST"
