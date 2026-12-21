# Fase 3a, risultati: rilievi BASSI rimasti dopo il giro 4 (21/12/2026)

Giro 4 (`11-review-risultati.md`, `11b-revisore-esterno-risultati.md`): tutti e due **PULITO**, 0 CRITICI, 0 ALTI,
0 MEDI, 5 BASSI. La regola del CLAUDE.md dice che i medi e i bassi si correggono o si scrivono con il motivo. Questi
cinque si scrivono qui, con il motivo, senza cambiare `RISULTATI.md`. Ogni correzione aprirebbe il giro 5, l'ultimo
permesso, per frasi che non cambiano nessuna conclusione. Deciso da Claude, da rivedere.

| Rilievo | Cosa dice | Perché non si corregge ora |
| --- | --- | --- |
| 11, BASSO 1 | Il lettore più carico non può stare sotto la media: 10,7 µs è il guadagno **massimo** della matrice, e "7,1 µs sopra il budget" è il **minimo** che resta | La conclusione diventa più forte ("nel pesante no"), non più debole. Da scrivere "al più" e "almeno" alla prossima modifica di `RISULTATI.md` |
| 11, BASSO 2 | Le due ipotesi da 10,7 µs si moltiplicano, non si sommano. Con la matrice al caso migliore e k = 1 misurato il caso pesante di lr10 arriva a 14,68 µs, proprio al budget (margine 1,04 con k 96 a 250 MHz, conto del revisore, STIMATO) | Il testo non scrive la somma. "A2 è il passo che conta" resta un giudizio. La seconda strada (matrice + k misurato sulla f2.48xlarge) va detta a Mirco nel messaggio dei risultati |
| 11b, BASSO 1 | `prova_otto.sh` controlla a mano solo i 250 MHz: un errore uguale nei due programmi a 375 MHz passa | I numeri di oggi sono giusti: rifatti da capo, per bisezione, da tre revisori (10, 10b, 11). La riga a mano a 375 MHz si aggiunge alla prossima modifica del conto |
| 11b, BASSO 2 | Il costo minimo è 16,9 min, cioè 0,63 €, non circa 18 min e 0,67 € | 4 centesimi su un numero già STIMATO. La fattura AWS lo chiude |
| 11b, BASSO 3 | L'esponente 0,62 è stato calcolato fra parole e operazioni, ma viene applicato al rapporto delle istruzioni x86. Rifatto con le x86 viene 0,65 e il fattore 2,18 invece di 2,10 | Le conclusioni non cambiano. Nel caso leggero tutti i margini restano sopra 1 (il più basso 1,088); nel pesante restano tutti sotto 1 (il più alto 0,918) |

Aperti del giro 4 (non contano come rilievi):
- Il controllo "MANCA" di `otto.py` quando manca `lr10_x86` non ha una prova sua; il revisore 11 l'ha provato a mano.
- M8 è una media, non una mediana: la riga della tabella lo dice.
