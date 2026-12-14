#!/usr/bin/env python3
"""X4: quanto vale la codifica SDO (ICD-10-IM/CIPI dal 1/1/2027) per gli ospedali italiani.

Cosa vendiamo e a chi: un assistente che propone i codici ICD-10-IM/CIPI della SDO leggendo lettera di dimissione e
cartella, a case di cura private accreditate (567 ospedali). Si conta SOLO: soldi spostati dai controlli sulla codifica
e ore di codifica. Non si conta il resto della spesa ospedaliera.

Dati (fonte: ID file in fonti/):
- ER 2024: 715.278 dimessi rendicontati; controlli interni 45.251 esiti = 7,3 M EUR riqualificati; controlli esterni
  4.749 esiti = 3,4 M EUR abbattuti [X4049]
- Italia 2024: 8.045.050 dimissioni; remunerazione teorica 28,6 mld EUR [X4047]
- Tempo per SDO in sperimentazione: medio ~15 min (5-45) Sant'Orsola [X4044]; 10-50 Piacenza [X4053]; 15-60 IOR [X4052]
- Privati accreditati: 31,7% dei posti letto [X4048]; 567 ospedali privati accreditati [X4048, fig. 4.2]
Ipotesi NON verificate (dichiarate): ER rappresentativa dell'Italia; quota dei ricoveri privati = quota dei posti
letto; 1.650 ore lavorate per persona l'anno.
"""
er_dimessi = 715_278
er_int_eur, er_int_esiti = 7.3e6, 45_251
er_ext_eur, er_ext_esiti = 3.4e6, 4_749
it_dimissioni = 8_045_050
it_remun = 28.6e9
quota_priv = 0.317
osp_priv = 567
ore_fte = 1650

per_dim = (er_int_eur + er_ext_eur) / er_dimessi
print(f"ER: euro spostati dai controlli per dimesso      = {per_dim:8.2f}")
print(f"ER: euro per esito interno                       = {er_int_eur/er_int_esiti:8.0f}")
print(f"ER: euro per esito esterno (abbattimento)        = {er_ext_eur/er_ext_esiti:8.0f}")
print(f"ER: abbattimenti esterni per dimesso             = {er_ext_eur/er_dimessi:8.2f}")
naz = per_dim * it_dimissioni
print(f"Italia (ipotesi ER rappresentativa): M EUR/anno  = {naz/1e6:8.1f}")
print(f"Italia: remunerazione teorica per dimissione EUR = {it_remun/it_dimissioni:8.0f}")
priv_dim = it_dimissioni * quota_priv
print(f"Privati (ipotesi quota letti): dimissioni/anno   = {priv_dim:10.0f}")
print(f"Privati: dimissioni per ospedale (media)         = {priv_dim/osp_priv:10.0f}")
print(f"Privati: EUR spostati dai controlli per ospedale = {priv_dim/osp_priv*per_dim:10.0f}")
for m in (5, 15, 45):
    ore = it_dimissioni * m / 60
    print(f"Ore di codifica Italia a {m:2d} min/SDO = {ore:12.0f} h = {ore/ore_fte:6.0f} persone; "
          f"per ospedale privato medio = {priv_dim/osp_priv*m/60:6.0f} h")
