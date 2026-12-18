"""Forma delle liste di sensibilità nel sorgente, lette nell'albero di Verilator (T5, D2 e D6 del progetto N5).

Il MLIR di CIRCT dice "clock in discesa" (seq.clock_inv) e "reset attivo basso" (comb.xor(porta, 1)) anche per forme
in cui Verilator risponde diverso secondo --public-flat-rw (`wire nclk = ~clk; always @(posedge nclk)`,
`wire rst = ~rst_n; always @(posedge clk or posedge rst)`). Si accettano solo le forme `negedge porta`. Qui si legge
l'albero `--json-only` di Verilator (strumento non modificato) sui file originali, con gli stessi -I e -D:
per ogni variabile (posizione della dichiarazione = posizione del seq.firreg nel MLIR, file:riga:colonna) la lista
di sensibilità di ogni blocco `always` che la scrive.

Ritorna {(nome del file, riga, colonna): [[(fronte, porta_di_ingresso), ...] per ogni blocco]} con fronte = "POS",
"NEG" o altro, porta_di_ingresso = True se il segnale del fronte è una variabile con direction INPUT.
Limite: un blocco scritto da una macro ha la posizione della macro; se le posizioni non coincidono con quelle del
MLIR la variabile non si trova e la conversione si ferma (mai accettata in silenzio).
"""
import json
import os
import re
import subprocess
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "..", "fase1", "fnxir"))
import converti as C  # noqa: E402

_SCRITTURE = ("ASSIGN", "ASSIGNDLY")
_FIGLI_LHS = ("SEL", "ARRAYSEL", "WORDSEL", "STRUCTSEL", "MEMBERSEL", "ASSOCSEL", "CONCAT")


def _verilator():
    base = os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti")
    return os.path.join(base, "inst", "bin", "verilator")


def _radici_scritte(lhs, out):
    """VARREF scritti da un lato sinistro (scende in selezioni e concatenazioni)."""
    pila = [lhs]
    while pila:
        n = pila.pop()
        if isinstance(n, list):
            pila.extend(n)
            continue
        if not isinstance(n, dict):
            continue
        t = n.get("type")
        if t in ("VARREF", "VARXREF"):
            out.append(n.get("varp"))
        elif t in _FIGLI_LHS:
            for k in ("fromp", "lhsp", "rhsp"):
                if t != "CONCAT" and k != "fromp":
                    continue
                if k in n:
                    pila.append(n[k])


def _scritture_in(nodo):
    out, pila = [], [nodo]
    while pila:
        n = pila.pop()
        if isinstance(n, list):
            pila.extend(n)
            continue
        if not isinstance(n, dict):
            continue
        if n.get("type") in _SCRITTURE:
            _radici_scritte(n.get("lhsp"), out)
        for k, v in n.items():
            if isinstance(v, (dict, list)) and k != "sentreep":
                pila.append(v)
    return out


def leggi_albero(albero, lettere):
    per_indirizzo, sempre = {}, []
    pila = [albero]
    while pila:
        n = pila.pop()
        if isinstance(n, list):
            pila.extend(n)
            continue
        if not isinstance(n, dict):
            continue
        if "addr" in n:
            per_indirizzo[n["addr"]] = n
        if n.get("type") == "ALWAYS":
            sempre.append(n)
        for v in n.values():
            if isinstance(v, (dict, list)):
                pila.append(v)
    forme = {}
    for blocco in sempre:
        voci = []
        for st in blocco.get("sentreep", []) or []:
            for it in (st.get("sensesp", []) or []) if isinstance(st, dict) else []:
                if not isinstance(it, dict) or it.get("type") != "SENITEM":
                    continue
                sens = (it.get("sensp") or [None])[0]
                var = per_indirizzo.get(sens.get("varp")) if isinstance(sens, dict) and \
                    sens.get("type") == "VARREF" else None
                voci.append((str(it.get("edgeType", "?")),
                             var is not None and var.get("direction") == "INPUT"))
        if not voci:
            continue        # blocchi combinatori (assign, always @*): non hanno fronti
        for varp in set(_scritture_in(blocco.get("stmtsp", []))):
            var = per_indirizzo.get(varp)
            if var is None:
                continue
            m = re.match(r"([a-z]+),(\d+):(\d+),", str(var.get("loc", "")))
            if not m or m.group(1) not in lettere:
                continue
            pos = (lettere[m.group(1)], int(m.group(2)), int(m.group(3)))
            forme.setdefault(pos, []).append(voci)
    return forme


def forme_negedge(file_v, top, definizioni=()):
    cartelle = sorted({os.path.dirname(os.path.abspath(x)) for x in file_v})
    with tempfile.TemporaryDirectory(prefix="fnx_neg_") as tmp:
        cmd = [_verilator(), "--json-only", "--dump-tree-json", "-Wno-fatal", "-Wno-lint", "-Wno-style",
               "--top-module", top, "-Mdir", tmp, *[f"-I{c}" for c in cartelle], *[f"-D{d}" for d in definizioni],
               *file_v]
        r = subprocess.run(cmd, capture_output=True, text=True)
        if r.returncode != 0:
            raise C.ErroreConversione(f"Verilator --json-only (forme negedge) fallito: {r.stderr[-2000:]}")
        finali = [x for x in os.listdir(tmp) if x.endswith(".tree.json")
                  and not re.search(r"_\d{3}_[\w-]+\.tree\.json$", x)]
        if len(finali) != 1:
            raise C.ErroreConversione(f"Verilator --json-only: atteso un albero finale, trovati {sorted(finali)}")
        with open(os.path.join(tmp, finali[0])) as f:
            albero = json.load(f)
        with open(os.path.join(tmp, finali[0]).replace(".tree.json", ".tree.meta.json")) as f:
            meta = json.load(f).get("files", {})
    veri = {os.path.realpath(os.path.abspath(x)) for x in file_v}
    lettere = {}
    for k, v in meta.items():
        rp = os.path.realpath(str(v.get("realpath", "")))
        if rp in veri or any(rp.startswith(c + os.sep) for c in cartelle):
            lettere[k] = os.path.basename(rp)
    nomi = list(lettere.values())
    doppi = sorted({n for n in nomi if nomi.count(n) > 1})
    if doppi:
        raise C.ErroreConversione(f"file con lo stesso nome in cartelle diverse ({doppi}): le posizioni del MLIR "
                                  f"(solo il nome del file) non si possono attribuire (forme negedge)")
    return leggi_albero(albero, lettere)
