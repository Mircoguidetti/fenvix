"""One variable of which a clocked process writes some elements, or some bits, and a combinational process others:

    assign h[0] = in;   for (genvar i = 0; i < N; i++) always_ff @(posedge clk) h[i + 1] <= h[i];

as in a line of registers, or in a grid of cells, that is written without a module for each cell. For the language they are many variables; in the tree they are one. Here it becomes two: the registers, in a variable of their own with
the same name, and the wire, that takes from them what the clocked processes wrote. It is what one gets by writing `assign h[i + 1] = r[i + 1]`, and everything else is done as for that. When it is not sure that no bit is written by
both, or that nobody can see the difference, the tree stays as it is, and the translation stops as soon as somebody reads the variable."""
from tree import walk


def split(tree, net):
    """changes the tree; True if it is worth translating again. net: a Netlist that has just been made from it"""
    done = [v for v in sorted(net.mixed, key=net.order.get) if apart(tree, net, v)]
    if done: tree.variables = {k: x for v, y in tree.variables.items() for k, x in ((v, y), *((r, tree.variables[r]) for r, w in tree.halves.items() if w == v and r in tree.variables)) if v not in tree.halves}
    return bool(done)


def apart(tree, net, v):
    """the same for one variable"""
    s, d = net.shape(v), tree.variables[v][1]; edge = [p for p in net.edge if v in net.written(p.node)]
    if v in net.inputs or s is None or not s.width or any(v in net.written(p.node) for p in net.initial) or d.get("valuep"): return False
    if any(x["type"] == "VARREF" and x.get("varScopep") == v for a in tree.active for i in tree.senses(a) for x in walk(i)): return False   # it starts a process: when it changes counts too
    places = [x for p in edge for n in walk(p.node) if n["type"] == "ASSIGNDLY" for x in walk(n["lhsp"][0]) if x["type"] == "VARREF" and x["varScopep"] == v and x.get("access") == "WR"]
    if len(places) != sum(x["type"] == "VARREF" and x.get("varScopep") == v and x.get("access") != "RD" for p in edge for x in walk(p.node)): return False   # written also with =, or passed to something that writes it
    if any(v in tree.touches(tree.at[x["funcp"]], a) for p in edge for x in walk(p.node) if x["type"] == "CCALL" for a in ("WR",)): return False
    writes = lambda ps: {x for p in ps for x in net.run(p).runner.writes.get(v, ())}   # noqa: E731
    clocked, wired = joined(writes(edge)), joined(writes(net.by_variable[v]))
    if s.dims: clocked = [(k * s.width, s.width) for k in sorted({k for a, n in clocked for k in range(a // s.width, (a + n - 1) // s.width + 1)})]   # an element is of one or of the other
    if not clocked or any(a < b + m and b < a + n for a, n in clocked for b, m in wired): return False

    r, var = f"{v}~r", f"{d['addr']}~r"; tree.at[var] = {k: x for k, x in d.items() if k not in ("isPrimaryIO", "direction", "declDirection")} | {"addr": var, "direction": "NONE", "varType": "VAR"}
    tree.at[r] = {**tree.at[v], "addr": r, "varp": var}; tree.variables[r] = (tree.variables[v][0], tree.at[var]); tree.halves[r] = v
    for x in places: x["varScopep"], x["varp"] = r, var
    home = next(a for a in tree.active if any(n is p.node for p in net.by_variable[v] for n in a.get("stmtsp", []))); loc = places[0]["loc"]

    def node(kind, **more):
        x = {"type": kind, "addr": f"{r}{len(tree.at)}", "loc": loc, **more}; tree.at[x["addr"]] = x; return x

    def place(which, low, n, access):
        """these bits of one of the two"""
        x = node("VARREF", name=tree.variables[v][0], dtypep=tree.at[v]["dtypep"], access=access, varp=which[1], varScopep=which[0])
        if s.dims:
            k, at = low // s.width, []; kind = tree.struct(tree.at[x["dtypep"]])
            for size in s.dims[::-1]: at.append(k % size); k //= size
            for size, k in zip(s.dims, at[::-1], strict=True):
                x = node("ARRAYSEL", dtypep=tree.below(kind), fromp=[x], bitp=[number(k, max(1, (size - 1).bit_length()))]); kind = tree.struct(tree.at[x["dtypep"]])
            return x
        return x if n == s.width else node("SEL", dtypep=vector(n), widthConst=n, fromp=[x], lsbp=[number(low, max(1, (s.width - 1).bit_length()))])

    def number(k, w): return node("CONST", name=f"{w}'h{k:x}", dtypep=vector(w))

    def vector(w):
        """the type `logic [w-1:0]`"""
        x = f"logic{w}~r"
        if x not in tree.at: tree.at[x] = {"type": "BASICDTYPE", "addr": x, "name": "logic", "keyword": "logic", "range": f"{w - 1}:0", "loc": loc}
        return x
    home["stmtsp"] = [*home["stmtsp"], *(node("ALWAYS", keyword="cont_assign", stmtsp=[node("ASSIGNW", dtypep=(x := place((v, d["addr"]), a, n, "WR"))["dtypep"], rhsp=[place((r, var), a, n, "RD")], lhsp=[x])]) for a, n in clocked)]
    return True


def joined(places):
    """the same bits, in as few pieces as possible"""
    out = []
    for a, n in sorted(places):
        if out and a <= sum(out[-1]): out[-1] = out[-1][0], max(sum(out[-1]), a + n) - out[-1][0]
        else: out.append((a, n))
    return out
