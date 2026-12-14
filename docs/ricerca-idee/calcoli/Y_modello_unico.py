#!/usr/bin/env python3
"""Risposta alla revisione Y giro 1 - UN SOLO modello di prezzo per Y1, Y2, Y3. METODO 1 (formule).
Uso: python3 -I Y_modello_unico.py > Y_modello_unico.out

COSA VENDIAMO E A CHI: software sugli host KVM/Proxmox di un provider VPS che sposta la memoria fredda delle VM su
NVMe locale o nella RAM libera di server vicini; lo compra il provider che paga i server. Numeri fuori da questa riga
non si contano.

DEFINIZIONE UNICA DEL RISPARMIO (vale per tutte e tre le schede):
  risparmio verificato all'anno = GB di RAM liberati IN PIU' rispetto alla configurazione gratuita del cliente
  (zswap/DAMON/Senpai, misurata nel pilot) x prezzo d'ACQUISTO contrattuale della RAM ($/GB) / vita del server (5 anni).
  = acquisto di RAM evitato, per anno (in regime: ogni anno si rinnova 1/5 del parco).
  Nostro prezzo: pilot a prezzo fisso, poi 25% del risparmio verificato, ogni anno in cui il risparmio c'e'.
  Quindi: nostro prezzo per GB liberato e per anno = 0,25 x p / 5.
DATI:
  p = 1.240 $/64 GB (giugno 2026, W1010 r.71) x 3Q26 +13-18% (Y3023 r.73) x 4Q26 +10-15% (Y3019 r.126)
  MEXT 3,99 $/GB/anno (Y3001 r.100; RV002 r.83), prezzo prima di AMD. Due casi di base:
     A = per GB di DRAM del server (R GB) ; B = per GB spostato su flash (= GB liberati).
  R = RAM per server: intervallo 256-768 GB (nessuna fonte da' il valore tipico: Hetzner AX162 128-512 GB
     [Y2020 r.177, r.198]; HorizonIQ >= ~511 GB [Y3047 r.301-308]; Squark 15 GB per core [Y3045 r.297]).
  K = quota della RAM spostata (scenari di Y2): 4,8 / 6,4 / 7 / 19 / 20 / 22,9 %.
  100 server, 90% limitati dalla RAM (ipotesi di S3, come Y2).
  Aumenti di prezzo dei provider (solo server/VPS/istanze, non serverless/DNS/rete):
     Hetzner DE 99, US 158, SG 78, CX/CAX 30-38, CCX/CPX 107-204 [Y3005 r.78; Y3008 r.77-80]
     OVH server recenti 40-59, gaming 87 [W4011 r.104-108]
     Leaseweb NL 16, DE 16, UK 24, US 41, CA 16, JP 7 [Y3006 r.83-104]  (il "Total 20%" e' una media di questi;
        "as much as 49%" e' un massimo: tutti e due esclusi per non contare due volte)
     Scaleway istanze PRO2/GP1/DEV1 ~2 [Y3008 r.60-62]
  Cambio euro/dollaro: NON usato (tutto in dollari).
"""
VITA, QUOTA, MEXT = 5, 0.25, 3.99
prezzi = {}
for q3 in (1.13, 1.18):
    for q4 in (1.10, 1.15):
        prezzi[(q3, q4)] = 1240 * q3 * q4 / 64
pmin, pmax = min(prezzi.values()), max(prezzi.values())

print("(1) Prezzo contrattuale dicembre 2026 e nostro prezzo per GB liberato per anno")
for (q3, q4), p in prezzi.items():
    print(f"  1240 x {q3} x {q4} / 64 = {p:6.2f} $/GB -> noi {QUOTA*p/VITA:5.3f} $/GB/anno")
fmin, fmax = QUOTA * pmin / VITA, QUOTA * pmax / VITA
print(f"  NOI: {fmin:.3f}-{fmax:.3f} $/GB liberato/anno | MEXT B: {MEXT:.2f} -> MEXT_B/noi = {MEXT/fmax:.2f}-{MEXT/fmin:.2f}")
print("  MEXT A per GB liberato = 3,99 / s (s = quota liberata della RAM del server):")
for s in (0.10, 0.20, 0.30, 0.50):
    print(f"    s={s:.0%}: MEXT_A {MEXT/s:6.2f} $/GB liberato/anno -> MEXT_A/noi = {MEXT/s/fmax:5.1f}-{MEXT/s/fmin:5.1f}")

print("\n(2) Un server: noi contro MEXT, $/anno (R = 256/512/768 GB)")
for R in (256, 512, 768):
    for s in (0.10, 0.20, 0.30, 0.50):
        g = R * s
        print(f"  R={R:3d} s={s:.0%} GB={g:6.1f}: noi {g*fmin:6.0f}-{g*fmax:6.0f} | MEXT_B {g*MEXT:6.0f} | MEXT_A {R*MEXT:6.0f}"
              f" | RAM liberata vale {g*pmin:6.0f}-{g*pmax:6.0f} $ una volta, MEXT_A 5 anni = {R*MEXT*VITA/(g*pmax):.2f}-{R*MEXT*VITA/(g*pmin):.2f} x quel valore")

print("\n(3) Tetto per 100 server (tiering intero, NON ancora il nostro delta), $/anno")
ks = (0.048, 0.064, 0.07, 0.19, 0.20, 0.229)
tutti = []
for R in (256, 512, 768):
    for k in ks:
        g = 0.9 * 100 * R * k / (1 - k)
        tutti += [g * fmin, g * fmax]
        print(f"  R={R:3d} K={100*k:4.1f}%: {g:8,.0f} GB liberati -> {g*fmin:7,.0f}-{g*fmax:7,.0f} $/anno (MEXT_B stessi GB: {g*MEXT:8,.0f})")
print(f"  INTERVALLO UNICO (tetto, 100 server): {min(tutti):,.0f}-{max(tutti):,.0f} $/anno")
g512 = [0.9 * 100 * 512 * k / (1 - k) for k in ks]
print(f"  solo R=512: {min(g512)*fmin:,.0f}-{max(g512)*fmax:,.0f} $/anno")

print("\n(4) Spesa RAM del provider (valore di rimpiazzo a prezzo di dicembre, e /5 anni = acquisto annuo in regime)")
for n in (100, 1000):
    lo, hi = n * 256 * pmin, n * 768 * pmax
    print(f"  N={n:5d}: RAM installata {lo:13,.0f}-{hi:13,.0f} $ | per anno {lo/VITA:12,.0f}-{hi/VITA:12,.0f} $")

print("\n(5) Aumenti di prezzo 2026 (punto medio degli intervalli)")
voci = [("Hetzner DE", 99), ("Hetzner US", 158), ("Hetzner SG", 78), ("Hetzner CX/CAX", (30 + 38) / 2),
        ("Hetzner CCX/CPX", (107 + 204) / 2), ("OVH recenti", (40 + 59) / 2), ("OVH gaming", 87),
        ("Leaseweb NL", 16), ("Leaseweb DE", 16), ("Leaseweb UK", 24), ("Leaseweb US", 41), ("Leaseweb CA", 16),
        ("Leaseweb JP", 7), ("Scaleway istanze", 2)]
v = sorted(x for _, x in voci)
n = len(v)
med = v[n // 2] if n % 2 else (v[n // 2 - 1] + v[n // 2]) / 2
print(f"  {n} voci, minimo 2%, massimo 204% (estremi degli intervalli); mediana dei punti medi = {med:.1f}%")
print(f"  quartili grezzi (posizioni n/4, 3n/4): {v[n//4]:.1f}% - {v[(3*n)//4]:.1f}%")

print("\n(6) Quanto del risparmio annuo resta al cliente (per GB liberato): noi = 75%; MEXT caso B = 1 - 3,99/(p/5)")
for p in (pmin, pmax):
    print(f"  p={p:5.2f}: risparmio {p/VITA:.3f} $/GB/anno; con MEXT_B resta {1-MEXT/(p/VITA):.1%}; con noi resta {1-QUOTA:.0%}")
