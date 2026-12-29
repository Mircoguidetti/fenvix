#!/bin/bash
# The solver of solver.py, already compiled and with a fixed version, in a folder of its own ($FNX_STRUMENTI/python): nothing is installed in the system.
set -euo pipefail
to="$FNX_STRUMENTI/python"
[[ -d "$to/bitwuzla-0.11.1.dist-info" ]] || python3 -m pip install -q --no-deps --only-binary :all: --target "$to" bitwuzla==0.11.1
python3 -c "import sys; sys.path.append(sys.argv[1]); import bitwuzla" "$to"
