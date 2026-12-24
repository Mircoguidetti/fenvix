#!/usr/bin/env python3
"""Does the comparison see a mistake? For each built chip: two runs must be equal; then one signal at a time is written wrong at one tick, and the comparison must say that tick and only that signal.
Usage: python3 test_compare.py [CHIP ...]   (the folders of campaign.py run; HOW=5 mistakes in registers, one in an output and one in a memory word)"""
import os
import random
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from chips import CHIPS  # noqa: E402

WORK = os.environ.get("CHIP_WORK", "/home/claude/chip-work")


def test(chip, folder):
    c = CHIPS[chip]; d = os.path.join(WORK, chip); step = c.get("sample", 1); ticks = 100 * step + 1; r = random.Random(chip); a, b = folder + "/a", folder + "/b"

    def run(path, **wrong):
        subprocess.run([d + "/chip", "1", str(ticks), "registers.txt", str(step), str(c.get("reset_every", 400))], cwd=d, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, env={**os.environ, "TRACE": path, **wrong})

    def compare(): return subprocess.run([sys.executable, HERE + "/campaign.py", "compare", a, b], capture_output=True, text=True)
    run(a); run(b); x = compare(); problems = []
    with open(a) as f: head = [l.split() for l in f if l[0] in "=!"]
    whole = 3 if any(l[0] == "!" for l in head) else 0
    if x.returncode != whole: problems.append("same run: " + (x.stdout + x.stderr)[-200:])
    pick = {k: [l for l in head if l[0] == "=" and l[2] == k] for k in ("reg", "out", "mem")}; tried = 0
    for kind, how in (("reg", int(os.environ.get("HOW", "5"))), ("out", 1), ("mem", 1)):
        for _, _, _, width, name in r.sample(pick[kind], min(how, len(pick[kind]))):
            tick = ticks - 1 if kind == "mem" else r.randrange(1, 100) * step; run(b, WRONG=f"{tick}:{name}"); x = compare(); tried += 1
            lines = [l for l in x.stdout.split("\n") if l.startswith("  ")]
            if x.returncode != 1 or f"DIFFERENT at tick {tick}," not in x.stdout or len(lines) != 1 or not lines[0].startswith(f"  {kind} {name} [{width}]:"): problems.append(f"{kind} {name} at {tick}: " + (x.stdout + x.stderr)[-200:])
    print(chip, f"{tried} mistakes", "all seen" if not problems else problems, flush=True); return not problems


def main():
    with tempfile.TemporaryDirectory() as t: ok = [test(c, t) for c in sys.argv[1:] or [c for c in CHIPS if os.path.exists(f"{WORK}/{c}/chip")]]
    print(f"{sum(ok)} chips of {len(ok)}"); sys.exit(0 if all(ok) else 1)


main()
