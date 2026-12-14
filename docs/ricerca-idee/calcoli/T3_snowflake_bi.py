#!/usr/bin/env python3
"""T3, idea 1: spostare le query di lettura (dashboard, BI) da Snowflake a DuckDB.

COSA SI CONTA
- Quanto risparmia in un anno UN cliente se togliamo dal warehouse Snowflake le query
  di sola lettura delle dashboard, e quanto incassiamo noi con il 25% del risparmio verificato.
- Due metodi indipendenti:
  A) dall'alto: spesa Snowflake annua del cliente x quota BI x quota instradabile x risparmio per query.
  B) dal basso: ore di warehouse X-Small tenute accese per le dashboard x prezzo del credito,
     meno il costo della macchina DuckDB che le sostituisce.
- Poi il mercato teorico: clienti Snowflake e ricavi prodotto (non e' il nostro mercato reale:
  e' il tetto).

FONTI (file in docs/ricerca-idee/fonti/)
- T3012: spesa tipica 50-100 k$/anno, matura ~300 k$ (dichiarazione del fondatore di Greybeam, venditore).
- T3036: 54% delle query instradabili su un account di prova; 80-90% dichiarato da Greybeam;
         macchina DuckDB 8 vCPU a 0,75 $/ora.
- T3025: X-Small = 1 credito/ora; esempio a 3 $/credito; 176 ore/mese (8h x 22gg) o 720 ore/mese (sempre acceso);
         risparmio >95% nell'esempio di MotherDuck (venditore).
- T3027: minimo di 60 secondi a ogni ripresa del warehouse (documentazione Snowflake).
- T3033: 15.129 clienti Snowflake, ricavi prodotto FY2027 previsti 6,23 mld $ ("$6.23 billion" [T3033 riga 283]; prima scritto 6,232, corretto al giro 2).
IPOTESI NOSTRE (non verificate): quota BI 30-50% della spesa; 1-4 warehouse BI per cliente;
prezzo del credito 2-3 $; nostra quota 25% del risparmio.
"""
from itertools import product

FEE = 0.25

# ---------- Metodo A: dall'alto, per cliente ----------
spese = [50_000, 100_000, 300_000]          # $/anno [T3012]
quota_bi = [0.30, 0.50]                     # ipotesi
instradabile = [0.54, 0.85]                 # [T3036]
risparmio_query = [0.80, 0.95]              # [T3025] / dichiarazioni venditori

print("METODO A (dall'alto), $/anno per cliente")
print(f"{'spesa':>8} {'BI':>5} {'instr':>6} {'risp':>5} {'risparmio':>10} {'a noi 25%':>10}")
risultati_a = []
for s, b, r, q in product(spese, quota_bi, instradabile, risparmio_query):
    risp = s * b * r * q
    risultati_a.append((s, risp, risp * FEE))
    print(f"{s:>8} {b:>5.2f} {r:>6.2f} {q:>5.2f} {risp:>10.0f} {risp*FEE:>10.0f}")
for s in spese:
    v = [x[2] for x in risultati_a if x[0] == s]
    print(f"  spesa {s}: a noi da {min(v):.0f} a {max(v):.0f} $/anno")

# ---------- Metodo B: dal basso, per warehouse di dashboard ----------
ore_mese = [176, 720]          # [T3025]
prezzo_credito = [2.0, 3.0]    # [T3025] 3 $; 2 $ ipotesi (edizione Standard, non letto su pagina)
warehouse = [1, 2, 4]          # ipotesi
costo_vm_mese = 0.75 * 720     # [T3036] macchina DuckDB sempre accesa = 540 $/mese

print("\nMETODO B (dal basso), $/anno per cliente")
print(f"{'wh':>3} {'ore':>4} {'$/cr':>5} {'Snowflake/anno':>14} {'risparmio':>10} {'a noi 25%':>10}")
risultati_b = []
for w, h, p in product(warehouse, ore_mese, prezzo_credito):
    snow = w * h * 1 * p * 12            # X-Small = 1 credito/ora
    vm = costo_vm_mese * 12              # una sola macchina DuckDB per cliente (ipotesi)
    risp = max(snow - vm, 0)
    risultati_b.append((w, h, p, snow, risp, risp * FEE))
    print(f"{w:>3} {h:>4} {p:>5.1f} {snow:>14.0f} {risp:>10.0f} {risp*FEE:>10.0f}")
vb = [x[5] for x in risultati_b]
print(f"  a noi da {min(vb):.0f} a {max(vb):.0f} $/anno")

# ---------- Confronto ----------
va100 = [x[2] for x in risultati_a if x[0] == 100_000]
print("\nCONFRONTO a noi per cliente: A (spesa 100k) "
      f"{min(va100):.0f}-{max(va100):.0f} $; B {min(vb):.0f}-{max(vb):.0f} $")

# ---------- Mercato teorico (tetto) ----------
clienti = 15_129               # [T3033]
ricavi = 6.23e9                # [T3033]
print("\nMERCATO TEORICO (tetto, tutti i clienti Snowflake del mondo)")
for b, r, q in product(quota_bi, instradabile, risparmio_query):
    pool = ricavi * b * r * q
    print(f"  BI {b:.2f} instr {r:.2f} risp {q:.2f}: risparmio {pool/1e9:.2f} mld $, a chi lo fa al 25% {pool*FEE/1e9:.2f} mld $")
# secondo modo: numero clienti x spesa tipica (bassa) invece dei ricavi totali
for s in [50_000, 100_000]:
    pool_min = clienti * s * 0.30 * 0.54 * 0.80
    pool_max = clienti * s * 0.50 * 0.85 * 0.95
    print(f"  clienti x spesa {s}: risparmio {pool_min/1e6:.0f}-{pool_max/1e6:.0f} M$, al 25% "
          f"{pool_min*FEE/1e6:.0f}-{pool_max*FEE/1e6:.0f} M$")
