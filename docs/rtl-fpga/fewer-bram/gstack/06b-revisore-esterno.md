# Revisore esterno prima dell'innesto, giro 4

Un'altra istanza di Claude, nuova, con solo i file e la domanda, su a97ec8a1 (base 5bbe2b14). Rapporto accorciato senza cambiare i giudizi.

**PULITO: 0 critici, 0 alti, 1 medio, 4 bassi.** "Nel circuito, nel caricatore e nei comandi AWS non ho trovato errori."

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| M1 medio | dopo l'innesto `lane-compiler/sources.py check` diventa rosso, e nessun documento lo dice | nella copia: rc 1 | come M1 in [06](06-review-giro4.md) |
| B1 basso | "208 trovati su 208" è falso: 207, di cui 4 non cambiano niente. Mancava il registro di quella corsa | `len(run_faults.FAULTS)`, elenco `SAME` | corretto, e registro aggiunto (`results/faults_cl.txt`) |
| B2 basso | la FPGA di Rocket con 802 invii usa 60 posti: i 72 sono di un'altra | `queue_places_rocket64.txt` | corretto |
| B3 basso | lo stato in cima era vecchio: l'innesto A delle memorie da file è già dentro la base | commit 647b39f8 | corretto |
| B4 basso | il compilatore crede ancora in 512 posti (`check_batches.py`, `QUEUE = 512`), e non era scritto | righe 14 e 180 | scritto in `RISULTATI.md`: il rifiuto arriva al caricamento, con il messaggio giusto |

**Rifatto e giusto:** 14 prove brevi su 14; fianco a fianco con K1, 60 programmi con 256 posti e 41 con 512, 0 diversi; un guasto suo (il circuito da 256 che dice 512), visto; `lancia.sh` nelle tre forme; memoria finita con un registro di sistema finto; `same_rule.py`; i testi dei 207, 267 e 179 guasti, tutti ancora trovabili; i numeri di `RISULTATI.md` contro i file.

**Non rifatto:** le 2.042 prove intere, i guasti interi, `fault_in_real_file.py`, `space.py`, `space_large.py`, le prove di `host-v4`, i conti di Rocket, lr10 e PicoRV32.
