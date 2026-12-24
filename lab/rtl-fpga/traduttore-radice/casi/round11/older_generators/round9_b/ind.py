"""independent comparison (reviewer): Verilator with the options of a user (NO --public-flat-rw), driven only through the ports by a C++ main of mine,
against the FNX-IR of the PRODUCT mode (watch=False, the bench of the repo always uses watch=True) run by interprete2.py. No state is ever forced or aligned."""
import os, re, sys, random, subprocess, tempfile, shutil, time, collections, importlib, json
from concurrent.futures import ProcessPoolExecutor
sys.dont_write_bytecode = True; sys.setrecursionlimit(20000)
F = "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front"; sys.path[:0] = [F, "/tmp/rev_g9_b", F + "/../../n5-clock/fnxir2"]
import tree, netlist, interprete2, abbassa, banco2, interprete
VR = os.environ["FNX_STRUMENTI"] + "/inst"; INC = None; LIB = "/tmp/rev_g9_b/lib"
UOPT = ["--x-initial", "0", "--x-assign", "0", "--no-timing", "--no-assert", "-Wno-fatal", "-Wno-lint", "-Wno-style"]
def root(): return subprocess.run([VR + "/bin/verilator", "--getenv", "VERILATOR_ROOT"], capture_output=True, text=True).stdout.strip()
def lib():
    r = root(); inc = [f"-I{r}/include", f"-I{r}/include/vltstd"]; so = LIB + "/librt.so"
    if not os.path.exists(so):
        os.makedirs(LIB, exist_ok=True); open(LIB + "/pre.h", "w").write('#include "verilated.h"\n#include <cstdio>\n'); subprocess.run(["g++", "-std=c++17", "-fcoroutines", "-O0", *inc, "-x", "c++-header", LIB + "/pre.h", "-o", LIB + "/pre.h.gch"], check=True); subprocess.run(["g++", "-std=c++17", "-fcoroutines", "-O1", "-fPIC", "-shared", *inc, *(f"{r}/include/{x}.cpp" for x in ("verilated", "verilated_threads", "verilated_random")), "-pthread", "-o", so], check=True)
    return inc, so
def lev(p, f, t): return int(t >= 0 and (t - f) % p < p // 2)
def ports(text):   # from the C++ header of Verilator, not from the translator
    out = []
    for kind, args in re.findall(r"^\s*VL_(IN|OUT|INOUT)(?:8|16|64|W)?\(&?(.*?)\);", text, re.M):
        a = [x.strip() for x in args.split(",")]; out.append((kind, a[0].lstrip("&"), int(a[1]) - int(a[2]) + 1))
    return out
def compare(f, top, ck, seed=1, ticks=120, resets=("rst_n",), extra=()):
    d = tempfile.mkdtemp(prefix="ind_", dir="/tmp/rev_g9_b")
    try:
        clocks = {n: (int(p.split("@")[0]), int((p.split("@") + ["0"])[1])) for n, p in (x.split("=") for x in ck.split(","))}
        os.makedirs(d + "/t"); os.makedirs(d + "/v")
        try: tree.verilator([f], top, d + "/t"); fnx, net = netlist.translate(tree.load(d + "/t"), clocks, lambda: tree.divisions([f], top))
        except tree.Stop as e: return "stop", str(e)
        except tree.NoReference as e: return "no reference", str(e)
        r = subprocess.run([VR + "/bin/verilator", "--cc", *UOPT, *extra, "--top-module", top, "--prefix", "Vu", "-Mdir", d + "/v", f], capture_output=True, text=True)
        if r.returncode: return "no reference", r.stderr[-200:]
        P = ports(open(d + "/v/Vu.h").read()); ins = [(n, w) for k, n, w in P if k == "IN"]; outs = [(n, w) for k, n, w in P if k == "OUT"]
        rd = lambda n, w: f"m.{n} = rd();" if w <= 64 else f"for (int i = 0; i < {(w + 31) // 32}; ++i) m.{n}[i] = rd();"
        pr = lambda n, w: f'printf("%llx ", (unsigned long long)m.{n});' if w <= 64 else f'for (int i = {(w + 31) // 32 - 1}; i >= 0; --i) printf("%08x", m.{n}[i]); printf(" ");'
        data = [(n, w) for n, w in ins if n not in clocks]
        main = '#include "Vu.h"\n#include "verilated.h"\n#include <cstdio>\nstatic FILE* h; unsigned long long rd() { unsigned long long v = 0; if (fscanf(h, "%llx", &v) != 1) v = 0; return v; }\nint main(int c, char** a) { h = fopen(a[1], "r"); VerilatedContext x; Vu m{&x}; int op; m.eval(); while (fscanf(h, "%d", &op) == 1) { if (op == 0) { ' + " ".join(rd(n, w) for n, w in data) + " m.eval(); " + " ".join(pr(n, w) for n, w in outs) + ' printf("\\n"); } else { ' + " ".join(f"m.{n} = rd();" for n in clocks if n in dict(ins)) + " m.eval(); } } }\n"
        open(d + "/v/main.cpp", "w").write(main); inc, so = lib()
        cpp = [d + "/v/all.cpp"]; open(cpp[0], "w").write("\n".join(f'#include "{x}"' for x in sorted(os.listdir(d + "/v")) if x.endswith(".cpp") and x != "all.cpp"))
        r = subprocess.run(["g++", "-std=c++17", "-fcoroutines", "-O0", "-include", LIB + "/pre.h", f"-I{d}/v", *inc, *cpp, so, f"-Wl,-rpath,{LIB}", "-pthread", "-o", d + "/v/x"], capture_output=True, text=True)
        if r.returncode: return "no reference", "c++ " + r.stderr[-300:]
        rng = random.Random(seed); usati = fnx.domini_usati() if (fnx.regs or fnx.mems) else set(); lines, exp, now = [], [], {n: 0 for n, _ in data}
        if usati:
            i2 = interprete2.Interprete2(fnx); lo, info = abbassa.abbassa(fnx); i0 = banco2.InterpreteV0Abbassato(interprete.Interprete(lo, "tabella"), info["attivi"], info["periodo_comune"]); T = []
        t, k, mism = -1, 0, None; clk = {n: 0 for n in clocks}
        def put(op, vals): lines.append(str(op) + " " + " ".join(vals))
        def words(v, w): return [f"{v:x}"] if w <= 64 else [f"{v >> 32 * i & 0xffffffff:x}" for i in range((w + 31) // 32)]
        while k < ticks:
            t += 1; act = not usati or t == i2.tick_reale()
            if act:
                k += 1
                for n, w in data:
                    if n in resets: now[n] = 0 if k < 3 and rng.random() < .8 else now[n] ^ 1 if rng.random() < .07 else now[n]
                    elif rng.random() < .8: now[n] = rng.choice([rng.getrandbits(w)] * 5 + [0, (1 << w) - 1, rng.getrandbits(w) & rng.getrandbits(w)])
                put(0, [x for n, w in data for x in words(now[n], w)])
                if usati: i2.imposta(now); i0.imposta(now); a, b = i2.valuta(), i0.valuta(); assert a == b, "abbassa"; exp.append((t, a)); i2.fronte(); i0.fronte()
                else:
                    from bench import combinational
                    exp.append((t, combinational(fnx, {**{n: 0 for n in clocks}, **now})))
            if usati: put(1, [str(lev(*clocks[n], t)) for n in clocks if n in dict(ins)])
        open(d + "/stim", "w").write("\n".join(lines) + "\n"); got = subprocess.run([d + "/v/x", d + "/stim"], capture_output=True, text=True, timeout=30).stdout.split("\n")
        diff = []; mask = {n: (1 << w) - 1 for n, w in outs}
        for (t, e), g in zip(exp, got):
            for (n, w), v in zip(outs, g.split()):
                if e[n] != int(v, 16): diff.append(f"t={t} {n}: ours {e[n]:x} verilator {int(v, 16):x}")
        if len([g for g in got if g.strip()]) < len(exp): return "no reference", "model stopped"
        return ("different", f"{len(diff)} | " + "; ".join(diff[:3])) if diff else ("same", f"{len(fnx.regs)} regs {len(fnx.mems)} mems {len(fnx.nodi)} ops")
    except Exception as e:
        import traceback; return "broken", repr(e)[:150] + " " + traceback.format_exc()[-200:].replace("\n", " ")
    finally: shutil.rmtree(d, ignore_errors=True)
def job(a):
    t = time.time(); r = compare(*a)
    if r[0] == "different":   # is it only the option --public-flat-rw (the reference of the project), or V3LifePost?
        b = dict(zip(("f", "top", "ck", "seed", "ticks", "resets"), a)); x = compare(**b, extra=("--public-flat-rw", "-fno-life-post")); r = ("only options" if x[0] == "same" else "different", r[1] + " [public: " + x[1][:80] + "]")
    return a, r, round(time.time() - t, 1)
def main():
    lib(); mode = sys.argv[1]; jobs = []; t0 = time.time(); c = collections.Counter(); reasons = collections.Counter()
    if mode == "list":
        base = os.path.dirname(os.path.abspath(sys.argv[2]))
        for l in open(sys.argv[2]):
            r = l.rstrip("\n").split("\t"); jobs.append((os.path.join(base, r[0]), r[1], r[3], 1, 120, tuple(r[2].split(","))))
    else:
        gen = importlib.import_module(mode); seed, n = int(sys.argv[2]), int(sys.argv[3]); opt = dict(x.split("=") for x in sys.argv[4:]); D = f"/tmp/rev_g9_b/fz/{mode}"; os.makedirs(D, exist_ok=True)
        for s in range(seed, seed + n):
            r = random.Random(f"b{s}"); k = int(opt.get("clocks", 0)) or r.choice([1, 1, 2, 2] + [3] * (mode != "gen_c")); name = f"z{s}"; f = f"{D}/{name}.sv"; open(f, "w").write(gen.module(name, r, int(opt.get("n", 5)), k, bool(int(opt.get("known", 0))))); ck = []
            for i in range(k): p = r.choice([2, 2, 4, 6, 10]) if k > 1 else 2; k = min(k, 2) if mode == "gen_c" else k; ck.append(f"ck{i}={p}@{r.randrange(p // 2) if r.random() < .5 else 0}")
            jobs.append((f, name, ",".join(ck)))
    with ProcessPoolExecutor(2) as p:
        for a, (o, x), s in p.map(job, jobs):
            c[o] += 1
            if o not in ("same", "stop") or mode == "list": print(o.upper(), a[1], a[2], "|", x[:300], f"| {s}s", flush=True)
            if o == "stop": reasons[re.sub(r"\d+|\S*\.\S+", "#", x)[:100]] += 1
    for k, v in reasons.most_common(8): print("  ", v, k)
    print(dict(c), f"{time.time() - t0:.0f}s")
if __name__ == "__main__": main()
