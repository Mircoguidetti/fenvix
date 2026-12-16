# gstack plan-eng-review: T6 passo 1, catene di mux riordinate ad albero

- Skill: gstack `plan-eng-review` 1.111.7.0 completa, in un agente, 16/12/2026, sul piano `fase2/CATENE-MUX.md`
  (commit 08d59f2). Revisore esterno nuovo (istanza di Claude, solo file e domanda). Approvazioni dentro la skill
  (*deciso da Claude, da rivedere*): niente aggiornamento; /office-hours saltato; forma del piano (passo sul FNX-IR).

## Giro 1
plan-eng-review: **NON PULITO** (1 ALTO, 1 MEDIO, 2 BASSI). Revisore esterno: **PULITO** (1 MEDIO, 2 BASSI).
Il revisore della skill ha fatto una trasformazione di prova: FPGA 7 VCPL 115.980 -> 2.437, FPGA 0 30.190 -> 2.686.

| # | Fonte | Voto | Rilievo | Azione |
|---|---|---|---|---|
| 1 | skill | ALTO | S1 falso: `mgen.py`, `prova_rocket_cpp.py`, `confronto_verilator.py` chiamano `legalizza` diretto; prove senza il codice nuovo; `stesso_programma` si romperebbe | una sola funzione `compila_fpga.prepara`; tutti i punti passano da lì; `stesso_programma` con `catene=False` |
| 2 | esterno | MEDIO | uso unico contato per nodo lettore: `mux(c, m, m)` perde un valore | letture contate per argomento; casi nella prova 1; guasto nuovo |
| 3 | skill | MEDIO | "la memoria non peggiora" falso: 1.238 -> 2.729 MiB con i due FNX-IR vivi | scritto; picco misurato nella prova 5; piano B |
| 4 | skill | BASSO | operazioni in più 3,1%, non 0,5% | corretto |
| 5 | entrambi | BASSO | n = 8.191, non 8.194; a 32 core l'ultimo mux ha condizione `extract` | corretto |

## Giro 2
plan-eng-review: **PULITO** (1 MEDIO, 3 BASSI). Revisore esterno nuovo: **NON PULITO**, 1 CRITICO: il FNX-IR del
64 core era di prima del convertitore C0; riconvertito con HEAD il cammino è 269 e la catena non c'è. Claude ha rifatto
la conversione (sha cc58e7341675cf68, uguale al revisore). Azione: il passo non si fa (*deciso da Claude, da
rivedere*), il piano resta come storia con lo stato in cima; le misure del 64 core si rifanno sul FNX-IR di oggi. I
rilievi MEDIO e BASSI del giro 2 riguardano il passo che non si fa: non applicabili.
