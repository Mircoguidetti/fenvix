#!/bin/bash
# What the other scripts need, once ../installa.sh has run: the published chip, a Python with kahypar and numpy, the engine. Everything outside the repository, in W.
# Usage: source env.sh; bash setup.sh
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); source "$HERE/env.sh"
[ -d "$DEMO" ] || { git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"; git -C "$DEMO" checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037; }
[ -x "$S/venv-o8/bin/python" ] || { python3.13 -m venv "$S/venv-o8"; "$S/venv-o8/bin/pip" -q install --only-binary :all: kahypar==1.3.7 numpy==2.2.6; }
g++ -std=c++17 -O3 -march=native -Wall -Wextra -Werror -pthread "$HERE/run_v4.cpp" -o "$W/run_v4"
echo "ready in $W"
