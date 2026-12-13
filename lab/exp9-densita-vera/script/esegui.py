"""Prova 6: la griglia (corretta dopo la revisione esterna). Salta i punti già fatti.
1. Nlib a 4 sandbox: la soglia è il suo p99 + 0,5 s (N a 4 lavora già sotto pressione: revisione, punto 4).
2. N, K (swappiness 60 e 100), S, F: K = 4, 8, ... 48, fino al primo che non regge.
3. Rifinitura a passo 1 sopra l'ultimo K che regge, per il migliore dei due K e per F e S (revisione, punto 3).
4. F vale se il suo massimo è almeno ceil(1,3 x massimo di K).
5. Punto decisivo rifatto a 1x (tempo reale): F a ceil(1,3 x Kmax) e K a Kmax.
6. Nlib agli stessi K, ogni 8, fino a 40 (riferimento di CPU).
Uso: python3 esegui.py CARTELLA [DURATA_S]"""
import json, math, os, subprocess, sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
from regola import q, regge  # noqa: E402

D = sys.argv[1]
DURATA = sys.argv[2] if len(sys.argv) > 2 else "300"
L = "1024"
os.makedirs(D, exist_ok=True)


def punto(cond, k, sw="60", comp="3"):
    nome = f"{D}/{cond}{sw if cond == 'K' else ''}_{k:02d}{'_x1' if comp == '1' else ''}.json"
    if not os.path.exists(nome):
        subprocess.run(["timeout", "3600", "python3", f"{QUI}/banco.py", cond, str(k), comp, DURATA, nome, L, sw],
                       stdout=open(nome + ".log", "w"), stderr=subprocess.STDOUT)
    return json.load(open(nome)) if os.path.exists(nome) else {"errore_avvio": "nessun risultato", "oom": ""}


soglia = q([x[1] for x in punto("Nlib", 4)["lavori"]], .99) + 0.5
print("soglia", soglia, flush=True)


def cerca(cond, sw="60", da=4, passo=4, fino=48):
    mx = da - passo
    for k in range(da, fino + 1, passo):
        ok = regge(punto(cond, k, sw), soglia)
        print(cond, sw, k, "regge" if ok else "NON regge", flush=True)
        if not ok:
            break
        mx = k
    return mx


m = {}
for cond, sw in (("N", "60"), ("K", "60"), ("K", "100"), ("S", "60"), ("F", "60")):
    m[cond + (sw if cond == "K" else "")] = cerca(cond, sw)
print("passo 4:", m, flush=True)
swk = "100" if m["K100"] > m["K60"] else "60"
for cond, sw, chiave in (("K", swk, "K" + swk), ("F", "60", "F"), ("S", "60", "S")):
    if 4 <= m[chiave] < 48:
        m[chiave] = max(m[chiave], cerca(cond, sw, m[chiave] + 1, 1, m[chiave] + 3))
print("rifinito:", m, flush=True)
kmax = m["K" + swk]
obiettivo = math.ceil(1.3 * kmax)
print(f"F vale se regge {obiettivo}: F regge fino a {m['F']} ->", "VALE" if m["F"] >= obiettivo else "NON VALE",
      flush=True)
if kmax >= 4:
    for cond, sw, k in (("K", swk, kmax), ("F", "60", obiettivo)):
        print("1x", cond, k, "regge" if regge(punto(cond, k, sw, "1"), soglia) else "NON regge", flush=True)
for k in range(8, 41, 8):
    punto("Nlib", k)
    print("Nlib", k, "fatto", flush=True)
print("FINE", flush=True)
