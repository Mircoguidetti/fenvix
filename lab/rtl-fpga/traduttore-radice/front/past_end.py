"""The note about writes past the end of an array or of a vector: is it there every time that it has to be? Each circuit has 24 writes at random positions; the position is also worked out by itself, with all its
bits, and Verilator says over all the inputs which ones go past the end. No comparison of values can see a missing note, because this circuit does what Verilator does.

  python3 -I past_end.py COUNT SEED [PART/PARTS] [JOBS]      prints the writes without a note, and the totals (a note that was not needed is only counted: it may be careful)"""
import os
import random
import resource
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ProcessPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.setrecursionlimit(20000)
import check  # noqa: E402
import netlist  # noqa: E402
import tree  # noqa: E402

MEMORY = 3 << 30   # for each program
WRITES, FIRST = 24, 4   # writes in each circuit; line of the first one
MAIN = '#include "Vt.h"\n#include <cstdio>\nint main() { auto* t = new Vt; unsigned o = 0; for (int x = 0; x < 512; x++) { t->p = x & 7; t->q = x >> 3 & 15; t->r = x >> 7; t->eval(); o |= t->ov; } printf("%u", o); }\n'


def position(r, deep, loop):
    if deep == 0 or r.random() < .15: return r.choice(["p", "q", "r"] * 2 + [str(r.choice([0, 1, 2, 3, 5, 7, 8, 9])), f"4'd{r.randrange(16)}", f"3'd{r.randrange(8)}", f"4'({r.randrange(12)})", "K", "L"] + ["i"] * (5 * loop))
    a, b = position(r, deep - 1, loop), position(r, deep - 1, loop)
    return r.choice((f"({a} + {b})", f"({a} + {b})", f"({a} - {b})", f"({a} * {b})", f"({a} / {r.choice((2, 3, 4))})", f"({a} % {r.choice((2, 3, 4, 8))})", f"({a} & {b})", f"({a} | {b})", f"({a} ^ {b})", f"({a} << {r.randrange(3)})",
                     f"({a} >> {r.randrange(3)})", f"({a} > {b} ? {a} : {b})", f"({a} < {r.randrange(9)} ? {a} : {b})", f"{{1'b0, {r.choice('pqr')}}}", f"{{{r.choice('pqr')}, 1'b{r.randrange(2)}}}", f"{r.choice((2, 3, 4, 5))}'({a})",
                     f"int'({a})", f"$unsigned({a})", f"{r.choice('pq')}[1:0]"))


def circuits(r):
    """(the circuit, the same positions with an output for each write that says if it goes past the end)"""
    lines, over, read = [], [], []
    for k in range(WRITES):
        size, loop = r.choice((2, 4, 8, 8, 16)), r.random() < .4; e = position(r, r.choice((1, 1, 2, 2, 3)), loop)
        what, where = r.choice(((f"logic [7:0] m{k} [{size}]", "[E]"), (f"logic [7:0] m{k} [{size}]", "[E][3:0]"), (f"logic [{size-1}:0] m{k}", "[E]"), (f"st [{size-1}:0] m{k}", "[E].b"), (f"logic [{size-1}:0][7:0] m{k}", "[E]"),
                                (f"logic [7:0] m{k} [3][{size}]", "[1][E]")))
        before = (f"if ({r.choice(('p == 3', 'p != 3', 'p >= 3', 'p < 3'))}'h{r.randrange(8)}) " if r.random() < .2 else "") + (f"for (int i = 0; i < {r.choice((2, 4, 8))}; i++) " if loop else "") + r.choice(("", "", "", f"if ({position(r, 1, loop)} < {size}) ", f"if ({e} < {size}) ", f"if (r != {r.randrange(4)}) "))
        write = f"{before}m{k}{where.replace('E', e)} <= d;"; lines.append(f"{what}; " + (f"task automatic w{k}; {write} endtask always_ff @(posedge clk) w{k}();" if r.random() < .25 else f"always_ff @(posedge clk) {write}")); over.append(f"ov[{k}] = 0; {before}if ({{8'b0, {{{e}}}}} >= {size}) ov[{k}] = 1;")   # as a number without a sign: a negative one is past the end too
        read.append(f"8'(^{{m{k}{'[1]' if '[3][' in what else ''}[p[0]]}})")
    signs = [r.choice(("", "signed ")) for _ in range(2)]
    text = lambda out, last: f"typedef struct packed {{logic a; logic [2:0] b;}} st;\nmodule t(input clk, input {signs[0]}[2:0] p, input {signs[1]}[3:0] q, input [1:0] r, input [7:0] d, output logic {out});\n localparam K = 3; localparam [3:0] L = 6;\n" + "\n".join(lines) + f"\n{last}\nendmodule\n"   # noqa: E731
    return text("[7:0] o", f"always_comb o = {' ^ '.join(read)};"), text(f"[{WRITES-1}:0] ov", "always_comb begin " + "\n".join(over) + " end"), lines


def one(seed):
    """[how many writes, those that go past the end, those of them without a note, the notes that were not needed, text]"""
    circuit, count, lines = circuits(random.Random(seed)); folder = tempfile.mkdtemp(prefix="past_"); path = lambda x: os.path.join(folder, x)   # noqa: E731
    try:
        for name, text in (("ref.sv", count), ("t.sv", circuit), ("m.cpp", MAIN)):
            with open(path(name), "w") as h: h.write(text)
        made = subprocess.run(["verilator", "--cc", "--exe", "--build", "--no-timing", "-Wno-fatal", "-Wno-lint", "-Wno-style", "--top-module", "t", "--prefix", "Vt", "-MAKEFLAGS", "OPT_GLOBAL=-O0 OPT_FAST=-O0 OPT_SLOW=-O0", "-Mdir", path("o"), "-o", "x",
                               path("ref.sv"), path("m.cpp")], capture_output=True, text=True)
        if made.returncode: return [0, 0, 0, 0, f"{seed} no reference: {made.stderr[:200]}"]
        past = int(subprocess.run([path("o/x")], capture_output=True, text=True, check=True).stdout)
        os.mkdir(path("v")); tree.verilator([path("t.sv")], "t", path("v")); t = tree.load(path("v"), ([path("t.sv")], "t", ())); net = netlist.translate(t, check.periods(netlist.clocks_of(t)[0])[0], None, False, True)[1]
        said = {x for p in net.edge for v in p.runner.against.values() for x in v} | {x.split(":")[0] for p in net.edge for x in p.runner.odd}; ran = {tree.place(p.node) for p in net.edge}; out = [0, 0, 0, 0, ""]
        for k, line in enumerate(lines):
            here = f"line {FIRST + k}"
            if here not in ran: continue
            bad, noted = past >> k & 1, here in said; out[0] += 1; out[1] += bad; out[2] += bad and not noted; out[3] += noted and not bad
            if bad and not noted: out[4] += f"\nWITHOUT A NOTE {seed} | {line}"
        return out
    except (tree.Stop, tree.NoReference) as e: return [0, 0, 0, 0, f"{seed} {type(e).__name__}: {str(e)[:150]}"]
    finally: shutil.rmtree(folder, ignore_errors=True)


def limited(): resource.setrlimit(resource.RLIMIT_AS, (MEMORY, MEMORY))   # with some of these circuits Verilator takes all the memory that there is


def main(a):
    count, seed = int(a[0]), int(a[1]); part, parts = map(int, a[2].split("/")) if len(a) > 2 else (0, 1); total = [0, 0, 0, 0]
    with ProcessPoolExecutor(int(a[3]) if len(a) > 3 else 4, initializer=limited) as pool:
        for *numbers, text in pool.map(one, range(seed + part, seed + count, parts)):
            total = [x + y for x, y in zip(total, numbers)]
            if text: print(text.strip(), flush=True)
    print(f"COUNT past the end | {total[0]} writes, {total[1]} may go past the end, without a note: {total[2]}; notes that were not needed: {total[3]}")
    return bool(total[2]) or not total[1]


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
