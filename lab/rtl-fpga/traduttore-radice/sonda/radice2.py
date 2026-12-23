"""PROTOTIPO della strada "radice" (sonda per il piano, non il codice finale)."""
import json, os, re, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from radice import *
SIG2 = re.compile(r'^(\s*)(%\d+) = "llhd\.sig"\((%\d+(?:#\d+)?)?\) <\{(.*?)\}> : \((.*?)\) -> !llhd\.ref<(.*)> loc\((.*)\)$')
SIGN = re.compile(r'^(\s*)(%\d+) = "llhd\.sig"\((%\d+(?:#\d+)?)?\)(?: <\{(.*?)\}>)? : \((.*?)\) -> !llhd\.ref<(.*)> loc\((.*)\)$')
def punto(loc, alias, prof=0):
    loc = loc.strip()
    if loc in alias and prof < 20: return punto(alias[loc], alias, prof + 1)
    m = re.match(r'(?:fused(?:<[^>]*>)?\[)?\s*(?:"((?:[^"\\]|\\.)*)":(\d+):(\d+)|(#loc\d*))', loc)
    if not m: return None
    return punto(m.group(4), alias, prof + 1) if m.group(4) else (int(m.group(2)), int(m.group(3)))
def nome_attr(p):
    m = re.search(r'\bname = "((?:[^"\\]|\\.)*)"', p or ""); return m.group(1) if m else ""
def prepara_ir0(t):
    alias = {m.group(1): m.group(2) for m in re.finditer(r'^(#loc\d*) = loc\((.*)\)$', t, re.M)}
    righe, sig, ist, modulo = [], {}, {}, None
    for r in t.split("\n"):
        m = re.match(r'  "hw\.module"\(\) <\{.*\bsym_name = "([^"]*)"', r)
        if m: modulo = m.group(1)
        m = SIGN.match(r)
        if m:
            sp, res, ini, pr, _t, ty, loc = m.groups()
            k = len(sig) + 1
            sig[k] = {"modulo": modulo, "nome": nome_attr(pr), "pos": punto(loc, alias), "tipo": ty}
            loc = f'"fnx.s":{k}:1'
            if not ini:
                w = larg(ty)
                if w is None: raise Errore(f"segnale {sig[k]} di tipo {ty}")
                if w:
                    z = f"%fz{k}"
                    righe.append(f'{sp}{z}i = "hw.constant"() <{{value = {"false" if w == 1 else f"0 : i{w}"}}}> : () -> i{w} loc({loc})')
                    if not re.fullmatch(r"i\d+", ty): righe.append(f'{sp}{z} = "hw.bitcast"({z}i) : (i{w}) -> {ty} loc({loc})')
                    else: z += "i"
                    ini = z
            righe.append(f'{sp}{res} = "llhd.sig"({ini or ""}) <{{name = "s{k}"}}> : ({ty if ini else ""}) -> !llhd.ref<{ty}> loc({loc})')
            continue
        m = re.match(r'^(.* = "hw\.instance"\(.*\binstanceName = ")((?:[^"\\]|\\.)*)(".*) loc\((.*)\)$', r) or re.match(r'^(\s*"hw\.instance"\(.*\binstanceName = ")((?:[^"\\]|\\.)*)(".*) loc\((.*)\)$', r)
        if m:
            k = len(ist) + 1
            ist[k] = {"modulo": modulo, "nome": m.group(2), "pos": punto(m.group(4), alias)}
            r = f'{m.group(1)}i{k}{m.group(3)} loc({m.group(4)})'
        righe.append(r)
    return "\n".join(righe), sig, ist
DEF = re.compile(r'^\s*(%\d+)(?::\d+)? = "([\w.]+)"\((.*?)\)(?: <\{(.*)\}>)? : \((.*)\) -> (.*?)(?: loc\((.*)\))$')
def cost(p):
    m = re.search(r'\bvalue = (true|false|-?\d+)', p or ""); v = m.group(1)
    return 1 if v == "true" else 0 if v == "false" else int(v)
def dividi(ty):
    """tipo -> lista di (larghezza, tipo) dal pezzo basso, per array; struct dal campo basso (l'ultimo)."""
def valore(ssa, d, ty, campi_agg=None):
    """valore intero di una costante (hw.constant, hw.bitcast di costante, hw.aggregate_constant di interi)"""
    op = d.get(ssa)
    if op is None: return None
    nome, arg, pr = op
    if nome == "hw.constant": return cost(pr) & ((1 << larg(ty)) - 1)
    if nome == "hw.bitcast":
        w = larg(ty); return valore(arg[0], d, f"i{w}")
    if nome == "hw.aggregate_constant":
        m = re.search(r"\bfields = (\[.*\])", pr); return agg(m.group(1), ty)
    return None
def agg(testo, ty):
    testo = testo.strip()
    if re.fullmatch(r"i\d+", ty.strip()):
        v = testo.split(":")[0].strip(); v = 1 if v == "true" else 0 if v == "false" else int(v)
        return v & ((1 << larg(ty)) - 1)
    c = [x.strip() for x in campi(testo[1:-1])]
    m = re.fullmatch(r"!hw\.array<(\d+)x(.*)>", ty.strip())
    tt = [m.group(2)] * int(m.group(1)) if m else [x.split(":", 1)[1] for x in campi(re.fullmatch(r"!hw\.struct<(.*)>", ty.strip()).group(1))]
    v = 0
    for a, b in zip(c, tt): v = (v << larg(b)) | agg(a, b)
    return v
FR = re.compile(r'^(\s*(%\d+) = "seq\.firreg"\()(.*?)(\) <\{)(.*)(\}> : \(.*\) -> )(\S.*?) loc\((.*)\)$')
def dopo_deseq(t, sig, reg0=None):
    """preset da ogni valore iniziale, posizione unica e forma dei fronti per ogni seq.firreg."""
    out, reg = [], dict(reg0 or {})
    blocchi = re.split(r'(?m)^(?=  "hw\.module"\()', t)
    for b in blocchi:
        d, dest, righe = {}, {}, b.split("\n")
        reti = {}; pt = porte(b)
        for r in righe:
            m = re.match(r'^\s*"llhd\.assign_net"\((%\w+), (%\w+)\)', r)
            if m: reti.setdefault(m.group(1), []).append(m.group(2))
        for r in righe:
            m = DEF.match(r)
            if m: d[m.group(1)] = (m.group(2), [x.strip() for x in m.group(3).split(",") if x.strip()], m.group(4) or ""); d[m.group(1), "t"] = (m.group(5), m.group(6), m.group(7))
            m = re.match(r'^\s*"llhd\.(assign|drv)"\((%\d+), (%\d+)[,)]', r)
            if m: dest.setdefault(m.group(3), []).append(m.group(2))
        def segui(x):
            """(rete osservata, numero di inversioni) o None"""
            inv = 0
            while True:
                op = d.get(x)
                if op is None: return (x, inv) if x.startswith("%arg") else None
                n, a, p = op
                if n in ("seq.to_clock", "seq.from_clock"): x = a[0]
                elif n == "seq.clock_inv": x, inv = a[0], inv + 1
                elif n == "comb.xor" and len(a) == 2 and d.get(a[1], ("",))[0] == "hw.constant" and cost(d[a[1]][2]) in (1, -1): x, inv = a[0], inv + 1
                elif n == "llhd.prb_net":
                    if dopo_deseq.giro > 1 and len(reti.get(a[0], [])) == 1: x = reti[a[0]][0]
                    else: return (a[0], inv)
                else: return None
        def radice(x):
            """sig di partenza, scostamento e larghezza (bit) del pezzo scritto"""
            op = d.get(x)
            if op is None: return None
            n, a, p = op
            if n == "llhd.sig":
                k = int(re.match(r'"fnx\.s":(\d+)', risolvi(d[x, "t"][2])).group(1)); ty = sig[k]["tipo"]
                return k, 0, ty, d[x, "t"][0] and a[0], ()
            s = radice(a[0])
            if s is None: return None
            k, off, ty, ini, per = s
            if n == "llhd.sig.array_get":
                c = d.get(a[1]); m = re.fullmatch(r"!hw\.array<(\d+)x(.*)>", ty)
                if not c or c[0] != "hw.constant" or not m: return None
                el = larg(m.group(2)); i = cost(c[2]) % (1 << max(1, (int(m.group(1)) - 1).bit_length()))
                return k, off + el * i, m.group(2), ini, per + (i,)
            if n == "llhd.sig.extract":
                c = d.get(a[1]); m = re.fullmatch(r"!llhd\.ref<(i\d+)>", d[x, "t"][1])
                if not c or c[0] != "hw.constant" or not m: return None
                o = cost(c[2]) % (1 << larg(d[x, "t"][0].split(",")[1]))
                return k, off + o, m.group(1), ini, per + (("bit", o),)
            if n == "llhd.sig.struct_extract":
                f = re.search(r'field = "(\w+)"', p).group(1); c = [y.split(":", 1) for y in campi(re.fullmatch(r"!hw\.struct<(.*)>", ty).group(1))]
                o = 0
                for nm, tt in reversed(c):
                    if nm.strip().strip('"') == f: return k, off + o, tt.strip(), ini, per + (f,)
                    o += larg(tt)
            return None
        alias = dopo_deseq.alias
        def risolvi(l):
            return alias.get(l, l)
        for r in righe:
            m = FR.match(r)
            if m and '"fnx.r":' in risolvi(m.group(8)): m = None
            if m:
                ops = [x.strip() for x in m.group(3).split(",")]
                ty, prop, i = m.group(7), m.group(5), len(reg) + 1
                ck, rs = segui(ops[1]), segui(ops[2]) if len(ops) == 4 else None
                info = {"clock": None if ck is None else "neg" if ck[1] % 2 else "pos", "reset": None if len(ops) != 4 else "?" if rs is None else "neg" if rs[1] % 2 else "pos", "sig": None, "pezzo": None}
                vie = [radice(x) for x in dest.get(m.group(2), [])]
                if len(vie) == 1 and vie[0]:
                    k, off, ty2, ini, per = vie[0]
                    info["at"] = (off, larg(ty), larg(sig[k]["tipo"]))   # first bit, width, width of the whole signal: names.py and the bench put the pieces together again
                    info["sig"], info["pezzo"] = k, per
                    v = valore(ini, d, sig[k]["tipo"]) if ini else 0
                    mp = mappe(b); tab = VERSO.get(k) or {}
                    for q, z in (("clock", 1), ("reset", 2)):
                        if len(ops) == 4 or q == "clock":
                            o = traccia(ops[z], *mp[:4], pt); pp = tab.get(o[0]) if o else None
                            info[q] = "?" if pp is None else "neg" if (o[1] ^ pp) else "pos"
                            if pp is None: MOTIVI.append((q, k, sig[k]["nome"], "origine nel giro", dopo_deseq.giro, o, "tabella", dict(tab)))
                    if v is None: raise Errore(f"valore iniziale non costante di {sig[k]}")
                    w = larg(ty); v = (v >> off) & ((1 << w) - 1)
                    if "preset" not in re.sub(r'"(?:\\.|[^"\\])*"', "", prop):
                        if re.fullmatch(r"i\d+", ty): prop += f", preset = {'true' if v else 'false'}" if w == 1 else f", preset = {v} : {ty}"
                        elif v: raise Errore(f"memoria {sig[k]} con valore iniziale diverso da 0")
                        else: prop += f", preset = 0 : i{w}" 
                elif "preset" not in re.sub(r'"(?:\\.|[^"\\])*"', "", prop): raise Errore(f"registro senza valore iniziale di cui non si trova il segnale: {m.group(8)} {dest.get(m.group(2))}")
                nm = f's{info["sig"]}' + "".join(f"[{x}]" for x in (info["pezzo"] or ())) if info["sig"] else f"r{i}"
                piece = f"s{info['sig']}p{i}" if info["pezzo"] and re.fullmatch(r"i\d+", ty) else ""
                prop = re.sub(r'\bname = "((?:[^"\\]|\\.)*)"', f'name = "{nm if not info["pezzo"] else piece}"', prop)
                reg[i] = info
                r = f'{m.group(1)}{m.group(3)}{m.group(4)}{prop}{m.group(6)}{ty} loc("fnx.r":{i}:1)'
            out.append(r)
        out[-1:] = [out[-1]]
    return "\n".join(out), reg
def togli_morti(t):
    """passo 4a del piano: via le scritture dei segnali mai letti (una passata)"""
    out=[]
    for b in re.split(r'(?m)^(?=  "hw\.module"\()', t):
        rr=b.split("\n"); usi={}
        for i,r in enumerate(rr):
            for x in set(re.findall(r'%[A-Za-z0-9_]+', r)): usi.setdefault(x,[]).append(i)
        via=set()
        def morto(x, d):
            tol=set()
            for i in usi.get(x,[]):
                if i==d: continue
                r=rr[i]
                if re.match(r'^\s*"llhd\.(?:drv|assign)"\(%s, '%re.escape(x), r): tol.add(i); continue
                m=re.match(r'^\s*(%%\w+) = "llhd\.sig\.(?:extract|array_get)"\(%s, '%re.escape(x), r)
                if m:
                    s=morto(m.group(1),i)
                    if s is None: return None
                    tol|=s; continue
                return None
            return tol
        for i,r in enumerate(rr):
            m=re.match(r'^\s*(%\w+) = "llhd\.sig"',r)
            if m:
                s=morto(m.group(1),i)
                if s: via|=s; TOLTI.append(m.group(1))
        out.append("\n".join(r for i,r in enumerate(rr) if i not in via))
    return "".join(out)
def dce(t):
    while True:
        out=[]; n=0
        for b in re.split(r'(?m)^(?=  "hw\.module"\()', t):
            c={}
            for x in re.findall(r'%\w+', b): c[x]=c.get(x,0)+1
            rr=[]
            for r in b.split("\n"):
                m=re.match(r'^\s*(%\w+) = "(?:comb\.\w+|llhd\.prb|llhd\.prb_net|hw\.constant)"',r)
                if m and c[m.group(1)]==1: n+=1; continue
                rr.append(r)
            out.append("\n".join(rr))
        t="".join(out)
        if not n: return t
def porte(b):
    m=re.search(r'(?m)^  \^bb0\((.*)$',b)
    return {x:i for i,x in enumerate(re.findall(r'(%\w+): ',m.group(1)))} if m else {}
VERSO={}
def traccia(x, d, asg, sid, iid, pt, segui_sig=None, k=0, inv=0):
    """origine del piano: ("p",i) porta, ("s",k) segnale nostro, ("i",k,res) uscita di istanza; numero di inversioni. None se altro"""
    while k < 80:
        k += 1
        if x in pt: return ("p", pt[x]), inv
        b0, _, ri = x.partition("#")
        if b0 not in d: return None
        n, a, p = d[b0]
        if n in ("seq.to_clock", "seq.from_clock"): x = a[0]
        elif n == "seq.clock_inv": x, inv = a[0], inv ^ 1
        elif n == "comb.xor" and len(a) == 2 and d.get(a[1], ("",))[0] == "hw.constant" and cost(d[a[1]][2]) in (1, -1): x, inv = a[0], inv ^ 1
        elif n == "llhd.prb_net":
            if len(asg.get(a[0], [])) != 1: return None
            x = asg[a[0]][0]
        elif n == "llhd.prb":
            k2 = sid.get(a[0])
            if k2 is None: return None
            if segui_sig is not None and len(segui_sig.get(a[0], [])) == 1: x = segui_sig[a[0]][0]; continue
            return ("s", k2), inv
        elif n == "hw.instance": return ("i", iid[b0], ri or "0"), inv
        else: return None
    return None
def mappe(b):
    d, asg, sid, iid, drv = {}, {}, {}, {}, {}
    prof = 0
    for r in b.split("\n"):
        m = re.match(r'^\s*(%\w+)(?::\d+)? = "([\w.]+)"\((.*?)\)(?: <\{(.*?)\}>)?', r)
        if m: d[m.group(1)] = (m.group(2), [x.strip() for x in m.group(3).split(",") if x.strip()], m.group(4) or "")
        m = re.match(r'^\s*"llhd\.assign_net"\((%\w+), (%[\w#]+)\)', r)
        if m: asg.setdefault(m.group(1), []).append(m.group(2))
        m = re.match(r'^(\s*)"llhd\.(assign|drv)"\((%\w+), (%[\w#]+)[,)]', r)
        if m: drv.setdefault(m.group(3), []).append(m.group(4) if m.group(1) == "    " else None)
        m = re.match(r'^\s*(%\w+) = "llhd\.sig"\(.*name = "s(\d+)"', r)
        if m: sid[m.group(1)] = int(m.group(2))
        m = re.match(r'^\s*(%\w+)(?::\d+)? = "hw\.instance"\(.*instanceName = "i(\d+)"', r)
        if m: iid[m.group(1)] = int(m.group(2))
    drv = {k: v for k, v in drv.items() if None not in v}
    return d, asg, sid, iid, drv
def leggi_verso(t):
    VERSO.clear()
    for b in re.split(r'(?m)^(?=  "hw\.module"\()', t):
        pt = porte(b); d, asg, sid, iid, drv = mappe(b)
        def base(x):
            while x in d and d[x][0].startswith("llhd.sig."): x = d[x][1][0]
            return sid.get(x)
        dentro = False
        for r in b.split("\n") + ["    "]:
            if '"llhd.process"' in r: dentro = True; oss = []; scr = set(); sp = len(r) - len(r.lstrip()); continue
            if dentro:
                m = re.match(r'^\s*"llhd\.wait"\((.*?)\)', r)
                if m: oss += [x.strip() for x in m.group(1).split(",") if x.strip()]
                m = re.match(r'^\s*"llhd\.(?:drv|assign)"\((%\w+),', r)
                if m: scr.add(base(m.group(1)))
                if re.match(r'^ {%d}\}\)' % sp, r):
                    dentro = False; tab = {}
                    for x in oss:
                        ris = [traccia(x, d, asg, sid, iid, pt)]
                        if os.environ.get("CATENA"): ris.append(traccia(x, d, asg, sid, iid, pt, drv))
                        for s in {y for y in ris if y}: tab[s[0]] = None if tab.get(s[0], s[1]) != s[1] else s[1]
                    for k in scr:
                        if k:
                            v = VERSO.setdefault(k, {})
                            for o, i in tab.items(): v[o] = None if o in v and v[o] != i else i
TOLTI=[]
MOTIVI=[]
RIDUCI = "builtin.module(hw.module(llhd-lower-processes,cse,canonicalize,llhd-remove-control-flow,cse,canonicalize,llhd-sig2reg,cse,canonicalize,llhd-hoist-signals,cse,canonicalize))"
def norm(t): return re.sub(r"loc\(.*?\)|#loc\d*|%\w+", "", t)
def pipeline2(ir, controllo=lambda t: None):
    """passi 3-5 del PIANO alla lettera (4a: task vuoti; 4b; 4c; tabella dei versi con origini)"""
    MOTIVI.clear()
    import converti as _C
    ir = passi(_C.togli_coroutine_vuote(passi(ir, "builtin.module()", False))[0], "builtin.module()", True)
    t, sig, ist = prepara_ir0(ir)
    t = passi(t, P1)
    if '"scf.' in t:
        # mlir-opt does not know hw.module, so it cannot find a function called from inside one: hide the calls for this pass
        t = t.replace('"func.call"(', '"fnx.call"(')
        t = esegui([CB + "mlir-opt", "--allow-unregistered-dialect", "--pass-pipeline=builtin.module(convert-scf-to-cf{allow-pattern-rollback=true})", *GEN], t)
        t = t.replace('"fnx.call"(', '"func.call"(')
    t = passi(t, "builtin.module(llhd-inline-calls,symbol-dce)"); leggi_verso(t)
    t = passi(t, P2.replace(",llhd-deseq", "")); controllo(t)
    reg = {}; giri = 0
    while True:
        prima = t
        t = passi(t, "builtin.module(hw.module(llhd-deseq))")
        dopo_deseq.alias = {m.group(1): m.group(2) for m in re.finditer(r'^(#loc\d*) = loc\((.*)\)$', t, re.M)}
        dopo_deseq.giro = giri + 1
        t, reg = dopo_deseq(t, sig, reg); giri += 1
        t = passi(t, RIDUCI)
        if giri >= 2 and norm(t) == norm(prima): break
        if giri > 8: raise Errore("troppi giri")
    pipeline2.giri = giri
    if any(v["clock"] not in ("pos","neg") or v["reset"] not in (None,"pos","neg") for v in reg.values()): raise Errore("PASSO 5: origine non nella tabella: " + str(MOTIVI))
    t = passi(t, P3, True)
    al = {m.group(1): m.group(2) for m in re.finditer(r'^(#loc\d*) = loc\((.*)\)$', t, re.M)}
    for r in t.split("\n"):
        m = FR.match(r)
        if m and '"fnx.r":' not in al.get(m.group(8), m.group(8)): raise Errore("registro senza segno: " + r[:200])
    return t, {"sig": sig, "ist": ist, "reg": reg}
