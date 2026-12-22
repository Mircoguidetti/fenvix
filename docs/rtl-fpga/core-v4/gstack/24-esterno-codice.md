# Codice del core v4, giro 5: revisore esterno (22/12/2026)

**Esito: PULITO.** 0 critici, 0 alti, 0 medi, 1 basso. Un'altra istanza di Claude, con solo i file e la domanda.
Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: tutto l'RTL, caricatore, modello C++, banco, prove, guasti e chip letti; 290 programmi a caso con 2-5 FPGA, 87 su un anello
  20 × 1, due misure del core mai costruite prima (5 × 1 e 1 × 3): 0 errori; campi, aperture, crediti, scolo e larghezze seguiti a mano.
- NON verificato: prove e guasti interi, `prove_modello.py`, chip veri, banco N4, nodo e ALU, programmi a caso su 12 × 8, sintesi, V = 2.
- **Nessun programma accettato dal caricatore con un valore sbagliato, un blocco o un errore acceso.**

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| 1 BASSO | lo stesso di 23-B1, trovato da solo: `caso_sfasate` com'è fallisce su 12 × 8, 8 × 8 e 20 × 1 con un lotto solo in arrivo | come 23-B1 |
