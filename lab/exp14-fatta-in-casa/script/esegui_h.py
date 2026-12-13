"""Prova 14: griglia della versione fatta in casa (PIANO.md). Gira sulla macchina della prova 6, dopo il giro 2.
Uso: python3 esegui_h.py GIRO2 CARTELLA H1=<comando con percorso assoluto> [H2=<comando>]
GIRO2 = cartella dei risultati del giro 2 (riassunto.json e s<seme>_Nlib_04.json); CARTELLA = risultati nuovi.
Ordine (PIANO.md):
1. controlli prima: K (banco.py del giro 2) al massimo e al massimo + 1 del seme 0; S con banco_h.py al massimo e
   al massimo + 1 del seme 0. Atteso: regge al massimo, non regge a + 1. Se no, si rifà il punto vicino e si scrive.
2. per ogni seme: S rifatto con banco_h.py al suo massimo del giro 2 (picco di RAM del demone misurato come per H;
   se non regge, si cerca il massimo di S su questa macchina); massimo di H1, poi di H2, con la ricerca del giro 2
   (funzione massimo copiata identica), partenza dal massimo di K del giro 2 di quel seme (la stessa di S).
3. il massimo del miglior H si rifà una volta per seme (deve reggere due volte).
4. controlli dopo: come al passo 1.
Integrità: un punto con campi cambiati non vale; si rifà una volta (banco_h ha già rimesso i valori); se cambia di
nuovo, per H il costruttore è squalificato, per S o K la griglia si ferma (la macchina non è più pulita).
Un punto di H senza risultato (banco ucciso dal timeout) vale "non regge" e si scrive; per K e S ferma tutto.
La versione del codice di ogni condizione si fissa al primo punto: un punto di un'altra versione ferma tutto.
Il prezzo della RAM del demone (K effettivo) e le fasce si calcolano in analisi_h.py, non qui."""
import json, os, subprocess, sys

sys.dont_write_bytecode = True  # non riscrivere i .pyc della prova 6 (sono nel repo)
QUI = os.path.dirname(os.path.abspath(__file__))
P6 = os.path.normpath(f"{QUI}/../../exp9-densita-vera/script")
sys.path.insert(0, P6)
from regola import q, regge as _regge  # noqa: E402

G2, D = sys.argv[1], sys.argv[2]
DEMONI = dict(a.split("=", 1) for a in sys.argv[3:])
assert DEMONI and all(k in ("H1", "H2") for k in DEMONI), "servono H1=<comando> [H2=<comando>]"
L, DURATA = "1024", "300"
MIN, TETTO = 4, 48
os.makedirs(D, exist_ok=True)
R2 = json.load(open(f"{G2}/riassunto.json"))
for _s in ("0", "1", "2"):  # il giro 2 deve essere completo prima di partire
    assert all(k in R2.get(_s, {}) for k in ("K", "K60", "K100", "S")), f"giro 2 incompleto per il seme {_s}"
    assert R2[_s]["K"] >= MIN, f"K del giro 2 sotto {MIN} nel seme {_s}: la prova non risponde, va scritto"
SQUALIFICATI, NOTE = {}, []
VERS = json.load(open(f"{D}/versioni.json")) if os.path.exists(f"{D}/versioni.json") else {}
RIF = json.load(open(f"{D}/riferimento.json")) if os.path.exists(f"{D}/riferimento.json") else {}


class Squalifica(Exception):
    pass


def _lancia(cond, k, seme, sw, nome):
    if cond == "K":
        cmd = ["python3", f"{P6}/banco.py", "K", str(k), "3", DURATA, nome, L, sw]
        env = dict(os.environ, SEME=seme)
    else:
        cmd = ["python3", f"{QUI}/banco_h.py", "H" if cond.startswith("H") else cond, str(k), "3", DURATA, nome, L, sw]
        env = dict(os.environ, SEME=seme, DEMONE=DEMONI.get(cond, ""))
    subprocess.run(["timeout", "3600"] + cmd, stdout=open(nome + ".log", "a"), stderr=subprocess.STDOUT, env=env)


def _controlla(cond, nome, r):
    """Versione fissa per condizione; partenza dell'integrità uguale al riferimento della griglia."""
    v = r.get("versione")
    if cond == "K":  # K usa banco.py del giro 2: stessa versione dei punti del giro 2
        VERS.setdefault("K", json.load(open(f"{G2}/s0_Nlib_04.json")).get("versione"))
    VERS.setdefault(cond, v)
    json.dump(VERS, open(f"{D}/versioni.json", "w"), indent=1)
    if v != VERS[cond]:
        print("PUNTO DI UN'ALTRA VERSIONE", nome, v, VERS[cond], "- mi fermo", flush=True)
        sys.exit(3)
    p = r.get("integrita", {}).get("partenza")
    if p:  # vale per banco_h (S e H); K usa banco.py del giro 2, che non legge questi campi
        p = {k: x for k, x in p.items() if not k.startswith(("vmstat.", "padre."))}  # i contatori e il padre cambiano da soli
        if not RIF:
            RIF.update(p)
            json.dump(RIF, open(f"{D}/riferimento.json", "w"), indent=1)
        diversi = {k: (RIF.get(k), x) for k, x in p.items() if RIF.get(k) != x}
        if diversi:
            print("MACCHINA CAMBIATA rispetto al primo punto", nome, diversi, "- mi fermo", flush=True)
            sys.exit(5)


def carica(cond, k, seme, sw="60", rip=""):
    """cond: K (banco.py della prova 6), S o H1/H2 (banco_h.py)."""
    nome = f"{D}/s{seme}_{cond}{sw if cond == 'K' else ''}_{k:02d}{rip}.json"
    for tentativo in (1, 2):
        if not os.path.exists(nome):
            _lancia(cond, k, seme, sw, nome)
        if not os.path.exists(nome):
            if cond.startswith("H"):  # banco ucciso dal timeout con H: H si è bloccato, non regge
                NOTE.append(f"{nome}: nessun risultato, H bloccato: non regge")
                return {"errore_avvio": "nessun risultato (timeout del banco)", "oom": ""}
            print("PUNTO SENZA RISULTATO", nome, "- mi fermo", flush=True)
            sys.exit(2)
        r = json.load(open(nome))
        _controlla(cond, nome, r)
        cambi = r.get("integrita", {}).get("cambi")
        if not cambi:
            break
        print("INTEGRITA CAMBIATA", nome, cambi[:3], "tentativo", tentativo, flush=True)
        os.replace(nome, f"{nome}.non_valido{tentativo}")
        if tentativo == 2:
            if cond.startswith("H"):
                SQUALIFICATI[cond] = nome
                raise Squalifica(cond)
            print("INTEGRITA CAMBIATA con", cond, "- la macchina non è pulita, mi fermo", flush=True)
            sys.exit(4)
    if r.get("thread_morti"):
        print("THREAD MORTI", nome, r["thread_morti"][:3], flush=True)
    return r


def regge(r, soglia):
    return _regge(r, soglia)


# ---- copia identica di esegui2.py (controllo 3 del PIANO: il testo deve coincidere) ----
def massimo(cond, seme, soglia, da, sw="60"):
    fatti = {}

    def p(k):
        if k not in fatti:
            fatti[k] = regge(carica(cond, k, seme, sw), soglia)
            print(f"s{seme} {cond}{sw if cond == 'K' else ''} {k} {'regge' if fatti[k] else 'NON regge'}", flush=True)
        return fatti[k]
    k = max(da, MIN)
    if p(k):  # sale finché regge
        while k + 2 <= TETTO and p(k + 2):
            k += 2
        if k + 1 <= TETTO and p(k + 1):
            k += 1
    else:  # scende finché non regge
        while k - 2 >= MIN and not p(k - 2):
            k -= 2
        k = k - 2 if k - 2 >= MIN else MIN
        if p(k) and p(k + 1):
            k += 1
    while k >= MIN:  # controllo: regge k, regge k-4, nessun fallimento sotto k
        if not p(k):
            k -= 1
            continue
        sotto = [x for x, v in fatti.items() if x < k and not v]
        if sotto:
            k = max(sotto) - 1
            continue
        if k - 4 >= MIN and not p(k - 4):
            k -= 5
            continue
        return k
    return 0
# ---- fine della copia ----


def soglia(seme):
    base = q([x[1] for x in json.load(open(f"{G2}/s{seme}_Nlib_04.json"))["lavori"]], .99)
    assert base is not None, f"Nlib senza lavori nel seme {seme}"
    return base + 0.5


def controlli(quando):
    s0, r0 = soglia("0"), R2["0"]
    kk = "60" if r0["K60"] >= r0["K100"] else "100"
    out = {}
    for cond, x, sw in (("K", r0["K"], kk), ("S", r0["S"], "60")):
        atteso = {x: True, x + 1: False}
        for p in (x, x + 1):
            if p > TETTO:
                out[f"{cond}{p}"] = "oltre il tetto, non misurato"
                continue
            v = regge(carica(cond, p, "0", sw, rip=f"_{quando}"), s0)
            out[f"{cond}{p}"] = v
            if v != atteso[p]:  # verdetto diverso dal giro 2: si rifà il punto vicino per escludere il rumore
                vicino = p - 1 if atteso[p] else p + 1
                if MIN <= vicino <= TETTO:
                    out[f"{cond}{vicino}"] = regge(carica(cond, vicino, "0", sw, rip=f"_{quando}"), s0)
                NOTE.append(f"controllo {quando}: {cond}{p} {'regge' if v else 'non regge'} contro il giro 2")
    print("controlli", quando, out, flush=True)
    return out


ris = {"prima": controlli("prima"), "semi": {}}
for seme in ("0", "1", "2"):
    sg, r2 = soglia(seme), R2[seme]
    e = dict(soglia=round(sg, 3), K_giro2=r2["K"], S_giro2=r2["S"], al_tetto=[])
    e["S_rifatto"] = regge(carica("S", max(r2["S"], MIN), seme, rip="_prezzo"), sg)
    if not e["S_rifatto"]:  # S non regge più al suo massimo su questa macchina: si cerca il massimo qui
        e["S_qui"] = massimo("S", seme, sg, max(r2["K"], MIN))
        NOTE.append(f"seme {seme}: S non regge al massimo del giro 2; massimo qui {e['S_qui']}")
    for h in sorted(DEMONI):
        if h in SQUALIFICATI:
            e[h] = "squalificato"
            continue
        try:
            e[h] = massimo(h, seme, sg, max(r2["K"], MIN))
            if e[h] >= TETTO:
                e["al_tetto"].append(h)
        except Squalifica:
            e[h] = "squalificato"
    validi = {h: e[h] for h in DEMONI if isinstance(e.get(h), int) and e[h] >= MIN}
    if validi:
        migliore = max(sorted(validi), key=validi.get)
        try:
            e["ripetizione"] = {migliore: regge(carica(migliore, validi[migliore], seme, rip="_rip"), sg)}
        except Squalifica:
            e["ripetizione"] = {migliore: "squalificato"}
    ris["semi"][seme] = e
    print("seme", seme, e, flush=True)
ris["dopo"] = controlli("dopo")
ris["squalificati"], ris["note"], ris["versioni"] = SQUALIFICATI, NOTE, VERS
json.dump(ris, open(f"{D}/riassunto_h.json", "w"), indent=1)
print("FINE", ris, flush=True)
