# Rilettura dopo le correzioni: VCS su OpenTitan e "5 volte VCS" (24/12/2026)

Revisore nuovo e indipendente: ha ricevuto i file e la domanda. Non ha usato una skill gstack. Che il concorrente sia VCS è deciso da Mirco e non si discute.

## Verdetto: PULITO
**0 CRITICI, 0 ALTI, 2 MEDI, 3 BASSI.** I rilievi dei giri 19 e 20 sono risolti nella sostanza. I numeri del testo tornano con i programmi.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `vcs_public.py`, `vcs_public.awk`, `customer_cost.py` e `paid_simulator.py` rifatti: uscite identiche ai file salvati. Tutti i numeri della sezione OpenTitan e le soglie della proposta confrontati con quelle uscite.
- **Letto con lo strumento che riassume le pagine:** il rapporto di OpenTitan. Tornano data, VCS, le ore di tutte le 26 prove del CSV, la prova da 5,988 ore, e "Job timed out after * minutes" con 18 casi. Il tempo simulato l'ho ricontrollato su 7 prove, non su tutte.
- **NON verificato:** il codice di OpenTitan (`util/dvsim`, clock), letto solo dal revisore del giro 20; quante FPGA servono per quel chip. Lo scaricamento diretto del rapporto è bloccato dalla rete di questa sessione.

## I rilievi di prima
| Rilievo | Esito |
| --- | --- |
| 19 n. 1, limiti di durata, FPGA e prezzo | risolto; resta il rilievo 1 qui sotto |
| 19 n. 2, banco al 50% | risolto: "no, 5 è il tetto" |
| 19 n. 3, quale VCS | risolto |
| 19 n. 4, due passaggi | risolto; restano i rilievi 2 e 3 |
| 19 n. 5, confronto con le ore pubblicate | risolto: "è un massimo" |
| 19 n. 6, compilazione | risolto sotto la tabella; manca nella proposta (rilievo 2) |
| 19 n. 7 e 20 n. 2, prove mancanti | risolti: 26 prove, mediana 309 |
| 19 n. 8 e 20 n. 1, velocità del motore | risolti: 2,6, 4,8 e 8,3 kHz tornano |
| 20 n. 3, 4 e 5, clock, stessa corsa, tempo di CPU | risolti nei limiti |

## Rilievi

### 1. MEDIO. Su questi test 5 volte non basta, se servono 8 FPGA
- **Testo:** "Con i pacchetti e un banco al 20% si raggiunge se il motore fa almeno 2,6 kHz [...]"
- **Prova:** 24 delle 26 prove durano meno di 4 ore, metà meno di 2,25. A 2,25 ore la soglia su 8 FPGA è 6,25-6,96 (`rule` di `customer_cost.py`), non 5. Per 7 volte, con la mediana di 574, servono 574 / (0,85/7 - 0,05) = 8,0 kHz, non 4,8. Su una FPGA la soglia è 3,14-3,39 e 5 basta.
- **Da aggiungere dopo il punto sul banco al 50%:**
> - 5 volte però vale per test da 4 a 8 ore, e 24 di queste 26 prove durano meno di 4 ore. A 2,25 ore, la metà esatta, su 8 FPGA ne servono 6,3-7,0: con i pacchetti e un banco al 20%, circa 8 kHz sulla mediana dei test non ROM. Su una FPGA ne bastano 3,1-3,4. Quante FPGA servano per questo chip non si sa.

### 2. MEDIO. La proposta non dice se le 5 volte comprendono la compilazione
- **Testo:** "5 volte VCS, banco UVM compreso" e "5 volte misurate da lui".
- **Prova:** in `customer_cost.py` la velocità divide solo la corsa (`hours / speed`); la compilazione si somma a parte. Con 5 volte sulla corsa, 180 s per VCS e 2.495 s per noi, dal lancio al risultato il cliente vede 2,7 volte a 4 ore e 3,5 a 8 ore. Se misura l'attesa intera, trova un numero più basso di quello promesso.
- **Testo sostitutivo:**
> **5 volte VCS sulla corsa, banco UVM compreso e compilazione esclusa, su un chip grande.** La compilazione è già contata nella soglia. Dal lancio al risultato, con la compilazione di lr10, sono circa 2,7 volte a 4 ore e 3,5 a 8 ore: al cliente si dicono tutti e due i numeri.

### 3. BASSO. Nel primo passaggio manca "banco UVM compreso"
- **Testo:** "4 volte il miglior Verilator, misurato da noi su FPGA vera".
- **Prova:** `COSTO-CLIENTE.md` §1 dice "4× contro Verilator, banco UVM compreso" e lo chiama lo stesso passaggio. Non è uguale: un motore da 4 volte sul solo chip, senza pacchetti, dà 2,5 volte con il banco al 20% e 1,6 al 50%.
- **Testo sostitutivo:** "4 volte il miglior Verilator, banco UVM compreso, misurato da noi su FPGA vera".

### 4. BASSO. L'intestazione non dice come è stato letto OpenTitan
- **Prova:** la voce "Letto solo con lo strumento che riassume le pagine" nomina Synopsys, Siemens e EDA Playground. OpenTitan è detto solo nei limiti, più sotto. `CLAUDE.md` vuole questa informazione in cima.
- **Testo sostitutivo:** "le condizioni di Synopsys, Siemens e EDA Playground, e il rapporto e la scheda di OpenTitan."

### 5. BASSO. In `COSTO-CLIENTE.md` l'aggiornamento si attacca al titolo della proposta
- **Prova:** fra "**Proposta, la decide Mirco:**" e "**Aggiornamento, 24/12 sera:**" non c'è una riga vuota: in Markdown diventano un solo paragrafo, e l'elenco resta staccato dal suo titolo.
- **Correzione:** mettere il paragrafo "Aggiornamento" prima di "**Proposta, la decide Mirco:**", con una riga vuota fra i due.
