"""Which pieces of the translator no known circuit has ever run. Every line that translates needs a circuit that goes through it (PIANO.md 5.1): the two errors of round 11 in the
tables were in pieces that nobody had run, and thousands of random circuits did not show it.

  python3 -I covered.py [JOBS] [GENERATOR COUNT SEED]...     translates casi/known.tsv, then COUNT circuits of each generator, and prints the pieces never run
A piece that only stops the translation (`raise Stop`) or only prints is not listed. It only translates: check.py says if what comes out is right."""
import collections
import json
import os
import shutil
import sys
import tempfile
import types
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__)); FILES = ("tree.py", "execute.py", "netlist.py", "moment.py", "schedule.py", "graph.py", "cxx.py", "early.py")
sys.path[:0] = [HERE, os.path.join(HERE, "..", "casi", "a-caso")]
sys.setrecursionlimit(20000)
import check  # noqa: E402
import netlist  # noqa: E402
import tree  # noqa: E402

HIT, PLACES = {}, {}


def ran(code, offset):
    name = os.path.basename(code.co_filename)
    if name in FILES and os.path.dirname(code.co_filename) == HERE:
        if code not in PLACES: PLACES[code] = list(code.co_positions())
        HIT.setdefault(name, set()).add(PLACES[code][offset // 2])
    return sys.monitoring.DISABLE


def translate(job):
    """(outcome, {file: pieces run for the first time in this process})"""
    files, top, clock, defines, text = job; folder = tempfile.mkdtemp(prefix="cov_"); before = {f: set(x) for f, x in HIT.items()}
    try:
        if text: files = [os.path.join(folder, top + ".sv")]; open(files[0], "w").write(text)
        out = os.path.join(folder, "v"); os.mkdir(out); tree.verilator(files, top, out, defines); t = tree.load(out, (files, top, defines))
        for given in [check.clocks(clock)] if clock else check.periods(netlist.clocks_of(t)[0]):
            for junk in (False, True): netlist.translate(t, given, lambda: tree.divisions(files, top, defines), junk, True)[1].notes()
        end = "ok"
    except tree.Stop: end = "stop"
    except tree.NoReference: end = "no reference"
    except Exception as e: end = "broken " + repr(e)[:80]
    finally: shutil.rmtree(folder, ignore_errors=True)
    return end, {f: sorted(x - before.get(f, set()), key=str) for f, x in HIT.items()}


def begin():
    m = sys.monitoring; m.use_tool_id(3, "covered"); m.register_callback(3, m.events.INSTRUCTION, ran); m.set_events(3, m.events.INSTRUCTION)


def pieces(name):
    """{(first line, last line, first column, last column)} of all the code of a file"""
    with open(os.path.join(HERE, name)) as h: text = h.read()
    out, stack = set(), [compile(text, name, "exec")]
    while stack: c = stack.pop(); out |= {p for p in c.co_positions() if None not in p and c.co_name != "<module>"}; stack += [x for x in c.co_consts if isinstance(x, types.CodeType)]
    return text.split("\n"), out


def main(a):
    jobs = []
    with open(os.path.join(HERE, "..", "casi", "known.tsv")) as h: rows = [l.rstrip("\n").split("\t") for l in h if l[0] != "#"]
    for f, top, _, clock, defines, _ in rows: jobs.append(([os.path.abspath(os.path.join(HERE, "..", "casi", x)) for x in f.split(",")], top, clock, [d for d in defines.split("|") if d], None))
    if len(a) > 1:
        import fuzz
        for g, n, s in zip(a[1::3], a[2::3], a[3::3]):
            for k in range(int(n)): _, top, text = fuzz.circuit(int(s) + k, g); jobs.append(([], top, text.partition("\n")[0][4:].strip() if text.startswith("//C ") else "", [], text))
    total, hit = collections.Counter(), collections.defaultdict(set)
    with ProcessPoolExecutor(int(a[0]) if a else os.cpu_count(), initializer=begin) as pool:
        for end, new in pool.map(translate, jobs, chunksize=8):
            total[end] += 1
            for f, x in new.items(): hit[f] |= set(map(tuple, x))
    count = 0
    for f in FILES:
        lines, every = pieces(f); left = collections.defaultdict(list)
        for p in every - hit[f]:
            if p[0] == p[1]: left[p[0]].append((p[2], p[3]))
        for n in sorted(left):
            x = max(left[n], key=lambda y: y[1] - y[0]); piece = lines[n - 1].encode()[x[0]:x[1]].decode(errors="replace")
            if len(piece) < 3 or piece in ("None", "continue", "return") or "raise " in piece or "Stop(" in piece or f'raise Stop({piece}' in lines[n - 1] or piece.startswith(('f"', '"')) or lines[n - 1].strip().startswith(("def ", "class ", "import ", "from ", "@")): continue
            if (cut := lines[n - 1].encode()[:x[0]].decode(errors="replace")).rfind("raise ") > max(cut.rfind(";"), cut.rfind(": return")): continue
            count += 1; print(f"{f}:{n}: {piece[:150]}")
    print("COUNT covered", dict(total), f"| {len(jobs)} circuits | {count} lines with a piece never run")


if __name__ == "__main__": main(sys.argv[1:])
