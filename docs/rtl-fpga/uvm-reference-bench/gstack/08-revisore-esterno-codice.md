# Revisore esterno sul codice, giro 1 (24/12/2026)

**Verdetto: NON PULITO. 0 CRITICO, 3 ALTO, 1 MEDIO, 2 BASSO.**

Istanza nuova di Claude, che ha ricevuto solo i file, il piano e la domanda, non il rapporto di gstack. Questo è il riassunto del suo
rapporto, scritto da chi ha chiesto la revisione.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** programma e modello uguali con 6, 22 e 97 core (emulatore RISC-V scritto da lui); nessun falso errore sul chip buono, anche
  con il canale A rallentato; regole TL-C lette riga per riga; nessun Verilog scaricato nei file nuovi né nei log.
- **NON verificato:** lr10 con il banco; mutazioni sul 5×5; l'equivalenza fra reset sincrono e asincrono; i guasti 1-6 uno per uno.

## Rilievi e cosa è cambiato
| # | Voto | Rilievo | Prova | Correzione |
| --- | --- | --- | --- | --- |
| 1 | ALTO | con 1 giro i dati privati si leggono una volta sola, quando valgono zero: tre chip che perdono o rovinano dati danno PASS | 1.800 dati privati ricevuti, 0 diversi da zero; gli stessi chip danno errori con 9 giri | ogni giro rilegge la parola del giro prima; 3 giri; errore se nessun dato riletto è diverso da zero; guasto 7 |
| 2 | ALTO | `run_all.sh` scrive "ALL CHECKS AS EXPECTED" anche con 16 corse fallite su 16 | righe eseguite su file finti | `check_results.sh`, un controllo per riga, provato con file sbagliati |
| 3 | ALTO | `run_all.sh` si ferma alla tabella delle porte | `FileNotFoundError` | `compare_ports.py` legge i file giusti |
| 4 | MEDIO | il controllo del traffico è "on" ma sul 5×5 nessuna finestra si chiude | fine a 47.615 cicli, finestra di 50.000 | 3 giri; finestre contate e stampate; zero finestre è un errore |
| 5 | BASSO | la maschera delle scritture non è controllata | una `PutFullData` con maschera FE passa | controllo della maschera sui bus esterni |
| 6 | BASSO | la richiesta `BtoT` (da lettore a scrittore) non capita mai | 0 in tutte le corse | il programma legge prima di sommare; il numero è stampato |
