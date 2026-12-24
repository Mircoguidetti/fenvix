"""My own judge: customer's Verilator (no public variables, default options) versus the FNX-IR, ports only.
FNX-IR is run by my own compiler to Python source (not the project's interpreter); optional: project's lowering."""
import os, re, sys, random, subprocess, tempfile, shutil, struct, hashlib, time
REPO = "/tmp/rev_g10_b/repo/lab/rtl-fpga/"
sys.path.insert(0, REPO + "traduttore-radice/front"); sys.setrecursionlimit(20000)
import netlist, tree
if os.environ.get("DIVFIX"):   # only to look past the crash of findings/div_crash*.v
    _d = netlist.Netlist.division
    netlist.Netlist.division = lambda self, i, args: _d(self, i, args) if self.g.nodes[i][3] else self.g.op(*self.g.nodes[i][:2], args)
VER = "/home/claude/strumenti/inst/bin/verilator"
ROOT = subprocess.run([VER, "--getenv", "VERILATOR_ROOT"], capture_output=True, text=True).stdout.strip()
INC = [f"-I{ROOT}/include", f"-I{ROOT}/include/vltstd"]
RT = "/tmp/rev_g10_b/rt"
CXX = ["g++", "-std=c++17", "-fcoroutines", "-O0", "-fPIC", "-w"]

def runtime():
    if not os.path.exists(RT + "/ok"):
        os.makedirs(RT, exist_ok=True)
        open(RT + "/h.h", "w").write('#include "verilated.h"\n')
        subprocess.run([*CXX, *INC, "-x", "c++-header", RT + "/h.h", "-o", RT + "/h.h.gch"], check=True)
        for x in ("verilated", "verilated_threads"): subprocess.run([*CXX, *INC, "-c", f"{ROOT}/include/{x}.cpp", "-o", f"{RT}/{x}.o"], check=True)
        open(RT + "/ok", "w").write("")

class Bad(Exception): pass

def cports(h, outs):
    """[(dir, cname, words32 per element, elements, width, kind, dims)]"""
    out = []
    for m in re.finditer(r"^\s+(?:VL_(IN|OUT)(8|16|64|W|)\((.*)\);|((?:::VlUnpacked<)+)::(CData|SData|IData|QData|VlWide<(\d+)>)(?:/\*(\d+):(\d+)\*/)?((?:, \d+>)+) &(\w+);)", h, re.M):
        if m.group(4):
            ds = [int(x) for x in re.findall(r"\d+", m.group(9))][::-1]; n = 1
            for x in ds: n *= x
            k = {"C": "8", "S": "16", "I": "", "Q": "64", "V": "W"}[m.group(5)[0]]; nm = m.group(10)
            out.append(("OUT" if nm in outs else "IN", nm, 2 if k == "64" else int(m.group(6)) if k == "W" else 1, n, int(m.group(7) or 0) + 1, k, ds)); continue
        d, k, a = m.groups()[:3]; a = re.sub(r"[&()]", "", a).split(",")
        n = a[0]; mm = re.match(r"(\w+)((?:\[\d+\])*)", n); name = mm.group(1); dims = 1
        for x in re.findall(r"\[(\d+)\]", mm.group(2)): dims *= int(x)
        hi, lo = int(a[1]), int(a[2]); w = hi - lo + 1
        out.append((d, name, 2 if k == "64" else int(a[3]) if k == "W" else 1, dims, w, k, None))
    return out

def build(files, top, opts=(), folder=None, defines=(), outs=()):
    runtime(); d = folder or tempfile.mkdtemp(prefix="c_", dir="/tmp/rev_g10_b/w")
    r = subprocess.run([VER, "--cc", "--no-timing", "-Wno-fatal", "-Wno-lint", "-Wno-style", *opts, "--prefix", "Vc", "--top-module", top, "-Mdir", d, *(f"-D{x}" for x in defines),
                        *(f"-I{x}" for x in sorted({os.path.dirname(os.path.abspath(f)) for f in files})), *files], capture_output=True, text=True)
    if r.returncode: raise Bad("verilator: " + r.stderr[:300])
    h = open(d + "/Vc.h").read(); ps = cports(h, outs); body = {"IN": "", "OUT": ""}
    for dr, n, wn, dims, w, k, ds in ps:
        for i in range(dims):
            e = f"m->{n}"
            if ds:
                ix = []; q = i
                for z in ds[::-1]: ix.insert(0, q % z); q //= z
                e += "".join(f"[{z}]" for z in ix)
            if dr == "IN": body[dr] += (f"{e}=p[0]|(uint64_t)p[1]<<32;p+=2;" if k == "64" else f"for(int j=0;j<{wn};++j){e}[j]=*p++;" if k == "W" else f"{e}=*p++;")
            else: body[dr] += (f"*q++=(uint32_t){e};*q++=(uint32_t)({e}>>32);" if k == "64" else f"for(int j=0;j<{wn};++j)*q++={e}[j];" if k == "W" else f"*q++={e};")
    ni = sum(wn * dims for dr, _, wn, dims, _, _, _ in ps if dr == "IN"); no = sum(wn * dims for dr, _, wn, dims, _, _, _ in ps if dr == "OUT")
    main = f"""#include "Vc.h"
#include <cstdio>
#include <vector>
int main(int c,char**v){{ auto* x=new VerilatedContext; x->commandArgs(c,v); x->fatalOnError(false); x->assertOn(false); auto* m=new Vc{{x}};
 std::vector<uint32_t> I({ni}+1),O({no}+1); FILE* f=fopen(v[1],"rb"); FILE* g=fopen(v[2],"wb");
 while(fread(I.data(),4,{ni}+1,f)=={ni}+1){{ uint32_t* p=I.data()+1; uint32_t* q=O.data(); {body['IN']} m->eval(); if(I[0]){{ {body['OUT']} fwrite(O.data(),4,{no},g);}} }}
 fclose(g); fclose(f); return 0; }}
"""
    open(d + "/main.cpp", "w").write(main)
    import glob
    cpps = sorted(glob.glob(d + "/Vc*.cpp"))
    open(d + "/all.cpp", "w").write("".join(f'#include "{os.path.basename(x)}"\n' for x in cpps) + '#include "main.cpp"\n')
    r = subprocess.run([*CXX, "-include", RT + "/h.h", *INC, f"-I{d}", d + "/all.cpp", RT + "/verilated.o", RT + "/verilated_threads.o", "-pthread", "-o", d + "/sim"], capture_output=True, text=True)
    if r.returncode: raise Bad("g++: " + r.stderr[:500])
    return d, ps, ni, no

def simulate(built, evals):
    """evals: [(flag, {port: [values]})] -> list of {port: [values]} for the flagged ones"""
    d, ps, ni, no = built; buf = bytearray()
    ins = [p for p in ps if p[0] == "IN"]; outs = [p for p in ps if p[0] == "OUT"]
    for flag, vals in evals:
        w = [flag]
        for _, n, wn, dims, _, _, _ in ins:
            for x in vals[n]:
                for j in range(wn): w.append(x >> 32 * j & 0xffffffff)
        buf += struct.pack(f"<{len(w)}I", *w)
    open(d + "/in.bin", "wb").write(buf)
    r = subprocess.run([d + "/sim", d + "/in.bin", d + "/out.bin"], capture_output=True, timeout=100)
    if r.returncode: raise Bad(f"model exit {r.returncode}: {r.stderr[-200:]}")
    data = open(d + "/out.bin", "rb").read(); n = len(data) // (4 * no) if no else 0; res = []
    for i in range(n):
        w = struct.unpack_from(f"<{no}I", data, 4 * no * i); at = 0; o = {}
        for _, name, wn, dims, wd, _, _ in outs:
            l = []
            for _ in range(dims): l.append(sum(w[at + j] << 32 * j for j in range(wn))); at += wn
            o[name] = l
        res.append(o)
    return res

def sg(e, w): return f"((({e})^{1 << w - 1})-{1 << w - 1})"
def sdiv(x, y, w, rest):
    if y == 0: return 0
    if w in (32, 64) and x == 1 << w - 1 and y == (1 << w) - 1: return 0
    a = x - (1 << w) if x >> w - 1 else x; b = y - (1 << w) if y >> w - 1 else y
    q = abs(a) // abs(b); q = -q if (a < 0) != (b < 0) else q
    return (a - q * b if rest else q) & (1 << w) - 1

class Mine:
    """FNX-IR v2 compiled to one Python function"""
    def __init__(self, f):
        self.f = f; L = ["def step(I, R, M, edges):"]; W = f.larghezze
        for i, n, w in f.ingressi: L.append(f" v{i} = I[{n!r}]")
        for i in f.regs: L.append(f" v{i} = R[{i}]")
        for i, (op, w, a, k) in f.nodi.items():
            m = (1 << w) - 1; x = [f"v{z}" for z in a]
            if op == "const": e = str(k[0] & m)
            elif op in ("and", "or", "xor"): e = f"{x[0]} {dict([('and','&'),('or','|'),('xor','^')])[op]} {x[1]}"
            elif op in ("add", "sub", "mul"): e = f"({x[0]} {dict(add='+', sub='-', mul='*')[op]} {x[1]}) & {m}"
            elif op == "divu": e = f"{x[0]} // {x[1]} if {x[1]} else 0"
            elif op == "modu": e = f"{x[0]} % {x[1]} if {x[1]} else 0"
            elif op in ("divs", "mods"): e = f"sdiv({x[0]}, {x[1]}, {w}, {op == 'mods'})"
            elif op == "shl": e = f"({x[0]} << {x[1]}) & {m} if {x[1]} < {w} else 0"
            elif op == "shru": e = f"{x[0]} >> {x[1]} if {x[1]} < {w} else 0"
            elif op == "shrs": e = f"({sg(x[0], w)} >> min({x[1]}, {w})) & {m}"
            elif op in ("eq", "ne", "ult", "ule", "ugt", "uge"): e = f"int({x[0]} {dict(eq='==', ne='!=', ult='<', ule='<=', ugt='>', uge='>=')[op]} {x[1]})"
            elif op in ("slt", "sle", "sgt", "sge"): e = f"int({sg(x[0], W[a[0]])} {dict(slt='<', sle='<=', sgt='>', sge='>=')[op]} {sg(x[1], W[a[1]])})"
            elif op == "mux": e = f"{x[1]} if {x[0]} else {x[2]}"
            elif op == "extract": e = f"({x[0]} >> {k[0]}) & {m}"
            elif op == "concat":
                at = 0; parts = []
                for z in reversed(a): parts.append(f"(v{z} << {at})"); at += W[z]
                e = " | ".join(parts)
            elif op == "repl": e = f"{x[0]} * {sum(1 << W[a[0]] * z for z in range(w // W[a[0]]))}"
            elif op == "memr": e = f"(M[{a[0]}][{x[1]}] if {x[1]} < {f.mems[a[0]]['profondita']} else 0)"
            else: raise Bad("op " + op)
            L.append(f" v{i} = {e}")
        L.append(" out = {" + ", ".join(f"{n!r}: v{i}" for n, i in f.uscite) + "}")
        L.append(" if edges is None: return out, None"); L.append(" N = dict(R)")
        for i, d in f.regs.items():
            dom, port = f.dom_reg[i]; ar = f.areset.get(i); c = "True" if dom == "*" else f"{dom!r} in edges"; c += f" and v{port}" if port is not None else ""
            if ar: L.append(f" if v{ar[2]}: N[{i}] = v{ar[1]}\n elif {c}: N[{i}] = v{ar[1]} if v{ar[0]} else v{d['next']}")
            else: L.append(f" if {c}: N[{i}] = v{d['next']}")
        for m, d in f.mems.items():
            for (en, a, x), (dom, port) in zip(d["scritture"], f.dom_memw.get(m, [])):
                c = "True" if dom == "*" else f"{dom!r} in edges"; c += f" and v{port}" if port is not None else ""
                L.append(f" if {c} and v{en} and v{a} < {d['profondita']}: M[{m}][v{a}] = v{x}")
        L.append(" return out, N"); g = {"sdiv": sdiv}; exec(compile("\n".join(L), "fnx", "exec"), g); self.go = g["step"]
        self.R = {i: d["init"] for i, d in f.regs.items()}; self.M = {i: [0] * d["profondita"] for i, d in f.mems.items()}
        self.used = f.domini_usati() if f.regs or f.mems else set()

class Low:
    """the lowered circuit (version 0) run by the project's interpreter"""
    def __init__(self, f):
        import bench
        self.f = f; self.R = self.M = None; self.used = f.domini_usati() if f.regs or f.mems else set(); self.i = bench.Version2(f, True).i if self.used else None; self.m = Mine(f)
    def go(self, I, R, M, e):
        if not self.i: return self.m.go(I, {}, {}, e)
        self.i.imposta(I); o = self.i.valuta(); self.i.fronte(); return o, None

def lev(p, f, t): return int(t >= f and (t - f) % p < p // 2)

RESET = re.compile(r"rst|reset|clr|clear|por|arst|srst|^r_?n$", re.I); LOW = re.compile(r"_n$|_ni$|n$|_b$|_l$|^n", re.I)

def stim(r, names, ticks, mode, pool, resets=None):
    """values of the data inputs at every tick; names: {name: width}"""
    out = []; cur = {n: 0 for n in names}; hold = {n: r.choice((0, 0, .5, .9, .97)) if mode != "wild" else 0 for n in names}
    prob = {n: r.choice((.5, .5, .1, .9, .02, .98)) for n in names}; rs = [n for n in names if names[n] == 1 and (n in resets if resets is not None else RESET.search(n))]
    for k in range(ticks):
        for n, w in names.items():
            if n in rs and mode != "wild":
                act = 0 if LOW.search(n) else 1; on = k < 3 if mode == "tame" else (k < 3 and r.random() < .8) or r.random() < (.02 if cur[n] != act else .5) if k else r.random() < .7
                cur[n] = act if on else 1 - act; continue
            if r.random() < hold[n]: continue
            if w == 1: cur[n] = int(r.random() < (prob[n] if mode != "wild" else .5)); continue
            z = r.random(); m = (1 << w) - 1
            cur[n] = r.getrandbits(w) if z < .5 else r.choice(pool) & m if z < .75 and pool else r.choice((0, 1, 2, m, m >> 1, (m >> 1) + 1, m - 1, 3)) if z < .9 else (cur[n] + r.choice((1, -1))) & m
        out.append(dict(cur))
    return out

def constants(files):
    t = " ".join(open(f, errors="replace").read() for f in files); s = set()
    for b, d in re.findall(r"'s?([hdb])([0-9a-fA-F_]+)", t):
        try: s.add(int(d.replace("_", ""), dict(h=16, d=10, b=2)[b]))
        except ValueError: pass
    s |= {int(x) for x in re.findall(r"\b\d+\b", t)}
    return sorted(s)[:200]

def translate(files, top, clocks, defines=()):
    """clocks: {name: (period, phase)} or None (found by the tool)"""
    d = tempfile.mkdtemp(prefix="t_", dir="/tmp/rev_g10_b/w")
    try:
        tree.verilator(files, top, d, defines); t = tree.load(d); resets = None
        if clocks is None:
            found, resets = netlist.clocks_of(t); clocks = {n: ((2, 0), (6, 1), (4, 0), (10, 3))[k % 4] for k, n in enumerate(sorted(found))}
        fnx, net = netlist.translate(t, clocks, lambda: tree.divisions(files, top, defines)); return fnx, net, resets, clocks
    finally: shutil.rmtree(d, ignore_errors=True)

def group(cp):
    """port of C++ -> list of FNX names"""
    d, n, wn, dims, w, k = cp; return n

def run(files, top, clocks=None, ticks=2000, seeds=(1, 2, 3), opts=(), defines=(), modes=("tame", "mid", "wild"), tr=None, second=True, lowered=False, resets=None):
    """(outcome, text)"""
    try: fnx, net, rs, clocks = tr or translate(files, top, clocks, defines)
    except tree.Stop as e: return "stop", str(e)
    except tree.NoReference as e: return "noref", str(e)
    resets = resets if resets is not None else None
    b = None
    try:
        try: b = build(files, top, opts, None, defines, {n.split("[")[0] for n, _ in fnx.uscite})
        except Bad as e: return "noref", str(e)
        res = play(fnx, b, files, clocks, ticks, seeds, modes, resets, lowered)
        if res[0] == "same" and lowered == "both": res = play(fnx, b, files, clocks, min(ticks, 200), seeds[:2], modes, resets, True); res = res if res[0] == "same" else (res[0], "LOWERED " + res[1])
        if res[0] == "different" and second:
            for o in (["-O0"], ["--public-flat-rw"], ["--x-assign", "0", "--x-initial", "0"], ["-O0", "--x-assign", "0", "--x-initial", "0"], ["--public-flat-rw", "--x-assign", "0", "--x-initial", "0", "-fno-life-post"]):
                b2 = None
                try:
                    b2 = build(files, top, [*opts, *o], None, defines, {n.split("[")[0] for n, _ in fnx.uscite}); z = play(fnx, b2, files, clocks, ticks, seeds, modes, resets, lowered)
                    if z[0] == "same": return "two", f"{res[1]} || same as ours with {' '.join(o)}"
                except Bad as e: res = res[0], res[1] + f" ({o}: {e})"
                finally:
                    if b2: shutil.rmtree(b2[0], ignore_errors=True)
        return res
    finally:
        if b: shutil.rmtree(b[0], ignore_errors=True)

def play(fnx, b, files, clocks, ticks, seeds, modes, resets, lowered=False):
    d, ps, ni, no = b; ins = {i: (n, w) for i, n, w in fnx.ingressi}; pool = constants(files); names = {n: w for _, n, w in fnx.ingressi}
    cin = [p for p in ps if p[0] == "IN"]; used_clock = dict(fnx.clocks); outs = [p for p in ps if p[0] == "OUT"]
    known = set(names) | set(used_clock)
    def fn(p):   # names of FNX ports for a C++ port
        n = p[1]
        if n in known or any(x == n for x, _ in fnx.uscite): return [n]
        return [f"{n}[{k}]" for k in range(p[3])]
    onames = {n for n, _ in fnx.uscite}
    for s, mode in zip(seeds, modes * 3):
        r = random.Random(f"{s}{mode}"); M = Low(fnx) if lowered is True else Mine(fnx); data = stim(r, names, ticks, mode, pool, resets); evals = []; ours = []
        lv = {n: 0 for n in clocks}; now = {n: 0 for n in names}
        def ev(flag): evals.append((flag, {p[1]: [now.get(x, lv.get(x, 0)) for x in fn(p)] for p in cin}))
        ev(0); t = -1; last = -1; times = []
        for k in range(ticks):
            if M.used:
                t += 1
                while True:
                    e = {(n if lev(p, f, t) else n + "~") for n, (p, f) in fnx.clocks.items() if lev(p, f, t) != (lev(p, f, t - 1) if t else 0)}
                    if e & M.used: break
                    t += 1
                for u in range(last + 1, t):
                    c = {n: lev(p, f, u) for n, (p, f) in clocks.items()}
                    if c != lv: lv = c; ev(0)
                last = t
            else: e = set()
            now = {**now, **data[k]}; ev(1); times.append(t)
            o, N = M.go(now, M.R, M.M, e); ours.append(o); M.R = N
            if M.used:
                lv = {n: lev(p, f, t) for n, (p, f) in clocks.items()}; ev(0)
        theirs = simulate(b, evals)
        if len(theirs) != len(ours): return "noref", f"model stopped {len(theirs)}/{len(ours)}"
        for k, (o, th) in enumerate(zip(ours, theirs)):
            for p in outs:
                for x, v in zip(fn(p), th[p[1]]):
                    if x not in onames: return "noref", f"output {x} not in FNX"
                    if o[x] != v & (1 << p[4]) - 1: return "different", f"seed {s} {mode} tick {k} (t={times[k]}) {x}: ours {o[x]:#x}, Verilator {v:#x}"
    return "same", f"{len(fnx.regs)} regs {len(fnx.mems)} mems {len(fnx.nodi)} ops, {len(seeds)}x{ticks} ticks"

if __name__ == "__main__":
    a = sys.argv[1:]; ck = None
    if len(a) > 2 and a[2] != "auto": ck = {n: tuple(map(int, (z + "@0").split("@")[:2])) for n, z in (x.split("=") for x in a[2].split(","))}
    print(a[0], *run([os.path.abspath(x) for x in a[0].split(",")], a[1], ck, ticks=int(a[3]) if len(a) > 3 else 2000))
