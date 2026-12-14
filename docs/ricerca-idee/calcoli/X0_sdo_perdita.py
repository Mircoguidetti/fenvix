#!/usr/bin/env python3
"""Giro X, sintesi: quanto PERDE davvero una casa di cura privata accreditata per la codifica SDO.
Cosa vendiamo e a chi: assistente di codifica SDO ICD-10-IM/CIPI a case di cura private accreditate.
Si conta solo l'abbattimento dei controlli ESTERNI (soldi tolti alla struttura) [X4049], non le riqualificazioni
interne (che spostano soldi in tutte e due le direzioni). Ipotesi (da X4_codifica_sdo.py): ER rappresentativa,
quota ricoveri privati = quota letti 31,7%, 567 strutture.
"""
er_dimessi, er_ext = 715_278, 3.4e6
it_dim, quota, osp = 8_045_050, 0.317, 567
dim_osp = it_dim * quota / osp
per_dim_ext = er_ext / er_dimessi
print(f"abbattimento esterno per dimesso (EUR)  = {per_dim_ext:.2f}")
print(f"dimissioni per casa di cura (media)     = {dim_osp:.0f}")
print(f"abbattimento per casa di cura (EUR/anno) = {dim_osp*per_dim_ext:.0f}")
print(f"tutte le 567 (M EUR/anno)               = {dim_osp*per_dim_ext*osp/1e6:.2f}")
