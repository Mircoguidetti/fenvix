# Cosa si conta: risparmio lordo per minuto di chiamata spostato da operatore umano ad agente vocale AI.
# Dati: salario mediano USA operatore $21.53/ora (BLS, citato in H3037; solo salario, senza benefit,
# supervisione, tempo morto tra chiamate) e costo Retell "best value" $0.105/min (H3006).
# Esempio illustrativo (NON un cliente reale): 100.000 minuti in piu' contenuti al mese, quota 20%.
salario_ora = 21.53
costo_ai_min = 0.105
minuti_extra = 100_000
quota = 0.20
umano_min = salario_ora / 60
netto_min = umano_min - costo_ai_min
risparmio = netto_min * minuti_extra
print(f"umano/min={umano_min:.4f} netto/min={netto_min:.4f} risparmio/mese={risparmio:.0f} quota/mese={risparmio*quota:.0f}")
