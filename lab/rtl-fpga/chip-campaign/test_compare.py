#!/usr/bin/env python3
"""Does the comparison see a mistake? For each built chip: two runs must be equal; then one signal at a time is written wrong at one tick, and the comparison must say that tick and
only that signal. Outputs at any tick, also between two samples of the registers. Then small traces written by hand: cut, malformed, or from a simulator that sees less.
Usage: python3 test_compare.py [CHIP ...]   (the folders of campaign.py run; for each chip 5 mistakes in registers, 2 in outputs, 1 in a memory word)"""
import os
import random
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from chips import CHIPS  # noqa: E402

WORK = os.environ.get("CHIP_WORK", "/home/claude/chip-work")


def compare(a, b): return subprocess.run([sys.executable, HERE + "/campaign.py", "compare", a, b], capture_output=True, text=True)


def test(chip, folder):
    c = CHIPS[chip]; d = os.path.join(WORK, chip); step = c.get("sample", 1); last = 60 * step + step // 2; r = random.Random(chip); a, b = folder + "/a", folder + "/b"

    def run(path, **wrong):
        subprocess.run([d + "/chip", "1", str(last + 1), "registers.txt", str(step), str(c.get("reset_every", 400))], cwd=d, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, env={**os.environ, "TRACE": path, **wrong})
    run(a); run(b); x = compare(a, b); problems = []
    with open(a) as f: head = [l.split() for l in f if l[0] in "=!"]
    whole = 3 if any(l[0] == "!" for l in head) else 0
    if x.returncode != whole: problems.append("same run: " + (x.stdout + x.stderr)[-200:])
    pick = {k: [l for l in head if l[0] == "=" and l[2] == k and int(l[5], 16)] for k in ("reg", "out", "mem")}; tried = 0
    for kind, how in (("reg", 5), ("out", 2), ("mem", 1)):
        for _, _, _, width, name, _ in r.sample(pick[kind], min(how, len(pick[kind]))):
            tick = last if kind == "mem" else r.randrange(1, 60) * step if kind == "reg" else r.randrange(1, last); run(b, WRONG=f"{tick}:{name}"); x = compare(a, b); tried += 1
            lines = [l for l in x.stdout.split("\n") if l.startswith("  ")]
            if x.returncode != 1 or f"DIFFERENT at tick {tick}:" not in x.stdout or len(lines) != 1 or not lines[0].startswith(f"  {kind} {name} [{width}]:"): problems.append(f"{kind} {name} at {tick}: " + (x.stdout + x.stderr)[-200:])
    if chip in ("serv", "aes", "scr1"):      # a cut trace is never equal, different or a crash
        with open(a) as f: text = f.read()
        for _ in range(40):
            with open(b, "w") as f: f.write(text[:r.randrange(len(text))])
            x = compare(a, b); tried += 1
            if x.returncode != 2 or "NOT COMPARABLE" not in x.stdout: problems.append("cut: " + (x.stdout + x.stderr)[-200:])
    print(chip, f"{tried} mistakes", "all seen" if not problems else problems, flush=True); return not problems


GOOD = "sample 2 3\n= 0 in 1 a 1\n= 1 out 8 T.o ff\n= 2 reg 8 T.r f0\n= 3 mem 8 T.m[0] ff\n@ 0\n0 1\n1 5\n2 30\n@ 1\n1 6\n@ 2\n2 40\n@ 3\n3 7\nend\n"
BY_HAND = [      # name, what changes in the good trace (old, new), exit code wanted
    ("the same", "", "", 0), ("a bit that is not a register", "2 40", "2 4f", 0), ("the same bit without a mask", "T.r f0", "T.r ff", 3), ("written again, not changed", "@ 1\n", "@ 1\n2 30\n", 0),
    ("numbers in another order", "= 1 out 8 T.o ff\n= 2 reg 8 T.r f0\n", "= 2 reg 8 T.r f0\n= 1 out 8 T.o ff\n", 0),
    ("register wrong only between two samples: not seen, and RULES.md says it", "@ 1\n", "@ 1\n2 50\n", 0), ("register wrong at the sample", "2 40", "2 50", 1), ("output wrong between samples", "1 6", "1 7", 1),
    ("output that does not change", "1 6\n", "", 1), ("memory wrong", "3 7", "3 8", 1), ("no value at the start", "2 30\n", "", 1), ("memory never written", "3 7\n", "", 1), ("other input", "0 1\n", "0 0\n", 2),
    ("other sample", "sample 2", "sample 1", 2), ("no sample line", "sample 2 3\n", "", 2), ("ends before", "@ 3\n3 7\n", "", 2), ("a tick less", "@ 1\n1 6\n", "", 2), ("no end", "end\n", "", 2), ("more after the end", "end\n", "end\n@ 4\n", 2),
    ("a tick more", "end\n", "@ 4\n1 9\n2 f0\nend\n", 2), ("a tick more, cut", "end\n", "@ 4\n1 9", 2), ("two ticks more, cut", "end\n", "@ 4\n1 9\n@ 5\n", 2), ("rubbish after the last tick", "end\n", "@ 4\n! T.x not read\nrubbish\n", 2),
    ("two sample lines", "sample 2 3\n", "sample 7 9\nsample 2 3\n", 2), ("more on a tick line", "@ 1\n", "@ 1 junk\n", 2), ("a hole", "@ 0\n", "! T.x not read\n@ 0\n", 3), ("a hole said late", "end\n", "! T.x not read\nend\n", 2), ("a signal said late", "@ 2\n", "= 9 reg 8 T.x ff\n@ 2\n", 2), ("the same number twice", "= 2 reg", "= 1 reg", 2),
    ("the same name twice", "@ 0\n", "= 9 reg 8 T.r f0\n@ 0\n", 2), ("another name", "T.r f0", "T.q f0", 3), ("another width", "reg 8 T.r", "reg 9 T.r", 3), ("too wide", "2 40", "2 140", 2), ("not a number", "2 40", "2 xx", 2), ("negative", "2 40", "2 -40", 2),
    ("unknown number", "2 40", "7 40", 2), ("twice in a tick", "2 40", "2 50\n2 40", 2), ("value before the ticks", "@ 0\n", "1 5\n@ 0\n", 2), ("empty line", "@ 1\n", "\n@ 1\n", 2), ("empty file", GOOD, "", 2), ("one input less", "= 0 in 1 a 1\n", "", 2)]


def by_hand(folder):
    a, b = folder + "/a", folder + "/b"; bad = []
    with open(a, "w") as f: f.write(GOOD)
    for name, old, new, want in BY_HAND:
        assert old in GOOD
        with open(b, "w") as f: f.write(GOOD.replace(old, new, 1) if old else GOOD)
        for x in (compare(a, b), compare(b, a)):
            if x.returncode != want or not x.stdout.strip(): bad.append(f"{name}: {x.returncode}, wanted {want}: " + (x.stdout + x.stderr)[-200:])
    if compare(a, folder + "/none").returncode != 2: bad.append("missing file")
    print(f"by hand: {len(BY_HAND)} cases, both ways", "all right" if not bad else bad); return not bad


def main():
    with tempfile.TemporaryDirectory() as t: ok = [by_hand(t)] + [test(c, t) for c in sys.argv[1:] or [c for c in CHIPS if os.path.exists(f"{WORK}/{c}/chip")]]
    print(f"{sum(ok[1:])} chips of {len(ok) - 1}"); sys.exit(0 if all(ok) else 1)


main()
