#!/usr/bin/env python3
"""It does not get stuck: send_time.sv and recv_time.sv with choices at random (time_tb.sv, time_main.cpp), in Verilator.

Usage: run_time.py [runs of each]   (default 200000). Needs Verilator. Works in $FV_BUILD/time-sim (default /tmp/fv-build).
Must hold: every run finishes in time, some of the hardest kind among them; with a fault which makes the module stop, the check complains.
Results: results/time-sim.tsv."""
import concurrent.futures as cf, os, re, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
TOP = HERE.parent
RTL = TOP.parent / "scambio-pcim" / "rtl"
WORK = Path(os.environ.get("FV_BUILD", "/tmp/fv-build")) / "time-sim"
SIDES = {"send": ("fnxs_send.sv", "SEND", 126), "recv": ("fnxs_receive.sv", "RECV", 104)}
FAULTS = [("send", "the room of the ring never comes back", "t_used <= tail[t_p] - head_to[t_p];", "t_used <= tail[t_p];"),
          ("recv", "a message which was not good is not read again", "(ep_req[p] != ep_now[p] || req[p] != tail[p])", "(req[p] != tail[p])")]


def build(side, text, name):
    file, define, _ = SIDES[side]
    d = WORK / name
    d.mkdir(parents=True, exist_ok=True)
    (d / file).write_text(text)
    cmd = ["verilator", "--cc", "--exe", "--build", "--assert", f"-D{define}", "--x-initial", "unique", "-Wno-fatal", "-Wno-lint", "-j", "2", "--top", f"{side}_tb",
           f"-I{RTL}", "--Mdir", str(d / "obj"), "-o", "Vtime", "-CFLAGS", f'-DTOP=V{side}_tb -DTOP_H=\\"V{side}_tb.h\\"',
           str(d / file), str(TOP / "props" / f"{side}_time.sv"), str(HERE / "time_tb.sv"), str(HERE / "time_main.cpp")]
    p = subprocess.run(cmd, capture_output=True, text=True)
    if p.returncode:
        raise SystemExit(p.stdout[-1500:] + p.stderr[-3000:])
    return d / "obj" / "Vtime"


def run(exe, side, seed, runs):
    p = subprocess.run([str(exe), str(seed), str(runs), str(SIDES[side][2])], capture_output=True, text=True)
    return p.returncode, p.stdout + p.stderr


def main():
    total = int(sys.argv[1]) if len(sys.argv) > 1 else 200000
    rows, ok = [], True
    for side, (file, _, _) in SIDES.items():
        exe = build(side, (RTL / file).read_text(), side)
        with cf.ThreadPoolExecutor(2) as ex:
            res = list(ex.map(lambda s: run(exe, side, s, total // 4), range(1, 5)))
        got = [re.search(r"(\d+) runs, (\d+) of the hardest kind, the slowest finished at cycle (\d+)", o) for _, o in res]
        good = all(c == 0 and g for (c, _), g in zip(res, got)) and sum(int(g[2]) for g in got) > 0
        ok &= good
        rows.append((side, "original", "all finish" if good else "NOT AS EXPECTED: " + res[0][1][:200].replace("\n", " "),
                     sum(int(g[1]) for g in got if g), sum(int(g[2]) for g in got if g), max((int(g[3]) for g in got if g), default=0)))
    for side, what, old, new in FAULTS:
        text = (RTL / SIDES[side][0]).read_text()
        if text.count(old) != 1:
            raise SystemExit(f"{what}: text not found once")
        code, out = run(build(side, text.replace(old, new), f"{side}-fault"), side, 1, 20000)
        seen = code != 0 and "a_all_out" in out
        ok &= seen
        rows.append((side, "fault: " + what, "SEEN by a_all_out" if seen else "NOT SEEN", "", "", ""))
    text = "module\tdesign\tresult\truns\tof the hardest kind\tcycle of the slowest\n" + "".join("\t".join(map(str, r)) + "\n" for r in rows)
    (TOP / "results" / "time-sim.tsv").write_text(text)
    print(text, end="")
    return not ok


if __name__ == "__main__":
    sys.exit(main())
