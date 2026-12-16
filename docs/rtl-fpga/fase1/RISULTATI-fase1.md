# Risultati della fase 1: banco di prova (chiusa il 15/12/2026, notte)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, file in `lab/rtl-fpga/fase1/risultati/`):** i numeri delle tabelle qui sotto. PicoRV32 e
  Rocket a 64 core rifatti al giro 25; Rocket piccolo, Rocket grande e il divisore su PicoRV32, Rocket piccolo e Rocket
  grande rifatti il 16/12 sul codice finale (dopo il giro 29). La quota stretta è calcolata da
  `lab/rtl-fpga/fase1/copertura_stretta.py`, uscita in `risultati/copertura-stretta.txt`; il secondo modo legge la
  stessa riga in un altro modo e rifà il conto con frazioni esatte: controlla lettura e calcolo, non la prova (non
  esiste un'altra fonte di quei due conteggi).
- **Verificato (MISURATO, git e registro):** revisione da capo con gstack `review` completa (11 specialisti) e 8 giri
  del revisore esterno (22-29), ultimo PULITO senza rilievi (`fase1/gstack/22-review-chiusura-fase1.md`).
- **NON verificato:** le misure a più core (`misura-core-*.txt`, divisore a 32 e 64 core) sono di prima delle
  correzioni della revisione da capo e non sono state rifatte (costano ore). Le correzioni aggiungono solo controlli che fermano la
  conversione e non cambiano FNX-IR sulla strada FIRRTL di Rocket (Rocket piccolo e grande rifatti danno lo stesso
  hash); il confronto a 64 core con Verilator invece è stato rifatto (giro 25).
- **MISURATO (16/12, `risultati/misura-core-80.txt`):** 80 core non stanno sotto il tetto di 10,7 GB che la prova si
  impone (80% del tetto della sessione, 14,34 GB, meno 0,7 GB di margine): elaborazione e conversione passano
  (1.877.463 operazioni, 97.021 registri), il confronto si ferma per il tetto durante la compilazione di Verilator
  (picco della macchina 10,81 GB). 96 core non si elaborano (la JVM finisce l'heap da 8 GB). Quindi 64 core è il più
  grande provato che sta; fra 64 e 80 core non si è provato.

## Obiettivo del piano (PIANO-v4, fase 1, "Alla fine esiste")
PicoRV32, Rocket piccolo e il Rocket più grande che sta in 15 GB, letti da circt-verilog/firtool non modificati,
convertiti in FNX-IR, divisi in pezzi, eseguiti dal nostro interprete con lo stesso hash dello stato di Verilator a
ogni ciclo. **Raggiunto** (tabelle sotto).

## Chip confrontati con Verilator ciclo per ciclo (MISURATO; uguali sui bit stretti, vedi l'ultima colonna e i limiti)

| Chip | Dimensione FNX-IR | Cicli uguali | Programma | Quota dei bit-ciclo confrontati in modo stretto |
| --- | --- | --- | --- | --- |
| PicoRV32 (Verilog) | 1.987 operazioni, 142 registri, 1 memoria | 621.533, hash finale `32d346e3f6534847` | firmware completo, stampa "ok" | 93,70% |
| Rocket piccolo (Chisel) | 14.252 operazioni, 719 registri, 41 memorie | 24.000, hash `19924d6d90606a1a` | programma di prova, segno di fine e valore di controllo giusti | 4,05% |
| Rocket grande, 1 core (Chisel) | 35.293 operazioni, 1.917 registri, 87 memorie | 26.000, hash `931e949ea7e58ada` | stesso programma a 64 bit, giusto | 2,24% |
| Rocket grande, 64 core (il più grande provato che sta sotto il tetto; 80 non sta) | 1.517.711 operazioni, 78.173 registri, 945 memorie | 300, hash `0f6bfcc778ac3b2d`; picco della macchina 10,23 GB | nessuno (tutti i core partirebbero dalla stessa ROM con la stessa pila) | 2,48% |

## Chip divisi in pezzi (divisore v0 con KaHyPar, MISURATO)
- PicoRV32 e Rocket piccolo: k = 2, 4, 8 pezzi, stato uguale all'interprete intero a ogni ciclo (Rocket piccolo
  3.000 cicli; per k = 8: 148 valori scambiati per ciclo, 5 giri per ciclo).
- Rocket a 64 core: k = 2 e 4 uguali per 80 cicli; k = 8 fermato dal tetto che la prova si impone (10,7 GB; picco
  della macchina 10,83 GB), non dalla memoria della sessione (14,34 GB). I numeri per la fase 2 (valori scambiati, giri per ciclo) sono in `risultati/divisore-*.txt`.

## Limiti dichiarati (onesti)
- **Su Rocket il confronto stretto copre solo il 2-4% dei bit-ciclo.** Il resto dipende da valori X (registri senza
  reset e memorie non inizializzate): i due Verilator partono uno con tutti 0 e uno con tutti 1, lì danno valori diversi e non c'è
  un valore giusto con cui confrontare. Ogni nome mai confrontato è controllato sul FIRRTL ed è davvero un registro
  senza reset o una memoria (`rocket/mai-stretti-*.txt`). Il programma di prova che finisce con il valore giusto è
  una seconda prova, indipendente dagli X. Per la fase 2 il problema non c'è: il compilatore si confronta con il
  nostro interprete, che ha lo stato completo e senza X (come già fa il divisore).
- Il Rocket a 64 core non ha programma; il programma gira sul Rocket grande a 1 core.
- Verilog: i costrutti dove circt-verilog 1.165 dà un valore diverso da Verilator fermano la conversione o il
  confronto, con un messaggio (contratto `contratti/FNX-IR.md` §4-§5). Un limite dichiarato: una selezione `+:`/`-:`
  in parte fuori dal vettore può passare con il valore di Verilator, che è diverso dallo standard (X) (§5). Dopo le
  correzioni nessun valore diverso da Verilator è stato accettato nei progetti di prova dei revisori (almeno 474 tra i
  giri 23-29, ognuno rifatto sul codice corretto del suo giro, RIPORTATO dai loro rapporti; sul codice di prima i giri 23-25 ne avevano trovati, corretti con Q2g, Q2e-ter e
  Q2e-quater). Altri limiti dello stesso tipo sono nel contratto, per esempio la divisione per zero (K4).

## Tempo e stima
Stima del piano: 12,5 giorni. Tempo vero: circa 8 ore di lavoro il 15/12, più circa 5 ore di revisione da capo
(dalle 18:45 UTC, ora di avvio della review nel registro, riga 45, all'ultimo commit dei revisori `673e9b5` alle
23:55, MISURATO), più le prove rifatte il 16/12. Per la regola "molto prima della stima = codice da junior" tutto il codice è
stato rivisto da capo: trovati e corretti 10 errori gravi (4 CRITICI dalla review gstack, 6 CRITICI o ALTI dai revisori
esterni, per esempio i valori con segno nel Verilog). Nessuno toccava i chip delle prove: PicoRV32 (rifatto al giro 25), Rocket
piccolo e Rocket grande (rifatti il 16/12 sul codice finale) danno lo stesso hash finale di prima delle correzioni
(MISURATO, confronto con `git show f4eaa0c:lab/rtl-fpga/fase1/risultati/...`); il divisore rifatto dà gli stessi
numeri di partizione e scambio, riga per riga (cambiano solo tempi e memoria del processo).

## gstack
Registro `docs/rtl-fpga/REGISTRO-GSTACK.md`: 45 righe per fase 0 e 1, ognuna con una skill gstack; il revisore
esterno è nella stessa riga o in quella dopo (righe 11, 22 e 25 hanno il revisore nelle righe seguenti). In più il
confronto dei provider di FPGA (righe P1-P8). Rapporti completi in `docs/rtl-fpga/fase1/gstack/`.
Rifare gli strumenti da zero: `lab/rtl-fpga/installa.sh` e `lab/rtl-fpga/installa-rocket.sh`.
