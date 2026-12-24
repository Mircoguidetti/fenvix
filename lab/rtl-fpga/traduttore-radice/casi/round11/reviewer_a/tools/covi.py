"""which lines of the translator are never run by the known circuits and by the project's generators.  python3 -I cov.py known K/N | gen NAME COUNT   adds to covi.json"""
import sys, os, json, random, re, tempfile, shutil, time
R = "/tmp/rev_g11_a/repo/lab/rtl-fpga/traduttore-radice/"; F = R + "front/"; sys.path.insert(0, F); sys.setrecursionlimit(20000)
J = bool(os.environ.get('JUNK')); hit = {}; T = 3; m = sys.monitoring; m.use_tool_id(T, "cov")
W = ("tree.py", "execute.py", "netlist.py", "moment.py", "schedule.py", "graph.py")
pos = {}
def ins(code, off):
    f = code.co_filename
    if f.startswith(F) and os.path.basename(f) in W:
        p = pos.get(code) or pos.setdefault(code, list(code.co_positions())); a = p[off // 2]
        if a[0] is not None and a[2] is not None: hit.setdefault(os.path.basename(f), set()).add(tuple(a))
    return m.DISABLE
m.register_callback(T, m.events.INSTRUCTION, ins); m.set_events(T, m.events.INSTRUCTION)
import tree, netlist, check
def go(files, top, resets, clock, defines):
    d = tempfile.mkdtemp(prefix="cov_")
    try:
        tree.verilator(files, top, d, defines); t = tree.load(d); found, _ = netlist.clocks_of(t)
        ck = {c.split("=")[0]: (int(c.split("=")[1].split("@")[0]), int((c.split("@") + ["0"])[1])) for c in clock.split(",")} if clock else {n: (2, 0) if k == 0 else (6, 1) if k == 1 else (10, 3) for k, n in enumerate(sorted(found))}
        netlist.translate(t, ck, lambda: tree.divisions(files, top, defines), J, True); return "ok"
    except tree.Stop: return "stop"
    except tree.NoReference: return "noref"
    except Exception as e: return "exc " + repr(e)[:80]
    finally: shutil.rmtree(d, ignore_errors=True)
import collections; c = collections.Counter(); end = time.time() + int(os.environ.get('SEC','88'))
if sys.argv[1] == "files":
    for f in sys.argv[2:]:
        if time.time() > end: print("TIME", f); break
        c[go([os.path.abspath(f)], os.path.basename(f).rsplit(".", 1)[0], "", "", [])] += 1
elif sys.argv[1] == "known":
    k, n = map(int, sys.argv[2].split("/")); rows = [l.split("\t") for l in open(R + "casi/known.tsv").read().splitlines() if l[0] != "#"][k::n]
    for r in rows:
        if time.time() > end: print("TIME"); break
        c[go([os.path.abspath(R + "casi/" + f) for f in r[0].split(",")], r[1], r[2], r[3], [d for d in r[4].split("|") if d])] += 1
else:
    import fuzz, importlib
    g = sys.argv[2]; d = tempfile.mkdtemp(prefix="covg_"); s = int(sys.argv[3])
    while time.time() < end:
        s += 1; _, name, text = fuzz.circuit(s, g)
        f = f"{d}/{name}.sv"; open(f, "w").write(text); c[go([f], name, "", "", [])] += 1
    shutil.rmtree(d)
p = os.environ.get("OUT", "/tmp/rev_g11_a/covi.json"); old = json.load(open(p)) if os.path.exists(p) else {}
for f, s in hit.items(): old[f] = sorted({tuple(x) for x in old.get(f, [])} | s)
json.dump(old, open(p, "w")); print(dict(c), {f: len(x) for f, x in old.items()})
