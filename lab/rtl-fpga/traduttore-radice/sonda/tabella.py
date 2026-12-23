"""Provvisorio: tabella letta dall'albero di Verilator sul testo unico, applicata al formato moore (--import-only).
1. indici variabili di vettori e memorie: la catena di conti che circt fa sull'indice si rifa alla larghezza e con il segno di Verilator;
2. blocchi always @(*) che Verilator ha tolto (nessuna variabile letta): si tolgono, copia per copia del modulo."""
import glob, json, os, random, re, shutil, subprocess, tempfile
from radice import Errore, esegui, S, CB

LOC = re.compile(r'^(#loc\d+) = loc\("(?:[^"\\]|\\.)*":(\d+):(\d+)(?: to (?:(\d+))?:(\d+))?\)$')
RIGA = re.compile(r'^\s*(?:(%\S+)(?::\d+)? = )?([\w.]+)\s?(.*?)(?: loc\((#loc\d+)\))?$')


def alberi(T, top):
    d = tempfile.mkdtemp(prefix="tab_")
    try:
        esegui([S + "/inst/bin/verilator", "--json-only", "--dump-tree-json", "--dumpi-tree-json", "3", "-Wno-fatal", "-Wno-lint", "-Wno-style",
                "--no-timing", "--quiet", "--top-module", top, "-Mdir", d, T])
        def prendi(nome, dopo=0):
            f = sorted(x for x in glob.glob(d + f"/*_{nome}.tree.json") if int(re.search(r"_(\d{3})_", os.path.basename(x)).group(1)) > dopo)
            if not f: raise Errore("albero di Verilator: manca il passo " + nome)
            return json.load(open(f[0])), int(re.search(r"_(\d{3})_", os.path.basename(f[0])).group(1))
        w, n = prendi("width")
        # il primo albero stampato dopo quello delle larghezze (Verilator stampa un passo solo se ha cambiato qualcosa)
        dopo = sorted((int(m.group(1)), x) for x in glob.glob(d + "/*.tree.json") for m in [re.search(r"_(\d{3})_\w+\.tree\.json$", x)] if m and int(m.group(1)) > n)
        finale = [x for x in glob.glob(d + "/*.tree.json") if not re.search(r"_\d{3}_\w+\.tree\.json$", x)]
        return w, json.load(open(dopo[0][1] if dopo else finale[0]))
    finally: shutil.rmtree(d, ignore_errors=True)


def pos(n):
    m = re.match(r"\w+,(\d+):(\d+)", n.get("loc", "")); return (int(m.group(1)), int(m.group(2))) if m else (0, 0)


def leggi(albero):
    """modulo -> {'sel': {pos: [nodo]}, 'alw': {pos: [percorso]}, 'ist': {pos: [modulo]}}, piu' larghezza dei tipi."""
    ad = {}
    def tutti(n):
        st = [n]
        while st:
            x = st.pop()
            if isinstance(x, dict):
                if "addr" in x: ad[x["addr"]] = x
                st.extend(v for v in x.values() if isinstance(v, (dict, list)))
            elif isinstance(x, list): st.extend(x)
    tutti(albero)
    mod = {}
    for m in albero["modulesp"]:
        r = {"sel": {}, "alw": {}, "ist": {}, "parola": {}, "est": {}, "orig": m.get("origName")}
        def v(n, p):
            if isinstance(n, list):
                for x in n: v(x, p)
                return
            if not isinstance(n, dict): return
            t = n.get("type")
            if t in ("BEGIN", "GENBLOCK") and n.get("name"): p = p + "/" + n["name"]
            if t == "SEL" and n.get("declRange") or t == "ARRAYSEL": r["sel"].setdefault(pos(n), []).append(n)
            if t == "ALWAYS" and n.get("keyword") != "cont_assign": r["alw"].setdefault(pos(n), []).append(p); r["parola"][pos(n)] = n.get("keyword")
            if t in ("EXTEND", "EXTENDS"): r["est"].setdefault(pos(n), []).append((t, n["lhsp"][0]))
            if t == "CELL": r["ist"].setdefault(pos(n), []).append(ad.get(n.get("modp"), {}).get("name"))
            for x in n.values():
                if isinstance(x, (dict, list)): v(x, p)
        v(m, ""); mod[m["name"]] = r
    def tipo(n):
        d = ad.get(n.get("dtypep"), {})
        while d.get("type") == "REFDTYPE": d = ad.get(d.get("refDTypep"), {})
        g = d.get("range"); w = abs(int(g.split(":")[0]) - int(g.split(":")[1])) + 1 if g else {"integer": 32, "int": 32, "time": 64, "longint": 64, "shortint": 16, "byte": 8}.get(d.get("keyword"), 1 if d.get("type") == "BASICDTYPE" else None)
        return w, bool(d.get("signed"))
    def nudo(n):
        d = ad.get(n.get("dtypep"), {})
        while d.get("type") == "REFDTYPE": d = ad.get(d.get("refDTypep"), {})
        return d
    tipo.nudo = nudo; tipo.ad = ad
    return mod, tipo


def bit_tipo(t):
    """bit di un tipo impaccato di circt: l8, array<3 x l8>, struct<{a: l4, b: l8}>"""
    t = t.strip(); m = re.fullmatch(r"[li](\d+)", t)
    if m: return int(m.group(1))
    m = re.fullmatch(r"array<(\d+) x (.*)>", t)
    if m: w = bit_tipo(m.group(2)); return w and int(m.group(1)) * w
    m = re.fullmatch(r"struct<\{(.*)\}>", t)
    if m:
        liv, cur, tot = 0, "", 0
        for c in m.group(1) + ",":
            liv += (c in "<{(") - (c in ">})")
            if c == "," and not liv:
                w = bit_tipo(cur.split(":", 1)[1])
                if not w: return None
                tot += w; cur = ""
            else: cur += c
        return tot
    return None


def larg(t):
    m = re.fullmatch(r"(?:ref<)?[li](\d+)>?", t); return int(m.group(1)) if m else None


OPS = {"ADD": "moore.add", "SUB": "moore.sub", "NOT": "moore.not", "NEGATE": "moore.neg", "MUL": "moore.mul", "MULS": "moore.mul", "AND": "moore.and",
       "OR": "moore.or", "XOR": "moore.xor", "SHIFTL": "moore.shl", "SHIFTR": "moore.shr", "SHIFTRS": "moore.ashr", "DIV": "moore.divu", "DIVS": "moore.divs",
       "MODDIV": "moore.modu", "MODDIVS": "moore.mods"}
MODULARI = {"moore.add", "moore.sub", "moore.mul", "moore.and", "moore.or", "moore.xor", "moore.not", "moore.neg"}
FOGLIE = {"moore.read", "moore.extract", "moore.dyn_extract", "moore.concat", "moore.replicate", "moore.constant", "moore.packed_to_sbv", "func.call"}
LOGICI = {"LOGAND", "LOGOR", "LOGNOT"}
DIVISIONI = {"moore.divu", "moore.divs", "moore.modu", "moore.mods"}
GEMELLI = {"moore.divu": "moore.divs", "moore.modu": "moore.mods", "moore.shr": "moore.ashr"}; GEMELLI.update({b: a for a, b in list(GEMELLI.items())})
PASSANTI = {"moore.logic_to_int", "moore.int_to_logic"}


def tipo_ris(op, resto):
    t = re.sub(r" \{$", "", resto).rsplit(" : ", 1)[-1]; t = t.split(" -> ")[-1] if " -> " in t else t.split(", ")[0]
    m = re.fullmatch(r"(?:!moore\.|ref<|net<)?([li])(\d+)>?", t.strip())
    if not m: return None, None
    return ({"moore.logic_to_int": "i", "moore.int_to_logic": "l"}.get(op, m.group(1)), int(m.group(2)))


def costante(n):
    m = re.fullmatch(r"\??(\d*)\??'?\??s?([hdbo])([0-9a-fA-F_]+)", n.get("name", ""))
    if not m: raise Errore("indice: costante non capita " + str(n.get("name")))
    return int(m.group(3), {"h": 16, "d": 10, "b": 2, "o": 8}[m.group(2)])


def conto(o, a, b, w):
    """un'operazione a w bit"""
    sg = lambda v: v - (1 << w) if v >> (w - 1) & 1 else v
    if o in ("moore.divs", "moore.mods", "moore.ashr"): a = sg(a)
    if o in ("moore.divs", "moore.mods"): b = sg(b)
    if o in DIVISIONI:
        if not b: return 0
        q = abs(a) // abs(b); q = -q if (a < 0) != (b < 0) else q; v = q if "div" in o else a - q * b
    else: v = {"moore.add": lambda: a + b, "moore.sub": lambda: a - b, "moore.mul": lambda: a * b, "moore.and": lambda: a & b, "moore.or": lambda: a | b, "moore.xor": lambda: a ^ b,
               "moore.not": lambda: ~a, "moore.neg": lambda: -a, "moore.shl": lambda: a << min(b, w), "moore.shr": lambda: a >> min(b, w), "moore.ashr": lambda: a >> min(b, w)}[o]()
    return v % (1 << w)


def nodi_sotto(n):
    if isinstance(n, dict):
        if "type" in n: yield n
        for x in n.values(): yield from nodi_sotto(x)
    elif isinstance(n, list):
        for x in n: yield from nodi_sotto(x)


def vero(n):
    """primo nodo sotto le estensioni e i tagli messi da Verilator"""
    while n.get("type") in ("EXTEND", "EXTENDS") or n.get("type") == "SEL" and not n.get("declRange"): n = (n.get("lhsp") or n.get("fromp"))[0]
    return n


class Conti:
    """rifa' il conto di un indice come lo fa Verilator (stesso albero, stesse larghezze) usando i valori gia' letti da circt"""
    def __init__(s, nome, L_, out, defs, rami, tw, curate, dove, sicure, corpi=None, loc=None, testo=()):
        s.corpi, s.loc, s.testo, s.fatti = corpi if corpi is not None else {}, loc or {}, testo, {}
        s.b, s.L, s.out, s.defs, s.rami, s.tw, s.cur, s.dove, s.n, s.sicure = nome, L_, out, defs, rami, tw, curate, dove, 0, sicure
    def nuovo(s, op, txt):
        s.n += 1; r = f"{s.b}_{s.n}"; s.out.append(f"{r} = {op} {txt}{s.L}"); s.defs[r] = (op, txt.split("\n")[0], None); return r
    def cost(s, v, w, d): v %= 1 << w; return s.nuovo("moore.constant", f"{v if v < 1 << (w - 1) else v - (1 << w)} : {d}{w}")
    def kost(s, z): return int(re.match(r"-?\d+", s.defs[z][1]).group(0)) if z in s.defs and s.defs[z][0] == "moore.constant" else False
    def tipo(s, y): return tipo_ris(*s.defs[y][:2]) if y in s.defs else (None, None)
    def uguali(s, a, b):
        (da, wa), (db, wb) = s.tipo(a), s.tipo(b)
        if da != db: a, b = [x if d == "l" else s.nuovo("moore.int_to_logic", f"{x} : i{w}") for x, d, w in ((a, da, wa), (b, db, wb))]
        return a, b, s.tipo(a)[0]
    def args(s, y): m = re.match(r"(%[\w.$]+)(?:, (%[\w.$]+))? : ", s.defs[y][1]); return (m.group(1), m.group(2)) if m else (None, None)
    def no(s, perche): raise Errore(f"indice alla riga {s.dove[0]} colonna {s.dove[1]}: {perche}")
    def speciali(s, y):
        """conti dentro y il cui risultato dipende dalla larghezza o dal segno (divisioni, resti, spostamenti a destra); '?' = estensione non confermata"""
        if y not in s.defs: return ["?"]
        o = s.defs[y][0]
        if o in FOGLIE or s.tipo(y)[1] == 1: return []
        if o in ("moore.zext", "moore.sext") and y not in s.sicure: return ["?"]
        a = [x for x in s.args(y) if x]
        if o in MODULARI: return sorted(q for x in a for q in s.speciali(x))
        if o in PASSANTI or o in ("moore.shl", "moore.zext", "moore.sext", "moore.trunc"): return s.speciali(re.match(r"%[\w.$]+", s.defs[y][1]).group(0))
        if o == "moore.conditional": return sorted(q for x in s.rami[y] for q in x) if len(s.rami.get(y, [])) == 2 else ["?"]
        if o in ("moore.shr", "moore.ashr"): return sorted([o] + s.speciali(a[0]))
        if o in DIVISIONI: return sorted([o] + [q for x in a for q in s.speciali(x)])
        return ["?"]
    def modulare(s, y):
        """True se i bit bassi di y non dipendono dalla larghezza a cui e' calcolato"""
        return not s.speciali(y)
    @staticmethod
    def figli(n):
        t = n.get("type"); k = ()
        if t == "COND": k = ("thenp", "elsep")
        elif t in ("SHIFTL", "SHIFTR", "SHIFTRS", "EXTEND", "EXTENDS"): k = ("lhsp",)
        elif t == "SEL" and not n.get("declRange"): k = ("fromp",)
        elif t in OPS: k = ("lhsp", "rhsp")
        return [x for q in k for x in n.get(q) or []]
    def speciali_n(s, n):
        t = n.get("type"); return sorted(([OPS[t]] if OPS.get(t) in DIVISIONI or t in ("SHIFTR", "SHIFTRS") else []) + [q for x in s.figli(n) for q in s.speciali_n(x)])
    def segna(s, n):
        """le estensioni di n sono gia' giuste nel valore di circt che si usa al suo posto: il controllo Q2g non deve fermarle"""
        if n.get("type") in ("EXTEND", "EXTENDS"): s.cur.add(pos(n))
        for x in s.figli(n): s.segna(x)
    def copia_ramo(s, righe, dentro, ris):
        """copia fuori dalla scelta i conti di un ramo, con nomi nuovi; ritorna il nome del risultato"""
        s.n += 1; nomi = {x: f"{s.b}_c{s.n}_{i}" for i, x in enumerate(dentro)}
        cambia = lambda t: re.sub(r"%[\w.$]+", lambda m: nomi.get(m.group(0), m.group(0)), t)
        for l in righe:
            m = re.match(r"\s*(?:%[\w.$]+ = )?([\w.]+)", l)
            if m and not re.match(r"moore\.(?!.*assign|.*wait|.*event)", m.group(1)) and m.group(1) != "func.call": s.no("ramo di una scelta con " + m.group(1))
            s.out.append(cambia(l))
        for x, (q, sic, ram, cor) in dentro.items():
            s.defs[nomi[x]] = (q[0], cambia(q[1]), q[2])
            if sic: s.sicure.add(nomi[x])
            if ram is not None: s.rami[nomi[x]] = ram
            if cor is not None: s.corpi[nomi[x]] = [([cambia(l) for l in a], {nomi.get(k, k): ((v[0][0], cambia(v[0][1]), v[0][2]),) + v[1:] for k, v in b.items()}, cambia(c)) for a, b, c in cor]
        return nomi.get(ris, ris)
    def taglia(s, y, w):
        d, wy = s.tipo(y); return y if wy == w else s.nuovo("moore.trunc", f"{y} : {d}{wy} -> {d}{w}")
    def allunga(s, y, w, segno):
        d, wy = s.tipo(y); return y if wy == w else s.nuovo("moore.sext" if segno else "moore.zext", f"{y} : {d}{wy} -> {d}{w}")
    def stese(s, n):
        """estensioni delle foglie di una scelta c ? a : b (o di and/or/xor): {False}, {True} (con il segno) o altro"""
        t = n.get("type")
        if t in ("EXTEND", "EXTENDS"): return {(t == "EXTENDS", s.tw(n["lhsp"][0])[0])}
        if t == "COND": return s.stese(n["thenp"][0]) | s.stese(n["elsep"][0])
        if t in ("AND", "OR", "XOR"): return s.stese(n["lhsp"][0]) | s.stese(n["rhsp"][0])
        if t == "CONST" and costante(n) >> (s.tw(n)[0] - 1) == 0: return {(False, costante(n).bit_length())}
        return {(None, 0)}
    def segno_scritto(s, p, t):
        """True se alla posizione p del testo c'e' proprio l'operatore di quel nodo (conto scritto nel sorgente)"""
        return s.testo[p[0] - 1][p[1] - 1:p[1]] == {"ADD": "+", "SUB": "-", "MUL": "*"}[t]
    # --- ricontrollo: il conto rifatto e l'albero di Verilator devono dare lo stesso numero con valori a caso
    def foglie_n(s, n, f):
        t = n.get("type")
        if t == "CONST": return
        k = []
        if t == "COND": s.vero_falso(n["condp"][0], f, None); k = ["thenp", "elsep"]
        elif t in LOGICI: s.vero_falso(n, f, None); return
        elif t in ("EXTEND", "EXTENDS"): k = ["lhsp"]
        elif t == "SEL" and not n.get("declRange"): k = ["fromp"]
        elif t in OPS: k = ["lhsp", "rhsp"]
        else: f.append((s.tw(n)[0], n)); return
        for q in k:
            for x in n.get(q) or []: s.foglie_n(x, f)
    def vero_falso(s, n, f, it):
        """valori da un bit: && || ! si seguono dentro (circt li scrive and/or/not a 1 bit); il resto e' una foglia da un bit. Con it calcola"""
        t = n.get("type")
        if t in LOGICI or t in ("AND", "OR", "XOR", "NOT") and s.tw(n)[0] == 1:
            a = s.vero_falso(n["lhsp"][0], f, it); b = s.vero_falso(n["rhsp"][0], f, it) if n.get("rhsp") else 0
            if it: return 1 - a if "NOT" in t else a & b if "AND" in t else a ^ b if t == "XOR" else a | b
            return
        if t == "CONST": return int(costante(n) != 0)
        if it: return next(it)
        f.append((1, n))
    def rami_di(s, y, amb): return (amb[y][3] if y in amb else s.corpi.get(y)) or s.fatti.get(y) or s.no("scelta senza rami")
    def foglie_y(s, y, f, amb):
        o, rs, lo = amb[y][0] if y in amb else s.defs.get(y, ("?", "", None))
        if o == "moore.constant": return
        a = re.findall(r"%[\w.$]+", rs.split(" : ")[0])
        if o == "moore.conditional":
            s.foglie_y(a[0], f, amb)
            for q in s.rami_di(y, amb): s.foglie_y(q[2], f, {**amb, **q[1]})
        elif o in ("moore.zext", "moore.sext", "moore.trunc", "moore.shl", "moore.shr", "moore.ashr") or o in PASSANTI or o in MODULARI or o in DIVISIONI or o == "moore.extract" and re.fullmatch(r"%tab\d+_\d+", y):
            for x in a: s.foglie_y(x, f, amb)
        else: f.append((tipo_ris(o, rs)[1], lo))
    def conta_n(s, n, it):
        t = n.get("type"); w = s.tw(n)[0]; M = (1 << w) - 1
        if t == "CONST": return costante(n) & M
        if t in LOGICI: return s.vero_falso(n, None, it)
        if t == "COND": c = s.vero_falso(n["condp"][0], None, it); a, b = s.conta_n(n["thenp"][0], it), s.conta_n(n["elsep"][0], it); return a if c else b
        if t in ("EXTEND", "EXTENDS"):
            v = s.conta_n(n["lhsp"][0], it); wf = s.tw(n["lhsp"][0])[0]; return (v - (1 << wf) if t == "EXTENDS" and v >> (wf - 1) & 1 else v) & M
        if t == "SEL" and not n.get("declRange"): return s.conta_n(n["fromp"][0], it) >> costante((n.get("lsbp") or n.get("bitp"))[0]) & M
        if t not in OPS: return next(it)
        a = s.conta_n(n["lhsp"][0], it); b = s.conta_n(n["rhsp"][0], it) if n.get("rhsp") else 0
        return conto(OPS[t], a, b, w)
    def conta_y(s, y, it, amb):
        o, rs, lo = amb[y][0] if y in amb else s.defs[y]; w = tipo_ris(o, rs)[1]; a = re.findall(r"%[\w.$]+", rs.split(" : ")[0])
        if o == "moore.constant": return int(re.match(r"-?\d+", rs).group(0)) % (1 << w)
        if o == "moore.conditional":
            c = s.conta_y(a[0], it, amb); v = [s.conta_y(x[2], it, {**amb, **x[1]}) for x in s.rami_di(y, amb)]; return v[0] if c else v[1]
        if o in ("moore.zext", "moore.sext", "moore.trunc") or o in PASSANTI or o == "moore.extract" and re.fullmatch(r"%tab\d+_\d+", y):
            v = s.conta_y(a[0], it, amb); wf = int(re.search(r" : [li](\d+)", rs).group(1))
            if o == "moore.sext" and v >> (wf - 1) & 1: v -= 1 << wf
            if o == "moore.extract": v >>= int(re.search(r" from (\d+) ", rs).group(1))
            return v % (1 << w)
        if o in MODULARI or o in DIVISIONI or o in ("moore.shl", "moore.shr", "moore.ashr"): v = [s.conta_y(x, it, amb) for x in a]; return conto(o, v[0], v[1] if len(v) > 1 else 0, w)
        return next(it)
    def ricontrolla(s, n, y):
        fn, fy = [], []; s.foglie_n(n, fn); s.foglie_y(y, fy, {})
        if [x[0] for x in fn] != [x[0] for x in fy]: s.no(f"conto ricostruito con valori diversi da quelli di Verilator ({[x[0] for x in fn]}, {[x[0] for x in fy]})")
        for (w, a), (_, lo) in zip(fn, fy):
            # la stessa variabile, nello stesso punto del testo
            l = s.loc.get(lo); q = [pos(x) for x in nodi_sotto(a) if x.get("type") == "VARREF"]
            if l and q and not (l[:2] <= min(q) and max(q) <= l[2:4]): s.no(f"conto ricostruito con un valore preso da un altro punto (riga {l[0]} colonna {l[1]}, Verilator {min(q)})")
        ww = s.tipo(y)[1]; caso = random.Random(1)
        for k in range(40):
            v = [caso.getrandbits(w) if k > 1 else -k % (1 << w) for w, _ in fn]
            a, b = s.conta_n(n, iter(v)) % (1 << ww), s.conta_y(y, iter(v), {})
            if a != b: s.no(f"conto ricostruito diverso da quello di Verilator: con {v} da' {b}, Verilator {a}")
    def rifai(s, n, y, serve):
        """valore del nodo n di Verilator; y e' il valore di circt per la stessa espressione del sorgente; servono i 'serve' bit bassi.
        Ritorna un valore largo quanto n, oppure piu' stretto ma con almeno 'serve' bit giusti."""
        t, p, wn = n.get("type"), pos(n), s.tw(n)[0]
        if wn is None: s.no(f"larghezza di {t} non capita")
        serve = min(serve, wn)
        if t == "CONST": return s.cost(costante(n), serve, "l")
        # conti aggiunti da Verilator, che nel sorgente non ci sono: hanno la posizione del loro operando
        if t == "SEL" and not n.get("declRange"):
            b = (n.get("lsbp") or n.get("bitp"))[0]
            if b.get("type") != "CONST": s.no("taglio con inizio variabile")
            b = costante(b); z = s.rifai(n["fromp"][0], y, b + serve); d, w = s.tipo(z)
            return s.taglia(z, serve) if not b else s.nuovo("moore.extract", f"{z} from {b} : {d}{w} -> {d}{serve}")
        if t in ("EXTEND", "EXTENDS"):
            f = n["lhsp"][0]; wf = s.tw(f)[0]; s.cur.add(p)
            z = s.rifai(f, y, min(serve, wf)); return s.taglia(z, serve) if s.tipo(z)[1] >= serve else s.allunga(z, serve, t == "EXTENDS")
        if t in ("SUB", "ADD", "MUL"):
            a, b = n["lhsp"][0], n["rhsp"][0]
            agg = (a, b) if a.get("type") == "CONST" and pos(a) == p else (b, a) if b.get("type") == "CONST" and pos(b) == p else None
            if agg and p != s.dove and pos(vero(agg[1])) != p and s.segno_scritto(p, t): agg = None   # conto del sorgente, con la costante ristretta da Verilator
            if agg:
                z = s.taglia(s.rifai(agg[1], y, serve), serve); d = s.tipo(z)[0]; c = s.cost(costante(agg[0]), serve, d)
                return s.nuovo(OPS[t], f"{c}, {z} : {d}{serve}" if agg[0] is a else f"{z}, {c} : {d}{serve}")
        # espressione scritta nel sorgente: si segue insieme a quella di circt
        while True:
            d, wy = s.tipo(y)
            if wy is None: s.no(f"valore di circt non capito ({s.defs.get(y)})")
            if wy == wn and s.speciali(y) == s.speciali_n(n): s.segna(n); return y
            if wy >= serve and s.modulare(y): s.segna(n); return s.taglia(y, min(wy, wn)) if wy > wn else y
            o = s.defs[y][0]; A, B = s.args(y)
            if o == "moore.and" and t != "AND" and s.kost(B) is not False and s.kost(B) & ((1 << serve) - 1) == (1 << serve) - 1: y = A; continue   # maschera che Verilator ha tolto
            if o in ("moore.zext", "moore.sext", "moore.trunc") + tuple(PASSANTI):
                if s.defs[y][2] in s.loc: s.cur.add(s.loc[s.defs[y][2]][:2])   # estensione di circt non usata
                y = re.match(r"%[\w.$]+", s.defs[y][1]).group(0); continue
            break
        e = s.stese(n); mo = OPS.get(t); o = s.defs[y][0]; A, B = s.args(y)
        if t == "COND" and o == "moore.conditional" and len(s.corpi.get(y, [])) == 2:
            # i due rami si rifanno fuori dalla scelta (sono conti senza effetti), alla larghezza di Verilator
            if not (s.modulare(y) and None not in {x[0] for x in e} and len({x[0] for x in e}) == 1 and max(x[1] for x in e) <= wy < wn):
                r = [s.rifai(n[k][0], s.copia_ramo(*q), serve) for k, q in zip(("thenp", "elsep"), s.corpi[y])]
                r1, r2, d = s.uguali(*[s.taglia(z, serve) for z in r]); q = f"{d}{serve}"; cc = s.defs[y][1].split(" -> ")[0]
                z = s.nuovo("moore.conditional", f"{cc} -> {q} {{\n moore.yield {r1} : {q}{s.L}\n}} {{\n moore.yield {r2} : {q}{s.L}\n}}"); s.fatti[z] = [([], {}, r1), ([], {}, r2)]; return z
        if s.modulare(y) and t in ("COND", "AND", "OR", "XOR") and len({x[0] for x in e}) == 1 and None not in {x[0] for x in e} and max(x[1] for x in e) <= wy < wn:
            s.segna(n); return s.allunga(y, serve, e.pop()[0]) if serve > wy else y
        a = n["lhsp"][0] if n.get("lhsp") else None; b = n["rhsp"][0] if n.get("rhsp") else None
        # Verilator scrive x * 2^k come x << k, x / 2^k come x >> k, x % 2^k come x & (2^k - 1)
        if b is not None and b.get("type") == "CONST" and s.kost(B) is not False:
            q = costante(b)
            if t == "SHIFTL" and o == "moore.mul" and s.kost(B) == 1 << q: mo = o; b = None
            elif t == "SHIFTR" and o in ("moore.divu", "moore.divs") and s.kost(B) == 1 << q: mo = "moore.divu"; b = None
            elif t == "AND" and o in ("moore.modu", "moore.mods") and s.kost(B) == q + 1: mo = "moore.modu"; b = None
        if mo is None or o != mo and GEMELLI.get(o) != mo: s.no(f"Verilator lo calcola a {wn} bit, lo standard a {wy} ({t}, {o})")
        bassi = serve if mo in MODULARI or mo == "moore.shl" else wn
        if a is not None and b is not None and mo in MODULARI and a.get("type") == "CONST" and s.kost(A) is False and s.kost(B) is not False: A, B = B, A
        z1 = s.rifai(a, A, bassi)
        if s.tipo(z1)[1] != bassi: z1 = s.taglia(z1, bassi)
        d = s.tipo(z1)[0]
        if mo in ("moore.not", "moore.neg"): return s.nuovo(mo, f"{z1} : {d}{bassi}")
        if mo in ("moore.shl", "moore.shr", "moore.ashr"):
            db, wb = s.tipo(B)
            if wb is None: s.no("spostamento non capito")
            if db != d: B = s.nuovo("moore.int_to_logic" if d == "l" else "moore.logic_to_int", f"{B} : {db}{wb}")
            return s.nuovo(mo, f"{z1}, {B} : {d}{bassi}, {d}{wb}")
        z2 = s.cost(s.kost(B), bassi, d) if b is None else s.rifai(b, B, bassi)
        if s.tipo(z2)[1] != bassi: z2 = s.taglia(z2, bassi)
        z1, z2, d = s.uguali(z1, z2); return s.nuovo(mo, f"{z1}, {z2} : {d}{bassi}")


def forma(n, tipo):
    """impronta dell'espressione, per controllare che tutte le copie dicano lo stesso"""
    return (n.get("type"), tipo(n), tipo.nudo(n).get("declRange"), n.get("name") if n.get("type") in ("CONST", "VARREF") else None, n.get("widthConst"),
            tuple(forma(x, tipo) for k in ("fromp", "lsbp", "bitp", "lhsp", "rhsp", "thsp", "condp", "thenp", "elsep") for x in n.get(k) or []))


def elemento(C, n, sub, x, ix, kk, dx, W, wr, nn, tw):
    """da posizione del bit (ix, kk bit) a numero dell'elemento di un vettore impaccato di nn elementi"""
    el = W // nn; c = el.bit_length() - 1
    if el != wr: C.no("pezzo di piu' elementi impaccati insieme")
    if el == 1: return ix, kk, dx
    if el == 1 << c: return (C.nuovo("moore.extract", f"{ix} from {c} : {dx}{kk} -> {dx}{kk - c}") if kk > c else C.cost(0, 1, dx)), max(kk - c, 1), dx
    # posizione = elemento * el, tagliata a kk bit: se per qualche valore l'indice fa il giro e cade a meta' di un elemento non si sa dire
    q = sub
    while q.get("type") == "SEL" and not q.get("declRange"): q = q["fromp"][0]
    ie = q["rhsp"][0] if q.get("type") == "MUL" and q["lhsp"][0].get("type") == "CONST" else None
    if ie is None: C.no(f"elementi impaccati di {el} bit")
    def valori(n):
        t = n.get("type"); wn = tw(n)[0]
        if t == "CONST": return {costante(n)}
        if t in ("EXTEND", "EXTENDS") and tw(n["lhsp"][0])[0] <= 12:
            wf = tw(n["lhsp"][0])[0]; return {(v if t == "EXTEND" or v < 1 << (wf - 1) else v - (1 << wf)) % (1 << wn) for v in range(1 << wf)}
        if t in ("SUB", "ADD") and "CONST" in (n["lhsp"][0].get("type"), n["rhsp"][0].get("type")): return {(a + b if t == "ADD" else a - b) % (1 << wn) for a in valori(n["lhsp"][0]) for b in valori(n["rhsp"][0])}
        return set(range(1 << kk))
    if any(v * el % (1 << kk) < W and v >= nn for v in valori(ie)): C.no(f"elementi impaccati di {el} bit: l'indice puo' fare il giro")
    ce = max(nn - 1, 1).bit_length(); e = C.rifai(ie, x, ce); e = C.taglia(e, ce) if C.tipo(e)[1] > ce else e; C.ricontrolla(ie, e); d, w = C.tipo(e); return e, w, d


def applica(mlir, T, top, info):
    testo = open(T).read().split("\n"); w, c = alberi(T, top); (mw, tw), (mc, _) = leggi(w), leggi(c)
    loc = {}
    for l in mlir.split("\n"):
        m = LOC.match(l)
        if m: loc[m.group(1)] = (int(m.group(2)), int(m.group(3)), int(m.group(4) or m.group(2)), int(m.group(5) or m.group(3)))
    righe = mlir.split("\n")
    # copie di modulo: coppie (circt, Verilator) seguendo le istanze dal top
    cm, corr = {}, None
    for l in righe:
        m = re.match(r"\s*moore\.module (?:private )?@(\S+?)\(", l)
        if m: corr = m.group(1).strip('"'); cm[corr] = []
        elif re.match(r"\s*func\.func|\s*moore\.class", l): corr = None
        elif corr and "moore.instance " in l:
            m = re.search(r'moore\.instance "[^"]*" @("[^"]*"|\S+?)\(.*loc\((#loc\d+)\)$', l)
            if m: cm[corr].append((loc.get(m.group(2), (0, 0, 0, 0))[:2], m.group(1).strip('"')))
    coppie, coda = {}, [(top, next((k for k, v in mw.items() if v["orig"] == top or k == top), top))]
    while coda:
        a, b = coda.pop()
        if b in coppie.setdefault(a, set()): continue
        coppie[a].add(b); per = {}
        for p, x in cm.get(a, []): per.setdefault(p, []).append(x)
        for p, xs in per.items():
            ys = mw.get(b, {}).get("ist", {}).get(p, [])
            if len(ys) != len(xs):
                if len(set(ys)) == 1: ys = ys * len(xs)
                else: raise Errore(f"istanza alla riga {p[0]}: {len(xs)} copie per circt e {len(ys)} per Verilator")
            coda += zip(xs, ys)
    out, corr, defs, visti = [], None, {}, {}
    n_idx = n_alw = n_est = n_mem = n_scr = n_sal = 0; scritte = set(); guardie, rami, corpi, pila = {}, {}, {}, []; sicure = set(); curate = set(); salta = None; k = 0
    def nodi(tab, p):
        """nodi di Verilator alla posizione, uno per copia di generate; tutte le copie di modulo devono dire lo stesso"""
        ms = coppie.get(corr) if corr else None
        gr = [tab[m][p] for m in (ms or mw) if m in tab and p in tab[m]]
        return gr
    while k < len(righe):
        l = righe[k]; k += 1
        if salta is not None:
            if re.match(re.escape(salta) + r"\}", l): salta = None
            continue
        m = re.match(r"\s*(?:moore\.module (?:private )?@(\S+?)\(|(func\.func))", l)
        if m: corr = m.group(1).strip('"') if m.group(1) else None; defs, visti = {}, {}; guardie, rami, corpi, pila = {}, {}, {}, []; sicure = set(); out.append(l); continue
        m = re.match(r"(\s*)moore\.procedure always_comb \{$", l)
        if m:
            ind = m.group(1); j = next(q for q in range(k, len(righe)) if righe[q].startswith(ind + "}")); lo = re.search(r"loc\((#loc\d+)\)$", righe[j])
            # dentro un generate circt da' al blocco la posizione del generate: vale quella della prima istruzione
            dentro = [loc[x][:2] for q in range(k, j) for x in re.findall(r"loc\((#loc\d+)\)$", righe[q]) if x in loc and (not lo or x != lo.group(1))]
            if not dentro: out.append(l); continue
            prec = [a for mm in coppie.get(corr) or [] for a in mw[mm]["alw"] if a <= min(dentro)]
            p = max(prec) if prec else (0, 0); i = visti[("a", p)] = visti.get(("a", p), -1) + 1; voti = set()
            for mm in coppie.get(corr) or []:
                a = mw[mm]["alw"].get(p, []); b = mc.get(mm, {"alw": {}})["alw"].get(p, [])
                if not a: raise Errore(f"blocco alla riga {min(dentro)[0]}: non trovato nell'albero di Verilator")
                if mw[mm]["parola"][p] != "always": voti.add(True); continue
                voti.add(a[i if len(a) > i else 0] in b if len(set(a)) == len(a) else len(b) > 0)
            if len(voti) > 1: raise Errore(f"always @(*) alla riga {p[0]}: tolto da Verilator solo in alcune copie dello stesso modulo di circt")
            if voti == {False}: salta = ind; n_alw += 1; continue
            out.append(l); continue
        m = RIGA.match(l)
        chiude = l.strip() == "}" or bool(re.match(r"\s*\} loc\(", l)); meta = bool(re.match(r"\s*\} \{$", l))
        if (chiude or meta) and pila and pila[-1]:
            # fine di un ramo: si mettono da parte le sue righe e i suoi nomi (nell'altro ramo i nomi si ripetono)
            c_, inizio, y_ = pila[-1]; righe_ = out[inizio:]; dentro = {}
            for l2 in righe_:
                for x in re.findall(r"^\s*(%[\w.$]+) = ", l2, re.M):
                    if x in defs: dentro[x] = (defs[x], x in sicure, rami.get(x), corpi.get(x))
            corpi[c_].append(([x for x in righe_ if "moore.yield " + str(y_) not in x or not re.match(r"\s*moore\.yield", x)], dentro, y_)); pila[-1] = (c_, len(out) + 1, None)
        if chiude:
            if pila: pila.pop()
        elif l.rstrip().endswith("{") and not meta: pila.append((m.group(1), len(out) + 1, None) if m and m.group(2) == "moore.conditional" else None)
        q = re.match(r"\s*moore\.yield (%[\w.$]+) : ", l)
        if q and pila and pila[-1]:
            rami[pila[-1][0]].append(Conti("", "", [], defs, rami, tw, curate, (0, 0), sicure).speciali(q.group(1)))   # adesso: i nomi dentro i rami si ripetono
            pila[-1] = pila[-1][:2] + (q.group(1),)
        if m and m.group(1):   # nome nuovo: processi e rami diversi usano gli stessi nomi
            for t_ in (guardie, rami, corpi): t_.pop(m.group(1), None)
            sicure.discard(m.group(1))
            if m.group(2) == "moore.conditional": rami[m.group(1)] = []; corpi[m.group(1)] = []
        usa = [x for x in dict.fromkeys(re.findall(r"%[\w.$]+", l)) if x in guardie] if guardie else []
        if usa:
            o = m.group(2) if m else ""; L_ = f" loc({m.group(4)})" if m and m.group(4) else ""; g_ = guardie[usa[0]]
            if len(usa) > 1: raise Errore(f"scrittura con indice variabile non capita: {l.strip()[:120]}")
            if m and m.group(1) and o in ("moore.extract_ref", "moore.struct_extract_ref", "moore.dyn_extract_ref") and re.match(re.escape(usa[0]) + r"\b", m.group(3)):
                if o != "moore.dyn_extract_ref": guardie[m.group(1)] = g_
            elif o in ("moore.blocking_assign", "moore.nonblocking_assign", "moore.delayed_nonblocking_assign") and m.group(3).startswith(usa[0] + ","):
                n_sal += 1; c = None
                for g in g_:   # oltre la fine Verilator non scrive niente
                    d = tipo_ris(*defs[g][:2])[0]; b = f"%sal{n_sal}_{g_.index(g)}"
                    if d == "l": out.append(f"{b}i = moore.logic_to_int {g} : l1{L_}")
                    out.append(f"{b} = moore.to_builtin_int {b + 'i' if d == 'l' else g} : i1{L_}")
                    e = f"^sal{n_sal}_{g_.index(g)}"; out.append(f"cf.cond_br {b}, {e}, ^sal{n_sal}_fine{L_}"); out.append(f"{e}:")
                out.append(l); out.append(f"cf.br ^sal{n_sal}_fine{L_}"); out.append(f"^sal{n_sal}_fine:"); continue
            elif o == "moore.read" and m.group(1):
                te = re.sub(r"^ref<(.*)>$", r"\1", m.group(3).rsplit(" : ", 1)[1])
                if len(g_) != 1 or not re.fullmatch(r"[li]\d+", te): raise Errore(f"lettura con indice variabile non capita: {l.strip()[:120]}")
                a, d = m.group(1), tipo_ris(*defs[g_[0]][:2])[0]; defs[a] = (o, m.group(3), m.group(4))
                out.append(f"{a}_z = moore.constant 0 : {te}{L_}"); out.append(f"{a} = moore.conditional {g_[0]} : {d}1 -> {te} {{\n {a}_r = {o} {m.group(3)}{L_}\n moore.yield {a}_r : {te}{L_}\n}} {{\n moore.yield {a}_z : {te}{L_}\n}}{L_}"); continue
            else: raise Errore(f"scrittura con indice variabile non capita: {l.strip()[:120]}")
        if not m or not m.group(1): out.append(l); continue
        r, op, resto, lo = m.groups(); defs[r] = (op, resto, lo)
        if op in ("moore.sext", "moore.zext"):
            p = loc.get(lo, (0, 0))[:2]; wf = re.search(r" : [li](\d+) -> ", resto)
            voti = {t for g in nodi({mm: z["est"] for mm, z in mw.items()}, p) for t, figlio in g if wf and tw(figlio)[0] == int(wf.group(1))}
            if not voti and wf and op == "moore.sext" and lo in loc:
                # allargamento con il numero di bit scritto, 6'(x): circt lo mette all'inizio, Verilator su x
                da, a = loc[lo][:2], loc[lo][2:4]; ms = coppie.get(corr) if corr else None
                voti = {t for mm in (ms or mw) if mm in mw for q, g in mw[mm]["est"].items() if da < q < a for t, figlio in g if tw(figlio)[0] == int(wf.group(1))}
            if voti == {"EXTEND"} or voti == {"EXTENDS"}:
                giusto = "moore.zext" if voti == {"EXTEND"} else "moore.sext"; curate.add(p); sicure.add(r)
                if giusto != op: l = l.replace(op, giusto, 1); n_est += 1; defs[r] = (giusto, resto, lo)
            out.append(l); continue
        if op not in ("moore.dyn_extract", "moore.dyn_extract_ref"): out.append(l); continue
        q = re.match(r"(%\S+) from (%\S+) : (.*), ([li])(\d+) -> (.*)$", resto); v, idx, tv, dom, wi, es = q.groups(); wi = int(wi)
        L = loc.get(lo); 
        if not L: raise Errore("indice variabile senza posizione")
        # la catena di conti che circt ha aggiunto: stessa posizione della lettura
        cat, x = [], idx
        while x in defs:
            o, rs, lx = defs[x]
            if lx != lo: break
            if o in ("moore.zext", "moore.sext", "moore.trunc"): cat.append((o, None, None)); x = rs.split(" ")[0]; continue
            if o in ("moore.add", "moore.sub", "moore.neg"):
                a = re.match(r"(%\S+?)(?:, (%\S+))? : ", rs); A, B = a.group(1), a.group(2)
                def cost(y): return y in defs and defs[y][0] == "moore.constant" and int(re.match(r"-?\d+", defs[y][1]).group(0))
                if B is None: cat.append(("neg", None, None)); x = A; continue
                if B in defs and defs[B][0] == "moore.constant" and defs[B][2] == lo: cat.append((o, "dx", cost(B))); x = A; continue
                if A in defs and defs[A][0] == "moore.constant" and defs[A][2] == lo: cat.append((o, "sx", cost(A))); x = B; continue
            break
        # posizione della parentesi: dopo la fine del valore da cui si legge
        fine = None
        if v in defs and defs[v][2] in loc: fine = loc[defs[v][2]][2:4]
        cand = []
        riga, col = (fine if fine else L[:2])
        def salta_spazi(ri, co):
            while ri <= len(testo):
                s = testo[ri - 1]
                while co <= len(s) and s[co - 1] in " \t": co += 1
                if co <= len(s): return ri, co
                ri, co = ri + 1, 1
            return ri, co
        P = salta_spazi(riga, col) if fine else None
        if not P or testo[P[0] - 1][P[1] - 1:P[1]] != "[":
            # variabile letta senza riga propria (scritture): la prima parentesi dopo il nome
            t0 = re.match(r"(?:\\\S+\s|[\w$.]+)", testo[L[0] - 1][L[1] - 1:]); P = salta_spazi(L[0], L[1] + (t0.end() if t0 else 0))
        gr = nodi({mm: z["sel"] for mm, z in mw.items()}, P); i = visti[("s", P)] = visti.get(("s", P), -1) + 1
        if not gr: raise Errore(f"indice alla riga {P[0]} colonna {P[1]}: non trovato nell'albero di Verilator")
        # tutte le copie (di modulo o di generate) devono chiedere lo stesso conto
        forme = {}
        for g in gr:
            tutte = {forma(n, tw): n for n in g}
            if len(tutte) > 1 and i < len(g): tutte = {forma(g[i], tw): g[i]}
            forme.update(tutte)
        if len(forme) != 1: raise Errore(f"indice alla riga {P[0]} colonna {P[1]}: {len(forme)} risposte nell'albero di Verilator")
        n = next(iter(forme.values())); sub = (n.get("lsbp") or n.get("bitp"))[0]; kk = tw(sub)[0]
        L_ = f" loc({lo})"; n_idx += 1; base = f"%tab{n_idx}"; C = Conti(base, L_, out, defs, rami, tw, curate, P, sicure, corpi, loc, testo); scrive = op.endswith("_ref")
        ix = C.rifai(sub, x, kk); ix = C.taglia(ix, kk) if C.tipo(ix)[1] > kk else ix
        if C.tipo(ix)[1] != kk: C.no(f"servono {kk} bit, trovati {C.tipo(ix)[1]}")
        C.ricontrolla(sub, ix); dx = C.tipo(ix)[0]; tvn = re.sub(r"^ref<(.*)>$", r"\1", tv); esn = re.sub(r"^ref<(.*)>$", r"\1", es); ok = None
        if n["type"] == "ARRAYSEL":
            m = re.match(r"uarray<(\d+) x ", tvn); da = tw.nudo(n["fromp"][0]); q = re.fullmatch(r"\[(-?\d+):(-?\d+)\]", da.get("declRange", ""))
            if not m or not q or abs(int(q.group(1)) - int(q.group(2))) + 1 != int(m.group(1)): C.no(f"memoria letta diversa nei due alberi ({tvn}, {da.get('declRange')})")
            N = int(m.group(1)); asc = int(q.group(1)) < int(q.group(2)); base0 = tw.nudo(n).get("type") in ("BASICDTYPE", "ENUMDTYPE")
            if N < 1 << kk: ok = C.nuovo("moore.ule", f"{ix}, {C.cost(N - 1, kk, dx)} : {dx}{kk} -> {dx}1")
            if ok and not scrive and not base0:   # lettura di un elemento non semplice oltre la fine: Verilator legge l'elemento piu' basso
                z = C.cost(0, kk, dx); c = C.nuovo("moore.conditional", f"{ok} : {dx}1 -> {dx}{kk} {{\n moore.yield {ix} : {dx}{kk}{L_}\n}} {{\n moore.yield {z} : {dx}{kk}{L_}\n}}"); defs[c] = ("moore.constant", f"0 : {dx}{kk}", None); ix = c; ok = None
            if asc: ix = C.nuovo("moore.sub", f"{C.cost(N - 1, kk, dx)}, {ix} : {dx}{kk}")
        else:
            W, wr = bit_tipo(tvn), bit_tipo(esn)
            if not W or wr != n.get("widthConst"): C.no(f"pezzo letto diverso nei due alberi ({tvn}, {esn}, {n.get('widthConst')})")
            elem = False
            if W < 1 << kk: ok = C.nuovo("moore.ule", f"{ix}, {C.cost(W - 1, kk, dx)} : {dx}{kk} -> {dx}1")
            m = re.match(r"array<(\d+) x ", tvn)
            if m:   # vettore impaccato di elementi: posizione del bit -> numero dell'elemento
                try: ix, kk, dx = elemento(C, n, sub, x, ix, kk, dx, W, wr, int(m.group(1)), tw); elem = True
                except Errore:
                    if scrive: raise
        uno = n["type"] == "ARRAYSEL" and N == 1 or n["type"] != "ARRAYSEL" and re.fullmatch(r"[li]1", tvn)
        def prendi(v, tv, te):   # con un elemento solo l'indice variabile non serve (il convertitore non regge indici di 0 bit)
            if uno: return "moore.extract" + ("_ref" if scrive else ""), f"{v} from 0 : {tv} -> {te}"
            return op, f"{v} from {ix} : {tv}, {dx}{kk} -> {te}"
        if scrive:
            n_scr += 1; scritte.add(P); g_ = guardie.get(v, []) + ([ok] if ok else [])
            if g_: guardie[r] = g_
            out.append(f"{r} = {' '.join(prendi(v, tv, es))}{L_}"); continue
        if n["type"] != "ARRAYSEL" and not elem and not re.fullmatch(r"[li]\d+", tvn): d0 = "i" if re.search(r"\bi\d", tvn) and not re.search(r"\bl\d", tvn) else "l"; v = C.nuovo("moore.packed_to_sbv", f"{v} : {tvn}"); tv = f"{d0}{W}"; te = f"{d0}{wr}"
        else: te = es
        if ok:
            n_mem += 1; a = C.nuovo(*prendi(v, tv, te))
            if re.fullmatch(r"[li]\d+", te): z = C.cost(0, int(te[1:]), te[0])
            else: z = C.nuovo("moore.sbv_to_packed", f"{C.cost(0, wr, 'i' if re.search(r'[ <]i[0-9]', te) and not re.search(r'[ <]l[0-9]', te) else 'l')} : {te}")
            fin = f"moore.conditional {ok} : {dx}1 -> {te} {{\n moore.yield {a} : {te}{L_}\n}} {{\n moore.yield {z} : {te}{L_}\n}}{L_}"
        else: fin = f"{' '.join(prendi(v, tv, te))}{L_}"
        if te == es: out.append(f"{r} = {fin}")
        else: out.append(f"{base}_f = {fin}"); out.append(f"{r} = moore.sbv_to_packed {base}_f : {es}{L_}")
    info["indici"], info["alwnever"], info["estensioni"], info["curate"] = n_idx, n_alw, n_est, curate; info["memorie"], info["scritture"], info["pos_scritture"] = n_mem, n_scr, scritte
    return "\n".join(out)
