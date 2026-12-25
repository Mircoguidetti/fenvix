#!/bin/bash
# hard_states must be right, and must fail when it should. On the 3x3, about 4 minutes with 4 CPUs.
# Usage: bash test_hard_states.sh      after lr10-all-cores/build_3x3.sh and one run of hard_states.sh (which builds the program)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); W=${W:-/tmp/lr10p}; S=${FNX_STRUMENTI:-/home/claude/strumenti}; T=$W/test-hard; rm -rf "$T"; mkdir -p "$T"
P=$W/3x3/all.fnxm; C=$W/3x3/all.lavoro/chip.fnx; H=$W/hard_states; L=$HERE/results/training.list
interpreter() { "$S/venv-o8/bin/python" "$HERE/check_interpreter.py" "$W/v4/lab/rtl-fpga" "$C" "$1"; }
fail() { echo "FAILED: $*"; exit 1; }
wrong() { # name, file, sed expression: a copy of the program with one error on purpose
  mkdir -p "$T/$1/unseen-faults"; ln -sfn "$(readlink -f "$HERE/../lr10-program")" "$T/$1/lr10-program"; ln -sfn "$(readlink -f "$HERE/../fase3")" "$T/$1/fase3"
  cp "$HERE"/*.h "$HERE"/*.cpp "$T/$1/unseen-faults/"; sed -i "$3" "$T/$1/unseen-faults/$2"
  ! cmp -s "$HERE/$2" "$T/$1/unseen-faults/$2" || fail "$1: the error on purpose is not there"
  g++ -std=c++17 -O3 -march=native -w -pthread "$T/$1/unseen-faults/hard_states.cpp" -o "$T/$1/run"; }
wrong ult chip.h 's/case ULT: y = p < q; break;/case ULT: y = p <= q; break;/' & a=$!
wrong shift chip.h 's/case SHL: y = q < w ? (p << q)/case SHL: y = q < w ? (p << (q ^ 1))/' & b=$!
wrong borrow cone.h 's/case SUB: return (r(0) - r(1)) \& 0x1ffff;/case SUB: return (r(0) - r(1)) \& 0xffff;/' & c=$!
wrong or cone.h 's/case OR_: return r(0) | r(1);/case OR_: return r(0);/' & d=$!
wait $a; wait $b; wait $c; wait $d

# 1. chip.h is the interpreter of the project
"$H" "$P" "$C" --states 25 --style paths:1000 --seed 9 --write "$T/paths.bin" > "$T/1a" & a=$!
"$H" "$P" "$C" --states 25 --style uniform --seed 9 --write "$T/uniform.bin" > "$T/1b" & b=$!
wait $a; wait $b
interpreter "$T/paths.bin" & a=$!; interpreter "$T/uniform.bin" & b=$!; wait $a; wait $b
# 2. with one wrong operation the interpreter and the engine both say so
for n in ult shift; do
  "$T/$n/run" "$P" "$C" --states 3 --style paths:1000 --write "$T/$n.bin" > "$T/2$n" && fail "$n: the engine agrees with a wrong chip.h" || x=$?
  [ $x = 1 ] && grep -q "^DIFFERENT without faults" "$T/2$n" || fail "$n: it stopped for another reason"
  interpreter "$T/$n.bin" > "$T/2i" 2>&1 && fail "$n: the interpreter agrees with a wrong chip.h" || true
  grep -q "^DIFFERENT: state" "$T/2i" || fail "$n: the interpreter stopped for another reason"
  echo "ok: chip.h with a wrong $n is found by the engine and by the interpreter"
done
# 3. a compiled program with a fault is not equal; a cut one is not compared
python3 -I "$HERE/pick_faults.py" "$P" --one "$(grep -m1 "^$(awk '/ SEEN, first at state 0:/ && /^21-/ {print $1; exit}' "$HERE/results/training-and-old-states.txt") " "$L")" "$T/bad.fnxm"
"$H" "$T/bad.fnxm" "$C" --states 200 --style paths:1000 > "$T/3" && fail "a faulty program is equal" || [ $? = 1 ] || fail "$(cat "$T/3")"
head -c 3000000 "$P" > "$T/cut.fnxm"
"$H" "$T/cut.fnxm" "$C" --states 2 > "$T/3c" && fail "a cut program is equal" || [ $? = 4 ] || fail "$(cat "$T/3c")"
bash "$HERE/hard_states.sh" "$T/bad" "$T/bad.fnxm" "$C" 200 2 > "$T/3s" && fail "hard_states.sh accepts a faulty program" || grep -q "^DIFFERENT without faults" "$T/3s" || fail "$(cat "$T/3s")"
# a register, and only a copy of a register, that start from another value; an output twice in place of another
python3 -I - "$P" "$T" <<'EOP'
import sys
rows = open(sys.argv[1], encoding='ascii').read().split('\n')
at = lambda x: next(i for i, r in enumerate(rows) if r.startswith(x + ' '))      # noqa: E731
cores, regs, outs = at('CORE'), at('REG'), at('OUT')


def start(core, reg, name):                                 # one more pair "register value" among those of that core, or another value for the pair
    x, i = list(rows), cores
    t = ' '.join(x[cores + 1:at('E')]).split()
    out, k = [], 0
    for c in range(int(x[cores].split()[1])):
        head, n = t[k:k + 34], int(t[k + 34])
        pairs = dict(zip(t[k + 35:k + 35 + 2 * n:2], t[k + 36:k + 36 + 2 * n:2]))
        k += 35 + 2 * n
        if c == core:
            pairs[str(reg)] = str(int(pairs.get(str(reg), '0')) ^ 1)
        out.append(' '.join(head + [str(len(pairs))] + [y for p in pairs.items() for y in p]))
    assert k == len(t)
    open(f'{sys.argv[2]}/{name}.fnxm', 'w', encoding='ascii').write('\n'.join(x[:i + 1] + out + x[at('E'):]))


one = next(r.split() for r in rows[regs + 1:] if int(r.split()[3]) > 0 and int(r.split()[2]) == 1)      # NAME w words copies, then core and register of each
start(int(one[4]), int(one[5]), 'start')
start(int(one[6]), int(one[7]), 'start-copy')
rows[outs + 2] = rows[outs + 1]
open(f'{sys.argv[2]}/twice.fnxm', 'w', encoding='ascii').write('\n'.join(rows))
EOP
for n in start start-copy; do
  "$H" "$T/$n.fnxm" "$C" --states 2 > "$T/3v" && fail "$n: another value at the start goes unnoticed" || [ $? = 1 ] && grep -q "another value at the start" "$T/3v" || fail "$(cat "$T/3v")"
done
"$H" "$T/twice.fnxm" "$C" --states 2 > "$T/3o" && fail "an output twice goes unnoticed" || grep -q "the same output twice" "$T/3o" || fail "$(cat "$T/3o")"
echo "ok: a faulty program is DIFFERENT, a cut one is not compared; a wrong start of a register or of a copy, and an output twice, are found"
# 4. cone.h says what the engine says, for every fault at every state; with one wrong instruction the engine finds it out
for i in 0 1 2; do "$H" "$P" "$C" --states 25 --first $((i * 25)) --style paths:1000 --seed 8 --drop 0 --check --faults "$L" > "$T/4$i" & p[i]=$!; done
"$T/or/run" "$P" "$C" --states 25 --style paths:1000 --seed 8 --drop 0 --check --faults "$L" > "$T/4or" && fail "a wrong cone.h goes unnoticed" || true
for i in 0 1 2; do wait "${p[i]}" || fail "$(tail -1 "$T/4$i")"; tail -1 "$T/4$i"; done
grep -q "the engine sees it and cone.h does not\|seen only" "$T/4or" || fail "$(tail -1 "$T/4or")"
echo "ok: cone.h with a wrong OR is found: $(tail -1 "$T/4or")"
python3 -I - "$P" > "$T/borrow.list" <<'EOP'
import sys
rows = open(sys.argv[1], encoding='ascii').read().split('\n')      # subtractions whose borrow somebody reads, with the two sides exchanged
ops = next(r for r in rows if r.startswith('OPS ')).split()[2:]
first, last, found = next(i for i, r in enumerate(rows) if r.startswith('E ')) + 1, {}, {}
for i in range(first, first + int(rows[first - 1].split()[1])):
    _t, core, op, rd, a, b, c, *_ = rows[i].split()
    name = ops[int(op)]
    w = last.get((core, c if name in ('ADDC', 'SUBB') else a if name == 'GETC' else None))
    if w is not None and ops[int(rows[w].split()[2])] == 'SUB':
        found[w] = 1
    if name not in ('NOP', 'LST', 'SEND', 'XSEND'):
        last[core, rd] = i
for n, i in enumerate(sorted(found)[::len(found) // 40][:40]):
    x = rows[i].split()
    if x[4] != x[5]:
        print(f'6-{n} {i - first} a={x[5]} b={x[4]}')
EOP
"$H" "$P" "$C" --states 15 --style paths:1000 --seed 8 --drop 0 --check --faults "$T/borrow.list" > "$T/4b" || fail "$(tail -1 "$T/4b")"
"$T/borrow/run" "$P" "$C" --states 15 --style paths:1000 --seed 8 --drop 0 --check --faults "$T/borrow.list" > "$T/4w" && fail "a cone.h without the borrow goes unnoticed" || true
grep -q "the engine sees it and cone.h does not" "$T/4w" || fail "$(tail -1 "$T/4w")"
echo "ok: cone.h without the borrow is found: $(tail -1 "$T/4w")"
# 5. merge.py wants all the pieces, once, and refuses the others with its own words
bash "$HERE/hard_states.sh" "$T/pieces" "$P" "$C" 40 4 --faults "$L" > /dev/null
python3 -I "$HERE/merge.py" 0 40 "$T"/pieces.[1-4].log > /dev/null || fail "merge.py refuses four good pieces"
refuses() { # what is wrong, what it must say, logs
  local what=$1 words=$2; shift 2
  python3 -I "$HERE/merge.py" 0 40 "$@" > "$T/5" 2>&1 && fail "merge.py accepts $what" || grep -q "$words" "$T/5" || fail "merge.py, $what: $(cat "$T/5")"; }
p=("$T"/pieces.[1-4].log)
refuses "three pieces of four" "the states from 30 are missing or done twice" "${p[@]:0:3}"
refuses "a piece twice" "missing or done twice" "${p[@]}" "${p[0]}"
sed '0,/^21-/{/^21-/d}' "${p[1]}" > "$T/short.log"; refuses "a list with a fault less" "the list of the faults is not whole" "${p[0]}" "$T/short.log" "${p[@]:2}"
sed '/^21-/,$d' "${p[0]}" > "$T/short.log"; refuses "a first piece without its faults" "another list of faults" "$T/short.log" "${p[@]:1}"
for x in program chip faults; do
  sed "/^files:/s/$x [0-9a-f]*/$x 0/" "${p[2]}" > "$T/other.log"; refuses "a piece with another $x" "the pieces are not of one run" "${p[@]:0:2}" "$T/other.log" "${p[3]}"
done
echo "ok: merge.py stops with a piece missing, twice, with a fault less, without the faults, or of another program, chip or list"
