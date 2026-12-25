"""dump.py FRONT OUT GENERATOR SEED COUNT : for each random circuit, the netlist (hash) and the notes, one line of JSON"""
import sys, os, json, tempfile, shutil, hashlib, time
F, out, kind, seed, count = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5]); sys.path.insert(0, F); sys.setrecursionlimit(20000)
import check, netlist, tree, fuzz
def text(x, d=0):
    if isinstance(x, dict): return "{" + ",".join(f"{text(k)}:{text(v)}" for k, v in x.items()) + "}"
    if isinstance(x, (list, tuple)): return "[" + ",".join(map(text, x)) + "]"
    if isinstance(x, (set, frozenset)): return "s" + text(sorted(map(repr, x)))
    if hasattr(x, "__dict__") and d < 1: return text(vars(x), d + 1)
    return repr(x) if isinstance(x, (int, str, bool, type(None))) else type(x).__name__
with open(out, "a") as h:
    for s in range(seed, seed + count):
        k, name, src = fuzz.circuit(s, None if kind == "-" else kind); d = tempfile.mkdtemp(prefix="dump_"); p = d + "/t.sv"; open(p, "w").write(src); os.mkdir(d + "/v")
        try:
            tree.verilator([p], name, d + "/v"); t = tree.load(d + "/v", ([p], name, ()))
            c = src.partition("\n")[0][4:].strip().partition(" ")[0] if src.startswith("//C ") else None
            clk = check.clocks(c) if c else check.periods(netlist.clocks_of(t)[0])[0]
            fnx, net = netlist.translate(t, clk, None, False, True); r = [len(fnx.nodi), len(fnx.regs), hashlib.md5(text(fnx).encode()).hexdigest()], sorted(net.notes())
        except tree.Stop as e: r = "stop", str(e)
        except tree.NoReference as e: r = "noref", ""
        except Exception as e: r = "BROKEN", repr(e)[:200]
        shutil.rmtree(d, ignore_errors=True); h.write(json.dumps([k, s, *r]) + "\n"); h.flush()
