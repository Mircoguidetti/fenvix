#!/usr/bin/env python3
"""H1: piccoli calcoli sui numeri letti nelle fonti (ogni numero ha la sua fonte). Ogni calcolo e' fatto in due modi."""
from fractions import Fraction as Fr

def due_modi(nome, a, b):
    print(f"{nome}: modo1={a:.4g} modo2={b:.4g} {'OK' if abs(a-b) < 1e-9*max(1,abs(a)) else 'DIVERSI'}")

# 1) Spesa AI sopra il piano (H011): reale 4.7x contro piano 1.9x
due_modi("spesa reale / piano", 4.7/1.9, float(Fr(47,10)/Fr(19,10)))
# 2) Peso del codice sulle app AI (H011): 34.0 su 77.3 mld; codice+chatbot 59.0 su 77.3
due_modi("quota codice sulle app", 34.0/77.3, 1-(77.3-34.0)/77.3)
due_modi("quota codice+chatbot", (34.0+25.0)/77.3, 1-(77.3-34.0-25.0)/77.3)
# 3) Prezzo medio per milione di token (H011): chiuso 0.70$, aperto 0.13$
due_modi("rapporto prezzo chiuso/aperto", 0.70/0.13, 1/(0.13/0.70))
# 4) Open source: 19% dei token e 4% della spesa (H011) -> prezzo relativo per token aperto vs resto
#    prezzo_aperto/prezzo_resto = (0.04/0.19)/(0.96/0.81)
due_modi("prezzo per token aperto / resto", (0.04/0.19)/(0.96/0.81), (0.04*0.81)/(0.19*0.96))
# 5) Graphide (H046, numero del venditore riportato in H041): bolletta CI 10.000$ -> 1.500$
due_modi("risparmio CI caso Graphide", 1-1500/10000, (10000-1500)/10000)
# 6) Blacksmith (H048): 2x piu' veloce e -33% al minuto -> costo = 0.5*0.67
due_modi("risparmio Blacksmith dichiarato", 1-0.5*(1-0.33), 0.5+0.5*0.33)
# 7) Prezzi minuto CI (H046): GitHub 0.0030$/vCPU-min, Graphide effettivo 0.0005$/vCPU-min
due_modi("Graphide/GitHub per vCPU-min", 0.0005/0.0030, 1/6)
# 8) Ramp (H003): top 1% 9656.30$ contro mediana 16.10$ per dipendente al mese
due_modi("top1% / mediana spesa AI per dipendente", 9656.30/16.10, 965630/1610)
# 9) Sandbox (H056, prezzi del venditore): Agent37 0.37$/mese contro E2B 9.44$/mese, stesso uso
due_modi("E2B / Agent37", 9.44/0.37, 944/37)
# 10) Quotient (H049): 47% di risparmio medio; prezzo 10% del risparmio -> al cliente resta 0.47*0.9 della bolletta
due_modi("risparmio netto cliente Quotient", 0.47*0.9, 0.47-0.047)
