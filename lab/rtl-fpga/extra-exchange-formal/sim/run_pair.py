#!/usr/bin/env python3
"""Two FPGAs which exchange through a memory (pair_tb.sv), with the harnesses of the proofs around the original modules, in Verilator.

Usage: run_pair.py [-j N] [--no-build]. Needs Verilator. Works in $FV_BUILD/pair-sim (default /tmp/fv-build), about 2 minutes with 2 processors.
Must hold: no `assume` and no `assert` of send_ind.sv and recv_ind.sv is ever broken; every `cover` happens; with +spoil (the memory breaks a rule) an
`assume` does complain. Prints the counts and writes them in results/pair-sim.tsv."""
import collections, concurrent.futures as cf, os, re, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
TOP = HERE.parent
RTL = TOP.parent / "scambio-pcim" / "rtl"
WORK = Path(os.environ.get("FV_BUILD", "/tmp/fv-build")) / "pair-sim"
# a harness follows one line and one credit for the whole run: many short runs for those covers, a few long ones for the rest
RUNS = [(s, 1500) for s in range(1001, 1401)] + [(s, 200000) for s in (1, 2, 3)]


def build():
    WORK.mkdir(parents=True, exist_ok=True)
    cmd = ["verilator", "--binary", "--timing", "--assert", "--coverage-user", "-DCOVER", "-DMORE", "-Wno-fatal", "-Wno-lint", "-j", "2", "--top", "pair_tb", f"-I{RTL}",
           "--Mdir", str(WORK / "obj"), str(RTL / "fnxs_send.sv"), str(RTL / "fnxs_receive.sv"),
           str(TOP / "props" / "send_ind.sv"), str(TOP / "props" / "recv_ind.sv"), str(HERE / "pair_tb.sv")]
    p = subprocess.run(cmd, capture_output=True, text=True)
    if p.returncode:
        raise SystemExit(p.stdout[-2000:] + p.stderr[-4000:])


def run(seed, cycles, *extra):
    cov = WORK / f"coverage-{seed}.dat"
    p = subprocess.run([str(WORK / "obj" / "Vpair_tb"), f"+seed={seed}", f"+cycles={cycles}", f"+verilator+coverage+file+{cov}", *extra], capture_output=True, text=True, cwd=WORK)
    return p.returncode, p.stdout + p.stderr, cov


def covers(files):
    n = collections.Counter()
    for path in files:
        for line in path.read_text(errors="replace").splitlines():
            m = re.match(r"C '(.*)' (\d+)$", line)
            if m and "\x01page\x02v_user/" in m[1]:
                f = dict(x.split("\x02", 1) for x in m[1].split("\x01") if "\x02" in x)
                n[f["page"].split("/")[1], f["o"]] += int(m[2])
    return n


def main():
    args = sys.argv[1:]
    j = int(args[args.index("-j") + 1]) if "-j" in args else 2
    if "--no-build" not in args:
        build()
    with cf.ThreadPoolExecutor(j) as ex:
        res = list(ex.map(lambda r: run(*r), RUNS))
    bad = [(r, out) for r, (code, out, _) in zip(RUNS, res) if code or "rror" in out or "seed " not in out]
    tot = {w: sum(int(a) + int(b) for _, o, _ in res for a, b in re.findall(rf"{w} (\d+) (\d+)", o)) for w in ("lines", "credits", "again")}
    n = covers([c for _, _, c in res])
    code, out, _ = run(1, 1500, "+spoil")
    spoiled = re.search(r"recv_ind\.sv:(\d+).*[Aa]ssert", out)
    rows = [("runs", len(RUNS)), ("cycles", sum(c for _, c in RUNS)), ("runs with a broken assume or assert", len(bad)), ("lines received", tot["lines"]), ("credits received", tot["credits"]),
            ("messages read again", tot["again"]), ("+spoil: seen by the assume at line of recv_ind.sv", spoiled[1] if code and spoiled else "NOT SEEN")] + [(" ".join(k), v) for k, v in sorted(n.items())]
    text = "".join(f"{a}\t{b}\n" for a, b in rows)
    (TOP / "results" / "pair-sim.tsv").write_text(text)
    print(text, end="")
    for r, out in bad[:3]:
        print(r, out[:1500])
    return bool(bad or not n or min(n.values()) == 0 or not (code and spoiled))


if __name__ == "__main__":
    sys.exit(main())
