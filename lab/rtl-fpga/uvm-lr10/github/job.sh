#!/bin/bash
# One job of run.txt on a free standard machine. The chip has no license: every machine downloads it and builds it; only numbers, counts and fingerprints come out.
#   cycles AGENTS lane|none SEEDS...     lr10 with the logic for that many agents, compiled and checked against the chip: one line "RESULT ..." for each seed
#   near AGENTS lane|none EXCHANGES SEEDS...     the same on the chip of near.py, one program for each seed and exchange (EXCHANGES: with commas, 1919,2240)
#   like AGENTS lane|none EXCHANGES SEEDS...     as near, with the partition of the chip alone and the packet logic beside what it watches (split_like.py)
#   runs good|faulty lane|none AGENTS    chip of 6 cores attached to UVM: the seeds 1 2 3 of the good chip, or the 7 faults, against today's bench (check.sh of uvm-attach)
#   links lane|none old|new              the faults of the link, with 8 agents
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); U=$HERE/..; LAB=$U/..; W=${W:?}; mkdir -p "$W"
export FNX_STRUMENTI=${FNX_STRUMENTI:?} DEST=$FNX_STRUMENTI DEMO=${DEMO:?}
bash "$LAB/installa.sh" > "$W/tools.log" 2>&1 || { tail -20 "$W/tools.log"; exit 1; }
[ -d "$FNX_STRUMENTI/venv-o8" ] || { python3.13 -m venv "$FNX_STRUMENTI/venv-o8"; "$FNX_STRUMENTI/venv-o8/bin/pip" -q install --only-binary :all: kahypar==1.3.7 numpy==2.2.6; }
[ -d "$DEMO" ] || { git clone -q https://github.com/epfl-vlsc/parendi-paperspace-demo "$DEMO"; git -C "$DEMO" checkout -q 46cb8a77c078a2ff19369894f2f8b80c55cd0037; }
source "$U/pinned.sh"; source "$FNX_STRUMENTI/ambiente.sh"; what=$1; shift
date -u
case $what in
  cycles|near|like) agents=$1 kind=$2 exchanges=1919; shift 2; [ "$what" = cycles ] || { exchanges=$1; shift; }; LAB10=BigRocket10x10CoreMeshConfig
    if [ "$agents" = 0 ]; then LIMIT=14 bash "$LAB/lr10-program/convert.sh" $LAB10 "$W/c" | grep -v AVVISO | cut -c1-300; sha256sum "$W/c/chip.fnx" | grep -q ^219896a3 || { echo "another chip"; exit 1; }
    else bash "$U/chip.sh" $LAB10 "$W/c" $((agents > 2 ? agents - 2 : 0)); fi
    C=$W/c; [ "$what" = cycles ] || { C=$W/near; "$FNX_STRUMENTI/venv-o8/bin/python" -B "$U/near.py" "$W/c" "$C"; }
    [ "$what" != like ] || { xz -dc "$LAB/speed-ideas/results/split-words.json.xz" > "$W/alone.json"; sha256sum "$W/alone.json" | grep -q ^bfb3fb4aef28b5b6     # words-1, the partition of the programs already measured
      "$FNX_STRUMENTI/venv-o8/bin/python" -B "$U/split_like.py" "$W/alone.json" "$C/trim.fnx" "$C/split-trim.json"; }
    for x in ${exchanges//,/ }; do for s in "$@"; do date -u; EXCHANGE=$x bash "$U/cycles.sh" "$C" "$agents" "$s" "$kind" "$W/cycles-$x.csv"; echo "RESULT $what $x $(tail -1 "$W/cycles-$x.csv")"; done; done;;
  runs|links) [ "$what" = runs ] && sort=$1 kind=$2 more=$3 || { sort=good kind=$1 more=$2; }
    F=; [ "$sort" = good ] || F=faulty
    bash "$U/six.sh" "$W/six" $F "$kind"
    if [ "$what" = runs ]; then
      for x in $([ -n "$F" ] && echo 1 2 3 4 5 6 7 || echo 1 2 3); do [ -n "$F" ] && echo "$more 1 $x" || echo "$more $x -"; done \
        | PAR=2 THREADS=1 LIMIT=9000 bash "$BASE/uvm-attach/check.sh" "$W/six/$sort/p-$kind" "$W/six/bin" "$W/six/uvm" "$W/six/$sort/both" "$W/six/p6.hex" "$W/result.txt" && rc=0 || rc=$?
    else
      echo "8 1 -" | THREADS=2 LIMIT=9000 WORK=$W/ops bash "$BASE/uvm-attach/check.sh" "$W/six/good/p-$kind" "$W/six/bin" "$W/six/uvm" "$W/six/good/both" "$W/six/p6.hex" "$W/stim.txt"
      PAR=3 bash "$W/six/stage/uvm-ring-sum/link_faults.sh" "$W/six/good/p-$kind" "$W/six/bin" "$W/six/uvm" "$W/six/p6.hex" "$W/ops/a8_s1_fgood.stim" "$W/result.txt" "$more" && rc=0 || rc=$?
    fi
    cut -c1-600 "$W/result.txt"; date -u; exit $rc;;
  *) echo "unknown job"; exit 2;;
esac
date -u
