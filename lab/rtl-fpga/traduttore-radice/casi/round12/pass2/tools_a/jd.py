"""Giudice mio (revisore g11_b). Verilator come lo usa un cliente (opzioni di serie), solo le porte con l'interfaccia pubblica Vt.h,
FNX-IR valutato da un programma mio. Uso: python3 -I jd.py FILE[,FILE] TOP CLOCKS|- [ticks] [seed] [-Dx...] ; CLOCKS = clk=2,clk2=6@1"""
import os, sys, re, random, subprocess, tempfile, shutil, struct, json, glob, signal, resource, time, traceback
FRONT = os.environ.get("FRONT", "/tmp/rev_g12p2_a/repo/lab/rtl-fpga/traduttore-radice/front")
W = "/tmp/rev_g12p2_a"
os.environ["TMPDIR"] = W + "/tmp"; tempfile.tempdir = W + "/tmp"
sys.path.insert(0, FRONT); sys.setrecursionlimit(20000)
import tree, netlist  # il programma da giudicare
VER = os.path.join(os.environ["FNX_STRUMENTI"], "inst", "bin", "verilator")
VARIANTS = {"serie": [], "O0": ["-O0"], "O3": ["-O3"], "pub": ["--public-flat-rw"]}
LINT = ["-Wno-fatal", "-Wno-lint", "-Wno-style"]

class NoRef(Exception): pass
def _signal(self, m, s):
    """come Netlist.signal, ma ogni nodo si guarda una volta sola (altrimenti non finisce: rilievo ALTO-1). Solo per continuare a cercare altro"""
    g, x = self.g, m.resolve(s.node); stack, memo, seen = [x], {}, set()
    while stack:
        i = stack.pop()
        if i in seen: continue
        seen.add(i); op, w, args, numbers = g.nodes[i]
        if op == "extract": memo[i] = g.push(args[0], numbers[0], w, self.push_memo)
        elif op in ("and", "or", "xor", "mux", "concat"): stack += args
    return g.replace(x, memo) if memo else x


# ---------------------------------------------------------------- FNX-IR
def sg(v, w): return v - (1 << w) if v >> (w - 1) & 1 else v
def sdiv(x, y, w, rem):
    if y == 0: return 0
    a, b = sg(x, w), sg(y, w)
    if w in (32, 64) and a == -(1 << w - 1) and b == -1: return 0
    q = abs(a) // abs(b); q = -q if (a < 0) != (b < 0) else q
    return ((a - q * b) if rem else q) & (1 << w) - 1
def concat(ws, vs):
    r = 0
    for w, v in zip(ws, vs): r = r << w | v
    return r
def rep(v, w, n):
    r = 0
    for _ in range(n): r = r << w | v
    return r
class Fnx:
    """copia dei dati del FNX-IR e valutatore scritto da me"""
    def __init__(s, f):
        s.clocks = dict(f.clocks); s.f = f; W_ = f.larghezze
        s.ins = [(i, n, w) for i, n, w in f.ingressi]; s.outs = list(f.uscite)
        L = ["def go(I, R, M, D):"]; e = lambda i: f"v{i}"
        for k, (i, n, w) in enumerate(s.ins): L.append(f" v{i}=I[{k}]")
        s.regs = list(f.regs)
        for k, i in enumerate(s.regs): L.append(f" v{i}=R[{k}]")
        s.mems = list(f.mems); mi = {m: k for k, m in enumerate(s.mems)}
        for i, (op, w, a, n) in f.nodi.items():
            m = (1 << w) - 1; x = [e(q) for q in a]; wa = [W_.get(q) for q in a]
            if op == "const": t = str(n[0] & m)
            elif op in ("and", "or", "xor"): t = {"and": "&", "or": "|", "xor": "^"}[op].join(x)
            elif op in ("add", "sub", "mul"): t = f"({x[0]}{ {'add':'+','sub':'-','mul':'*'}[op]}{x[1]})&{m}"
            elif op == "divu": t = f"{x[0]}//{x[1]} if {x[1]} else 0"
            elif op == "modu": t = f"{x[0]}%{x[1]} if {x[1]} else 0"
            elif op in ("divs", "mods"): t = f"sdiv({x[0]},{x[1]},{w},{op=='mods'})"
            elif op == "shl": t = f"({x[0]}<<{x[1]})&{m} if {x[1]}<{w} else 0"
            elif op == "shru": t = f"{x[0]}>>{x[1]} if {x[1]}<{w} else 0"
            elif op == "shrs": t = f"(sg({x[0]},{w})>>min({x[1]},{w}))&{m}"
            elif op in ("eq", "ne", "ult", "ule", "ugt", "uge"): t = f"int({x[0]}{ {'eq':'==','ne':'!=','ult':'<','ule':'<=','ugt':'>','uge':'>='}[op]}{x[1]})"
            elif op in ("slt", "sle", "sgt", "sge"): t = f"int(sg({x[0]},{wa[0]}){ {'slt':'<','sle':'<=','sgt':'>','sge':'>='}[op]}sg({x[1]},{wa[1]}))"
            elif op == "mux": t = f"{x[1]} if {x[0]} else {x[2]}"
            elif op == "extract": t = f"({x[0]}>>{n[0]})&{m}"
            elif op == "concat": t = f"concat({tuple(wa)},({','.join(x)},))"
            elif op == "repl": t = f"rep({x[0]},{wa[0]},{w//wa[0]})"
            elif op == "memr":
                d = f.mems[a[0]]; t = f"M[{mi[a[0]]}][{x[1]}] if {x[1]}<{d['profondita']} else 0"
            else: raise Exception("op " + op)
            L.append(f" v{i}={t}")
        L.append(" O=(" + "".join(e(x) + "," for _, x in s.outs) + ")")
        L.append(" if D is None: return O,None")
        def on(dom, port): return ("True" if dom == "*" else f"{dom!r} in D") + (f" and v{port}==1" if port is not None else "")
        nx = []
        for i in s.regs:
            d = f.regs[i]; dom, port = f.dom_reg[i]; ar = f.areset.get(i); base = e(d["next"])
            if ar: base = f"(v{ar[1]} if v{ar[0]}==1 else {base})"
            t = f"({base} if {on(dom, port)} else v{i})"
            if ar: t = f"(v{ar[1]} if v{ar[2]}==1 else {t})"
            nx.append(t)
        L.append(" N=[" + ",".join(nx) + "]")
        for m in s.mems:
            for (en, ad, da), (dom, port) in zip(f.mems[m]["scritture"], f.dom_memw.get(m, [])):
                L.append(f" if v{en}==1 and v{ad}<{f.mems[m]['profondita']} and {on(dom, port)}: M[{mi[m]}][v{ad}]=v{da}")
        L.append(" return O,N"); ns = {"sdiv": sdiv, "sg": sg, "concat": concat, "rep": rep}
        exec(compile("\n".join(L), "fnx", "exec"), ns); s.go = ns["go"]
        s.R = [f.regs[i]["init"] for i in s.regs]; s.M = [[0] * f.mems[m]["profondita"] for m in s.mems]
        s.used = {f.dom_reg[i][0] for i in s.regs} | {x for l in f.dom_memw.values() for x, _ in l}
        s.used.discard("*")
def lev(P, F, t): return 1 if t >= 0 and (t - F) % P < P // 2 else 0
def edges(clocks, t):
    out = set()
    for n, (p, f) in clocks.items():
        a, b = lev(p, f, t - 1), lev(p, f, t)
        if a < b: out.add(n)
        if a > b: out.add(n + "~")
    return out

# ---------------------------------------------------------------- Verilator del cliente
CXX = ["g++", "-std=c++17", "-fcoroutines", "-O0", "-w", "-fPIC"]
def runtime():
    root = subprocess.run([VER, "--getenv", "VERILATOR_ROOT"], capture_output=True, text=True).stdout.strip(); d = W + "/rt"
    inc = [f"-I{root}/include", f"-I{root}/include/vltstd"]
    if not os.path.exists(d + "/ok"):
        open(d + "/h.h", "w").write('#include "verilated.h"\n#include "verilated_dpi.h"\n#include <cstdio>\n#include <vector>\n#include <string>\n')
        subprocess.run([*CXX, *inc, "-x", "c++-header", d + "/h.h", "-o", d + "/h.h.gch"], check=True)
        for x in ("verilated", "verilated_dpi", "verilated_threads", "verilated_random"): subprocess.run([*CXX, *inc, "-c", f"{root}/include/{x}.cpp", "-o", f"{d}/{x}.o"], check=True)
        open(d + "/ok", "w").close()
    return inc, d
DIRS = {}
def ports_of(folder, prefix="Vt"):
    """porte come le vede il cliente in Vt.h: [(dir, nome, larghezza, dims)]"""
    out = []
    for l in open(f"{folder}/{prefix}.h"):
        m = re.match(r"\s+VL_(IN|OUT|INOUT)(8|16|64|W)?\(&?\(?&?([\w]+)\)?((?:\[\d+\])*),(-?\d+),(-?\d+)(?:,(\d+))?\);", l)
        if m: out.append((m.group(1), m.group(3), int(m.group(5)) - int(m.group(6)) + 1, tuple(map(int, re.findall(r"\d+", m.group(4)))))); continue
        m = re.match(r"    ::VlUnpacked<(.*)> ?&(\w+);", l)
        if m:
            t = l.split("&")[0]; dims = tuple(int(x) for x in re.findall(r", (\d+)>", t))[::-1]; hi, lo = map(int, re.search(r"/\*(-?\d+):(-?\d+)\*/", t).groups()); out.append((DIRS[m.group(2)], m.group(2), hi - lo + 1, dims)); continue
        if re.match(r"\s+VL_(IN|OUT)", l):
            m = re.match(r"\s+VL_(IN|OUT)\w*\(\(?&?(?:\(&)?(\w+)\)?((?:\[\d+\])*),\s*(-?\d+),\s*(-?\d+)", l)
            if not m: raise NoRef("porta non capita: " + l.strip())
            out.append((m.group(1), m.group(2), int(m.group(4)) - int(m.group(5)) + 1, tuple(map(int, re.findall(r"\d+", m.group(3))))))
    return out
HARN = r"""
#include "Vt__pch.h"
%(files)s
#include <type_traits>
template <class T> void O(FILE* f, const T& v) { if constexpr (std::is_integral<T>::value) { uint64_t x = v; fwrite(&x, 8, 1, f); } else if constexpr (std::is_class<T>::value) { for (size_t i = 0; i < sizeof(v) / sizeof(v[0]); ++i) O(f, v[i]); } else { for (auto& x : v) O(f, x); } }
template <class T> void I(FILE* f, T& v) { if constexpr (std::is_integral<T>::value) { uint64_t x = 0; if (fread(&x, 8, 1, f)) {} v = (T)x; } else if constexpr (std::is_class<T>::value) { for (size_t i = 0; i < sizeof(v) / sizeof(v[0]); ++i) I(f, v[i]); } else { for (auto& x : v) I(f, x); } }
int main(int c, char** a) {
  FILE* in = fopen(a[1], "rb"); FILE* out = fopen(a[2], "wb"); VerilatedContext* ctx = new VerilatedContext; ctx->fatalOnError(false); ctx->threads(1);
  Vt* t = new Vt(ctx); uint8_t op;
  while (fread(&op, 1, 1, in) == 1) {
    if (op == 0) { %(clk)s }
    if (op == 1) { %(ins)s }
    if (op == 2) { t->eval(); }
    if (op == 3) { %(outs)s }
  }
  fclose(out); _exit(0);
}
"""
class Ref:
    def __init__(s, files, top, defines, opts, folder, clocks, extra=()):
        r = subprocess.run([VER, "--cc", "--no-timing", *LINT, *opts, *extra, "--top-module", top, "--prefix", "Vt", "-Mdir", folder, *sorted({"-I" + os.path.dirname(os.path.abspath(f)) for f in files}), *("-D" + d for d in defines), *files], capture_output=True, text=True, errors="replace")
        if r.returncode: raise NoRef("verilator: " + next((l for l in r.stderr.split("\n") if "%Error" in l), r.stderr[-200:])[:200])
        s.ports = ports_of(folder); s.clocks = clocks
        s.clk = [n for n in clocks]; s.ins = [p for p in s.ports if p[0] == "IN" and p[1] not in clocks]; s.outs = [p for p in s.ports if p[0] == "OUT"]
        if any(p[0] == "INOUT" for p in s.ports): raise NoRef("inout")
        inc, d = runtime(); cpp = folder + "/harn.cpp"
        open(cpp, "w").write(HARN % {"files": "\n".join(f'#include "{os.path.basename(x)}"' for x in sorted(glob.glob(folder + "/Vt*.cpp"))), "clk": " ".join(f"I(in, t->{n});" for n in s.clk),
            "ins": " ".join(f"I(in, t->{p[1]});" for p in s.ins), "outs": " ".join(f"O(out, t->{p[1]});" for p in s.outs)})
        s.exe = folder + "/sim"
        r = subprocess.run([*CXX, "-include", d + "/h.h", f"-I{folder}", *inc, cpp, *glob.glob(d + "/*.o"), "-pthread", "-latomic", "-o", s.exe], capture_output=True, text=True, errors="replace")
        if r.returncode: raise NoRef("c++: " + next((l for l in r.stderr.split("\n") if "error" in l), r.stderr[-200:])[:200])
        s.folder = folder
    def words(s, p):
        n = 1
        for d in p[3]: n *= d
        return n
    def pack(s, ps, vals):
        out = bytearray()
        for p in ps:
            for v in vals[p[1]]:
                if p[2] <= 64: out += struct.pack("<Q", v)
                else:
                    for k in range((p[2] + 31) // 32): out += struct.pack("<Q", v >> 32 * k & 0xffffffff)
        return bytes(out)
    def run(s, script):
        """script: lista di ('clk', {n: v}) ('in', {n: [v...]}) ('eval',) ('out',); rende la lista delle uscite"""
        b = bytearray(); k = 0
        for x in script:
            if x[0] == "clk": b.append(0); b += b"".join(struct.pack("<Q", x[1][n]) for n in s.clk)
            elif x[0] == "in": b.append(1); b += s.pack(s.ins, x[1])
            elif x[0] == "eval": b.append(2)
            else: b.append(3); k += 1
        open(s.folder + "/i.bin", "wb").write(b)
        try: r = subprocess.run([s.exe, s.folder + "/i.bin", s.folder + "/o.bin"], capture_output=True, text=True, errors="replace", timeout=60)
        except subprocess.TimeoutExpired: raise NoRef("modello troppo lento")
        s.err = r.stderr
        data = open(s.folder + "/o.bin", "rb").read(); at, res = 0, []
        for _ in range(k):
            o = {}
            for p in s.outs:
                for j in range(s.words(p)):
                    n = p[1] + (f"[{j}]" if p[3] else ""); c = 1 if p[2] <= 64 else (p[2] + 31) // 32
                    if at + 8 * c > len(data): raise NoRef(f"il modello si e' fermato: {r.returncode} {r.stderr[-150:]}")
                    v = 0
                    for q in range(c): v |= struct.unpack_from("<Q", data, at + 8 * q)[0] << 32 * q
                    at += 8 * c; o[n] = v & (1 << p[2]) - 1 if p[2] < 64 or p[2] > 64 else v
            res.append(o)
        return res

# ---------------------------------------------------------------- confronto
RST = re.compile(r"rst|reset|clear|arst|por\b|areset", re.I)
def stimulus(r, k, name, w, old, consts, mode):
    if RST.search(name) and w == 1:
        low = bool(re.search(r"(_n|_ni|n|_b|_l)$", name)); active = 0 if low else 1
        if k < mode["hold"]: return active if mode["start"] else 0
        if k == mode["hold"]: return 1 - active
        return old ^ int(r.random() < mode["rrate"])
    if r.random() < mode["hold_rate"]: return old
    x = r.random(); m = (1 << w) - 1
    if x < .5 or w == 1: return r.getrandbits(w)
    if x < .62: return r.getrandbits(w) & r.getrandbits(w) & r.getrandbits(w)
    if x < .72: return (r.choice([0, 0, m, 1 << w - 1, (1 << w - 1) - 1]) + r.choice([0, 0, 1, -1])) & m
    if x < .8: return r.randrange(min(1 << w, 9))
    if x < .9 and consts: return (r.choice(consts) + r.choice([0, 0, 0, 1, -1])) & m
    return (old + r.choice([1, -1, 1, 1 << r.randrange(w)])) & m
MODES = [dict(start=1, hold=3, rrate=.02, hold_rate=.2), dict(start=0, hold=0, rrate=.15, hold_rate=.5), dict(start=1, hold=6, rrate=.004, hold_rate=.75)]
def drive(F, ref, seed, ticks, consts, mode, zero_first=True):
    """fa la lista dei passi, esegue i due e rende la prima differenza per uscita"""
    r = random.Random(f"{seed}"); clocks = {n: c for n, c in ref.clocks.items()}
    vals = {p[1]: [0] * ref.words(p) for p in ref.ins}; script = [("clk", {n: 0 for n in clocks}), ("in", dict(vals)), ("eval",)] if zero_first else []
    names = [n for _, n, _ in F.ins]; mine = []; R, M = list(F.R), [list(m) for m in F.M]
    seqclk = {n: 0 for n in clocks}; t = -1; used = F.used
    where = {}
    for p in ref.ins:
        for j in range(ref.words(p)): where[p[1] + (f"[{j}]" if p[3] else "")] = (p[1], j)
    for k in range(ticks):
        t += 1
        if used:
            while not edges(F.clocks, t) & used:
                script += [("clk", {n: lev(*c, t) for n, c in clocks.items()}), ("eval",)]; t += 1
        vals = {p[1]: [stimulus(r, k, p[1], p[2], v, consts, mode) for v in vals[p[1]]] for p in ref.ins}
        script += [("in", vals), ("eval",), ("out",)]
        given = []
        for _, n, w in F.ins:
            if n in where: q, j = where[n]; given.append(vals[q][j])
            elif n in clocks: given.append(lev(*clocks[n], t - 1))
            else: raise Exception("ingresso sconosciuto " + n)
        D = edges(F.clocks, t) & used if used else None
        O, N = F.go(given, R, M, D if used else (set() if F.regs or F.mems else None))
        mine.append(O)
        if N is not None: R = N
        script += [("clk", {n: lev(*c, t) for n, c in clocks.items()}), ("eval",)]
    theirs = ref.run(script); outs = [n for n, _ in F.outs]; diff = {}
    if set(outs) != set(theirs[0]) if theirs else False: raise Exception(f"nomi delle uscite diversi {set(outs) ^ set(theirs[0])}")
    toggled = {}
    for k, (a, b) in enumerate(zip(mine, theirs)):
        for n, x in zip(outs, a):
            o, z = toggled.get(n, (0, 0)); toggled[n] = (o | b[n], z | ~b[n])
            if x != b[n] and n not in diff: diff[n] = (k, x, b[n])
    moved = sum((o & z).bit_count() for o, z in toggled.values())
    return diff, moved, theirs, mine
def consts_of(files):
    out = set()
    for f in files:
        for m in re.finditer(r"(\d*)'s?([hbd])([0-9a-fA-F_]+)|\b(\d+)\b", open(f, errors="replace").read()):
            try: out.add(int(m.group(4)) if m.group(4) else int(m.group(3).replace("_", ""), {"h": 16, "b": 2, "d": 10}[m.group(2)]))
            except ValueError: pass
    return sorted(out)[:300]
def parse_clocks(t):
    out = {}
    for x in (t.split(",") if t and t != "-" else []):
        n, p = x.split("="); p, _, f = p.partition("@"); out[n] = (int(p), int(f or 0))
    return out
def judge(files, top, clocks, ticks=400, seeds=(1, 2, 3), defines=(), auto=False, extra=(), zero_first=True):
    d = tempfile.mkdtemp(prefix="j_")
    try:
        try: tree.verilator(files, top, d + "/t", defines) if os.mkdir(d + "/t") is None else 0
        except tree.NoReference as e: return "noref", str(e)
        try:
            t = tree.load(d + "/t")
            if auto:
                found, _ = netlist.clocks_of(t); ns = sorted(found); clocks = {n: (2, 0) if k == 0 else (6, 1) if k == 1 else (10, 3) for k, n in enumerate(ns)}
            fnx, net = netlist.translate(t, clocks, lambda: tree.divisions(files, top, defines))
        except tree.Stop as e: return "stop", str(e)
        DIRS.update({n: "IN" for n in net.inputs.values()}); DIRS.update({n: "OUT" for n in net.outputs.values()}); idle = sorted(set(clocks) - set(fnx.clocks)); notes = net.notes(); F = Fnx(fnx); consts = consts_of(files); names = {net.port(n): n for n in clocks}
        F.clocks = {n: c for n, c in F.clocks.items()}
        try: ref = Ref(files, top, defines, [], mk(d + "/serie"), clocks, extra)
        except NoRef as e: return "noref", str(e)
        moved, res = 0, {}
        refs = {"serie": ref}
        for v in VARIANTS:
            if v == "serie": continue
            try: refs[v] = Ref(files, top, defines, VARIANTS[v], mk(d + "/" + v), clocks, extra)
            except NoRef as e: res[v] = "x " + str(e)[:60]
        first = None; outs = {}
        for v, rf in refs.items():
            for k, s in enumerate(seeds):
                try: df, mv, theirs, mine = drive(F, rf, s, ticks, consts, MODES[k % 3], zero_first)
                except NoRef as e:
                    if v == "serie": return "noref", str(e)
                    res[v] = "x " + str(e)[:60]; break
                moved = max(moved, mv); outs.setdefault(v, []).append(theirs)
                if df and v not in res:
                    res[v] = f"seed {s}: " + "; ".join(f"{n} tick {a}: nostro {x:#x} Verilator {y:#x}" for n, (a, x, y) in list(df.items())[:3])
        info = f"mossi {moved} regs {len(F.R)} mem {len(F.M)} nodi {len(fnx.nodi)} fermi {','.join(idle)} NOTES {notes}"
        bad = {v: x for v, x in res.items() if not x.startswith("x ")}
        if not bad: return "same", info + (f" {res}" if res else "")
        ok = [v for v in refs if v not in res]; info = f"gruppi {[[b for b in outs if outs[b] == outs[a]] for a in outs]} " + info; agreed = all(outs[v] == outs["serie"] for v in outs)
        kind = "DIFF" if not ok and agreed else "ALLDIFF" if not ok else "due" if notes else "MUTO"
        return kind, f"{bad} | uguali a noi: {ok} | {info}"
    finally: shutil.rmtree(d, ignore_errors=True)
def mk(p): os.mkdir(p); return p
class Part(Ref):
    """un modello fra tanti nello stesso eseguibile"""
    def __init__(s, k, files, top, defines, folder, clocks):
        s.k = k; p = f"Vt{k}"
        r = subprocess.run([VER, "--cc", "--no-timing", *LINT, "--top-module", top, "--prefix", p, "-Mdir", folder, *("-D" + d for d in defines), *files], capture_output=True, text=True, errors="replace")
        if r.returncode: raise NoRef("verilator: " + next((l for l in r.stderr.split("\n") if "%Error" in l), r.stderr[-200:])[:200])
        s.ports = ports_of(folder, p); s.clocks = clocks; s.clk = list(clocks); s.ins = [q for q in s.ports if q[0] == "IN" and q[1] not in clocks]; s.outs = [q for q in s.ports if q[0] == "OUT"]; s.folder = folder
        s.text = "#undef VL_PCH_INCLUDED\n" + "\n".join(f'#include "{x}"' for x in sorted(glob.glob(f"{folder}/{p}*.cpp"))) + f"""
static void run{k}(FILE* in, FILE* out) {{ VerilatedContext* ctx = new VerilatedContext; ctx->fatalOnError(false); ctx->threads(1); {p}* t = new {p}(ctx); uint8_t op;
  while (fread(&op, 1, 1, in) == 1) {{ if (op == 0) {{ {" ".join(f"I(in, t->{n});" for n in s.clk)} }} if (op == 1) {{ {" ".join(f"I(in, t->{q[1]});" for q in s.ins)} }} if (op == 2) t->eval(); if (op == 3) {{ {" ".join(f"O(out, t->{q[1]});" for q in s.outs)} }} }} }}
"""
    def run(s, script): return Ref.run(s, script)
def batch(jobs, ticks):
    """jobs: [(files, top, clocks, seeds)]; un solo g++ per tutti; rende {indice: (esito, testo)} per quelli andati lisci, gli altri vanno rifatti da soli"""
    d = tempfile.mkdtemp(prefix="b_"); out, parts = {}, []
    try:
        for k, (files, top, clocks, seeds) in enumerate(jobs):
            try:
                os.mkdir(f"{d}/t{k}"); tree.verilator(files, top, f"{d}/t{k}"); t = tree.load(f"{d}/t{k}")
                signal.alarm(12)
                try: fnx, net = netlist.translate(t, clocks, lambda: tree.divisions(files, top))
                finally: signal.alarm(0)
                DIRS.clear(); DIRS.update({n: "IN" for n in net.inputs.values()}); DIRS.update({n: "OUT" for n in net.outputs.values()})
                F = Fnx(fnx); p = Part(k, files, top, (), mk(f"{d}/m{k}"), {n: c for n, c in clocks.items() if n in fnx.clocks}); parts.append((k, F, p, fnx, net))
            except tree.Stop as e: out[k] = ("stop", str(e))
            except (tree.NoReference, NoRef) as e: out[k] = ("noref", str(e))
            except Exception: pass
        inc, rt = runtime(); io = HARN[HARN.index("#include <type_traits>"):HARN.index("int main")]
        open(d + "/all.cpp", "w").write(io + "".join(p.text for _, _, p, _, _ in parts) + "int main(int c, char** a) { FILE* in = fopen(a[1], \"rb\"); FILE* out = fopen(a[2], \"wb\"); int k = atoi(a[3]); " + " ".join(f"if (k == {k}) run{k}(in, out);" for k, *_ in parts) + " fclose(out); _exit(0); }\n")
        if parts and subprocess.run([*CXX, "-include", rt + "/h.h", *(f"-I{p.folder}" for _, _, p, _, _ in parts), *inc, d + "/all.cpp", *glob.glob(rt + "/*.o"), "-pthread", "-o", d + "/all"], capture_output=True).returncode: return out
        for k, F, p, fnx, net in parts:
            sh = f"{p.folder}/sim"; open(sh, "w").write(f'#!/bin/sh\nexec {d}/all "$1" "$2" {k}\n'); os.chmod(sh, 0o755); p.exe = sh; moved = 0
            try:
                for q, seed in enumerate(jobs[k][3]):
                    diff, mv, _, _ = drive(F, p, seed, ticks, consts_of(jobs[k][0]), MODES[q % 3]); moved = max(mv, moved)
                    if diff: break
                else: out[k] = ("same", f"mossi {moved} regs {len(F.R)} mem {len(F.M)} nodi {len(fnx.nodi)} raced {len(net.raced)}")
            except Exception: pass
        return out
    finally: shutil.rmtree(d, ignore_errors=True)
class Alarm(Exception): pass
def _ring(*_): raise Alarm()
def apart_batch(limit, jobs, ticks):
    rd, wr = os.pipe(); c = os.fork()
    if not c:
        try:
            os.setsid(); os.close(rd); resource.setrlimit(resource.RLIMIT_AS, (3 << 30, 3 << 30)); signal.signal(signal.SIGALRM, _ring)
            try: r = batch(jobs, ticks)
            except BaseException as e: r = {}
            with os.fdopen(wr, "w") as h: json.dump(r, h)
        finally: os._exit(0)
    os.close(wr); import select; buf = b""; end = time.time() + limit
    while True:
        if not select.select([rd], [], [], max(0, end - time.time()))[0]: os.killpg(c, signal.SIGKILL); buf = b""; break
        x = os.read(rd, 65536)
        if not x: break
        buf += x
    os.close(rd); os.waitpid(c, 0); return {int(k): tuple(v) for k, v in json.loads(buf).items()} if buf else {}
def apart(limit, *a, **k):
    rd, wr = os.pipe(); c = os.fork()
    if not c:
        try:
            os.setsid(); os.close(rd); resource.setrlimit(resource.RLIMIT_AS, (3 << 30, 3 << 30))
            try: r = judge(*a, **k)
            except MemoryError: r = ("slow", "memoria")
            except BaseException as e: r = ("DIES", repr(e)[:200] + " " + " < ".join(f"{os.path.basename(f.filename)}:{f.lineno}" for f in reversed(traceback.extract_tb(e.__traceback__)[-4:])))
            with os.fdopen(wr, "w") as h: json.dump(r, h)
        finally: os._exit(0)
    os.close(wr); import select; buf = b""; end = time.time() + limit; late = False
    while True:
        if not select.select([rd], [], [], max(0, end - time.time()))[0]: late = True; break
        x = os.read(rd, 65536)
        if not x: break
        buf += x
    os.close(rd)
    if late: os.killpg(c, signal.SIGKILL)
    st = os.waitpid(c, 0)[1]
    return ("slow", f"piu' di {limit} s") if late else tuple(json.loads(buf)) if buf else ("DIES", f"processo morto {st}")
if __name__ == "__main__":
    a = [x for x in sys.argv[1:] if not x.startswith("-D")]; D = [x[2:] for x in sys.argv[1:] if x.startswith("-D")]
    print(*apart(95, [os.path.abspath(f) for f in a[0].split(",")], a[1], parse_clocks(a[2]) if a[2] != "auto" else {}, int(a[3]) if len(a) > 3 else 400, tuple(range(int(a[4]), int(a[4]) + 3)) if len(a) > 4 else (1, 2, 3), D, a[2] == "auto"))
