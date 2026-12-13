"""Prova 6, giro 2 (dopo la gstack review completa; deciso da Claude, da rivedere).
Per ognuno di 3 ordini di sessioni (SEME 0, 1, 2), solo sessioni lunghe almeno quanto la prova:
1. Nlib a 4 sandbox: la soglia di quell'ordine è il suo p99 + 0,5 s;
2. massimo di K (swap del kernel, swappiness 60) e di S (fenvixd senza congelare), cercato in su e in giù:
   da un punto di partenza si sale (o si scende) di 2 finché il verdetto cambia, poi si rifinisce di 1; il massimo
   deve reggere anche a massimo - 4, altrimenti si continua a scendere (la regola vale per tutti i K più piccoli);
3. F a un punto (il massimo di K), per vedere se il congelamento resta pari allo swap del kernel.
Un punto senza risultato (banco morto) NON conta come "non regge": ferma tutto e lo scrive.
Uso: python3 esegui2.py CARTELLA"""
import json, os, subprocess, sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
from regola import q, regge  # noqa: E402

D = sys.argv[1]
L, DURATA = "1024", "300"
os.makedirs(D, exist_ok=True)


def carica(cond, k, seme, sw="60"):
    nome = f"{D}/s{seme}_{cond}{sw if cond == 'K' else ''}_{k:02d}.json"
    if not os.path.exists(nome):
        subprocess.run(["timeout", "3600", "python3", f"{QUI}/banco.py", cond, str(k), "3", DURATA, nome, L, sw],
                       stdout=open(nome + ".log", "w"), stderr=subprocess.STDOUT, env=dict(os.environ, SEME=seme))
    if not os.path.exists(nome):
        print("PUNTO SENZA RISULTATO", nome, "- mi fermo", flush=True)
        sys.exit(2)
    return json.load(open(nome))


def prova(cond, k, seme, soglia):
    ok = regge(carica(cond, k, seme), soglia)
    print(f"s{seme} {cond} {k} {'regge' if ok else 'NON regge'}", flush=True)
    return ok


def massimo(cond, seme, soglia, da):
    fatti = {}

    def p(k):
        if k not in fatti:
            fatti[k] = prova(cond, k, seme, soglia)
        return fatti[k]
    k = da
    if p(k):
        while p(k + 2):
            k += 2
        if p(k + 1):
            k += 1
    else:
        while k > 4 and not p(k - 2):
            k -= 2
        k = max(k - 2, 4) if k > 4 else 4
        if not p(k):
            return 0
        if p(k + 1):
            k += 1
    while k - 4 >= 4 and not p(k - 4):  # deve reggere anche più in basso
        k -= 1
        while k >= 4 and not p(k):
            k -= 1
    return k


ris = {}
for seme in ("0", "1", "2"):
    soglia = q([x[1] for x in carica("Nlib", 4, seme)["lavori"]], .99) + 0.5
    mk = massimo("K", seme, soglia, 16)
    ms = massimo("S", seme, soglia, 24)
    prova("F", max(mk, 4), seme, soglia)
    ris[seme] = dict(soglia=round(soglia, 3), K=mk, S=ms, rapporto=round(ms / max(mk, 1), 2))
    print("ordine", seme, ris[seme], flush=True)
json.dump(ris, open(f"{D}/riassunto.json", "w"), indent=1)
print("FINE", ris, flush=True)
