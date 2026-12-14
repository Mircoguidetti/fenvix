#!/usr/bin/env python3
"""Valore in EUR/anno del coordinamento per hub, da coord_gruppi.csv (uscita di coordinamento.py).

COSA SI CONTA (una riga): software di coordinamento per un gruppo GTO olandese; si conta solo la
riduzione del picco del gruppo OLTRE il picco naturale (quello che il gruppo ha gia' firmando il GTO).

Due modi di dare un prezzo al kW risparmiato:
 - semplice: kW di tetto (picco annuo) risparmiati x 70,32 / 87,72 / 122,76 EUR/kW/anno (Liander 2026,
   [V2028] nella scheda V2: 70,32 = 2,29x12 + 3,57x12, cioe' kWcontract + kWmax di tutti i mesi);
 - bolletta: 2,29x12 x (kW annui risparmiati) + 3,57 x (somma dei kW risparmiati mese per mese).
Hub: taglie vere KIT (mediana della somma dei picchi) e hub ipotetici con aziende da 200 kW (hub medio
delle fonti nella scheda U1) e 400 kW (ipotesi della scheda U1). Quota nostra 25%.
Per la batteria anche il suo costo annuo (312-500 EUR/kWh, 12,5% l'anno: dati della scheda U1, non riletti).
Per ogni gruppo si calcola la frazione risparmiata (per kW di somma dei picchi), poi la mediana.
Uso: python3 -I valore_hub.py  (scrive coord_valore_hub.csv)
"""
import os

import numpy as np
import pandas as pd

QUI = os.path.dirname(os.path.abspath(__file__))
KC, KM = 2.29, 3.57
TARIFFE = {"70": 70.32, "88": 87.72, "123": 122.76}
QUOTA = 0.25

g = pd.read_csv(os.path.join(QUI, "coord_gruppi.csv"))
g["frac_annuo"] = (g.picco_nat - g.picco_coord) / g.somma_picchi              # kW risparmiati / kW somma picchi
g["eur_bol_per_kw"] = (KC * 12 * (g.picco_nat - g.picco_coord)
                       + KM * (g.picchi_mesi_nat - g.picchi_mesi_coord)) / g.somma_picchi
righe = []
for (N, leva, versione), s in g.groupby(["N", "leva", "versione"], sort=False):
    fa = np.median(s.frac_annuo)
    eb = np.median(s.eur_bol_per_kw)
    for taglia, P in (("KIT vere", np.median(s.somma_picchi)), ("200 kW/azienda", 200 * N),
                      ("400 kW/azienda", 400 * N)):
        r = {"N": N, "leva": leva, "versione": versione, "taglia": taglia,
             "somma_picchi_kW": P, "kW_risparmiati": fa * P}
        for k, v in TARIFFE.items():
            r[f"eur_semplice_{k}"] = fa * P * v
        r["eur_bolletta"] = eb * P
        r["quota25_min"] = QUOTA * min(fa * P * 70.32, eb * P)
        r["quota25_max"] = QUOTA * fa * P * 122.76
        if leva.startswith("batteria"):
            # costo della batteria (NON e' software): kWh = e x picco naturale del gruppo;
            # 312-500 EUR/kWh [U5006, dalla scheda U1, non riletto], 12,5% l'anno (come metodo B di U1)
            e = float(leva.split()[1])
            kwh = e * np.median(s.picco_nat / s.somma_picchi) * P
            r["batteria_kWh"] = kwh
            r["batteria_costo_anno_min"] = kwh * 312.5 * 0.125
            r["batteria_costo_anno_max"] = kwh * 500 * 0.125
        righe.append(r)
out = pd.DataFrame(righe)
out.to_csv(os.path.join(QUI, "coord_valore_hub.csv"), index=False, float_format="%.1f")
pd.set_option("display.width", 250)
pd.set_option("display.max_rows", 300)
print(out.round(0).to_string(index=False))
