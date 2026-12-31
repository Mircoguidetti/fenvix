"""The order that Verilator has given to the processes, read from its own tree after the pass "sched". Two questions of netlist.py have an answer only there:
  - when two processes start on the same edge and one reads (or writes) what the other writes, which one runs first;
  - when logic feeds itself, which wire keeps the old value.
Nothing is guessed: if the statements of a process are not found, or are mixed with those of the other one, the answer is None and the translation stops."""
import collections
import glob
import json
import os
import re

from tree import Stop, children, number, unspaced, walk

DELAYED = r"(^|\.)__V[dD]ly"   # names that Verilator makes for the values of <= that have not arrived yet
TEMPORARY = r"(^|\.)__V"


def mark(n, names):
    """what tells this node from the same one of another copy of a `generate for`: the name of a variable, or a constant place in it (`en[p]`, that is `en[1]` in the second one)"""
    if n["type"] == "VARREF": return names.get(n.get("varScopep"), n["name"])
    if n["type"] in ("SEL", "ARRAYSEL") and (x := n["fromp"][0])["type"] == "VARREF" and (k := number(n["lsbp" if n["type"] == "SEL" else "bitp"][0])) is not None: return names.get(x.get("varScopep"), x["name"]), n["type"], k


class Step:
    """one statement of the functions that run at a clock edge: names written and read, [(name, place in the source)] of every assignment inside, and the marks of its nodes"""

    def __init__(self, node, functions, names):
        self.writes, self.reads, self.assigned, self.marks = set(), set(), set(), set()
        stack, called = [(node, None)], set()
        while stack:
            n, place = stack.pop(); t = n["type"]; self.marks.add(mark(n, names))
            if t.startswith("ASSIGN") or t == "CMETHODHARD": place = n.get("loc")
            if t == "VARREF":
                name = names.get(n.get("varScopep"), n["name"])
                if n["access"] != "WR": self.reads.add(name)
                if n["access"] != "RD": self.writes.add(name); self.assigned |= {(name, place), (name, n.get("loc"))}
            if t == "CCALL" and n["funcp"] in functions and n["funcp"] not in called: called.add(n["funcp"]); stack.append((functions[n["funcp"]], place))
            stack += [(x, place) for x in children(n)]


class Schedule:
    def __init__(self, folder):
        self.names, self.twins, self.writers, self.families, self.placed, self.known, self.halves = {}, set(), {}, {}, {}, {}, {}   # placed: name -> {place in the source: steps}; name -> steps that write it; name of the source -> names of the C++ that take part in writing it with <=
        self.cuts, self.steps, self.act, functions, found = set(), [], 0, {}, glob.glob(os.path.join(folder, "Vt_*_sched.tree.json"))
        if len(found) != 1: return
        root = json.loads(unspaced(found[0]))
        stack, bodies = [root], {}; self.names = {n["addr"]: n["name"] for n in walk(root) if n["type"] == "VARSCOPE"}   # with the module, that a VARREF may leave out
        self.twins = {x for x, k in collections.Counter(self.names.values()).items() if k > 1}   # `\s.t ` and the `t` of the instance `s`
        while stack:
            n = stack.pop(); stack.extend(children(n))
            if n["type"] == "CFUNC":
                functions[n["addr"]] = n
                if n["name"] in ("_eval_body__act", "_eval_body__nba"): bodies[n["name"][-3:]] = n
            if n["type"] == "SENITEM" and n.get("edgeType") == "HYBRID": self.cuts |= {self.names.get(x.get("varScopep"), x["name"]) for x in walk(n) if x["type"] == "VARREF"}
        if "act" in bodies: self.follow(bodies["act"].get("stmtsp", []), functions); self.act = len(self.steps)   # the steps of the region `act`, that come before the others
        if "nba" in bodies: self.follow(bodies["nba"].get("stmtsp", []), functions)
        for k, s in enumerate(self.steps):
            for x in s.writes: self.writers.setdefault(x, []).append(k)
            for x, y in s.assigned: self.placed.setdefault(x, {}).setdefault(y, set()).add(k)
        for x in self.writers:
            y = re.sub(DELAYED + r"[A-Za-z0-9_]*?__(?=\w)", r"\1", x)
            if x != y: y = re.sub(r"_\d+$", "", y)   # V3SharedTmps.h puts one number after the name, always: the `q_1` of the source is another variable, whose copy is `__Vdly__q_1_7`
            self.families.setdefault(y, set()).add(x)

    def follow(self, stmts, functions):
        """the functions called one after the other, under the conditions that say what has started"""
        for n in stmts:
            if n["type"] == "IF" and any(x["type"] == "TRIGGERED" for x in walk(n["condp"][0])): self.follow(n.get("thensp", []), functions); self.follow(n.get("elsesp", []), functions)
            elif n["type"] == "STMTEXPR" and n["exprp"][0]["type"] == "CCALL": self.steps += [Step(x, functions, self.names) for x in functions[n["exprp"][0]["funcp"]].get("stmtsp", []) if x["type"] not in ("COMMENT", "VAR")]
            else: self.steps.append(Step(n, functions, self.names))

    def done(self, name, places, later=False):
        """numbers of the steps where a process, that has its statements at these places of the source, writes a variable, or what Verilator has made of it. later: not the variable itself"""
        if name in self.twins: raise Stop(f"{name}: two variables with the same full name, in a circuit where the order of the processes counts")
        key = name, frozenset(places), later   # the processes of a `generate for` are all at the same places
        if key not in self.known: family = self.families.get(name, ()); self.known[key] = frozenset(k for x in family if not later or x != name for y, some in self.placed.get(x, {}).items() if y in key[1] for k in some if x in self.steps[k].writes)
        return self.known[key]

    def of(self, names, places):
        """numbers of the steps where a process writes these variables; places: where its statements are in the source. None if some of them cannot be found"""
        out = set()
        for name in names:
            mine = self.done(name, places)
            if not mine: return None
            out = out | mine if out else mine
        return frozenset(out)

    def regions(self, steps):
        """which of the two halves of a passage these steps are in"""
        if steps not in self.halves: self.halves[steps] = {"act" if k < self.act else "nba" for k in steps or ()}
        return self.halves[steps]

    def at(self, name, places, later):
        """numbers of the steps where a process works out what it writes in a variable, None if they are not found. later: written with <= (then the step that copies the
        new value into the variable does not count)"""
        return frozenset(self.done(name, places, later)) or self.of([name], places)

    def turns(self, name, processes, marks):
        """for every process (its places in the source, the marks of its nodes) the step where it writes `name`; None if they are not all found, one after the other"""
        found = [self.of([name], p) for p in processes]
        if None in found: return None
        alike, at = {}, {}   # the copies of a `generate for` have the same places, so the same steps
        for k, steps in enumerate(found): alike.setdefault(steps, []).append(k)
        alike = [*alike.items()]
        for j, (steps, _) in enumerate(alike):
            for n in steps: at[n] = (*at.get(n, ()), j)
        if any(len(js) > 1 or len(alike[js[0]][1]) > 1 for js in at.values()):   # each step is of the only copy that has something of its own in it
            alone, found = {}, [set() for _ in found]
            for js in {*at.values()}:   # for the processes that share a step: {mark: the only one that has it}
                ks = [k for j in js for k in alike[j][1]]; times = collections.Counter(x for k in ks for x in marks[k]) if len(ks) > 1 else {}
                alone[js] = ks[0] if len(ks) == 1 else {x: k for k in ks for x in marks[k] if times[x] == 1}
            for n, js in at.items():
                whose = {alone[js]} if isinstance(alone[js], int) else {alone[js][x] for x in self.steps[n].marks if x in alone[js]}
                if len(whose) != 1: return None
                found[whose.pop()].add(n)
            if not all(found): return None
        spans = sorted((min(x), max(x)) for x in found)
        return [max(x) for x in found] if all(a[1] < b[0] for a, b in zip(spans, spans[1:])) else None

    def views(self, steps, wires, sources):
        """what these steps find in the variables that they read: {name: processes whose = has already arrived there}, for the names that depend on `sources`: {variable
        written with = by clocked processes: {step: process}}. wires: the names that combinational logic writes: a wire shows a new value only after its own step.
        None in place of the processes: not the same everywhere, or half of a wire is new and half is old"""
        near = lambda x, k: [j for j in self.writers.get(x, []) if (j < self.act) == (k < self.act)]   # noqa: E731   the steps of the same region that write x
        passes = lambda x: x in wires or re.search(TEMPORARY, x) and not re.search(DELAYED, x)   # noqa: E731
        cones = {}

        def shown(k, x):
            """the processes that x shows when step k reads it. A wire is worked out after the processes (`whole`), so it shows none"""
            return frozenset(p for j, p in sources[x].items() if j < k and (j < self.act) == (k < self.act)) if x in sources else frozenset()

        def cone(x, act):
            """all the processes of a region that x depends on"""
            if x in sources: return frozenset(p for j, p in sources[x].items() if (j < self.act) == act)
            if not passes(x): return frozenset()
            if (x, act) not in cones:
                cones[x, act], seen, todo, out = frozenset(), {x}, [x], set()
                while todo:
                    for j in near(todo.pop(), 0 if act else self.act):
                        for y in self.steps[j].reads - seen:
                            seen.add(y)
                            if y in sources: out |= cone(y, act)
                            elif passes(y): todo.append(y)
                cones[x, act] = frozenset(out)
            return cones[x, act]

        def whole(k, x):
            """x is one of `sources`, or a wire that is worked out only after step k"""
            return x in sources or not passes(x) or all(j > k for j in near(x, k))
        out, todo, seen = {}, [(k, x) for k in steps for x in self.steps[k].reads], set()
        while todo:
            k, x = todo.pop()
            if (k, x) in seen: continue
            seen.add((k, x))
            if x in sources or x in wires:
                if x not in sources and not cone(x, k < self.act): continue
                now = shown(k, x) if whole(k, x) else None; out[x] = now if out.get(x, now) == now else None
            elif passes(x) and any(j < k for j in near(x, k)): raise Stop(f"{x}: worked out before the process that reads it, in a circuit where the order of the processes counts")
        return out
