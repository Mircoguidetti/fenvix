#!/usr/bin/env python3
"""Revisione S giro 5 (rilievo G5-A1) - METODO 1 (formula). Uso: python3 -I RG_quote_misurate.py
Cosa vendiamo e a chi: candidato 1 (livelli DRAM + NVMe) a provider KVM medi; si conta SOLO la RAM vendibile in piu'
(VPS medio di S3: 100 server x 512 GB, p = 0,90) e il suo valore a listino (tetto 17,97 euro/GB/anno, a noi 25%).
Domanda: quanto vale (A) se K e' la quota DAVVERO spostata misurata dagli iperscalatori, non la quota "fredda"?
Dati (letti nelle fonti):
  Google [RL002 r.232]: 32% della memoria usata e' fredda a T = 120 s (limite alto);
         [RL002 r.635-652]: "cold memory coverage" = memoria in far memory / memoria fredda = 20% (15% prima
         dell'autotuner); controllo della fonte stessa: 20% x 32% x 67% = 4-5% di DRAM TCO [RL002 r.643-648].
  Meta [RL001 r.83-87]: TMO risparmia 20-32% della memoria totale; 7-19% dalle applicazioni, ~13% dai sidecar (tax).
  Memo S3 (caso 1): K = 30% (quota fredda, non quota spostata).
"""
P, NC, PR = 0.90, 100 * 512, 5.99 / 4 * 12
casi = [("Google, coverage 15% x fredda 32%", 0.15 * 0.32), ("Google, coverage 20% x fredda 32%", 0.20 * 0.32),
        ("Meta, applicazioni, minimo", 0.07), ("Meta, applicazioni, massimo", 0.19),
        ("Meta, totale con tax, minimo", 0.20), ("Meta, totale con tax, massimo", 0.32),
        ("S3 caso 1 (quota fredda del memo)", 0.30)]
print("Controllo Google: 0,20 x 0,32 x 0,67 = %.2f%% di DRAM TCO (la fonte dice 4-5%%)" % (100 * 0.20 * 0.32 * 0.67))
for nome, k in casi:
    a = P * NC * k / (1 - k)
    print(f"  {nome:36s} K = {100 * k:5.1f}%  (A) = {a:7,.0f} GB  a noi {a * PR * 0.25:7,.0f} euro/anno")
