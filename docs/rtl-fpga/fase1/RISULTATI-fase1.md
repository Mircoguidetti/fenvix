# Risultati della fase 1: banco di prova (chiusa il 15/12/2026, notte)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, file in `lab/rtl-fpga/fase1/risultati/`, rifatti dopo la revisione da capo):** i numeri delle
  tabelle qui sotto; la quota stretta con `lab/rtl-fpga/fase1/copertura_stretta.py` (secondo modo: frazioni esatte
  nello stesso programma, stesso risultato), uscita in `risultati/copertura-stretta.txt`.
- **Verificato (MISURATO, git e registro):** revisione da capo con gstack `review` completa (11 specialisti) e 8 giri
  del revisore esterno (22-29), ultimo PULITO senza rilievi (`fase1/gstack/22-review-chiusura-fase1.md`).
- **NON verificato:** le misure a più core (`misura-core-*.txt`, divisore a 32 e 64 core) sono di prima delle
  correzioni della revisione da capo e non sono state rifatte (costano ore). Le correzioni aggiungono solo controlli
  che fermano la conversione e non cambiano FNX-IR sulla strada FIRRTL di Rocket; il confronto a 64 core con
  Verilator invece è stato rifatto (giro 25).

## Obiettivo del piano (PIANO-v4, fase 1, "Alla fine esiste")
PicoRV32, Rocket piccolo e il Rocket più grande che sta in 15 GB, letti da circt-verilog/firtool non modificati,
convertiti in FNX-IR, divisi in pezzi, eseguiti dal nostro interprete con lo stesso hash dello stato di Verilator a
ogni ciclo. **Raggiunto** (tabelle sotto).

## Chip uguali a Verilator ciclo per ciclo (MISURATO)

| Chip | Dimensione FNX-IR | Cicli uguali | Programma | Quota dei bit-ciclo confrontati in modo stretto |
| --- | --- | --- | --- | --- |
| PicoRV32 (Verilog) | 1.987 operazioni, 142 registri, 1 memoria | 621.533, hash finale `32d346e3f6534847` | firmware completo, stampa "ok" | 93,70% |
| Rocket piccolo (Chisel) | 14.252 operazioni, 719 registri, 41 memorie | 24.000, hash `19924d6d90606a1a` | programma di prova, segno di fine e valore di controllo giusti | 4,05% |
| Rocket grande, 1 core (Chisel) | 35.293 operazioni, 1.917 registri, 87 memorie | 26.000, hash `931e949ea7e58ada` | stesso programma a 64 bit, giusto | 2,24% |
| Rocket grande, 64 core (il più grande in 15 GB) | 1.517.711 operazioni, 78.173 registri, 945 memorie | 300, hash `0f6bfcc778ac3b2d`; picco della macchina 10,23 GB | nessuno (tutti i core partirebbero dalla stessa ROM con la stessa pila) | 2,48% |

## Chip divisi in pezzi (divisore v0 con KaHyPar, MISURATO)
- PicoRV32 e Rocket piccolo: k = 2, 4, 8 pezzi, stato uguale all'interprete intero a ogni ciclo (Rocket piccolo
  3.000 cicli; per k = 8: 148 valori scambiati per ciclo, 5 giri per ciclo).
- Rocket a 64 core: k = 2 e 4 uguali per 80 cicli; k = 8 fermato dal tetto di memoria della sessione (10,8 GB di
  picco). I numeri per la fase 2 (valori scambiati, giri per ciclo) sono in `risultati/divisore-*.txt`.

## Limiti dichiarati (onesti)
- **Su Rocket il confronto stretto copre solo il 2-4% dei bit-ciclo.** Il resto dipende da valori X (registri senza
  reset e memorie non inizializzate, che Verilator riempie a caso): lì due Verilator danno valori diversi e non c'è
  un valore giusto con cui confrontare. Ogni nome mai confrontato è controllato sul FIRRTL ed è davvero un registro
  senza reset o una memoria (`rocket/mai-stretti-*.txt`). Il programma di prova che finisce con il valore giusto è
  una seconda prova, indipendente dagli X. Per la fase 2 il problema non c'è: il compilatore si confronta con il
  nostro interprete, che ha lo stato completo e senza X (come già fa il divisore).
- Il Rocket a 64 core non ha programma; il programma gira sul Rocket grande a 1 core.
- Verilog: i costrutti dove circt-verilog 1.165 si comporta in modo diverso da Verilator o dallo standard fermano
  la conversione con un messaggio (contratto `contratti/FNX-IR.md` §4-§5); nessun valore sbagliato accettato nei
  progetti di prova dei revisori (più di 400 tra i giri 23-29, MISURATO dai loro rapporti).

## Tempo e stima
Stima del piano: 12,5 giorni. Tempo vero: circa 8 ore di lavoro il 15/12, più circa 5 ore di revisione da capo
(18:45-23:55 UTC, MISURATO dai commit). Per la regola "molto prima della stima = codice da junior" tutto il codice è
stato rivisto da capo: trovati e corretti 10 errori gravi (4 CRITICI dalla review gstack, 6 CRITICI o ALTI dai revisori
esterni, per esempio i valori con segno nel Verilog). Nessuno toccava i chip delle prove: PicoRV32, Rocket piccolo e Rocket
grande, rifatti dopo le correzioni, danno lo stesso hash finale di prima (MISURATO, `git show f4eaa0c:...`).

## gstack
Registro `docs/rtl-fpga/REGISTRO-GSTACK.md`: 45 righe per fase 0 e 1, ognuna con skill gstack e revisore esterno.
Rifare gli strumenti da zero: `lab/rtl-fpga/installa.sh` e `lab/rtl-fpga/installa-rocket.sh`.
