"""Provvisorio: tabella letta dall'albero di Verilator sul testo unico, applicata al formato moore (--import-only).
1. indici variabili di vettori e memorie: la catena di conti che circt fa sull'indice si rifa alla larghezza e con il segno di Verilator;
2. blocchi always @(*) che Verilator ha tolto (nessuna variabile letta): si tolgono, copia per copia del modulo."""
import glob, json, os, random, re, shutil, subprocess, sys, tempfile
from collections import Counter
from radice import Errore, esegui, S, CB
import case_items
import constant_x
import divisions
import elaboration
import four_state
import initial_values
import real_values

LOC = re.compile(r'^(#loc\d+) = loc\("(?:[^"\\]|\\.)*":(\d+):(\d+)(?: to (?:(\d+))?:(\d+))?\)$')
RIGA = re.compile(r'^\s*(?:(%\S+)(?::\d+)? = )?([\w.]+)\s?(.*?)(?: loc\((#loc\d+)\))?$')


def alberi(T, top):
    d = tempfile.mkdtemp(prefix="tab_")
    try:
        esegui([S + "/inst/bin/verilator", "--json-only", "--dump-tree-json", "--dumpi-tree-json", "3", "-Wno-fatal", "-Wno-lint", "-Wno-style",
                "--no-timing", "--quiet", "--top-module", top, "--prefix", "Vt", "-Mdir", d, T])   # fixed prefix: a top called data_width must not look like the tree of the width step
        def prendi(nome, dopo=0):
            f = sorted(x for x in glob.glob(d + f"/Vt_[0-9][0-9][0-9]_{nome}.tree.json") if int(os.path.basename(x)[3:6]) > dopo)
            if not f: raise Errore("albero di Verilator: manca il passo " + nome)
            return json.load(open(f[0])), int(os.path.basename(f[0])[3:6])
        w, n = prendi("width")
        # il primo albero stampato dopo quello delle larghezze (Verilator stampa un passo solo se ha cambiato qualcosa)
        dopo = sorted((int(m.group(1)), x) for x in glob.glob(d + "/*.tree.json") for m in [re.search(r"/Vt_(\d{3})_\w+\.tree\.json$", x)] if m and int(m.group(1)) > n)
        finale = [d + "/Vt.tree.json"]
        return w, json.load(open(dopo[0][1] if dopo else finale[0])), prendi("linkjump")[0]
    finally: shutil.rmtree(d, ignore_errors=True)


def pos(n):
    m = re.match(r"\w+,(\d+):(\d+)", n.get("loc", "")); return (int(m.group(1)), int(m.group(2))) if m else (0, 0)


X_SOURCE = re.compile(r"'\s*(?:[sS]?[bodhBODH]\s*[\da-fA-F_]*)?[xXzZ?]|[/%]|(?<![$.\w])[A-Za-z_]\w*\s*\(")   # x or z digits, a division, a function; the other x constants (the start of $onehot, of an enum) circt makes by itself
STREAM = re.compile(r"(\{\s*)(?:<<|>>)")
GATE = re.compile(r"\b(?:bufif[01]|notif[01]|r?[npc]mos)\b[^;]*$")   # tri-state gates: circt writes their x and z by itself
LITERAL = re.compile(r"[A-Za-z_][\w$]*(?:(?:::|\.)[A-Za-z_][\w$]*)*|(?:\d[\d_]*\s*)?'\s*[sS]?[bodhBODH]\s*[\w?]+|'[01xzXZ]|\d[\d_]*")
# operations on integers that Verilator folds when every operand is a constant
FOLDS = {"moore." + x for x in "not neg and or xor reduce_or reduce_and reduce_xor bool_cast add sub mul divu divs modu mods powu pows shl shr ashr eq ne case_eq case_ne wildcard_eq "
         "wildcard_ne ult ule ugt uge slt sle sgt sge concat replicate extract trunc int_to_logic logic_to_int".split()}


def const_bits(n, w):
    """bits of a Verilator CONST node of w bits: 5'h19, 8'bx1 (zeros in front are left out), '1; None if it is not a plain integer"""
    m = re.fullmatch(r"(?:(\d+)|\?(\d+)\?)?'?(s?)(?:h([0-9a-fA-F]+)|b([01xz]+)|([01xz]))", n.get("name", ""))
    if not m or not w: return None
    if m.group(4): return four_state.bits(int(m.group(4), 16), w)
    b = (m.group(5) or m.group(6)).upper(); return "0" * (w - len(b)) + b if len(b) <= w else None


def divisions_left(T, top):
    """{place: what Verilator has made of the divisions written there}, with the options of the reference model: "kept", "one" (x / x became 1, V3Const.cpp:4512),
    "zero" (a table took their place: V3Table computes every value, and 0 / 0 is 0 there), "mixed". Every tree that Verilator writes is read,
    to see at which step they go"""
    d = tempfile.mkdtemp(prefix="div_"); seen = {}
    try:
        esegui([S + "/inst/bin/verilator", "--cc", "--dumpi-tree-json", "9", "-Wno-fatal", "-Wno-lint", "-Wno-style", "--no-timing", "--quiet", "--no-assert", "--public-flat-rw",
                "--x-initial", "0", "--x-assign", "0", "--top-module", top, "--prefix", "Vt", "-Mdir", d, T])
        files = sorted(glob.glob(d + "/Vt_*.tree.json"))
        for k, f in enumerate(files):
            text = open(f).read(); now = Counter((int(a), int(b)) for a, b in re.findall(r'"type":"DIVS?",(?:"name":"[^"]*",)?"addr":"[^"]*","loc":"\w+,(\d+):(\d+)', text))
            if not k and sum(now.values()) != text.count('"type":"DIV"') + text.count('"type":"DIVS"'): raise Errore("division: a line of Verilator's tree that is not understood")
            for p in now.keys() | seen.keys(): seen.setdefault(p, []).append((now[p], "table" if f.endswith("_table.tree.json") else "other"))
    finally: shutil.rmtree(d, ignore_errors=True)
    out = {}
    for p, steps in seen.items():
        gone = {what for (n, _), (m, what) in zip(steps, steps[1:]) if m < n}
        out[p] = "mixed" if steps[-1][0] and gone or len(gone) > 1 else "kept" if not gone else "zero" if gone == {"table"} else "one"
    return out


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
    for x in list(ad.values()):   # un parametro usato per nome: vale il suo numero
        if x.get("type") == "VARREF":
            v = ad.get(x.get("varp"), {}); q = (v.get("valuep") or [{}])[0]
            if v.get("isParam") or v.get("varType") in ("GPARAM", "LPARAM"):
                if q.get("type") == "CONST": x["type"] = "CONST"; x["name"] = q["name"]; x["dtypep"] = q["dtypep"]
    mod = {}
    for m in albero["modulesp"]:
        r = {"sel": {}, "alw": {}, "ist": {}, "parola": {}, "est": {}, "pot": {}, "div": {}, "con": {}, "left": {}, "rtoi": {}, "orig": m.get("origName")}
        def v(n, p):
            if isinstance(n, list):
                for x in n: v(x, p)
                return
            if not isinstance(n, dict): return
            t = n.get("type")
            if t in ("BEGIN", "GENBLOCK") and n.get("name"): p = p + "/" + n["name"]
            if t == "SEL" and n.get("declRange") or t == "ARRAYSEL": r["sel"].setdefault(pos(n), []).append(n)
            if t == "ALWAYS" and n.get("keyword") != "cont_assign": r["alw"].setdefault(pos(n), []).append(p); r["parola"][pos(n)] = n.get("keyword")
            t = t or ""
            if t in ("EXTEND", "EXTENDS"): r["est"].setdefault(pos(n), []).append((t, n["lhsp"][0], n))
            if t == "RTOIS": r["rtoi"].setdefault(pos(n), []).append(n["lhsp"][0])
            if t == "CONST": r["con"].setdefault(pos(n), []).append(n)
            if t == "SHIFTL":   # Verilator moves a stream to the left of a wider destination, but not in the port of an instance or the argument of a function
                x = n["lhsp"][0]; x = x["lhsp"][0] if x.get("type") == "EXTEND" else x
                if x.get("type") in ("STREAML", "STREAMR") and pos(x) == pos(n): r["left"].setdefault(pos(n), []).append(n)
            if t in ("DIV", "DIVS"): r["div"].setdefault(pos(n), []).append(n)
            if t.startswith("POW"): r["pot"].setdefault(pos(n), []).append(n["rhsp"][0])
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
FOGLIE = {"moore.read", "moore.extract", "moore.dyn_extract", "moore.concat", "moore.replicate", "moore.constant", "moore.packed_to_sbv", "func.call", "moore.argument"}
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


def campo(n, tw):
    """valore minimo e massimo che un conto di Verilator puo' avere (senza segno)"""
    t = n.get("type"); w = tw(n)[0]; M = (1 << w) - 1; f = lambda k: campo(n[k][0], tw)
    if t == "CONST": return (costante(n) & M,) * 2
    if t == "EXTEND": return f("lhsp")
    if t == "COND": a, b = f("thenp"), f("elsep"); return min(a[0], b[0]), max(a[1], b[1])
    if t == "SEL" and not n.get("declRange") and costante((n.get("lsbp") or n.get("bitp"))[0]) == 0: a = f("fromp"); return a if a[1] <= M else (0, M)
    if t in ("ADD", "SUB", "MUL", "AND", "MODDIV", "DIV"):
        a, b = f("lhsp"), f("rhsp")
        if t == "ADD" and a[1] + b[1] <= M: return a[0] + b[0], a[1] + b[1]
        if t == "SUB" and a[0] >= b[1]: return a[0] - b[1], a[1] - b[0]
        if t == "MUL" and a[1] * b[1] <= M: return a[0] * b[0], a[1] * b[1]
        if t == "AND": return 0, min(a[1], b[1])
        if t == "MODDIV" and b[0] == b[1] > 0: return (0, min(a[1], b[1] - 1)) if a[1] >= b[1] else a
        if t == "DIV" and b[0] == b[1] > 0: return a[0] // b[0], a[1] // b[0]
    return 0, M


def vero(n):
    """primo nodo sotto le estensioni e i tagli messi da Verilator"""
    while n.get("type") in ("EXTEND", "EXTENDS") or n.get("type") == "SEL" and not n.get("declRange"): n = (n.get("lhsp") or n.get("fromp"))[0]
    return n


NEUTRI = {"moore.shl": 0, "moore.shr": 0, "moore.ashr": 0, "moore.or": 0, "moore.xor": 0, "moore.add": 0, "moore.sub": 0, "moore.mul": 1, "moore.divu": 1, "moore.divs": 1}
NOME = r"(?:\\\S+\s|[\w$.]+)"  # un nome semplice, con punti o con escape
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
        if s.tw(n)[0] == 1 and (t in OPS or t == "COND"): return s.conta_n(n, it) if it else s.foglie_n(n, f)   # conto da un bit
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
        else: f.append((tipo_ris(o, rs)[1], ("argument", rs.split(" : ")[0]) if o == "moore.argument" else lo))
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
            if isinstance(lo, tuple):
                if {x.get("name") for x in nodi_sotto(a) if x.get("type") == "VARREF"} != {lo[1]}: s.no(f"index rebuilt with the wrong argument, {lo[1]}")
                continue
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
            if o in NEUTRI and s.kost(B) == NEUTRI[o] and s.kost(B) is not False and OPS.get(t) != o and GEMELLI.get(o) != OPS.get(t): y = A; continue   # conto senza effetto (x >> 0, x * 1) tolto da Verilator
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


BINARI = {"moore." + x for x in ("add sub mul divu divs modu mods and or xor shl shr ashr powu pows eq ne case_eq case_ne wildcard_eq wildcard_ne "
                                "ult ule ugt uge slt sle sgt sge").split()}
SEMPLICI = {"VARREF", "VARXREF", "CONST", "SEL", "ARRAYSEL", "STRUCTSEL", "CONCAT", "REPLICATE", "CASTWRAP", "FUNCREF", "REDAND", "REDOR", "REDXOR", "NEGATE", "NOT", "LOGNOT"}


class Posti:
    """dove Verilator mette il nodo di un'espressione di circt. circt da' a ogni valore tutto il pezzo di testo (inizio e fine);
    Verilator un punto solo: il segno dell'operazione, il '?' di una scelta, la '[' di un pezzo, se no l'inizio."""
    def __init__(s, testo, loc): s.testo, s.loc = testo, loc
    def dopo(s, ri, co):
        """primo carattere dopo il punto dato che non e' uno spazio o una parentesi che si chiude"""
        while ri <= len(s.testo):
            t = s.testo[ri - 1]
            while co <= len(t) and t[co - 1] in " \t)": co += 1
            if co <= len(t): return ri, co
            ri, co = ri + 1, 1
        return None
    def car(s, p): return s.testo[p[0] - 1][p[1] - 1:p[1]] if p and p[0] <= len(s.testo) else ""
    def word(s, p): m = re.match(r"\\\S+|\w+", s.testo[p[0] - 1][p[1] - 1:]) if p[0] else None; return m.group(0) if m else "?"
    def argument_end(s, ini, name):
        """where the name of an argument ends when it is the first operand of the operation that starts at ini"""
        ri, co = ini
        while ri <= len(s.testo):
            t = s.testo[ri - 1]
            while co <= len(t) and t[co - 1] in " \t(": co += 1
            if co <= len(t): return (ri, co + len(name)) if s.word((ri, co)) == name else None
            ri, co = ri + 1, 1
        return None
    def fine(s, q): return s.loc[q[2]][2:4] if q and q[2] in s.loc else None
    def aperta(s, ri, co):
        """la '[' che si chiude con la ']' a (ri, co)"""
        liv = 0
        while ri >= 1:
            t = s.testo[ri - 1]
            while co >= 1:
                liv += (t[co - 1] == "]") - (t[co - 1] == "[")
                if not liv: return ri, co
                co -= 1
            ri -= 1; co = len(s.testo[ri - 1]) if ri else 0
        return None
    def tutti(s, y, defs):
        """i punti possibili per y: di una conversione scritta, 3'(x), Verilator puo' tenere solo il valore dentro"""
        q = s.di(y, defs); conv = y in defs and defs[y][0] in ("moore.zext", "moore.sext", "moore.trunc"); r = [q and (q[0], None if conv else q[1])]
        while y in defs and defs[y][0] in ("moore.zext", "moore.sext", "moore.trunc") + tuple(PASSANTI):
            a = re.match(r"%[\w.$]+", defs[y][1]).group(0)
            if a not in defs: break
            if defs[a][2] != defs[y][2]: q = s.di(a, defs); r.append(q and (q[0], None))
            y = a
        return [q for q in r if q]
    def di(s, y, defs):
        """(punto, True se e' un'operazione fra due valori), o None"""
        if y not in defs or defs[y][2] not in s.loc: return None
        o, rs, lo = defs[y]; l = s.loc[lo]; ini, fin = l[:2], l[2:4]
        a = (re.findall(r"%[\w.$]+", rs.split(" : ")[0]) or [None])[0]; q = defs.get(a)
        if q and q[2] == lo and (o in PASSANTI or o in ("moore.zext", "moore.sext", "moore.trunc", "moore.bool_cast") or o == "moore.not" and q[0] in BINARI): return s.di(a, defs)
        if o in BINARI or o == "moore.conditional":
            f = s.argument_end(ini, q[1].split(" : ")[0]) if q and q[0] == "moore.argument" else s.fine(q)
            if not f or not ini <= f <= fin: return None
            p = s.dopo(*f)
            if not p or p >= fin or s.car(p) not in ("?" if o == "moore.conditional" else "+-*/%&|^~<>=!") or not s.car(p): return None
            return p, True
        if o == "moore.replicate":   # {3{x}}: la seconda graffa
            m = re.match(r"\{[^{}]*(?=\{)", s.testo[ini[0] - 1][ini[1] - 1:]); return ((ini[0], ini[1] + m.end()) if m else ini), False
        if fin[1] > 1:
            t = s.testo[fin[0] - 1][:fin[1] - 1]
            if t.endswith("]"):
                p = s.aperta(fin[0], fin[1] - 1)
                if p and p > ini: return p, False
            m = re.search(r"\.\s*(\w+)$", t)
            if m and (fin[0], m.start(1) + 1) > ini and o in ("moore.struct_extract", "moore.read"): return (fin[0], m.start(1) + 1), False
        return s.inizio(ini), False
    def inizio(s, ini):
        """una conversione, 6'(x) o byte'(x), per Verilator sta all'apostrofo; signed'(x) e unsigned'(x) all'inizio"""
        m = re.match(r"(?!(?:un)?signed\b)[\w$:]+\s*(?='\s*\()", s.testo[ini[0] - 1][ini[1] - 1:]); return (ini[0], ini[1] + m.end()) if m else ini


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


def stessa(w0, v, v1, w1):
    """v su w0 bit allargato a w1 bit, con zeri o con il segno, da' v1? (i1 si stampa 1, gli altri tipi con il segno)"""
    z = v % (1 << w0); return v1 % (1 << w1) in (z, (z - (1 << w0) if z >> (w0 - 1) else z) % (1 << w1))


def controlla_dubbie(testo, dubbie, viste, mw, tw):
    """estensioni di circt per cui non si e' trovato il nodo di Verilator. Non contano se il loro valore non arriva a niente (indici
    rifatti) o se sono con zeri e Verilator non ne ha una con il segno li' dentro; se no ci si ferma"""
    righe = testo.split("\n"); segni = {}
    for i, l in enumerate(righe):
        m = re.search(r" // dubbia (\d+)$", l)
        if m: segni[i] = int(m.group(1)); righe[i] = l[:m.start()]
    prof, d = [], 0
    for l in righe:
        q = re.sub(r'"(?:[^"\\]|\\.)*"', "", l); q = re.sub(r"struct<\{.*?\}>", "", q); m = re.match(r"\s*\}", q); prof.append(d - (1 if m else 0)); d += q.count("{") - q.count("}")
    def vivo(i, visti, diretta=False):
        """il risultato della riga i arriva a qualcosa che ha un effetto? (diretta: un esponente allargato da solo, con il suo segno, va bene cosi')"""
        if i in visti: return False
        visti.add(i); nome = re.match(r"\s*(%[\w.$]+) = ", righe[i]).group(1); usa = re.compile(re.escape(nome) + r"(?![\w.$])")
        k = i + 1
        if righe[i].rstrip().endswith("{"):   # valore di una scelta: si usa dopo la fine dei rami
            while prof[k] > prof[i] or re.match(r"\s*\} \{", righe[k]): k += 1
            k += 1
        while k < len(righe) and prof[k] >= prof[i]:
            l = righe[k]
            if usa.search(l) and not (k > i and diretta and re.match(r"\s*%\S+ = moore\.pow[us] (%[\w.$]+), " + re.escape(nome) + r" : ", l) and not re.search(re.escape(nome) + ",", l)):
                m = re.match(r"\s*%[\w.$]+ = (moore\.[\w.]+)", l)
                if m and re.match(r"moore\.(?:add|sub|mul|div|mod|and|or|xor|not|neg|shl|shr|ashr|[su][lg][te]|eq|ne|case_|wildcard_|zext|sext|trunc|bool_cast|logic_to_int|int_to_logic|reduce_|conditional|extract\b|dyn_extract\b|concat|replicate)", m.group(1)):
                    if vivo(k, visti): return True
                elif re.match(r"\s*moore\.yield ", l):
                    j = k
                    while not (prof[j] < prof[k] and re.match(r"\s*%[\w.$]+ = moore\.conditional ", righe[j])):
                        j -= 1
                        if j < 0: return True
                    if vivo(j, visti): return True
                else: return True
            k += 1
        return False
    for i, k in segni.items():
        op, L, wf, ms = dubbie[k]
        if op == "moore.zext" and L and not any(t == "EXTENDS" and L[:2] <= p <= L[2:4] and tw(f)[0] == wf and id(x) not in viste for mm in (ms or mw) if mm in mw for p, g in mw[mm]["est"].items() for t, f, x in g): continue
        if vivo(i, set(), True): raise Errore(f"estensione da {wf} bit {'con zeri' if op == 'moore.zext' else 'con il segno'} alla riga {L[0] if L else '?'} colonna {L[1] if L else '?'}: non trovata nell'albero di Verilator")
    return "\n".join(righe)


def without_unused_functions(lines):
    """functions that only computed parameters: circt-verilog keeps them in the text, but nobody calls them any more"""
    while True:
        calls = Counter(x for l in lines for x in re.findall(r'@(?:"[^"]*"|[\w$.]+)', l)); out, end = [], None
        for l in lines:
            if end is not None:
                if l.startswith(end): end = None
                continue
            m = re.match(r'(\s*)func\.func private (@(?:"[^"]*"|[\w$.]+))\(.*\{$', l)
            if m and calls[m.group(2)] == 1: end = m.group(1) + "}"; continue
            out.append(l)
        if len(out) == len(lines): return out
        lines = out


def stream_targets(tw):
    """{<<3{t}} = d: circt-verilog cuts t in slices, Verilator and the standard cut d; the same bits only when the slices are whole. {>>{t}} = d with a wider d: Verilator takes the left part"""
    for n in list(tw.ad.values()):
        if not (n.get("type") or "").startswith("ASSIGN") or not n.get("lhsp"): continue
        s = n["lhsp"][0]
        if s.get("type") not in ("STREAML", "STREAMR"): continue
        to, value = tw(s["lhsp"][0])[0], tw(n["rhsp"][0])[0]; size = const_bits(s["rhsp"][0], 32) if s["rhsp"][0].get("type") == "CONST" else None
        if to is None or value is None or not size or set(size) - {"0", "1"} or (to % int(size, 2) if s["type"] == "STREAML" else value > to):
            raise Errore(f"stream on the left side at line {pos(s)[0]}: slices that do not fill it, or a wider value")


def applica(mlir, T, top, info):
    """il testo di circt-verilog --import-only con indici, estensioni, potenze e blocchi tolti come li fa Verilator"""
    prima = sys.getrecursionlimit(); sys.setrecursionlimit(200000)   # alberi di Verilator molto profondi (else if in fila)
    try: return applica_(mlir, T, top, info)
    finally: sys.setrecursionlimit(prima)


def applica_(mlir, T, top, info):
    testo = open(T).read().split("\n"); w, c, first = alberi(T, top); (mw, tw), (mc, _) = leggi(w), leggi(c)
    try: x_names = constant_x.check(first, w)
    except constant_x.Doubt as e: raise Errore(f"constant at line {e.args[0]}: {e.args[1]}; Verilator and circt-verilog give it different values") from None
    stream_targets(tw)
    loc = {}
    for l in mlir.split("\n"):
        m = LOC.match(l)
        if m: loc[m.group(1)] = (int(m.group(2)), int(m.group(3)), int(m.group(4) or m.group(2)), int(m.group(5) or m.group(3)))
    # (* nome = "testo" *) nel sorgente: circt li stampa e poi non li rilegge; non cambiano nessun valore
    at = r'sv\.attributes = \[(?:"(?:[^"\\]|\\.)*"|[^\]"])*\]'
    mlir = re.sub(r"(?<=\{)" + at + r", |, " + at + r"(?=[,}])| attributes \{" + at + r"\}| \{" + at + r"\}", "", mlir)
    righe = without_unused_functions(mlir.split("\n"))
    # circt stampa costanti che non stanno nel tipo ("2 : l1") quando porta un indice stretto alla base del vettore, e poi non le
    # rilegge. Quel conto e' alla posizione dell'accesso e si rifa' piu' sotto: qui la costante si riduce al tipo solo per rileggerla
    accessi = {m.group(1) for l in righe for m in [re.search(r" = moore\.dyn_extract.* loc\((#loc\d+)\)$", l)] if m}
    for i, l in enumerate(righe):
        m = re.match(r"(\s*%\S+ = moore\.constant )(-?\d+)( : [li](\d+) loc\((#loc\d+)\))$", l)
        if m and m.group(5) in accessi and not -(1 << int(m.group(4)) - 1) <= int(m.group(2)) < 1 << int(m.group(4)):
            v = int(m.group(2)) % (1 << int(m.group(4))); righe[i] = f"{m.group(1)}{v - (1 << int(m.group(4))) if v >> int(m.group(4)) - 1 else v}{m.group(3)}"
    bad = initial_values.check(righe, lambda l: loc.get(re.search(r"loc\((#loc\d+)\)", l).group(1), "?")[0] if "loc(#loc" in l else "?")
    if bad: raise Errore(f"initial value with z digits and ones at line {bad}: Verilator turns the register into a tri-state net")
    # copie di modulo: coppie (circt, Verilator) seguendo le istanze dal top
    cm, corr = {}, None
    for l in righe:
        m = re.match(r"\s*moore\.module (?:private )?@(\S+?)\(", l)
        if m: corr = m.group(1).strip('"'); cm[corr] = []
        elif re.match(r"\s*func\.func|\s*moore\.(?:class|coroutine)", l): corr = None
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
    try: elaboration.check(T, top, w, first, coppie, const_bits)
    except elaboration.Different as e: raise Errore(str(e)) from None
    out, corr, defs, visti = [], None, {}, {}
    posti, dubbie, viste, costanti, costanti_larghe, cval, cyield, reals, chosen = Posti(testo, loc), [], set(), {}, {}, {}, {}, {}, {}   # cval: value of every constant expression
    def estensione(punti, wf, wt):
        """che cosa fa Verilator (EXTEND o EXTENDS) al primo punto dove allarga un valore di wf bit, in tutte le copie del modulo"""
        ms = coppie.get(corr) if corr else None
        for q_, due in punti:
            per = [[(t, f, x) for t, f, x in mw[mm]["est"].get(q_, []) if tw(f)[0] in (wf, None) and (due is None or f.get("type") == "NOT" or due != (f.get("type") in SEMPLICI))] for mm in (ms or mw) if mm in mw and (ms or mw[mm]["est"].get(q_))]
            per = [[z for z in g if tw(z[2])[0] == wt] or g for g in per]
            if per and all(per): viste.update(id(x) for g in per for _, _, x in g); return {t for g in per for t, _, _ in g}
        return set()
    def verilator_const(points, width):
        """value of the constant that Verilator has at one of these points with this width, the same in every copy of the module; or None"""
        ms = coppie.get(corr) if corr else None
        for q_ in points:
            found = set()
            for mm in ms or mw:
                if mm not in mw: continue
                here = set()
                for t, f, x in mw[mm]["est"].get(q_, []):
                    if tw(x)[0] == width and f.get("type") == "CONST":
                        b = const_bits(f, tw(f)[0]); here.add(b and ((b[0] if t == "EXTENDS" else "0") * (width - len(b)) + b, len(b))); viste.add(id(x))
                for n in mw[mm]["con"].get(q_, []):
                    if tw(n)[0] == width: b = const_bits(n, width); here.add(b and (b, width))
                if ms or here: found |= here or {None}
            if len(found) == 1 and None not in found: return found.pop()
        return None
    def number(n): b = const_bits(n, tw(n)[0]); return None if b is None or set(b) - {"0", "1"} else int(b, 2)
    signals, todo = set(), list(w["modulesp"])   # the variables of the modules, without those of functions and blocks
    while todo:
        x = todo.pop()
        if x.get("type") == "VAR": signals.add(x["addr"])
        elif x.get("type") in ("MODULE", "GENBLOCK", "IFACE", "PACKAGE"): todo.extend(y for q in x.values() if isinstance(q, list) for y in q if isinstance(y, dict))
    sampler = divisions.Sampler(lambda n: tw(n)[0], number)
    left = None; n_idx = n_alw = n_est = n_mem = n_scr = n_sal = n_pot = 0; scritte = set(); guardie, rami, corpi, pila = {}, {}, {}, []; sicure = set(); curate = set(); salta = None; k = 0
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
        m = re.match(r"\s*(?:moore\.module (?:private )?@(\S+?)\(|(func\.func|moore\.coroutine))", l)
        if m:
            corr = m.group(1).strip('"') if m.group(1) else None; defs, visti = {}, {}; costanti, costanti_larghe = {}, {}; cval.clear(); cyield.clear(); chosen.clear(); guardie, rami, corpi, pila = {}, {}, {}, []; sicure = set(); out.append(l)
            for a_, t_, r_, c_ in re.findall(r'(%\w+): (!moore\.\S+) loc\((?:"(?:[^"\\]|\\.)*":(\d+):(\d+)|#loc\d+)\)', l) if m.group(2) else ():   # the arguments of a function: used without a place of their own
                if r_: defs[a_] = ("moore.argument", f"{posti.word((int(r_), int(c_)))} : {t_.rstrip(',')}", None)
                else: lo = re.search(re.escape(a_) + r": \S+ loc\((#loc\d+)\)", l).group(1); defs[a_] = ("moore.argument", f"{posti.word(loc.get(lo, (0, 0))[:2])} : {t_.rstrip(',')}", None)
            continue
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
        if chosen:
            d_ = re.match(r"\s*(%[\w.$]+) = ", l)
            if d_: chosen.pop(d_.group(1), None)   # the same name, used again somewhere else
            l = re.sub(r"%[\w.$]+", lambda x: chosen.get(x.group(0), x.group(0)), l)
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
            if pila:
                c_ = pila.pop(); q = re.search(r"\} loc\((#loc\d+)\)$", l)
                if c_ and q and c_[0] in defs: defs[c_[0]] = defs[c_[0]][:2] + (q.group(1),)
                if c_ and c_[0] in cyield:
                    co, ys = cyield.pop(c_[0])   # constant condition, or the same constant on both sides
                    if len(ys) == 2 and co and co in "01" and ys[co == "0"]: cval[c_[0]] = ys[co == "0"]
                    elif len(ys) == 2 and ys[0] and ys[0] == ys[1]: cval[c_[0]] = ys[0]
                    v = cval.get(c_[0])
                    if v and four_state.has_x(v):   # (0 ? a : 4'bx): the x digits would be lost when circt-verilog turns the choice into gates; a constant keeps them
                        n = "%chosen_" + c_[0][1:]; d_ = re.search(r"-> ([li])\d+", defs[c_[0]][1]).group(1); chosen[c_[0]] = n; cval[n] = v; defs[n] = ("moore.constant", four_state.show(v, d_), None)
                        out.append(l); out.append(f"{n} = moore.constant {defs[n][1]}" + (f" loc({q.group(1)})" if q else "")); continue
        elif l.rstrip().endswith("{") and not meta: pila.append((m.group(1), len(out) + 1, None) if m and m.group(2) == "moore.conditional" else None)
        q = re.match(r"\s*moore\.yield (%[\w.$]+) : ", l)
        if q and pila and pila[-1]:
            rami[pila[-1][0]].append(Conti("", "", [], defs, rami, tw, curate, (0, 0), sicure).speciali(q.group(1)))   # adesso: i nomi dentro i rami si ripetono
            pila[-1] = pila[-1][:2] + (q.group(1),); cyield.setdefault(pila[-1][0], (None, []))[1].append(cval.get(q.group(1)))
        if m and m.group(1):   # nome nuovo: processi e rami diversi usano gli stessi nomi
            for t_ in (guardie, rami, corpi): t_.pop(m.group(1), None)
            sicure.discard(m.group(1))
            if m.group(2) == "moore.conditional":
                rami[m.group(1)] = []; corpi[m.group(1)] = []; cyield[m.group(1)] = (cval.get(re.match(r"%[\w.$]+", m.group(3)).group(0)), [])
        usa = [x for x in dict.fromkeys(re.findall(r"%[\w.$]+", l)) if x in guardie] if guardie else []
        if usa:
            o = m.group(2) if m else ""; L_ = f" loc({m.group(4)})" if m and m.group(4) else ""; g_ = guardie[usa[0]]
            if len(usa) > 1: raise Errore(f"scrittura con indice variabile non capita: {l.strip()[:120]}")
            if m and m.group(1) and o in ("moore.extract_ref", "moore.struct_extract_ref", "moore.dyn_extract_ref") and re.match(re.escape(usa[0]) + r"\b", m.group(3)):
                if o != "moore.dyn_extract_ref": guardie[m.group(1)] = g_
            elif o in ("moore.blocking_assign", "moore.nonblocking_assign", "moore.delayed_nonblocking_assign") and m.group(3).startswith(usa[0] + ","):
                if "mai" in g_: continue
                n_sal += 1
                for g in g_:   # oltre la fine Verilator non scrive niente
                    d = tipo_ris(*defs[g][:2])[0]; b = f"%sal{n_sal}_{g_.index(g)}"
                    if d == "l": out.append(f"{b}i = moore.logic_to_int {g} : l1{L_}")
                    out.append(f"{b} = moore.to_builtin_int {b + 'i' if d == 'l' else g} : i1{L_}")
                    e = f"^sal{n_sal}_{g_.index(g)}"; out.append(f"cf.cond_br {b}, {e}, ^sal{n_sal}_fine{L_}"); out.append(f"{e}:")
                out.append(l); out.append(f"cf.br ^sal{n_sal}_fine{L_}"); out.append(f"^sal{n_sal}_fine:"); continue
            elif o == "moore.read" and m.group(1):
                te = re.sub(r"^ref<(.*)>$", r"\1", m.group(3).rsplit(" : ", 1)[1])
                if len(g_) != 1 or not re.fullmatch(r"[li]\d+", te): raise Errore(f"lettura con indice variabile non capita: {l.strip()[:120]}")
                if g_[0] == "mai": out.append(f"{m.group(1)} = moore.constant 0 : {te}{L_}"); defs[m.group(1)] = ("moore.constant", f"0 : {te}", m.group(4)); continue
                a, d = m.group(1), tipo_ris(*defs[g_[0]][:2])[0]; defs[a] = (o, m.group(3), m.group(4))
                z_, w_ = "%outside_" + a[1:], "%word_" + a[1:]   # a name that starts with a digit has only digits
                out.append(f"{z_} = moore.constant 0 : {te}{L_}"); out.append(f"{a} = moore.conditional {g_[0]} : {d}1 -> {te} {{\n {w_} = {o} {m.group(3)}{L_}\n moore.yield {w_} : {te}{L_}\n}} {{\n moore.yield {z_} : {te}{L_}\n}}{L_}"); continue
            else: raise Errore(f"scrittura con indice variabile non capita: {l.strip()[:120]}")
        if not m or not m.group(1): out.append(l); continue
        r, op, resto, lo = m.groups(); defs[r] = (op, resto, lo)
        cval.pop(r, None)
        if op.endswith("_real") or op in ("moore.fneg", *("moore." + x for x in real_values.TWO)): reals[r] = real_values.compute(op, resto, reals, cval)
        elif op == "moore.real_to_int":
            L = loc.get(lo); v = reals.get(resto.split(" : ")[0].strip()); q = re.search(r"-> ([li])(\d+)$", resto)
            v = None if v is None or not L or not q else real_values.to_integer(v, bool(re.search(r"\$rtoi\s*\(\s*$", "\n".join(testo[max(0, L[0] - 3):L[0] - 1] + [testo[L[0] - 1][:L[1] - 1]]))))
            if v is None: raise Errore(f"real number turned into an integer at line {L[0] if L else '?'}: not a constant")
            v %= 1 << int(q.group(2)); cval[r] = four_state.bits(v, int(q.group(2)))
            defs[r] = ("moore.constant", four_state.show(cval[r], q.group(1)), lo); out.append(f"{r} = moore.constant {defs[r][1]}" + (f" loc({lo})" if lo else "")); continue
        stream = STREAM.match("\n".join(testo[loc[lo][0] - 1:loc[lo][2]]), loc[lo][1] - 1) if op in ("moore.zext", "moore.sext", "moore.trunc") and lo in loc else None
        if stream:
            # {<<{d}} into a wider place: the bits go to the left and the zeros to the right; circt-verilog puts them the other way round
            x, wf, wt = re.match(r"(%[\w$.]+) : [li](\d+) -> [li](\d+)$", resto).groups(); d_ = re.search(r"-> ([li])\d+$", resto).group(1)
            before = stream.group(1).split("\n"); q = (loc[lo][0] + len(before) - 1, len(before[-1]) + (loc[lo][1] if len(before) == 1 else 1))
            ms = [mm for mm in coppie.get(corr) or mw if mm in mw]; left = {any(tw(n)[0] == int(wt) for n in mw[mm]["left"].get(q, [])) for mm in ms}
            if op != "moore.zext" or len(left) != 1: raise Errore(f"stream into a place of another width at line {loc[lo][0]}")
            if left == {True}:
                zeros = "%zeros_" + r[1:]; L_ = f" loc({lo})"; n_ = int(wt) - int(wf)
                out.append(f"{zeros} = moore.constant 0 : {d_}{n_}{L_}"); out.append(f"{r} = moore.concat {x}, {zeros} : (!moore.{d_}{wf}, !moore.{d_}{n_}) -> {d_}{wt}{L_}"); defs[r] = ("moore.concat", f"{x}, {zeros} : (!moore.{d_}{wf}, !moore.{d_}{n_}) -> {d_}{wt}", lo); continue
        if op in FOLDS:
            cs = [cval.get(x) for x in re.findall(r"%[\w.$]+", resto.split(" : ")[0])]; d_, w_ = tipo_ris(op, resto); z = None
            if all(cs):
                try: z = four_state.fold(op, cs, resto, w_)
                except four_state.Unknown: raise Errore(f"constant with X in {op[6:]} at line {loc.get(lo, '?')[0]}: the value is not defined") from None
            elif any(cs): z = four_state.absorbs(op, cs, w_)
            if z: cval[r] = z
            if any(c and four_state.has_x(c) for c in cs) or z and four_state.has_x(z):
                if z: defs[r] = (op, resto, lo); sicure.add(r); out.append(f"{r} = moore.constant {four_state.show(z, d_)}" + (f" loc({lo})" if lo else "")); continue
                if op in four_state.MIXED or op in ("moore.eq", "moore.ne") and any(defs.get(x, ("",))[0] == "moore.zext" for x in re.findall(r"%[\w.$]+", resto.split(" : ")[0])): raise Errore(f"constant with X inside an expression with variables at line {loc.get(lo, '?')[0]}: the value is not defined")
        if op == "moore.constant":
            L = loc.get(lo); vb = None; cb = four_state.parse(resto)
            if L and cb and cb[0] and L[0] == L[2] and LITERAL.fullmatch(testo[L[0] - 1][L[1] - 1:L[3] - 1]):
                # a literal or a parameter name on its own: take the value from Verilator's tree. circt widens with the wrong sign
                # and gives 32 bits to `localparam P = '1`, which for Verilator is one bit
                vb = verilator_const([L[:2]], len(cb[0]))
                if not vb and x_names.get(testo[L[0] - 1][L[1] - 1:L[3] - 1].split("::")[-1]) == 3: raise Errore(f"parameter at line {L[0]} column {L[1]}: computed from x digits, and its value was not found in Verilator's tree")
                if vb and re.match(r"[A-Za-z_]", testo[L[0] - 1][L[1] - 1]) and any(x != y and x in "01" and y in "01" for x, y in zip(vb[0][-vb[1]:], cb[0][-vb[1]:])):
                    raise Errore(f"parameter at line {L[0]} column {L[1]}: circt-verilog gives it a value different from Verilator's")
            elif L and cb:
                # a cast or a function of constants, already computed by circt: with x digits the two programs disagree
                here = "\n".join(testo[L[0] - 1:L[2]]); here = here[L[1] - 1:len(here) - len(testo[L[2] - 1]) + L[3] - 1]
                if re.match(r"\$rtoi\b", here) and not all(real_values.fits(x) for mm in coppie.get(corr) or mw if mm in mw for x in mw[mm]["rtoi"].get(L[:2], [{}])): raise Errore(f"$rtoi at line {L[0]}: its number may not fit in 32 bits")
                if four_state.has_x(cb[0]) and X_SOURCE.search(here) and not GATE.search(testo[L[0] - 1][:L[1] - 1]) and not re.fullmatch(r"[\s(]*(?:" + LITERAL.pattern + r")[\s)]*", here) or x_names.keys() & set(re.findall(r"[A-Za-z_]\w*", here)): raise Errore(f"constant with X inside a cast at line {L[0]} column {L[1]}: the value is not defined")
            if vb and any(x != y and x in "01" and y in "01" for x, y in zip(vb[0][-vb[1]:], cb[0][-vb[1]:])): vb = None   # not the same constant: 3'(5'sha) - b
            if vb:
                vb = vb[0]
                if vb != cb[0]: l = re.sub(r"moore\.constant .*? : [li]\d+", lambda _: "moore.constant " + four_state.show(vb, cb[1]), l, count=1); defs[r] = (op, four_state.show(vb, cb[1]), lo); n_est += 1
                w_ = len(vb); cval[r] = vb
                if lo not in costanti_larghe or costanti_larghe[lo][1] <= w_: costanti_larghe[lo] = (r, w_)
                if four_state.has_x(vb): costanti.pop(lo, None); costanti["x"] = (lo, vb)
                else: costanti[lo] = (int(vb, 2), w_, int(vb, 2)); costanti["ultima"] = (lo, costanti[lo])
                out.append(l); continue
            u = costanti.get("x"); I = loc.get(u[0]) if u else None
            if L and I and L[:2] <= I[:2] and I[2:4] <= L[2:4] and I != L and cb and not four_state.has_x(cb[0]): raise Errore(f"constant with X inside a cast at line {L[0]} column {L[1]}: the value is not defined")   # int'(4'bx)
            # una costante allargata circt la scrive due volte nello stesso punto: prima stretta, poi gia' allargata (sempre con il segno, se ce l'ha)
            q = re.match(r"(-?\d+) : [li](\d+)", resto)
            if not q:   # with x or z digits
                z = four_state.parse(resto); prima = costanti.pop(lo, None); u = costanti.get("x")
                if not z: out.append(l); continue
                if u and u[0] == lo and lo in loc and len(u[1]) < len(z[0]) and u[1][0] != "0" and z[0] == u[1][0] * (len(z[0]) - len(u[1])) + u[1]:
                    # already widened by circt with its sign. Verilator fills with zeros when the top digit is x or z (V3Width.cpp:9556)
                    voti = {"EXTEND"} if u[1][0] in "XZ" else estensione([(posti.inizio(loc[lo][:2]), None)], len(u[1]), len(z[0]))
                    if len(voti) != 1: raise Errore(f"constant with X at line {loc[lo][0]} column {loc[lo][1]}: its extension was not found in Verilator's tree")
                    if voti == {"EXTEND"}: z = ("0" * (len(z[0]) - len(u[1])) + u[1], z[1]); l = re.sub(r"moore\.constant .*? : [li]\d+", "moore.constant " + four_state.show(*z), l, count=1); n_est += 1
                cval[r] = z[0]; costanti["x"] = (lo, z[0]); out.append(l); continue
            v_, w_ = map(int, q.groups())
            if lo not in costanti_larghe or costanti_larghe[lo][1] <= w_: costanti_larghe[lo] = (r, w_)
            prima = costanti.get(lo); dentro_ = []
            if lo in loc and not (prima and prima[1] <= w_ and stessa(*prima[1:], v_, w_)):
                # shortint'('1), signed'(1'sd1): circt prints the operand inside the cast, then the widened value at the cast itself
                u = costanti.get("ultima"); a_, b_ = loc[lo], loc.get(u[0]) if u else None
                if b_ and a_[:2] <= b_[:2] and b_[2:4] <= a_[2:4] and a_ != b_ and u[1][1] < w_ and stessa(*u[1][1:], v_, w_): prima = u[1]; dentro_ = [(posti.inizio(b_[:2]), None)]
            costanti[lo] = (v_, w_, v_)
            if prima and prima[1] <= w_ and lo in loc and stessa(*prima[1:], v_, w_):   # stesso numero nello stesso punto: e' la stessa costante
                v0, w0 = prima[0] % (1 << prima[1]), prima[1]; v1 = v0
                if v0 >> (w0 - 1) and w0 < w_:
                    voti = estensione([(posti.inizio(loc[lo][:2]), None), *dentro_], w0, w_)
                    if len(voti) == 1: v1 = v0 if voti == {"EXTEND"} else (v0 - (1 << w0)) % (1 << w_)
                    else: v1 = v_ % (1 << w_); dubbie.append(("moore.sext", loc[lo], w0, coppie.get(corr) if corr else None)); l += f" // dubbia {len(dubbie) - 1}"
                if v1 != v_ % (1 << w_):
                    v1 = v1 - (1 << w_) if v1 >> (w_ - 1) else v1; l = re.sub(r"moore\.constant -?\d+", f"moore.constant {v1}", l, count=1); defs[r] = (op, re.sub(r"^-?\d+", str(v1), resto), lo); n_est += 1
                costanti[lo] = (v1, w_, v_)
            costanti["ultima"] = (lo, costanti[lo]); cval[r] = four_state.bits(costanti[lo][0], w_); out.append(l); continue
        if op in ("moore.divu", "moore.divs"):
            u = posti.di(r, defs); ms = coppie.get(corr) if corr else None
            here = [z for mm in (ms or mw) if u and mm in mw for z in mw[mm]["div"].get(u[0], [])]
            if all(defs.get(x, ("",))[0] == "moore.constant" or cval.get(x) for x in re.findall(r"%[\w.$]+", resto)): here = []   # two numbers: every program divides them
            elif not here: raise Errore(f"division at line {loc.get(lo, '?')[0]}: not found in Verilator's tree")
            kinds = {sampler.kind(z) for z in here}
            if kinds - {"plain"} and not (kinds <= {"never", "plain"} and all(sampler.variables(z) <= signals for z in here)):   # Verilator keeps every signal of the circuit, so it never sees two of them as one
                if left is None: left = divisions_left(T, top)
                fate = left.get(u[0], "mixed"); everywhere = {(sampler.kind(z), z["dtypep"]) for mm in mw for z in mw[mm]["div"].get(u[0], [])}
                if fate == "mixed" or "same" in kinds and len(everywhere) > 1 or fate == "one" and kinds != {"same"}: raise Errore(f"division at line {u[0][0]}: Verilator has removed it and it is not clear what it wrote instead")
                if fate == "one": t_ = resto.rsplit(" : ", 1)[1]; defs[r] = ("moore.constant", f"1 : {t_}", lo); l = f"{r} = moore.constant {-1 if larg(t_) == 1 else 1} : {t_}" + (f" loc({lo})" if lo else "")
            out.append(l); continue
        if op in ("moore.powu", "moore.pows"):
            # x ** y: circt taglia y alla larghezza di x (4'd2 ** 5'd16 diventa 4'd2 ** 4'd0). Il conto si fa alla larghezza di y e si taglia dopo
            q = re.match(r"(%[\w.$]+), (%[\w.$]+) : ([li])(\d+)$", resto)
            if not q: raise Errore(f"potenza non capita: {l.strip()[:120]}")
            x, y, d, wx = q.groups(); wx = int(wx); dy = defs.get(y, ("", "", None)); y0 = None
            if dy[0] == "moore.trunc": y0, wy = re.match(r"%[\w.$]+", dy[1]).group(0), int(re.search(r" : [li](\d+) -> ", dy[1]).group(1))
            elif dy[0] == "moore.constant" and dy[2] in costanti_larghe and costanti_larghe[dy[2]][1] > wx: y0, wy = costanti_larghe[dy[2]]
            if y0:   # taglio di circt o scritto nel sorgente, 4'(y)? lo dice la larghezza dell'esponente per Verilator
                u = posti.di(r, defs); ms = coppie.get(corr) if corr else None
                we = {tw(f)[0] for mm in (ms or mw) if u and mm in mw for f in mw[mm]["pot"].get(u[0], [])}
                if we == {wx}: y0 = None
                elif we != {wy}: raise Errore(f"potenza alla riga {loc.get(lo, '?')[0]}: esponente di {sorted(map(str, we))} bit per Verilator, {wy} per circt")
            if y0:
                dz = "l" if y0 not in defs else tipo_ris(*defs[y0][:2])[0]
                n_pot += 1; b = f"%pot{n_pot}_"; L_ = f" loc({lo})" if lo else ""
                if dz != d: out.append(f"{b}y = moore.{'int_to_logic' if d == 'l' else 'logic_to_int'} {y0} : {dz}{wy}{L_}"); y0 = f"{b}y"
                out += [f"{b}x = moore.{'zext' if op == 'moore.powu' else 'sext'} {x} : {d}{wx} -> {d}{wy}{L_}", f"{b}p = {op} {b}x, {y0} : {d}{wy}{L_}", f"{r} = moore.trunc {b}p : {d}{wy} -> {d}{wx}{L_}"]
                defs[r] = ("moore.trunc", f"{b}p : {d}{wy} -> {d}{wx}", lo); defs[f"{b}p"] = (op, f"{b}x, {y0} : {d}{wy}", lo); continue
            out.append(l); continue
        if op in ("moore.sext", "moore.zext"):
            # il segno dell'estensione lo decide Verilator: si cerca il suo nodo, nel punto dove sta l'operando
            y = re.match(r"%[\w.$]+", resto).group(0); wf, wt = map(int, re.search(r" : [li](\d+) -> [li](\d+)", resto).groups()); L0 = loc.get(lo)
            punti = [(posti.inizio(L0[:2]), None)] if L0 and (y not in defs or defs[y][2] != lo) else []   # conversione scritta nel sorgente: 6'(x), $signed(x)
            voti = estensione(punti + posti.tutti(y, defs), wf, wt)
            if len(voti) == 1:
                giusto = "moore.zext" if voti == {"EXTEND"} else "moore.sext"; sicure.add(r)
                if giusto != op: l = l.replace(op, giusto, 1); n_est += 1; defs[r] = (giusto, resto, lo)
                if cval.get(y):
                    cval[r] = four_state.fold(giusto, [cval[y]], resto, wt)
                    if four_state.has_x(cval[y]): l = f"{r} = moore.constant {four_state.show(cval[r], tipo_ris(op, resto)[0])}" + (f" loc({lo})" if lo else "")
            elif four_state.has_x(cval.get(y, "0")): raise Errore(f"constant with X at line {L0[0] if L0 else '?'}: its extension was not found in Verilator's tree")
            else: dubbie.append((op, L0, wf, coppie.get(corr) if corr else None)); l += f" // dubbia {len(dubbie) - 1}"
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
            t0 = re.match(NOME + r"(?:\s*\[[^\[\]]*\]\s*\.\s*" + NOME + ")*", testo[L[0] - 1][L[1] - 1:]); P = salta_spazi(L[0], L[1] + (t0.end() if t0 else 0))
        gr = nodi({mm: z["sel"] for mm, z in mw.items()}, P); i = visti[("s", P)] = visti.get(("s", P), -1) + 1
        if not gr and "[" not in "\n".join(testo[L[0] - 1:L[2]])[L[1] - 1:][:sum(len(x) + 1 for x in testo[L[0] - 1:L[2] - 1]) + L[3] - L[1]]:
            out.append(l); continue   # nel sorgente non c'e' nessun indice: e' una tabella fatta da circt (per esempio x.next di un enum)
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
            if N - 1 < campo(sub, tw)[1]: ok = "mai" if campo(sub, tw)[0] > N - 1 else C.nuovo("moore.ule", f"{ix}, {C.cost(N - 1, kk, dx)} : {dx}{kk} -> {dx}1")
            if ok and not scrive and not base0:   # lettura di un elemento non semplice oltre la fine: Verilator legge l'elemento piu' basso
                z = C.cost(0, kk, dx); c = z if ok == "mai" else C.nuovo("moore.conditional", f"{ok} : {dx}1 -> {dx}{kk} {{\n moore.yield {ix} : {dx}{kk}{L_}\n}} {{\n moore.yield {z} : {dx}{kk}{L_}\n}}"); defs[c] = ("moore.constant", f"0 : {dx}{kk}", None); ix = c; ok = None
            if asc: ix = C.nuovo("moore.sub", f"{C.cost(N - 1, kk, dx)}, {ix} : {dx}{kk}")
        else:
            W, wr = bit_tipo(tvn), bit_tipo(esn)
            if not W or wr != n.get("widthConst"): C.no(f"pezzo letto diverso nei due alberi ({tvn}, {esn}, {n.get('widthConst')})")
            elem = False
            if W - 1 < campo(sub, tw)[1]: ok = "mai" if campo(sub, tw)[0] > W - 1 else C.nuovo("moore.ule", f"{ix}, {C.cost(W - 1, kk, dx)} : {dx}{kk} -> {dx}1")
            m = re.match(r"array<(\d+) x ", tvn)
            if m:   # vettore impaccato di elementi: posizione del bit -> numero dell'elemento
                try: ix, kk, dx = elemento(C, n, sub, x, ix, kk, dx, W, wr, int(m.group(1)), tw); elem = True
                except Errore:
                    if scrive: raise
        if ok == "mai": ix = C.cost(0, kk, dx)   # sempre oltre la fine: non si legge e non si scrive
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
            fin = f"moore.conditional {ok if ok != 'mai' else C.cost(0, 1, dx)} : {dx}1 -> {te} {{\n moore.yield {a} : {te}{L_}\n}} {{\n moore.yield {z} : {te}{L_}\n}}{L_}"
        else: fin = f"{' '.join(prendi(v, tv, te))}{L_}"
        if te == es: out.append(f"{r} = {fin}")
        else: out.append(f"{base}_f = {fin}"); out.append(f"{r} = moore.sbv_to_packed {base}_f : {es}{L_}")
    fuori = "\n".join(out)
    if dubbie: fuori = controlla_dubbie(fuori, dubbie, viste, mw, tw)
    try: case_items.check(righe, fuori.split("\n"), loc)
    except ValueError as e: raise Errore(f"case at {e}: labels with x or z digits, or not understood; circt-verilog may drop its default branch") from None
    info["indici"], info["alwnever"], info["estensioni"], info["curate"] = n_idx, n_alw, n_est, curate; info["memorie"], info["scritture"], info["pos_scritture"] = n_mem, n_scr, scritte
    return fuori
