"""statements: = and <= mixed, arrays, loops, functions, tasks. python3 -I genf.py COUNT SEED"""
import sys, os, random, collections, time
from concurrent.futures import ThreadPoolExecutor
FRONT = os.environ.get("FRONT", "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
sys.dont_write_bytecode = True
sys.path.insert(0, FRONT)
import check
OUT = "/tmp/rev_g9_a/genF"
class G:
    def __init__(s, r):
        s.r = r; s.rd = [("d", 8), ("e", 8), ("k", 3), ("s", 1), ("t", 1)]; s.arr = []; s.L = []; s.n = 0; s.out = []; s.fn = []
    def nm(s, p): s.n += 1; return f"{p}{s.n}"
    def idx(s): r = s.r; return r.choice(["k", "k", "d[1:0]", "e[2:0]", "k + 1", "s", str(r.randrange(8)), "(k ^ e[2:0])"])
    def x(s, extra=(), d=0):
        r = s.r; pool = s.rd + list(extra); k = r.random(); n, w = r.choice(pool)
        if d > 2 or k < .3: return n
        if k < .4 and s.arr: a, dims, _ = r.choice(s.arr); return a + "".join(f"[{s.idx()}]" for _ in dims)
        if k < .5 and w > 1: return f"{n}[{s.idx()}]"
        if k < .56 and w > 3: return f"{n}[{s.idx()} {r.choice('+-')}: {r.randrange(1, 4)}]"
        if k < .75: return f"({s.x(extra, d+1)} {r.choice(['+', '-', '^', '&', '|', '*', '<<', '>>'])} {s.x(extra, d+1)})"
        if k < .83: return f"({s.x(extra, d+1)} {r.choice(['<', '==', '!=', '>='])} {s.x(extra, d+1)})"
        if k < .9: return f"({s.x(extra, d+1)} ? {s.x(extra, d+1)} : {s.x(extra, d+1)})"
        if k < .95 and s.fn: f = r.choice(s.fn); return f"{f}({s.x(extra, d+1)}, {s.x(extra, d+1)})"
        return f"{r.randrange(1, 9)}'d{r.randrange(2)}" if r.random() < .5 else f"{{{n}, {r.choice(pool)[0]}}}"
    def lhs(s, v):
        r = s.r; n, w, dims = v; q = n + "".join(f"[{r.choice([s.idx(), str(r.randrange(max(1, D))), 'k'])}]" for D in dims); k = r.random()
        if k < .6 or w < 4: return q
        if k < .75: return f"{q}[{r.randrange(w)}]"
        if k < .85: a = r.randrange(w); return f"{q}[{a}:{r.randrange(a + 1)}]"
        return f"{q}[{s.idx()} {r.choice('+-')}: {r.randrange(1, 4)}]" if r.random() < .6 else f"{q}[{s.idx()}]"
    def st(s, vs, ops, ex, d=0):
        r = s.r; k = r.random(); v = r.choice(vs); op = ops[v[0]]; ex2 = ex
        if d > 2 or k < .45: return f"{s.lhs(v)} {op} {s.x(ex2)};"
        if k < .65: return f"if ({s.x(ex2)}) begin {s.st(vs, ops, ex, d+1)} end" + (f" else begin {s.st(vs, ops, ex, d+1)} end" if r.random() < .6 else "")
        if k < .75: return f"case{r.choice(['', 'z', 'x'])} ({s.x(ex2)}) 0, 3: begin {s.st(vs, ops, ex, d+1)} end 3'b1{r.choice('01?')}{r.choice('01?')}: begin {s.st(vs, ops, ex, d+1)} end {'default: begin ' + s.st(vs, ops, ex, d+1) + ' end' if r.random() < .6 else ''} endcase".replace("case (", "casez (")
        if k < .85:
            i = s.nm("i"); n, w, dims = v
            if dims: tgt = n + "".join(f"[{r.choice([i, i + ' ^ k', str(r.randrange(D))])}]" for D in dims)
            else: tgt = f"{n}[{i}]" if w > 1 else n
            return f"for (int {i} = 0; {i} < {r.randrange(1, 5)}; {i} = {i} + 1) begin {f'if ({s.x(ex2 + [(i, 32)])}) ' if r.random() < .5 else ''}{tgt} {op} {s.x(ex2 + [(i, 32)])}; {f'if ({s.x(ex2)}) break;' if r.random() < .2 else ''} end"
        return s.st(vs, ops, ex, d+1) + " " + s.st(vs, ops, ex, d+1)
    def var(s, arrays=True):
        r = s.r; n = s.nm("v"); w = r.choice([1, 3, 4, 8, 8, 12]); dims = () if not arrays or r.random() < .65 else (r.choice([2, 3, 4, 8]),) if r.random() < .75 else (r.choice([2, 3]), r.choice([2, 4]))
        init = f" = {r.randrange(1 << w)}" if not dims and r.random() < .3 else ""
        s.L.append(f"  reg {r.choice(['', '', 'signed '])}[{w-1}:0] {n}{''.join(f' [0:{D-1}]' for D in dims)}{init};"); return n, w, dims
    def show(s, v):
        n, w, dims = v; s.out += [n + "".join(f"[{i}]" for i in ix) for ix in ([()] if not dims else [(i,) for i in range(dims[0])] if len(dims) == 1 else [(i, j) for i in range(dims[0]) for j in range(dims[1])])]; s.wd = getattr(s, "wd", 0) + w * (1 if not dims else dims[0] if len(dims) == 1 else dims[0] * dims[1])
    def func(s):
        f = s.nm("f"); a = [("x", 8), ("y", 4)]; save, s.arr = s.arr, []; b = " ".join(s.st([("z", 8, ()), (f, 8, ())], {"z": "=", f: "="}, a + [("z", 8)]) for _ in range(2)); s.arr = save
        s.L.append(f"  function automatic [7:0] {f}(input [7:0] x, input [3:0] y); reg [7:0] z; begin z = x; {f} = y; {b} end endfunction"); s.fn.append(f)
    def seq(s, blocking_visible):
        r = s.r; vs = [s.var() for _ in range(r.randrange(1, 4))]; ops = {v[0]: r.choice(["<=", "<=", "="]) if blocking_visible else "<=" for v in vs}
        ex = [(v[0], v[1]) for v in vs if not v[2]]; olda = s.arr; s.arr = s.arr + [(v[0], v[2], v[1]) for v in vs if v[2]]
        body = " ".join(s.st(vs, ops, ex) for _ in range(r.randrange(1, 5))); s.arr = olda; edge = r.choice(["posedge clk"] * 4 + ["negedge clk"])
        rs = r.random(); plain = [v for v in vs if not v[2]]
        if rs < .4 and plain: s.L.append(f"  always @({edge} or negedge rst_n) if (!rst_n) begin {' '.join(f'{v[0]} {ops[v[0]]} {r.randrange(1 << v[1])};' for v in plain)} end else begin {body} end")
        else: s.L.append(f"  always @({edge}) begin {body} end")
        for v in vs:
            s.show(v)
            if ops[v[0]] == "<=": (s.arr.append((v[0], v[2], v[1])) if v[2] else s.rd.append((v[0], v[1])))
    def comb(s):
        r = s.r; vs = [s.var() for _ in range(r.randrange(1, 3))]; ops = {v[0]: "=" for v in vs}; pre = []
        for v in vs:
            if not v[2]: pre.append(f"{v[0]} = {s.x()};")
            elif len(v[2]) == 1: i = s.nm("i"); pre.append(f"for (int {i} = 0; {i} < {v[2][0]}; {i} = {i} + 1) {v[0]}[{i}] = {s.x()};")
            else: i = s.nm("i"); j = s.nm("i"); pre.append(f"for (int {i} = 0; {i} < {v[2][0]}; {i} = {i} + 1) for (int {j} = 0; {j} < {v[2][1]}; {j} = {j} + 1) {v[0]}[{i}][{j}] = {s.x()};")
        ex = [(v[0], v[1]) for v in vs if not v[2]]; olda = s.arr; s.arr = s.arr + [(v[0], v[2], v[1]) for v in vs if v[2]]
        body = " ".join(s.st(vs, ops, ex) for _ in range(r.randrange(1, 4))); s.arr = olda
        s.L.append(f"  always {r.choice(['@*', '_comb'])[0:] if False else '@*'} begin {' '.join(pre)} {body} end")
        for v in vs: s.show(v); (s.arr.append((v[0], v[2], v[1])) if v[2] else s.rd.append((v[0], v[1])))
def module(name, r):
    g = G(r)
    if r.random() < .5: g.func()
    for _ in range(r.randrange(2, 5)): r.choice([lambda: g.seq(True), lambda: g.seq(True), g.comb])()
    g.seq(True)
    return f"module {name}(input clk, input rst_n, input [7:0] d, input [7:0] e, input [2:0] k, input s, input t, output [{g.wd-1}:0] o);\n" + "\n".join(g.L) + f"\n  assign o = {{{', '.join(g.out)}}};\nendmodule\n"
if __name__ == "__main__":
    count, seed = int(sys.argv[1]), int(sys.argv[2])
    def one(s):
        name = f"mf{s}"; f = f"{OUT}/{name}.sv"; open(f, "w").write(module(name, random.Random(f"f{s}")))
        r = check.apart(60, [f], name, ["rst_n"], "clk=2")
        if r[0] == "same" or r[0] == "stop": os.remove(f)
        return s, *r
    t = time.time(); tot = collections.Counter(); why = collections.Counter(); und = 0
    with ThreadPoolExecutor(2) as pool:
        for s, o, x, sec in pool.map(one, range(seed, seed + count)):
            tot[o] += 1; und += "does not define" in x
            if o in ("stop", "no reference"): why[x.split(": ", 1)[-1][:110]] += 1
            if o not in ("same", "stop", "no reference"): print(s, o, x[:250], flush=True)
    print(dict(tot), "undefined", und, f"{time.time()-t:.0f}s"); print("\n".join(f"  {n} {x}" for x, n in why.most_common(12)))
