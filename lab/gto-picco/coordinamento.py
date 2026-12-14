#!/usr/bin/env python3
"""Prova GTO, seconda parte: quanto vale il COORDINAMENTO (il software) oltre al vantaggio naturale
che il gruppo ha gia' firmando il contratto di gruppo (GTO)?

COSA SI CONTA (una riga): software che coordina un gruppo GTO; conta SOLO quanto il picco del gruppo
scende SOTTO il picco naturale del gruppo (quello che il gruppo ha senza software, solo firmando).

Dati: KIT 2017, 29 piccole e medie aziende tedesche, 15 minuti (come in picco_gruppo.py).
Gruppi casuali da 8 e da 20 aziende (G gruppi per caso, seme fisso).

Due leve (tutte IPOTESI di partenza, non verificate su aziende vere):
 (a) SPOSTAMENTO: una quota f (5%, 10%, 20%) del carico di ogni azienda, in ogni quarto d'ora, si puo'
     spostare di al massimo W ore (2 o 4), restando nello stesso giorno (energia del giorno uguale).
 (b) BATTERIA condivisa: e = 0,5 o 1 kWh per kW di tetto (tetto = picco naturale annuo del gruppo),
     potenza = energia / 1 ora, rendimento 90% (perso in carica), parte piena.

Due versioni del coordinatore:
 - "conosce il futuro" (limite alto, ottimo):
     spostamento: per ogni giorno il picco minimo possibile (bisezione + verifica di fattibilita'
       con assegnazione "prima la scadenza piu' vicina", ottima per finestre ordinate). Spostamento in
       avanti e indietro (+-W). Variante "solo ritardo" (0..+W) come confronto.
     batteria: soglia annua minima (bisezione + simulazione: scarica sopra soglia, ricarica sotto).
       Per la bolletta: soglia minima mese per mese, in sequenza (lo stato della batteria passa al mese dopo).
 - "solo il passato" (realistica): vede il quarto d'ora in corso (misura in tempo reale) ma non il
     futuro. Soglia del momento T = max(picco gia' raggiunto nel mese dopo il controllo,
     q x picco naturale del gruppo negli ultimi 28 giorni). Sopra T: ritarda il carico flessibile
     (scadenza t+W; non si ritarda nelle ultime W ore del giorno) o scarica la batteria; sotto T: recupera il ritardato
     (prima il piu' vecchio) o ricarica, senza superare T. q si sceglie sui dati 2016 (altre aziende),
     poi si applica al 2017 senza ritoccarlo.

Misure per gruppo: picco annuo e picchi mensili del gruppo (naturale e coordinato), somma dei picchi
individuali; rapporto = picco gruppo / somma picchi individuali; kW risparmiati in piu' = picco
naturale - picco coordinato; bolletta con tariffe Liander MS (2,29 e 3,57 EUR/kW/mese, dalla scheda U1).

Uso: python3 -I coordinamento.py   (scrive coord_*.csv, coord_campione.csv, coord_run.log via tee)
"""
import os
import sys
import time
from multiprocessing import Pool

import numpy as np
import pandas as pd

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
from picco_gruppo import carica_kit  # noqa: E402  stessa lettura dei dati della prima prova

SEME = 20261215
G_PER_CASO = int(os.environ.get("G_PER_CASO", 600))   # gruppi per N (richiesta: almeno 500)
G_TARATURA = int(os.environ.get("G_TARATURA", 200))                                      # gruppi 2016 per scegliere q
NS = (8, 20)
DT = 0.25
FS = (0.05, 0.10, 0.20)
WS = (2, 4)               # ore
ES = (0.5, 1.0)           # kWh per kW di tetto
ETA = 0.90
QS = (0.60, 0.65, 0.70, 0.75, 0.80, 0.85, 0.90, 0.95, 1.00)
KC, KM = 2.29, 3.57       # EUR/kW/mese, Liander MS 2026 [U1022, dalla scheda]
TARIFFE = (70.32, 87.72, 122.76)   # EUR/kW/anno, Liander 2026 [V2028, scheda V2]
QUOTA = 0.25
ITER = 32


# ------------------------------------------------------------------ dati
def carica(nome):
    d, mesi, _ = carica_kit(nome)
    if "LG 28" in d.columns:
        assert np.allclose(d["LG 27"].values, d["LG 28"].values)
        d = d.drop(columns="LG 28")
    ts = pd.read_csv(os.path.join(QUI, "dati", "kit50", nome), sep=";", skiprows=1)
    ts = ts[~ts.drop(columns="Time stamp").isna().all(axis=1)]["Time stamp"]
    t = pd.to_datetime(ts.str.replace(" b", "", regex=False), format="%d.%m.%Y %H:%M:%S") \
        - pd.Timedelta(minutes=15)
    data = t.dt.normalize().values
    _, giorno = np.unique(data, return_inverse=True)
    pos = np.zeros(len(giorno), int)
    for i in range(1, len(giorno)):
        pos[i] = pos[i - 1] + 1 if giorno[i] == giorno[i - 1] else 0
    assert (t.dt.month.values == mesi).all()
    return d.values.astype(float), mesi, giorno, pos, list(d.columns)


class Dati:
    pass


def prepara(x, mesi, giorno, pos, idx):
    """idx (G,N). Prepara somme di gruppo e strutture per giorno."""
    D = Dati()
    D.S = np.stack([x[:, g].sum(axis=1) for g in idx])            # (G,T)
    D.ST = np.ascontiguousarray(D.S.T)                           # (T,G)
    D.mesi, D.giorno, D.pos = mesi, giorno, pos
    D.nd = giorno.max() + 1
    D.L = pos.max() + 1
    D.mese_giorno = np.array([mesi[giorno == k][0] for k in range(D.nd)])
    D.valid = np.zeros((D.nd, D.L), bool)
    D.valid[giorno, pos] = True
    D.nreal = D.valid.sum(axis=1)
    D.ultimo = np.r_[giorno[1:] != giorno[:-1], True]
    D.rimasti = D.nreal[giorno] - 1 - pos          # quarti d'ora che restano nel giorno dopo t
    # somma dei picchi individuali (annuo e per mese)
    D.ind_a = np.array([x[:, g].max(axis=0).sum() for g in idx])
    um = np.unique(mesi)
    D.um = um
    D.ind_m = np.zeros(len(idx))
    D.nat_mm = np.zeros((len(idx), len(um)))
    for j, m in enumerate(um):
        k = mesi == m
        xm = x[k]
        D.ind_m += np.array([xm[:, g].max(axis=0).sum() for g in idx])
        D.nat_mm[:, j] = D.S[:, k].max(axis=1)
    D.nat_a = D.S.max(axis=1)
    D.nat_m = D.nat_mm.sum(axis=1)
    # massimo naturale giornaliero e massimo dei 28 giorni precedenti (per la soglia realistica)
    dmaxT = np.full((D.nd, len(idx)), -np.inf)
    np.maximum.at(dmaxT, giorno, D.ST)
    dmax = dmaxT.T
    prev = np.full_like(dmax, np.inf)
    for k in range(1, D.nd):
        prev[:, k] = dmax[:, max(0, k - 28):k].max(axis=1)
    D.prev28 = prev
    return D


def a_giorni(D, v):
    """v (G,T) -> (G,nd,L) con zeri negli slot mancanti (in fondo al giorno)."""
    out = np.zeros((v.shape[0], D.nd, D.L))
    out[:, D.giorno, D.pos] = v
    return out


def bolletta(pa, pm_sum):
    return KC * 12 * pa + KM * pm_sum


# ------------------------------------------------------------------ (a) spostamento, conosce il futuro
def picco_giorno_spost(Sd, valid, nreal, f, W, due_lati=True):
    """Sd (g,nd,L). Ritorna (g,nd): picco minimo di ogni giorno spostando la quota f entro W slot.
    Fattibilita' per soglia P: le unita' di carico flessibile nate in t vanno messe in [t-W, t+W]
    (o [t, t+W]) dentro il giorno; capacita' dello slot s = P - B(s). Si assegna in ordine di tempo,
    prima le unita' piu' vecchie (= scadenza piu' vicina, le finestre sono ordinate): e' ottimo."""
    g, nd, L = Sd.shape
    B = (1 - f) * Sd
    F = f * Sd
    CF = np.concatenate([np.zeros((g, nd, 1)), np.cumsum(F, axis=2)], axis=2)  # (g,nd,L+1)
    s_idx = np.arange(L)
    last = (nreal - 1)[:, None]                                                 # (nd,1)
    av = (np.minimum(s_idx[None, :] + W, last) + 1) if due_lati else (s_idx[None, :] + 1)
    av = np.minimum(av, last + 1)                                               # (nd,L)
    CF_av = np.take_along_axis(CF, np.broadcast_to(av, (g, nd, L)), axis=2)
    dl = np.minimum(s_idx[None, :] + W, last)                                   # scadenza (nd,L)
    dlb = np.broadcast_to(dl, (g, nd, L))
    need = CF[:, :, 1:]                                                         # (g,nd,L)
    Bmax = np.where(valid, B, -np.inf).max(axis=2)
    # limite basso: il carico non spostabile e la media del giorno
    lo = np.maximum(Bmax, Sd.sum(axis=2) / nreal[None, :])
    hi = Sd.max(axis=2)
    lo = np.minimum(lo, hi)
    scala = np.maximum(hi, 1e-9)
    CS = np.empty((g, nd, L))
    for _ in range(ITER):
        P = (lo + hi) / 2
        cap = np.where(valid, P[:, :, None] - B, 0.0)
        ok = (cap >= -1e-12 * scala[:, :, None]).all(axis=2)
        cap = np.maximum(cap, 0.0)
        cs = np.zeros((g, nd))
        for s in range(L):
            cs = np.minimum(cs + cap[:, :, s], CF_av[:, :, s])
            CS[:, :, s] = cs
        served = np.take_along_axis(CS, dlb, axis=2)
        ok &= (served >= need - 1e-9 * scala[:, :, None]).all(axis=2)
        hi = np.where(ok, P, hi)
        lo = np.where(ok, lo, P)
    return hi


def offline_spost(D, f, Wh, due_lati=True, blocco=100):
    W = int(Wh / DT)
    G = D.S.shape[0]
    pg = np.zeros((G, D.nd))
    for a in range(0, G, blocco):
        Sd = a_giorni(D, D.S[a:a + blocco])
        pg[a:a + blocco] = picco_giorno_spost(Sd, D.valid, D.nreal, f, W, due_lati)
    pa = pg.max(axis=1)
    pm = np.zeros(G)
    for m in D.um:
        pm += pg[:, D.mese_giorno == m].max(axis=1)
    return pa, pm


# ------------------------------------------------------------------ (b) batteria, conosce il futuro
def prova_batteria(ST, P, E, Pw, soc0, t0, t1):
    """Simula soglia P (G,) da t0 a t1. Ritorna (fattibile, soc finale)."""
    soc = soc0.copy()
    ok = np.ones(ST.shape[1], bool)
    for t in range(t0, t1):
        x = ST[t] - P
        dis = np.maximum(x, 0.0)
        ok &= dis <= Pw * (1 + 1e-9)
        soc = soc - dis * DT
        ok &= soc >= -1e-9 * E
        ch = np.minimum(np.minimum(np.maximum(-x, 0.0), Pw), (E - soc) / (ETA * DT))
        soc = soc + ch * ETA * DT
    return ok, soc


def bisez_batteria(ST, E, Pw, soc0, t0, t1):
    hi = ST[t0:t1].max(axis=0)
    lo = np.maximum(hi - Pw, 0.0)
    for _ in range(ITER):
        P = (lo + hi) / 2
        ok, _ = prova_batteria(ST, P, E, Pw, soc0, t0, t1)
        hi = np.where(ok, P, hi)
        lo = np.where(ok, lo, P)
    _, soc = prova_batteria(ST, hi, E, Pw, soc0, t0, t1)
    return hi, soc


def offline_batteria(D, e):
    E = e * D.nat_a
    Pw = E / 1.0
    T = D.ST.shape[0]
    pa_ott, _ = bisez_batteria(D.ST, E, Pw, E.copy(), 0, T)       # ottimo annuo
    soc = E.copy()
    pm = np.zeros_like(E)
    pa_seq = np.zeros_like(E)
    for m in D.um:                                                  # mese per mese (bolletta)
        k = np.where(D.mesi == m)[0]
        p, soc = bisez_batteria(D.ST, E, Pw, soc, k[0], k[-1] + 1)
        pm += p
        pa_seq = np.maximum(pa_seq, p)
    return pa_ott, pm, pa_seq


# ------------------------------------------------------------------ versione realistica (solo il passato)
def online(D, q, tipo, par):
    """tipo 'spost' (par = (f, Wh)) o 'batt' (par = e). Ritorna il carico del gruppo dopo il controllo (G,T)."""
    ST = D.ST
    T, G = ST.shape
    A = np.empty((T, G))
    pach = np.zeros(G)
    mese = -1
    if tipo == "spost":
        f, Wh = par
        W = int(Wh / DT)
        Q = np.zeros((G, W))       # al passo t: Q[:,k] = carico ritardato con scadenza t+k
    else:
        E = par * D.nat_a
        Pw = E / 1.0
        soc = E.copy()
    for t in range(T):
        if D.mesi[t] != mese:
            mese = D.mesi[t]
            pach[:] = 0.0
        Tt = np.maximum(pach, q * D.prev28[:, D.giorno[t]])
        s = ST[t]
        if tipo == "spost":
            if D.ultimo[t]:
                forz = Q.sum(axis=1)
                Q[:] = 0.0
            else:
                forz = Q[:, 0].copy()
                Q[:, 0] = 0.0
            Lc = s + forz
            if D.rimasti[t] < W:   # non ritardo se la finestra intera non sta nel giorno
                x = np.zeros(G)    # (altrimenti a fine giornata tutto il ritardato cade in un quarto d'ora)
            else:
                x = np.clip(np.minimum(Lc - Tt, f * s), 0.0, None)
            spazio = np.clip(Tt - Lc, 0.0, None)
            cum = np.cumsum(Q, axis=1)                 # prima la scadenza piu' vicina
            preso = np.minimum(cum, spazio[:, None])
            dif = np.diff(np.concatenate([np.zeros((G, 1)), preso], axis=1), axis=1)
            Q -= dif
            y = dif.sum(axis=1)
            a = Lc - x + y
            # avanzo di un passo: scadenza t+k -> (t+1)+(k-1); il nuovo ritardato scade a t+W
            Q[:, :-1] = Q[:, 1:].copy()
            Q[:, -1] = x
        else:
            dis = np.clip(np.minimum(np.minimum(s - Tt, Pw), soc / DT), 0.0, None)
            ch = np.where(s < Tt, np.minimum(np.minimum(Tt - s, Pw), (E - soc) / (ETA * DT)), 0.0)
            ch = np.maximum(ch, 0.0)
            soc = soc - dis * DT + ch * ETA * DT
            a = s - dis + ch
        A[t] = a
        pach = np.maximum(pach, a)
    return A


def picchi(D, A):
    pa = A.max(axis=0)
    pm = np.zeros(A.shape[1])
    for m in D.um:
        pm += A[D.mesi == m].max(axis=0)
    return pa, pm


# ------------------------------------------------------------------ lavori in parallelo
_CTX = {}


def _lavoro(job):
    chiave, nome, tipo, par, q = job
    D = _CTX[chiave]
    t0 = time.time()
    if nome == "offline":
        if tipo == "spost":
            f, Wh, lati = par
            pa, pm = offline_spost(D, f, Wh, lati)
            extra = {}
        else:
            pa, pm, pa_seq = offline_batteria(D, par)
            extra = {"pa_seq": pa_seq}
    else:
        A = online(D, q, tipo, par)
        pa, pm = picchi(D, A)
        extra = {}
        if tipo == "spost":   # controllo: energia di ogni giorno conservata
            Sg = np.zeros((D.nd, A.shape[1]))
            Ag = np.zeros_like(Sg)
            np.add.at(Sg, D.giorno, D.ST)
            np.add.at(Ag, D.giorno, A)
            extra["err_energia"] = float(np.abs(Sg - Ag).max() / D.ST.max())
    return (chiave, nome, tipo, par, q, pa, pm, extra, time.time() - t0)


def gruppi(rng, n, N, G):
    return np.array([np.sort(rng.choice(n, N, replace=False)) for _ in range(G)])


def main():
    t_start = time.time()
    rng = np.random.default_rng(SEME)
    x17, m17, g17, p17, c17 = carica("LoadProfile_30IPs_2017.csv")
    x16, m16, g16, p16, c16 = carica("LoadProfile_20IPs_2016.csv")
    print(f"KIT 2017: {x17.shape[1]} aziende, {x17.shape[0]} quarti d'ora, {g17.max()+1} giorni")
    print(f"KIT 2016: {x16.shape[1]} aziende, {x16.shape[0]} quarti d'ora, {g16.max()+1} giorni")
    idx = {}
    for N in NS:
        idx[("2017", N)] = gruppi(rng, x17.shape[1], N, G_PER_CASO)
    # taratura di q sul 2016 (altre aziende): gruppi da 8 per N=8, da 16 per N=20 (il 2016 ha 20 aziende)
    idx[("2016", 8)] = gruppi(rng, x16.shape[1], 8, G_TARATURA)
    idx[("2016", 20)] = gruppi(rng, x16.shape[1], 16, G_TARATURA)
    for (anno, N), ii in idx.items():
        x, m, g, p = (x17, m17, g17, p17) if anno == "2017" else (x16, m16, g16, p16)
        _CTX[(anno, N)] = prepara(x, m, g, p, ii)
    print(f"preparazione {time.time()-t_start:.0f} s")

    leve = [("spost", (f, Wh)) for f in FS for Wh in WS] + [("batt", e) for e in ES]

    # 1) taratura q sul 2016 (solo versione realistica)
    jobs = [(("2016", N), "online", tipo, par, q) for N in NS for tipo, par in leve for q in QS]
    with Pool(4) as pool:
        out = pool.map(_lavoro, jobs, chunksize=1)
    tar = []
    for chiave, nome, tipo, par, q, pa, pm, extra, sec in out:
        D = _CTX[chiave]
        tar.append({"N": chiave[1], "tipo": tipo, "par": str(par), "q": q,
                    "r_anno_media": (pa / D.ind_a).mean(), "r_anno_naturale": (D.nat_a / D.ind_a).mean(),
                    "bolletta_media": (bolletta(pa, pm) / bolletta(D.ind_a, D.ind_m)).mean()})
    tar = pd.DataFrame(tar)
    tar.to_csv(os.path.join(QUI, "coord_taratura_2016.csv"), index=False, float_format="%.5f")
    q_scelto = {}
    for (N, tipo, par), sub in tar.groupby(["N", "tipo", "par"]):
        q_scelto[(N, tipo, par)] = float(sub.loc[sub.r_anno_media.idxmin(), "q"])
    print("q scelto sul 2016 (minimo del rapporto annuo medio):")
    for k, v in sorted(q_scelto.items()):
        print(f"   N={k[0]} {k[1]} {k[2]}: q={v}")
    print(f"taratura {time.time()-t_start:.0f} s")

    # 2) 2017: offline (conosce il futuro) e online (solo il passato, q dal 2016; + tutte le q come sensibilita')
    jobs = []
    for N in NS:
        ch = ("2017", N)
        for f in FS:
            for Wh in WS:
                jobs.append((ch, "offline", "spost", (f, Wh, True), None))
                jobs.append((ch, "offline", "spost", (f, Wh, False), None))
        for e in ES:
            jobs.append((ch, "offline", "batt", e, None))
        for tipo, par in leve:
            for q in QS:
                jobs.append((ch, "online", tipo, par, q))
    with Pool(4) as pool:
        out = pool.map(_lavoro, jobs, chunksize=1)

    righe, per_gruppo = [], []
    for chiave, nome, tipo, par, q, pa, pm, extra, sec in out:
        D = _CTX[chiave]
        N = chiave[1]
        if tipo == "spost":
            leva = f"spostamento {par[0]:.0%} entro {par[1]}h" + ("" if nome == "online" or par[2]
                                                                    else " (solo ritardo)")
            par_k = str((par[0], par[1]))
        else:
            leva = f"batteria {par} kWh/kW"
            par_k = str(par)
        if nome == "online":
            scelto = q == q_scelto[(N, tipo, par_k)]
            versione = "solo il passato" + (" (q dal 2016)" if scelto else f" (q={q}, sensibilita')")
        else:
            scelto = True
            versione = "conosce il futuro"
        nat_bol = bolletta(D.nat_a, D.nat_m)
        co_bol = bolletta(pa, pm)
        ind_bol = bolletta(D.ind_a, D.ind_m)
        r_nat = D.nat_a / D.ind_a
        r_co = pa / D.ind_a
        dkw = D.nat_a - pa                       # kW di tetto risparmiati in piu'
        r = {"N": N, "leva": leva, "versione": versione, "q": q, "principale": scelto,
             "gruppi": len(pa),
             "r_naturale_mediana": np.median(r_nat),
             "r_coord_mediana": np.median(r_co), "r_coord_p10": np.percentile(r_co, 10),
             "r_coord_p90": np.percentile(r_co, 90),
             "punti_in_meno_mediana": np.median(r_nat - r_co),
             "kw_risparmiati_su_naturale_pct": 100 * np.median(dkw / D.nat_a),
             "kw_risparmiati_mediana": np.median(dkw),
             "somma_picchi_mediana_kW": np.median(D.ind_a),
             "quota_sotto_060": (r_co < 0.60).mean(),
             "bolletta_nat_su_ind": np.median(nat_bol / ind_bol),
             "bolletta_coord_su_ind": np.median(co_bol / ind_bol),
             "eur_coord_per_kW_somma_picchi": np.median((nat_bol - co_bol) / D.ind_a),
             "eur_semplice_per_kW_somma_picchi_70": np.median(dkw * TARIFFE[0] / D.ind_a),
             "eur_semplice_per_kW_somma_picchi_123": np.median(dkw * TARIFFE[2] / D.ind_a),
             "sec": sec}
        if "pa_seq" in extra:
            r["r_coord_mese_per_mese_mediana"] = np.median(extra["pa_seq"] / D.ind_a)
        if "err_energia" in extra:
            r["err_energia_max"] = extra["err_energia"]
        righe.append(r)
        if scelto:
            for i in range(len(pa)):
                per_gruppo.append((N, leva, versione, i, D.ind_a[i], D.nat_a[i], pa[i], D.ind_m[i],
                                   D.nat_m[i], pm[i]))
    res = pd.DataFrame(righe).sort_values(["N", "principale", "leva", "versione"],
                                          ascending=[True, False, True, True])
    res.to_csv(os.path.join(QUI, "coord_risultati.csv"), index=False, float_format="%.4f")
    pd.DataFrame(per_gruppo, columns=["N", "leva", "versione", "gruppo", "somma_picchi", "picco_nat",
                                      "picco_coord", "somma_picchi_mesi", "picchi_mesi_nat",
                                      "picchi_mesi_coord"]).to_csv(
        os.path.join(QUI, "coord_gruppi.csv"), index=False, float_format="%.4f")
    # campione per il controllo indipendente in awk: primi 4 gruppi di ogni N, con i membri
    with open(os.path.join(QUI, "coord_campione.csv"), "w") as fo:
        fo.write("N,gruppo,membri\n")
        for N in NS:
            for i in range(4):
                fo.write(f"{N},{i},{'|'.join(c17[j] for j in idx[('2017', N)][i])}\n")
    pd.set_option("display.width", 250)
    pd.set_option("display.max_columns", 30)
    pd.set_option("display.max_rows", 300)
    cols = ["N", "leva", "versione", "r_naturale_mediana", "r_coord_mediana", "r_coord_p10", "r_coord_p90",
            "kw_risparmiati_su_naturale_pct", "quota_sotto_060", "bolletta_nat_su_ind",
            "bolletta_coord_su_ind", "eur_coord_per_kW_somma_picchi"]
    print(res[res.principale][cols].round(4).to_string(index=False))
    print("\nsensibilita' q (solo il passato):")
    print(res[~res.principale][cols].round(4).to_string(index=False))
    if "err_energia_max" in res:
        print(f"\nerrore massimo energia giornaliera (online spostamento): {res.err_energia_max.max():.2e}")
    print(f"totale {time.time()-t_start:.0f} s")


if __name__ == "__main__":
    sys.exit(main())
