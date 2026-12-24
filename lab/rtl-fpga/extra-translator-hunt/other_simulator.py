"""The mistakes that the judge cannot see, because Verilator makes them before the tree that the translator reads: the circuits of cases/ in Verilator 5.054 and in Icarus, with one and the same test bench.

  ICARUS=COMMAND python3 -I other_simulator.py [-j PROCESSES] [-w] [TOPIC or TOPIC/CASE ...]      -w writes results-icarus.tsv, all of it again
ICARUS is a command that takes the files, compiles them and runs them (iverilog -g2012 -o F FILES && vvp -M FOLDER -m start_from_zero F, with start_from_zero.c compiled in FOLDER: by itself Icarus starts from x
and Verilator from 0, and a register that feeds itself would stay x for ever). One line for each circuit: same, DIFF, unknown (Icarus knows less than half of the bits: nothing is proved) or norun (one of the two
refuses it). Only the bits that Icarus knows are compared. A DIFF is something to look at, not yet a mistake: it may be a race, or an x that has chosen a branch.
It counts for the translator only when the circuit is `equal` in results.tsv: the last word of the line says how it is there."""
import concurrent.futures
import glob
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import run  # noqa: E402

sys.path.insert(0, run.FRONT)
import tree  # noqa: E402

BIN = os.path.join(os.environ.get("FNX_STRUMENTI", ""), "inst", "bin", "verilator")
STEPS = 80
CXX = ["g++", "-std=c++20", "-fcoroutines", "-O0", "-fPIC", "-pthread"]


def sh(cmd, limit=200):
    r = subprocess.run(cmd, capture_output=True, text=True, errors="replace", timeout=limit); return r.returncode, r.stdout, r.stderr


def runtime(folder):
    """the runtime of Verilator, compiled once for all the circuits: (options, library)"""
    root = sh([BIN, "--getenv", "VERILATOR_ROOT"])[1].strip(); include = [f"-I{root}/include", f"-I{root}/include/vltstd"]; lib = os.path.join(folder, "libruntime.so"); header = os.path.join(folder, "all.h")
    with open(header, "w") as h: h.write('#include "verilated.h"\n#include "verilated_timing.h"\n')
    for cmd in ([*CXX, *include, "-x", "c++-header", header, "-o", header + ".gch"], [*CXX, *include, "-shared", *(f"{root}/include/{x}.cpp" for x in ("verilated", "verilated_threads", "verilated_timing")), "-o", lib]):
        code, _, text = sh(cmd, 600)
        if code: raise SystemExit(text[-500:])
    return [*include, "-include", header], lib


def bench(name, top, reset, clock, ins, outs):
    """the test bench: the inputs move while the clocks are low, the outputs are printed after every move"""
    r = random.Random(name); clocks = [k.split("=")[0] for k in clock.split(",")]; show = '$display("' + " ".join("%b" for _ in outs) + '", ' + ", ".join(k for k, _ in outs) + ");"
    out = ["module tb;", *(f"  reg [{w - 1}:0] {k} = 0;" for k, w in ins), *(f"  wire [{w - 1}:0] {k};" for k, w in outs), f"  {top} dut(" + ", ".join(f".{k}({k})" for k, _ in ins + outs) + ");", "  initial begin #1;"]
    for i in range(STEPS):
        for k, w in ins:
            if k in clocks: continue
            low = k.endswith(("_n", "n")); x = int((r.random() < 0.15) != low) if k in reset.split(",") else r.choice([r.getrandbits(w), r.getrandbits(w), r.getrandbits(min(w, 3)), (1 << w) - 1, 0, 1 << w - 1])
            out.append(f"    {k} = {w}'h{x:x};")
        out.append(f"    #3 {show}"); moving = [k for k, _ in ins if k in clocks]
        out += [f"    {k} = 1; #3 {show}" for j, k in enumerate(moving) if i % (j + 1) == 0] + [f"    {k} = 0; #3 {show}" for k in moving]
    return "\n".join([*out, "    $finish; end", "endmodule", ""])


def compare(case, options, lib):
    topic, top, reset, clock, f = case; name = f"{topic}/{top}"; folder = tempfile.mkdtemp(prefix="other_"); lines = lambda s: [l for l in s.split("\n") if l.strip() and re.fullmatch(r"[01xzXZ ]+", l)]   # noqa: E731
    try:
        t = tree.load(tree.verilator([f], top, folder)); ports = [(n.strip().split(".")[-1], d["direction"], t.shape(d["dtypep"])) for n, d in t.variables.values() if d.get("isPrimaryIO")]
        if any(s is None or s.dims for _, _, s in ports): return name, "norun", "a port that is not a vector"
        ins, outs = ([(n, s.width) for n, d, s in ports if (d == "INPUT") == want] for want in (True, False)); tb = os.path.join(folder, "tb.sv"); model = os.path.join(folder, "model"); os.mkdir(model)
        with open(tb, "w") as h: h.write(bench(name, top, reset, clock, ins, outs))
        code, first, text = sh([os.environ["ICARUS"], f, tb])
        if code: return name, "norun", "Icarus: " + (text or first).strip().split("\n")[0][-120:]
        code, _, text = sh([BIN, "--cc", "--main", "--timing", "-Wno-fatal", "-Wno-lint", "--top-module", "tb", "-Mdir", model, f, tb])
        if not code:
            whole = os.path.join(model, "all.cpp"); parts = sorted(map(os.path.basename, glob.glob(os.path.join(model, "V*.cpp"))))
            with open(whole, "w") as h: h.write("".join(f'#include "{x}"\n' for x in parts))
            code, _, text = sh([*CXX, *options, f"-I{model}", whole, lib, f"-Wl,-rpath,{os.path.dirname(lib)}", "-o", os.path.join(model, "run")])
        if code: return name, "norun", "Verilator: " + (text.strip().split("\n") or [""])[0][:120]
        code, second, _ = sh([os.path.join(model, "run")]); a, b, bad = lines(first), lines(second), {}
        if code or not a or len(a) != len(b): return name, "norun", f"Icarus printed {len(a)} lines, Verilator {len(b)} (code {code})"   # half a run must not pass for a whole one
        for k, (x, y) in enumerate(zip(a, b)):
            for (port, _), u, v in zip(outs, x.split(), y.split()):
                if any(p in "01" and p != q for p, q in zip(u, v)): bad.setdefault(port, f"{port} at line {k}: Icarus {u[-40:]}, Verilator {v[-40:]}")
        known = "".join(a).replace(" ", ""); share = sum(x in "01" for x in known) * 100 // len(known)
        return name, "DIFF" if bad else "unknown" if share < 50 else "same", f"{share}% of the bits known; " + "; ".join(list(bad.values())[:3])
    except (tree.Stop, tree.NoReference, subprocess.TimeoutExpired) as e: return name, "norun", str(e)[:120]
    finally: shutil.rmtree(folder, ignore_errors=True)


def main(a):
    jobs = int(a.pop(a.index("-j") + 1)) if "-j" in a else 4; wanted = {x for x in a if x not in ("-j", "-w")}; done = []; folder = tempfile.mkdtemp(prefix="other_runtime_")
    if "-w" in a and wanted: raise SystemExit("-w writes the whole table: no topic goes with it")
    run.ready()
    with open(os.path.join(run.HERE, "results.tsv")) as h: told = {"/".join(l.split("\t")[:2]): l.split("\t")[5] for l in h}
    try:
        options, lib = runtime(folder)
        with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
            for r in pool.map(lambda c: compare(c, options, lib), run.cases(wanted)): done.append("\t".join([*r, told.get(r[0], "?")])); print(done[-1], flush=True)
        if "-w" in a:
            with open(os.path.join(run.HERE, "results-icarus.tsv"), "w") as h: h.write("circuit\toutcome\twhat was seen\tin results.tsv\n" + "".join(x + "\n" for x in sorted(done)))
    finally: shutil.rmtree(folder, ignore_errors=True)


if __name__ == "__main__": main(sys.argv[1:])
