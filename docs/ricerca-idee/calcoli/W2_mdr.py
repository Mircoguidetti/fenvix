"""W2 - idea A (MDR/IVDR). Cosa vendiamo e a chi: pre-verifica agentica del fascicolo tecnico MDR
per fabbricanti PMI di dispositivi medici, prima della consegna all'organismo notificato (NB).
Cosa si conta: (1) domande di certificazione nuove all'anno (dato GOG/Commissione, W2005);
(2) quanto pagano oggi i fabbricanti agli NB per la sola valutazione del fascicolo (listini W2031, W2032);
(3) quanto vale togliere un giro di domande NB (ore x tariffa oraria) - le ORE per giro sono un'IPOTESI.
Metodo 1: dal basso (domande/anno x prezzo). Metodo 2 (indipendente): dall'alto (personale NB x ore x tariffa).
"""
# --- dati letti ---
domande = {"fine 2023": 19368, "fine 2024": 27830, "fine 2025": 31101}   # W2005, S#7, S#13, S#19 (cumulative)
clienti_mdr = 13619          # W2005, dic 2025
fte_valutazione = 4897       # W2005, FTE che fanno valutazione di conformita (MDR+IVDR)
td_min, td_max = 7140, 45600  # EUR: Eurofins IT 7.140-39.900 (W2031); TUV Nord 7.200-45.600 (W2032)
tariffa_ora = (255, 406.25)   # EUR/h: Eurofins IT PMI 255-285 (W2031), TUV Nord 406,25 (W2032)
prezzo_johner = 4900          # EUR, revisione con AI + esperto (W2016, prezzo del venditore)
# --- ipotesi (NON verificate) ---
ore_per_giro = (10, 40)       # ore NB per un giro extra di domande/risposte
giri_evitati = 1              # giri evitati per fascicolo grazie alla pre-verifica
ore_anno_fte = 1600
quota_td = 0.4                # quota del tempo NB sulla revisione fascicoli (ipotesi)

anni = list(domande)
for a, b in zip(anni, anni[1:]):
    print(f"Domande nuove {a}->{b}: {domande[b]-domande[a]}")
nuove = [domande[b]-domande[a] for a, b in zip(anni, anni[1:])]
lo, hi = min(nuove), max(nuove)
print(f"Metodo 1 - spesa annua fabbricanti per valutazione fascicolo NB: "
      f"{lo*td_min/1e6:.0f} - {hi*td_max/1e6:.0f} M EUR")
print(f"Metodo 1 - mercato pre-verifica al prezzo Johner {prezzo_johner} EUR: "
      f"{lo*prezzo_johner/1e6:.1f} - {hi*prezzo_johner/1e6:.1f} M EUR/anno (solo domande nuove)")
for o in ore_per_giro:
    for t in tariffa_ora:
        print(f"Valore di 1 giro evitato: {o} h x {t} EUR/h = {o*t*giri_evitati:,.0f} EUR per fascicolo")
cap_lo = fte_valutazione*ore_anno_fte*quota_td*tariffa_ora[0]
cap_hi = fte_valutazione*ore_anno_fte*quota_td*tariffa_ora[1]
print(f"Metodo 2 - fatturato NB massimo su revisione fascicoli: {cap_lo/1e6:.0f} - {cap_hi/1e6:.0f} M EUR/anno")
print(f"Ore NB per fascicolo (listino): {td_min/tariffa_ora[1]:.0f} - {td_max/tariffa_ora[0]:.0f} h")
print(f"Clienti MDR per FTE di valutazione: {clienti_mdr/fte_valutazione:.1f}")
