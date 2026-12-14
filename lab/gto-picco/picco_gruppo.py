#!/usr/bin/env python3
"""Prova GTO: quanto vale il picco di un gruppo rispetto alla somma dei picchi dei singoli?

Cosa si conta (per ogni gruppo casuale di N utenze):
  rapporto_anno = max_t( sum_i x_i(t) ) / sum_i max_t x_i(t)
  rapporto_mese = sum_m max_{t in m}( sum_i x_i(t) ) / sum_m sum_i max_{t in m} x_i(t)
                  (somma sui 12 mesi: e' cio' che pesa in una bolletta con "kW max" mensile)
x_i(t) = potenza media dell'utenza i nell'intervallo t (kW).

Dati (vedi README.md):
  KIT  = 50 piccole e medie aziende industriali tedesche, 15 minuti (Zenodo 3899018)
  BDG2 = Building Data Genome 2, edifici non residenziali, 1 ora, 2017, raggruppati per sito

Uso: python3 -I picco_gruppo.py   (scrive risultati.csv, risultati.md, campione_gruppi.csv,
                                   dati/bdg2_2017_pulito.csv)
"""
import os
import sys

import numpy as np
import pandas as pd

QUI = os.path.dirname(os.path.abspath(__file__))
DATI = os.path.join(QUI, "dati")
SEME = 20261214
GRUPPI = 2000          # gruppi casuali per ogni N (richiesta: almeno 1.000)
NS = [5, 10, 20, 30]
MIN_EDIFICI_SITO = 30  # BDG2: tengo solo i siti con almeno 30 edifici buoni


# ---------------------------------------------------------------- caricamento
def carica_kit(nome):
    d = pd.read_csv(os.path.join(DATI, "kit50", nome), sep=";", skiprows=1)
    ts = d.pop("Time stamp").str.replace(" b", "", regex=False)  # " b" = ora ripetuta (cambio ora)
    # il time stamp e' la FINE del quarto d'ora: tolgo 15 min per assegnare il mese giusto
    t = pd.to_datetime(ts, format="%d.%m.%Y %H:%M:%S") - pd.Timedelta(minutes=15)
    vuote = d.isna().all(axis=1)
    d, t = d[~vuote], t[~vuote]
    assert not d.isna().any().any(), "valori mancanti non previsti"
    return d, t.dt.month.values, int(vuote.sum())


def pool_kit():
    pools = []
    d16, m16, v16 = carica_kit("LoadProfile_20IPs_2016.csv")
    d17, m17, v17 = carica_kit("LoadProfile_30IPs_2017.csv")
    # LG 28 e' identica a LG 27 (verificato: stessi valori in ogni riga) -> la tolgo
    assert np.allclose(d17["LG 27"].values, d17["LG 28"].values)
    d17 = d17.drop(columns="LG 28")
    print(f"KIT 2016: {d16.shape[1]} aziende, {len(d16)} quarti d'ora, righe vuote tolte {v16}")
    print(f"KIT 2017: {d17.shape[1]} aziende, {len(d17)} quarti d'ora, righe vuote tolte {v17}")
    pools.append(("KIT2016", d16.values.astype(float), m16, list(d16.columns)))
    pools.append(("KIT2017", d17.values.astype(float), m17, list(d17.columns)))
    # Pool misto (solo sensibilita'): 2016 spostato di 2 giorni perche' 03.01.2016 e 01.01.2017
    # sono entrambe domeniche. Con l'anno bisestile anche i cambi d'ora cadono sulla stessa riga.
    a = d16.values[2 * 96:]
    b = d17.values
    n = min(len(a), len(b))
    pools_misto = [("KIT49_misto", np.hstack([a[:n], b[:n]]).astype(float), m17[:n],
                    ["16_" + c for c in d16.columns] + ["17_" + c for c in d17.columns])]
    return pools, pools_misto


def pool_bdg2():
    e = pd.read_csv(os.path.join(DATI, "bdg2_electricity_cleaned.csv"),
                    parse_dates=["timestamp"], index_col="timestamp")
    m = pd.read_csv(os.path.join(DATI, "bdg2_metadata.csv")).set_index("building_id")
    e = e[e.index.year == 2017]
    copertura = e.notna().mean()
    zeri = (e == 0).mean()
    buoni = copertura[(copertura >= 0.99) & (zeri <= 0.01)].index
    meta = m.loc[buoni]
    meta = meta[meta.primaryspaceusage != "Lodging/residential"]
    conta = meta.site_id.value_counts()
    siti = sorted(conta[conta >= MIN_EDIFICI_SITO].index)
    pools, colonne = [], []
    for s in siti:
        ids = sorted(meta.index[meta.site_id == s])
        x = e[ids].interpolate(limit_direction="both")  # buchi <=1% dell'anno: riempiti a retta
        assert not x.isna().any().any()
        pools.append(("BDG2_" + s, x.values.astype(float), x.index.month.values, ids))
        colonne += ids
        print(f"BDG2 {s}: {len(ids)} edifici ({meta.loc[ids].timezone.iloc[0]})")
    # file pulito per il controllo indipendente in awk
    out = e[colonne].interpolate(limit_direction="both")
    out = pd.concat([pd.Series(out.index.month, index=out.index, name="mese"), out], axis=1)
    out.to_csv(os.path.join(DATI, "bdg2_2017_pulito.csv"), index=False, float_format="%.6g")
    return pools


# ---------------------------------------------------------------- calcolo
# Tariffe Liander MS 2026 usate nella scheda U1 [U1022]: servono solo a pesare le due voci
KW_CONTRATTO = 2.29  # EUR/kW/mese, sul picco annuo (contratto)
KW_MAX = 3.57        # EUR/kW/mese, sul picco del mese


def rapporti(x, mesi, sel):
    """x: matrice (tempo x utenze), sel: indici del gruppo.
    Ritorna (r_anno, r_mese, r_bolletta). r_bolletta = costo potenza del gruppo / somma dei costi
    individuali, con kW contratto = picco annuo e kW max = picco di ogni mese, SENZA fattore 1,21."""
    g = x[:, sel]
    somma = g.sum(axis=1)
    r_anno = somma.max() / g.max(axis=0).sum()
    num = den = 0.0
    for mm in np.unique(mesi):
        k = mesi == mm
        num += somma[k].max()
        den += g[k].max(axis=0).sum()
    bol = (KW_CONTRATTO * 12 * somma.max() + KW_MAX * num) / \
          (KW_CONTRATTO * 12 * g.max(axis=0).sum() + KW_MAX * den)
    return r_anno, num / den, bol


def senza_picchi_isolati(pools, soglia=1.5):
    """Sensibilita': toglie le utenze il cui picco e' > 1,5 volte il loro 99,9 percentile
    (possibile errore di misura che abbassa il rapporto in modo falso)."""
    out, tolti = [], 0
    for nome, x, mesi, cols in pools:
        ok = x.max(axis=0) <= soglia * np.percentile(x, 99.9, axis=0)
        tolti += int((~ok).sum())
        out.append((nome, x[:, ok], mesi, [c for c, k in zip(cols, ok) if k]))
    return out, tolti


def a_ora(pools):
    """Sensibilita': media di 4 quarti d'ora consecutivi = dato orario (come BDG2).
    Serve a misurare quanto cambia il rapporto passando da 15 minuti a 1 ora."""
    out = []
    for nome, x, mesi, cols in pools:
        n = (len(x) // 4) * 4
        out.append((nome + "_1h", x[:n].reshape(-1, 4, x.shape[1]).mean(axis=1), mesi[3:n:4], cols))
    return out


def simula(pools, N, rng, G=GRUPPI, normalizza=False):
    adatti = [p for p in pools if p[1].shape[1] > N]  # > N: altrimenti il gruppo sarebbe sempre lo stesso
    if not adatti:
        return None, []
    righe = []
    for gi in range(G):
        nome, x, mesi, cols = adatti[rng.integers(len(adatti))]
        sel = np.sort(rng.choice(x.shape[1], size=N, replace=False))
        if normalizza:
            x = x / x.max(axis=0)
        ra, rm, rb = rapporti(x, mesi, sel)
        righe.append((gi, nome, N, ra, rm, rb, "|".join(cols[i] for i in sel)))
    return pd.DataFrame(righe, columns=["gruppo", "pool", "N", "r_anno", "r_mese", "r_bolletta",
                                        "membri"]), adatti


def riassunto(df, etichetta, N, adatti):
    out = {"caso": etichetta, "N": N, "gruppi": len(df),
           "pool": "+".join(sorted(set(df.pool)))}
    for k in ("r_anno", "r_mese", "r_bolletta"):
        v = df[k].values
        out[k + "_media"] = v.mean()
        out[k + "_mediana"] = np.median(v)
        out[k + "_p10"] = np.percentile(v, 10)
        out[k + "_p90"] = np.percentile(v, 90)
        out[k + "_sotto70"] = (v < 0.70).mean()
        out[k + "_sotto826"] = (v < 0.826).mean()
    return out


def gruppo_intero(pool, etichetta):
    nome, x, mesi, cols = pool
    out = {"caso": etichetta, "N": x.shape[1], "gruppi": 1, "pool": nome}
    for k, v in zip(("r_anno", "r_mese", "r_bolletta"), rapporti(x, mesi, np.arange(x.shape[1]))):
        out |= {k + "_media": v, k + "_mediana": v, k + "_p10": v, k + "_p90": v}
    return out


def main():
    rng = np.random.default_rng(SEME)
    kit, kit_misto = pool_kit()
    bdg = pool_bdg2()
    bdg_pulito, tolti = senza_picchi_isolati(bdg)
    print(f"BDG2: edifici con picco isolato (>1,5 x 99,9 percentile) tolti nella sensibilita': {tolti}")
    righe, campione, per_pool, tutti = [], [], [], []

    casi = [("KIT (15 min, PMI industriali, stesso anno)", kit, False),
            ("BDG2 (1 ora, edifici non resid., stesso sito)", bdg, False),
            ("BDG2 senza picchi isolati (sensibilita')", bdg_pulito, False),
            ("KIT misto 49 (sensibilita', anni allineati per giorno settimana)", kit_misto, False),
            ("KIT pari taglia (sensibilita', ogni azienda picco=1)", kit, True),
            ("BDG2 pari taglia (sensibilita', ogni edificio picco=1)", bdg, True),
            ("KIT ricampionato a 1 ora (sensibilita' risoluzione)", a_ora(kit), False)]
    for etichetta, pools, norm in casi:
        for N in NS:
            df, adatti = simula(pools, N, rng, normalizza=norm)
            if df is None:
                continue
            righe.append(riassunto(df, etichetta, N, adatti))
            tutti.append(df.assign(caso=etichetta))
            if not norm:
                campione.append(df.head(40))
                for nome, sub in df.groupby("pool"):
                    per_pool.append(riassunto(sub, etichetta, N, None) | {"pool": nome})
    # gruppi "tutti insieme" (unico gruppo possibile)
    righe.append(gruppo_intero(kit[0], "KIT 2016: tutte le 20 aziende"))
    righe.append(gruppo_intero(kit[1], "KIT 2017: tutte le 29 aziende"))
    righe.append(gruppo_intero(kit_misto[0], "KIT misto: tutte le 49 aziende"))

    res = pd.DataFrame(righe)
    res.to_csv(os.path.join(QUI, "risultati.csv"), index=False, float_format="%.4f")
    pd.DataFrame(per_pool).to_csv(os.path.join(QUI, "risultati_per_pool.csv"), index=False,
                                  float_format="%.4f")
    pd.concat(tutti)[["caso", "N", "pool", "r_anno", "r_mese", "r_bolletta"]].to_csv(
        os.path.join(DATI, "gruppi_tutti.csv"), index=False, float_format="%.6f")
    pd.concat(campione).to_csv(os.path.join(QUI, "campione_gruppi.csv"), index=False,
                               float_format="%.6f")
    cols = ["caso", "N", "gruppi", "r_anno_media", "r_anno_mediana", "r_anno_p10", "r_anno_p90",
            "r_mese_media", "r_mese_mediana", "r_mese_p10", "r_mese_p90",
            "r_bolletta_mediana", "r_bolletta_p10", "r_bolletta_p90",
            "r_anno_sotto70", "r_anno_sotto826", "r_bolletta_sotto826"]
    with open(os.path.join(QUI, "risultati.md"), "w") as f:
        f.write("| " + " | ".join(cols) + " |\n|" + "---|" * len(cols) + "\n")
        for _, r in res[cols].iterrows():
            f.write("| " + " | ".join(f"{v:.3f}" if isinstance(v, float) else str(v)
                                      for v in r.values) + " |\n")
    pd.set_option("display.width", 250)
    print(res[cols].round(3).to_string(index=False))


if __name__ == "__main__":
    sys.exit(main())
