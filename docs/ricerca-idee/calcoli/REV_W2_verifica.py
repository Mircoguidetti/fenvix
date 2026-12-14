"""Revisione W2 giro 1 - ricalcolo indipendente dei numeri che reggono i verdetti.
Cosa si conta: (B) persone necessarie per i condoni con scadenze diverse delle bozze; effetto Honolulu;
(A) coerenza tra metodo 1 e metodo 2 MDR (ore implicite per domanda); (C) penali FERC, MW/pratica, EUR/MW;
(D) valore lavoro FAERS con il limite basso di Graph AI (>3 h) invece di 4 h (non in fonte).
Fonti: W2021, RA007 (scadenze), W2006, W2005, W2031, W2032, W2008, W2014, W2019, W2029, W2011."""
# --- B: condoni ---
sogeea = {"1985": 2.84e6, "1994": 0.81e6, "2003": 0.611e6}       # W2021 riga 53
print(f"B Sogeea somma per condono: {sum(sogeea.values())/1e6:.3f} M (W2021 dice 'piu di 4,2 M')")
ore_anno = 1600
scadenze_mesi = {"bozza 2 tempi: 30/4/27->31/10/27": 6,
                 "bozza MIT: ->31/12/2028 (da 30/4/27)": 20,
                 "180 giorni (RA006)": 6}
for nome, mesi in scadenze_mesi.items():
    for n in (3.0e6, 4.2e6):
        lo = n*2/(ore_anno*mesi/12); hi = n*8/(ore_anno*mesi/12)
        print(f"B {nome}: {n/1e6:.1f} M pratiche -> {lo:,.0f} - {hi:,.0f} persone")
# Honolulu
print(f"B Honolulu giorni -{(73-32.5)/73*100:.1f}%  cicli -{(3.4-1.4)/3.4*100:.1f}%  correzioni -{(23.5-7.7)/23.5*100:.1f}%")
print(f"B Denver {4.6e6/5:,.0f} USD/anno")
# --- A: MDR ---
cum = {2023: 19368, 2024: 27830, 2025: 31101}                     # W2005 S#7, S#13, S#19
nuove = {y: cum[y]-cum[y-1] for y in (2024, 2025)}
print("A domande (diff. cumulate, INCLUSE le domande di modifica):", nuove)
ore_nb = 4897*1600*0.4
print(f"A metodo 2 ore NB sul fascicolo: {ore_nb:,.0f} h -> {ore_nb*255/1e6:,.0f}-{ore_nb*406.25/1e6:,.0f} M EUR")
for y, n in nuove.items():
    print(f"A {y}: ore metodo 2 per domanda = {ore_nb/n:,.0f} h; listino = {7140/406.25:.0f}-{45600/255:.0f} h"
          f"; metodo 1 = {n*7140/1e6:.1f}-{n*45600/1e6:.1f} M EUR; Johner = {n*4900/1e6:.1f} M EUR")
# --- C: rete ---
print(f"C MW per pratica Terna: {341e3/6097:.1f}; EUR/MW BFF: {100e9/830e3:,.0f}")
for p in (1000, 2000, 2500):
    print(f"C penale {p} USD/g x 60 g = {p*60:,} USD")
# --- D: FV ---
for h in (3, 4, 8):
    for c in (30, 60):
        print(f"D {h} h x {c} EUR/h x 2,5 M casi = {2.5e6*h*c/1e6:,.0f} M EUR")
