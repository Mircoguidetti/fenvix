"""Prova 6, ripetizioni (sostituisce la parte finale di esegui.py; deciso da Claude, da rivedere).
Il tratto di sessione 1 è risultato più pesante del tratto 0 (swap del kernel cede già a 19, S a 25): per confrontare
servono i massimi di K e di S su ogni tratto, non un punto fisso. Per i tratti 1 e 2:
- K (swappiness 60): si scende da 19 di uno alla volta fino al primo che regge (e si controlla che regga anche -4);
- S: si scende da 28 di uno alla volta fino al primo che regge (idem);
- F: un solo punto a 19 (al tratto 0 regge 19 e non 20), per vedere se F resta pari allo swap del kernel.
Poi S a 25 e 28 sul tratto 0 con il fenvixd corretto (rilettura a pezzi), per separare il tratto dalla correzione;
poi Nlib a 16, 20, 24, 28 (limite di CPU). F all'obiettivo non si ripete: non regge già a 20.
Uso: python3 esegui_rip.py CARTELLA"""
import json, os, subprocess, sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
from regola import q, regge  # noqa: E402

D = sys.argv[1]
L, DURATA = "1024", "300"
soglia = q([x[1] for x in json.load(open(f"{D}/Nlib_04.json"))["lavori"]], .99) + 0.5


def punto(prefisso, cond, k, sw, seme):
    nome = f"{D}/{prefisso}_{cond}{sw if cond == 'K' else ''}_{k:02d}.json"
    if not os.path.exists(nome):
        subprocess.run(["timeout", "3600", "python3", f"{QUI}/banco.py", cond, str(k), "3", DURATA, nome, L, sw],
                       stdout=open(nome + ".log", "w"), stderr=subprocess.STDOUT, env=dict(os.environ, SEME=seme))
    r = json.load(open(nome)) if os.path.exists(nome) else {"errore_avvio": "nessun risultato", "oom": ""}
    ok = regge(r, soglia)
    print(prefisso, cond, sw, k, "regge" if ok else "NON regge", flush=True)
    return ok


def massimo(seme, cond, da):
    """Scende di 1 per i primi 3 punti, poi di 2; quando regge a k dopo un salto di 2, prova k+1."""
    k, passo, fatti = da, 1, 0
    while k >= 4:
        if punto(f"rip{seme}", cond, k, "60", seme):
            if passo == 2 and punto(f"rip{seme}", cond, k + 1, "60", seme):
                k += 1
            if k - 4 >= 4:
                punto(f"rip{seme}", cond, k - 4, "60", seme)  # controllo: regge anche più in basso
            return k
        fatti += 1
        passo = 1 if fatti < 3 else 2
        k -= passo
    return 0


ris = {}
for seme in ("1", "2"):
    ris[seme] = {"K": massimo(seme, "K", 19), "S": massimo(seme, "S", 28)}
    punto(f"rip{seme}", "F", 19, "60", seme)
    print("tratto", seme, ris[seme], "rapporto S/K", round(ris[seme]["S"] / max(1, ris[seme]["K"]), 2), flush=True)
for k in (25, 28):
    punto("rip0nuovo", "S", k, "60", "0")
for k in (16, 20, 24, 28):
    punto("lib", "Nlib", k, "60", "0")
print("FINE", ris, flush=True)
