#!/bin/bash
# What the other scripts need, once ../installa.sh has run: the published chip, a Python with kahypar and numpy, the compiler at its
# commit, the two engine programs. Nothing is downloaded or built twice. Everything outside the repository, in W.
# The compiler also needs docs/rtl-fpga/contratti (isa.csv): lr10-program/compile.sh takes only lab/rtl-fpga from git, and with an empty
# folder it stops at the end. Here the folder is filled first, and compile.sh uses it.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); S=${FNX_STRUMENTI:-/home/claude/strumenti}; DEMO=${DEMO:-/home/claude/ext/demo}; W=${W:-/tmp/lr10p}
C=46cb8a77c078a2ff19369894f2f8b80c55cd0037; V4=a5e90ee0
mkdir -p "$W"
[ -d "$DEMO" ] || { git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"; git -C "$DEMO" checkout -q $C; }
[ "$(git -C "$DEMO" rev-parse HEAD)" = $C ]
[ -x "$S/venv-o8/bin/python" ] || { python3 -m venv "$S/venv-o8"; "$S/venv-o8/bin/pip" -q install --only-binary :all: kahypar==1.3.7 numpy==2.2.6; }
[ -f "$W/v4/docs/rtl-fpga/contratti/isa.csv" ] || { mkdir -p "$W/v4"; git -C "$HERE/../../.." archive $V4 lab/rtl-fpga docs/rtl-fpga/contratti | tar x -C "$W/v4"; }
[ "$W/run_model" -nt "$HERE/../lr10-program/run_model.cpp" ] || g++ -std=c++17 -O3 -march=native -Wall -pthread "$HERE/../lr10-program/run_model.cpp" -o "$W/run_model"
[ "$W/run_states" -nt "$HERE/run_states.cpp" ] || g++ -std=c++17 -O3 -march=native -Wall -Wno-unused-function -pthread "$HERE/run_states.cpp" -o "$W/run_states"
echo "ready in $W"
