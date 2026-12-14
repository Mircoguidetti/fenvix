#!/usr/bin/env python3
"""U1 - Calcolo 2: valore del taglio della Peak Load Contribution (PLC) in PJM.
COSA SI CONTA: software che abbassa i consumi di uno stabilimento nelle 5 ore di picco
estive (5CP) e quindi la sua PLC; si conta solo il risparmio sulla quota capacita'.
DATI: prezzo 2028/29 = 325,00 $/MW-giorno [U1014]; Enel: 118.625 $/MW-anno e
"circa 110.000 $/MW-anno" al dettaglio [U1013]; capacita' = 27% del costo in un caso
manifatturiero Ohio [U1014] (numero del venditore).
IPOTESI: stabilimento con PLC 3 MW; taglio PLC 30%; fee 25%.
"""
PREZZO = 325.00          # $/MW-giorno [U1014]
GIORNI = 365
plc_mw, taglio, fee = 3.0, 0.30, 0.25
per_mw = PREZZO * GIORNI
print(f"Costo capacita' per MW di PLC: {per_mw:,.0f} $/anno (Enel dice 118.625 [U1013])")
costo = plc_mw * per_mw
risp = costo * taglio
print(f"Stabilimento PLC {plc_mw} MW: costo capacita' {costo:,.0f} $/anno")
print(f"Taglio {taglio:.0%}: risparmio {risp:,.0f} $/anno; fee {fee:.0%} = {risp*fee:,.0f} $/anno")
