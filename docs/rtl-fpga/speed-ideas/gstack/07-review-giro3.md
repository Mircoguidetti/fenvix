# gstack `review` completa, giro 3 (25/12/2026)

gstack 1.111.7.0, skill `review` seguita per intero da un'altra istanza di Claude, nuova (passi 0-5.8, i 10 specialisti in fila, passo Codex saltato). Sola lettura. Bersaglio: le due cartelle dopo le due corse con un'altra divisione e il foglio riscritto. Ha rifatto `make_results.sh` in una copia (uguale byte per byte), ha seguito 121 numeri del foglio fino ai risultati e ha messo errori apposta.
**Un incidente, del revisore:** un aiuto di gstack ha scritto oggetti sciolti in `.git/objects`; il revisore ne ha tolti 60, tutti non raggiungibili da nessun ramo (copie dei file non ancora salvati). `git fsck` pulito, `git status` uguale a prima. Dopo, gli aiuti li ha fatti girare in una copia.

**Esito: PULITO. 0 critici, 0 alti, 3 medi, 5 bassi.**

| # | Voto | Rilievo (con la prova del revisore) | Che cosa ho fatto |
| --- | --- | --- | --- |
| M1 | MEDIO | `check_numbers.py` lascia passare numeri sbagliati: 2.890 cambiato in 2.891 passa (2.891 è in un altro risultato); un numero malformato veniva saltato; `lane_numbers.csv` non veniva letto; righe vecchie in `cited.csv` | il foglio ora lo chiama "rete, non prova" e dice che cosa non guarda; un numero che non si legge e una riga di `cited.csv` non usata sono errori; i csv si leggono campo per campo. Il limite di fondo (un numero sbagliato che compare altrove passa) resta, scritto |
| M2 | MEDIO | Una delle quattro divisioni (`ops-L5-split2`) è frenata dal calcolo della FPGA 1 (ultimo dato al 113), non dallo scambio (strada 2.634); "la migliore delle quattro 2.622" confronta tre tentativi con uno | riscritto in apertura, §1 e §2: "in tre su quattro", "non so qual è la migliore a pari tentativi"; `compare.py` stampa strada dello scambio e FPGA frenate dal calcolo |
| M3 | MEDIO | "bocciata" dice più di due campioni: sul solo calcolo, tentativo 1, il peso è meglio con tutti e due i semi | "non confermato, e non è bocciato"; resta fra le divisioni da provare |
| L1 | BASSO | "188-248 cicli dopo le altre sei" vale solo per la FPGA 7; 248 non è di nessun tentativo | resta solo 188 (966 contro 778) |
| L2 | BASSO | segnaposto `@ROUND3@` | tolto |
| L3 | BASSO | Una misura vecchia con due semi della divisione non era citata (`lr10-fnxir/RISULTATI-LR10.md`: 3.074 e 3.164) | citata in §1 |
| L4 | BASSO | Commenti non più uguali al codice (sei punti) | corretti |
| L5 | BASSO | "30-50 minuti": i registri danno 27-55 | corretto |
