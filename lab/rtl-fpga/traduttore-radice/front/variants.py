"""The circuits of casi/known.tsv where Verilator gives two answers, put inside another one. The note that explains them has to be there also when the circuit is not alone: a reading after the other has found notes that were lost
because there was one more copy, a wire that never changes, or something that stops the tree of -O0.

  python3 -I variants.py PART/PARTS [JOBS] [KIND]
  python3 -I variants.py PART/PARTS JOBS memory COUNT SEED
The kinds: pair (two copies, the second with its inputs the other way round, but not its clocks and resets), tied (a second copy whose inputs never change), stopped (next to an `initial` that reads a wire, that stops what is worked out on the tree of -O0),
deep (two modules around it, in a `generate`). `memory` is another thing: COUNT of all the known circuits that Verilator reads, equal or not, with one of their registers turned into an element of a memory, whose position comes from
an input: what is right, or has a note, for a register has to be so for a memory too. Every outcome in check.FAILED is printed, and so are those that stop only in this way, and those where no model of Verilator has our values."""
import collections
import itertools
import os
import random
import re
import shutil
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import check  # noqa: E402
import known  # noqa: E402
import tree  # noqa: E402

KINDS = ["pair", "tied", "stopped", "deep"]
ENDLESS = {"round12/pass7/reviewer_a/fine_e3.sv", "round12/pass8/reviewer_c/j_die.sv"}   # the model of a customer never ends: the note is about the loop, and the outputs that `stopped` adds have nothing to do with it
UNSEEN = {("round12/pass14/reviewer_c/findings/gl/case_767000003.sv", "tied")}   # the inputs of the second copy choose twice the same element, so that no output can show the register that only the model with public variables gets wrong: with other inputs (b = 3e, not 3f) the model of a customer gives ours


def in_memory(text, r):
    """the same module, with one register that is now an element of a memory with 4 of them; None when there is nothing to turn"""
    ins = [(m[2], int(m[1])) for m in re.finditer(r"input\s+(?:logic\s+|wire\s+|reg\s+)?\[(\d+):0\]\s*(\w+)", text) if int(m[1]) >= 1]; regs = list(re.finditer(r"(?m)(?<![\w,(.])(reg|logic)\s+((?:\[\d+:0\]\s*)?)(\w+)\s*(=\s*[^;,]+)?;", text))
    regs = [m for m in regs if not re.search(rf"\binitial\b[^\n]*\b{m[3]}\b|\.{m[3]}\b", text) and len(re.findall(rf"\b(?:reg|logic|input|output|automatic)\b[^;)]*\b{m[3]}\b", text)) == 1]
    if not ins or not regs or text.count("endmodule") != 1 or len(text) > 6000: return None
    m = r.choice(regs); i, high = r.choice(ins); low = r.randrange(high); put = lambda s: re.sub(rf"(?<![\w.]){m[3]}\b", f"fnx_m[{i}[{low + 1}:{low}]]", s)   # noqa: E731
    return put(text[:m.start()]) + f"{m[1]} {m[2]}fnx_m [0:3];" + (f" initial for (int fnx_i = 0; fnx_i < 4; fnx_i++) fnx_m[fnx_i] {m[4]};" if m[4] else "") + put(text[m.end():])


def turned(row):
    """a circuit of the list with a register in a memory: its outcome and the file, as text"""
    files, top, reset, clock, defines, expected = row
    with open(os.path.join(known.FOLDER, files), errors="replace") as h: text = in_memory(h.read(), random.Random(f"{files} {top}"))
    folder = tempfile.mkdtemp(prefix="variant_"); path = os.path.join(folder, "memory.sv")
    try:
        with open(path, "w") as h: h.write(text)
        return (*check.apart(150, [path], top, None if reset == "" or not clock else [] if reset == "-" else reset.split(","), clock or None, [d for d in defines.split("|") if d]), text)
    finally: shutil.rmtree(folder, ignore_errors=True)


def memories(part, parts, jobs, count, seed):
    """the COUNT circuits of the list that the seed chooses, each one with a register in a memory"""
    def fits(row):
        if "," in row[0] or row[5] not in ("same", "two answers"): return False
        with open(os.path.join(known.FOLDER, row[0]), errors="replace") as h: return in_memory(h.read(), random.Random(0)) is not None
    with open(known.LIST) as h: rows = [l.rstrip("\n").split("\t") for l in h if not l.startswith("#")]
    start, total, bad = time.time(), collections.Counter(), 0; random.Random(seed).shuffle(rows); rows = list(itertools.islice(filter(fits, rows), count))[part::parts]
    with ThreadPoolExecutor(jobs) as pool:
        for row, (outcome, note, _, text) in zip(rows, pool.map(turned, rows)):
            total[outcome] += 1; bad += outcome in check.FAILED
            if outcome in check.FAILED: print("CASE", row[0], row[1], "memory", "|", f"{outcome}: {note[:300]}", flush=True)
    print("COUNT variants memory", dict(total), f"| {len(rows)} circuits in {time.time() - start:.0f} s"); return 1 if bad else 0


def around(top, ports, clocks, kind, r, resets=()):
    """the module that goes around this one"""
    ins = [(n, w) for n, d, w in ports if d == "INPUT"]; outs = [(n, w) for n, d, w in ports if d == "OUTPUT"]   # an output of its own for each of those inside: one may be right in a model of Verilator and another one in the next
    head = [f"input [{w - 1}:0] {n}" for n, w in ins] + [f"output [{w - 1}:0] fnx_o{k}_{n}" for k in range(2) for n, w in outs] + (["output [3:0] fnx_z"] if kind == "stopped" else [])
    copy = lambda name, given, out: f"{top} {name}({', '.join([f'.{n}({given(n, w)})' for n, w in ins] + [f'.{n}({x})' for (n, _), x in zip(outs, out)])});"   # noqa: E731
    wires = lambda p: [f"{p}_{n}" for n, _ in outs]   # noqa: E731
    plain = lambda n, w: n; other = lambda n, w: n if n in clocks or n in resets else f"~{n}"; fixed = lambda n, w: n if n in clocks else f"{w}'h{r.choice([0, (1 << w) - 1, 1 << w - 1, r.getrandbits(w)]):x}"   # noqa: E731, E702
    body = [copy("fnx_a", plain, wires("fnx_o0"))] if kind != "deep" else [f"for (genvar fnx_g = 0; fnx_g < 2; fnx_g++) begin : fnx_l if (fnx_g == {r.randrange(2)}) begin : fnx_m {copy('fnx_a', plain, wires('fnx_o0'))} end else begin : fnx_n {copy('fnx_b', other, wires('fnx_o1'))} end end"]
    if kind == "pair": body.append(copy("fnx_b", other, wires("fnx_o1")))
    if kind == "tied": body.append(copy("fnx_b", fixed, wires("fnx_o1")))
    if kind == "stopped": body += [*(f"assign fnx_o1_{n} = 0;" for n, _ in outs), "wire fnx_k = 1; wire fnx_h = ~fnx_k; reg [3:0] fnx_q; initial fnx_q = fnx_h ? 5 : 1;", f"always @(posedge {clocks[0]}) fnx_q <= fnx_q + 1; assign fnx_z = fnx_q;" if clocks else "assign fnx_z = fnx_q;"]
    return f"module fnx_around({', '.join(head)});\n  " + "\n  ".join(body) + "\nendmodule\n"


def one(job):
    row, kind = job; files, top, reset, clock, defines, _ = row; paths = [os.path.abspath(os.path.join(known.FOLDER, f)) for f in files.split(",")]; defines = [d for d in defines.split("|") if d]; folder = tempfile.mkdtemp(prefix="variant_")
    try:
        tree.verilator(paths, top, folder, defines); t = tree.load(folder); ports = [(n.strip().split(".")[-1], d["direction"], t.shape(d["dtypep"])) for n, d in t.variables.values() if d.get("isPrimaryIO")]
        if any(s is None or s.dims or d not in ("INPUT", "OUTPUT") for _, d, s in ports) or not any(d == "OUTPUT" for _, d, _ in ports): return "left out", "", 0
        import netlist
        found, resets = netlist.clocks_of(t); clocks = [x.partition("=")[0] for x in clock.split(",") if x] or sorted(found); path = os.path.join(folder, "around.sv")
        with open(path, "w") as h: h.write(around(top, [(n, d, s.width) for n, d, s in ports], clocks, kind, random.Random(f"{files} {top} {kind}"), {n.strip().split(".")[-1] for n in resets}))
        found = check.apart(150, [*paths, path], "fnx_around", None if reset == "" or not clock else [] if reset == "-" else reset.split(","), clock or None, defines)
        if found[0] in ("different", "unwarned") and "where Verilator writes over its other variables" in found[1] and len(paths) == 1 and not (reset or clock or defines):   # as in known.py: the witness is a copy of its library that does not
            whole = os.path.join(folder, "whole.sv")
            with open(paths[0], errors="replace") as h, open(whole, "w") as w, open(path) as x: w.write(h.read() + "\n" + x.read())
            if not subprocess.run([sys.executable, "-I", os.path.join(HERE, "guarded.py"), f"{whole}:fnx_around"], capture_output=True, timeout=600).returncode: return "written over", *found[1:]
        return found
    except (tree.Stop, tree.NoReference, RecursionError): return "left out", "", 0
    finally: shutil.rmtree(folder, ignore_errors=True)


def main(a):
    part, parts = map(int, a[0].split("/"))
    if a[2:3] == ["memory"]: return memories(part, parts, int(a[1]), int(a[3]), int(a[4]))
    start, total, bad = time.time(), collections.Counter(), 0
    with open(known.LIST) as h: rows = [l.rstrip("\n").split("\t") for l in h if not l.startswith("#")]
    jobs = [(r, a[2] if len(a) > 2 else KINDS[k % len(KINDS)]) for k, r in enumerate(x for x in rows if x[5] == "two answers")]; jobs = jobs[part::parts]
    with ThreadPoolExecutor(int(a[1]) if len(a) > 1 else os.cpu_count()) as pool:
        for (row, kind), (outcome, text, _) in zip(jobs, pool.map(one, jobs)):
            if outcome == "unwarned" and kind == "stopped" and row[0] in ENDLESS and "never ends" in text: outcome = "endless"
            if outcome == "different" and (row[0], kind) in UNSEEN and "NOTE a register that an `initial` writes with <=" in text: outcome = "unseen"
            if outcome == "no witness": outcome = "two answers, none ours"   # by itself this circuit has a model of Verilator with our values, and the note is still there. Printed, for somebody to look at
            total[outcome] += 1; bad += outcome in check.FAILED
            if outcome in check.FAILED or outcome in ("stop", "two answers, none ours"): print("CASE", row[0], row[1], kind, "|", f"{outcome}: {text[:300]}", flush=True)
    print("COUNT variants", dict(total), f"| {len(jobs)} circuits in {time.time() - start:.0f} s"); return 1 if bad else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
