"""W2 - idea C (studi di connessione alla rete). Cosa vendiamo e a chi: agente che prepara dati, lancia e
rilancia gli studi di connessione (load flow, contingenze) con il software del gestore, per sviluppatori e
gestori di rete; firma e decide l'ingegnere del gestore.
Cosa si conta: dimensione delle code (W2014, W2019), penale USA per studi in ritardo (W2008),
risparmio di tempo gia ottenuto dai gestori con strumenti propri (W2018).
"""
coda_it_gw, coda_it_pratiche = 341, 6097          # W2014, Terna 30/9/2025
bff_gw, bff_paesi, bff_eur = 830, 8, 100e9        # W2019
penale = {"cluster study": 1000, "restudy": 2000, "affected system": 2000, "facilities": 2500}  # USD/giorno lav., W2008
termine_cluster = 150                              # giorni, W2008
eon_mt = (8*60, 30); eon_bt = (60, 5)              # minuti prima/dopo, W2018
edis_auto_quote = 0.65                             # W2018, richieste <50 kW
print(f"Italia: {coda_it_gw*1000/coda_it_pratiche:.0f} MW medi per pratica Terna")
print(f"BFF: {bff_eur/(bff_gw*1000)/1e3:.0f} mila EUR di progetto per MW in coda")
for k, v in penale.items():
    print(f"Penale {k}: {v} USD/g -> 60 giorni lav. di ritardo = {v*60:,} USD")
print(f"E.ON MT: -{(1-eon_mt[1]/eon_mt[0])*100:.0f}%  BT: -{(1-eon_bt[1]/eon_bt[0])*100:.0f}%")
print(f"e-distribuzione: {edis_auto_quote*100:.0f}% preventivi piccoli senza tecnico")
