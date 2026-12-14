#!/usr/bin/env python3
"""U1 - risposta alla revisione (rilievo U1-1), METODO B: simulazione su profili veri.

COSA SI CONTA (una riga): software di coordinamento per un gruppo GTO olandese; si conta SOLO il
valore che dipende dal coordinamento fatto dal software, cioe' quanto il picco del gruppo scende
SOTTO il picco "naturale" che il gruppo avrebbe gia' sommando i profili (la diversita' naturale la
ottiene chiunque firmi il GTO con un EMS qualsiasi, R5001 r.5646-5654).

Metodo (diverso dal metodo A, che e' una formula con rapporti letti nelle fonti):
- dati: 15 minuti, aziende industriali tedesche reali (KIT, Zenodo 3899018, CC-BY 4.0), scaricati in
  calcoli/dati_U1_kit/ (sha256 nel file .out). Pool principale 2016: 20 aziende, picco mediano 457 kW
  (fascia MS). Pool 2017: 29 aziende piccole (picco mediano 28 kW) solo come sensibilita'.
- gruppi casuali di N aziende dello stesso anno; per ognuno si calcola:
  * picco naturale del gruppo (annuo e per mese), senza coordinamento;
  * picco coordinato: il software sposta carichi flessibili come una "batteria virtuale" di potenza
    phi x (picco annuo naturale del gruppo) e durata 2 ore (si sposta al massimo 2 ore di quella
    potenza; l'energia spostata viene recuperata quando il gruppo e' sotto la soglia). Per ogni mese
    si cerca (bisezione) la soglia piu' bassa che il gruppo riesce a non superare mai.
  * phi = 5%, 10%, 15%: IPOTESI, non verificata. Corretto giro 2 (G2-1): U5020 r.42-43 (5,2% / 7,1%) misura
    altro (picchi di rete, alta tensione, tariffe orarie), non e' una conferma di phi. Indizi su un gruppo vero:
    Lage Weide (5 aziende, 8 allacci GV, GTO Stedin): rispettato il contratto per un anno e "10-15% extra" da
    togliere tra le 16 e le 20 [RI005 r.290-292, r.310, detto dal coordinatore, non una misura]; il frigo sposta
    0,5-1 MW [R5007 r.38]. Fluvius/Sweco: load balancing della sola ricarica -26 kW su 828 kW di picco
    [RI001 r.2302-2306, simulazione]. Nota: B sceglie la soglia del mese conoscendo il mese intero: e' un
    MASSIMO; un EMS senza previsione ottiene in media il 62-67% del taglio [REV_U1_giro2_previsione.out].
- tariffa: Liander MS 2026, kWcontract 2,29 e kWmax 3,57 EUR/kW/mese [U1022 r.116-125]; nel GTO le
  due voci si fatturano sul profilo netto del gruppo, kWmax sul massimo del MESE [R5001 r.2048-2051].
  kWcontract di gruppo = picco annuo del gruppo (stessa regola nei due casi, quindi il margine di
  sicurezza si annulla nella differenza).
Uscite per kW di "somma dei picchi individuali", poi scalate su hub delle fonti.
Uso: python3 -I U1_gto_fee_sim.py  (circa 1-2 minuti)
"""
import hashlib
import os

import numpy as np
import pandas as pd

QUI = os.path.dirname(os.path.abspath(__file__))
DATI = os.path.join(QUI, "dati_U1_kit")
KC, KM = 2.29, 3.57          # EUR/kW/mese [U1022]
SEME = 20261214
DT = 0.25                    # ore per passo
ORE_FLEX = 2.0               # durata della batteria virtuale (ipotesi)
PHIS = (0.05, 0.10, 0.15)


def carica(nome):
    d = pd.read_csv(os.path.join(DATI, nome), sep=";", skiprows=1)
    ts = d.pop("Time stamp").str.replace(" b", "", regex=False)
    t = pd.to_datetime(ts, format="%d.%m.%Y %H:%M:%S") - pd.Timedelta(minutes=15)
    vuote = d.isna().all(axis=1)
    d, t = d[~vuote], t[~vuote]
    if "LG 28" in d.columns and np.allclose(d["LG 27"], d["LG 28"]):
        d = d.drop(columns="LG 28")   # colonna duplicata (verificato: identica a LG 27)
    assert not d.isna().any().any()
    return d.values.astype(float), t.dt.month.values


def soglia_mensile(L, bp, be):
    """L: (T, G) carico del gruppo in un mese; bp, be: (G,) potenza kW ed energia kWh della batteria
    virtuale. Ritorna (G,) la soglia minima mantenibile (bisezione, 18 passi)."""
    T, G = L.shape
    hi = L.max(axis=0)
    lo = np.maximum(hi - bp, 0.0)          # oltre bp non si puo' scendere
    for _ in range(18):
        mid = (lo + hi) / 2
        soc = be.copy()
        ok = np.ones(G, bool)
        for k in range(T):
            x = L[k] - mid
            sc = np.where(x > 0, x * DT, 0.0)                 # energia da spostare
            ok &= (x <= bp + 1e-9) & (soc + 1e-9 >= sc)
            ric = np.where(x < 0, np.minimum(-x, bp) * DT, 0.0)  # recupero sotto soglia
            soc = np.minimum(be, soc - sc + ric)
        hi = np.where(ok, mid, hi)
        lo = np.where(ok, lo, mid)
    return hi


def analizza(X, mesi, idx_gruppi):
    """X (T, n_aziende); idx_gruppi (G, N). Ritorna dizionario di array (G,)."""
    G = idx_gruppi.shape[0]
    S = np.zeros(G); nat_a = np.zeros(G); nat_m = np.zeros(G); ind_m = np.zeros(G)
    L_all = np.stack([X[:, g].sum(axis=1) for g in idx_gruppi], axis=1)   # (T, G)
    for gi, g in enumerate(idx_gruppi):
        S[gi] = X[:, g].max(axis=0).sum()
    nat_a = L_all.max(axis=0)
    um = np.unique(mesi)
    for m in um:
        sel = mesi == m
        nat_m += L_all[sel].max(axis=0)
        for gi, g in enumerate(idx_gruppi):
            ind_m[gi] += X[sel][:, g].max(axis=0).sum()
    out = {"S": S, "nat_a": nat_a, "nat_m": nat_m, "ind_m": ind_m, "n_mesi": len(um)}
    for phi in PHIS:
        bp = phi * nat_a
        be = bp * ORE_FLEX
        tm = np.zeros((len(um), G))
        for j, m in enumerate(um):
            tm[j] = soglia_mensile(L_all[mesi == m], bp, be)
        out[f"co_a_{phi}"] = tm.max(axis=0)
        out[f"co_m_{phi}"] = tm.sum(axis=0)
    return out


def euro(o, phi=None):
    """Costo annuo EUR della componente kW: individuale, gruppo naturale, gruppo coordinato."""
    ind = o["S"] * KC * 12 + o["ind_m"] * KM
    nat = o["nat_a"] * KC * 12 + o["nat_m"] * KM
    if phi is None:
        return ind, nat
    co = o[f"co_a_{phi}"] * KC * 12 + o[f"co_m_{phi}"] * KM
    return ind, nat, co


def main():
    for f in sorted(os.listdir(DATI)):
        if f.endswith(".csv"):
            h = hashlib.sha256(open(os.path.join(DATI, f), "rb").read()).hexdigest()
            print(f"dato {f} sha256 {h}")
    rng = np.random.default_rng(SEME)
    X16, m16 = carica("LoadProfile_20IPs_2016.csv")
    X17, m17 = carica("LoadProfile_30IPs_2017.csv")
    print(f"KIT 2016: {X16.shape[1]} aziende; KIT 2017: {X17.shape[1]} aziende (LG 28 duplicata tolta)")
    casi = [("2016 N=8", X16, m16, 8, 300), ("2016 N=20 (tutte)", X16, m16, 20, 1),
            ("2017 N=8", X17, m17, 8, 300), ("2017 N=20", X17, m17, 20, 300)]
    righe = []
    for nome, X, mesi, N, G in casi:
        if G == 1:
            idx = np.arange(X.shape[1])[None, :]
        else:
            idx = np.array([rng.choice(X.shape[1], N, replace=False) for _ in range(G)])
        o = analizza(X, mesi, idx)
        ind, nat = euro(o)
        print(f"\n== {nome}: {idx.shape[0]} gruppi; costo kW per kW di somma picchi = "
              f"{np.median(ind / o['S']):.2f} EUR/anno (atteso 70,32 se contratto = picco)")
        print(f"   rapporto naturale annuo (picco gruppo / somma picchi): mediana {np.median(o['nat_a']/o['S']):.3f}"
              f"  p10 {np.percentile(o['nat_a']/o['S'],10):.3f}  p90 {np.percentile(o['nat_a']/o['S'],90):.3f}")
        print(f"   rapporto naturale mensile (somma picchi mese gruppo / somma picchi mese individuali): "
              f"mediana {np.median(o['nat_m']/o['ind_m']):.3f}")
        nat_kw = (ind - nat) / o["S"]
        print(f"   risparmio NATURALE (firma GTO + EMS qualsiasi): {np.median(nat_kw):.2f} EUR/kW/anno "
              f"({100*np.median((ind-nat)/ind):.1f}% della voce kW)")
        for phi in PHIS:
            _, nat, co = euro(o, phi)
            c_kw = (nat - co) / o["S"]
            lib = (o["nat_a"] - o[f"co_a_{phi}"]) / o["S"]
            print(f"   phi={phi:.0%}: risparmio da COORDINAMENTO {np.median(c_kw):.2f} EUR/kW/anno "
                  f"(p10 {np.percentile(c_kw,10):.2f}, p90 {np.percentile(c_kw,90):.2f}); "
                  f"kW liberati per crescere {100*np.median(lib):.1f}% della somma picchi")
            righe.append((nome, phi, np.median(nat_kw), np.median(c_kw), np.median(lib),
                          np.median(o["nat_a"] / o["S"])))
    pd.DataFrame(righe, columns=["caso", "phi", "nat_eur_kw", "coord_eur_kw", "kw_liberati_frac",
                                 "rapporto_nat_annuo"]).to_csv(
        os.path.join(QUI, "U1_gto_fee_sim.csv"), index=False)

    # Scala sugli hub delle fonti, con il caso principale (2016 N=8, mediana)
    base = {r[1]: r for r in righe if r[0] == "2016 N=8"}
    print("\n== Fee per hub (caso principale 2016 N=8, mediane), fee 25% del valore da coordinamento")
    hubs = [("hub medio fonti 7,9 x 200 kW", 7.9 * 200), ("7,9 x 400 kW", 7.9 * 400),
            ("20 x 400 kW (caso alto U1)", 20 * 400)]
    BATT = (312.5 * 8 * 0.125, 500 * 8 * 0.125)   # EUR/kW/anno: 8 kWh/kW [U5008], 312-500 EUR/kWh [U5006], 12,5%/anno
    print(f"   valore di 1 kW di crescita = batteria evitata: {BATT[0]:.0f}-{BATT[1]:.0f} EUR/kW/anno")
    for nome, P in hubs:
        for phi in PHIS:
            _, _, nat_kw, c_kw, lib, _ = base[phi]
            tar = P * c_kw
            cr = (P * lib * BATT[0], P * lib * BATT[1])
            print(f"   {nome:30s} phi={phi:.0%}: tariffa {tar:8,.0f} EUR -> fee {0.25*tar:7,.0f}; "
                  f"x500 hub {500*0.25*tar:10,.0f} | crescita {P*lib:5.0f} kW = {cr[0]:8,.0f}-{cr[1]:8,.0f} EUR/anno"
                  f" -> fee25% x500 {500*0.25*cr[0]:12,.0f}-{500*0.25*cr[1]:12,.0f}")
        nat_kw = base[0.10][2]
        print(f"   {nome:30s} (riferimento) risparmio naturale {P*nat_kw:8,.0f} EUR/anno")


if __name__ == "__main__":
    main()
