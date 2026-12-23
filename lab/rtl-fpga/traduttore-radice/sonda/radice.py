"""PROTOTIPO (sonda per il piano): stato iniziale 0 scritto nel MLIR, non nel testo."""
import os, re, subprocess, sys, tempfile
S = os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti")
CB = S + "/circt/bin/"
class Errore(Exception): pass
def esegui(cmd, ingresso=None):
    env = dict(os.environ); env["LD_LIBRARY_PATH"] = S + "/inst/lib"
    r = subprocess.run(cmd, input=ingresso, capture_output=True, text=True, env=env)
    if r.returncode: raise Errore(f"{os.path.basename(cmd[0])}: {r.stderr[-1500:]}")
    return r.stdout
def fra(fv):
    out=[]
    for i,x in enumerate(fv):
        if i: out.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "dn.v"))
        out.append(x)
    return out
def testo_unico(file_v, defs=(), altre=("--no-timing",)):
    cart = sorted({os.path.dirname(os.path.abspath(x)) for x in file_v})
    return esegui([S + "/inst/bin/verilator", "-E", "-P", *altre, *[f"-I{c}" for c in cart], *[f"-D{d}" for d in defs], *fra(file_v)])
GEN = ["--mlir-print-op-generic", "--mlir-print-debuginfo"]
C = "canonicalize"
P1 = "builtin.module(hw.module(llhd-wrap-procedural-ops))"
P2 = "builtin.module(llhd-inline-calls,symbol-dce,hw.module(llhd-mem2reg,llhd-hoist-signals,llhd-hoist-nets,cse,llhd-deseq))"
P3 = ("builtin.module(hw.module(llhd-lower-processes,cse,canonicalize,llhd-unroll-loops,cse,canonicalize,"
      "llhd-remove-control-flow,cse,canonicalize,map-arith-to-comb{enable-best-effort-lowering=true},llhd-combine-drives,"
      "llhd-sig2reg,cse,canonicalize,cse,canonicalize),seq-infer-clock-ports{promote-public-ports=true},hw.module(cse,canonicalize))")
def passi(t, p, gen=True): return esegui([CB + "circt-opt", f"--pass-pipeline={p}", *(GEN if gen else ["--mlir-print-debuginfo"])], t)
def larg(ty):
    ty = ty.strip()
    m = re.fullmatch(r"i(\d+)", ty)
    if m: return int(m.group(1))
    m = re.fullmatch(r"!hw\.array<(\d+)x(.*)>", ty)
    if m:
        w = larg(m.group(2)); return None if w is None else int(m.group(1)) * w
    m = re.fullmatch(r"!hw\.struct<(.*)>", ty)
    if m:
        tot = 0
        for c in campi(m.group(1)):
            w = larg(c.split(":", 1)[1]); 
            if w is None: return None
            tot += w
        return tot
    return None
def campi(t):
    out, liv, cur = [], 0, ""
    for c in t:
        if c in "<([{": liv += 1
        elif c in ">)]}": liv -= 1
        if c == "," and not liv: out.append(cur); cur = ""
        else: cur += c
    return out + ([cur] if cur.strip() else [])
SIG = re.compile(r'^(\s*)(%\d+) = "llhd\.sig"\((%\d+(?:#\d+)?)?\)(.*?) : \((.*?)\) -> !llhd\.ref<(.*)> loc\((.*)\)$')
def metti_zeri(t):
    righe, n = [], 0
    for r in t.split("\n"):
        m = SIG.match(r)
        if m and not m.group(3):
            sp, res, _, pr, _, ty, loc = m.groups()
            w = larg(ty)
            if w is None: raise Errore(f"segnale di tipo {ty} senza valore iniziale")
            n += 1
            if w == 0: righe.append(r); continue
            z = f"%fz{n}"
            uno = "false" if w == 1 else f"0 : i{w}"
            righe.append(f'{sp}{z}i = "hw.constant"() <{{value = {uno}}}> : () -> i{w} loc({loc})')
            if re.fullmatch(r"i\d+", ty): z += "i"
            else: righe.append(f'{sp}{z} = "hw.bitcast"({z}i) : (i{w}) -> {ty} loc({loc})')
            righe.append(f'{sp}{res} = "llhd.sig"({z}){pr} : ({ty}) -> !llhd.ref<{ty}> loc({loc})')
            continue
        righe.append(r)
    return "\n".join(righe), n
REG = re.compile(r'^(\s*%\d+ = "seq\.firreg"\(.*?\) <\{)(.*)(\}> : \(.*\) -> )(\S+)( loc\(.*\))$')
def metti_preset(t):
    righe, n = [], 0
    for r in t.split("\n"):
        m = REG.match(r)
        if m and "preset" not in re.sub(r'"(?:\\.|[^"\\])*"', "", m.group(2)) and re.fullmatch(r"i\d+", m.group(4)):
            v = "false" if m.group(4) == "i1" else f"0 : {m.group(4)}"
            r = f"{m.group(1)}{m.group(2)}, preset = {v}{m.group(3)}{m.group(4)}{m.group(5)}"; n += 1
        righe.append(r)
    return "\n".join(righe), n
def pipeline(ir0, zeri=True):
    if zeri: ir0, _ = metti_zeri(ir0)
    t = passi(ir0, P1)
    if '"scf.' in t:
        t = esegui([CB + "mlir-opt", "--allow-unregistered-dialect", "--pass-pipeline=builtin.module(convert-scf-to-cf{allow-pattern-rollback=true})", *GEN], t)
    t = passi(t, P2)
    if zeri: t, _ = metti_preset(t)
    return passi(t, P3, False)
TAGLIA = re.compile(r"(?m)^\s*(%\S+) = moore\.(dyn_extract|dyn_extract_ref) (%\S+) from (%\S+) : ((?:ref)?<?)([li])(\d+)(>?), ([li])(\d+) -> (\S+)(.*)$")
def taglia_indici(t):
    """Modifica 3: l'indice di una lettura o scrittura variabile su un vettore si taglia ai bit che servono, come Verilator."""
    n = [0]
    def f(m):
        r, op, v, i, a, tv, w, c, ti, wi, es, resto = m.groups(); k = max(1, (int(w) - 1).bit_length())
        if int(wi) <= k: return m.group(0)
        n[0] += 1; p = f"%taglio{n[0]}"
        return f"{p} = moore.extract {i} from 0 : {ti}{wi} -> {ti}{k}{resto}\n{r} = moore.{op} {v} from {p} : {a}{tv}{w}{c}, {ti}{k} -> {es}{resto}"
    return TAGLIA.sub(f, t)
def ir0(testo_file, top):
    a = esegui([CB + "circt-verilog", "--ir-moore", "--mlir-print-debuginfo", f"--top={top}", testo_file])
    return esegui([CB + "circt-verilog", "--format=mlir", "--ir-llhd", *GEN], taglia_indici(a))
