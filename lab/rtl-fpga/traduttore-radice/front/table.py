"""Forms of the language in every place where they may stand, each one with the right value next to it: casi/tables/*.txt, one circuit for each line, `what comes before the module ||| what is inside of it`, @ is the number of
the line. Output y is the form, output e the right value, 16 bits. A line where the two are not the same has to have a remark: Verilator does not do what the standard says there, and we do as Verilator.
    table.py [PART/PARTS] [JOBS] [FILE...] [-v] [-copies]     -copies: the lines with a `localparam`, each one in two copies with different numbers (`copied`)"""
import glob
import os
import random
import re
import shutil
import sys
import tempfile
from concurrent.futures import ProcessPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.setrecursionlimit(20000)
import check  # noqa: E402
import netlist  # noqa: E402
import standard  # noqa: E402
import tree  # noqa: E402

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../casi/tables")
WIDE = {"a": "[15:0]", "s": "signed [7:0]", "i": "[3:0]", "n": "[2:0]", "m": "signed [3:0]", "c": ""}
EACH, VALUES = 60, 1500   # circuits in one file, values of the inputs


def run(job):
    """(the file, [(line, what happens, text)])"""
    name, first, lines = job; folder = tempfile.mkdtemp(prefix="table_"); path, out, many = folder + "/t.sv", [], len(lines)
    ports = ", ".join(f"input {w} {x}" for x, w in WIDE.items()); outs = "output logic [15:0] y, output [15:0] e"; made = []
    for k, x in enumerate(lines): before, _, inside = x.replace("@", str(first + k)).rpartition("|||"); made.append(f"{before.strip()} module t{k}({ports}, {outs}); {inside.strip()} endmodule")
    top = f"module top({ports}, output [{16 * many - 1}:0] g, h); " + " ".join(f"t{k} i{k}({', '.join(WIDE)}, g[{16 * k} +: 16], h[{16 * k} +: 16]);" for k in range(many)) + " endmodule"; refused = {}
    try:
        while True:
            with open(path, "w") as f: f.write("\n".join([*made, top]) + "\n")
            try: tree.verilator([path], "top", folder); t = tree.load(folder, ([path], "top", ())); _, net = netlist.translate(t, check.periods(netlist.clocks_of(t)[0])[0], lambda: tree.divisions([path], "top"), False, True); break
            except (tree.NoReference, tree.Stop) as e:   # without that circuit
                m = re.search(r"(?:/t\.sv:|\bline )(\d+)", str(e)); k = int(m[1]) - 1 if m else many
                if k >= many or k in refused: return name, [(first, "BROKEN", str(e)[:300])]
                refused[k] = str(e)[:200]; made[k] = f"module t{k}({ports}, {outs}); assign y = 0; assign e = 0; endmodule"
        notes = {}
        for x in [*standard.against(t, False, 9999), *net.notes(), *(f"{what}: {where}" for p in net.edge + net.comb + net.initial if p.runner for what, places in p.runner.against.items() for where in places)]:
            for k in re.findall(r"\bline (\d+)", x): notes.setdefault(int(k) - 1, set()).add(x[:110])
        g = net.g; named = {n.split(".")[-1]: v for v, n in net.names.items() if v in net.outputs}; both = [net.free.resolve(g.make("ref", 16 * many, (), (named[x], 0))) for x in "gh"]; r = random.Random(5); bad = {}
        for k in range(VALUES):
            values, memo = {}, {}; leaf = lambda i, k=k, values=values: values.setdefault(i, r.getrandbits(g.width(i)) if k % 3 else r.getrandbits(g.width(i)) & r.getrandbits(g.width(i)))   # noqa: E731
            a, b = (g.compute(x, memo, leaf) for x in both); d = a ^ b
            while d: k = ((d & -d).bit_length() - 1) // 16; d &= ~(0xffff << 16 * k); bad.setdefault(k, f"y = {a >> 16 * k & 0xffff:x}, right {b >> 16 * k & 0xffff:x}")
        for k in range(many): out.append((first + k, "refused" if k in refused else "MISSING" if k in bad and k not in notes else "noted" if k in bad else "not needed" if k in notes else "right", refused.get(k) or f"{bad.get(k, '')} {sorted(notes.get(k, ()))} | {lines[k]}"))
        return name, out
    finally: shutil.rmtree(folder, ignore_errors=True)


NUMBER = r"-?(?:(?:\d+)?'s?[dhb][0-9a-fA-FxXzZ?]+|\d+)"


def copied(line):
    """the same line with its `localparam T K = 5` made different in two copies: once in the two rounds of a `for` outside of a process, once as the parameters of a module that is there twice. y and e are those of the copy that has the
    values of the line: a remark that is worked out for all the copies together, or only for the first one, is lost here"""
    before, _, body = line.rpartition("|||"); got = []

    def other(v):
        if v[-1] in "xz?": return v[:-1] + "1"
        x = int(v[-1], 16); base = 2 if re.search("'s?b", v) else 8; return v[:-1] + f"{(x + 1) % base if x < base else x - 1:x}"
    body = re.sub(r"localparam ([^=;()]*?)((?:\w+@? = " + NUMBER + r"\s*,\s*)+\w+@? = " + NUMBER + ");", lambda m: " ".join(f"localparam {m[1]}{z.strip()};" for z in m[2].split(",")), body)
    body = re.sub(r"localparam ((?:[a-z]\w*\s+)*(?:\[[^\]]*\]\s*)*)(\w+@?) = (" + NUMBER + ");", lambda m: got.append(m.groups()) or "", body).strip(); before = before.strip()
    if not got or "assign e" not in body or re.search(r"\bimport\b", body): return   # outside of the block, the constant would no longer hide the one that the block imports
    yield f"{before} ||| for (genvar gg = 0; gg < 2; gg++) begin : G {' '.join(f'localparam {t}{k} = gg ? {other(v)} : {v};' for t, k, v in got)} logic [15:0] y; wire [15:0] e; {body} end assign y = G[0].y; assign e = G[0].e;"
    ports = ", ".join(f"input {w} {x}" for x, w in WIDE.items()); names = ", ".join(WIDE)
    yield (f"{before} module q@ #({', '.join(f'parameter {t}{k} = {v}' for t, k, v in got)})({ports}, output logic [15:0] y, output [15:0] e); {body} endmodule ||| logic [15:0] y2; wire [15:0] e2; "
           f"q@ #({', '.join(f'.{k}({other(v)})' for _, k, v in got)}) other({names}, y2, e2); q@ mine({names}, y, e);")


def main(a):
    told, twice = "-v" in a, "-copies" in a; a = [x for x in a if x not in ("-v", "-copies")]; part, parts = map(int, a.pop(0).split("/")) if a and re.fullmatch(r"\d+/\d+", a[0]) else (0, 1); jobs = int(a.pop(0)) if a and a[0].isdigit() else 2; work, count = [], {}
    for path in a or sorted(glob.glob(HERE + "/*.txt")):
        with open(path) as f: lines = [x.rstrip("\n") for x in f if x.strip() and x[0] != "#"]
        if twice:
            made = [list(copied(re.sub(r"/\*.*?\*/", "", x))) for x in lines]; lines = list(dict.fromkeys(y for x in made for y in x))
            if () in map(tuple, made): count["no copies"] = count.get("no copies", 0) + sum(not x for x in made)   # a line without a `localparam` that is a number
        work += [(os.path.basename(path), k, lines[k:k + EACH]) for k in range(0, len(lines), EACH)]
    with ProcessPoolExecutor(jobs) as pool:
        for name, found in pool.map(run, work[part::parts]):
            for k, what, text in found:
                count[what] = count.get(what, 0) + 1
                if what in ("MISSING", "BROKEN") or told and what != "right": print(what, name, k, "|", text[:600], flush=True)
    print("COUNT table |", sum(count.values()), "lines", count); return bool(count.keys() & {"MISSING", "BROKEN"})


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
