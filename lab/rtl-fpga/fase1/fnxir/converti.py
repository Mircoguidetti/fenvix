"""Convertitore MLIR di CIRCT (hw/comb/seq, forma generica) -> FNX-IR v0.

Regole: docs/rtl-fpga/fase1/PROGETTO-fase1.md (S2, S3, S3b) e contratto docs/rtl-fpga/contratti/FNX-IR.md.
Principio: tutto quello che non è previsto ferma il convertitore con un errore esplicito (J2): mai un risultato
sbagliato in silenzio.

Uso da riga di comando:
  python3 -I converti.py verilog --top NOME file.v [file.v ...] -o uscita.fnx
  python3 -I converti.py firrtl file.fir [--annotazioni file.anno.json [--ignora-annotazioni-sconosciute]] -o uscita.fnx
La strada "mlir" (MLIR generico già pronto) esiste solo dentro i test (converti_testo): da riga di comando salterebbe i
controlli fatti prima di circt-opt (Q2d, Q2e, Q2g, Q4, S2), quindi non si offre.
"""
import os
import re
import subprocess
import sys
import threading

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import istanze  # noqa: E402
import leggi_mlir as L  # noqa: E402
from fnx import ErroreFnx, Fnx  # noqa: E402
from ops import COMB_BINARIE, ICMP, VARIADICHE  # noqa: E402


class ErroreConversione(Exception):
    pass


PASSI_CIRCT_OPT = ["--canonicalize", "--llhd-hoist-signals", "--llhd-deseq", "--llhd-lower-processes", "--cse",
                   "--canonicalize", "--llhd-sig2reg", "--canonicalize", "--llhd-remove-control-flow",
                   "--canonicalize", "--cse", "--symbol-dce", "--hw-flatten-modules"]
DIALETTI_SCARTABILI = ("sv.", "verif.", "sim.", "emit.", "om.")


def _esegui(cmd, ingresso=None, con_stderr=False):
    env = dict(os.environ)
    lib = os.path.join(os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti"), "inst", "lib")
    env["LD_LIBRARY_PATH"] = lib + (":" + env["LD_LIBRARY_PATH"] if env.get("LD_LIBRARY_PATH") else "")
    r = subprocess.run(cmd, input=ingresso, capture_output=True, text=True, env=env)
    if r.returncode != 0:
        raise ErroreConversione(f"{os.path.basename(cmd[0])} è fallito ({r.returncode}):\n{r.stderr[-3000:]}")
    return (r.stdout, r.stderr) if con_stderr else r.stdout


def _strumento(nome):
    base = os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti")
    return os.path.join(base, "circt", "bin", nome)


def togli_coroutine_vuote(testo):
    """Pulizia S2: toglie solo le chiamate a coroutine il cui corpo è solo llhd.return (controllato qui)."""
    vuote = set(re.findall(r'llhd\.coroutine (?:private )?@([\w$.]+)\(\)\s*\{\s*llhd\.return(?: loc\([^)]*\))?\s*\}',
                           testo))
    tolte = 0
    righe = []
    for r in testo.split("\n"):
        m = re.match(r'\s*llhd\.call_coroutine @([\w$.]+)\(\) : \(\) -> \(\)(?: loc\([^)]*\))?\s*$', r)
        if m and m.group(1) in vuote:
            tolte += 1
            continue
        righe.append(r)
    return "\n".join(righe), tolte


def _argomenti_circt_verilog(file_v, definizioni):
    """Cartelle di inclusione e define: gli stessi per il preprocessore (Q2f) e per la conversione."""
    cartelle = sorted({os.path.dirname(os.path.abspath(x)) for x in file_v})
    return [*[f"-I{c}" for c in cartelle], *[f"--isystem={c}" for c in cartelle],
            *[f"-D{d}" for d in definizioni], *file_v]


def _lingua_begin_keywords(file_v):
    """Q2f-bis: `circt-verilog -E` toglie `begin_keywords`; a Verilator va la stessa versione con --default-language.
    Si può solo se ogni file del design comincia con `begin_keywords` della stessa versione (commenti tolti) e non ne
    ha altri: altrimenti la versione cambia a metà testo e la conversione si ferma con un messaggio chiaro."""
    versioni, con, senza = set(), [], []
    for x in file_v:
        with open(x, errors="replace") as f:
            t = f.read()
        # commenti tolti, stringhe tenute (una "/*" in una stringa non apre un commento)
        t = re.sub(r'"(?:\\.|[^"\\\n])*"|/\*.*?\*/|//[^\n]*', lambda m: m.group(0) if m.group(0)[0] == '"' else ' ',
                   t, flags=re.S)
        trovate = re.findall(r'`begin_keywords\s+"([^"]*)"', t)
        if not trovate:
            senza.append(x)
            continue
        if len(trovate) != 1 or not re.match(r'\s*`begin_keywords\b', t):
            raise ErroreConversione(f"`begin_keywords solo su una parte di {x}: non supportato (Q2f-bis)")
        versioni.add(trovate[0])
        con.append(x)
    if not con:
        return []
    if senza or len(versioni) > 1:
        raise ErroreConversione(f"`begin_keywords con versioni diverse nello stesso design ({sorted(versioni)}, file "
                                f"senza: {len(senza)}): non supportato (Q2f-bis)")
    return ["--default-language", versioni.pop()]


def valori_iniziali_non_supportati(file_v, top, definizioni=()):
    """Q2d: valori iniziali dati nella dichiarazione che circt-verilog 1.165 perde (MISURATO): porte
    (`output reg q = v`), variabili di un'interface, array unpacked, tipi non interi. Si leggono dall'albero di
    Verilator (`--json-only`, strumento non modificato): ogni variabile con valore iniziale nella dichiarazione
    (`hasUserInit`) deve essere una variabile semplice (intero o enum) dentro un modulo; altrimenti è nella lista.
    Q2e: le variabili statiche locali di blocchi procedurali e funzioni/task circt-verilog non le tiene come stato
    (MISURATO, revisore giro 5): valore iniziale vietato, e permesse solo se scritte tutte prima di essere lette.
    Q2f: Verilator legge il testo **dopo il preprocessore di circt-verilog** (`circt-verilog -E`, stessi -I e -D
    della conversione): macro, `ifdef` e include sono risolti come li risolve circt-verilog.
    Q2g: restituisce anche le estensioni che circt-verilog fa in modo diverso da Verilator (vedi
    estensioni_diverse_da_verilator)."""
    import json
    import tempfile
    base = os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti")
    testo = _esegui([_strumento("circt-verilog"), "-E", *_argomenti_circt_verilog(file_v, definizioni)])
    with tempfile.TemporaryDirectory(prefix="fnx_vl_") as tmp:
        unico = os.path.join(tmp, "preprocessato_da_circt.sv")
        with open(unico, "w") as f:
            f.write(testo)
        # `begin_keywords: circt-verilog -E toglie la direttiva; la stessa versione va data a Verilator (Q2f-bis)
        lingua = _lingua_begin_keywords(file_v)
        # Q2g: anche l'albero subito dopo V3Width (--dumpi-V3Width), dove le costanti con segno non sono ancora
        # piegate (nell'albero finale una costante estesa non si vede più: revisore esterno giro 23, MISURATO)
        _esegui([os.path.join(base, "inst", "bin", "verilator"), "--json-only", "--dump-tree-json",
                 "--dumpi-V3Width", "3", "-Wno-fatal", "-Wno-lint", "-Wno-style", *lingua, "--top-module", top,
                 "-Mdir", tmp, unico])
        tutti = [x for x in os.listdir(tmp) if x.endswith(".tree.json")]
        nomi = [x for x in tutti if not re.search(r"_\d{3}_[\w-]+\.tree\.json$", x)]
        dopo_width = [x for x in tutti if re.search(r"_\d{3}_width\.tree\.json$", x)]
        # Q5-ter: anche l'albero dopo V3LinkJump, l'ultimo dove `++` e `--` sono ancora nodi propri (POSTINC, ...);
        # da V3LinkInc in poi sono assegnamenti come `k = k + 1` (revisione gstack del codice N5, giro 5)
        dopo_linkjump = [x for x in tutti if re.search(r"_\d{3}_linkjump\.tree\.json$", x)]
        if len(nomi) != 1 or len(dopo_width) != 1 or len(dopo_linkjump) != 1:
            raise ErroreConversione(f"Verilator --json-only: attesi un albero finale, uno dopo V3LinkJump e uno dopo "
                                    f"V3Width, trovati {sorted(tutti)}")
        with open(os.path.join(tmp, nomi[0])) as f:
            albero = json.load(f)
        with open(os.path.join(tmp, dopo_width[0])) as f:
            zeri_su_segno = estensioni_con_zeri_di_valori_con_segno(json.load(f))
        with open(os.path.join(tmp, dopo_linkjump[0])) as f:
            posizioni_incrementi = {x.get("loc") for x in _nodi(json.load(f))
                                    if x.get("type") in ("POSTINC", "PREINC", "POSTDEC", "PREDEC")}
        with open(os.path.join(tmp, nomi[0]).replace(".tree.json", ".tree.meta.json")) as f:
            lettere = [k for k, v in json.load(f).get("files", {}).items()
                       if os.path.realpath(str(v.get("realpath", ""))) == os.path.realpath(unico)]
        # Q2g: la stessa versione della lingua a circt-verilog, con la direttiva in una riga in più (tolta dopo)
        con_direttiva = os.path.join(tmp, "per_moore.sv")
        with open(con_direttiva, "w") as f:
            f.write((f'`begin_keywords "{lingua[1]}"\n' if lingua else "") + testo)
        # il testo subito dopo l'import, prima di cse e canonicalize: un'estensione fusa con un'altra uguale
        # (cse) nasconderebbe la sua posizione (MISURATO)
        # se circt-verilog fallisce, l'errore si dà dopo i controlli Q2d/Q2e, che spiegano meglio la causa
        moore, errore_moore = "", None
        try:
            _, prima = _esegui([_strumento("circt-verilog"), "--ir-moore", "--mlir-print-debuginfo",
                                "--mlir-print-ir-before-all", "--mlir-print-ir-module-scope",
                                "--mlir-disable-threading", f"--top={top}", con_direttiva], con_stderr=True)
            pezzi = prima.split("// -----// IR Dump Before ")
            if len(pezzi) < 2:
                raise ErroreConversione("circt-verilog --mlir-print-ir-before-all: nessun testo prima dei passi (Q2g)")
            moore = pezzi[1]
        except ErroreConversione as e:
            errore_moore = e
    estensioni = {}
    per_indirizzo, variabili, locali, totali = {}, [], [], {}
    trovati_estensioni_senza_posizione, pin, funzioni_statiche, scritture_parziali, sempre = [], [], [], [], []
    argomenti_uscita = []
    # visita senza ricorsione (Q2f): (nodo, contenitore, genitore)
    pila = [(albero, None, None)]
    while pila:
        n, contenitore, genitore = pila.pop()
        if isinstance(n, list):
            pila.extend((x, contenitore, genitore) for x in n)
            continue
        if not isinstance(n, dict):
            continue
        t = n.get("type")
        if "addr" in n:
            per_indirizzo[n["addr"]] = n
        if t in ("VARREF", "VARXREF"):
            totali[n.get("varp")] = totali.get(n.get("varp"), 0) + 1
        if t in ("EXTEND", "EXTENDS"):
            # Q2g: dove Verilator estende (con zeri o con il segno), per posizione nel testo
            m = re.match(r"([a-z]+),(\d+):(\d+),", str(n.get("loc", "")))
            if not m or m.group(1) not in lettere:
                trovati_estensioni_senza_posizione.append(str(n.get("loc", "?")))
            else:
                estensioni.setdefault((int(m.group(2)), int(m.group(3))), set()).add(t)
        if t == "PIN":
            pin.append(n)
        if t in ("ALWAYS", "INITIAL"):
            # INITIAL: `initial forever @(posedge clk) ...` è un blocco con fronte (revisore esterno del codice N5,
            # giro 3); un initial senza fronti non conta come blocco con fronte in Q5
            sempre.append(n)
        if t in ("ASSIGN", "ASSIGNDLY", "ASSIGNW"):
            sinistra = (n.get("lhsp") or [None])[0]
            while isinstance(sinistra, dict) and sinistra.get("type") == "SEL":
                scritture_parziali.append(sinistra)
                sinistra = (sinistra.get("fromp") or [None])[0]
        if t == "FUNC" and str(n.get("lifetime", "")).startswith("VSTATIC"):
            funzioni_statiche.append(n)
        if t == "FUNC":
            for v in n.get("stmtsp", []):
                if isinstance(v, dict) and v.get("type") == "VAR" and v.get("varType") == "PORT" \
                        and v.get("direction") in ("OUTPUT", "INOUT", "REF"):
                    argomenti_uscita.append((n, v))
        if t in ("MODULE", "IFACE", "FUNC", "TASK"):
            contenitore = n
        if t == "VAR" and (genitore or {}).get("type") not in ("MODULE", "IFACE", "GENBLOCK", "PACKAGE", None):
            # Q2e: variabile locale di un blocco procedurale o di una funzione/task
            if str(n.get("lifetime", "")).startswith("VSTATIC") and n.get("varType") == "VAR" \
                    and not n.get("isFuncReturn"):
                locali.append((n, contenitore, genitore))
        # solo variabili e porte di modulo/interface: parametri, fili (assegnamento continuo) e argomenti di
        # funzioni e task (valore predefinito) non sono stati iniziali
        elif t == "VAR" and n.get("hasUserInit") and n.get("varType") in ("VAR", "PORT") \
                and (contenitore or {}).get("type") in ("MODULE", "IFACE"):
            variabili.append((n, contenitore))
        for v in n.values():
            if isinstance(v, (dict, list)):
                pila.append((v, contenitore, n if isinstance(v, list) else genitore))
    trovati = []
    for var, cont in variabili:
        tipo = per_indirizzo.get(var.get("dtypep"), {})
        while tipo.get("type") in ("REFDTYPE", "TYPEDEFDTYPE") and tipo.get("refDTypep") in per_indirizzo:
            tipo = per_indirizzo[tipo["refDTypep"]]
        dove = f"{(cont or {}).get('name', '?')}.{var.get('origName', var.get('name'))} ({var.get('loc', '?')})"
        if var.get("varType") != "VAR":
            trovati.append(f"{dove}: valore iniziale su una porta")
        elif (cont or {}).get("type") != "MODULE":
            trovati.append(f"{dove}: valore iniziale su una variabile di interface")
        elif tipo.get("type") not in ("BASICDTYPE", "ENUMDTYPE"):
            trovati.append(f"{dove}: valore iniziale su un tipo {tipo.get('type', '?')}")
    nel_blocco, per_istruzione = {}, {}
    for var, cont, blocco in locali:
        dove = f"{(cont or {}).get('name', '?')}.{var.get('origName', var.get('name'))} ({var.get('loc', '?')})"
        indirizzo = var.get("addr")
        if id(blocco) not in nel_blocco:
            nel_blocco[id(blocco)] = _riferimenti(blocco)
        if var.get("hasUserInit"):
            trovati.append(f"{dove}: valore iniziale su una variabile statica locale")
        elif totali.get(indirizzo, 0) != nel_blocco[id(blocco)].get(indirizzo, 0):
            trovati.append(f"{dove}: variabile statica locale nominata fuori dal suo blocco (nome gerarchico)")
        elif not _scritta_tutta_per_prima(blocco, indirizzo, per_istruzione):
            trovati.append(f"{dove}: variabile statica locale che può portare un valore tra due attivazioni "
                           f"(dichiararla automatic o assegnarla tutta all'inizio del blocco)")
    for f in funzioni_statiche:
        if not _ritorno_sempre_scritto(f):
            trovati.append(f"funzione statica {f.get('name', '?')} ({f.get('loc', '?')}): il valore di ritorno non è "
                           f"scritto tutto su ogni strada prima di essere letto o di uscire; per lo standard tiene il "
                           f"valore della chiamata prima, circt-verilog no (Q2e-ter)")
    for f, v in argomenti_uscita:
        # Q2e-quater (revisore esterno giro 25, MISURATO): circt-verilog 1.165 non ricopia un argomento di uscita non
        # scritto (standard: lo ricopia sempre; Verilator: un terzo valore); la copia è anche una scrittura con '='
        # che il controllo Q5 non vede. Gli argomenti di uscita delle funzioni non sono supportati.
        trovati.append(f"funzione {f.get('name', '?')} ({f.get('loc', '?')}): argomento {v.get('direction', '').lower()} "
                       f"{v.get('origName', v.get('name', '?'))}: argomenti di uscita delle funzioni non supportati; "
                       f"usare il valore di ritorno (Q2e-quater)")
    if trovati:
        return trovati, [], None
    if errore_moore:
        raise errore_moore
    sbagliate = estensioni_diverse_da_verilator(moore, estensioni, 1 if lingua else 0)
    sbagliate += [f"estensione di Verilator senza posizione nel testo: {x}" for x in trovati_estensioni_senza_posizione]
    sbagliate += porte_con_segno_di_larghezza_diversa(pin, per_indirizzo)
    sbagliate += scritture_fuori_misura(scritture_parziali, per_indirizzo)
    sbagliate += bloccanti_letti_da_altri_blocchi(sempre, per_indirizzo, albero)
    sbagliate += incrementi_di_un_bit(albero, posizioni_incrementi, per_indirizzo)
    sbagliate += scritture_dentro_espressioni(albero)
    stato = stato_senza_iniziale(albero, per_indirizzo)
    sbagliate += [f"variabile di interface senza valore iniziale scritta in un blocco con fronte: {x}: circt-verilog "
                  f"la toglie come un registro e non ne tiene il valore iniziale (Q2d); spostarla in un modulo (Q5)"
                  for x in stato["interfacce"]]
    # giro 10: 0 nei registri semplici senza valore iniziale (come la copia 0 di Verilator); quelli la cui
    # dichiarazione non si trova restano al controllo sul testo MLIR
    sonda = {"candidati": stato["candidati"], "array": stato["array"], "azzerare": stato["azzerare"],
             "azzerati": [], "moduli": _nomi_moduli(albero), "originale": testo,
             "lingua": lingua[1] if lingua else None}
    return trovati, zeri_su_segno + sbagliate, sonda


def _costante(n):
    m = re.fullmatch(r"\d*'s?([hbdo])([0-9a-fA-F_]+)", str(n.get("name", "")))
    if n.get("type") != "CONST" or not m:
        return None
    return int(m.group(2).replace("_", ""), {"h": 16, "b": 2, "d": 10, "o": 8}[m.group(1)])


def _massimo(n, per_indirizzo, senza_taglio=False):
    """Valore massimo (per eccesso) di un'espressione dell'albero di Verilator, senza segno; None se non si sa.
    senza_taglio: un SEL dei bit bassi in cima (il taglio che Verilator fa all'indice) si guarda prima del taglio."""
    if not isinstance(n, dict):
        return None
    w = _larghezza_tipo(_tipo(per_indirizzo, n))
    tutto = (1 << w) - 1 if w else None
    t = n.get("type")
    figli = [(n.get(k) or [None])[0] for k in ("lhsp", "rhsp")]
    if t == "CONST":
        return _costante(n)
    sotto = (n.get("fromp") or [None])[0]
    if t == "SEL" and senza_taglio and _costante((n.get("lsbp") or [{}])[0]) == 0 and isinstance(sotto, dict) \
            and sotto.get("loc") == n.get("loc"):
        # taglio aggiunto da Verilator (stessa posizione del valore tagliato); `c[2:0]` scritto nel testo resta
        return _massimo(sotto, per_indirizzo)
    if t in ("EXTEND",):
        return _massimo(figli[0], per_indirizzo)
    if t == "CONCAT":
        a, b = (_massimo(x, per_indirizzo) for x in figli)
        wb = _larghezza_tipo(_tipo(per_indirizzo, figli[1])) if isinstance(figli[1], dict) else None
        r = None if a is None or b is None or wb is None else (a << wb) | b
    elif t in ("ADD", "MUL", "SHIFTL"):
        a, b = (_massimo(x, per_indirizzo) for x in figli)
        r = None if a is None or b is None else {"ADD": a + b, "MUL": a * b, "SHIFTL": a << min(b, 64)}[t]
    else:
        return tutto
    return None if r is None or tutto is None else min(r, tutto)


def _nodi(x):
    pila = [x]
    while pila:
        y = pila.pop()
        if isinstance(y, list):
            pila.extend(y)
        elif isinstance(y, dict):
            yield y
            pila.extend(v for v in y.values() if isinstance(v, (dict, list)))


def _conta_riferimenti(radice, salta=("INITIALSTATIC",)):
    """Riferimenti a variabili (VARREF, VARXREF) e chiamate (FUNCREF, TASKREF) sotto `radice`, saltando i
    sottoalberi dei tipi in `salta` (valori iniziali delle dichiarazioni). Ritorna (variabili, chiamate)."""
    var, chiam, pila = {}, {}, [radice]
    while pila:
        x = pila.pop()
        if isinstance(x, list):
            pila.extend(x)
        elif isinstance(x, dict):
            t = x.get("type")
            if t in salta:
                continue
            if t in ("VARREF", "VARXREF"):
                var[x.get("varp")] = var.get(x.get("varp"), 0) + 1
            elif t == "PIN" and x.get("modVarp"):
                # collegamento di una porta di un sotto-modulo: nomina la variabile del sotto-modulo solo con
                # `modVarp`, senza VARREF (revisori del codice N5, giro 1: porta di uscita scritta con `=` e
                # letta dal modulo padre, 5.061 differenze su 10.000 cicli)
                var[x.get("modVarp")] = var.get(x.get("modVarp"), 0) + 1
            elif t in ("FUNCREF", "TASKREF"):
                chiam[x.get("taskp")] = chiam.get(x.get("taskp"), 0) + 1
            pila.extend(v for v in x.values() if isinstance(v, (dict, list)))
    return var, chiam


def _bersagli(lato_sinistro):
    """Riferimenti (VARREF, VARXREF) che un assegnamento scrive: la variabile in fondo alle selezioni (SEL,
    ARRAYSEL, ...) e i pezzi di una concatenazione; non quelli dentro gli indici."""
    out, pila = [], [lato_sinistro]
    while pila:
        x = pila.pop()
        if isinstance(x, list):
            pila.extend(x)
        elif isinstance(x, dict):
            t = x.get("type")
            if t in ("VARREF", "VARXREF"):
                out.append(x)
            elif t in ("SEL", "ARRAYSEL", "ASSOCSEL", "WILDCARDSEL", "WORDSEL", "MEMBERSEL", "STRUCTSEL", "SLICESEL"):
                pila.append(x.get("fromp", []))
            elif t == "CONCAT":
                pila.extend([x.get("lhsp", []), x.get("rhsp", [])])
    return out


def bloccanti_letti_da_altri_blocchi(sempre, per_indirizzo, albero=None):
    """Q5 (controllo rovesciato, D7 del progetto N5, docs/rtl-fpga/n5-clock/PROGETTO-n5.md): una variabile scritta
    con `=` in un blocco con fronte, direttamente o in una funzione o task chiamati da lì, si accetta solo se nessun'altra
    parte del design la nomina (altri blocchi, fili, `always @*`, funzioni chiamate da altre parti, porte di
    sotto-moduli, uscite); i valori iniziali delle dichiarazioni non contano. Prima (revisore esterno giro 24) si
    fermava solo il caso "nominata in un altro blocco con fronte": il passo 1 di N5 ha trovato 5 forme accettate e
    sbagliate in silenzio (filo, always @*, funzione, porta di un sotto-modulo, function void; MISURATO,
    n5-clock/prova-divisore/controesempi/). L'ordine fra blocchi non è fissato dallo standard (IEEE 1800 §4.7)."""
    # blocco con fronte: il fronte può stare nella lista di sensibilità o nel corpo (`always begin @(posedge clk);
    # ... end`, `initial forever @(posedge clk) ...`: revisore esterno del codice N5, giro 3)
    con_fronte = [b for b in sempre
                  if any(x.get("type") == "SENITEM" and x.get("edgeType") in ("POS", "NEG", "BOTH")
                         for x in _nodi(b))]
    if albero is None:
        raise ErroreConversione("Q5: controllo senza l'albero di Verilator (errore interno)")
    tot_var, tot_chiam = _conta_riferimenti(albero)
    trovate = set()
    for b in con_fronte:
        # regione del blocco: le sue istruzioni più le funzioni e i task chiamati da lì (anche a catena)
        regione, funzioni, coda = [b.get("stmtsp", [])], [], [b.get("stmtsp", [])]
        while coda:
            _v, ch = _conta_riferimenti(coda.pop())
            for t in ch:
                f = per_indirizzo.get(t)
                if f is not None and all(f is not g for g in funzioni):
                    funzioni.append(f)
                    regione.append(f)
                    coda.append(f)
        in_var, in_chiam = _conta_riferimenti(regione)
        scritte = {}
        for parte in regione:
            locali = {x.get("addr") for x in _nodi(parte) if x.get("type") == "VAR"} \
                if isinstance(parte, dict) and parte.get("type") in ("FUNC", "TASK") else set()
            # scritta con `=` = ogni riferimento in scrittura (WR, RW) che non è il bersaglio di un `<=`
            # (ASSIGNDLY): anche gli argomenti `output`/`inout` di una funzione o task (VARREF WR sotto
            # TASKREF/ARG, revisore esterno del codice giro 2: 5.061 differenze su 10.000 cicli), `++`, `+=`, e un
            # `++` dentro l'indice di un `<=` (giro 3: `mm[k++] <= ...`)
            nonbloccanti = {id(y) for x in _nodi(parte) if x.get("type") == "ASSIGNDLY"
                            for y in _bersagli(x.get("lhsp", []))}
            # una scrittura dentro il lato sinistro di un assegnamento che non è il suo bersaglio (`mm[k++] <= ...`,
            # `mm[k++] = ...`): circt-verilog la traduce diversa da Verilator anche se k non esce dal blocco
            # (revisori del codice N5, giro 3: 6.320 differenze su 10.000 cicli)
            # lo stesso per l'espressione di un argomento di una funzione o task (`setv(mm[k++], v)` con un
            # argomento output: revisione gstack del codice N5, giro 4, 6.258 differenze su 10.000 cicli)
            for x in _nodi(parte):
                if x.get("type") in ("ASSIGN", "ASSIGNDLY", "ARG"):
                    sinistra = x.get("exprp", []) if x.get("type") == "ARG" else x.get("lhsp", [])
                    mie = {id(y) for y in _bersagli(sinistra)}
                    for y in _nodi(sinistra):
                        if y.get("type") in ("VARREF", "VARXREF") and y.get("access") in ("WR", "RW") \
                                and id(y) not in mie:
                            trovate.add(f"scrittura dentro il lato sinistro di un assegnamento o dentro un "
                                        f"argomento di una funzione (per esempio un `++` nell'indice) in un blocco "
                                        f"con fronte ({x.get('loc', '?')}): l'ordine delle scritture non è "
                                        f"tradotto come in Verilator (Q5)")
                            break
            for y in _nodi(parte):
                if y.get("type") in ("VARREF", "VARXREF") and y.get("access") in ("WR", "RW") \
                        and id(y) not in nonbloccanti and y.get("varp") not in locali:
                    scritte[y.get("varp")] = parte
        # una variabile scritta con `<=` e anche con `=` (o `++`, `+=`, argomento output) nello stesso blocco con
        # fronte: circt-verilog 1.165 perde il `<=`, Verilator e lo standard (IEEE 1800 §4.9.4) lo tengono
        # (revisore esterno del codice N5, giro 7: `r <= {r[0], a}; r = r + 1;` 7.510 differenze su 10.000 cicli)
        con_dly = {y.get("varp") for parte in regione for x in _nodi(parte) if x.get("type") == "ASSIGNDLY"
                   for y in _bersagli(x.get("lhsp", []))}
        for v in sorted(con_dly & set(scritte), key=str):
            var = per_indirizzo.get(v, {})
            trovate.add(f"variabile {var.get('origName', var.get('name', '?'))} scritta con `<=` e anche con `=` "
                        f"nello stesso blocco con fronte ({b.get('loc', '?')}): circt-verilog perde il `<=` (Q5)")
        for v in scritte:
            var = per_indirizzo.get(v, {})
            nome = var.get("origName", var.get("name", "?"))
            if tot_var.get(v, 0) > in_var.get(v, 0):
                trovate.add(f"variabile {nome} scritta con '=' in un blocco con fronte ({b.get('loc', '?')}) e "
                            f"nominata anche fuori da quel blocco (filo, altro blocco, always @*, funzione, porta, "
                            f"uscita): l'ordine fra i blocchi non è definito (Q5)")
            # una funzione o un task della regione che nomina v (la scrive o la legge) ed è chiamato anche da
            # fuori: v si vede fuori dal blocco attraverso la chiamata
            for f in funzioni:
                if _conta_riferimenti(f)[0].get(v, 0) and \
                        tot_chiam.get(f.get("addr"), 0) > in_chiam.get(f.get("addr"), 0):
                    trovate.add(f"variabile {nome} scritta con '=' in un blocco con fronte ({b.get('loc', '?')}) "
                                f"e nominata nella funzione o task {f.get('name', '?')} ({f.get('loc', '?')}), "
                                f"chiamata anche fuori da quel blocco (Q5)")
    return sorted(trovate)


def scritture_dentro_espressioni(albero):
    """Q5-quater (revisori del codice N5, giri 5 e 6, MISURATO): una scrittura fatta mentre si calcola
    un'espressione circt-verilog 1.165 la mette in un ordine diverso da Verilator. Si fermano, in qualsiasi parte del
    design (blocchi con fronte, `always @*`, `always_comb`, funzioni usate da un `assign`):
    - ogni assegnamento usato come espressione (EXPRSTMT: `a ^ (k += 1)`, `k++` dentro un'espressione): giro 5
      `mm[k] <= a ^ (k += 1'b1)` 4.938 differenze su 10.000 cicli; giro 6 `always @* w = t + (t += 1)` 10.000;
    - ogni funzione o task che scrive una variabile che non ha dichiarato dentro di sé (variabile del modulo o
      riferimento gerarchico): giro 6, `mm[k] <= g(a)` con `k = k + 1` dentro `g`, 4.994 differenze su 10.000."""
    trovate = set()
    for x in _nodi(albero):
        t = x.get("type")
        if t == "EXPRSTMT":
            trovate.add(f"assegnamento usato come espressione (per esempio `a ^ (k += 1)` o `k++` dentro "
                        f"un'espressione) ({x.get('loc', '?')}): l'ordine delle scritture non è tradotto come in "
                        f"Verilator (Q5)")
        elif t in ("FUNC", "TASK"):
            mie = {y.get("addr") for y in _nodi(x) if y.get("type") == "VAR"}
            for y in _nodi(x):
                if y.get("type") in ("VARREF", "VARXREF") and y.get("access") in ("WR", "RW") and \
                        (y.get("type") == "VARXREF" or y.get("varp") not in mie):
                    trovate.add(f"funzione o task {x.get('name', '?')} ({x.get('loc', '?')}) che scrive "
                                f"{y.get('name', '?')}, una variabile non sua: l'ordine fra la scrittura e le "
                                f"letture dell'istruzione che la chiama non è tradotto come in Verilator (Q5)")
                    break
    return sorted(trovate)


def incrementi_di_un_bit(albero, posizioni, per_indirizzo):
    """Q5-ter (revisione gstack del codice N5, giro 5, MISURATO): circt-verilog 1.165 toglie la scrittura di un `++`
    o `--` su un valore di 1 bit (`reg k; always @(posedge clk) k++;`: k resta fermo, Verilator lo fa cambiare a ogni
    fronte; 5.000 differenze su 10.000 cicli). Con `k = k + 1` o con 2 bit o più il risultato è giusto. Nell'albero
    finale di Verilator `k++` è già `k = k + 1`: si riconosce dalla posizione nel testo del nodo POSTINC (o PREINC,
    POSTDEC, PREDEC) dell'albero dopo V3LinkJump. Si ferma ogni assegnamento in quella posizione che scrive 1 bit,
    o una larghezza che non si sa, in qualsiasi parte del design."""
    trovate = set()
    if not posizioni:
        return []
    for x in _nodi(albero):
        if x.get("type") in ("ASSIGN", "ASSIGNDLY") and x.get("loc") in posizioni:
            bersaglio = (x.get("lhsp") or [None])[0]
            larghezza = _larghezza_tipo(_tipo(per_indirizzo, bersaglio)) if isinstance(bersaglio, dict) else None
            if larghezza is None or larghezza == 1:
                trovate.add(f"`++` o `--` su un valore di {larghezza or '?'} bit ({x.get('loc', '?')}): circt-verilog "
                            f"1.165 toglie la scrittura; scrivere `k = k + 1` (Q5)")
    return sorted(trovate)


def scritture_fuori_misura(selezioni, per_indirizzo):
    """H6-bis (revisore esterno giro 24, MISURATO): scrittura in un pezzo di un vettore con un indice variabile che
    può uscire dal vettore (`q[c] <= ...` con q di 8 bit e c di 4). Per lo standard (IEEE 1800 §11.5.1) non scrive
    niente; circt-verilog 1.165 porta l'indice all'ultimo bit, Verilator lo tronca (`c & 7`): tre risultati diversi.
    Verilator mostra l'indice già troncato (SEL dei bit bassi di un'espressione più larga): si guarda la larghezza
    prima del taglio. Si ferma se indice massimo + larghezza scritta supera il vettore, o se non si sa."""
    trovate = {}
    for sel in selezioni:
        indice = (sel.get("lsbp") or [None])[0]
        da = (sel.get("fromp") or [None])[0]
        if not isinstance(indice, dict) or indice.get("type") == "CONST":
            continue
        massimo = _massimo(indice, per_indirizzo, senza_taglio=True)
        w_da = _larghezza_tipo(_tipo(per_indirizzo, da)) if isinstance(da, dict) else None
        scritti = sel.get("widthConst")
        if massimo is None or w_da is None or not isinstance(scritti, int) or massimo + scritti > w_da:
            trovate[str(sel.get("loc", "?"))] = (f"scrittura con indice variabile fuori misura, H6-bis "
                                                f"({sel.get('loc', '?')}): indice fino a {massimo}, {scritti} bit "
                                                f"scritti, vettore di {w_da} bit")
    return [trovate[k] for k in sorted(trovate)]


def estensioni_con_zeri_di_valori_con_segno(albero):
    """Q2g, regola generale (revisore esterno giro 23): nell'albero di Verilator subito dopo V3Width, un EXTEND
    (estensione con zeri) il cui figlio ha il segno è un valore con segno in un contesto senza segno (IEEE 1800
    §11.8.1). circt-verilog 1.165 estende i valori con segno con il segno anche lì (MISURATO: variabili, `$signed`,
    letterali `4'shD`, parametri e localparam con segno), quindi ogni caso ferma la conversione. Prudente: se
    circt-verilog in qualche caso lo facesse giusto, la conversione si ferma lo stesso."""
    per_indirizzo = {}
    pila = [albero]
    while pila:
        n = pila.pop()
        if isinstance(n, list):
            pila.extend(n)
        elif isinstance(n, dict):
            if "addr" in n:
                per_indirizzo[n["addr"]] = n
            pila.extend(v for v in n.values() if isinstance(v, (dict, list)))
    trovate = {}
    for n in per_indirizzo.values():
        if n.get("type") != "EXTEND":
            continue
        figlio = (n.get("lhsp") or [None])[0]
        if isinstance(figlio, dict) and _tipo(per_indirizzo, figlio).get("signed"):
            m = re.match(r"[a-z]+,(\d+):(\d+),", str(n.get("loc", "")))
            chiave = (int(m.group(1)), int(m.group(2))) if m else (0, 0)
            trovate[chiave] = (f"riga {chiave[0]} colonna {chiave[1]}: valore con segno ({figlio.get('type')} "
                               f"{figlio.get('name', '')}) esteso con zeri da Verilator, con il segno da circt-verilog")
    return [trovate[k] for k in sorted(trovate)]


_LARGHEZZA_PAROLA = {"integer": 32, "int": 32, "shortint": 16, "longint": 64, "byte": 8, "bit": 1, "logic": 1,
                     "reg": 1}


def _tipo(per_indirizzo, n):
    tipo = per_indirizzo.get((n or {}).get("dtypep"), {})
    while tipo.get("type") in ("REFDTYPE", "TYPEDEFDTYPE") and tipo.get("refDTypep") in per_indirizzo:
        tipo = per_indirizzo[tipo["refDTypep"]]
    return tipo


def _larghezza_tipo(tipo):
    """Larghezza di un tipo base di Verilator (None se non si sa: tipi composti)."""
    if tipo.get("type") != "BASICDTYPE":
        return None
    m = re.fullmatch(r"(-?\d+):(-?\d+)", str(tipo.get("range", "")))
    if m:
        return abs(int(m.group(1)) - int(m.group(2))) + 1
    return _LARGHEZZA_PAROLA.get(tipo.get("keyword"))


def porte_con_segno_di_larghezza_diversa(pin, per_indirizzo):
    """Q2g sulle porte (revisore esterno giro 22, MISURATO): un'uscita con segno di un sottomodulo collegata a un filo
    più largo circt-verilog 1.165 la estende con zeri, Verilator e lo standard (IEEE 1800 §23.3.3: la connessione è un
    assegnamento continuo) con il segno; Verilator lo fa dopo `--json-only`, quindi il confronto delle posizioni non
    lo vede. Regola prudente: ogni connessione di porta in cui la parte che dà il valore (la porta per un'uscita,
    l'espressione per un ingresso) ha il segno e la larghezza è diversa, o non si sa, ferma la conversione."""
    trovate = []
    for n in pin:
        var = per_indirizzo.get(n.get("modVarp"), {})
        espr = (n.get("exprp") or [None])[0]
        if not var or not isinstance(espr, dict):
            continue
        t_porta, t_espr = _tipo(per_indirizzo, var), _tipo(per_indirizzo, espr)
        uscita = var.get("direction") != "INPUT"
        sorgente = t_porta if uscita else t_espr
        if not sorgente.get("signed"):
            continue
        w_porta, w_espr = _larghezza_tipo(t_porta), _larghezza_tipo(t_espr)
        if w_porta is None or w_espr is None or w_porta != w_espr:
            trovate.append(f"porta {var.get('origName', var.get('name'))} ({n.get('loc', '?')}): con segno, "
                           f"{w_porta} bit collegata a {w_espr} bit")
    return trovate


def _riferimenti(n):
    """Quante volte il nodo (albero JSON di Verilator) nomina ogni variabile, anche con un nome gerarchico
    (VARXREF): dizionario indirizzo -> conteggio. Senza ricorsione (Q2f)."""
    conti, pila = {}, [n]
    while pila:
        x = pila.pop()
        if isinstance(x, list):
            pila.extend(x)
        elif isinstance(x, dict):
            if x.get("type") in ("VARREF", "VARXREF"):
                conti[x.get("varp")] = conti.get(x.get("varp"), 0) + 1
            pila.extend(v for v in x.values() if isinstance(v, (dict, list)))
    return conti


def _scritta_tutta_per_prima(blocco, indirizzo, per_istruzione):
    """Q2e: unica forma permessa per una locale statica senza valore iniziale. La prima istruzione del blocco che la
    nomina (al primo livello, saltando l'inizializzazione statica aggiunta da Verilator) è un assegnamento bloccante
    di tutta la variabile che a destra non la legge. Così non porta valori tra due attivazioni. Q2e-bis: se quella
    istruzione è un `begin ... end`, la regola vale dentro. `per_istruzione`: conteggi già fatti, per id del nodo."""
    def conti(x):
        if id(x) not in per_istruzione:
            per_istruzione[id(x)] = _riferimenti(x)
        return per_istruzione[id(x)]

    while True:
        for ist in blocco.get("stmtsp", []):
            if not isinstance(ist, dict) or ist.get("type") in ("VAR", "INITIALSTATICSTMT"):
                continue
            if not conti(ist).get(indirizzo):
                continue
            if ist.get("type") == "BEGIN":  # Q2e-bis: begin ... end (corpo delle funzioni Verilog-2001)
                blocco = ist
                break
            sinistra = ist.get("lhsp", [])
            return (ist.get("type") == "ASSIGN" and len(sinistra) == 1 and sinistra[0].get("type") == "VARREF"
                    and sinistra[0].get("varp") == indirizzo
                    and not _riferimenti(ist.get("rhsp", [])).get(indirizzo))
        else:
            return True


class _NonSicuro(Exception):
    pass


def _ritorno_sempre_scritto(funzione):
    """Q2e-ter (revisore esterno giro 24, MISURATO): in una funzione statica il valore di ritorno è una variabile
    statica (IEEE 1800 §13.4.2): se una strada non lo scrive, la funzione rende il valore della chiamata prima
    (Verilator), mentre circt-verilog 1.165 rende 0. Si accetta solo se su ogni strada il valore di ritorno è scritto
    tutto (assegnamento bloccante della variabile intera) prima di ogni lettura, di ogni scrittura parziale e di ogni
    uscita (`return`). Tutto quello che non si sa leggere (cicli, case, ...) che lo nomina prima di essere scritto
    ferma la conversione."""
    ritorno = next((v.get("addr") for v in funzione.get("fvarp", []) + funzione.get("stmtsp", [])
                    if isinstance(v, dict) and v.get("type") == "VAR" and v.get("isFuncReturn")), None)
    if ritorno is None:
        return True

    def nomina(x):
        return bool(_riferimenti(x).get(ritorno))

    def ha_uscita(x):
        pila = [x]
        while pila:
            y = pila.pop()
            if isinstance(y, list):
                pila.extend(y)
            elif isinstance(y, dict):
                if y.get("type") == "JUMPGO":
                    return True
                pila.extend(v for v in y.values() if isinstance(v, (dict, list)))
        return False

    def scrive(x):
        pila = [x]
        while pila:
            y = pila.pop()
            if isinstance(y, list):
                pila.extend(y)
            elif isinstance(y, dict):
                if y.get("type") in ("ASSIGN", "ASSIGNDLY") and _riferimenti(y.get("lhsp", [])).get(ritorno):
                    return True
                pila.extend(v for v in y.values() if isinstance(v, (dict, list)))
        return False

    def unisci(a, b):
        if a == "uscito":
            return b
        if b == "uscito":
            return a
        return a if a == b else "forse"

    def stato_dopo(istruzioni, stato):
        # stato: "no" (mai scritto), "forse" (scritto su qualche strada), "si" (scritto su ogni strada), "uscito"
        for ist in istruzioni:
            if not isinstance(ist, dict) or ist.get("type") == "VAR":
                continue
            t = ist.get("type")
            if t == "JUMPGO":
                if stato != "si":
                    raise _NonSicuro()
                return "uscito"
            if not nomina(ist) and not ha_uscita(ist):
                continue
            sinistra = ist.get("lhsp", [])
            if t == "ASSIGN" and len(sinistra) == 1 and sinistra[0].get("type") == "VARREF" \
                    and sinistra[0].get("varp") == ritorno:
                if nomina(ist.get("rhsp", [])) and stato != "si":
                    raise _NonSicuro()
                stato = "si"
            elif t in ("BEGIN", "JUMPBLOCK"):
                dentro = stato_dopo(ist.get("stmtsp", []), stato)
                # un `return` esce dal JUMPBLOCK con il valore già scritto (controllato al JUMPGO)
                stato = "si" if dentro == "uscito" and t == "JUMPBLOCK" else dentro
                if stato == "uscito":
                    return stato
            elif t == "IF":
                if nomina(ist.get("condp", [])) and stato != "si":
                    raise _NonSicuro()
                stato = unisci(stato_dopo(ist.get("thensp", []), stato), stato_dopo(ist.get("elsesp", []), stato))
                if stato == "uscito":
                    return stato
            elif stato == "si" and not scrive(ist) and not ha_uscita(ist):
                continue  # solo letture, dopo la scrittura intera
            else:
                raise _NonSicuro()
        return stato

    try:
        return stato_dopo(funzione.get("stmtsp", []), "no") in ("si", "uscito")
    except _NonSicuro:
        return False


def _ha_ciclo(succ):
    """Ricerca in profondità senza ricorsione: c'è un arco verso un blocco ancora aperto?"""
    stato = {}
    for radice in succ:
        if radice in stato:
            continue
        stato[radice] = 1
        pila = [(radice, iter(succ.get(radice, ())))]
        while pila:
            b, figli = pila[-1]
            for s in figli:
                if stato.get(s) == 1:
                    return True
                if s not in stato:
                    stato[s] = 1
                    pila.append((s, iter(succ.get(s, ()))))
                    break
            else:
                stato[b] = 2
                pila.pop()
    return False


def processi_con_ciclo(testo):
    """Q4: `llhd-deseq` di CIRCT 1.165 sbaglia i processi con un ciclo interno (MISURATO, revisore giro 6). Il testo è
    quello stampato da circt-verilog con --mlir-print-ir-before=llhd-deseq: per ogni llhd.process si costruisce il
    grafo dei blocchi (salti cf.br, cf.cond_br, cf.switch; i salti di llhd.wait non contano) e si cerca un ciclo.
    Ritorna la posizione nel sorgente di ogni processo con un ciclo."""
    trovati, i = [], 0
    # le stringhe (nomi, posizioni nel sorgente) possono contenere { } e ^: si tolgono prima di contare
    # forma generica di MLIR ("llhd.process"(), "cf.br"()[^bb1]), stampata da circt-opt: nomi senza virgolette
    testo = re.sub(r'"((?:llhd|cf|scf)\.\w+)"', r'\1', testo)
    righe = [re.sub(r'"(?:[^"\\]|\\.)*"', '""', r) for r in testo.split("\n")]
    originali = testo.split("\n")
    # un'operazione su più righe (cf.switch stampa i casi sotto): si unisce finché le [ ] si chiudono (Q2f)
    k = 0
    while k < len(righe):
        while righe[k].count("[") > righe[k].count("]") and k + 1 < len(righe):
            righe[k] += " " + righe.pop(k + 1)
            originali[k] += " " + originali.pop(k + 1)
        k += 1
    while i < len(righe):
        if not re.search(r'(^|=)\s*llhd\.process\b', righe[i]):
            i += 1
            continue
        profondita, j, blocco, succ = righe[i].count("{") - righe[i].count("}"), i + 1, "^inizio", {"^inizio": set()}
        while j < len(righe) and profondita > 0:
            r = righe[j]
            profondita += r.count("{") - r.count("}")
            j += 1
            m = re.match(r'\s*(\^\w+)', r)
            if m:
                blocco = m.group(1)
                succ.setdefault(blocco, set())
            elif re.search(r'\b(cf\.br|cf\.cond_br|cf\.switch)\b', r):
                succ[blocco] |= set(re.findall(r'\^\w+', r))
            elif re.search(r'\b(scf\.for|scf\.while)\b', r):
                succ[blocco].add(blocco)
        if _ha_ciclo(succ):
            m = re.search(r'loc\((.*)\)\s*$', originali[j - 1])
            trovati.append(m.group(1) if m else f"processo alla riga {i + 1} della stampa")
        i = j
    return trovati


_ALIAS_LOC = re.compile(r'^(#loc\d*) = loc\((.*)\)\s*$', re.M)
_ESTENSIONE_MOORE = re.compile(r'= moore\.(sext|zext) [^\n]*?loc\((#loc\d*|"[^\n]*?)\)\s*$', re.M)
_POSIZIONE = re.compile(r'^"[^"]*":(\d+):(\d+)(?: to [^"]*)?$')


def estensioni_diverse_da_verilator(moore, estensioni, righe_in_piu):
    """Q2g: circt-verilog 1.165 estende con il segno un operando con segno anche quando l'espressione è senza segno
    (IEEE 1800 11.8.1: lì va esteso con zeri; MISURATO: `$signed(a4) + b8`, `sa4 & b8`, `c ? sa4 : b8` danno un
    valore diverso da Verilator). Controllo per posizione nel testo: ogni moore.sext deve stare dove Verilator fa
    EXTENDS (e non EXTEND); ogni moore.zext non deve stare dove Verilator fa solo EXTENDS. Un'estensione di CIRCT
    senza posizione leggibile, o in una posizione dove Verilator non estende, si conta come diversa: la conversione
    si ferma (mai un risultato sbagliato in silenzio)."""
    alias = {m.group(1): m.group(2) for m in _ALIAS_LOC.finditer(moore)}
    diverse = {}
    for m in _ESTENSIONE_MOORE.finditer(moore):
        op, loc = m.group(1), m.group(2)
        loc = alias.get(loc, loc)
        p = _POSIZIONE.match(loc)
        if not p:
            if op == "sext":
                diverse[(0, 0, loc)] = f"moore.sext senza posizione leggibile ({loc[:80]})"
            continue
        riga, colonna = int(p.group(1)) - righe_in_piu, int(p.group(2))
        tipi = estensioni.get((riga, colonna), set())
        if op == "sext" and tipi != {"EXTENDS"}:
            diverse[(riga, colonna, "")] = (f"riga {riga} colonna {colonna}: circt-verilog estende con il segno, "
                                            f"Verilator {'con zeri' if 'EXTEND' in tipi else 'non estende lì'}")
        elif op == "zext" and tipi == {"EXTENDS"}:
            diverse[(riga, colonna, "")] = f"riga {riga} colonna {colonna}: circt-verilog estende con zeri, Verilator con il segno"
    return [diverse[k] for k in sorted(diverse)]


def mlir_da_verilog(file_v, top, definizioni=()):
    trovati, estensioni, senza_iniziale = valori_iniziali_non_supportati(file_v, top, definizioni)
    if estensioni:
        raise ErroreConversione(
            f"costrutto che circt-verilog 1.165 traduce in modo diverso da Verilator e dallo standard "
            f"({'; '.join(estensioni[:10])}; righe del testo dopo il preprocessore). Per un valore con segno: "
            f"scrivere l'estensione a mano, per esempio {{{{4{{a[3]}}}}, a}} o {{4'b0, a}} (Q2g); per una scrittura "
            f"fuori misura: restringere l'indice (H6-bis)")
    if trovati:
        raise ErroreConversione(
            f"stato iniziale o stato locale che circt-verilog perderebbe: {'; '.join(trovati)}. Spostarlo su un "
            f"registro semplice nel corpo del modulo, o in un blocco initial (Q2, Q2e)")
    comando = [_strumento("circt-verilog"), "--ir-hw", "--mlir-print-debuginfo", "--mlir-print-ir-before=llhd-deseq",
               f"--top={top}"]
    mappa, risultato = {}, None
    if senza_iniziale and senza_iniziale["azzerare"]:
        # giro 10: copie dei file del design con 0 nei registri semplici senza valore iniziale (stesse righe, stesso
        # nome di file); le posizioni del MLIR si riportano subito ai file veri (posizioni_vere), così D2/D6 e i nomi
        # (_nome_da_loc) leggono i file veri.
        # Giro 14 (revisori del giro 13; decisione di Mirco del 22/12, "Correggo alla radice"): la posizione della
        # dichiarazione viene dall'albero di Verilator, ma le copie le legge circt-verilog con il suo preprocessore
        # (`ifdef VERILATOR`, `line, macro su più righe: lo 0 finiva in un altro posto). Dopo ogni conversione si
        # controlla nel testo di circt-verilog stesso che ogni 0 sia arrivato al suo registro (zeri_arrivati); le
        # voci il cui 0 non è arrivato tornano alla sonda e le copie si rifanno senza di loro; se lo 0 è finito su
        # un'altra variabile, o le voci non si stabilizzano, si rifà tutto senza copie.
        base_candidati = list(senza_iniziale["candidati"])
        azzerare, non_arrivati = list(senza_iniziale["azzerare"]), []
        for _giro in range(3):
            copie, azzerati, mancati, mappa_giro = copie_con_zeri(azzerare, file_v, top, definizioni)
            if not azzerati:
                break
            try:
                # giro 11: le copie con gli zeri possono non piacere a circt-verilog anche se il design è giusto:
                # si rifà senza copie (sotto), e le voci tornano alla sonda (registri_diversi_da_zero)
                hw_c, prima_c = _esegui([*comando, *_argomenti_circt_verilog(file_v, definizioni)[:-len(file_v)],
                                         *copie], con_stderr=True)
            except ErroreConversione:
                break
            prima_c = posizioni_vere(prima_c, mappa_giro)
            mancanti, altrove = zeri_arrivati(prima_c, [(v, 0) for v in azzerati], senza_iniziale["moduli"])
            if altrove:
                break
            if not mancanti:
                risultato = (posizioni_vere(hw_c, mappa_giro), prima_c)
                mappa = mappa_giro
                senza_iniziale["azzerati"] = azzerati
                senza_iniziale["candidati"] = base_candidati + non_arrivati + mancati
                break
            non_arrivati += mancanti
            azzerare = [v for v in azzerare if not any(v is m for m in mancanti)]
        if risultato is None:
            # (se circt-verilog rifiuta anche i file veri, il messaggio è quello dei file veri)
            senza_iniziale["azzerati"] = []
            senza_iniziale["candidati"] = base_candidati + list(senza_iniziale["azzerare"])
    if risultato is None:
        mappa = {}
        risultato = _esegui([*comando, *_argomenti_circt_verilog(file_v, definizioni)], con_stderr=True)
    hw, prima_di_deseq = risultato
    _ferma_se_cicli(prima_di_deseq)
    pulito, tolte = togli_coroutine_vuote(hw)
    # circt-opt ripassa llhd-deseq sui processi rimasti: stesso controllo dei cicli (Q2f)
    generico, prima_di_deseq = _esegui([_strumento("circt-opt"), *PASSI_CIRCT_OPT, "--mlir-print-op-generic",
                                        "--mlir-print-debuginfo", "--mlir-print-ir-before=llhd-deseq"], pulito,
                                       con_stderr=True)
    _ferma_se_cicli(prima_di_deseq)
    if senza_iniziale and (senza_iniziale["array"] or senza_iniziale["candidati"]):
        moduli = _moduli_hw(_hw_per_moduli(pulito))
        tolte_mem = memorie_tolte(senza_iniziale, moduli, pulito)
        if tolte_mem:
            raise ErroreConversione(
                f"costrutto che circt-verilog 1.165 traduce in modo diverso da Verilator e dallo standard (memoria "
                f"senza valore iniziale che circt-verilog non tiene come memoria: {'; '.join(tolte_mem[:10])}): "
                f"circt-verilog la sostituisce in tutto o in parte con costanti anche prima della prima scrittura, "
                f"dove Verilator dà X; scrivere gli elementi costanti in registri semplici, o dare un reset (Q5)")
        spariti = registri_diversi_da_zero(senza_iniziale, moduli, top)
        if spariti:
            raise ErroreConversione(
                f"costrutto che circt-verilog 1.165 traduce in modo diverso da Verilator e dallo standard (registro "
                f"senza valore iniziale tolto da circt-verilog: {'; '.join(spariti[:10])}): circt-verilog lo "
                f"sostituisce con una costante (il valore di reset o l'unico valore scritto) anche prima della prima "
                f"scrittura, dove Verilator dà X; dare un valore iniziale nella dichiarazione (per un array packed o "
                f"una struct: scriverlo come vettore di bit con un valore iniziale) (Q5)")
    return generico, {"chiamate_vuote_tolte": tolte}


_TIPI_REGISTRO = ("BASICDTYPE", "ENUMDTYPE", "PACKARRAYDTYPE", "STRUCTDTYPE", "UNIONDTYPE")


def _nomi_moduli(albero):
    return {x.get("origName", x.get("name")) for x in _nodi(albero) if x.get("type") == "MODULE"}


def _contesto(albero):
    """Blocchi always/initial con il loro modulo, e per ogni variabile del modulo (anche dentro un blocco generate)
    (modulo, prefisso del blocco generate come lo scrive circt-verilog: `f[0]` di Verilator diventa `f_0.`)."""
    blocchi, variabili = [], {}
    pila = [(albero, None, "", None)]
    while pila:
        n, modulo, prefisso, genitore = pila.pop()
        if isinstance(n, list):
            pila.extend((x, modulo, prefisso, genitore) for x in n)
            continue
        if not isinstance(n, dict):
            continue
        t = n.get("type")
        if t == "MODULE":
            modulo, prefisso = n.get("origName", n.get("name")), ""
        elif t == "GENBLOCK":
            prefisso += re.sub(r"\[(\d+)\]", r"_\1", str(n.get("name", ""))) + "."
        elif t in ("ALWAYS", "INITIAL") and modulo is not None:
            blocchi.append((n, modulo))
        elif t == "VAR" and genitore in ("MODULE", "GENBLOCK") and modulo is not None:
            variabili[n.get("addr")] = (modulo, prefisso)
        for v in n.values():
            if isinstance(v, (dict, list)):
                pila.append((v, modulo, prefisso, t))
    return blocchi, variabili


def _scritture(albero):
    """{indirizzo della variabile: insieme di "fronte"/"altro"}: dove la variabile è scritta (VARREF o VARXREF in
    scrittura, anche come argomento `output` di una funzione o task). "fronte": dentro un blocco always/initial con un
    fronte (nella lista di sensibilità o nel corpo), con anche "fronte_ff" se il blocco è `always_ff`; "altro": in ogni
    altro posto (always senza fronte, `always @*`,
    assegnamento continuo, che Verilator mette in un ALWAYS senza lista, initial senza fronte, corpo di una funzione)."""
    dove = {}
    pila = [(albero, None)]
    while pila:
        n, ctx = pila.pop()
        if isinstance(n, list):
            pila.extend((x, ctx) for x in n)
            continue
        if not isinstance(n, dict):
            continue
        t = n.get("type")
        if t in ("ALWAYS", "INITIAL"):
            ctx = "fronte" if any(x.get("type") == "SENITEM" and x.get("edgeType") in ("POS", "NEG", "BOTH")
                                  for x in _nodi(n)) else "altro"
            if ctx == "fronte" and n.get("keyword") == "always_ff":
                ctx = "fronte_ff"
        elif t in ("FUNC", "TASK", "INITIALSTATIC"):
            ctx = "altro"
        if t in ("VARREF", "VARXREF") and str(n.get("access", "")) in ("WR", "RW"):
            dove.setdefault(n.get("varp"), set()).update({ctx or "altro"} | ({"fronte"} if ctx == "fronte_ff" else set()))
        for v in n.values():
            if isinstance(v, (dict, list)):
                pila.append((v, ctx))
    return dove


def stato_senza_iniziale(albero, per_indirizzo):
    """Q5-quinquies (revisori del codice N5, giri 5, 8 e 9, prova a caso, MISURATO): stato senza valore iniziale
    nella dichiarazione. circt-verilog 1.165 toglie un registro senza valore iniziale che può valere solo una
    costante o tenere se stesso (`if (c) q <= 4;`, `if (r) q <= 3; else q <= q;` con reset asincrono, `if (c) t = 4;`
    con t letta al fronte dopo, `if (c) setv(t, 4)`) e mette la costante anche prima della prima scrittura, dove
    Verilator dà X (0 nella copia 0). Dal giro 10 (decisione di Mirco del 20/12): invece di cercare le forme, il
    convertitore scrive il valore 0 (come la copia 0 di Verilator) in ogni registro semplice senza valore iniziale;
    con un valore iniziale circt-verilog tiene il registro, o lo sostituisce con il valore iniziale, che è 0
    (MISURATO). Restituisce un dizionario:
    - "azzerare": variabili del modulo (anche in un blocco generate, anche porte) di tipo intero o enum, senza valore
      iniziale, scritte in un blocco con fronte e in nessun altro posto: si dà loro 0 (testo_con_valori_iniziali);
    - "candidati": le altre variabili del modulo senza valore iniziale scritte in un blocco con fronte, di tipo
      intero, enum o packed (tipi packed, o scritte anche fuori da un blocco con fronte): controllo sul testo MLIR,
      registri_diversi_da_zero;
    - "array": array unpacked del modulo senza valore iniziale scritti in un blocco con fronte (memorie): per un array
      il valore iniziale non si può dare (circt-verilog lo perde, MISURATO), si controlla che circt-verilog lo tenga
      (memorie_tolte);
    - "interfacce": variabili di una interface senza valore iniziale scritte in un blocco con fronte: si fermano
      (circt-verilog le toglie come i registri, rilievo del giro 9, e non tiene il valore iniziale di una variabile di
      interface, Q2d)."""
    _blocchi, variabili = _contesto(albero)
    scritte = _scritture(albero)
    risultato = {"azzerare": [], "candidati": [], "array": [], "interfacce": []}
    visti = set()
    for n in _nodi(albero):
        if n.get("type") != "VAR" or n.get("addr") in visti:
            continue
        visti.add(n.get("addr"))
        w = scritte.get(n.get("addr"), set())
        if "fronte" not in w or n.get("hasUserInit") or str(n.get("name", "")).startswith("__V") \
                or n.get("varType") not in ("VAR", "PORT"):
            # __V...: variabili fatte da Verilator, non nel testo
            continue
        nome = n.get("origName", n.get("name", "?"))
        tipo = _tipo(per_indirizzo, n).get("type")
        if n.get("addr") not in variabili:
            if n.get("varType") == "VAR" and _nel_tipo(albero, n.get("addr")) == "IFACE":
                risultato["interfacce"].append(f"{nome} ({n.get('loc', '?')})")
            continue
        modulo, prefisso = variabili[n["addr"]]
        voce = {"modulo": modulo, "nome": prefisso + nome, "testo": nome, "loc": n.get("loc", "?"), "tipo": tipo,
                "modo": "initial"}
        if tipo == "UNPACKARRAYDTYPE":
            voce["elementi"] = _elementi(per_indirizzo, n)
            risultato["array"].append(voce)
        elif tipo in ("BASICDTYPE", "ENUMDTYPE") and w <= {"fronte", "fronte_ff"}:
            if "fronte_ff" not in w:
                # `initial NOME = 0;` dopo la dichiarazione (anche per le porte: Q2d, circt-verilog perde il valore
                # iniziale nella dichiarazione di una porta)
                risultato["azzerare"].append(voce)
            elif n.get("varType") == "VAR" and tipo == "BASICDTYPE":
                # `always_ff` vieta l'initial: valore nella dichiarazione
                voce["modo"] = "dichiarazione"
                risultato["azzerare"].append(voce)
            else:
                # porta o enum scritti da `always_ff`: resta al controllo sul testo MLIR
                risultato["candidati"].append(voce)
        elif tipo in _TIPI_REGISTRO:
            risultato["candidati"].append(voce)
    for k in risultato:
        if k != "interfacce":
            risultato[k].sort(key=lambda v: (v["modulo"], v["nome"], str(v["loc"])))
    return risultato


def _elementi(per_indirizzo, var):
    """Numero di elementi di un array unpacked (prodotto delle dimensioni unpacked), None se non si legge."""
    tipo, n = _tipo(per_indirizzo, var), 1
    while tipo.get("type") == "UNPACKARRAYDTYPE":
        m = re.fullmatch(r"\[(-?\d+):(-?\d+)\]", str(tipo.get("declRange", "")))
        if not m:
            return None
        n *= abs(int(m.group(1)) - int(m.group(2))) + 1
        tipo = per_indirizzo.get(tipo.get("refDTypep"), {})
        while tipo.get("type") in ("REFDTYPE", "TYPEDEFDTYPE") and tipo.get("refDTypep") in per_indirizzo:
            tipo = per_indirizzo[tipo["refDTypep"]]
    return n


def _nel_tipo(albero, indirizzo):
    """Tipo del contenitore (MODULE, IFACE, ...) della variabile con questo indirizzo."""
    pila = [(albero, None)]
    while pila:
        n, cont = pila.pop()
        if isinstance(n, list):
            pila.extend((x, cont) for x in n)
            continue
        if not isinstance(n, dict):
            continue
        if n.get("type") in ("MODULE", "IFACE", "PACKAGE"):
            cont = n.get("type")
        if n.get("type") == "VAR" and n.get("addr") == indirizzo:
            return cont
        for v in n.values():
            if isinstance(v, (dict, list)):
                pila.append((v, cont))
    return None


def testo_pulito(testo):
    """Il testo con commenti (`//`, `/* */`), contenuto delle stringhe e identificatori con escape (`\\nome`, fino
    allo spazio) sostituiti da spazi, con le stesse righe e le stesse colonne (giro 11: un `;` o un nome dentro un
    commento, o un `//` dentro un identificatore con escape, ingannavano la ricerca sul testo)."""
    out, i, n = list(testo), 0, len(testo)

    def spazi(a, b):
        for k in range(a, b):
            if out[k] != "\n":
                out[k] = " "
    while i < n:
        if testo.startswith("//", i):
            j = testo.find("\n", i)
            j = n if j < 0 else j
            spazi(i, j)
            i = j
        elif testo.startswith("/*", i):
            j = testo.find("*/", i + 2)
            j = n if j < 0 else j + 2
            spazi(i, j)
            i = j
        elif testo[i] == '"':
            j = i + 1
            while j < n and testo[j] not in '"\n':
                j += 2 if testo[j] == "\\" else 1
            spazi(i + 1, min(j, n))
            i = j + 1
        elif testo[i] == "\\":
            j = i + 1
            while j < n and not testo[j].isspace():
                j += 1
            spazi(i + 1, j)
            i = j
        else:
            i += 1
    return "".join(out)


def colonna_del_nome(riga, pulita, colonna, nome):
    """Colonna (da 0, in caratteri) del nome dichiarato sulla riga, partendo dalla colonna data da Verilator
    (da 0), o None. La colonna di Verilator è giusta solo se prima di lei sulla riga non c'è niente che il
    preprocessore cambia (commento, stringa, identificatore con escape, macro: Verilator conta un commento `/* */`
    come una colonna sola, MISURATO dai revisori del giro 11); altrimenti None (lo 0 non si scrive e resta la sonda).
    Giro 12: cercare il nome nella riga pulita quando la colonna non si può usare era sbagliato (con un identificatore
    con escape `\\u ` o un nome dato da una macro la dichiarazione non c'è alla lettera, e lo 0 andava su un'altra `u`
    della riga); tolto per decisione di Mirco del 21/12 ("Torno al ripiego del giro 11"). Il nome deve essere un
    identificatore semplice, intero (non parte di un altro)."""
    if not re.fullmatch(r"[A-Za-z_][\w$]*", nome or ""):
        return None

    def intero(c):
        return (c >= 0 and pulita[c:c + len(nome)] == nome and not re.match(r"[\w$\\]", pulita[c - 1:c] if c else "")
                and not re.match(r"[\w$]", pulita[c + len(nome):c + len(nome) + 1]))
    if colonna is not None and colonna <= len(riga) and riga[:colonna] == pulita[:colonna] \
            and "`" not in riga[:colonna] and intero(colonna):
        return colonna
    return None


def _inserisci_iniziali(testo, coppie):
    """Il testo con un valore iniziale per ogni (voce, valore), sulla stessa riga della dichiarazione (i numeri di
    riga non cambiano). Il valore si scrive come numero per un tipo intero (vale anche in Verilog 2005) e con una
    conversione `type(NOME)'(v)` per gli altri tipi (enum, packed). Il nome si trova con colonna_del_nome e la
    fine della dichiarazione con _fine_istruzione, tutti e due sul testo pulito (testo_pulito: commenti, stringhe e
    identificatori con escape tolti, stesse colonne). Due modi (voce["modo"]); se la stessa dichiarazione ha voci
    nei due modi (modulo usato con parametri diversi), vale "dichiarazione" per tutte:
    - "dichiarazione": ` = v` subito dopo il nome nella dichiarazione (variabile del modulo; vale anche con
      `always_ff`, che vieta ogni altro processo che scrive la variabile); il nome deve essere seguito da `,`, `;` o
      `)`;
    - "initial" (porte, enum, sonde): `initial NOME = v;` dopo la fine della dichiarazione, o dell'intestazione del
      modulo per una porta ANSI (dopo `timeunit`/`timeprecision` se ci sono); con una direttiva o una macro
      (`` ` ``) in mezzo la voce non si inserisce.
    Restituisce (testo nuovo, voci inserite, voci non inserite: nome non trovato o forma non prevista, inserimenti:
    [(riga da 0, colonna da 0 in caratteri, testo)])."""
    righe = testo.split("\n")
    pulite = testo_pulito(testo).split("\n")
    trovate = []
    fatte, mancate, punti = [], [], []
    for c, valore in coppie:
        m = re.fullmatch(r"[a-z]+,(\d+):(\d+),\d+:\d+", str(c["loc"]))
        r, col = (int(m.group(1)) - 1, int(m.group(2)) - 1) if m else (len(righe), 0)
        col = colonna_del_nome(righe[r], pulite[r], col, c["testo"]) if r < len(righe) else None
        if col is None:
            mancate.append(c)
            continue
        trovate.append((c, valore, r, col))
    dichiarazione = {(r, col) for c, _v, r, col in trovate if c.get("modo") == "dichiarazione"}
    for c, valore, r, col in trovate:
        espr = str(valore) if c.get("tipo") == "BASICDTYPE" else f"type({c['testo']})'({valore})"
        cc = col + len(c["testo"])
        if (r, col) in dichiarazione:
            if not re.match(r"\s*[,;)]", pulite[r][cc:]):
                mancate.append(c)
                continue
            punti.append((r, cc, f" = {espr}"))
            fatte.append(c)
            continue
        fine = _fine_istruzione(pulite, r, cc)
        if fine is None:
            mancate.append(c)
            continue
        punti.append((fine[0], fine[1], f" initial {c['testo']} = {espr};"))
        fatte.append(c)
    messe = set()
    for rr, cc, frase in sorted(punti, key=lambda x: (x[0], x[1]), reverse=True):
        if (rr, cc, frase) not in messe:
            righe[rr] = righe[rr][:cc] + frase + righe[rr][cc:]
            messe.add((rr, cc, frase))
    return "\n".join(righe), fatte, mancate, sorted(messe)


def _fine_istruzione(pulite, r, c):
    """(riga, colonna subito dopo) della fine della dichiarazione che contiene il punto (r, c) del testo pulito: il
    primo `;` fuori da parentesi aperte dopo il punto (una parentesi chiusa in più, come la `)` dell'intestazione
    di un modulo per una porta ANSI, va bene: `$bits(struct packed {a; b;})` in una porta dopo non conta), e dopo
    eventuali `timeunit`/`timeprecision` che lo seguono (devono stare prima di ogni altra cosa del modulo). None se
    prima c'è un `` ` `` (direttiva del preprocessore o macro) o se il testo finisce."""
    livello = 0
    while r < len(pulite):
        riga, i = pulite[r], c
        while i < len(riga):
            ch = riga[i]
            if ch == "`":
                return None
            if ch in "([{":
                livello += 1
            elif ch in ")]}":
                livello -= 1
            elif ch == ";" and livello <= 0:
                resto = "\n".join([riga[i + 1:]] + pulite[r + 1:r + 3])
                if re.match(r"\s*(timeunit|timeprecision)\b", resto):
                    livello = 0
                    i += 1
                    continue
                return r, i + 1
            i += 1
        r, c = r + 1, 0
    return None


def _valori_iniziali_llhd(testo):
    """Dal testo di circt-verilog prima di llhd-deseq (--mlir-print-ir-before=llhd-deseq: un hw.module per volta, a
    colonna 0): {hw.module: {segnale: (nomi, valore nella dichiarazione, [valori di llhd.assign])}}. `initial NOME = v;`
    diventa `llhd.assign %NOME, %c` e ` = v` nella dichiarazione `%NOME = llhd.sig %c` (MISURATO, circt-verilog
    1.165); un valore non costante nella dichiarazione vale None."""
    risultato = {}
    for m in re.finditer(r"^hw\.module (?:private |public )?@([\w$.]+)\(.*?\{\n(.*?)\n\}", testo, flags=re.S | re.M):
        corpo, costanti, segnali = m.group(2), {}, {}
        for c in re.finditer(r"^\s*(%[\w$.-]+) = hw\.constant (true|false|-?\d+)\b", corpo, flags=re.M):
            k = c.group(2)
            costanti[c.group(1)] = 1 if k == "true" else 0 if k == "false" else int(k)
        for riga in corpo.split("\n"):
            d = re.match(r"\s*(%[\w$.-]+) = llhd\.sig\b(.*)$", riga)
            if d:
                nomi = {d.group(1)[1:]} | set(re.findall(r'\bname(?: =)? "([^"]*)"', d.group(2)))
                ini = re.match(r'\s*(?:name "[^"]*"\s*)?(%[\w$.-]+)\s*:', d.group(2))
                segnali[d.group(1)] = (nomi, costanti.get(ini.group(1)) if ini else "nessuno", [])
            # solo gli llhd.assign senza condizione di una costante: quelli che vengono da un blocco (scritture con
            # `=` in un blocco con fronte: `llhd.assign %t, %4#0 if %4#1`, MISURATO) non sono valori iniziali
            a = re.match(r"\s*llhd\.assign (%[\w$.-]+), (%[\w$.-]+) :", riga)
            if a and a.group(2) not in costanti:
                a = None
            if a and a.group(1) in segnali:
                segnali[a.group(1)][2].append(costanti.get(a.group(2)))
            elif a:
                segnali.setdefault(a.group(1), (set(), "nessuno", []))[2].append(costanti.get(a.group(2)))
        risultato[m.group(1)] = segnali
    return risultato


def zeri_arrivati(prima_di_deseq, coppie, moduli_verilog):
    """Giro 14: controllo, nel testo di circt-verilog stesso, che il valore iniziale scritto per ogni (voce, valore)
    sia arrivato al registro giusto: in ogni hw.module che viene dal modulo della voce, un solo segnale con il nome
    della voce, con il valore nella dichiarazione (modo "dichiarazione", nessun llhd.assign) o con un solo
    `llhd.assign` di quel valore (modo "initial"). Restituisce (voci il cui valore non è arrivato, segnali che hanno
    ricevuto un valore iniziale che non è loro: più llhd.assign, o un llhd.assign su un segnale con un valore
    diverso nella dichiarazione). Il secondo caso vuol dire che il testo inserito è finito su un'altra variabile."""
    moduli = _valori_iniziali_llhd(prima_di_deseq)
    mancanti, arrivati = [], set()
    for voce, valore in coppie:
        varianti = _varianti(voce["modulo"], moduli, moduli_verilog)
        buono = bool(varianti)
        for h in varianti:
            trovati = [(ssa, x) for ssa, x in moduli[h].items() if voce["nome"] in x[0]]
            if len(trovati) != 1:
                buono = False
                break
            ssa, (_nomi, nella_dich, assegnati) = trovati[0]
            if voce.get("modo") == "dichiarazione":
                buono = buono and nella_dich == valore and not assegnati
            else:
                buono = buono and assegnati == [valore]
            arrivati.add((h, ssa))
        if not buono:
            mancanti.append(voce)
    altrove = []
    for h, segnali in moduli.items():
        for ssa, (nomi, nella_dich, assegnati) in segnali.items():
            if (h, ssa) in arrivati:
                continue
            if len(assegnati) > 1 or (assegnati and nella_dich not in ("nessuno", 0) and nella_dich != assegnati[0]):
                altrove.append(f"{h}.{ssa[1:]}")
    return mancanti, altrove


def _moduli_hw(testo_hw):
    """{nome del hw.module: corpo} del testo non generico."""
    return {m.group(1): m.group(2) for m in
            re.finditer(r"^  hw\.module (?:private |public )?@([\w$.]+)\(.*?\{\n(.*?)\n  \}$", testo_hw,
                        flags=re.S | re.M)}


def _registri_hw(corpo):
    """Nomi dei registri e segnali di un corpo di hw.module (nome SSA e attributo `name`)."""
    nomi = set()
    for riga in corpo.split("\n"):
        m = re.match(r"\s*%([\w$.-]+) = (?:seq\.firreg|seq\.compreg|llhd\.sig)\b(.*)$", riga)
        if m:
            nomi.add(m.group(1))
            nomi.update(re.findall(r'\bname(?: =)? "([^"]*)"', m.group(2)))
    return nomi


def _varianti(modulo, moduli_hw, moduli_verilog):
    """I hw.module che vengono dal modulo Verilog (uno per ogni insieme di parametri: s, s_0, s_1, ...)."""
    return [h for h in moduli_hw if re.fullmatch(re.escape(modulo) + r"(?:_\d+)*", h)
            and (h == modulo or h not in moduli_verilog)]


def _valori_costanti(corpo, nome):
    """Valori che il registro `%nome = seq.firreg` del corpo può prendere seguendo `next` e il valore di reset
    attraverso `comb.mux`, con il registro stesso tolto: insieme di interi se ogni foglia è una `hw.constant` o il
    registro stesso, altrimenti None (anche se il registro non c'è)."""
    defin = {}
    for riga in corpo.split("\n"):
        m = re.match(r"\s*(%[\w$.-]+) = (.*?)(?: loc\(.*\))?\s*$", riga)
        if m:
            defin[m.group(1)] = m.group(2)
    reg = defin.get(f"%{nome}", "")
    m = re.match(r"seq\.firreg (%[\w$.-]+) clock %[\w$.-]+(?: reset (?:async|sync) %[\w$.-]+, (%[\w$.-]+))?"
                 r"(?: preset -?\d+)? : i\d+$", reg)
    if not m:
        return None
    valori, pila, visti = set(), [x for x in m.groups() if x], set()
    while pila:
        v = pila.pop()
        if v == f"%{nome}" or v in visti:
            continue
        visti.add(v)
        d = defin.get(v, "")
        c = re.fullmatch(r"hw\.constant (true|false|-?\d+)(?: : i\d+)?", d)
        mx = re.fullmatch(r"comb\.mux (?:bin )?%[\w$.-]+, (%[\w$.-]+), (%[\w$.-]+) : i\d+", d)
        if c:
            k = c.group(1)
            valori.add(1 if k == "true" else 0 if k == "false" else int(k))
        elif mx:
            pila += [mx.group(1), mx.group(2)]
        else:
            return None
    return valori


def _hw_per_moduli(pulito):
    """Gli stessi passi di circt-opt di mlir_da_verilog, senza l'appiattimento dei moduli, in forma non generica."""
    return _esegui([_strumento("circt-opt"), *[x for x in PASSI_CIRCT_OPT if x != "--hw-flatten-modules"]], pulito)


def registri_diversi_da_zero(sonda, moduli, top):
    """Q5-quinquies: dei candidati di stato_senza_iniziale (registri senza valore iniziale a cui il convertitore non ha
    dato 0: tipi packed, variabili scritte anche fuori da un blocco con fronte, dichiarazione non trovata), quelli che
    circt-verilog sostituisce con una costante diversa da 0 (il modello è uguale a Verilator, che parte da 0 nella
    copia 0, solo se la costante è 0). `moduli`: i hw.module del testo di circt-opt prima dell'appiattimento.
    1) Per ogni candidato si cerca il registro nel suo modulo, in ogni hw.module che viene da quel modulo (uno per
    insieme di parametri), con il nome come lo scrive circt-verilog (prefisso del blocco generate): non nel testo
    intero, dove un nome uguale in un altro modulo lo nasconderebbe (rilettura del giro 8, MISURATO).
    2) Per i candidati spariti in almeno un hw.module, sonda: lo stesso testo (con gli 0 dati agli altri) con
    `initial NOME = type(NOME)'(1);` dopo la dichiarazione (con un valore iniziale diverso dal valore di reset e da
    quello scritto circt-verilog non toglie il registro, MISURATO; il valore 1 tiene il registro anche quando vale
    solo 0, per esempio reset a 0 che tiene se stesso), gli stessi passi, e in ogni hw.module dove era sparito i
    valori che il registro può prendere seguendo `next` e il reset (`_valori_costanti`, il valore iniziale non
    conta): si accetta solo se sono tutti 0. Su un tipo packed la sonda non risponde (circt-verilog fa un
    `llhd.sig`, MISURATO): si ferma.
    3) Se il registro sparisce anche con il valore iniziale 1, sonda con il valore iniziale 0: si accetta se
    sparisce anche lì o se resta con valori tutti 0. Nei blocchi generate niente punto 3: si ferma. Tutto il resto
    (modulo non trovato, dichiarazione non trovata, circt-verilog che fallisce, valori non costanti) si ferma.
    Restituisce i registri da fermare, come testo."""
    spariti = []
    for c in sonda["candidati"]:
        varianti = _varianti(c["modulo"], moduli, sonda["moduli"])
        dove = [h for h in varianti if c["nome"] not in _registri_hw(moduli[h])]
        if dove or not varianti:
            spariti.append((c, dove))
    if not spariti:
        return []
    restano = [c for c, dove in spariti if not dove]
    da_sondare = [(c, dove) for c, dove in spariti if dove]

    def sonda_con(valore):
        import tempfile
        nuovo, _fatte, _mancate, _ins = _inserisci_iniziali(
            sonda["originale"], [(c, valore) for c, _d in da_sondare] + [(v, 0) for v in sonda["azzerati"]])
        testo = ("`begin_keywords \"" + sonda["lingua"] + "\"\n" if sonda["lingua"] else "") + nuovo
        try:
            with tempfile.TemporaryDirectory(prefix="fnx_sonda_") as tmp:
                f = os.path.join(tmp, "sonda.sv")
                with open(f, "w") as h:
                    h.write(testo)
                hw, prima = _esegui([_strumento("circt-verilog"), "--ir-hw", "--mlir-print-ir-before=llhd-deseq",
                                     f"--top={top}", f], con_stderr=True)
            # giro 14: la sonda vale solo se i valori scritti sono arrivati ai loro registri (zeri_arrivati)
            mancanti, altrove = zeri_arrivati(
                prima, [(c, valore) for c, _d in da_sondare] + [(v, 0) for v in sonda["azzerati"]], sonda["moduli"])
            if mancanti or altrove:
                return None
            return _moduli_hw(_hw_per_moduli(togli_coroutine_vuote(hw)[0]))
        except ErroreConversione:
            return None

    _t, _fatte, mancate, _ins = _inserisci_iniziali(sonda["originale"], [(c, 1) for c, _d in da_sondare])
    restano += mancate
    da_sondare = [(c, d) for c, d in da_sondare if c not in mancate]
    if da_sondare:
        # sonda 1: valore iniziale 1; dove il registro sparisce anche così, sonda 0 (vedi sopra)
        uno, zero = sonda_con(1), None
        for c, dove in da_sondare:
            for h in dove:
                corpo = (uno or {}).get(h)
                if corpo is None:
                    restano.append(c)
                    break
                if c["nome"] in _registri_hw(corpo):
                    if _valori_costanti(corpo, c["nome"]) != {0}:
                        restano.append(c)
                        break
                    continue
                if "." in c["nome"]:
                    restano.append(c)
                    break
                if zero is None:
                    zero = sonda_con(0) or {}
                corpo0 = zero.get(h)
                if corpo0 is None or (c["nome"] in _registri_hw(corpo0)
                                      and _valori_costanti(corpo0, c["nome"]) != {0}):
                    restano.append(c)
                    break
    return sorted({f"{c['modulo']}.{c['nome']} ({c['loc']})" for c in restano})


_CARTELLE_ZERI = []


def _albero_dei_file(file_v, top, definizioni):
    """Albero finale di Verilator letto dai file del design così come sono (non dal testo preprocessato), con le
    posizioni nei file veri: (albero, {lettera del file: percorso vero})."""
    import json
    import tempfile
    base = os.environ.get("FNX_STRUMENTI", "/home/claude/strumenti")
    cartelle = sorted({os.path.dirname(os.path.abspath(x)) for x in file_v})
    with tempfile.TemporaryDirectory(prefix="fnx_vlf_") as tmp:
        _esegui([os.path.join(base, "inst", "bin", "verilator"), "--json-only", "--dump-tree-json", "-Wno-fatal",
                 "-Wno-lint", "-Wno-style", "--top-module", top, "-Mdir", tmp, *[f"-I{c}" for c in cartelle],
                 *[f"-D{d}" for d in definizioni], *file_v])
        finali = [x for x in os.listdir(tmp) if x.endswith(".tree.json")
                  and not re.search(r"_\d{3}_[\w-]+\.tree\.json$", x)]
        if len(finali) != 1:
            raise ErroreConversione(f"Verilator --json-only (file del design): atteso un albero finale, trovati "
                                    f"{sorted(finali)}")
        with open(os.path.join(tmp, finali[0])) as f:
            albero = json.load(f)
        with open(os.path.join(tmp, finali[0]).replace(".tree.json", ".tree.meta.json")) as f:
            meta = json.load(f).get("files", {})
    return albero, {k: os.path.realpath(str(v.get("realpath", ""))) for k, v in meta.items()}


def copie_con_zeri(voci, file_v, top, definizioni):
    """Giro 10: copie dei file del design con il valore iniziale 0 per ogni voce (registro semplice senza valore
    iniziale, stato_senza_iniziale), scritto con _inserisci_iniziali sulla riga della dichiarazione: le righe non
    cambiano e il nome del file resta lo stesso; le colonne dopo un inserimento sulla stessa riga cambiano, e
    mlir_da_verilog le riporta al file vero con la mappa restituita (posizioni_vere). La dichiarazione si cerca nell'albero di Verilator letto dai file veri (_albero_dei_file), con lo stesso
    modulo e lo stesso nome (prefisso del blocco generate compreso), e deve essere una sola e stare in uno dei file
    dati (non in un file incluso: la copia non verrebbe letta). Le voci che non si trovano così restano al controllo
    sul testo MLIR (registri_diversi_da_zero). Restituisce (file da dare a circt-verilog, voci messe, voci no,
    {copia: (file vero, {riga da 1: [(colonna da 0 in byte, lunghezza)]})} per posizioni_vere)."""
    import atexit
    import shutil
    import tempfile
    albero, file_di = _albero_dei_file(file_v, top, definizioni)
    per_indirizzo = {n["addr"]: n for n in _nodi(albero) if "addr" in n}
    _b, variabili = _contesto(albero)
    posti = {}
    for addr, (modulo, prefisso) in variabili.items():
        n = per_indirizzo.get(addr, {})
        nome = prefisso + n.get("origName", n.get("name", "?"))
        posti.setdefault((modulo, nome), set()).add(str(n.get("loc", "")))
    veri = {os.path.realpath(os.path.abspath(x)): x for x in file_v}
    per_file, mancate = {}, []
    for v in voci:
        luoghi = posti.get((v["modulo"], v["nome"]), set())
        m = re.fullmatch(r"([a-z]+),(\d+:\d+,\d+:\d+)", next(iter(luoghi))) if len(luoghi) == 1 else None
        if not m or file_di.get(m.group(1)) not in veri:
            mancate.append(v)
            continue
        per_file.setdefault(file_di[m.group(1)], []).append(dict(v, loc=f"x,{m.group(2)}"))
    if not _CARTELLE_ZERI:
        _CARTELLE_ZERI.append(tempfile.mkdtemp(prefix="fnx_zeri_"))
        atexit.register(shutil.rmtree, _CARTELLE_ZERI[0], True)
    copie, messe, mappa = [], [], {}
    for k, x in enumerate(file_v):
        vero = os.path.realpath(os.path.abspath(x))
        if vero not in per_file:
            copie.append(x)
            continue
        with open(x, encoding="utf-8", errors="surrogateescape") as f:
            testo = f.read()
        nuovo, fatte, no, inseriti = _inserisci_iniziali(testo, [(v, 0) for v in per_file[vero]])
        mancate += [v for v in voci if any(v["modulo"] == c["modulo"] and v["nome"] == c["nome"] for c in no)]
        messe += [v for v in voci if any(v["modulo"] == c["modulo"] and v["nome"] == c["nome"] for c in fatte)]
        cartella = tempfile.mkdtemp(prefix=f"{k}_", dir=_CARTELLE_ZERI[0])
        copia = os.path.join(cartella, os.path.basename(x))
        with open(copia, "w", encoding="utf-8", errors="surrogateescape") as f:
            f.write(nuovo)
        copie.append(copia)
        # colonne in byte, come le conta CIRCT (_nome_da_loc)
        righe = testo.split("\n")
        spost = {}
        for rr, cc, frase in inseriti:
            spost.setdefault(rr + 1, []).append(
                (len(righe[rr][:cc].encode("utf-8", errors="surrogateescape")), len(frase.encode("utf-8"))))
        mappa[copia] = (os.path.abspath(x), {r: sorted(v) for r, v in spost.items()})
    return copie, messe, mancate, mappa


def _colonna_vera(colonna, inseriti):
    """Colonna (da 1, in byte) nel file vero di un punto a `colonna` nella copia, con inseriti = [(colonna da 0 nel
    file vero, lunghezza)] ordinati; un punto dentro un testo inserito va al punto dell'inserimento."""
    i, spostamento = colonna - 1, 0
    for cc, lung in inseriti:
        if i >= cc + spostamento + lung:
            spostamento += lung
        elif i >= cc + spostamento:
            return cc + 1
        else:
            break
    return i - spostamento + 1


def posizioni_vere(testo, mappa):
    """Il testo (MLIR o messaggio) con le posizioni "copia":riga:colonna riportate al file vero (nome e colonna:
    giro 10, il testo inserito spostava le colonne dei nomi dichiarati dopo sulla stessa riga, e D2/D6 leggeva la
    forma di un'altra variabile) e ogni altra citazione del percorso della copia sostituita con quello vero."""
    if not mappa:
        return testo
    # circt-verilog scrive il percorso relativo alla cartella di lavoro (MISURATO: "../../../tmp/..."): si
    # riconoscono le due forme e si rimette il file vero nella stessa forma
    forme = {}
    for copia, (vero, spost) in mappa.items():
        forme[copia] = (vero, spost)
        forme[os.path.relpath(copia)] = (os.path.relpath(vero), spost)
    nomi = "|".join(re.escape(c) for c in sorted(forme, key=len, reverse=True))

    def una(m):
        vero, spost = forme[m.group(1)]
        r, c = int(m.group(2)), int(m.group(3))
        return f'"{vero}":{r}:{_colonna_vera(c, spost.get(r, []))}'
    testo = re.sub(rf'"({nomi})":(\d+):(\d+)', una, testo)
    return re.sub(nomi, lambda m: forme[m.group(0)][0], testo)


def _elementi_per_nome(pulito):
    """{hw.module: {nome: n}}: registri senza nome (`%N = seq.firreg ... : iW`) per nome Verilog al punto del testo
    dove circt-verilog li mette (per l'elemento di un array diviso in registri: il nome dell'array nel lato sinistro
    della scrittura, MISURATO). Gli stessi passi di _hw_per_moduli, con le posizioni (--mlir-print-debuginfo)."""
    testo = _esegui([_strumento("circt-opt"), *[x for x in PASSI_CIRCT_OPT if x != "--hw-flatten-modules"],
                     "--mlir-print-debuginfo"], pulito)
    alias = {}
    for m in re.finditer(r'^(#loc\d*) = loc\((.*)\)\s*$', testo, flags=re.M):
        alias[m.group(1)] = m.group(2)

    def punto(loc, profondita=0):
        loc = loc.strip()
        if loc in alias and profondita < 20:
            return punto(alias[loc], profondita + 1)
        m = re.match(r'(?:fused(?:<[^>]*>)?\[)?\s*("([^"]+)":\d+:\d+)', loc)
        if m:
            return m.group(1)
        m = re.match(r'(?:fused(?:<[^>]*>)?\[)?\s*(#loc\d*)', loc)
        return punto(m.group(1), profondita + 1) if m and profondita < 20 else None

    risultato = {}
    for m in re.finditer(r"^  hw\.module (?:private |public )?@([\w$.]+)\(.*?\{\n(.*?)\n  \}(?: loc\([^\n]*\))?$", testo,
                         flags=re.S | re.M):
        conta = {}
        for riga in m.group(2).split("\n"):
            r = re.match(r"\s*%\d+ = seq\.firreg\b(.*?) : i\d+ loc\((.*)\)\s*$", riga)
            if not r or re.search(r'\bname(?: =)? "', r.group(1)):
                continue
            p = punto(r.group(2))
            nome = _nome_da_loc(p) if p else None
            if nome:
                conta[nome] = conta.get(nome, 0) + 1
        risultato[m.group(1)] = conta
    return risultato


def memorie_tolte(sonda, moduli, pulito):
    """Q5-quinquies, memorie (giro 10, decisione di Mirco del 20/12): ogni array unpacked senza valore iniziale scritto
    in un blocco con fronte deve restare, in ogni hw.module che viene dal suo modulo, un registro-array
    (`seq.firreg ... : !hw.array<...>`, con il suo nome), una `seq.firmem` (il nome si perde: si contano), o un
    registro per ogni elemento (array piccolo diviso in registri senza nome: si contano quelli messi da circt-verilog
    sul nome dell'array, _elementi_per_nome). Altrimenti circt-verilog l'ha sostituito in tutto o in parte con
    costanti (elemento costante e uno con dati, tenuta scritta a mano, scrittura di tutto l'array, MISURATO dai
    revisori del giro 9): si ferma, qualunque sia la forma. Restituisce le memorie tolte, come testo."""
    tolte = set()
    per_modulo = {}
    for a in sonda["array"]:
        per_modulo.setdefault(a["modulo"], []).append(a)
    elementi = None
    for modulo, arr in per_modulo.items():
        varianti = _varianti(modulo, moduli, sonda["moduli"])
        if not varianti:
            tolte.update(f"{modulo}.{a['nome']} ({a['loc']})" for a in arr)
            continue
        for h in varianti:
            nomi_array, memorie = set(), 0
            for riga in moduli[h].split("\n"):
                m = re.match(r"\s*%([\w$.-]+) = (seq\.firreg|seq\.compreg|seq\.firmem)\b(.*)$", riga)
                if not m:
                    continue
                if m.group(2) == "seq.firmem":
                    memorie += 1
                elif re.search(r":\s*!hw\.array<[^>]*>\s*$", m.group(3)):
                    nomi_array.add(m.group(1))
                    nomi_array.update(re.findall(r'\bname(?: =)? "([^"]*)"', m.group(3)))
            mancano = [a for a in arr if a["nome"] not in nomi_array]
            if mancano and elementi is None:
                elementi = _elementi_per_nome(pulito)
            # array diviso in un registro per elemento (solo senza blocco generate: il nome nel testo è quello
            # dell'array)
            mancano = [a for a in mancano if "." in a["nome"] or not a.get("elementi")
                       or elementi.get(h, {}).get(a["testo"], 0) < a["elementi"]]
            if len(mancano) > memorie:
                tolte.update(f"{modulo}.{a['nome']} ({a['loc']})" for a in mancano)
    return sorted(tolte)


def _ferma_se_cicli(prima_di_deseq):
    cicli = processi_con_ciclo(prima_di_deseq)
    if cicli:
        raise ErroreConversione(f"ciclo (for/while) in un processo: CIRCT 1.165 lo traduce male, {'; '.join(cicli)} "
                                f"(Q4)")


def opzioni_annotazioni(file_annotazioni=None, ignora_sconosciute=False):
    """Opzioni di firtool per le annotazioni. S8d: con ignora_sconosciute passa --disable-annotation-unknown (la stessa
    opzione che usa rocket-chip in build.sc); il Verilog per Verilator va fatto con le stesse opzioni."""
    anno = ["--annotation-file", file_annotazioni] if file_annotazioni else []
    return anno + (["--disable-annotation-unknown"] if ignora_sconosciute else [])


def classi_annotazioni(file_annotazioni):
    """S8d: conteggio delle annotazioni per classe, per il rapporto."""
    import collections
    import json
    with open(file_annotazioni) as f:
        dati = json.load(f)
    return dict(collections.Counter(a.get("class", "(senza classe)") if isinstance(a, dict) else "(non oggetto)"
                                    for a in (dati if isinstance(dati, list) else [])))


def comando_firtool(file_fir, file_annotazioni=None, ignora_sconosciute=False, *altre):
    """Riga di comando di firtool con le opzioni comuni a tutte le chiamate (convertitore, Verilog per Verilator,
    nomi del banco S8g): così le opzioni non possono divergere (S8d)."""
    return [_strumento("firtool"), file_fir, *opzioni_annotazioni(file_annotazioni, ignora_sconosciute),
            "--lowering-options=disallowPackedArrays", *altre]


_PORTA_SCRIVE = re.compile(r'seq\.firmem\.(?:write_port|read_write_port) (%[\w$.]+)\[.*?, clock (%[\w$.]+)')


def memorie_con_clock_diversi(testo_hw):
    """S8i-bis (revisore giro 12): firtool mette nello stesso blocco always le porte che scrivono con lo stesso valore
    di clock **nel modulo**, prima dell'appiattimento. Porte che scrivono la stessa memoria con valori di clock diversi
    nel modulo (anche se dopo l'appiattimento sono lo stesso clock) finiscono in blocchi always diversi: ordine non
    definito. Elenco (modulo, memoria) da fermare, letto dal testo --ir-hw di firtool."""
    clock, modulo = {}, None
    for riga in testo_hw.split("\n"):
        m = re.match(r'\s*hw\.module (?:private |public )?@([\w$.]+)', riga)
        if m:
            modulo = m.group(1)
            continue
        m = _PORTA_SCRIVE.search(riga)
        if m:
            clock.setdefault((modulo, m.group(1)), set()).add(m.group(2))
    return sorted(k for k, c in clock.items() if len(c) > 1)


_SIMBOLO_INTERNO = re.compile(r" sym @([A-Za-z_][A-Za-z_0-9]*)(?![A-Za-z_0-9$.])")
_PERCORSO = re.compile(r"^\s*hw\.hierpath\s+(?:private\s+)?@([A-Za-z_][A-Za-z_0-9]*)\s")


def togli_simboli_interni(hw):
    """S8l: toglie le righe hw.hierpath e i simboli interni ' sym @nome' dal testo --ir-hw di firtool, così
    circt-opt --hw-flatten-modules copia anche i moduli istanziati più volte. Si ferma se un nome tolto è ancora
    usato da qualcosa nel testo. Restituisce (testo, simboli tolti, percorsi tolti)."""
    righe, percorsi = [], []
    for r in hw.split("\n"):
        m = _PERCORSO.match(r)
        if m:
            percorsi.append(m.group(1))
        else:
            righe.append(r)
    testo = "\n".join(righe)
    simboli = _SIMBOLO_INTERNO.findall(testo)
    testo = _SIMBOLO_INTERNO.sub("", testo)
    if simboli or percorsi:
        nomi = set(simboli) | set(percorsi)
        usati = sorted(n for n in nomi if re.search(r"@" + re.escape(n) + r"(?![A-Za-z_0-9$.])", testo))
        if usati:
            raise ErroreConversione(f"simboli interni o percorsi ancora usati dopo la pulizia: {usati[:5]} (S8l)")
    return testo, len(simboli), len(percorsi)


def mlir_da_firrtl(file_fir, file_annotazioni=None, ignora_sconosciute=False, mappa_istanze=False):
    hw = _esegui(comando_firtool(file_fir, file_annotazioni, ignora_sconosciute, "--ir-hw", "--mlir-print-debuginfo"))
    diversi = memorie_con_clock_diversi(hw)
    if diversi:
        raise ErroreConversione(f"memorie scritte da porte con valori di clock diversi nel modulo (blocchi always "
                                f"diversi nel Verilog di firtool, ordine non definito): {diversi} (S8i-bis)")
    hw, n_simboli, n_percorsi = togli_simboli_interni(hw)
    info_ist = None
    if mappa_istanze:      # L3 (idee-fable/LAVORO-COMUNE.md): marchi di istanza nelle posizioni, spento di default
        try:
            hw, info_ist = istanze.rendi_unici(hw)
        except istanze.ErroreIstanze as e:
            raise ErroreConversione(f"mappa delle istanze: {e} (L3)")
    generico = _esegui([_strumento("circt-opt"), "--hw-flatten-modules", "--mlir-print-op-generic",
                        "--mlir-print-debuginfo"], hw)
    info = {}
    if info_ist is not None:
        info["istanze"] = info_ist
    if n_simboli or n_percorsi:
        info["simboli_interni_tolti"] = n_simboli  # S8l
        info["percorsi_tolti"] = n_percorsi
    if ignora_sconosciute and file_annotazioni:
        info["annotazioni_per_classe"] = classi_annotazioni(file_annotazioni)
    return generico, info


def _nome_da_loc(loc):
    """Nome Verilog dalla posizione nel sorgente: "file":riga:colonna -> identificatore lì (H5/I2)."""
    m = re.match(r'"([^"]+)":(\d+):(\d+)', loc or "")
    if not m or not os.path.exists(m.group(1)):
        return None
    # la colonna di CIRCT conta i byte, non i caratteri: si legge il file in byte (rapporto 16, lettere accentate)
    with open(m.group(1), "rb") as f:
        righe = f.read().split(b"\n")
    r, c = int(m.group(2)), int(m.group(3))
    if r < 1 or c < 1 or r - 1 >= len(righe):
        return None
    t = re.match(rb'[A-Za-z_][A-Za-z0-9_$]*', righe[r - 1][c - 1:])
    return t.group(0).decode("ascii") if t else None


def _porte(module_type):
    """Elenco (verso, nome, tipo) da '!hw.modty<input a : i1, output b : i8>'."""
    dentro = module_type[module_type.index("<") + 1:module_type.rindex(">")]
    out = []
    for parte in L.Lettore("").elenco_tipi(dentro):
        m = re.match(r'(input|output|inout)\s+("[^"]*"|[\w$.]+)\s*:\s*(.+)', parte)
        if not m:
            raise ErroreConversione(f"porta non riconosciuta: {parte}")
        out.append((m.group(1), m.group(2).strip('"'), m.group(3).strip()))
    return out


class Convertitore:
    def __init__(self, ops_alto, strada, mappa=False):
        self.strada = strada
        self.fnx = Fnx()
        self.mappa = mappa       # L3: istanza di ogni nodo letta dai marchi delle posizioni (istanze.py)
        self._pila = []          # operazioni MLIR in conversione (val), per sapere da quale nasce un nodo
        self._base = None        # operazione del ciclo esterno (_stato, converti, scritture delle memorie)
        self.ist_nodo, self.ist_stato, self.porte_val = {}, {}, {}
        if mappa:
            self._aggancia_mappa()
        self.rapporto = {"scartate": {}, "avvisi": []}
        self._bit_indice = {}  # C0: idx -> {bit: extract}
        moduli = [o for o in self._appiattisci_alto(ops_alto) if o.nome == "hw.module"]
        if len(moduli) != 1:
            nomi = [L.prop(m.proprieta, "sym_name") for m in moduli]
            raise ErroreConversione(f"atteso un solo hw.module dopo l'appiattimento, trovati {len(moduli)}: {nomi}")
        self.modulo = moduli[0]
        self.estern = {L.prop(o.proprieta, "sym_name").strip('"'): o
                       for o in self._appiattisci_alto(ops_alto) if o.nome == "hw.module.extern"}
        self.fnx.nome = L.prop(self.modulo.proprieta, "sym_name").strip('"')
        args, corpo = self.modulo.regioni[0][0]
        self.porte_ssa = {}      # L3: (istanza, porta) -> SSA originale del valore in uscita
        if mappa:
            corpo = self._togli_marchi_porta(corpo)
        self.corpo = corpo
        self.defs = {}
        for op in corpo:
            for r in op.risultati:
                self.defs[r] = op
        self.usi = {}           # SSA -> operazioni che lo usano (per le reti llhd.net, Q1)
        for op in corpo:
            for a in op.operandi:
                self.usi.setdefault(a, []).append(op)
        self.reti = {}          # SSA di llhd.net -> (numero elementi o None se scalare, {indice: SSA assegnato})
        self.valori = {}        # SSA scalare -> id FNX
        self.in_corso = set()   # per trovare gli anelli combinatori
        self.array_memo = {}
        self.reg_asincroni = {}  # S8c-bis: risultato SSA -> (registro, reset, valore)
        self.wuw = {}            # S8i-bis: memoria -> writeUnderWrite di seq.firmem (1 = port_order)
        self.porte_scrittura = {}  # S8i-bis: memoria -> [(op, tipo)] nell'ordine del testo
        self.usate = set()      # id(op) delle operazioni convertite
        self.clock = None
        self._ingressi(args)

    @staticmethod
    def _appiattisci_alto(ops):
        out = []
        for o in ops:
            if o.nome == "builtin.module":
                for _a, sotto in o.regioni[0]:
                    out.extend(Convertitore._appiattisci_alto(sotto))
            else:
                out.append(o)
        return out

    # ---------- porte ----------
    def _ingressi(self, args):
        porte = _porte(L.prop(self.modulo.proprieta, "module_type"))
        ingressi = [p for p in porte if p[0] == "input"]
        self.uscite_porte = [p for p in porte if p[0] == "output"]
        if any(p[0] == "inout" for p in porte):
            raise ErroreConversione("porte inout non supportate in v0")
        if len(ingressi) != len(args):
            raise ErroreConversione("numero di ingressi diverso dagli argomenti del modulo")
        self.clock_ingressi = {}
        self.ssa_ingressi = set()
        for (_v, nome, tipo), (ssa, _tipo_a) in zip(ingressi, args):
            if tipo == "!seq.clock":
                self.clock_ingressi[ssa] = nome
                continue
            w = L.larghezza(tipo)
            if w is None:
                raise ErroreConversione(f"ingresso {nome} di tipo {tipo} non supportato")
            self.valori[ssa] = self.fnx.ingresso(nome, w)
            self.ssa_ingressi.add(ssa)

    def _usa_clock(self, ssa, dove):
        # risale i collegamenti di servizio del clock (seq.to_clock(seq.from_clock(x)))
        op = self.defs.get(ssa)
        while op is not None and op.nome in ("seq.to_clock",) :
            src = self.defs.get(op.operandi[0])
            if src is not None and src.nome == "seq.from_clock":
                ssa = src.operandi[0]
                op = self.defs.get(ssa)
            else:
                break
        if ssa not in self.clock_ingressi:
            raise ErroreConversione(f"{dove}: il clock non è un ingresso del modulo (clock generato: non supportato in v0)")
        if self.clock is None:
            self.clock = ssa
            self.fnx.clock = self.clock_ingressi[ssa]
        elif self.clock != ssa:
            raise ErroreConversione(f"{dove}: due domini di clock ({self.clock_ingressi[self.clock]} e "
                                    f"{self.clock_ingressi[ssa]}): non supportato in v0")

    # ---------- stato ----------
    def _stato(self):
        for op in self.corpo:
            self._base = op
            if op.nome == "seq.firreg":
                self._usa_clock(op.operandi[1], f"registro alla riga {op.riga}")
                asincrono = L.ha_parola(op.proprieta, "isAsync")
                if asincrono and L.larghezza(op.tipi_out[0]) is None:
                    raise ErroreConversione(f"registro-array {L.prop(op.proprieta, 'name')} con reset asincrono: "
                                            f"non supportato in v0 (S8c-bis)")
                if asincrono:
                    self._controlla_reset_asincrono(op)
                nome = (L.prop(op.proprieta, "name") or "").strip('"')
                anonimo = not nome
                if anonimo:
                    # CIRCT non dà un nome (registro diviso in pezzi, memoria di profondità 1): non ha una copia
                    # con lo stesso nome in Verilator, quindi non si confronta; lo si dice nel rapporto
                    nome = f"_anonimo_{op.risultati[0].lstrip('%')}"
                    self.rapporto["avvisi"].append(f"registro senza nome alla riga MLIR {op.riga} ({op.loc}): "
                                                   f"non confrontato con Verilator")
                tipo = op.tipi_out[0]
                w = L.larghezza(tipo)
                if w is not None:
                    preset = L.prop(op.proprieta, "preset")
                    init = 0 if not preset else 1 if preset == "true" else 0 if preset == "false" else \
                        int(preset.split(":")[0].strip())
                    q = self.fnx.registro(nome, w, init, interno=anonimo)
                    if asincrono:
                        # S8c-bis: ogni lettura vede subito il valore di reset quando il reset è alto
                        r_val = self.valori[op.operandi[2]]
                        v_val = self.fnx.op("const", w, [], [self._costante(op.operandi[3])])
                        self.reg_asincroni[op.risultati[0]] = (q, r_val, v_val)
                        self.valori[op.risultati[0]] = self.fnx.op("mux", w, [r_val, v_val, q])
                    else:
                        self.valori[op.risultati[0]] = q
                    self.usate.add(id(op))
                    continue
                arr = L.tipo_array(tipo)
                if arr is None:
                    raise ErroreConversione(f"registro {nome} di tipo {tipo} non supportato")
                if L.prop(op.proprieta, "preset"):
                    raise ErroreConversione(f"registro-array {nome} con valore iniziale: non supportato in v0")
                if len(op.operandi) != 2:
                    raise ErroreConversione(f"registro-array {nome} con reset: non supportato in v0")
                if anonimo:
                    raise ErroreConversione(f"memoria senza nome alla riga MLIR {op.riga}: non supportata in v0")
                vname = self._nome_verilog(nome, op.loc) if self.strada == "verilog" else None
                # strada Verilog: circt-verilog chiama "mem" tutte le memorie; il nome vero è quello del sorgente
                mid = self.fnx.memoria(vname or nome, arr[1], arr[0], vname or nome)
                self.array_memo[op.risultati[0]] = ("stato", mid)
                self.usate.add(id(op))
            elif op.nome == "seq.firmem":
                m = re.fullmatch(r'!seq\.firmem<(\d+) x (\d+)(?:, mask (\d+))?>', op.tipi_out[0])
                if not m:
                    raise ErroreConversione(f"memoria di tipo {op.tipi_out[0]} non supportata")
                nome = (L.prop(op.proprieta, "name") or "").strip('"')
                if not nome:
                    raise ErroreConversione(f"memoria senza nome alla riga MLIR {op.riga}: non supportata in v0")
                if L.prop(op.proprieta, "init"):
                    raise ErroreConversione(f"memoria {nome} con contenuto iniziale da file "
                                            f"({L.prop(op.proprieta, 'init')}): non supportato in v0")
                vname = self._nome_verilog(nome, op.loc) if self.strada == "verilog" else nome
                mid = self.fnx.memoria(vname or nome, int(m.group(2)), int(m.group(1)), vname or nome)
                self.fnx.mems[mid]["mask"] = int(m.group(3) or 1)
                self.wuw[mid] = int((L.prop(op.proprieta, "wuw") or "0").split(":")[0])  # 1 = port_order (S8i-bis)
                self.fnx.mems[mid]["lat_lettura"] = int(L.prop(op.proprieta, "readLatency").split(":")[0])
                lat_w = int(L.prop(op.proprieta, "writeLatency").split(":")[0])
                if lat_w != 1:
                    raise ErroreConversione(f"memoria {nome}: latenza di scrittura {lat_w} non supportata (H1)")
                self.array_memo[op.risultati[0]] = ("firmem", mid)
                self.usate.add(id(op))

    def _controlla_reset_asincrono(self, op):
        """S8c-bis: reset asincrono solo con il reset preso direttamente da una porta di ingresso (attivo alto) e
        valore di reset costante; ogni altra forma ferma la conversione."""
        nome = (L.prop(op.proprieta, "name") or "").strip('"') or f"alla riga MLIR {op.riga}"
        if len(op.operandi) != 4:
            raise ErroreConversione(f"registro {nome} con reset asincrono: forma con {len(op.operandi)} operandi "
                                    f"non prevista (S8c-bis)")
        if op.operandi[2] not in self.ssa_ingressi or self.fnx.larghezza(self.valori[op.operandi[2]]) != 1:
            raise ErroreConversione(f"registro {nome}: reset asincrono non preso direttamente da un ingresso di 1 bit "
                                    f"(attivo basso, logica o registro sul reset): non supportato in v0 (S8c-bis)")
        if self._costante(op.operandi[3]) is None:
            raise ErroreConversione(f"registro {nome}: valore di reset asincrono non costante: non supportato in v0 "
                                    f"(S8c-bis)")
        self.usate.add(id(self.defs[op.operandi[3]]))

    @staticmethod
    def _nome_verilog(nome, loc):
        """Nome della memoria in Verilator: percorso dell'istanza (dal nome FNX) + identificatore nel sorgente."""
        if "." in nome:
            raise ErroreConversione(f"memoria {nome}: punto nel nome (blocco generate o con nome, anche in un'istanza "
                                    f"più sopra, o identificatore con escape): non supportata in v0, il nome non "
                                    f"arriverebbe uguale al confronto con Verilator (rapporto 16)")
        ident = _nome_da_loc(loc)
        if ident is None:
            raise ErroreConversione(f"memoria {nome}: nome nel sorgente non trovato alla posizione {loc} (dichiarata "
                                    f"da una macro o generata?): non supportato, il confronto con Verilator non "
                                    f"saprebbe quale memoria guardare (rapporto 16)")
        return (nome.rsplit("/", 1)[0] + "/" + ident) if "/" in nome else ident

    # ---------- valori scalari ----------
    def val(self, ssa):
        if ssa in self.valori:
            return self.valori[ssa]
        if ssa in self.in_corso:
            raise ErroreConversione(f"anello combinatorio che passa da {ssa} "
                                    f"(riga MLIR {self.defs[ssa].riga if ssa in self.defs else '?'})")
        op = self.defs.get(ssa)
        if op is None:
            raise ErroreConversione(f"valore {ssa} senza definizione nel modulo")
        self.in_corso.add(ssa)
        self._pila.append(op)
        try:
            v = self._converti_op(op, ssa)
        finally:
            self.in_corso.discard(ssa)
            self._pila.pop()
        self.valori[ssa] = v
        self.usate.add(id(op))
        return v

    def _w(self, op, k=0):
        w = L.larghezza(op.tipi_out[k])
        if w is None:
            raise ErroreConversione(f"{op.nome} alla riga {op.riga}: tipo {op.tipi_out[k]} non intero")
        return w

    def _converti_op(self, op, ssa):
        f, n = self.fnx, op.nome
        if n == "hw.constant":
            testo = L.prop(op.proprieta, "value")
            v = 1 if testo == "true" else 0 if testo == "false" else int(testo.split(":")[0].strip())
            return f.op("const", self._w(op), [], [v & ((1 << self._w(op)) - 1)])  # le costanti MLIR possono essere negative
        if n in COMB_BINARIE:
            nome = COMB_BINARIE[n]
            w = self._w(op)
            args = [self.val(a) for a in op.operandi]
            if len(args) < 2:
                if len(args) == 1 and nome in VARIADICHE:
                    return args[0]
                raise ErroreConversione(f"{n} con {len(args)} argomenti alla riga {op.riga}")
            if len(args) > 2 and nome not in VARIADICHE:
                raise ErroreConversione(f"{n} con {len(args)} argomenti alla riga {op.riga}")
            acc = f.op(nome, w, args[:2])
            for a in args[2:]:
                acc = f.op(nome, w, [acc, a])
            return acc
        if n == "comb.icmp":
            p = int(L.prop(op.proprieta, "predicate").split(":")[0])
            if p not in ICMP:
                raise ErroreConversione(f"predicato di comb.icmp {p} non supportato (riga {op.riga})")
            return f.op(ICMP[p], 1, [self.val(a) for a in op.operandi])
        if n in ("comb.mux", "arith.select"):
            if L.larghezza(op.tipi_out[0]) is None:
                raise ErroreConversione(f"{n} su un tipo non intero letto come scalare (riga {op.riga})")
            c, a, b = (self.val(x) for x in op.operandi)
            return f.op("mux", self._w(op), [c, a, b])
        if n == "comb.extract":
            lo = int(L.prop(op.proprieta, "lowBit").split(":")[0])
            return f.op("extract", self._w(op), [self.val(op.operandi[0])], [lo])
        if n == "comb.concat":
            return f.op("concat", self._w(op), [self.val(a) for a in op.operandi])
        if n == "comb.replicate":
            return f.op("repl", self._w(op), [self.val(op.operandi[0])])
        if n == "comb.parity":
            # parità (riduzione XOR): catena di extract + xor, senza un'operazione nuova nel formato
            x = self.val(op.operandi[0])
            acc = f.op("extract", 1, [x], [0])
            for b in range(1, f.larghezza(x)):
                acc = f.op("xor", 1, [acc, f.op("extract", 1, [x], [b])])
            return acc
        if n == "hw.wire":
            return self.val(op.operandi[0])
        if n == "llhd.prb_net":
            return self._leggi_rete_scalare(op)
        if n == "hw.array_get":
            diretto = self._elemento_costante_di_rete(op)
            if diretto is not None:
                return self.val(diretto)
            return self._leggi_array(self._array(op.operandi[0]), self.val(op.operandi[1]), self._w(op), {})
        if n == "seq.firmem.read_port":
            return self._porta_lettura(op)
        if n == "seq.firmem.read_write_port":
            return self._porta_lettura_scrittura(op)
        if n == "seq.from_clock":
            raise ErroreConversione(f"clock usato come dato alla riga {op.riga}: non supportato in v0")
        raise ErroreConversione(f"operazione sconosciuta {n} alla riga MLIR {op.riga} ({op.loc}) (J2)")

    # ---------- array e memorie ----------
    def _array(self, ssa):
        if ssa in self.array_memo:
            return self.array_memo[ssa]
        op = self.defs.get(ssa)
        if op is None:
            raise ErroreConversione(f"array {ssa} senza definizione")
        if op.nome == "hw.array_inject":
            r = ("inject", self._array(op.operandi[0]), self.val(op.operandi[1]), self.val(op.operandi[2]))
        elif op.nome in ("comb.mux", "arith.select"):
            r = ("mux", self.val(op.operandi[0]), self._array(op.operandi[1]), self._array(op.operandi[2]))
        elif op.nome == "hw.array_create":
            elementi = [self.val(a) for a in op.operandi]
            r = ("create", list(reversed(elementi)))  # l'ultimo operando è l'elemento 0
        elif op.nome == "hw.wire":
            r = self._array(op.operandi[0])
        elif op.nome == "hw.aggregate_constant":
            r = ("create", self._tabella_costante(op))
        elif op.nome == "llhd.prb_net" and op.operandi[0] in self.defs \
                and self.defs[op.operandi[0]].nome == "llhd.net":
            n_el, assegnati = self._rete(op.operandi[0])
            if n_el is None:
                raise ErroreConversione(f"llhd.prb_net di una rete scalare usato come array (riga {op.riga})")
            r = ("create", [self.val(assegnati[k]) for k in range(n_el)])
        else:
            raise ErroreConversione(f"forma di array non riconosciuta: {op.nome} alla riga {op.riga} (S3)")
        self.usate.add(id(op))
        self.array_memo[ssa] = r
        return r

    def _tabella_costante(self, op):
        """S8e: hw.aggregate_constant di un array piatto di interi -> elementi const (elemento 0 per primo).
        Il primo campo è l'elemento più alto (come hw.array_create); i campi si scrivono 'v : iW', 'v', true, false."""
        tipo = L.tipo_array(op.tipi_out[0])
        dove = f"tabella costante alla riga MLIR {op.riga}"
        if tipo is None:
            raise ErroreConversione(f"{dove}: tipo {op.tipi_out[0]} non supportato, solo array piatti di interi (S8e)")
        n, w = tipo
        testo = (L.prop(op.proprieta, "fields") or "").strip()
        if not (testo.startswith("[") and testo.endswith("]")) or "[" in testo[1:-1] or "{" in testo:
            raise ErroreConversione(f"{dove}: campi {testo[:80]!r} non previsti (S8e)")
        campi = [c.strip() for c in testo[1:-1].split(",")] if testo[1:-1].strip() else []
        if len(campi) != n:
            raise ErroreConversione(f"{dove}: {len(campi)} campi per {n} elementi (S8e)")
        valori = []
        for c in campi:
            if c in ("true", "false"):
                v = 1 if c == "true" else 0
            elif re.fullmatch(r'-?[0-9]+(\s*:\s*i[0-9]+)?', c):
                v = int(c.split(":")[0].strip())
            else:
                raise ErroreConversione(f"{dove}: campo {c!r} non previsto (S8e)")
            valori.append(self.fnx.op("const", w, [], [v & ((1 << w) - 1)]))
        return list(reversed(valori))

    # ---------- reti llhd.net rimaste dopo circt-opt (Q1) ----------
    def _costante(self, ssa):
        op = self.defs.get(ssa)
        if op is None or op.nome != "hw.constant":
            return None
        testo = L.prop(op.proprieta, "value")
        v = 1 if testo == "true" else 0 if testo == "false" else int(testo.split(":")[0].strip())
        return v & ((1 << self._w(op)) - 1)  # le costanti MLIR possono essere scritte negative

    def _rete(self, ssa):
        """Q1: rete 'wire' i cui elementi hanno esattamente un assegnamento continuo ciascuno, con indice costante.
        Restituisce (numero di elementi o None se scalare, {indice hw: SSA del valore assegnato}).
        Ogni altra forma ferma la conversione (J2)."""
        if ssa in self.reti:
            return self.reti[ssa]
        op = self.defs[ssa]
        dove = f"rete {L.prop(op.proprieta, 'name') or ssa} (riga MLIR {op.riga})"
        if op.operandi or L.prop(op.proprieta, "kind") not in ("9 : i32",):
            raise ErroreConversione(f"{dove}: forma di llhd.net non prevista ({op.proprieta}) (Q1)")
        tipo = op.tipi_out[0].strip()
        m = re.fullmatch(r'!llhd\.net<(.+)>', tipo)
        interno = m.group(1).strip() if m else ""
        ta = L.tipo_array(interno)
        if ta is None and L.larghezza(interno) is None:
            raise ErroreConversione(f"{dove}: tipo {tipo} non supportato (Q1)")
        n_el = ta[0] if ta else None
        assegnati = {}

        def assegna(k, a_op):
            if len(a_op.operandi) != 2:
                raise ErroreConversione(f"{dove}: llhd.assign_net con {len(a_op.operandi)} operandi (Q1)")
            if k in assegnati:
                raise ErroreConversione(f"{dove}: elemento {k} assegnato due volte (Q1)")
            assegnati[k] = a_op.operandi[1]
            self.usate.add(id(a_op))

        for u in self.usi.get(ssa, []):
            if u.nome == "llhd.prb_net":
                continue  # letture: tradotte quando servono
            if u.nome == "llhd.assign_net" and u.operandi[0] == ssa and n_el is None:
                assegna(0, u)
            elif u.nome == "llhd.net.array_get" and n_el is not None and u.operandi[0] == ssa:
                k = self._costante(u.operandi[1])
                if k is None or not 0 <= k < n_el:
                    raise ErroreConversione(f"{dove}: elemento con indice non costante o fuori misura (Q1)")
                for uu in self.usi.get(u.risultati[0], []):
                    if uu.nome == "llhd.assign_net" and uu.operandi[0] == u.risultati[0]:
                        assegna(k, uu)
                    elif uu.nome != "llhd.prb_net":
                        raise ErroreConversione(f"{dove}: uso {uu.nome} di un elemento non previsto (Q1)")
                self.usate.add(id(u))
            else:
                raise ErroreConversione(f"{dove}: uso {u.nome} non previsto (Q1)")
        attesi = range(n_el) if n_el is not None else range(1)
        mancanti = [k for k in attesi if k not in assegnati]
        if mancanti:
            raise ErroreConversione(f"{dove}: elementi senza assegnamento {mancanti} (Q1)")
        self.usate.add(id(op))
        self.reti[ssa] = (n_el, assegnati)
        return self.reti[ssa]

    def _leggi_rete_scalare(self, op):
        """llhd.prb_net che dà un valore intero: rete scalare, o un elemento di una rete array (Q1)."""
        sorg = self.defs.get(op.operandi[0])
        if sorg is not None and sorg.nome == "llhd.net":
            n_el, assegnati = self._rete(op.operandi[0])
            if n_el is not None:
                raise ErroreConversione(f"llhd.prb_net di una rete array letto come scalare (riga {op.riga})")
            return self.val(assegnati[0])
        if sorg is not None and sorg.nome == "llhd.net.array_get":
            _n, assegnati = self._rete(sorg.operandi[0])
            return self.val(assegnati[self._costante(sorg.operandi[1])])
        raise ErroreConversione(f"llhd.prb_net su una forma non prevista alla riga {op.riga} (Q1)")

    def _elemento_costante_di_rete(self, op):
        """Q1b: hw.array_get(prb_net(rete), costante) va diretto al valore assegnato all'elemento."""
        p = self.defs.get(op.operandi[0])
        if p is None or p.nome != "llhd.prb_net":
            return None
        r = self.defs.get(p.operandi[0])
        if r is None or r.nome != "llhd.net":
            return None
        k = self._costante(op.operandi[1])
        if k is None:
            return None
        n_el, assegnati = self._rete(p.operandi[0])
        if n_el is None or not 0 <= k < n_el:
            raise ErroreConversione(f"hw.array_get con indice {k} fuori dalla rete (riga {op.riga}) (Q1)")
        self.usate.add(id(p))
        return assegnati[k]

    def _leggi_array(self, a, idx, w, memo):
        """Lettura di un array all'indice idx; memo per (array, indice) così le catene mux/inject che CIRCT produce
        per le scritture condizionali restano lineari invece di raddoppiare a ogni livello."""
        chiave = (id(a), idx)
        if chiave not in memo:
            memo[chiave] = self._leggi_array_uno(a, idx, w, memo)
        return memo[chiave]

    def _leggi_array_uno(self, a, idx, w, memo):
        f = self.fnx
        if a[0] == "stato":
            return f.op("memr", w, [a[1], idx])
        if a[0] == "firmem":
            raise ErroreConversione("hw.array_get su seq.firmem: forma non prevista")
        if a[0] == "inject":
            _, base, i, v = a
            uguale = f.op("eq", 1, [idx, i])
            return f.op("mux", w, [uguale, v, self._leggi_array(base, idx, w, memo)])
        if a[0] == "mux":
            _, c, x, y = a
            return f.op("mux", w, [c, self._leggi_array(x, idx, w, memo), self._leggi_array(y, idx, w, memo)])
        if a[0] == "create":
            # C0 (fase2/COMPILATORE.md): albero sui bit dell'indice, bit alto in cima, invece di una catena di
            # len(el) mux; un indice oltre gli elementi dà el[0] (elemento 0 dell'array hw), come prima (la catena
            # non trovava nessun k uguale).
            el = a[1]
            wi = f.larghezza(idx)
            bit = self._bit_indice.setdefault(idx, {})  # un extract per (idx, bit) in tutto il modulo
            if len(el) < (1 << wi) or self._indice_ristretto(idx):
                # H6-ter (prudente, come H6): fuori misura il Verilog dà X; qui (prima e dopo C0) vale l'elemento 0
                # dell'array hw, o quello che sceglie CIRCT quando restringe l'indice
                msg = (f"array di {len(el)} elementi letto con un indice a {wi} bit che può uscire: fuori misura "
                       f"qui vale un elemento scelto da CIRCT o dal convertitore, nel Verilog è X, quindi può "
                       f"differire da Verilator (H6-ter)")
                if msg not in self.rapporto["avvisi"]:
                    self.rapporto["avvisi"].append(msg)

            def nodo(lo, liv):                  # elementi lo .. lo + 2^liv - 1; sceglie con il bit liv - 1
                if lo >= len(el):
                    return el[0]
                if liv == 0:
                    return el[lo]
                if liv - 1 not in bit:
                    bit[liv - 1] = f.op("extract", 1, [idx], [liv - 1])
                alto, basso = nodo(lo + (1 << (liv - 1)), liv - 1), nodo(lo, liv - 1)
                return basso if alto == basso else f.op("mux", w, [bit[liv - 1], alto, basso])
            return nodo(0, wi)
        raise ErroreConversione(f"forma di array {a[0]}")

    def _scritture(self, a, mid, memo):
        """Lista ordinata di scritture (abilitazione o None, indirizzo, dato) che portano lo stato a 'a' (G1, H4)."""
        chiave = id(a)
        if chiave in memo:
            return memo[chiave]
        f = self.fnx
        if a[0] == "stato":
            if a[1] != mid:
                raise ErroreConversione("il valore futuro di una memoria parte da un'altra memoria (S3)")
            r = []
        elif a[0] == "inject":
            r = self._scritture(a[1], mid, memo) + [(None, a[2], a[3])]
        elif a[0] == "mux":
            _, c, x, y = a
            sx, sy = self._scritture(x, mid, memo), self._scritture(y, mid, memo)
            p = 0
            while p < min(len(sx), len(sy)) and sx[p] is sy[p]:
                p += 1
            nc = f.op("xor", 1, [c, f.op("const", 1, [], [1])])
            r = sx[:p] + [self._con(c, s) for s in sx[p:]] + [self._con(nc, s) for s in sy[p:]]
        else:
            raise ErroreConversione(f"forma {a[0]} nel valore futuro di una memoria (S3)")
        memo[chiave] = r
        return r

    def _con(self, c, s):
        en, i, v = s
        return (c if en is None else self.fnx.op("and", 1, [c, en]), i, v)

    def _ritarda(self, v, w, lat, nome):
        for k in range(lat):
            r = self.fnx.registro(f"{nome}_d{k}", w, 0, interno=True)
            self.fnx.prossimo(r, v)
            v = r
        return v

    def _porta_lettura(self, op):
        mem = self._array(op.operandi[0])
        if mem[0] != "firmem":
            raise ErroreConversione("read_port su qualcosa che non è seq.firmem")
        mid = mem[1]
        self._usa_clock(op.operandi[2], f"porta di lettura alla riga {op.riga}")
        f, w = self.fnx, self._w(op)
        indirizzo = self.val(op.operandi[1])
        en = self.val(op.operandi[3]) if len(op.operandi) > 3 else None
        lat = self.fnx.mems[mid]["lat_lettura"]
        base = f"{self.fnx.mems[mid]['nome']}_r{op.riga}"
        if lat == 0:
            dato = f.op("memr", w, [mid, indirizzo])
            return dato if en is None else f.op("mux", w, [en, dato, f.op("const", w, [], [0])])
        ind_r = self._ritarda(indirizzo, f.larghezza(indirizzo), lat, base + "_ind")
        en_r = self._ritarda(en if en is not None else f.op("const", 1, [], [1]), 1, lat, base + "_en")
        dato = f.op("memr", w, [mid, ind_r])
        return f.op("mux", w, [en_r, dato, f.op("const", w, [], [0])])

    def _dato_con_maschera(self, mid, indirizzo, dato, maschera, en, w, precedenti=()):
        """Scrittura con maschera (M1). Ritorna (dato, abilitazione): con una sola corsia la maschera entra
        nell'abilitazione; con più corsie la parola si ricompone corsia per corsia dal valore di inizio ciclo, o
        (S8i-bis) dal valore dopo le porte che scrivono prima nello stesso ciclo: `precedenti` = [(en, ind, parola)]."""
        f = self.fnx
        n = self.fnx.mems[mid]["mask"]
        if maschera is None:
            return dato, en
        if n == 1:
            return dato, f.op("and", 1, [en, maschera])
        corsia = w // n
        vecchio = f.op("memr", w, [mid, indirizzo])
        for en_i, ind_i, parola_i in precedenti:
            stesso = f.op("and", 1, [en_i, f.op("eq", 1, [ind_i, indirizzo])])
            vecchio = f.op("mux", w, [stesso, parola_i, vecchio])
        parti = []
        for k in reversed(range(n)):  # concat: prima i bit alti
            bit = f.op("extract", 1, [maschera], [k])
            nuovo = f.op("extract", corsia, [dato], [k * corsia])
            old = f.op("extract", corsia, [vecchio], [k * corsia])
            parti.append(f.op("mux", corsia, [bit, nuovo, old]))
        return f.op("concat", w, parti), en

    @staticmethod
    def _parti(op):
        seg = [int(x) for x in re.search(r'array<i32:([^>]*)>', L.prop(op.proprieta, "operandSegmentSizes")
                                          ).group(1).split(",")]
        it = iter(op.operandi)
        return [[next(it) for _ in range(k)] for k in seg]

    def _scrivi_porte(self, mid, porte):
        """S8i-bis: scritture di una seq.firmem nell'ordine del modulo _ext di firtool: prima le read_write_port
        (ognuna con i suoi blocchi always), poi le write_port dall'ultima alla prima del testo (W0, W1, ...: un solo
        blocco always con port_order, vince l'ultima). La parola di base di ogni porta tiene conto delle precedenti."""
        nome = self.fnx.mems[mid]["nome"]
        if len(porte) > 1 and self.strada != "firrtl":
            # il controllo dei clock diversi (memorie_con_clock_diversi) legge il testo di firtool prima
            # dell'appiattimento, che esiste solo sulla strada firrtl (revisore giro 14)
            raise ErroreConversione(f"memoria {nome}: più porte che scrivono fuori dalla strada firrtl: il controllo "
                                    f"dei clock nel modulo non si può fare (S8i-bis)")
        if len(porte) > 1 and self.wuw.get(mid) != 1:
            raise ErroreConversione(f"memoria {nome}: più porte che scrivono senza port_order (wuw "
                                    f"{self.wuw.get(mid)}): ordine non definito (S8i-bis)")
        rw = [op for op, tipo in porte if tipo == "rw"]
        wp = [op for op, tipo in porte if tipo == "w"]
        if rw and len(porte) > 1:
            # ogni read_write_port ha i suoi blocchi always nel modulo _ext: l'ordine con le altre porte non è
            # definito (Verilator lo sceglie da sé); meglio fermarsi che dare un risultato sbagliato (review 20)
            raise ErroreConversione(f"memoria {nome}: porta lettura-scrittura insieme ad altre porte che scrivono: "
                                    f"ordine non definito nel Verilog di firtool (S8i-bis)")
        f = self.fnx
        w = f.mems[mid]["larghezza"]
        precedenti = []
        for op in rw + list(reversed(wp)):
            parti = self._parti(op)
            if op.nome == "seq.firmem.write_port":  # mem, ind, clk, en?, dato, maschera?
                self._usa_clock(parti[2][0], f"porta di scrittura alla riga {op.riga}")
                en = self.val(parti[3][0]) if parti[3] else f.op("const", 1, [], [1])
                dato, maschera = self.val(parti[4][0]), (self.val(parti[5][0]) if parti[5] else None)
            else:  # read_write: mem, ind, clk, en?, wdata, mode, maschera?; scrive con en and modo (J1)
                self._usa_clock(parti[2][0], f"porta lettura-scrittura alla riga {op.riga}")
                en_rw = self.val(parti[3][0]) if parti[3] else f.op("const", 1, [], [1])
                en = f.op("and", 1, [en_rw, self.val(parti[5][0])])
                dato, maschera = self.val(parti[4][0]), (self.val(parti[6][0]) if parti[6] else None)
            indirizzo = self.val(parti[1][0])
            parola, en_eff = self._dato_con_maschera(mid, indirizzo, dato, maschera, en, w, precedenti)
            f.scrivi(mid, en_eff, indirizzo, parola)
            precedenti.append((en_eff, indirizzo, parola))
            self.usate.add(id(op))

    def _porta_lettura_scrittura(self, op):
        seg = [int(x) for x in re.search(r'array<i32:([^>]*)>', L.prop(op.proprieta, "operandSegmentSizes")
                                          ).group(1).split(",")]
        it = iter(op.operandi)
        parti = [[next(it) for _ in range(k)] for k in seg]  # mem, ind, clk, en?, wdata, mode, maschera?
        mid = self._array(op.operandi[0])[1]
        self._usa_clock(parti[2][0], f"porta lettura-scrittura alla riga {op.riga}")
        f = self.fnx
        w = self.fnx.mems[mid]["larghezza"]
        indirizzo = self.val(parti[1][0])
        en = self.val(parti[3][0]) if parti[3] else f.op("const", 1, [], [1])
        modo = self.val(parti[5][0])
        # la scrittura (J1, M1) la fa _scrivi_porte con le altre porte della memoria (S8i-bis); qui la lettura: (en and not modo) ritardati di L cicli
        lat = self.fnx.mems[mid]["lat_lettura"]
        base = f"{self.fnx.mems[mid]['nome']}_rw{op.riga}"
        ind_r = self._ritarda(indirizzo, f.larghezza(indirizzo), lat, base + "_ind")
        en_r = self._ritarda(en, 1, lat, base + "_en")
        modo_r = self._ritarda(modo, 1, lat, base + "_modo")
        non_modo = f.op("xor", 1, [modo_r, f.op("const", 1, [], [1])])
        sel = f.op("and", 1, [en_r, non_modo])
        return f.op("mux", w, [sel, f.op("memr", w, [mid, ind_r]), f.op("const", w, [], [0])])

    # ---------- tutto ----------
    def converti(self):
        self._stato()
        f = self.fnx
        for op in self.corpo:
            self._base = op
            if op.nome == "seq.firreg":
                nome = (L.prop(op.proprieta, "name") or "").strip('"')
                if op.risultati[0] in self.array_memo:
                    mid = self.array_memo[op.risultati[0]][1]
                    for en, i, v in self._scritture(self._array(op.operandi[0]), mid, {}):
                        f.scrivi(mid, en if en is not None else f.op("const", 1, [], [1]), i, v)
                    continue
                d = self.val(op.operandi[0])
                if op.risultati[0] in self.reg_asincroni:  # S8c-bis: al fronte, con il reset alto, prende v
                    q, r_val, v_val = self.reg_asincroni[op.risultati[0]]
                    f.prossimo(q, f.op("mux", f.larghezza(d), [r_val, v_val, d]))
                    continue
                if len(op.operandi) == 4:  # reset sincrono: mux(reset, valore, dato) (G4)
                    d = f.op("mux", f.larghezza(d), [self.val(op.operandi[2]), self.val(op.operandi[3]), d])
                elif len(op.operandi) != 2:
                    raise ErroreConversione(f"registro {nome}: forma con {len(op.operandi)} operandi non prevista")
                f.prossimo(self.valori[op.risultati[0]], d)
            elif op.nome == "seq.firmem.write_port":
                mem = self._array(op.operandi[0])
                if mem[0] != "firmem":
                    raise ErroreConversione(f"write_port su qualcosa che non è seq.firmem (riga {op.riga})")
                self.porte_scrittura.setdefault(mem[1], []).append((op, "w"))
            elif op.nome == "seq.firmem.read_write_port":
                self.val(op.risultati[0])
                self.porte_scrittura.setdefault(self._array(op.operandi[0])[1], []).append((op, "rw"))
        for mid, porte in self.porte_scrittura.items():
            self._base = porte[0][0]
            self._scrivi_porte(mid, porte)
        self._base = None
        for op in self.corpo:
            if op.nome == "llhd.net":
                self._rete(op.risultati[0])  # Q1: anche le reti non lette devono avere la forma prevista
        uscita = [o for o in self.corpo if o.nome == "hw.output"]
        if len(uscita) != 1:
            raise ErroreConversione("hw.output mancante")
        self.usate.add(id(uscita[0]))
        if len(uscita[0].operandi) != len(self.uscite_porte):
            raise ErroreConversione("numero di uscite diverso dalle porte")
        for (_v, nome, tipo), ssa in zip(self.uscite_porte, uscita[0].operandi):
            if L.larghezza(tipo) is None:
                raise ErroreConversione(f"uscita {nome} di tipo {tipo} non supportata")
            f.uscita(nome, self.val(ssa))
        self._controlla_scartate()
        self._controlla_indici()
        if self.mappa:
            self.rapporto["mappa"] = self._mappa()
        return f

    # ---------- L3: mappa operazione -> istanza ----------
    def _ist_corrente(self):
        op = self._pila[-1] if self._pila else self._base
        return istanze.marchio_istanza(op.loc) if op is not None else None

    def _aggancia_mappa(self):
        """avvolge op/registro/memoria di questo Fnx: ogni id nuovo prende l'istanza dell'operazione MLIR corrente."""
        f = self.fnx
        for nome, dove in (("op", self.ist_nodo), ("registro", self.ist_stato), ("memoria", self.ist_stato)):
            originale = getattr(f, nome)

            def nuova(*a, _o=originale, _d=dove, **k):
                i = _o(*a, **k)
                _d.setdefault(i, self._ist_corrente())
                return i
            setattr(f, nome, nuova)

    def _togli_marchi_porta(self, corpo):
        """I comb.or di un operando con il marchio fnxporta (istanze.py) si tolgono prima della conversione e ogni loro
        uso punta di nuovo al valore originale: il convertitore vede il grafo di prima, con i suoi controlli sulla
        forma (reset asincrono da ingresso, costanti, ...). Il valore della porta si legge alla fine."""
        alias = {}
        resto = []
        for op in corpo:
            porta = istanze.marchio_porta(op.loc)
            if porta is not None:
                if op.nome != "comb.or" or len(op.operandi) != 1 or len(op.risultati) != 1:
                    raise ErroreConversione(f"marchio di porta su {op.nome} alla riga {op.riga}: atteso comb.or di un "
                                            f"solo operando (L3)")
                if porta in self.porte_ssa:
                    raise ErroreConversione(f"porta {porta} marcata due volte (L3)")
                alias[op.risultati[0]] = op.operandi[0]
                self.porte_ssa[porta] = op.risultati[0]
            else:
                resto.append(op)

        def radice(x):
            while x in alias:
                x = alias[x]
            return x
        self.porte_ssa = {k: radice(v) for k, v in self.porte_ssa.items()}

        def rifai(ops):
            for op in ops:
                op.operandi = [radice(a) for a in op.operandi]
                for regione in op.regioni:
                    for _args, sotto in regione:
                        rifai(sotto)
        rifai(resto)
        return resto

    def _mappa(self):
        f = self.fnx
        for porta, ssa in self.porte_ssa.items():
            if ssa in self.valori:
                self.porte_val[porta] = self.valori[ssa]
        senza = sorted(set(self.porte_ssa) - set(self.porte_val))
        return {"nodi": {i: self.ist_nodo.get(i) for i in f.nodi},
                "registri": {d["nome"]: self.ist_stato.get(i) for i, d in f.regs.items()},
                "memorie": {d["nome"]: self.ist_stato.get(i) for i, d in f.mems.items()},
                "porte": {f"{p}|{n}": v for (p, n), v in sorted(self.porte_val.items())},
                "porte_senza_valore": [f"{p}|{n}" for p, n in senza]}

    def _controlla_scartate(self):
        """J2 e H3: quello che non è stato convertito si scarta solo se è sicuro, altrimenti errore."""
        scart = self.rapporto["scartate"]
        for op in self.corpo:
            if id(op) in self.usate:
                continue
            n = op.nome
            if n == "llhd.prb_net":
                # lettura di una rete Q1 (già controllata in converti) che non arriva a stato o uscite
                scart[n] = scart.get(n, 0) + 1
                continue
            if n.startswith("llhd."):
                raise ErroreConversione(f"resta {n} alla riga {op.riga}: processo non convertito da CIRCT (S2)")
            # senza effetto su stato e uscite, si scartano e si contano: dialetti scartabili e clock; logica che
            # serve solo ad assert/printf scartate; S8f: porta di lettura che non serve a nessuno stato né uscita
            if n.startswith(DIALETTI_SCARTABILI + ("comb.", "hw.constant", "hw.aggregate_constant", "hw.array_",
                                                  "hw.wire", "arith.select", "hw.bitcast")) \
                    or n in ("seq.from_clock", "seq.to_clock", "seq.firmem.read_port"):
                scart[n] = scart.get(n, 0) + 1
                continue
            if n == "hw.instance":
                modulo = L.prop(op.proprieta, "moduleName").strip("@").strip('"')
                if modulo in self.estern:
                    k = f"hw.instance (esterno {modulo})"
                    scart[k] = scart.get(k, 0) + 1
                    continue
            raise ErroreConversione(f"operazione {n} alla riga {op.riga} non convertita e non scartabile (J2)")

    def _indice_ristretto(self, idx, passi=8):
        """Vero se l'indice è la forma con cui CIRCT ristringe un indice Verilog più largo della memoria:
        mux(c, extract(x più largo), costante) (o al contrario). Segue i registri interni dei ritardi (I1)."""
        f = self.fnx
        for _ in range(passi):
            if idx in f.regs and f.regs[idx]["interno"]:
                idx = f.regs[idx]["next"]
                continue
            break
        nodo = f.nodi.get(idx)
        if nodo is None or nodo[0] != "mux":
            return False
        a, b = nodo[2][1], nodo[2][2]
        for x, y in ((a, b), (b, a)):
            nx, ny = f.nodi.get(x), f.nodi.get(y)
            if ny is not None and ny[0] == "const" and nx is not None and nx[0] == "extract" \
                    and f.larghezza(nx[2][0]) > f.larghezza(idx):
                return True
        return False

    def _controlla_indici(self):
        """H6/J3: avviso per le memorie il cui indice può uscire dalla profondità: indice più largo della
        profondità, oppure indice Verilog più largo che CIRCT ha ristretto (la lettura fuori misura è X nel
        Verilog: CIRCT e Verilator possono scegliere parole diverse)."""
        f = self.fnx
        indici = [(n[2][0], n[2][1], "lettura") for n in f.nodi.values() if n[0] == "memr"]
        for mid, d in f.mems.items():
            indici += [(mid, ind, "scrittura") for _en, ind, _v in d["scritture"]]
        for mid, idx, tipo in indici:
            prof = f.mems[mid]["profondita"]
            nome = f.mems[mid]["nome"]
            if tipo == "lettura" and (1 << f.larghezza(idx)) > prof:
                msg = f"memoria {nome}: indice a {f.larghezza(idx)} bit su {prof} elementi, può uscire (H6)"
            elif self._indice_ristretto(idx):
                fuori = "il valore letto è X nel Verilog" if tipo == "lettura" else \
                    "il Verilog ignora la scrittura, CIRCT la porta su un indirizzo valido"
                msg = f"memoria {nome}: {tipo} con un indice Verilog più largo della memoria, ristretto da CIRCT: " \
                      f"fuori misura {fuori}, quindi può differire da Verilator (H6)"
            else:
                continue
            if msg not in self.rapporto["avvisi"]:
                self.rapporto["avvisi"].append(msg)

def converti_testo(testo_mlir, strada="mlir", mappa=False):
    risultato = {}

    def lavoro():
        try:
            c = Convertitore(L.leggi(testo_mlir), strada, mappa)
            risultato["fnx"] = c.converti()
            risultato["rapporto"] = c.rapporto
        except BaseException as e:  # passato al chiamante
            risultato["errore"] = e

    # i circuiti grandi hanno catene lunghe: ricorsione profonda in un thread con pila grande
    sys.setrecursionlimit(2_000_000)
    threading.stack_size(1 << 29)
    t = threading.Thread(target=lavoro)
    t.start()
    t.join()
    if "errore" in risultato:
        raise risultato["errore"]
    return risultato["fnx"], risultato["rapporto"]


def main(argv):
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("strada", choices=["verilog", "firrtl"])
    p.add_argument("file", nargs="+")
    p.add_argument("--top")
    p.add_argument("-D", action="append", default=[])
    p.add_argument("-o", required=True)
    p.add_argument("--salva-mlir")
    p.add_argument("--annotazioni")
    p.add_argument("--mappa-istanze", metavar="FILE.ist.json",
                   help="L3: scrive l'istanza di ogni nodo e le porte delle istanze (solo strada firrtl). Il .fnx "
                        "non cambia, tranne il numero di riga MLIR nei nomi dei registri interni delle memorie "
                        "(_r/_w/_rw<riga>_): confronto con idee-fable/uguale_mappa.py")
    p.add_argument("--ignora-annotazioni-sconosciute", action="store_true",
                   help="passa --disable-annotation-unknown a firtool (S8d); il Verilog per Verilator va fatto uguale")
    a = p.parse_args(argv)
    if a.strada == "verilog" and not a.top:
        p.error("la strada verilog vuole --top")
    if a.ignora_annotazioni_sconosciute and a.strada != "firrtl":
        p.error("--ignora-annotazioni-sconosciute vale solo per la strada firrtl")
    if a.mappa_istanze and a.strada != "firrtl":
        p.error("--mappa-istanze vale solo per la strada firrtl")
    if a.strada != "verilog" and len(a.file) != 1:
        p.error(f"la strada {a.strada} vuole un solo file")
    info = {}
    try:
        if a.strada == "verilog":
            testo, info = mlir_da_verilog([os.path.abspath(x) for x in a.file], a.top, a.D)
        else:
            testo, info = mlir_da_firrtl(a.file[0], a.annotazioni, a.ignora_annotazioni_sconosciute,
                                         bool(a.mappa_istanze))
        if a.salva_mlir:
            open(a.salva_mlir, "w").write(testo)
        fnx, rapporto = converti_testo(testo, a.strada, bool(a.mappa_istanze))
        if a.mappa_istanze:
            import json
            mappa = rapporto.pop("mappa")
            conti = istanze.controlla_mappa(mappa)
            mappa["info"] = dict(info.get("istanze", {}), **conti)
            # limite noto (L3): i moduli che firtool fonde nel padre non hanno confine. Conta solo le InlineAnnotation del
            # file --annotazioni (Rocket le ha tutte lì); None = nessun file: quelle scritte dentro il .fir non si contano
            mappa["info"]["moduli_fusi_nel_padre_InlineAnnotation"] = (
                classi_annotazioni(a.annotazioni).get("firrtl.passes.InlineAnnotation", 0) if a.annotazioni else None)
            with open(a.mappa_istanze, "w") as g:
                json.dump(mappa, g, indent=0, sort_keys=True)
            print(f"  mappa delle istanze (L3): {mappa['info']}")
    except (ErroreConversione, ErroreFnx, istanze.ErroreIstanze) as e:
        print(f"ERRORE: {e}", file=sys.stderr)
        return 2
    with open(a.o, "w") as f:
        f.write(fnx.testo())
    rapporto.update(info)
    print(f"{fnx.nome}: {len(fnx.nodi)} operazioni, {len(fnx.regs)} registri, {len(fnx.mems)} memorie, "
          f"{len(fnx.ingressi)} ingressi, {len(fnx.uscite)} uscite")
    for k, v in sorted(rapporto["scartate"].items()):
        print(f"  scartate: {k} x{v}")
    for m in rapporto["avvisi"]:
        print(f"  AVVISO: {m}")
    if info:
        print(f"  rapporto di pulizia e annotazioni (S2, S8d, S8l): {info}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
