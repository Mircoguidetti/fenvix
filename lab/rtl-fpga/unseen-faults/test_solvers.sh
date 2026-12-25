#!/bin/bash
# The two solvers must fail when they should. Usage: PYTHON=... bash test_solvers.sh FAULTS SEEN      FAULTS: list of the old faults; SEEN: who was seen
# 0. the two counts agree; 1. known answers: the copies (OR of a register with itself) have no effect in both; 2. OR read as AND in the formulas: a seen fault comes out "no
# effect" and verdicts.py stops; 3. MUX sides exchanged in the formulas: states found that make no difference in the engine, check_witnesses.sh stops.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); export W=${W:-/tmp/lr10p}; PYTHON=${PYTHON:-/tmp/z3env/bin/python}; T=$W/test-solvers; mkdir -p "$T"; P=$W/3x3/all.fnxm
both() { # name, list, options
  local n=$1 l=$2; shift 2
  "$PYTHON" "$HERE/fault_effect.py" "$P" "$l" "$T/$n-1" --seconds 30 --jobs 2 "$@" & local a=$!
  "$PYTHON" "$HERE/fault_effect_2.py" "$P" "$l" "$T/$n-2.txt" --seconds 60 --jobs 2 "$@"; wait $a; }
python3 -I - "$P" > "$T/copies.list" <<'EOP'
import random, sys
rows = open(sys.argv[1], encoding='ascii').read().split('\n')
ops = next(r for r in rows if r.startswith('OPS ')).split()[2:]
first = next(i for i, r in enumerate(rows) if r.startswith('E ')) + 1
same = [i - first for i in range(first, first + int(rows[first - 1].split()[1])) if (x := rows[i].split()) and ops[int(x[2])] == 'OR' and x[4] == x[5]]
for n, i in enumerate(sorted(random.Random(5).sample(same, 6))):
    print(f'5-{n} {i} op=AND')
EOP
python3 -I - "$HERE" "$T" <<'EOP'
# 0. the two counts on 100 made-up lists, in both ways of writing SEEN
import random, re, subprocess, sys
here, t = sys.argv[1:]
r = random.Random(3)
for k in range(100):
    names = [f'{r.randrange(1, 30)}-{i}' for i in range(r.randrange(1, 40))]
    kind = {x: r.choice(('none', 'seen', 'hidden', 'silent')) for x in names}
    one = {x: 'NO EFFECT' if kind[x] == 'none' else 'UNKNOWN' if kind[x] == 'silent' else 'EFFECT' for x in names}
    open(f'{t}/list', 'w').write(''.join(f'{x} 1 op=OR\n' for x in names))
    for i in '12':
        open(f'{t}/a{i}', 'w').write(''.join(f'{x} {one[x]}: made up\n' for x in names))
    open(f'{t}/s', 'w').write(''.join(f'{x} ' + ('NOT SEEN' if kind[x] != 'seen' else r.choice(('SEEN, first at state 3', 'SEEN by short'))) + '\n' for x in names))
    args = [f'{t}/list', f'{t}/a1', f'{t}/a2', f'{t}/s']
    a = subprocess.run([sys.executable, '-I', f'{here}/verdicts.py', *args], capture_output=True, text=True).stdout
    b = subprocess.run(['awk', '-f', f'{here}/verdicts.awk', *args], capture_output=True, text=True).stdout
    want = [sum(y == z for y in kind.values()) for z in ('seen', 'none')]
    x, y = re.search(r'(\d+) no effect, (\d+) seen, ', a), re.search(r'(\d+) without effect, (\d+) seen, ', b)
    if not x or not y or [int(x[2]), int(x[1])] != want or [int(y[2]), int(y[1])] != want:
        sys.exit(f'the two counts are wrong on list {k}: {want}\n{a}\n{b}')
print('ok: verdicts.py and verdicts.awk give the right count on 100 made-up lists')
EOP
both copies "$T/copies.list"
[ "$(cat "$T"/copies-1.txt "$T"/copies-2.txt | grep -c " NO EFFECT: ")" = 12 ] || { echo "a copy with an effect"; exit 1; }
echo "ok: 6 copies, no effect in both ways"
awk '/op=AND/ && ++n <= 6' <(grep -wFf <(awk '$2 ~ /^SEEN,?$/ {print $1}' "$2") "$1") > "$T/or.list"
awk '/ a=/ && ++n <= 8' <(grep -wFf <(awk '$2 ~ /^SEEN,?$/ {print $1}' "$2") "$1") > "$T/mux.list"
both or "$T/or.list" --break or
if python3 -I "$HERE/verdicts.py" "$T/or.list" "$T/or-1.txt" "$T/or-2.txt" "$2" > "$T/or.said"; then echo "OR read as AND and nobody noticed"; exit 1; fi
grep -q 'and "no effect"' "$T/or.said" || { echo "verdicts.py stopped for another reason"; exit 1; }
[ -s "$T/or.list" ] && [ -s "$T/mux.list" ]
for i in 1 2; do grep -q " NO EFFECT: " "$T/or-$i.txt" || { echo "way $i: the error on purpose changed nothing"; exit 1; }; done
echo "ok: OR read as AND, stopped: $(grep -c 'and "no effect"' "$T/or.said") seen faults come out without effect"
both mux "$T/mux.list" --break mux
if bash "$HERE/check_witnesses.sh" "$T/mux.list" "$T/mux-1" "$T/mux.shown" > "$T/mux.said"; then echo "MUX sides exchanged and nobody noticed"; exit 1; fi
grep -q " WRONG: good 0 EQUAL.*; faulty 0" "$T/mux.shown" || { echo "it stopped for another reason"; cat "$T/mux.said"; exit 1; }
echo "ok: MUX sides exchanged, stopped: $(tail -1 "$T/mux.said")"
