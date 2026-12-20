# Giro 4 di revisione (corsia a gruppo, registri)

Oggetto: correzioni del giro 3, `git diff ab600a94 b40e7a11` (guasto "SEND un ciclo dopo" di soli tempi, `risultati/.log` tolto, testo di RISULTATI.md, giro3.md).

## gstack `review` (full review, tutti gli specialisti, istanza nuova)
Esito: **PULITO**. Critici 0, alti 0, medi 0, bassi 0.
- Guasto Lf 2 (4 semi x 100 cicli): SEND uguali al giusto spostando il ciclo di 1: 32 su 32 posti; scritture uguali 32 su 32; trovato (uscita 1). Lf 4: stesso risultato, 32 su 32. MISURATO.
- Guasto vecchio (ab600a94) rifatto: vista ('S', 142, 2705, 17296) contro attesa ('S', 141, 2705, 1): cambiava anche il valore, confermato. MISURATO.
- `prove_verilator.sh` rifatto per intero (6 min 11 s): file IDENTICO a `risultati/prove-verilator.txt`. MISURATO.
- Il diff tocca solo 4 file (M RISULTATI.md, A giro3.md, M guasti_corsia.py, D risultati/.log).
- Passi saltati: telemetria, log di gstack, PR e bot, Codex (non installato), Fix-First (il revisore non modifica il repo).
- Nota senza voto: giro3.md chiama `risultati/.log` "file vuoto"; aveva 2 righe di intestazione di `corri.sh` e nessuna uscita. La sostanza non cambia.

## Revisore esterno (istanza nuova di Claude, solo file e domanda)
Esito: **PULITO**. Critici 0, alti 0, medi 0, bassi 0.
- Lf 2: scritture identiche (654), SEND uguali al giusto con ciclo + 1 (64 su 64). Lf 4: scritture identiche (662), SEND 60 su 60. MISURATO.
- `guasti_corsia.py` rifatto (4 min 10 s): identico alla sezione del file dei risultati, 9 guasti su 9 trovati. MISURATO.
- Prove senza guasti (`--ncop 4`, Lf 2 e Lf 4, 20 semi x 200 cicli) identiche al file: 0 differenze. MISURATO.
- Nota senza voto: un rientro diverso nella voce `send_un_ciclo_dopo_lf4`, valido per Python.

Giri fatti: 4. Esito dell'ultimo giro: PULITO per tutti e due.
