# Codice del core v4, giro 3: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 2 medi, 0 bassi. Un'altra istanza di Claude, con solo i file e la domanda.
Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: RTL, modello, banco, prove e chip letti; 281 casi con semi nuovi e programmi suoi ai limiti (VCPL 60.100, coda a 315 valori,
  consegna dal passo 880): 0 errori; agenda, crediti, apertura, scolo e fermata seguiti a mano.
- NON verificato: prove e guasti interi, chip veri, tori sopra 12 × 8, area e frequenza, parte di ISA §8-§10 e di `denso4.py`.
- **Nessun programma valido e accettato ha dato un valore sbagliato o un blocco.**

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| M1 MEDIO | lo scambio supera il conto se la consegna ha più lavoro del periodo: 16 lotti verso un core, 560 cicli su 454: 2.159 contro 790 | avviso e nessun X; prova `caso_consegna_piena` |
| M2 MEDIO | quattro guasti a valori alti che le prove non vedono: `quando` a 12 bit, agenda a 10, coda da 256, primo passo a 8 | `limite_lungo`, `limite_agenda`, `limite_fila`, `limite_primi`; i guasti sono in `guasti4.py` |
