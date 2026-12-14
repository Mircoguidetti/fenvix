#!/usr/bin/env python3
"""Y2 - valore del candidato 1 con la quota misurata come LIMITE. METODO 1 (Python). Uso: python3 -I Y2_valore_c1.py
Cosa vendiamo e a chi: candidato 1 (livelli DRAM + NVMe) a un provider di VM KVM medio; si conta SOLO la RAM vendibile
in piu' (100 server x 512 GB = 51.200 GB, p = 0,90 server limitati dalla RAM, ipotesi del caso "VPS medio" di S3) e il
suo valore a listino (tetto Hetzner CX23: 5,99 euro/mese per 4 GB = 17,97 euro/GB/anno), a noi il 25%.
Formula (la stessa di RG_quote_misurate.py e di S3 sez. 6.1): GB in piu' = p x 51.200 x K / (1 - K).
K = quota della RAM spostata su NVMe.
  Caso centrale: quote DAVVERO spostate dagli iperscalatori (RG_quote_misurate.py):
     Google 4,8% (minimo) ... Meta 32% (massimo, applicazioni + sidecar) [RL001, RL002].
  Limite: K non puo' superare L = quota di RAM assegnata e NON usata, misurata sul parco in Y2_ram_ferma.py/.awk;
     si prende il valore piu' basso tra i parchi misurati e tra i due metodi (scelta prudente).
Intervallo finale: K da 4,8% a min(32%, L).
"""
import os
import re

QUI = os.path.dirname(os.path.abspath(__file__))
P, NC, PREZZO, NOSTRA = 0.90, 100 * 512, 5.99 / 4 * 12, 0.25


def quote_parco():
    """Legge le quote di parco 'non usata' dalle due uscite (Python e awk) di Y2_ram_ferma."""
    q = []
    for f in ("Y2_ram_ferma.out", "Y2_ram_ferma_awk.out"):
        for riga in open(os.path.join(QUI, f)):
            m = re.search(r"parco \(pesato[^)]*\): non usata\s+([0-9.]+)%", riga)
            if m:
                q.append((f, riga.strip()[:60], float(m.group(1)) / 100))
    return q


def gb(k):
    return P * NC * k / (1 - k)


q = quote_parco()
print("Quote di parco 'non usata' lette dalle uscite di Y2_ram_ferma:")
for f, r, v in q:
    print(f"  {f:22s} {100*v:5.1f}%  ({r})")
L = min(v for _, _, v in q)
print(f"Limite L (il piu' basso): {100*L:.1f}%")
centrali = [("Google, coverage 15% x fredda 32%", 0.048), ("Google, coverage 20% x fredda 32%", 0.064),
            ("Meta, applicazioni, minimo", 0.07), ("Meta, applicazioni, massimo", 0.19),
            ("Meta, totale con tax, minimo", 0.20), ("Meta, totale con tax, massimo", 0.32)]
print("Quote spostate (caso centrale), tagliate al limite L:")
for nome, k in centrali:
    kk = min(k, L)
    nota = "  <- tagliata al limite" if k > L else ""
    print(f"  {nome:36s} K = {100*k:4.1f}% -> {100*kk:4.1f}%  {gb(kk):7,.0f} GB  a noi {gb(kk)*PREZZO*NOSTRA:7,.0f} euro/anno{nota}")
lo, hi = 0.048, min(0.32, L)
print(f"INTERVALLO FINALE: K = {100*lo:.1f}% - {100*hi:.1f}%  ->  {gb(lo):,.0f} - {gb(hi):,.0f} GB in piu'  ->  "
      f"a noi {gb(lo)*PREZZO*NOSTRA:,.0f} - {gb(hi)*PREZZO*NOSTRA:,.0f} euro/anno per 100 server (tetto di listino)")
