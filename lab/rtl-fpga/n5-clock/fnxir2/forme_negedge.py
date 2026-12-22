"""Forma delle liste di sensibilità nel sorgente, lette nell'albero di Verilator (T5, D2 e D6 del progetto N5).

Il MLIR di CIRCT dice "clock in discesa" (seq.clock_inv) e "reset attivo basso" (comb.xor(porta, 1)) anche per forme
in cui Verilator risponde diverso secondo --public-flat-rw (`wire nclk = ~clk; always @(posedge nclk)`,
`wire rst = ~rst_n; always @(posedge clk or posedge rst)`). Si accettano solo le forme `negedge porta`. Qui si legge
l'albero `--json-only` di Verilator (strumento non modificato) sui file originali, con gli stessi -I e -D:
per ogni variabile (posizione della dichiarazione = posizione del seq.firreg nel MLIR, file:riga:colonna) la lista
di sensibilità di ogni blocco `always` che la scrive.

Ritorna {(nome del file, riga, colonna): [(nome della variabile con il prefisso del blocco generate,
[(fronte, porta_di_ingresso), ...], modulo) per ogni blocco]}, e la chiave LINE se un file ha una direttiva `line con fronte = "POS", "NEG" o altro, porta_di_ingresso = True se il segnale del fronte è una variabile con
direction INPUT. Dopo il giro 14 ogni blocco porta il nome della variabile che scrive (origName di Verilator) e
converti2 usa solo i blocchi con il nome del registro del MLIR: con `line, `ifdef VERILATOR o una macro le posizioni
di Verilator e di circt-verilog possono non coincidere, e due variabili diverse possono avere la stessa chiave (D6
aggirato, rilievo di gstack del giro 14). Se per il registro non c'è nessun blocco con il suo nome, la conversione
si ferma. Dopo i revisori del piano C: il nome si confronta intero (prefisso del blocco generate compreso), blocchi di
moduli diversi sulla stessa chiave con lo stesso nome fermano, e un file con una direttiva `line ferma ogni registro
con discesa o reset attivo basso. Limite: un design che dà ai due strumenti due circuiti diversi (`ifdef VERILATOR`
con la stessa variabile scritta in modo diverso e le stesse posizioni) non si vede.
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


def _righe(percorso, cache):
    """(righe, righe pulite) del file, lette una volta."""
    if percorso not in cache:
        with open(percorso, encoding="utf-8", errors="surrogateescape") as f:
            testo = f.read()
        cache[percorso] = (testo.split("\n"), C.testo_pulito(testo).split("\n"))
    return cache[percorso]


def _colonna_mlir(percorso, riga, colonna, nome, cache):
    """Colonna (da 1, in byte come in CIRCT) del nome dichiarato, dalla colonna di Verilator (da 1), o None. Giro 11:
    Verilator conta un commento `/* */` come una colonna sola, CIRCT no (MISURATO dai revisori del giro 11): con un
    commento prima del nome sulla riga la chiave non coincideva con la posizione del MLIR, e poteva coincidere con
    quella di un'altra variabile (D6 aggirato)."""
    try:
        righe, pulite = _righe(percorso, cache)
    except OSError:
        return None
    if not 1 <= riga <= len(righe):
        return None
    c = C.colonna_del_nome(righe[riga - 1], pulite[riga - 1], colonna - 1, nome)
    return None if c is None else len(righe[riga - 1][:c].encode("utf-8", errors="surrogateescape")) + 1


def leggi_albero(albero, lettere, percorsi=None):
    """percorsi: {lettera del file: percorso vero}; se c'è, la colonna di ogni variabile si riporta a quella del
    MLIR (_colonna_mlir), e una variabile il cui nome non si ritrova sulla riga resta fuori. Restare fuori non basta
    a fermare se la chiave c'è per un'altra variabile (rilievo di gstack del giro 14): per questo ogni blocco porta il
    nome della sua variabile e converti2 guarda solo i blocchi con il nome del registro."""
    if not hasattr(C, "colonna_del_nome"):
        percorsi = None     # converti.py di prima del giro 12 (FNX_CONVERTI): colonne di Verilator come allora
    per_indirizzo, sempre, cache = {}, [], {}
    # modulo e prefisso del blocco generate di ogni variabile (come li scrive circt-verilog), dopo i revisori del
    # piano C: si confronta il nome intero, e due moduli diversi con lo stesso nome sulla stessa chiave si fermano
    try:
        _b, contesto = C._contesto(albero)
    except Exception:       # converti.py di prima (FNX_CONVERTI)
        contesto = {}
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
            colonna = int(m.group(3))
            if percorsi is not None:
                colonna = _colonna_mlir(percorsi.get(m.group(1), ""), int(m.group(2)), colonna,
                                        str(var.get("origName", var.get("name", ""))), cache)
                if colonna is None:
                    continue
            pos = (lettere[m.group(1)], int(m.group(2)), colonna)
            modulo, prefisso = contesto.get(varp, (None, ""))
            forme.setdefault(pos, []).append((prefisso + str(var.get("origName", var.get("name", ""))), voci,
                                              modulo))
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
    lettere, percorsi = {}, {}
    for k, v in meta.items():
        rp = os.path.realpath(str(v.get("realpath", "")))
        if rp in veri or any(rp.startswith(c + os.sep) for c in cartelle):
            lettere[k] = os.path.basename(rp)
            percorsi[k] = rp
    nomi = list(lettere.values())
    doppi = sorted({n for n in nomi if nomi.count(n) > 1})
    if doppi:
        raise C.ErroreConversione(f"file con lo stesso nome in cartelle diverse ({doppi}): le posizioni del MLIR "
                                  f"(solo il nome del file) non si possono attribuire (forme negedge)")
    forme = leggi_albero(albero, lettere, percorsi)
    # Revisori del piano C (gstack/55, gstack/56): con una direttiva `line le posizioni di Verilator e di circt-verilog
    # possono indicare due variabili diverse anche con nome e modulo controllati (`line in un ramo di `ifdef
    # VERILATOR`): se un file del design ne ha una, D2/D6 non si possono controllare e la conversione si ferma.
    for rp in sorted(set(percorsi.values())):
        try:
            with open(rp, encoding="utf-8", errors="surrogateescape") as f:
                if re.search(r"(?m)^[ \t]*`line\b", f.read()):
                    forme[LINE] = os.path.basename(rp)
                    break
        except OSError:
            pass
    return forme


LINE = ("`line",)
