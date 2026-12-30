"""Does the judge excuse a mistake of ours? One node of the tree that the translator reads is made wrong (another operator, another number, another variable, two sides exchanged, a statement lost or moved, the other edge of a clock), while
the C++ of Verilator is made from the right one: that is what happens when the translator reads something in the wrong way. Then the whole judge (check.py) looks at the circuit, with its notes, the other models of Verilator, the values that
the C++ does not define and all that may excuse a difference: `unseen.py` puts its mistakes later, in the netlist, and does not go through these. A mistake that changes the outputs in 2,000 ticks from the beginning has to be `different`.

  python3 -I misread.py COUNT SEED [PART/PARTS] [JOBS]          COUNT of the known circuits (casi/known.tsv), chosen by the seed, with EACH mistakes in each one
  python3 -I misread.py memory COUNT SEED [PART/PARTS] [JOBS]   the same, only with circuits that have an array of more than 64 words: there the proof speaks of the whole array, and the bench of its words
  python3 -I misread.py FILE.sv:TOP...
Prints the mistakes that are called something else; EXCUSED where the outcome is a good one and the text does not say NOT PROVED,
or says it but has called the difference a value that the C++ does not define, and there is no note about that value that the right circuit does not have.
THE OTHER ANSWER: the models of Verilator are not equal on the right circuit, and with the mistake ours is worth what another one of them is: to be looked at, not a hole."""
import collections
import os
import random
import re
import shutil
import sys
import tempfile
import time
from concurrent.futures import ProcessPoolExecutor, as_completed

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.setrecursionlimit(20000)
import check  # noqa: E402
import netlist  # noqa: E402
import tree  # noqa: E402
import unseen  # noqa: E402

EACH, TIME = 4, 200
OTHER = {"ADD": "SUB", "SUB": "ADD", "AND": "OR", "OR": "AND", "XOR": "OR", "LT": "LTE", "LTE": "LT", "GT": "GTE", "GTE": "GT", "LTS": "LT", "GTS": "GT", "GTES": "GTS", "LTES": "LTS", "EXTENDS": "EXTEND", "SHIFTRS": "SHIFTR", "EQ": "NEQ",
         "NEQ": "EQ", "MULS": "MUL", "LOGAND": "LOGOR", "LOGOR": "LOGAND", "REDOR": "REDXOR", "REDAND": "REDOR"}


def large(files):
    """there is an array of more than 64 words, with its size written as a number"""
    for f in files:
        with open(f, errors="replace") as h: text = h.read()
        if any(max(int(a), int(b or 0)) > 64 for a, b in re.findall(r"\w\s*\[(\d+)(?::(\d+))?\]\s*[;,=)]", text)): return True
    return False


def spoil(t, key):
    """changes one place of the tree t, always the same one for the same key; returns what it is, or None if there is nothing to change"""
    r, ways, nodes = random.Random(key), collections.defaultdict(list), [n for a in t.active for n in tree.walk(a)]; reads = collections.defaultdict(list)
    for n in nodes:
        if n["type"] == "VARREF" and n.get("access") == "RD": reads[n.get("dtypep")].append(n)

    def exchange(n, a, b): n[a], n[b] = n[b], n[a]

    def number(n):
        w, _, h = n["name"].partition("'"); n["name"] = f"{w}'{'sh' if h[0] == 's' else 'h'}{int(h.lstrip('sh'), 16) ^ 1 << r.randrange(max(1, int(w))):x}"

    def variable(n): x = r.choice([x for x in reads[n["dtypep"]] if x["varScopep"] != n["varScopep"]]); n.update({k: x[k] for k in ("varScopep", "varp", "name") if k in x})
    for n in nodes:
        k, both = n["type"], "lhsp" in n and "rhsp" in n
        if k in OTHER: ways[f"{k} read as {OTHER[k]}"].append((dict.__setitem__, n, "type", OTHER[k]))
        if k == "IF" and n.get("elsesp"): ways["if exchanged"].append((exchange, n, "thensp", "elsesp")); ways["else lost"].append((dict.__setitem__, n, "elsesp", []))
        if k == "COND": ways["choice exchanged"].append((exchange, n, "thenp", "elsep"))
        if k in ("SUB", "CONCAT") and both and n["lhsp"][0].get("dtypep") == n["rhsp"][0].get("dtypep"): ways[f"{k} exchanged"].append((exchange, n, "lhsp", "rhsp"))
        if k == "CONST" and tree.number(n) is not None and "'" in n["name"] and n["name"][0].isdigit(): ways["number"].append((number, n))
        if k == "SENITEM" and n.get("edgeType") in ("POS", "NEG"): ways["edge"].append((dict.__setitem__, n, "edgeType", "NEG" if n["edgeType"] == "POS" else "POS"))
        if k == "VARREF" and n.get("access") == "RD" and any(x["varScopep"] != n["varScopep"] for x in reads[n["dtypep"]][:50]): ways["variable"].append((variable, n))
        for s in ("stmtsp", "thensp", "elsesp"):
            l = n.get(s) or []
            for i, x in enumerate(l):
                if x["type"] == "ASSIGNDLY" or x["type"] == "ASSIGN" and k != "ALWAYS": ways["statement lost"].append((dict.__setitem__, n, s, l[:i] + l[i + 1:]))
                if i and x["type"] in ("ASSIGN", "ASSIGNDLY") and l[i - 1]["type"] == x["type"]: ways["statements exchanged"].append((dict.__setitem__, n, s, [*l[:i - 1], x, l[i - 1], *l[i + 1:]]))
    if not ways: return None
    what = r.choice(sorted(ways)); do, *given = r.choice(ways[what]); do(*given); return what


def one(row, turn, seed):
    """(outcome, what has been changed, text of the judge)"""
    files, top, resets, clock = row; key, folder, what = f"{seed} {turn} {top}", tempfile.mkdtemp(prefix="misread_"), None
    try:
        tree.verilator(files, top, folder); nets = []; make = lambda t: (n := netlist.translate(t, given, lambda: tree.divisions(files, top), False, True), nets.append(n[1]))[0][0]; load = lambda: tree.load(folder, (files, top, ()))   # noqa: E731
        t = load(); given = check.clocks(clock) if clock else check.periods(netlist.clocks_of(t)[0])[0]; right, wrong = make(load()), load(); what = spoil(wrong, key)
        if what is None: return "nothing to change", "", ""
        try: other = make(wrong)
        except (tree.Stop, netlist.Loop): return "stops", what, ""
        except Exception as e: return "stops", what, repr(e)   # a tree that Verilator would never write
        if unseen.together(right, other): return "no difference", what, ""
        first, second = ({x[0] if isinstance(x, tuple) else str(x) for x in n.notes()} for n in nets); new = second - first   # what the judge says only of the circuit with the mistake: who reads it is told
    except (tree.Stop, tree.NoReference, netlist.Loop, RecursionError): return "nothing to change", "", ""
    finally: shutil.rmtree(folder, ignore_errors=True)
    outcome, text, _ = check.apart(TIME, files, top, resets=resets, clock=clock or None, misread=key); return outcome, what + (" | A NEW NOTE" if any("leaves from the time before" in x for x in new) else ""), text


def main(a):
    start, total, bad, wide = time.time(), collections.Counter(), 0, a[0] == "memory"; a = a[wide:]; part, parts, jobs, seed = 0, 1, os.cpu_count(), 0; twice = set()
    if ":" in a[0]: rows = [([os.path.abspath(f)], top, None, "") for f, _, top in (x.partition(":") for x in a)]
    else:
        seed = int(a[1])
        if len(a) > 2: part, parts = map(int, a[2].split("/"))
        if len(a) > 3: jobs = int(a[3])
        with open(unseen.LIST) as h: known = [x.split("\t") for x in h.read().splitlines() if x[0] != "#"]
        known = [x for x in known if x[5] in ("same", "two answers") and not x[4] and (not wide or large([os.path.join(unseen.FOLDER, f) for f in x[0].split(",")]))]
        twice = {(os.path.join(unseen.FOLDER, x[0].split(",")[0]), x[1]) for x in known if x[5] == "two answers"}
        rows = [([os.path.join(unseen.FOLDER, f) for f in x[0].split(",")], x[1], None if not x[2] or not x[3] else [] if x[2] == "-" else x[2].split(","), x[3]) for x in random.Random(seed).sample(known, int(a[0]))][part::parts]
    with ProcessPoolExecutor(jobs, initializer=unseen.quiet) as pool:
        todo = {pool.submit(one, x, k, seed): (x, k) for x in rows for k in range(EACH)}
        for done in as_completed(todo):
            row, turn = todo[done]; outcome, what, text = done.result(); total[outcome] += 1
            if not sum(total.values()) % 20: print(dict(total), file=sys.stderr, flush=True)
            if outcome in ("different", "nothing to change", "stops", "no difference"): continue
            word = "SEEN AS" if outcome in ("unwarned", "no witness") else "DECLARED" if "NOT PROVED" in text and ("does not define" not in text or "A NEW NOTE" in what) else "NOT DONE" if outcome in ("slow", "broken") else "THE OTHER ANSWER" if outcome == "two answers" and (row[0][0], row[1]) in twice else "EXCUSED"; bad += word == "EXCUSED"; total[word] += 1
            print(word, os.path.relpath(row[0][0], unseen.FOLDER), row[1], turn, "|", what, "|", outcome, "|", text[:500], flush=True)
    print("COUNT misread |", len(rows), "circuits", dict(total), f"| {time.time() - start:.0f} s"); return bool(bad)


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
