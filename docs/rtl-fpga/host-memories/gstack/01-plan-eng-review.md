# Piano, giro 1: skill gstack `plan-eng-review` completa (28/12/2026)

Skill gstack 1.116.0.0, fatta girare da un'istanza a parte su `PIANO.md`; decisioni ai punti di approvazione: "deciso da Claude, da rivedere".
**Esito: 0 critici, 2 alti, 4 medi, 3 bassi.** Il codice proposto è giusto e piccolo; la prova finale era scritta in un modo impossibile.

| Voto | Rilievo provato | Che cosa è cambiato |
| --- | --- | --- |
| ALTO | con `opening.sv` i pezzi non possono stare su due FPGA: il taglio avviene dopo la divisione | circuito nuovo `pair` con due memorie grandi; il limite è scritto nel piano |
| ALTO | nessun compilatore fa 105 + 2 FPGA + pezzi (`multi-fpga` non taglia) | la prova taglia prima e rimette insieme dopo |
| MEDIO | il cambio in `backend.c` è superfluo: 152 programmi, stesse parole con e senza, ma un reset in più | tolto |
| MEDIO | `opening.py --scan` dà già 25 errori alla partenza, nessuno del programma host | criterio: gli stessi della partenza |
| MEDIO | i file nuovi che aprono immagini vogliono una riga in `paths.txt` | nel piano |
| MEDIO | cambiare `chip.life` sposterebbe tutte le sequenze a caso, e i guasti di oggi | programmi nuovi in un file a parte |
| BASSO | "ogni parola una volta sola" è falso (zeri, immagine, derivati); posti e file non nominati (3 rilievi) | nel piano |
