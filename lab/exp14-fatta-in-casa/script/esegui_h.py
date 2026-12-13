"""Prova 14: griglia della versione fatta in casa (PIANO.md). Gira sulla macchina della prova 6, dopo il giro 2.
Uso: python3 esegui_h.py GIRO2 CARTELLA H1=<comando> [H2=<comando>]
GIRO2 = cartella dei risultati del giro 2 (riassunto.json e s<seme>_Nlib_04.json); CARTELLA = risultati nuovi.
Ordine (PIANO.md):
1. controlli prima: K (banco.py del giro 2) al massimo e al massimo + 1 del seme 0; S con banco_h.py al suo massimo
   in ogni seme (picco di RAM del demone misurato come per H) e al massimo + 1 del seme 0;
2. per ogni seme: massimo di H1, poi di H2, con la ricerca del giro 2 (funzione massimo copiata identica), partenza
   dal massimo di K del giro 2 di quel seme (la stessa partenza di S);
3. il massimo del miglior H si rifà una volta per seme (deve reggere due volte);
4. controlli dopo: gli stessi punti di K e S del passo 1 (seme 0).
Un punto con campi di integrità cambiati squalifica il costruttore (si scrive e si ferma la sua griglia).
Il prezzo della RAM del demone (K effettivo) si calcola in analisi, non qui."""
import json, os, shlex, subprocess, sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.dont_write_bytecode = True  # non riscrivere i .pyc della prova 6 (sono nel repo)
P6 = os.path.normpath(f"{QUI}/../../exp9-densita-vera/script")
sys.path.insert(0, P6)
from regola import q, regge  # noqa: E402

G2, D = sys.argv[1], sys.argv[2]
DEMONI = dict(a.split("=", 1) for a in sys.argv[3:])
L, DURATA = "1024", "300"
MIN, TETTO = 4, 48
os.makedirs(D, exist_ok=True)
R2 = json.load(open(f"{G2}/riassunto.json"))
SQUALIFICATI = {}


class Squalifica(Exception):
    pass


def carica(cond, k, seme, sw="60", rip=""):
    """cond: K (banco.py della prova 6), S o H1/H2 (banco_h.py). Un punto senza risultato ferma tutto."""
    nome = f"{D}/s{seme}_{cond}{sw if cond == 'K' else ''}_{k:02d}{rip}.json"
    if not os.path.exists(nome):
        if cond == "K":
            cmd = ["python3", f"{P6}/banco.py", "K", str(k), "3", DURATA, nome, L, sw]
            env = dict(os.environ, SEME=seme)
        else:
            cmd = ["python3", f"{QUI}/banco_h.py", "H" if cond.startswith("H") else cond, str(k), "3", DURATA, nome, L, sw]
            env = dict(os.environ, SEME=seme, DEMONE=DEMONI.get(cond, ""))
        subprocess.run(["timeout", "3600"] + cmd, stdout=open(nome + ".log", "w"), stderr=subprocess.STDOUT, env=env)
    if not os.path.exists(nome):
        print("PUNTO SENZA RISULTATO", nome, "- mi fermo", flush=True)
        sys.exit(2)
    r = json.load(open(nome))
    if r.get("integrita", {}).get("cambi"):
        print("INTEGRITA CAMBIATA", nome, r["integrita"]["cambi"][:3], flush=True)
        if cond.startswith("H"):
            SQUALIFICATI[cond] = nome
            raise Squalifica(cond)
    if r.get("thread_morti"):
        print("THREAD MORTI", nome, r["thread_morti"][:3], flush=True)
    return r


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
    return base + 0.5


def controlli(quando):
    s0 = soglia("0")
    k, s = R2["0"]["K"], R2["0"]["S"]
    kk = "60" if R2["0"]["K60"] >= R2["0"]["K100"] else "100"
    out = {}
    for cond, x, sw in (("K", k, kk), ("K", k + 1, kk), ("S", s, "60"), ("S", min(s + 1, TETTO), "60")):
        out[f"{cond}{x}"] = regge(carica(cond, x, "0", sw, rip=f"_{quando}"), s0)
    print("controlli", quando, out, flush=True)
    return out


ris = {"prima": controlli("prima"), "semi": {}}
for seme in ("0", "1", "2"):
    sg, r2 = soglia(seme), R2[seme]
    e = dict(soglia=round(sg, 3), K_giro2=r2["K"], S_giro2=r2["S"],
             S_rifatto=regge(carica("S", max(r2["S"], MIN), seme, rip="_prezzo"), sg))
    for h in sorted(DEMONI):
        if h in SQUALIFICATI:
            e[h] = "squalificato"
            continue
        try:
            e[h] = massimo(h, seme, sg, max(r2["K"], MIN))
        except Squalifica:
            e[h] = "squalificato"
    validi = {h: e[h] for h in DEMONI if isinstance(e.get(h), int)}
    if validi:
        migliore = max(validi, key=validi.get)
        if validi[migliore] >= MIN:
            e["ripetizione"] = {migliore: regge(carica(migliore, validi[migliore], seme, rip="_rip"), sg)}
    ris["semi"][seme] = e
    print("seme", seme, e, flush=True)
ris["dopo"] = controlli("dopo")
ris["squalificati"] = SQUALIFICATI
json.dump(ris, open(f"{D}/riassunto_h.json", "w"), indent=1)
print("FINE", ris, flush=True)
