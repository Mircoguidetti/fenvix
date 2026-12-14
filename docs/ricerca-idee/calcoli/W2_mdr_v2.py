"""W2 - idea A (MDR), versione 2 dopo la revisione (giro 1).
Cosa vendiamo e a chi: pre-verifica del fascicolo tecnico MDR per fabbricanti PMI, prima della consegna all'NB.
COSA SI CONTA (la stessa cosa nei due modi): numero di valutazioni di conformita' NUOVE all'anno presso gli NB
e la spesa dei fabbricanti per la sola valutazione del fascicolo (listini NB).
METODO 1 (questo file): serie delle DOMANDE presentate (W2005 r.383-405, grafico "applications lodged").
  Attenzione: le domande includono anche le domande di MODIFICA di certificati esistenti (W2005 r.337).
METODO 2 (W2_mdr_v2.awk, fonte diversa): serie dei CERTIFICATI rilasciati per la prima volta (W2005 r.474-511).
Lettura del grafico (testo estratto dal PDF): i 19 valori sono in ordine S#19..S#1; le note (* = cambio di
conteggio in S#13 e S#19 per le domande) confermano l'ordine. 2025: uso S#18 (31/10/2025) - S#13, annualizzato x12/10,
perche' S#19 e' abbassato da un cambio di conteggio (W2005 r.413).
"""
dom = {"S7 31/12/2023": 19368, "S13 31/12/2024": 27830, "S18 31/10/2025": 31863, "S19 31/12/2025": 31101}
listino = (7140, 45600)      # EUR valutazione fascicolo: Eurofins IT 7.140-39.900 (W2031 r.45-62), TUV Nord 7.200-45.600 (W2032 r.381-384)
prezzi_rif = {"esperimento Johner (non prezzo di mercato, W2016 r.473)": 4900,
              "progetto TEF/Karolinska 200 h, prezzo pieno indicativo (W3032 r.119)": 23000}
d2024 = dom["S13 31/12/2024"] - dom["S7 31/12/2023"]
d2025 = (dom["S18 31/10/2025"] - dom["S13 31/12/2024"]) * 12 / 10
print("METODO 1 - domande presentate (nuove + modifiche)")
print(f"  2024: {d2024:,.0f}   2025 (annualizzato da 10 mesi): {d2025:,.0f}")
for anno, n in (("2024", d2024), ("2025", d2025)):
    print(f"  {anno}: spesa valutazione fascicolo = {n*listino[0]/1e6:,.1f} - {n*listino[1]/1e6:,.1f} M EUR/anno")
    for k, p in prezzi_rif.items():
        print(f"  {anno}: pre-verifica a {p:,} EUR ({k}) = {n*p/1e6:,.1f} M EUR/anno")
# tetto NB (non e' un secondo modo: altra grandezza, ipotesi 40% senza fonte)
ore = 4897*1600*0.4
print(f"TETTO (ipotesi 40% del tempo NB, senza fonte): {ore*255/1e6:,.0f}-{ore*406.25/1e6:,.0f} M EUR; "
      f"ore implicite per domanda 2025 = {ore/d2025:,.0f} h contro listino {listino[0]/406.25:.0f}-{listino[1]/255:.0f} h")
for o in (10, 40):
    for t in (255, 406.25):
        print(f"Giro NB evitato (ore = IPOTESI): {o} h x {t} EUR/h = {o*t:,.0f} EUR")
