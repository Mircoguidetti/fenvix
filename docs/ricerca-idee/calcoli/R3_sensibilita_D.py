#!/usr/bin/env python3
"""Revisione S giro 2 - sensibilita del modello S3_latenza_tcp alla latenza di lettura dell NVMe (D).
Cosa si conta: GB in piu oltre i livelli (stesso modello e stesse ipotesi di S3_latenza_tcp.py), cambiando solo D
e L_nvme = D + 18,2 us (software dello swap come in S2015). D = 80 us: Micron 7450, 4KB QD1, mediana [R3007 r.169, r.222].
D = 6 us: SSD di AIFM [S4017 r.219-221]. Uso: python3 -I R3_sensibilita_D.py (dalla cartella calcoli)."""
src=open(__import__("os").path.join(__import__("os").path.dirname(__import__("os").path.abspath(__file__)), "S3_latenza_tcp.py")).read().split('if __name__')[0]
ns={}; exec(src,ns)
for D,LN in ((80.0,98.2),(6.0,24.2)):
    ns['D_NVME']=D
    for nome,pp,pd,s0 in ns['SCENARI']:
        r=[round(ns['gb_in_piu'](pd,s0,1.0,LN,x)) for x in (4.3,10.9,51,155)]
        print(f"D={D} Lnvme={LN} {nome}: X=4.3/10.9/51/155 -> {r}")
