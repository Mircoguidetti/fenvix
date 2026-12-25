# Rilettura del passaggio (25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
Riassunto, scritto da chi ha fatto il lavoro, dei rapporti di due revisori nuovi che avevano solo il repository. Riguarda `PASSAGGIO.md`, non il codice: **non è il giro 13**. Nessuna skill gstack usata per questo file. Le correzioni dopo il secondo revisore non sono state rilette.

## Primo revisore: si riparte da solo? Sì. 0 critici, 0 alti, 1 medio, 4 bassi
Ha applicato la patch, lanciato `run_tests.py --quick lint platform peers` (tutto passato in 59 s) e `matrix code 0 2` (giusto), rivisto le rotture nuove (Vcycle a 8 bit 4 su 4, bit 11 2 su 4, bit 9 provato in 2 casi su 16 e visto in uno), controllato conteggi, segnaposto e corsa su GitHub. Nessuna chiave o dato privato.
- MEDIO: non era scritto che cosa fare se il giro 13 trova un altro alto dello stesso tipo.
- BASSI: le misure nuove vanno anche in `record_replay.py`; ora di lettura sbagliata; `AWS_FPGA_CL` nel `README.md` non serve; `moved.py` usa 3 processi se non si dice altro.

## Secondo revisore, sulle correzioni: 0 critici, 0 alti, 2 medi, 1 basso
- MEDIO: "a gruppi" non produce i file dei risultati chiesti per chiudere.
- MEDIO: la regola proposta per gli alti contraddiceva `CLAUDE.md`.
- BASSO: mancava questo rapporto.
