"""Prova 6: la griglia. Per ogni condizione K = 4, 8, 12, ... fino a 48; ci si ferma al primo K che non regge
(la regola chiede che regga anche ogni K più piccolo). N va per primo: dà la soglia (p99 di N a 4 + 0,5 s).
Nlib (nessun limite) si misura agli stessi K raggiunti da F, fino a 40 (oltre non sta nella RAM della macchina).
Salta i punti già fatti. Uso: python3 esegui.py CARTELLA [DURATA_S]"""
import json, os, subprocess, sys

D = sys.argv[1]
DURATA = sys.argv[2] if len(sys.argv) > 2 else "300"
L = "1024"
QUI = os.path.dirname(os.path.abspath(__file__))
os.makedirs(D, exist_ok=True)


def punto(cond, k, sw="60"):
    nome = f"{D}/{cond}{sw if cond == 'K' else ''}_{k:02d}.json"
    if not os.path.exists(nome):
        subprocess.run(["timeout", "3600", "python3", f"{QUI}/banco.py", cond, str(k), "3", DURATA, nome, L, sw],
                       stdout=open(nome + ".log", "w"), stderr=subprocess.STDOUT)
    return nome


def q(v, p):
    v = sorted(v)
    import math
    return v[max(0, math.ceil(p * len(v)) - 1)] if v else None


def regge(nome, soglia):
    if not os.path.exists(nome):
        return False
    r = json.load(open(nome))
    if "errore_avvio" in r:
        return False
    lat = [x[1] for x in r["lavori"]]
    p = q(lat, .99) if len(lat) >= 200 else q(lat, .95)
    ant = [x[0] for x in r["anteprima"]]
    pa = (q(ant, .99) if len(ant) >= 100 else max(ant)) if ant else 0
    err = sum(1 for x in r["lavori"] if not x[2]) + sum(1 for x in r["anteprima"] if not x[1])
    err += int(r["oom"].split("oom_kill ")[1].split()[0]) if "oom_kill " in r["oom"] else 0
    return p is not None and p <= soglia and pa < 1.0 and err == 0


n4 = punto("N", 4)
soglia = q([x[1] for x in json.load(open(n4))["lavori"]], .99) + 0.5
print("soglia", soglia, flush=True)
massimo = {}
for cond, sw in (("N", "60"), ("K", "60"), ("K", "100"), ("S", "60"), ("F", "60")):
    mx = 0
    for k in range(4, 49, 4):
        nome = punto(cond, k, sw)
        ok = regge(nome, soglia)
        print(cond, sw, k, "regge" if ok else "NON regge", flush=True)
        if not ok:
            break
        mx = k
    massimo[cond + (sw if cond == "K" else "")] = mx
print(massimo, flush=True)
for k in range(8, min(40, max(massimo.get("F", 8) + 4, 8)) + 1, 8):
    punto("Nlib", k)
    print("Nlib", k, "fatto", flush=True)
print("FINE", flush=True)
