#!/bin/bash
# Downloads the sources of the 25 chips and spares at the commits of chips.tsv, and the tools, into CHIPS. Nothing of this goes into the repository.
# Usage: fetch.sh [FOLDER]   (default: all folders).  The two generated chips (rocket64, gemmini) come from rocket_generate.sh, gemmini_generate.sh and generate.py.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
CHIPS=${CHIPS:-/home/claude/chips}; mkdir -p "$CHIPS/tools"; cd "$CHIPS"

get() { # folder address commit
  [ -d "$1/.git" ] || { git init -q "$1"; git -C "$1" remote add origin "$2"; }
  git -C "$1" fetch -q --depth 1 origin "$3"
  git -C "$1" -c advice.detachedHead=false checkout -q "$3"
  echo "$1 $3"
}
tool() { # file address sha256
  [ -f "tools/$1" ] || curl -fsSL -o "tools/$1" "$2"
  echo "$3  tools/$1" | sha256sum -c --quiet
}

want=${1:-}
while read -r folder address; do
  [ -z "$want" ] || [ "$want" = "$folder" ] || continue
  get "$folder" "$address" "$(awk -F'\t' -v a="$address" '$3 == a {print $4}' "$HERE/chips.tsv")"
done <<'LIST'
serv https://github.com/olofk/serv
i2c https://github.com/freecores/i2c
verilog-ethernet https://github.com/alexforencich/verilog-ethernet
ue-riscv https://github.com/ultraembedded/riscv
biriscv https://github.com/ultraembedded/biriscv
darkriscv https://github.com/darklife/darkriscv
tinyriscv https://github.com/liangkangnan/tinyriscv
learn-fpga https://github.com/BrunoLevy/learn-fpga
zipcpu https://github.com/ZipCPU/zipcpu
ibex https://github.com/lowRISC/ibex
cv32e40p https://github.com/openhwgroup/cv32e40p
aes https://github.com/secworks/aes
sha256 https://github.com/secworks/sha256
wb2axip https://github.com/ZipCPU/wb2axip
ternip https://github.com/sifferman/ternip
scr1 https://github.com/syntacore/scr1
hazard3 https://github.com/Wren6991/Hazard3
mor1kx https://github.com/openrisc/mor1kx
core_jpeg https://github.com/ultraembedded/core_jpeg
ethmac https://github.com/freecores/ethmac
ravenoc https://github.com/aignacio/ravenoc
snitch https://github.com/pulp-platform/snitch_cluster
blackparrot https://github.com/black-parrot/black-parrot
core_ddr3 https://github.com/ultraembedded/core_ddr3_controller
sha512 https://github.com/secworks/sha512
sha3 https://github.com/ucb-bar/sha3
openspike https://github.com/sfmth/OpenSpike
picorv32 https://github.com/YosysHQ/picorv32
LIST

if [ -z "$want" ] || [ "$want" = tools ]; then
  tool sv2v.zip https://github.com/zachjs/sv2v/releases/download/v0.0.13/sv2v-Linux.zip 552799a1d76cd177b9b4cc63a3e77823a3d2a6eb4ec006569288abeff28e1ff8
  (cd tools && python3 -c 'import zipfile; zipfile.ZipFile("sv2v.zip").extractall()' && chmod +x sv2v-Linux/sv2v)
  tool bender.tgz https://github.com/pulp-platform/bender/releases/download/v0.28.2/bender-0.28.2-x86_64-linux-gnu-ubuntu22.04.tar.gz 3005eeda7482746681293b9a83870575313d6901467eaadcae452823b381b773
  mkdir -p tools/bender && tar xzf tools/bender.tgz -C tools/bender
  # Yosys 0.60, native build: the same numbers as yowasp-yosys 0.60.0.0.post1055 (results/readers.tsv) without the memory limits of the wasm one
  tool oss-cad.tgz https://github.com/YosysHQ/oss-cad-suite-build/releases/download/2025-12-05/oss-cad-suite-linux-x64-20251205.tgz fb7446b1478767add5d64bac3de809148b3069557d3f6ec61f8c86566708f4f8
  tar xzf tools/oss-cad.tgz -C tools oss-cad-suite/bin/yosys oss-cad-suite/bin/yosys-abc oss-cad-suite/libexec oss-cad-suite/lib oss-cad-suite/share/yosys
fi
if [ -z "$want" ] || [ "$want" = ravenoc ]; then
  get bus_arch https://github.com/aignacio/bus_arch_sv_pkg 0e942f0c65bd669ddfc98d03bb3839de1b1da366
  rm -rf ravenoc/bus_arch_sv_pkg; ln -s ../bus_arch ravenoc/bus_arch_sv_pkg
fi
if [ -z "$want" ] || [ "$want" = blackparrot ]; then git -C blackparrot submodule update -q --init --depth 1 external/basejump_stl external/HardFloat; fi
if [ -z "$want" ] || [ "$want" = snitch ]; then (cd snitch && ../tools/bender/bender checkout > /dev/null); fi
