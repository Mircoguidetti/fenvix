"""Every reason why the translator (traduttore-radice/front, only read) refuses a chip, not just the first: each process of the tree of Verilator is tried alone.

python3 -I survey.py FRONT_FOLDER TREE_FOLDER      TREE_FOLDER: output of tree.verilator"""
import collections
import re
import resource
import sys

sys.path.insert(0, sys.argv[1])
import netlist  # noqa: E402
import tree  # noqa: E402

resource.setrlimit(resource.RLIMIT_AS, (11 << 30,) * 2); sys.setrecursionlimit(100000)
t = tree.load(sys.argv[2]); found, places, total = collections.Counter(), {}, collections.Counter()


def note(kind, error):
    text = str(error); place = re.match(r"(line \d+): ", text); what = re.sub(r"^line \d+: ", "", text)[:160]
    found[kind, what] += 1; places.setdefault((kind, what), place.group(1) if place else "")


netlist.Netlist.start = lambda self: setattr(self, "init", {}) or setattr(self, "init_array", {})      # the `initial` blocks are tried below, one by one
real = netlist.Netlist.sort


def sort(self, active):
    try: real(self, active)
    except tree.Stop as e: note("process", e)


netlist.Netlist.sort = sort
n = netlist.Netlist(t, {})
for kind, processes in (("initial", n.initial), ("edge", n.edge), ("comb", n.comb)):
    for p in processes:
        total[kind] += 1
        try: n.runner().block(p.node.get("stmtsp", []), netlist.State(n.g.const(1, 1)))
        except tree.Stop as e: note(kind, e)
        except Exception as e: note(kind, f"{type(e).__name__}: {e}")
print("processes:", dict(total))
bits = words = 0
for v in {v for p in n.edge for v in n.written(p.node)}:
    s = t.shape(t.variables[v][1]["dtypep"])
    if s: bits += s.width * (s.words() if s.dims else 1)
print("bits written on an edge, memories included:", bits)
for (kind, what), k in found.most_common(): print(f"{k}\t{kind}\t{what}\t{places[kind, what]}")
print("edges:", len(n.senses), "different conditions that start processes")
