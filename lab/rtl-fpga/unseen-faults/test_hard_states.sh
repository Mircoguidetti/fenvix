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
python3 -I "$HERE/pick_faults.py" "$P" --one "$(sed -n 2p "$L")" "$T/bad.fnxm"
"$H" "$T/bad.fnxm" "$C" --states 200 --style paths:1000 > "$T/3" && fail "a faulty program is equal" || [ $? = 1 ] || fail "$(cat "$T/3")"
head -c 3000000 "$P" > "$T/cut.fnxm"
"$H" "$T/cut.fnxm" "$C" --states 2 > "$T/3c" && fail "a cut program is equal" || [ $? = 4 ] || fail "$(cat "$T/3c")"
bash "$HERE/hard_states.sh" "$T/bad" "$T/bad.fnxm" "$C" 200 2 > "$T/3s" && fail "hard_states.sh accepts a faulty program" || true
echo "ok: a faulty program is DIFFERENT, a cut one is not compared"
# 4. cone.h says what the engine says, for every fault at every state; with one wrong instruction the engine finds it out
for i in 0 1 2; do "$H" "$P" "$C" --states 25 --first $((i * 25)) --style paths:1000 --seed 8 --drop 0 --check --faults "$L" > "$T/4$i" & p[i]=$!; done
"$T/or/run" "$P" "$C" --states 25 --style paths:1000 --seed 8 --drop 0 --check --faults "$L" > "$T/4or" && fail "a wrong cone.h goes unnoticed" || true
for i in 0 1 2; do wait "${p[i]}" || fail "$(tail -1 "$T/4$i")"; tail -1 "$T/4$i"; done
grep -q "the engine sees it and cone.h does not\|seen only" "$T/4or" || fail "$(tail -1 "$T/4or")"
echo "ok: cone.h with a wrong OR is found: $(tail -1 "$T/4or")"
# 5. merge.py wants all the pieces, once
bash "$HERE/hard_states.sh" "$T/pieces" "$P" "$C" 40 4 --faults "$L" > /dev/null
python3 -I "$HERE/merge.py" 0 40 "$T"/pieces.[1-4].log > /dev/null || fail "merge.py refuses four good pieces"
! python3 -I "$HERE/merge.py" 0 40 "$T"/pieces.[1-3].log > /dev/null 2>&1 || fail "merge.py accepts three pieces of four"
! python3 -I "$HERE/merge.py" 0 40 "$T"/pieces.[1-4].log "$T/pieces.1.log" > /dev/null 2>&1 || fail "merge.py accepts a piece twice"
sed '0,/^21-/{/^21-/d}' "$T/pieces.2.log" > "$T/short.log"
! python3 -I "$HERE/merge.py" 0 40 "$T/pieces.1.log" "$T/short.log" "$T"/pieces.[34].log > /dev/null 2>&1 || fail "merge.py accepts a list with a fault less"
echo "ok: merge.py stops with a piece missing, twice, or with a fault less"
