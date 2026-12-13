"""Prova 6, giro 2 (dopo due gstack review complete; deciso da Claude, da rivedere).
Per ognuno di 3 ordini di sessioni (SEME 0, 1, 2), solo sessioni lunghe almeno quanto la prova:
1. Nlib a 4 sandbox: la soglia di quell'ordine è il suo p99 + 0,5 s;
2. massimo di K (swap del kernel) con swappiness 60 (partenza 16) e con 100, si prende il più alto dei due (come dice
   il PIANO); massimo di S (fenvixd senza congelare). K100 e S partono dal massimo di K60 (stessa partenza, revisione). Ricerca: da un punto di partenza si sale (o si scende) di 2 finché il
   verdetto cambia, poi si rifinisce di 1. Il massimo vale solo se (a) regge, (b) regge anche massimo - 4 e
   (c) nessun punto già misurato sotto di lui è fallito; altrimenti si scende sotto il punto fallito più alto;
3. F a un punto (il massimo di K), per vedere se il congelamento resta pari allo swap del kernel.
Un punto senza risultato (banco morto) o fatto con un'altra versione del codice ferma tutto e lo scrive.
Uso: python3 esegui2.py CARTELLA"""
import json, os, subprocess, sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
from regola import q, regge  # noqa: E402
import hashlib  # noqa: E402

D = sys.argv[1]
L, DURATA = "1024", "300"
MIN, TETTO = 4, 48  # tetto: 49 sessioni abbastanza lunghe; il PIANO dice 48
VERSIONE = hashlib.sha256(b"".join(open(f"{QUI}/{f}", "rb").read()
                                   for f in ("banco.py", "fenvixd.py", "regola.py"))).hexdigest()[:12]
os.makedirs(D, exist_ok=True)


def carica(cond, k, seme, sw="60"):
    nome = f"{D}/s{seme}_{cond}{sw if cond == 'K' else ''}_{k:02d}.json"
    if not os.path.exists(nome):
        subprocess.run(["timeout", "3600", "python3", f"{QUI}/banco.py", cond, str(k), "3", DURATA, nome, L, sw],
                       stdout=open(nome + ".log", "w"), stderr=subprocess.STDOUT, env=dict(os.environ, SEME=seme))
    if not os.path.exists(nome):
        print("PUNTO SENZA RISULTATO", nome, "- mi fermo", flush=True)
        sys.exit(2)
    r = json.load(open(nome))
    if r.get("versione") != VERSIONE:
        print("PUNTO DI UN'ALTRA VERSIONE", nome, r.get("versione"), VERSIONE, "- mi fermo", flush=True)
        sys.exit(3)
    if r.get("thread_morti"):
        print("THREAD MORTI", nome, r["thread_morti"][:3], flush=True)
    return r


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


ris = {}
for seme in ("0", "1", "2"):
    base = q([x[1] for x in carica("Nlib", MIN, seme)["lavori"]], .99)
    if base is None:
        print("Nlib senza lavori, ordine", seme, "- mi fermo", flush=True)
        sys.exit(4)
    soglia = base + 0.5
    k60 = massimo("K", seme, soglia, 16, "60")
    k100 = massimo("K", seme, soglia, max(k60, MIN), "100")
    mk = max(k60, k100)
    ms = massimo("S", seme, soglia, max(mk, MIN))  # stessa partenza di K100: nessun vantaggio a S
    f = regge(carica("F", max(mk, MIN), seme), soglia)
    print(f"s{seme} F {max(mk, MIN)} {'regge' if f else 'NON regge'}", flush=True)
    ris[seme] = dict(soglia=round(soglia, 3), K60=k60, K100=k100, K=mk, S=ms, F_a_Kmax=f,
                     rapporto=round(ms / mk, 2) if mk else None, nota="K non regge nemmeno 4" if not mk else "",
                     al_tetto=[c for c, v in (("K", mk), ("S", ms)) if v >= TETTO])
    print("ordine", seme, ris[seme], flush=True)
json.dump(ris, open(f"{D}/riassunto.json", "w"), indent=1)
print("FINE", ris, flush=True)
