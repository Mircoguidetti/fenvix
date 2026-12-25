# Revisione gstack delle correzioni e dei risultati, giro 2

Skill `review` completa, fatta da un'altra istanza di Claude sulla copia con base c09ba66b. Rapporto del revisore, accorciato senza cambiare i giudizi.

**NON PULITO: 0 critici, 1 alto, 1 medio, 2 bassi.**

| | Rilievo | Prova | Che cosa si è fatto |
| --- | --- | --- | --- |
| A1 alto | `test_aws_finto.sh` fallisce: aspetta ancora i conti con 28.000 LUT fisse, e adesso sono 31.000 per il passaggio fra i clock. Il conto di `lancia.sh` è giusto | lanciata: codice 1; rimesso 28.000 in una copia: codice 0 | attese corrette (872.320, 1.032.000, 1.040.120; 16 × 23 core al posto di 10 × 37); la prova passa. `short_tests.sh` lancia ormai tutte le prove brevi insieme |
| M1 medio | "264 posti" dipende solo da dove si ferma il conto: la raccolta ha 5.401 passi in un giro di 3.637 cicli e la coda cresce sempre. La coda da 512 e gli invii presto, dati come rimedi, lì non bastano | con 2, 4, 8, 16, 32 giri il conto dà 93, 176, 264, 528, 968; con gli invii presto le righe sono 1.094 su 1.024 | `fullest` risponde "senza fine" quando i passi superano il giro; il documento dice che nessuna coda basta e che cosa ha funzionato |
| B1 basso | il limite sui percorsi della cassetta è cambiato dopo un esito rosso, e il documento non lo diceva | il registro di `space.txt` nel commit c1a36ef7 | scritto |
| B2 basso | `PIANO.md:16` parlava ancora di due punti di partenza | `base.txt` | corretto |

**Risposte.** `MAILBOX_CL` non nasconde un problema: rifatte le due sintesi 2 × 2, 1,87/2,17/2,53 ns prima e 2,13/2,83/3,53 adesso, contro 5,02/5,82/7,05 del percorso peggiore. La coda da 256 segue dalla regola dell'incarico. L'unione con i file comuni non ha perso niente.

**Rifatto e giusto:** posti di Rocket, pico2 e pico8; passaggio fra i clock 3.083 LUT; caso `tempi`, che senza la difesa fallisce; `test_macchina.sh` (5 casi), `prova_rapporti.py`, `prova_design.py --taglia` 18 × 18, `places.py` con il suo guasto, `regola.py --prova`, i due `--controlla`; la copia ferma di K1.

**Non rifatti:** `space.py`, `space_large.py`, `guasti4.py`, `run_faults.py` interi, `prova_clock.py`. La cartella `specialists/` ha una sola passata, fatta dallo stesso revisore. Codex non è installato: c'è il revisore esterno ([04b](04b-revisore-esterno.md)).
