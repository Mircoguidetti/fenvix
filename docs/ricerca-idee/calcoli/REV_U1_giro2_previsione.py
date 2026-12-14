#!/usr/bin/env python3
"""REVISIONE giro 2 (U1, metodo B). COSA SI CONTA: quanto e' ottimista la simulazione U1_gto_fee_sim.py,
che sceglie la soglia di ogni mese CONOSCENDO gia' tutto il mese (bisezione a posteriori).
Un EMS vero deve fissare la soglia PRIMA. Prova semplice: soglia del mese m = soglia ottima del mese m-1
(scelta a posteriori sul mese prima); si conta in quanti mesi il gruppo la sfora anche usando i carichi
spostabili (stessa "batteria virtuale" phi x picco annuo naturale, 2 ore, stesse regole del file U1).
Dati: calcoli/dati_U1_kit/LoadProfile_20IPs_2016.csv (gli stessi di U1). Seme diverso da U1 (gruppi diversi).
In piu': EMS "senza previsione" (picco_online): quanta parte del taglio del picco MENSILE della simulazione U1
ottiene un EMS che non conosce il futuro.
Secondo modo: lo stesso conteggio rifatto con un ciclo scritto da capo, senza vettori (funzione sfora_lenta)
su 20 gruppi, confrontato con il primo."""
import os
import numpy as np
import pandas as pd

QUI = os.path.dirname(os.path.abspath(__file__))
DT, ORE = 0.25, 2.0

def carica():
    d = pd.read_csv(os.path.join(QUI, "dati_U1_kit", "LoadProfile_20IPs_2016.csv"), sep=";", skiprows=1)
    ts = d.pop("Time stamp").str.replace(" b", "", regex=False)
    t = pd.to_datetime(ts, format="%d.%m.%Y %H:%M:%S") - pd.Timedelta(minutes=15)
    v = d.isna().all(axis=1)
    return d[~v].values.astype(float), t[~v].dt.month.values

def tiene(L, soglia, bp, be):
    soc, ok = be, True
    for x0 in L:
        x = x0 - soglia
        if x > 0:
            sc = x * DT
            if x > bp + 1e-9 or soc + 1e-9 < sc:
                ok = False
            soc = min(be, soc - sc)
        else:
            soc = min(be, soc + min(-x, bp) * DT)
    return ok

def soglia_ottima(L, bp, be):
    hi = L.max(); lo = max(hi - bp, 0.0)
    for _ in range(18):
        mid = (lo + hi) / 2
        if tiene(L, mid, bp, be):
            hi = mid
        else:
            lo = mid
    return hi

def picco_online(L, T0, bp, be):
    # EMS senza conoscere il futuro: parte dalla soglia T0; quando non riesce a stare sotto,
    # la soglia sale al carico netto raggiunto (il picco del mese e' gia' fatto).
    T = T0; soc = be; picco = 0.0
    for x0 in L:
        x = x0 - T
        if x > 0:
            sp = min(x, bp, soc / DT)
            soc -= sp * DT
            netto = x0 - sp
            if netto > T:
                T = netto
        else:
            netto = x0
            soc = min(be, soc + min(-x, bp) * DT)
        picco = max(picco, netto)
    return picco

def sfora_lenta(L, soglia, bp, be):
    # secondo modo: conta i quarti d'ora in cui il carico resta sopra soglia dopo lo spostamento
    soc = be; n = 0
    for i in range(len(L)):
        eccesso = L[i] - soglia
        if eccesso > 0:
            spost = min(eccesso, bp, soc / DT)
            soc -= spost * DT
            if eccesso - spost > 1e-6:
                n += 1
        else:
            soc = min(be, soc + min(-eccesso, bp) * DT)
    return n

X, mesi = carica()
rng = np.random.default_rng(777)
G = 40
for phi in (0.05, 0.10):
    mesi_sforati = 0; mesi_tot = 0; sforati_lenti = 0; picco_extra = []; quota = []
    for g in range(G):
        idx = rng.choice(X.shape[1], 8, replace=False)
        L = X[:, idx].sum(axis=1)
        bp = phi * L.max(); be = bp * ORE
        prec = None
        for m in range(1, 13):
            Lm = L[mesi == m]
            s_ott = soglia_ottima(Lm, bp, be)
            if prec is not None:
                mesi_tot += 1
                ok = tiene(Lm, prec, bp, be)
                nat = Lm.max(); onl = picco_online(Lm, prec, bp, be)
                if nat - s_ott > 1e-6:
                    quota.append((nat - onl) / (nat - s_ott))
                if not ok:
                    mesi_sforati += 1
                    picco_extra.append((s_ott - prec) / prec)
                if g < 20 and (sfora_lenta(Lm, prec, bp, be) > 0) == ok:
                    sforati_lenti += 1  # disaccordo tra i due modi
            prec = s_ott
    print(f"phi={phi:.0%}: mesi con soglia del mese prima SFORATA {mesi_sforati}/{mesi_tot} "
          f"= {100*mesi_sforati/mesi_tot:.0f}%; sforo mediano oltre la soglia "
          f"{100*np.median(picco_extra) if picco_extra else 0:.1f}% ; disaccordi tra i due modi: {sforati_lenti}")
    q = np.array(quota)
    print(f"   EMS senza previsione (soglia iniziale = ottimo del mese prima): taglio del picco mensile ottenuto ="
          f" mediana {100*np.median(q):.0f}% (media {100*q.mean():.0f}%, p10 {100*np.percentile(q,10):.0f}%) di quello"
          f" della simulazione U1 che conosce il mese intero")
