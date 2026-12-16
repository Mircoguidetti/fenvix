"""Mappa operazione -> istanza di modulo (lavoro comune L3, docs/rtl-fpga/idee-fable/LAVORO-COMUNE.md).

Passo nostro sul testo `--ir-hw` di firtool, prima di `circt-opt --hw-flatten-modules` (CIRCT non è modificato):
1. ogni modulo istanziato diventa unico per istanza (copia `@Mod__fnx<k>`, l'istanza punta alla copia); gli originali
   rimasti senza istanze si tolgono (l'appiattimento non li cancella);
2. ogni operazione della copia ha la posizione avvolta in una NameLoc `loc("fnxist:<percorso>"(X))`, che le copie
   dell'appiattimento si portano dietro (`inlineRegion` senza `inlineLoc`);
3. ogni porta di uscita intera passa da un `comb.or` di un solo operando (identità; il convertitore lo tratta come
   alias, `converti.py`) con posizione `loc("fnxporta:<percorso>|<porta>"(X))`. Le porte non intere (clock, array,
   strutture) non si marcano e si contano.
Il percorso usa le barre dei nomi dei registri dopo l'appiattimento (`ldut/tile_prci_domain/...`); la cima vale "".

Il convertitore legge i marchi da `op.loc` (`marchio_istanza`, `marchio_porta`).
"""
import re

PREFISSO_IST = "fnxist:"
PREFISSO_PORTA = "fnxporta:"
NOME_COPIA = "__fnx"


class ErroreIstanze(Exception):
    pass


_MODULO = re.compile(r'^(\s*)hw\.module(\.extern)? (?:(private|public) )?@([\w$.]+)')
_ISTANZA = re.compile(r'hw\.instance "([^"]*)" (?:sym @[\w$.]+ )?@([\w$.]+)\(')
_USCITA = re.compile(r'^(\s*)hw\.output(?: (.*?) : (.*?))?( loc\(.*\))?\s*$')
_INTERO = re.compile(r'^i\d+$')
_MARCHIO_IST = re.compile(r'"fnxist:([^"]*)"')
_MARCHIO_PORTA = re.compile(r'"fnxporta:([^"|]*)\|([^"]*)"')


def _dividi(testo, sep=","):
    """divide sulle virgole di primo livello (fuori da (), [], {}, <> e stringhe)."""
    parti, prof, cur, in_str, i = [], 0, [], False, 0
    while i < len(testo):
        c = testo[i]
        if in_str:
            cur.append(c)
            if c == "\\":
                cur.append(testo[i + 1])
                i += 1
            elif c == '"':
                in_str = False
        elif c == '"':
            in_str = True
            cur.append(c)
        elif c in "([{<":
            prof += 1
            cur.append(c)
        elif c in ")]}>":
            if c == ">" and i > 0 and testo[i - 1] == "-":   # freccia "->" dei tipi di funzione
                cur.append(c)
            else:
                prof -= 1
                cur.append(c)
        elif c == sep and prof == 0:
            parti.append("".join(cur).strip())
            cur = []
        else:
            cur.append(c)
        i += 1
    if "".join(cur).strip():
        parti.append("".join(cur).strip())
    return parti


def _fine_loc(riga):
    """(inizio, fine) della posizione ` loc(...)` che chiude la riga, o None."""
    k = riga.rfind(" loc(")
    while k >= 0:
        j, prof, in_str = k + 5, 1, False
        while j < len(riga) and prof:
            c = riga[j]
            if in_str:
                if c == "\\":
                    j += 1
                elif c == '"':
                    in_str = False
            elif c == '"':
                in_str = True
            elif c == "(":
                prof += 1
            elif c == ")":
                prof -= 1
            j += 1
        if prof == 0 and riga[j:].strip() in ("", "{"):
            return k + 1, j
        k = riga.rfind(" loc(", 0, k)
    return None


def _stringa(s):
    if any(c in s for c in '"\\\n|'):
        raise ErroreIstanze(f"nome {s!r} con caratteri non ammessi in un marchio")
    return s


_ALIAS = re.compile(r'^(#loc\d*) = loc\((.*)\)\s*$', re.M)
_USO_ALIAS = re.compile(r'#loc\d*(?![\w])')


def _alias(testo):
    return {m.group(1): m.group(2) for m in _ALIAS.finditer(testo)}


def _espandi(x, alias, prof=0):
    """una posizione con gli alias #locN sostituiti dal loro testo: dentro una NameLoc MLIR non accetta un alias
    definito più avanti nel file (solo `loc(#locN)` al primo livello può riferirsi in avanti)."""
    if prof > 50:
        raise ErroreIstanze("alias di posizione annidati troppo a fondo (ciclo?)")

    def sost(m):
        if m.group(0) not in alias:
            raise ErroreIstanze(f"alias di posizione {m.group(0)} senza definizione")
        return _espandi(alias[m.group(0)], alias, prof + 1)
    return _USO_ALIAS.sub(sost, x)


def _avvolgi(riga, marchio, alias):
    p = _fine_loc(riga)
    if p is None:
        return riga, False
    a, b = p
    dentro = _espandi(riga[a + 4:b - 1], alias)
    return riga[:a] + f'loc("{marchio}"({dentro}))' + riga[b:], True


def _porte_uscita(intestazione):
    """nomi e tipi delle porte `out` dall'intestazione di hw.module."""
    a = intestazione.index("(")
    prof, j = 0, a
    for j in range(a, len(intestazione)):
        if intestazione[j] == "(":
            prof += 1
        elif intestazione[j] == ")":
            prof -= 1
            if prof == 0:
                break
    porte = []
    for p in _dividi(intestazione[a + 1:j]):
        m = re.match(r'out ("(?:[^"\\]|\\.)*"|[\w$.]+) : (.+?)(?: loc\(.*\))?$', p)
        if m:
            tipo = m.group(2).strip()
            if " {" in tipo:          # attributi della porta dopo il tipo (es. hw.exportPort): non fanno parte del tipo
                tipo = tipo[:tipo.index(" {")].strip()
            porte.append((m.group(1).strip('"'), tipo))
    return porte


def _moduli(righe):
    """{nome: (inizio, fine incluse, privato, esterno)} dei moduli hw al primo livello."""
    mod = {}
    i = 0
    while i < len(righe):
        m = _MODULO.match(righe[i])
        if not m:
            i += 1
            continue
        rientro, esterno, vis, nome = m.group(1), bool(m.group(2)), m.group(3), m.group(4)
        if nome in mod:
            raise ErroreIstanze(f"modulo {nome} definito due volte")
        if esterno or not righe[i].rstrip().endswith("{"):
            mod[nome] = (i, i, vis == "private", True)
            i += 1
            continue
        fine = i + 1
        while fine < len(righe) and not re.match(re.escape(rientro) + r'\}( loc\(.*\))?\s*$', righe[fine]):
            fine += 1
        if fine >= len(righe):
            raise ErroreIstanze(f"fine del modulo {nome} non trovata")
        mod[nome] = (i, fine, vis == "private", False)
        i = fine + 1
    return mod


def rendi_unici(hw):
    """-> (testo nuovo, info). info: copie, porte marcate e non marcate (con il motivo), moduli tolti."""
    if NOME_COPIA in hw or PREFISSO_IST in hw or PREFISSO_PORTA.rstrip(":") in hw:
        raise ErroreIstanze("il testo contiene già i nomi riservati del passo (__fnx, fnxist, fnxporta)")
    righe = hw.split("\n")
    alias = _alias(hw)
    mod = _moduli(righe)
    cime = [n for n, (_a, _b, priv, est) in mod.items() if not priv and not est]
    if len(cime) != 1:
        raise ErroreIstanze(f"attesa una sola cima pubblica, trovate {cime}")
    info = {"copie": 0, "porte_marcate": 0, "porte_non_marcate": {}, "moduli_tolti": [], "righe_senza_loc": 0}
    usati = set()
    uscita = []
    contatore = [0]
    n_porta = [0]

    def copia(nome, percorso, nuovo_nome):
        a, b, _priv, _est = mod[nome]
        corpo = righe[a:b + 1]
        intest = corpo[0]
        porte = _porte_uscita(intest)
        if nuovo_nome != nome:
            intest = intest.replace(f"@{nome}(", f"@{nuovo_nome}(", 1)
            if f"@{nuovo_nome}(" not in intest:
                raise ErroreIstanze(f"intestazione di {nome} non riconosciuta")
        fuori = [intest]
        marchio = PREFISSO_IST + _stringa(percorso)
        for r in corpo[1:-1]:
            mi = _ISTANZA.search(r)
            if mi:
                inst, figlio = mi.group(1), mi.group(2)
                if figlio not in mod:
                    raise ErroreIstanze(f"istanza {inst} di un modulo sconosciuto {figlio}")
                if not mod[figlio][3]:          # non esterno: copia unica per questa istanza
                    usati.add(figlio)
                    contatore[0] += 1
                    nn = f"{figlio}{NOME_COPIA}{contatore[0]}"
                    r = r[:mi.start(2) - 1] + "@" + nn + r[mi.end(2):]
                    sotto = (percorso + "/" if percorso else "") + _stringa(inst)
                    uscita.extend(copia(figlio, sotto, nn))
                    info["copie"] += 1
            mo = _USCITA.match(r)
            if mo and mo.group(2):
                r = _marca_uscita(r, mo, porte, percorso, fuori, n_porta, info, alias)
            r, ok = _avvolgi(r, marchio, alias)
            if not ok and r.lstrip().startswith("%"):
                info["righe_senza_loc"] += 1   # resterà senza istanza: il controllo (c) lo ferma
            fuori.append(r)
        fuori.append(corpo[-1])
        return fuori

    cima = cime[0]
    nuove_cima = copia(cima, "", cima)
    a_cima, b_cima = mod[cima][0], mod[cima][1]
    info["moduli_tolti"] = sorted(usati)
    inizio_tolti = {mod[n][0]: mod[n][1] for n in usati}
    risultato = []
    i = 0
    while i < len(righe):
        if i == a_cima:
            risultato.extend(uscita)
            risultato.extend(nuove_cima)
            i = b_cima + 1
            continue
        if i in inizio_tolti:
            i = inizio_tolti[i] + 1
            continue
        risultato.append(righe[i])
        i += 1
    return "\n".join(risultato), info


def _marca_uscita(r, mo, porte, percorso, fuori, n_porta, info, alias):
    rientro, operandi, tipi = mo.group(1), _dividi(mo.group(2)), _dividi(mo.group(3))
    if len(operandi) != len(tipi) or len(operandi) != len(porte):
        raise ErroreIstanze(f"hw.output con {len(operandi)} valori, {len(tipi)} tipi, {len(porte)} porte: {r.strip()}")
    pos = _fine_loc(r)
    loc_x = _espandi(r[pos[0] + 4:pos[1] - 1], alias) if pos else "unknown"
    nuovi = []
    for x, t, (porta, tp) in zip(operandi, tipi, porte):
        if t != tp:
            raise ErroreIstanze(f"porta {porta}: tipo {tp} nell'intestazione, {t} in hw.output")
        if not _INTERO.match(t):
            chiave = "clock" if t == "!seq.clock" else "non intera"
            info["porte_non_marcate"][chiave] = info["porte_non_marcate"].get(chiave, 0) + 1
            nuovi.append(x)
            continue
        n_porta[0] += 1
        y = f"%fnxporta_{n_porta[0]}"
        marchio = f"{PREFISSO_PORTA}{_stringa(percorso)}|{_stringa(porta)}"
        fuori.append(f'{rientro}{y} = comb.or {x} : {t} loc("{marchio}"({loc_x}))')
        info["porte_marcate"] += 1
        nuovi.append(y)
    coda = mo.group(4) or ""
    return f"{rientro}hw.output {', '.join(nuovi)} : {mo.group(3)}{coda}"


def marchio_istanza(loc):
    """percorso dell'istanza dalla posizione di un'operazione, o None se non marcata."""
    m = _MARCHIO_IST.search(loc or "")
    return m.group(1) if m else None


def marchio_porta(loc):
    m = _MARCHIO_PORTA.search(loc or "")
    return (m.group(1), m.group(2)) if m else None


def controlla_mappa(mappa):
    """Controlli (b) e (c) di L3; si ferma alla prima violazione. -> conteggi per il rapporto."""
    senza = [i for i, p in mappa["nodi"].items() if p is None]
    if senza:
        raise ErroreIstanze(f"{len(senza)} nodi FNX-IR senza istanza (primi: {senza[:5]}) (controllo c)")
    anonimi = 0
    for tipo in ("registri", "memorie"):
        for nome, p in mappa[tipo].items():
            if p is None:
                raise ErroreIstanze(f"{tipo[:-1]} {nome} senza istanza (controllo c)")
            if nome.startswith("_anonimo_"):
                anonimi += 1
                continue
            if (p and not nome.startswith(p + "/")) or (not p and "/" in nome):
                raise ErroreIstanze(f"{tipo[:-1]} {nome} dichiarato nell'istanza {p!r}: il percorso non è un prefisso "
                                    f"del nome (controllo b)")
    ist = {p for p in mappa["nodi"].values()} | set(mappa["registri"].values()) | set(mappa["memorie"].values())
    return {"nodi": len(mappa["nodi"]), "istanze_con_nodi": len(ist), "porte": len(mappa["porte"]),
            "porte_senza_valore": len(mappa["porte_senza_valore"]), "stato_anonimo_non_controllato": anonimi}
