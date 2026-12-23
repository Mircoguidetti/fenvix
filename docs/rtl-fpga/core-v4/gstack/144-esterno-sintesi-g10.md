# Sintesi di prova, giro 10: revisore esterno (23/12/2026)

**Esito: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI), 2 BASSI. Istanza di Claude nuova, solo file e domanda, su `2d80fd0b`. Questo file riassume il suo rapporto: voti e prove sono i suoi.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: macchina vecchia e nuova fianco a fianco, 6 milioni di cicli e 3.000 reset: solo le differenze dichiarate; fili larghi con un'analisi sua su 3 × 2: nessuno; ponte; regola; comandi AWS (anche `test_macchina.sh` con il kit vero, il caso che passa).
- NON verificato: Vivado, 8 × 8, prove lunghe.

## Rilievi e cosa si è fatto
| | Rilievo e prova | Dopo |
| --- | --- | --- |
| B1 | una scrittura vietata, un ciclo prima del reset, viene eseguita (30 casi, vecchio e nuovo) | la sua correzione, provata: `h_req` e zona 6 guardano `rst` |
| B2 | nel piano un nome (`rnd_reg`) che non può più uscire | come nel file 142 |
