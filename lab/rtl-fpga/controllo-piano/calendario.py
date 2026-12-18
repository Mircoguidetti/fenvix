#!/usr/bin/env python3
"""Calendario del piano v4. Cosa si conta: giorni di calendario (fine settimana compresi, come nel piano v3).
Metodo 1 (questo file): visita in ordine topologico ricorsivo; inizio = massimo delle fini delle dipendenze.
Giorno 0 = 16/12/2026, se Mirco dice si il 15 o il 16. Durate = STIMATO.
Confronto: stessi lavori fatti una fase dopo l'altra (0,1,2,3a,3,4,5,6), senza parallelo."""
import csv, datetime, os, functools
qui = os.path.dirname(os.path.abspath(__file__))
L = {r["id"]: r for r in csv.DictReader(open(os.path.join(qui, "lavori.csv")))}
G0 = datetime.date(2026, 12, 16)
@functools.lru_cache(None)
def fine(i):
    return inizio(i) + float(L[i]["giorni"])
@functools.lru_cache(None)
def inizio(i):
    d = L[i]["dipende_da"].split()
    return max([fine(x) for x in d], default=0.0)
import math
def data(g):  # data di fine: il giorno in cui cade la fine (fine 1,0 = sera del giorno 0)
    return (G0 + datetime.timedelta(days=max(0, math.ceil(g) - 1))).strftime("%d/%m/%Y")
def data_inizio(g): return (G0 + datetime.timedelta(days=math.floor(g))).strftime("%d/%m/%Y")
print("id,inizio_g,fine_g,data_fine")
for i in L: print(f"{i},{inizio(i):.1f},{fine(i):.1f},{data(fine(i))}")
fasi = {}
for i, r in L.items():
    t = r["thread"]; a, b = fasi.get(t, (1e9, 0)); fasi[t] = (min(a, inizio(i)), max(b, fine(i)))
print("\nthread,inizio_g,fine_g,data_inizio,data_fine,lavoro_g")
for t, (a, b) in fasi.items():
    lav = sum(float(r["giorni"]) for r in L.values() if r["thread"] == t)
    print(f"{t},{a:.1f},{b:.1f},{data_inizio(a)},{data(b)},{lav:.1f}")
# cammino critico: risali dalla fine del progetto
fin = max(L, key=fine); cam = [fin]
while L[cam[-1]]["dipende_da"]:
    cam.append(max(L[cam[-1]]["dipende_da"].split(), key=fine))
print("\ncammino_critico," + " <- ".join(cam))
print(f"fine_progetto_g,{fine(fin):.1f},{data(fine(fin))},settimane,{fine(fin)/7:.1f}")
# sequenziale: somma dei lavori di ogni fase, attesa quota dentro la 3a
ordine = ["0", "1", "2", "3a", "3", "4", "5", "6"]
s = 0.0
for t in ordine:
    s += sum(float(r["giorni"]) for r in L.values() if r["thread"] == t)
s_q = s + float(L["Q"]["giorni"])  # in fila la quota si chiede all'inizio della 3a e si aspetta tutta
inst = sum(float(r["giorni"]) for r in L.values() if r["descrizione"].startswith("installazione"))
si = sum(float(r["giorni"]) for r in L.values() if r["thread"] == "si")
s_netto = s - inst + si   # in fila: niente installazioni dei thread nuovi, ma le stesse attese dei si
print(f"sequenziale_onesto_g,{s_netto:.1f},(senza installazioni {inst:.1f} g; con attese dei si {si:.1f} g)")
print(f"sequenziale_senza_attesa_quota_g,{s:.1f},settimane,{s/7:.1f}")
print(f"sequenziale_con_attesa_quota_g,{s_q:.1f},settimane,{s_q/7:.1f}")
print(f"risparmio_parallelo_settimane,{(s_netto - fine(fin))/7:.1f}")
print(f"fine_fase4_g,{fasi['4'][1]:.1f},settimane,{fasi['4'][1]/7:.1f},quattro_mesi_settimane,{(datetime.date(2027,4,16)-G0).days/7:.1f}")

# margine dell'attesa quota: di quanto puo allungarsi senza spostare la fine del progetto (passo all'indietro)
tardi = {}
fp = fine(fin)
for i in sorted(L, key=fine, reverse=True):
    succ = [j for j in L if i in L[j]["dipende_da"].split()]
    tardi[i] = min([tardi[j] - float(L[j]["giorni"]) for j in succ], default=fp)
print(f"margine_attesa_quota_g,{tardi['Q'] - fine('Q'):.1f},quota_entro_g,{tardi['Q']:.1f},{data(tardi['Q'])}")
print(f"margine_3a_g,{tardi['3a.4'] - fine('3a.4'):.1f}")

# quanti thread di costruzione lavorano insieme (passo di mezza giornata)
costr = [t for t in fasi if t not in ("attesa", "si")]
picco, quando = 0, []
for h in range(0, int(fp*2)):
    g = h/2 + 0.25
    n = sum(1 for t in costr if any(inizio(i) <= g < fine(i) for i in L if L[i]["thread"] == t))
    if n > picco: picco, quando = n, []
    if n == picco: quando.append(g - 0.25)
def intervalli(v):
    out, a, b = [], v[0], v[0]
    for x in v[1:]:
        if x - b > 0.5: out.append((a, b + 0.5)); a = x
        b = x
    out.append((a, b + 0.5)); return out
print("picco_thread," + str(picco) + "," + " ".join(f"g{a:.1f}-{b:.1f}({data_inizio(a)}-{data(b)})" for a, b in intervalli(quando)))
for i in L:
    if L[i]["thread"] in ("si", "attesa"):
        print(f"margine_{i}_g,{tardi[i] - fine(i):.1f}")
