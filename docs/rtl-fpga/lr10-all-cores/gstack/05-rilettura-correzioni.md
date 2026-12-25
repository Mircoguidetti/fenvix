# Rilettura delle correzioni, giro 2 (24/12/2026)

Un'altra istanza di Claude, nuova: solo i file, il diff da 52e7edcb a 9b82501f e la domanda. Riassunto. **Esito: NON PULITO, 0 critici, 1 alto, 0 medi, 1 basso.** Corretti tutti e due.

| Voto | Rilievo | Prova | Correzione |
| --- | --- | --- | --- |
| ALTO | `check_faults.sh`: su una macchina nuova la cartella `faults` non c'è e lo script si ferma prima del primo guasto. L'errore si vede, non dà un falso buono | cartella nuova: "No such file or directory", uscita 1 | la crea; riprovato in una cartella nuova: 1 guasto fatto, uscita 0 |
| BASSO | `--check` accetta un `expected.txt` a cui manca un blocco di cicli | tolto un blocco: uscita 0 | i blocchi devono essere di seguito e coprire tutti i cicli; riprovato: uscita 2 |

Stima del revisore: i guasti con il programma nuovo su una sola macchina durano 3,5-5,5 ore, vicino al limite di 6. Divisi su due macchine.
