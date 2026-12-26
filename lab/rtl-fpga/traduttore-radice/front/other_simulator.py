"""The mistakes that the judge cannot see, because Verilator makes them too: our translation against Icarus, that follows the standard in its own way.

  ICARUS=FOLDER python3 -I other_simulator.py known PART/PARTS [JOBS]        the known circuits (casi/known.tsv)
  ICARUS=FOLDER python3 -I other_simulator.py fuzz GENERATOR FIRST LAST [JOBS]
  ICARUS=FOLDER python3 -I other_simulator.py FILE[,FILE]:TOP ...
ICARUS is where its package has been unpacked (dpkg-deb -x): nothing has to be installed. By itself Icarus starts from x and Verilator from 0, so start_from_zero.c clears what is unknown at the end of time 0.
Only the bits that Icarus knows are compared. One line for each circuit that is different, or that has not been tried: DIFF (no note says anything), noted (there is some note), beside x (no note, and the first x of the circuit came in the same moment: part of a value is right and part is not),
after x (no note, but something in the circuit was already x, that is 0 for us: PIANO.md, section 3), unknown (Icarus knows less than half of
the bits: nothing is proved), norun. A DIFF, or a beside x, is something to look at, not yet a mistake: it may be a race, an x that has chosen a branch, or Icarus itself. Those that have been looked at are in casi/other_known.tsv, each with its reason, and are "expected"; for any other one the exit code is 1."""
import collections
import os
import random
import re
import shutil
import signal
import subprocess
import sys
import tempfile
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.setrecursionlimit(20000)
import bench  # noqa: E402
import netlist  # noqa: E402
import tree  # noqa: E402

ROOT = os.environ.get("ICARUS", "")
IVL = os.path.join(ROOT, "usr", "lib", "x86_64-linux-gnu", "ivl")
TICKS = 80
LIMIT = 40        # seconds for one circuit
SEEN = r"[01xz ]+"
EXPECTED = os.path.join(HERE, "..", "casi", "other_known.tsv")


class Clocks:
    """what bench.Side asks of a model of Verilator"""

    def __init__(self, clocks): self.clocks, self.now = clocks, {}


def ours(net, fnx, clocks, resets, seed, small=False):
    """small: half of the values are below 64, as an amount or an exponent has to be to be of any use. [({clock: level} one after the other, inputs, outputs, {clock: level})] for every tick"""
    side = bench.Side(Clocks(clocks), net, fnx, False); r = random.Random(seed); now, out, last = {}, [], -1
    for k in range(TICKS):
        t = side.v2.i.tick_reale() if side.v2 else k; before = [{n: bench.level(p, f, u) for n, (p, f) in clocks.items()} for u in range(last + 1, t + (not side.v2))]
        for _, n, w in fnx.ingressi:
            if n in clocks: now[n] = before[-1][n] if before else now.get(n, 0)
            elif n in resets: now[n] = now.get(n, 0) ^ int(k > 0 and r.random() < 0.15)
            else: now[n] = now.get(n, 0) if k == 0 or r.random() < 0.4 else r.randrange(64) & (1 << w) - 1 if small and r.random() < 0.5 else bench.chosen_value(r, w, None)
        given = {n: x for n, x in now.items() if n not in clocks}; seen = side.step(now); last = t
        out.append((before, given, seen, {n: bench.level(p, f, t) for n, (p, f) in clocks.items()} if side.v2 else {}))
    return out


def bench_text(top, ports, clocks, ticks):
    """the same thing for Icarus: every change in an instant of its own"""
    ins = [(n, w) for n, d, w in ports if d == "INPUT"]; outs = [(n, w) for n, d, w in ports if d == "OUTPUT"]; put = lambda values: " ".join(f"{n} = {dict(ins)[n]}'h{x:x};" for n, x in values.items() if n in dict(ins)) + " #2;"   # noqa: E731
    text = ["module fnx_bench;", *(f"  reg [{w - 1}:0] {n} = 0;" for n, w in ins), *(f"  wire [{w - 1}:0] {n};" for n, w in outs), f"  {top} dut(" + ", ".join(f".{n}({n})" for n, _ in ins + outs) + ");", "  initial begin #2;"]
    show = '$display("' + " ".join("%b" for _ in outs) + '", ' + ", ".join(n for n, _ in outs) + "); $fnx_unknown;"
    for before, given, _, after in ticks: text += ["    " + " ".join([*map(put, before), put(given), show, (put(after) + " $fnx_unknown;") if after else ""])]
    return "\n".join([*text, "    $finish; end", "endmodule", ""]), [n for n, _ in outs]


def one(job, wanted=(), small=False):
    """(name, outcome, details). small: see ours. wanted: the only outputs that count, which Icarus has to know, and that have to move, for the outcome to be `same`"""
    name, files, top, resets, clock, defines = job; folder = tempfile.mkdtemp(prefix="other_"); signal.signal(signal.SIGALRM, late); signal.alarm(LIMIT)
    try:
        tree.verilator(files, top, folder, defines); t = tree.load(folder, (files, top, defines)); found, looked = netlist.clocks_of(t)
        given = {}
        for x in clock.split(",") if clock else (): n, _, p = x.partition("="); p, _, f = p.partition("@"); given[n] = (int(p), int(f or 0))
        given = given or {n: (2 * (k + 1), k) for k, n in enumerate(sorted(found))}; net, fnx = netlist.translate(t, given, lambda: tree.divisions(files, top, defines))[::-1]
        ports = [(n.strip().split(".")[-1], d["direction"], t.shape(d["dtypep"])) for n, d in t.variables.values() if d.get("isPrimaryIO")]
        if any(s is None or s.dims for _, _, s in ports) or not any(d == "OUTPUT" for _, d, _ in ports) or any(d not in ("INPUT", "OUTPUT") for _, d, _ in ports): return name, "norun", "a port that is not a plain vector"
        ports = [(n, d, s.width) for n, d, s in ports]; ticks = ours(net, fnx, {net.port(n): x for n, x in given.items()}, resets or looked or (), name, small); text, outs = bench_text(top, ports, given, ticks); path = os.path.join(folder, "fnx_bench.sv")
        with open(path, "w") as h: h.write(text)
        done = subprocess.run([os.path.join(ROOT, "usr", "bin", "iverilog"), "-B", IVL, "-g2012", "-DVERILATOR=1", "-s", "fnx_bench", *(f"-D{x}" for x in defines), *(f"-I{os.path.dirname(f)}" for f in files[:1]), "-o", os.path.join(folder, "run"), *files, path], capture_output=True, text=True, errors="replace", timeout=60, cwd=folder)
        if done.returncode: return name, "norun", "Icarus: " + (done.stderr or done.stdout).strip().split("\n")[0][-150:]
        done = subprocess.run([os.path.join(ROOT, "usr", "bin", "vvp"), "-M", IVL, "-M", os.environ["FNX_ZERO"], "-m", "start_from_zero", os.path.join(folder, "run")], capture_output=True, text=True, errors="replace", timeout=60, cwd=folder, stdin=subprocess.DEVNULL)
        lines = [x for x in done.stdout.split("\n") if x.strip() and re.fullmatch(SEEN, x)]; clean = len([x for x in done.stdout.partition("#x")[0].split("\n") if x.strip() and re.fullmatch(SEEN, x)]) if "#x" in done.stdout else len(ticks) + 1   # lines printed before the first x
        if len(lines) != len(ticks): return name, "norun", f"Icarus printed {len(lines)} lines instead of {len(ticks)} (code {done.returncode})"
        bad, known, every, first = {}, 0, 0, None
        for k, (x, (_, _, seen, _)) in enumerate(zip(lines, ticks)):
            for n, bits in zip(outs, x.split()):
                if n not in seen or wanted and n not in wanted: continue   # the others have a witness already, and Icarus has its own mistakes
                every += len(bits); known += sum(b in "01" for b in bits); mine = f"{seen[n]:0{len(bits)}b}"
                if any(a in "01" and a != b for a, b in zip(bits, mine)): first = k if first is None else first; bad.setdefault(n, f"{n} at tick {k}: Icarus {hexed(bits)}, ours {seen[n]:x}")
        notes = [x.split(":")[0] if re.match(r"[a-zA-Z`]", x) else x for x in net.notes()]; text = "; ".join([*bad.values()][:3])
        said = [(x, vs) for x, vs, *_ in net.remarks() if not x.startswith("resets that are active when high")]; named = {n.split(".")[-1].split("[")[0] for n in net.affected(set().union(*(vs for _, vs in said)))} if said else set()
        excused = any(not vs for _, vs in said) or bad.keys() <= named   # a remark on some variables explains only what is made from them
        if bad: return name, "noted" if excused else "DIFF" if first < clean else "beside x" if first == clean else "after x", text + (" | " + " / ".join(x[:110] for x in notes) if notes else "")
        for k, n in enumerate(outs):
            if n in wanted and len(values := {b for x in lines if "x" not in (b := x.split()[k]) and "z" not in b}) < 2: return name, "unknown", f"Icarus says {'too little' if values else 'nothing'} of {n}"
        return name, "unknown" if known * 2 < every else "same", f"{known * 100 // max(every, 1)}% of the bits known"
    except (tree.Stop, tree.NoReference, RecursionError, netlist.Loop) as e: return name, "norun", "translator: " + str(e)[:120]
    except (subprocess.TimeoutExpired, TimeoutError): return name, "norun", f"more than {LIMIT} seconds"
    except Exception as e: return name, "broken", f"{type(e).__name__}: {e}"[:200]
    finally: signal.alarm(0); shutil.rmtree(folder, ignore_errors=True)


def late(*_): raise TimeoutError


def hexed(bits): return f"{int(bits, 2):x}" if set(bits) <= {"0", "1"} else bits[-40:]


SIGNED_CASE = r"\bcase[xz]? *\(\$signed\("   # Icarus 12 compares it with the bits that it has, not as wide as the widest item (12.5.1): the same value in a variable goes elsewhere


def jobs(a):
    if a[0] == "known":
        import known
        part, parts = map(int, a[1].split("/"))
        with open(known.LIST) as h: rows = [l.rstrip("\n").split("\t") for l in h if not l.startswith("#")]
        for k, (files, top, reset, clock, defines, outcome) in enumerate(rows):
            if k % parts == part and outcome not in ("stop", "no reference"): yield files, [os.path.abspath(os.path.join(known.FOLDER, f)) for f in files.split(",")], top, [] if reset == "-" else [x for x in reset.split(",") if x], clock, [d for d in defines.split("|") if d]
    elif a[0] == "fuzz":
        import fuzz
        folder = tempfile.mkdtemp(prefix="other_fuzz_")
        for seed in range(int(a[2]), int(a[3])):
            _, top, text = fuzz.circuit(seed, a[1]); path = os.path.join(folder, f"{a[1]}_{seed}.sv")
            with open(path, "w") as h: h.write(text)
            yield path, [path], top, [], "", []
    else:
        for x in a: files, _, top = x.rpartition(":"); yield files, [os.path.abspath(f) for f in files.split(",")], top, [], "", []


def ready():
    """start_from_zero.c, as Icarus wants it"""
    zero = os.environ["FNX_ZERO"] = tempfile.mkdtemp(prefix="other_zero_")
    subprocess.run(["gcc", "-shared", "-fPIC", "-I", os.path.join(ROOT, "usr", "include", "iverilog"), "-o", os.path.join(zero, "start_from_zero.vpi"), os.path.join(HERE, "start_from_zero.c")], check=True)


def main(a):
    ready()
    with open(EXPECTED) as h: expected = {x.split("\t")[0] for x in h if not x.startswith("#")}
    count = collections.Counter(); workers = int(a.pop()) if len(a) > {"known": 2, "fuzz": 4}.get(a[0], len(a)) else 4
    with ProcessPoolExecutor(workers) as pool:
        todo = [*jobs(a)]
        for (_, _, top, *_), (name, outcome, text) in zip(todo, pool.map(one, todo, chunksize=4)):
            if a[0] == "known": name = f"{name}:{top}"   # a file may have more circuits: FILE:TOP can be given as it is
            if outcome in ("DIFF", "beside x") and (name in expected or a[0] == "fuzz" and re.search(SIGNED_CASE, open(name).read())): outcome = "expected"
            count[outcome] += 1
            if outcome != "same": print(outcome, name, "|", text, flush=True)
    print("COUNT other simulator", dict(count)); return 1 if count["broken"] or count["DIFF"] or count["beside x"] or not count["same"] else 0   # nothing the same: Icarus has not run


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
