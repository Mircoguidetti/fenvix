#!/usr/bin/env python3
"""U2 - Idee C (EDI/VAN) e D (audit fatture trasporto): quanto vale il risparmio per UN cliente.

COSA SI CONTA:
C) spesa EDI che sparisce passando da VAN (kilo-caratteri) a connessione diretta/piattaforma piatta.
   Dati: bolletta VAN piccola 120-140 $/mese [U2007]; tariffa KC 0,05-0,50 $/KC [U2002];
   caso "medio logistico" del venditore Orderful 317.150 $/anno -> 24-60 k$ (numero del venditore) [U2002].
D) sovrafatturazione trasporti recuperabile per spedizioniere/shipper con 5 M$ di spesa trasporto.
   Dati: 3-10% (GoFreight lo dice come % di fatture con errori, poi lo usa come % di spesa: ambiguo) [U2017];
   commissione storica auditor 40-50% del recuperato [U2017]; soglia "non contestare sotto 50 $" [U2017].
Commissione ipotizzata per noi: 25% del risparmio.
"""
FEE = 0.25
print("C) EDI/VAN")
for nome, annuo_prima, annuo_dopo in [("piccolo (Crisp: 130$/mese, tutto eliminato)", 130*12, 0),
                                       ("medio (venditore Orderful, caso basso)", 317_150, 60_000),
                                       ("medio (venditore Orderful, caso alto)", 317_150, 24_000)]:
    r = annuo_prima - annuo_dopo
    print(f"  {nome:45s} risparmio {r:>9,.0f} $/anno -> fee 25% {r*FEE:>8,.0f} $")
print("D) Audit fatture trasporto, spesa 5 M$")
for q in (0.03, 0.10):
    rec = 5e6 * q
    print(f"  sovrafatturazione {q:.0%}: {rec:>9,.0f} $ -> auditor storico 40-50%: {rec*0.40:>8,.0f}-{rec*0.50:>8,.0f} $; noi 25%: {rec*FEE:>8,.0f} $")
# Versione 3 (revisione giro 2, M3/R15): le due letture del caso U2017:82 (47.000 $ su 340 spedizioni).
# Fatture: 5 M$ / 1.500 $ = 3.333 (IPOTESI). La fonte non dice se le 340 sono tutte le spedizioni o solo quelle sbagliate.
n_fatt, err = 5e6 / 1500, 47000 / 340
lett1 = (n_fatt * 0.03 * err, n_fatt * 0.10 * err)
lett2 = n_fatt * err
print(f"  caso U2017:82, lettura 1 (138 $ solo sul 3-10% delle fatture): {lett1[0]:,.0f}-{lett1[1]:,.0f} $; "
      f"lettura 2 (138 $ su ogni fattura): {lett2:,.0f} $ = {lett2/5e6:.1%} della spesa; fee 25% {lett2*FEE:,.0f} $")
