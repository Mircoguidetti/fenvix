"""Giorni guadagnati facendo partire in parallelo i lavori del piano FPGA v3.
Conta: giorni di calendario (STIMATI, dal PIANO-v3 e STIMA-fasi-0-1) dal via della fase 1 alla fine della fase 6.
Fase 0 esclusa (gia' fatta). Attese esterne (si' di Mirco, quota F2) contate 0.
Tre scenari:
  SEQ   = piano attuale: fasi una dopo l'altra, lavori uno dopo l'altro.
  ZERO  = parallelo solo per il lavoro a 0 euro: le spese restano nell'ordine del piano
          (3a dopo la fase 2, SoC grande su r7i dopo la fine della fase 3).
  TUTTO = come ZERO, ma la misura 3a si anticipa (stessi euro, serve il si' di Mirco).
"""
import csv, sys
from collections import OrderedDict

ORDINE = ["1", "2", "3a", "3", "4", "5", "6"]
L = OrderedDict()
for r in csv.DictReader(open(sys.argv[1])):
    r["giorni"] = float(r["giorni"])
    r["dip"] = [d for d in r["dipende_da"].split(";") if d]
    L[r["id"]] = r

def cpm(dip):
    fine, inizio = {}, {}
    def f(i):
        if i not in fine:
            inizio[i] = max([f(d) for d in dip[i]], default=0.0)
            fine[i] = inizio[i] + L[i]["giorni"]
        return fine[i]
    for i in L: f(i)
    return inizio, fine

# SEQ: ogni lavoro dipende dal lavoro precedente nell'ordine del file (fasi in ordine)
ids = sorted(L, key=lambda i: ORDINE.index(L[i]["fase"]))
seq = {i: ([ids[k-1]] if k else []) for k, i in enumerate(ids)}
# ZERO: dipendenze tecniche + vincoli di spesa del piano
zero = {i: list(L[i]["dip"]) for i in L}
zero["A3_PREP"] += ["F2_MARGINE"]
zero["F4_SOC"] += ["F3_REV"]
tutto = {i: list(L[i]["dip"]) for i in L}
tutto["F4_SOC"] += ["F3_REV"]  # anticipare il SoC grande vale 0 giorni (revisore, giro 2): resta nell'ordine del piano

def fine_fase(fine, fase):
    return max(fine[i] for i in L if L[i]["fase"] == fase)

def picco(inizio, fine):
    eventi = sorted(set(inizio.values()))
    return max(sum(1 for i in L if inizio[i] <= t < fine[i]) for t in eventi)

def cammino(dip, inizio, fine):
    i = max(fine, key=fine.get); c = [i]
    while dip[i]:
        i = max(dip[i], key=lambda d: fine[d]); c.append(i)
    return list(reversed(c))

ris = {}
for nome, dip in [("SEQ", seq), ("ZERO", zero), ("TUTTO", tutto)]:
    ini, fin = cpm(dip)
    tot = max(fin.values()); ris[nome] = tot
    print(f"== {nome}: totale {tot:.1f} giorni ({tot/7:.1f} settimane), lavori insieme al massimo: {picco(ini, fin)}")
    print("   fine di ogni fase (giorno):", ", ".join(f"{f}={fine_fase(fin, f):.1f}" for f in ORDINE))
    print("   cammino critico:", " -> ".join(cammino(dip, ini, fin)))
print(f"Guadagno ZERO  = {ris['SEQ']-ris['ZERO']:.1f} giorni")
print(f"Guadagno TUTTO = {ris['SEQ']-ris['TUTTO']:.1f} giorni")

# Con un numero limitato di sessioni Claude che lavorano insieme (K):
# a ogni momento si avvia il lavoro pronto con il cammino restante piu' lungo.
def resto(dip):
    figli = {i: [j for j in L if i in dip[j]] for i in L}
    memo = {}
    def r(i):
        if i not in memo:
            memo[i] = L[i]["giorni"] + max([r(j) for j in figli[i]], default=0.0)
        return memo[i]
    return {i: r(i) for i in L}

def con_k(dip, k):
    pr = resto(dip); fine = {}; in_corso = []; t = 0.0
    while len(fine) < len(L) or in_corso:
        pronti = [i for i in L if i not in fine and i not in [x for x, _ in in_corso]
                  and all(d in fine and fine[d] <= t for d in dip[i])]
        pronti.sort(key=lambda i: -pr[i])
        while pronti and len(in_corso) < k:
            i = pronti.pop(0); in_corso.append((i, t + L[i]["giorni"]))
        if not in_corso: break
        in_corso.sort(key=lambda x: x[1]); i, t = in_corso.pop(0); fine[i] = t
    return max(fine.values())

print("Con un numero limitato di sessioni insieme (K):")
for nome, dip in [("ZERO", zero), ("TUTTO", tutto)]:
    print("  " + nome + ": " + ", ".join(f"K={k}: {con_k(dip, k):.1f} g" for k in (1, 2, 3, 4, 5)))
