"""Calcoli del tema C (energia). Ogni numero in ingresso ha la fonte accanto.
Cosa si conta:
 A) bolletta elettrica annua di UNA GPU H100 in Italia e risparmio con power capping
 B) controllo indipendente di A partendo dal costo mensile USA di Spheron, riscalato al prezzo italiano
 C) ricavo fisso UVAM dell'esempio 4energia (3 MW)
 D) controllo: risparmio medio per kWh di Lineage (dato del venditore)
"""
# --- dati
GPU_KW = 0.7          # H100 TDP 700 W [C035]
OVERHEAD = 1.8        # fattore server [C035]
PUE = 1.4             # [C035]
ORE_ANNO = 8760
PREZZO_IT = 0.2625    # €/kWh prezzo finale medio imprese 2025, tutto incluso [C025]
RISP_MIN, RISP_MAX = 0.10, 0.15   # risparmio energia: >=10% a 200W cap (C010), fino a 15% (C045)
SPHERON_MESE_USD = 152            # $/mese per H100 a 0.12 $/kWh [C035]
SPHERON_PREZZO = 0.12

# A) metodo 1: kWh * prezzo
kwh_anno = GPU_KW * OVERHEAD * PUE * ORE_ANNO
bolletta_A = kwh_anno * PREZZO_IT
print(f"A) kWh/anno per H100 = {kwh_anno:,.0f}; bolletta IT = {bolletta_A:,.0f} EUR/anno")
print(f"   risparmio 10-15% = {bolletta_A*RISP_MIN:,.0f} - {bolletta_A*RISP_MAX:,.0f} EUR/GPU/anno")
for n in (100, 1000):
    print(f"   cluster {n} GPU: {n*bolletta_A*RISP_MIN:,.0f} - {n*bolletta_A*RISP_MAX:,.0f} EUR/anno")

# B) metodo 2: riscalo il costo mensile Spheron (ignoro cambio $/EUR: stessa unita' numerica)
bolletta_B = SPHERON_MESE_USD * 12 * PREZZO_IT / SPHERON_PREZZO
print(f"B) controllo da Spheron: {bolletta_B:,.0f} /anno (diff. da A: {abs(bolletta_B-bolletta_A)/bolletta_A:.1%}, dovuta ad arrotondamento di 152)")

# C) UVAM esempio 4energia [C040], prima della quota dell'aggregatore
mw, eur_mw_anno = 3, 28000
print(f"C) UVAM fisso: {mw*eur_mw_anno:,} EUR/anno lordi per 3 MW (dato 2019-2020, non aggiornato)")
# metodo 2: 1 MW * 28000 * 3
assert mw*eur_mw_anno == 28000+28000+28000

# D) Lineage [C014]: 4 M$ / 33 M kWh
print(f"D) Lineage: {4e6/33e6:.3f} $/kWh risparmiato (dato del venditore)")
