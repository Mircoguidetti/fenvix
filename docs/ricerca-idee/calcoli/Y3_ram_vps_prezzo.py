#!/usr/bin/env python3
"""Y3 - Spesa RAM di un provider VPS e prezzo a confronto (noi 25% vs AMD MEXT 3,99 $/GB/anno).

COSA SI CONTA
A) Spesa annua in RAM di un provider con N server:
   spesa_anno = N * GB_per_server * prezzo_$/GB / vita_anni   (acquisto della RAM spalmato sulla vita del server)
   + valore della RAM installata oggi (stock) = N * GB_per_server * prezzo_$/GB
B) Per UN server da 512 GB che risparmia s (10/20/30%):
   GB risparmiati = 512 * s
   valore risparmio (una tantum) = GB risparmiati * prezzo_$/GB
   NOI: 25% del valore risparmiato. Una tantum, oppure spalmato sulla vita (/vita_anni) per confronto annuo.
   MEXT: 3,99 $/GB/anno. Base NON scritta nelle fonti (Y3001, RV002): due casi
     caso A = per GB di DRAM del server (512 GB, fisso)  -> 3,99*512
     caso B = per GB di memoria estesa (= GB spostati su flash = GB risparmiati) -> 3,99*GB risparmiati
DATI (fonte)
   19,4 $/GB  = 1.240 $ / 64 GB, prezzo "benchmark" Samsung modulo server 64 GB, luglio 2026 [W1010]
   x1,10-1,15 = +10-15% contratti DRAM convenzionale 4Q26 (TrendForce) [Y3019] -> stima dicembre (deduzione)
   38,9 $/GB  = 2.488,00 $ / 64 GB, NEMIX 64 GB DDR5-4800 RDIMM Amazon 14/12/2026 [Y3017]
   43,75 $/GB = 2.799,99 $ / 64 GB, NEMIX 64 GB DDR5-5600 RDIMM Amazon 14/12/2026 [Y3016]
   512 GB/server: HorizonIQ 9,7 TB RAM su 19 nodi = ~511 GB/nodo [Y3047] (deduzione: usato come server tipo)
   vita 5 anni: IPOTESI (non da fonte)
"""
GB_MOD = 64
prezzi = {
    "contratto lug26 (1240$/64GB)": 1240 / GB_MOD,
    "contratto dic26 stima +10%": 1240 / GB_MOD * 1.10,
    "contratto dic26 stima +15%": 1240 / GB_MOD * 1.15,
    "dettaglio Amazon 2488$/64GB": 2488.00 / GB_MOD,
    "dettaglio Amazon 2799.99$/64GB": 2799.99 / GB_MOD,
}
GB_SERVER = 512
VITA = 5
QUOTA = 0.25
MEXT = 3.99

print("== A) Spesa RAM di un provider (512 GB/server, vita 5 anni) ==")
for nome, p in prezzi.items():
    for n in (100, 1000):
        stock = n * GB_SERVER * p
        anno = stock / VITA
        print(f"{nome:32s} p={p:6.2f} $/GB  N={n:5d}  stock={stock:13,.0f} $  spesa/anno={anno:12,.0f} $")

print("\n== B) Un server da 512 GB: noi (25%) contro MEXT 3,99 $/GB/anno ==")
mext_A = MEXT * GB_SERVER
for s in (0.10, 0.20, 0.30):
    gb = GB_SERVER * s
    mext_B = MEXT * gb
    print(f"\nrisparmio {s:.0%}: {gb:.1f} GB risparmiati | MEXT caso A {mext_A:,.0f} $/anno (5 anni {mext_A*VITA:,.0f}) | MEXT caso B {mext_B:,.0f} $/anno (5 anni {mext_B*VITA:,.0f})")
    for nome, p in prezzi.items():
        valore = gb * p
        noi = QUOTA * valore
        print(f"   {nome:32s} valore risparmio={valore:8,.0f} $  NOI una tantum={noi:7,.0f} $ (= {noi/VITA:6,.0f} $/anno su 5 anni)"
              f"  | MEXT_B 5 anni / valore = {mext_B*VITA/valore:5.2f}  MEXT_A 5 anni / valore = {mext_A*VITA/valore:5.2f}")

print("\n== C) Pareggio: MEXT (caso B, 5 anni) = 3,99*5 = %.2f $ per GB risparmiato ==" % (MEXT * VITA))
for nome, p in prezzi.items():
    print(f"   {nome:32s} noi = 25% x {p:5.2f} = {QUOTA*p:5.2f} $/GB  -> MEXT/noi = {MEXT*VITA/(QUOTA*p):4.2f}x")

print("\n== D) Dopo quanti anni MEXT (caso B) costa quanto il nostro 25% una tantum? anni = 0,25*p/3,99 ==")
for nome, p in prezzi.items():
    print(f"   {nome:32s} {QUOTA*p/MEXT:4.2f} anni")
