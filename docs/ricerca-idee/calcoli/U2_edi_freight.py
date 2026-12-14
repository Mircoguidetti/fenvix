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
