"""Prova 6: la griglia (corretta dopo la revisione esterna). Salta i punti già fatti.
1. Nlib a 4 sandbox: la soglia è il suo p99 + 0,5 s (N a 4 lavora già sotto pressione: revisione, punto 4).
2. N, K (swappiness 60), S, F: K = 4, 8, ... 48, fino al primo che non regge; swappiness 100 si prova dal primo
   punto dove 60 non regge (per tempo: una griglia intera in più costerebbe ore).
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
for cond, sw in (("N", "60"), ("K", "60")):
    m[cond + (sw if cond == "K" else "")] = cerca(cond, sw)
# swappiness 100 si prova sul primo punto dove 60 non regge; se lì regge, si continua la griglia con 100
m["K100"] = cerca("K", "100", m["K60"] + 4) if m["K60"] < 48 else 0
for cond in ("S", "F"):
    m[cond] = cerca(cond)
print("passo 4:", m, flush=True)
# rifinitura a passo 1 sopra il massimo, per TUTTE e due le swappiness (revisione gstack, punto 1)
base_k = max(m["K60"], m["K100"])
for sw in ("60", "100"):
    if 4 <= base_k < 48:
        m["K" + sw] = max(m["K" + sw], cerca("K", sw, base_k + 1, 1, base_k + 3)) if m["K" + sw] >= base_k else m["K" + sw]
for c in ("F", "S"):
    if 4 <= m[c] < 48:
        m[c] = max(m[c], cerca(c, "60", m[c] + 1, 1, m[c] + 3))
print("rifinito:", m, flush=True)
swk = "100" if m["K100"] > m["K60"] else "60"
kmax = m["K" + swk]
obiettivo = math.ceil(1.3 * kmax)
for c in ("S", "F"):
    print(f"{c} vale se regge {obiettivo}: regge fino a {m[c]} ->", "VALE (da confermare a 1x e con le ripetizioni)"
          if m[c] >= obiettivo else "NON VALE", flush=True)
# punto decisivo a 1x: 900 s, cioè lo stesso tratto di sessione dei punti a 3x (revisione gstack, punto 7)
DURATA_1X = str(int(float(DURATA) * 3))
if kmax >= 4:
    for cond, sw, k in (("K", swk, kmax), ("S", "60", obiettivo), ("F", "60", obiettivo)):
        if cond != "K" and m[cond] < obiettivo:
            continue  # non regge già a 3x: il punto a 1x non cambierebbe il verdetto
        nome = f"{D}/{cond}{sw if cond == 'K' else ''}_{k:02d}_x1.json"
        if not os.path.exists(nome):
            subprocess.run(["timeout", "5400", "python3", f"{QUI}/banco.py", cond, str(k), "1", DURATA_1X, nome, L, sw],
                           stdout=open(nome + ".log", "w"), stderr=subprocess.STDOUT)
        r = json.load(open(nome)) if os.path.exists(nome) else {"errore_avvio": "nessun risultato", "oom": ""}
        print("1x", cond, k, "regge" if regge(r, soglia) else "NON regge", flush=True)
# ripetizioni con altri due tratti di sessione sui punti decisivi (plan-eng-review, voce esterna)
for seme in ("1", "2"):
    for cond, sw, k in (("K", swk, kmax), ("K", swk, kmax + 1), ("S", "60", obiettivo), ("S", "60", m["S"]),
                        ("F", "60", obiettivo), ("F", "60", m["F"])):
        if k < 4:
            continue
        nome = f"{D}/rip{seme}_{cond}{sw if cond == 'K' else ''}_{k:02d}.json"
        if not os.path.exists(nome):
            subprocess.run(["timeout", "3600", "python3", f"{QUI}/banco.py", cond, str(k), "3", DURATA, nome, L, sw],
                           stdout=open(nome + ".log", "w"), stderr=subprocess.STDOUT, env=dict(os.environ, SEME=seme))
        r = json.load(open(nome)) if os.path.exists(nome) else {"errore_avvio": "nessun risultato", "oom": ""}
        print("ripetizione", seme, cond, sw, k, "regge" if regge(r, soglia) else "NON regge", flush=True)
for k in (16, 20, 24, 28, 32):  # Nlib dove si decide: separa la CPU dalla memoria
    punto("Nlib", k)
    print("Nlib", k, "fatto", flush=True)
print("FINE", flush=True)
