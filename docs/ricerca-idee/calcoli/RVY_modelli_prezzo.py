#!/usr/bin/env python3
"""Revisione Y giro 1 - controllo di coerenza tra il modello di prezzo di Y2 e quello di Y3. METODO 1 (formule).
Uso: python3 -I RVY_modelli_prezzo.py > RVY_modelli_prezzo.out
Cosa vendiamo e a chi: software di tiering della memoria VM a provider VPS KVM; prezzo = 25% del risparmio.
Cosa si conta: (1) prezzo per GB risparmiato nei due modelli usati nelle schede:
  Y2 = 25% del listino annuo (Hetzner CX23 17,97 euro/GB/anno, ricorrente) [Y2 r.113-115, Y2_valore_c1.py];
  Y3 = 25% del prezzo d'acquisto della RAM, una tantum [Y3 r.107, Y3_ram_vps_prezzo.py];
  contro MEXT caso B = 3,99 $/GB/anno [Y3001 r.100].
  Cambio euro/dollaro: NON verificato, scansione 1,05-1,20 (ipotesi del revisore).
(2) Valore Y2 per 100 server rifatto col modello Y3 (25% una tantum del prezzo d'acquisto, spalmato su 5 anni).
(3) Prezzo contrattuale dicembre 2026 con anche il passo 3Q26 (+13-18%, Y3023 r.73) prima del 4Q26 (+10-15%,
    Y3019 r.126), partendo da 1.240 $ (W1010 r.71, "intorno a COMPUTEX 2026", cioe' giugno).
"""
LIST = 5.99 / 4 * 12          # euro/GB/anno, tetto CX23
MEXT = 3.99                   # $/GB/anno, caso B
GB_Y2 = [2323, 3151, 3468, 10809, 11520, 13687]   # GB in piu' da Y2_valore_c1.out
print("(1) Prezzo per GB risparmiato")
for r in (1.05, 1.10, 1.15, 1.20):
    y2 = 0.25 * LIST * r
    print(f"  cambio {r:.2f}: modello Y2 = {y2:.2f} $/GB/anno = {y2/MEXT:.2f} x MEXT_B; su 5 anni {5*y2:.1f} $/GB")
for p in (19.38, 21.31, 22.28, 38.88, 43.75):
    print(f"  modello Y3 con RAM a {p:5.2f} $/GB: {0.25*p:.2f} $/GB una tantum = {0.25*p/5:.2f} $/GB/anno su 5 anni"
          f" = {0.25*p/5/MEXT:.2f} x MEXT_B")
print("(2) Valore Y2 per 100 server col modello Y3 (25% una tantum, /5 anni), cambio 1,10")
for g in GB_Y2:
    a = g * 0.25 * LIST
    for p in (21.31, 22.28):
        b = g * 0.25 * p / 5 / 1.10
        print(f"  {g:6d} GB: Y2 {a:8,.0f} euro/anno | modello Y3 a {p} $/GB: {b:7,.0f} euro/anno (rapporto {a/b:.2f})")
print("(3) Prezzo contrattuale 64 GB a dicembre con 3Q26 e 4Q26")
for q3 in (1.13, 1.18):
    for q4 in (1.10, 1.15):
        v = 1240 * q3 * q4
        print(f"  1240 x {q3} x {q4} = {v:7.1f} $ = {v/64:5.2f} $/GB; pareggio MEXT_B in {0.25*v/64/MEXT:.2f} anni;"
              f" MEXT_B 5 anni / noi = {5*MEXT/(0.25*v/64):.2f}")
