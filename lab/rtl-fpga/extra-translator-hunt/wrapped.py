"""The circuits of cases/ inside another module that changes their outputs a little. At the top of a circuit an output is a variable that Verilator never takes away; inside, its expression can move into the logic
that reads it, and more of the last passes of Verilator come into play.

  python3 -I wrapped.py [-j PROCESSES] [-Os] [-w] [TOPIC or TOPIC/CASE ...]      -w keeps the outcomes in results-wrapped.tsv (results-wrapped-Os.tsv)
Printed: the circuits with an outcome that is worse than the one of results.tsv."""
import concurrent.futures
import os
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import run  # noqa: E402

sys.path.insert(0, run.FRONT)
import tree  # noqa: E402

GOOD = {"equal", "stopped", "no reference", "two answers"}


def wrap(case):
    """(the same case with one more module on top, "") or (None, why not)"""
    topic, top, reset, clock, f = case; folder = tempfile.mkdtemp(prefix="wrap_")
    try:
        t = tree.load(tree.verilator([f], top, folder)); ports = [(n.strip().split(".")[-1], d["direction"] == "INPUT", t.shape(d["dtypep"])) for n, d in t.variables.values() if d.get("isPrimaryIO")]
    except (tree.Stop, tree.NoReference) as e: return None, str(e)[:200]
    finally: shutil.rmtree(folder, ignore_errors=True)
    if any(s is None or s.dims for _, _, s in ports): return None, "a port that is not a vector"
    name = f"wrap_{top}"; head = ["input flip_", *(f"{'input' if i else 'output'} [{s.width - 1}:0] {n}" for n, i, s in ports)]; inner = [(n, s.width) for n, i, s in ports if not i]
    body = [f"  wire [{w - 1}:0] {n}_in; assign {n} = {n}_in ^ {{{w}{{flip_}}}};" for n, w in inner]; ways = ", ".join(f".{n}({n if i else n + '_in'})" for n, i, _ in ports)
    with open(f) as h: text = h.read()
    out = os.path.join(run.OUT, "wrapped"); os.makedirs(out, exist_ok=True); path = os.path.join(out, name + ".sv")
    with open(path, "w") as h: h.write(text + "\n" + "\n".join([f"module {name}({', '.join(head)});", *body, f"  {top} inner_({ways});", "endmodule", ""]))
    return (topic, name, reset, clock, path), ""


def job(case):
    new, why = wrap(case)
    return (*case[:2], *(run.judge(new)[5:] if new else ("not wrapped", why)))


def main(a):
    jobs, write, kind, wanted = 4, False, "", set()
    while a:
        x = a.pop(0)
        if x == "-j": jobs = int(a.pop(0))
        elif x == "-w": write = True
        elif x == "-Os": kind = x
        else: wanted.add(x)
    if kind: run.other_judge(kind)
    with open(os.path.join(run.HERE, f"results{kind}.tsv")) as h: told = {tuple(l.split("\t")[:2]): l.split("\t")[5] for l in h}
    done = []
    with concurrent.futures.ThreadPoolExecutor(jobs) as pool:
        for r in pool.map(job, run.cases(wanted)):
            done.append(r); before = told.get(r[:2], "?")
            if r[2] not in GOOD | {"not wrapped", before}: print(f"{r[0]}/{r[1]}\t{before} -> {r[2]}\t{r[3][:300]}", flush=True)
    names = sorted({r[2] for r in done}); print("#", len(done), " ".join(f"{k}={sum(r[2] == k for r in done)}" for k in names))
    if write:
        with open(os.path.join(run.HERE, f"results-wrapped{kind}.tsv"), "w") as h: h.write("topic\ttop\toutcome\tline of check.py\n" + "".join("\t".join([*r[:3], " ".join(r[3].split())[:400]]) + "\n" for r in sorted(done)))


if __name__ == "__main__": main(sys.argv[1:])
