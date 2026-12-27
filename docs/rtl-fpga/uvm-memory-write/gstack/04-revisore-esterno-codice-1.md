# Revisore esterno sul codice, giro 1 (26/12/2026)

- Un'altra istanza di Claude, con soli file e domanda, sul commit di lavoro 3357c1d18.
- Esito: **pulito**, 0 critici, 0 alti, 1 medio, 1 basso.

| Voto | Rilievo | Prova | Che cosa si è fatto |
|---|---|---|---|
| MEDIO | il guasto "an early fall of a reset does not reach the engine" di `multi-clock-wrapper/prova_faults.py` non lo vede la forma `n1`, solo `falls_early` | eseguito | la riga ora usa solo `falls_early` |
| BASSO | `memory-images/proofs/opening.py --scan` dà una riga in più (39 invece di 38), per un testo di `prova_refused.py` | eseguito prima e dopo | testo cambiato |

Provato giusto con circuiti suoi: 432 programmi a caso con 2-4 FPGA, 25.691 parole, e 200 forme d'onda di reset: 0 differenze.

Dopo il giro, una prova del lavoro (`prova_program.py`) ha trovato un rifiuto non necessario: la memoria di un chip con PicoRV32 non si poteva scrivere, con messaggio.
La regola del `full_case` riconosceva solo costanti; ora riconosce anche "bit qualsiasi messi accanto a bit fissi", se tutti i valori possibili hanno un ramo. La correzione è passata al giro 2.
