#!/bin/bash
# Prende i file di AWS che servono al top F2 della CL (fase 3, P9) al commit fissato e controlla gli sha256. Non li
# modifica. È lo stesso commit della 3a (lab/rtl-fpga/fase3a/banco/prendi_aws.sh), con altri file.
# Uso: bash prendi_aws_cl.sh [cartella]   (predefinita: /home/claude/ext/aws-fpga-f3). Stampa la cartella.
set -euo pipefail
DEST=${1:-/home/claude/ext/aws-fpga-f3}
COMMIT=c0671419010779e0ebcc136987ba2c8fd167b063      # aws/aws-fpga ramo f2, letto il 21/12/2026
if [ ! -d "$DEST/.git" ]; then
  git clone -q --filter=blob:none --sparse https://github.com/aws/aws-fpga.git "$DEST" >&2
fi
git -C "$DEST" fetch -q origin "$COMMIT" 2>/dev/null || true
git -C "$DEST" sparse-checkout add hdk/common/shell_stable/design/interfaces hdk/common/shell_stable/design/sh_ddr \
  hdk/cl/examples/CL_TEMPLATE/design hdk/docs >&2
git -C "$DEST" checkout -q "$COMMIT"
cd "$DEST"
sha256sum -c --quiet - >&2 <<SUM
d400554f98e130dc34e9ba231b566b3a8fc12d6282a2e328e8fe4a2a8262c025  hdk/common/shell_stable/design/interfaces/cl_ports.vh
b7f88a8af4e4916ecf66c8104634c8992de0ffd0706030c20426ba308e93e6e1  hdk/cl/examples/CL_TEMPLATE/design/cl_id_defines.vh
5c92c178b6591c16129a24e13c2078afb5dfa20cef8a0214f7eace43fe422556  hdk/cl/examples/CL_TEMPLATE/design/CL_TEMPLATE.sv
2d3e9db860a0a6cc432f6ab331abe054c703345a337b1b568950fb03b1ffcfd6  hdk/common/shell_stable/design/sh_ddr/sh_ddr.stub.sv
SUM
echo "$DEST"
