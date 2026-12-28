#!/bin/bash
# lr10 for 8 FPGAs of 306 cores and the lane, with the exchange that the circuit wants (2,600 cycles): with the instructions of today or with the step, one seed, and the
# deadlines looked for with `--more-aims`. The lines "TRIED" say what every deadline gave: the first ones, up to part 0.75, are the search as it was.
# The chip has no license: every machine downloads it and builds it; only numbers and fingerprints come out. To be run on a free standard machine, about an hour.
# Usage: bash lr10.sh SEED rich|today
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); R=$HERE/..; LAB=$HERE/../..; seed=$1 kind=$2; case $kind in rich) more=;; today) more=--today;; *) echo "rich or today, not $kind"; exit 2;; esac
export W=${W:-$HOME/lr10} DEMO=${DEMO:-$HOME/demo}; export FERMO=$W/pinned; mkdir -p "$W"
if [ -n "${GITHUB_ACTIONS:-}" ]; then                         # as in multi-fpga-lr10.yml: disk, swap, and the path of the Python that convert.sh uses
  sudo rm -rf /usr/share/dotnet /usr/local/lib/android /opt/ghc /opt/hostedtoolcache/CodeQL; sudo apt-get install -y -q clang lld llvm make g++ perl numactl > "$W/apt.log" 2>&1
  [ -x /usr/bin/python3.11 ] || sudo ln -s "$(ls -d /opt/hostedtoolcache/Python/3.11.*/x64/bin/python3.11 | tail -1)" /usr/bin/python3.11; /usr/bin/python3.11 --version
  sudo fallocate -l 24G /swap-fnx && sudo chmod 600 /swap-fnx && sudo mkswap -q /swap-fnx && sudo swapon /swap-fnx
fi
[ -d "$DEMO" ] || { git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"; git -C "$DEMO" checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037; }
LIMIT=14 bash "$LAB/lr10-program/convert.sh" BigRocket10x10CoreMeshConfig "$W/10x10" | grep -v AVVISO | cut -c1-300
sha256sum "$W/10x10/chip.fnx" | grep -q ^219896a3 || { echo "another chip"; exit 1; }
date -u; python3 -B "$LAB/multi-fpga/github/split.py" words 1 "$W/10x10/chip.fnx" "$W/split.json"; sha256sum "$W/split.json" | grep ^bfb3fb4a
date -u; python3 -B "$R/rich_compile.py" "$W/10x10/chip.fnx" --fpgas 8 --partition "$W/split.json" --torus 18x17 --lane --memories-every 4 --seeds "$seed" --L 5 --exchange 2600 --transport 2032 \
  --levels 3 --processes 2 --work "$W/work" --out "$W/$kind" --more-aims $more > "$W/$kind.log" 2>&1 || { tail -20 "$W/$kind.log" | cut -c1-1500; exit 1; }
grep -v '^{' "$W/$kind.log" | cut -c1-600
python3 -I - "$W/$kind.report.json" "$kind" "$seed" <<'P'
import json, sys
r = json.load(open(sys.argv[1]))
for t in r['tried']:
    print('TRIED', *sys.argv[2:], json.dumps(t))
print('RESULT', *sys.argv[2:], json.dumps({k: v for k, v in r.items() if k not in ('tried', 'deadlines')}))
P
date -u; python3 -B "$R/rich_model.py" "$W/10x10/chip.fnx" "$W/$kind" --cycles 30 --seed "$seed" --every 10
date -u
