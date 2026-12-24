"""My own judge (round 11, reviewer A). Ports only. Model of a customer (no public variables) against the TEXT of the FNX-IR, read and run by a program of mine.
  python3 -I mine.py FILE TOP [clk=2@0,clk2=6@1] [ticks]"""
import os, re, sys, random, subprocess, tempfile, shutil, glob, json
R = os.environ.get("REPO", "/tmp/rev_g11_a/repo") + "/lab/rtl-fpga/"
sys.path.insert(0, R + "traduttore-radice/front"); sys.setrecursionlimit(20000)
import netlist, tree
W = "/tmp/rev_g11_a/w"; RT = "/tmp/rev_g11_a/rt"
VER = "/home/claude/strumenti/inst/bin/verilator"
ROOT = subprocess.run([VER, "--getenv", "VERILATOR_ROOT"], capture_output=True, text=True).stdout.strip()
INC = [f"-I{ROOT}/include", f"-I{ROOT}/include/vltstd"]
CXX = ["g++", "-std=c++17", "-fcoroutines", "-O0", "-w"]
MODES = {"plain": [], "O0": ["-O0"], "O3": ["-O3"], "pub": ["--public-flat-rw"], "x0": ["--x-initial", "0", "--x-assign", "0"], "nolp": ["-fno-life-post"]}


class Bad(Exception): pass


def runtime():
    if not os.path.exists(RT + "/ok"):
        open(RT + "/h.h", "w").write('#include "verilated.h"\n#include <cstdio>\n#include <vector>\n')
        subprocess.run([*CXX, *INC, "-x", "c++-header", RT + "/h.h", "-o", RT + "/h.h.gch"], check=True)
        for x in ("verilated", "verilated_threads", "verilated_dpi"): subprocess.run([*CXX, *INC, "-c", f"{ROOT}/include/{x}.cpp", "-o", f"{RT}/{x}.o"], check=True)
        open(RT + "/ok", "w").write("")


def mangle(n):
    n = n.strip(); n0 = "__0%02x" % ord(n[0]) if n[0].isdigit() else ""; n = n[1:] if n0 else n; return n0 + "".join(c if re.match(r"\w|\$", c) and c != "$" else "__0%02x" % ord(c) for c in n)


MAIN = r"""
template<class T> void in(const uint32_t*& p, T& v){ if constexpr(sizeof(T)<=4) v=(T)*p++; else { v=p[0]|(uint64_t)p[1]<<32; p+=2; } }
template<std::size_t N> void in(const uint32_t*& p, VlWide<N>& v){ for(std::size_t i=0;i<N;++i) v[i]=*p++; }
template<class T,std::size_t N> void in(const uint32_t*& p, VlUnpacked<T,N>& v){ for(std::size_t i=0;i<N;++i) in(p,v[i]); }
template<class T,std::size_t N> void in(const uint32_t*& p, T(&v)[N]){ for(std::size_t i=0;i<N;++i) in(p,v[i]); }
template<class T> void out(uint32_t*& p, const T& v){ if constexpr(sizeof(T)<=4) *p++=(uint32_t)v; else { *p++=(uint32_t)v; *p++=(uint32_t)(v>>32); } }
template<std::size_t N> void out(uint32_t*& p, const VlWide<N>& v){ for(std::size_t i=0;i<N;++i) *p++=v[i]; }
template<class T,std::size_t N> void out(uint32_t*& p, const VlUnpacked<T,N>& v){ for(std::size_t i=0;i<N;++i) out(p,v[i]); }
template<class T,std::size_t N> void out(uint32_t*& p, const T(&v)[N]){ for(std::size_t i=0;i<N;++i) out(p,v[i]); }
int main(int c,char**v){ auto* x=new VerilatedContext; x->fatalOnError(false); x->assertOn(false); auto* m=new Vc{x,"TOP"};
 std::vector<uint32_t> I(NI+1),O(NO+1); FILE* f=fopen(v[1],"rb"); FILE* g=fopen(v[2],"wb");
 while(fread(I.data(),4,NI+1,f)==NI+1){ const uint32_t* p=I.data()+1; uint32_t* q=O.data(); INS m->eval(); if(I[0]){ OUTS fwrite(O.data(),4,NO,g);} }
 fclose(g); fclose(f); return 0; }
"""


def words(w): return 1 if w <= 32 else 2 if w <= 64 else (w + 31) // 32


def model(files, top, ins, outs, opts, defines=()):
    """ins, outs: [(source name, Shape)]"""
    runtime(); d = tempfile.mkdtemp(prefix="m_", dir=W)
    r = subprocess.run([VER, "--cc", "--no-timing", "-Wno-fatal", "-Wno-lint", "-Wno-style", *opts, "--prefix", "Vc", "--top-module", top, "-Mdir", d, *(f"-D{x}" for x in defines), *(f"-I{x}" for x in sorted({os.path.dirname(os.path.abspath(f)) for f in files})), *files], capture_output=True, text=True)
    if r.returncode: raise Bad("verilator: " + r.stderr[:300])
    ni = sum(words(s.width) * s.words() for _, s in ins); no = sum(words(s.width) * s.words() for _, s in outs)
    t = MAIN.replace("NI", str(ni)).replace("NO", str(no)).replace("INS", "".join(f"in(p,m->{mangle(n)});" for n, _ in ins)).replace("OUTS", "".join(f"out(q,m->{mangle(n)});" for n, _ in outs))
    open(d + "/all.cpp", "w").write("".join(f'#include "{os.path.basename(x)}"\n' for x in sorted(glob.glob(d + "/Vc*.cpp"))) + t)
    r = subprocess.run([*CXX, "-include", RT + "/h.h", *INC, f"-I{d}", d + "/all.cpp", *(f"{RT}/{x}.o" for x in ("verilated", "verilated_threads", "verilated_dpi")), "-pthread", "-o", d + "/sim"], capture_output=True, text=True)
    if r.returncode: shutil.rmtree(d, ignore_errors=True); raise Bad("g++: " + r.stderr[:600])
    return d


def pack(shapes, vals):
    out = []
    for (n, s) in shapes:
        for v in vals[n]:
            k = words(s.width); out += [(v >> 32 * j) & 0xffffffff for j in range(k)]
    return out


def run(d, ins, outs, evals):
    import array
    a = array.array("I")
    for flag, vals in evals: a.append(flag); a.extend(pack(ins, vals))
    f = d + "/in.bin"; open(f, "wb").write(a.tobytes())
    r = subprocess.run([d + "/sim", f, d + "/out.bin"], capture_output=True, timeout=60)
    if r.returncode: raise Bad(f"sim: {r.returncode} {r.stderr[:100]}")
    b = array.array("I"); b.frombytes(open(d + "/out.bin", "rb").read()); no = sum(words(s.width) * s.words() for _, s in outs); res = []
    for k in range(len(b) // no if no else 0):
        at = k * no; o = {}
        for n, s in outs:
            w = words(s.width); l = []
            for _ in range(s.words()): l.append(sum(b[at + j] << 32 * j for j in range(w))); at += w
            o[n] = l
        res.append(o)
    return res


class Fnx:
    """reads the text of FNX-IR 2 and runs it"""
    def __init__(self, text):
        self.clocks, self.ins, self.regs, self.mems, self.outs, self.memw, self.next, self.dom, self.ar = {}, {}, {}, {}, [], [], {}, {}, {}
        body = []; width = {}
        S = lambda x, w: f"({x}-(({x}>>{w-1})<<{w}))"
        for l in text.split("\n"):
            p = l.split("//")[0].split()
            if not p: continue
            k = p[0]
            if k in ("fnxir", "modulo"): continue
            if k == "clock": self.clocks[p[1]] = (int(p[2]), int(p[3]))
            elif k == "in": self.ins[p[2]] = p[1][1:]; width[p[1][1:]] = int(p[3])
            elif k == "reg": self.regs[p[1][1:]] = int(p[4]); width[p[1][1:]] = int(p[3])
            elif k == "mem": self.mems[p[1][1:]] = int(p[4])
            elif k == "next": self.next[p[1][1:]] = p[2][1:]
            elif k == "dom": assert len(p) == 3; self.dom[p[1][1:]] = p[2]
            elif k == "areset": self.ar[p[1][1:]] = tuple(x[1:] for x in p[2:])
            elif k == "memw": assert len(p) == 6; self.memw.append((p[1][1:], p[2][1:], p[3][1:], p[4][1:], p[5]))
            elif k == "out": self.outs.append((p[1], p[2][1:]))
            else:
                i, op, w = p[0][1:], p[2], int(p[3]); a = [x[1:] for x in p[4:] if x[0] == "%"]; n = [int(x[1:]) for x in p[4:] if x[0] == "#"]; width[i] = w; M = (1 << w) - 1
                v = [f"v{x}" for x in a]; ws = [width.get(x, 0) for x in a]
                e = {"const": lambda: str(n[0]), "and": lambda: f"{v[0]}&{v[1]}", "or": lambda: f"{v[0]}|{v[1]}", "xor": lambda: f"{v[0]}^{v[1]}", "add": lambda: f"({v[0]}+{v[1]})&{M}", "sub": lambda: f"({v[0]}-{v[1]})&{M}", "mul": lambda: f"({v[0]}*{v[1]})&{M}",
                     "divu": lambda: f"({v[0]}//{v[1]} if {v[1]} else 0)", "modu": lambda: f"({v[0]}%{v[1]} if {v[1]} else 0)", "divs": lambda: f"sdiv({v[0]},{v[1]},{w})", "mods": lambda: f"smod({v[0]},{v[1]},{w})",
                     "shl": lambda: f"(({v[0]}<<{v[1]})&{M} if {v[1]}<{w} else 0)", "shru": lambda: f"({v[0]}>>{v[1]} if {v[1]}<{w} else 0)", "shrs": lambda: f"({S(v[0], w)}>>min({v[1]},{w}))&{M}",
                     "eq": lambda: f"int({v[0]}=={v[1]})", "ne": lambda: f"int({v[0]}!={v[1]})", "ult": lambda: f"int({v[0]}<{v[1]})", "ule": lambda: f"int({v[0]}<={v[1]})", "ugt": lambda: f"int({v[0]}>{v[1]})", "uge": lambda: f"int({v[0]}>={v[1]})",
                     "slt": lambda: f"int({S(v[0], ws[0])}<{S(v[1], ws[1])})", "sle": lambda: f"int({S(v[0], ws[0])}<={S(v[1], ws[1])})", "sgt": lambda: f"int({S(v[0], ws[0])}>{S(v[1], ws[1])})", "sge": lambda: f"int({S(v[0], ws[0])}>={S(v[1], ws[1])})",
                     "mux": lambda: f"({v[1]} if {v[0]} else {v[2]})", "extract": lambda: f"({v[0]}>>{n[0]})&{M}", "repl": lambda: f"{v[0]}*{sum(1 << j * ws[0] for j in range(w // ws[0]))}",
                     "concat": lambda: "|".join(f"({x}<<{sum(ws[j + 1:])})" for j, x in enumerate(v)), "memr": lambda: f"(M[{a[0]!r}][v{a[1]}] if v{a[1]}<{self.mems[a[0]]} else 0)"}[op]()
                body.append(f" v{i}={e}")
        load = [f" v{x}=I[{n!r}]" for n, x in self.ins.items()] + [f" v{x}=R[{x!r}]" for x in self.regs]
        need = lambda x: f"v{x}"
        code = ["def comb(I,R,M):"] + load + body + [" return {" + ",".join(f"{n!r}:{need(x)}" for n, x in self.outs) + "},locals()"]
        env = {"sdiv": sdiv, "smod": smod}; exec(compile("\n".join(code), "fnx", "exec"), env); self.comb = env["comb"]
        self.R = dict(self.regs); self.M = {m: [0] * d for m, d in self.mems.items()}
        self.used = {d for d in [*self.dom.values(), *(x[4] for x in self.memw)] if d != "*"}

    def outputs(self, I): self.o, self.v = self.comb(I, self.R, self.M); return self.o

    def edge(self, doms):
        v = self.v; new = {}
        for r in self.regs:
            d = self.dom[r]; ar = self.ar.get(r); q = self.R[r]
            if ar and v["v" + ar[2]]: q = v["v" + ar[1]]
            elif d == "*" or d in doms: q = v["v" + ar[1]] if ar and v["v" + ar[0]] else v["v" + self.next[r]]
            new[r] = q
        for m, en, at, x, d in self.memw:
            if (d == "*" or d in doms) and v["v" + en] and v["v" + at] < self.mems[m]: self.M[m][v["v" + at]] = v["v" + x]
        self.R = new


def sg(x, w): return x - ((x >> w - 1) << w)
def sdiv(a, b, w):
    if not b: return 0
    if w in (32, 64) and a == 1 << w - 1 and b == (1 << w) - 1: return 0
    a, b = sg(a, w), sg(b, w); q = abs(a) // abs(b); return (-q if (a < 0) != (b < 0) else q) & (1 << w) - 1
def smod(a, b, w):
    if not b: return 0
    a, b = sg(a, w), sg(b, w); r = abs(a) % abs(b); return (-r if a < 0 else r) & (1 << w) - 1


def lev(p, f, t): return int(t >= f and (t - f) % p < p // 2) if t >= 0 else 0


def special(r, w):
    k = r.random()
    if k < .6: return r.getrandbits(w)
    if k < .75: return r.getrandbits(w) & r.getrandbits(w) & r.getrandbits(w)
    if k < .85: return r.randrange(0, 5) & (1 << w) - 1
    return (r.choice((0, 1 << w, 1 << w - 1)) + r.choice((0, 0, 1, -1))) & (1 << w) - 1


RESET = re.compile(r"rst|reset|clr|clear|aset|preset", re.I)


def translate(files, top, clocks=None, defines=(), watch=False):
    folder = tempfile.mkdtemp(prefix="t_", dir=W)
    try:
        tree.verilator(files, top, folder, defines); t = tree.load(folder)
        if clocks is None:
            found, _ = netlist.clocks_of(t); clocks = {n: ((2, 0) if k == 0 else (6, 1) if k == 1 else (10, 3)) for k, n in enumerate(sorted(found))}
        fnx, net = netlist.translate(t, clocks, lambda: tree.divisions(files, top, defines), False, watch); return fnx, net
    finally: shutil.rmtree(folder, ignore_errors=True)


def stimulus(net, fnx, ticks, seed, aims=()):
    """(evals for the model, [(inputs, domains)] for the FNX)"""
    r = random.Random(seed); ins = [(net.names[v].strip(), net.shape(v), n) for v, n in net.inputs.items()]
    ck = {n: fnx.clocks[n] for _, _, n in ins if n in fnx.clocks} if hasattr(fnx, "clocks") else {}
    cur = {src: [0] * s.words() for src, s, _ in ins}; evals = [(0, {k: list(x) for k, x in cur.items()})]; steps = []; used = fnx.used; t = -1; k = 0; act = .5
    clocked = bool(ck)
    while k < ticks:
        t += 1
        if clocked:
            ed = set()
            for src, s, n in ins:
                if n in ck:
                    a, b = lev(*ck[n], t - 1), lev(*ck[n], t)
                    if a != b: ed.add(n if b else n + "~")
            if not ed: continue
            if not ed & used:
                for src, s, n in ins:
                    if n in ck: cur[src] = [lev(*ck[n], t)]
                evals.append((0, {k: list(x) for k, x in cur.items()})); continue
        if r.random() < .03: act = r.choice([.05, .3, .6, 1])
        for src, s, n in ins:
            if n in ck: continue
            for j in range(s.words()):
                if RESET.search(src) and s.width == 1: cur[src][j] ^= k > 0 and r.random() < (.08 if (cur[src][j] == 1) != bool(re.search(r"n$|_n|^n|b$|_ni", src)) else .3) or k == 1 and bool(re.search(r"n$|_n|^n|b$|_ni", src)) and r.random() < .7
                elif r.random() < act: cur[src][j] = r.choice(aims)[0] & (1 << s.width) - 1 if aims and r.random() < .1 else special(r, s.width)
        evals.append((1, {k: list(x) for k, x in cur.items()}))
        I = {}
        for src, s, n in ins:
            if n in ck: continue
            if s.dims: I.update({f"{n}[{j}]": x for j, x in enumerate(cur[src])})
            else: I[n] = cur[src][0]
        if clocked:
            steps.append((I, ed)); 
            for src, s, n in ins:
                if n in ck: cur[src] = [lev(*ck[n], t)]
            evals.append((0, {k: list(x) for k, x in cur.items()}))
        else: steps.append((I, set(used) | {"*"}))
        k += 1
    return evals, steps


def judge(files, top, clocks=None, ticks=400, seed=1, modes=("plain",), defines=(), keep=False):
    """(outcome, details). outcomes: same, different, two answers (some mode gives our values), stop, broken, noref"""
    files = [os.path.abspath(f) for f in files]
    try: fnx, net = translate(files, top, clocks, defines)
    except tree.NoReference as e: return "noref", str(e)
    except tree.Stop as e: return "stop", str(e)
    except Exception as e: return "broken", repr(e)[:300]
    if fnx.regs or fnx.mems: f = Fnx(fnx.testo())
    else:
        import fnx as fnx0; fnx.clocks = dict(fnx.clocks); f = Fnx(fnx0.Fnx.testo(fnx).replace("fnxir 0", "")) ; f.clocks = {}
    ins = [(net.names[v].strip(), net.shape(v)) for v in net.inputs]; outs = [(net.names[v].strip(), net.shape(v)) for v in net.outputs]; on = {net.names[v].strip(): n for v, n in net.outputs.items()}
    follow = {net.names[v].strip() for v in net.clock_outputs}
    if not outs: return "same", "no outputs"
    evals, steps = stimulus(net, f, ticks, seed)
    ours = []
    for I, ed in steps:
        o = f.outputs(I); ours.append({n: ([o[f"{on[n]}[{j}]"] for j in range(s.words())] if s.dims else [o[on[n]]]) for n, s in outs}); f.edge(ed)
    res = {}
    def one(mode):
        d = model(files, top, ins, outs, MODES[mode], defines)
        try: theirs = run(d, ins, outs, evals)
        finally: shutil.rmtree(d, ignore_errors=True)
        bad = []; dirty = 0
        for k, (a, b) in enumerate(zip(ours, theirs)):
            for n, s in outs:
                m = (1 << s.width) - 1
                if any(x & ~m for x in b[n]): dirty += 1
                if [x & m for x in b[n]] != a[n]: bad.append((k, n, a[n], b[n]))
        if len(ours) != len(theirs): bad.append((-1, "length", len(ours), len(theirs)))
        return bad
    try:
        for m in modes: res[m] = one(m)
        if any(res.values()):
            for m in MODES:
                if m not in res: res[m] = one(m)
    except Bad as e: return "noref", str(e)
    moved = {n: [0, 0] for n, _ in outs}
    for a in ours:
        for n, l in a.items():
            for x in l: moved[n][0] |= x; moved[n][1] |= ~x
    tot = sum(s.width for _, s in outs); mv = sum((a & b & (1 << s.width) - 1).bit_count() for (n, s) in outs for a, b in [moved[n]])
    note = f"{len(f.regs)} regs {len(f.mems)} mems, {mv * 100 // max(tot, 1)}% moved"
    if not any(res.values()): return "same", note
    first = next(b for b in res.values() if b)[0]; short = lambda l: [hex(x) for x in l[:3]] if isinstance(l, list) else l
    return ("different" if all(res.values()) else "two answers"), f"{ {m: len(b) for m, b in res.items()} } first: tick {first[0]} {first[1]} ours {short(first[2])} verilator {short(first[3])} | {note}"


if __name__ == "__main__":
    a = sys.argv[1:]; ck = None
    if len(a) > 2 and a[2] != "-": ck = {x.split("=")[0]: (int(x.split("=")[1].split("@")[0]), int((x.split("@") + ["0"])[1])) for x in a[2].split(",")}
    print(a[0], *judge(a[0].split(","), a[1], ck, int(a[3]) if len(a) > 3 else 400, modes=tuple(MODES) if os.environ.get("ALL") else ("plain",)))
