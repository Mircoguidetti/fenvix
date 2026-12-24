# Revisione del piano E2 con `plan-eng-review`, giro 1 (24/12/2026)

**Critici 0 / alti 1 / medi 2 / bassi 4. NON PULITO.**
Il piano è buono: il pezzo 1 (lo scambio) può partire com'è, con la correzione M1 alla prova 4. L'alto riguarda solo il pezzo 2 (le memorie) e si corregge con poche righe di piano e una prova in più.

## Cosa ha verificato / cosa NON ha verificato
**Verificato leggendo il codice** (ramo al commit f9477eee; tutto quello che segue è sotto `lab/rtl-fpga/`):
- 0x30 e il bit 4 di 0x08 sono liberi, e 0x28, 0x2C, 0x3C no (`core-v4-shell/rtl/fnx4_cl.sv:85-87, 125`; `fase3/banco/test_cl.py:213`);
- con i core in reset il ponte non si blocca: aspetta 7 cicli contati da lui, non `h_ack` (`fnx4_cl.sv:269, 321, 366`); la zona 6 senza anello legge 0;
- i nomi `u_fnx/u_m/u_m4` sono quelli cercati dai comandi AWS (`core-v4-shell/aws/rapporti.tcl:61-91`).

**Verificato con prove piccole in `/tmp/rev-e2`** (copie; nel repository non è cambiato niente):
- lettura e scrittura della memoria dati nello stesso ciclo: 1.528 casi di `prove4.py`, più un programma scritto a mano (A1);
- quante righe mandano all'host i 271 programmi (M1);
- Yosys 0.72 mette le due memorie, nella forma del piano, in 2 URAM; che cosa ne fa `tempi_yosys.py` (M2);
- lint del top con un filo sbagliato messo apposta (B3).

**Ultime correzioni dell'incarico (`CONTROLLO-24-12-sintesi.md`, E2), ricontrollate nel codice:** giuste `FNX4_RTL`, `NPREP` = 4 senza un ciclo libero, L almeno 4 con un registro in più, `prova_mappa` che guarda solo la fase 3, i programmi che riscrivono i risultati, 12,5 Block RAM per core, il limite di 5 (in Yosys 21 meno 16), i commit e i percorsi. Due mancanze: la trappola "stesso indirizzo nello stesso ciclo" non dice che una riga tiene 4 parole (A1), e la prova 4 non dice che serve un programma apposta (M1).

**NON verificato:** Vivado, il clock, la shell vera; la frase di AMD sull'ordine delle porte (presa dal piano, non riletta alla fonte); la prova 1 e la prova 4 intere (il codice non c'è ancora); il programma di M1 è stato accettato dal caricatore, non fatto correre. Codex e altri agenti: non usati, come chiesto. Script di gstack e telemetria: non lanciati.

## Rilievi
Le decisioni sui rimedi sono tutte **"deciso da Claude, da rivedere"**: si accetta il rimedio scritto.

### A1. ALTO (sicurezza 10/10): un programma giusto può leggere e scrivere la stessa riga della URAM nello stesso ciclo, e nessuna prova se ne accorge
- **Il piano dice** (§3): l'ISA vieta `LLD` e `LST` sullo stesso indirizzo, "quindi un programma giusto non dipende da quello che fa la URAM".
- **Non è vero.** L'ISA e il modello guardano la **parola** (`isa-v4/modello_v4.py:541`, `self.mvolo.get((c, ind), -1)`). Con il pezzo 2 l'indirizzo della URAM è la **riga**, cioè 4 parole.
- **Controesempio fatto girare** (L = 4): `LST` sulla parola 4 al ciclo 0, `LLD` sulla parola 5 al ciclo 2. Il modello lo accetta; nel core lettura e scrittura cadono nello stesso ciclo sulla riga 1. Con `LLD` sulla parola 4 il modello lo rifiuta, come dice il piano.
- **Le prove non lo vedono.** Ho messo nel core una memoria che in quel caso dà 0xDEAD: `prove4.py` (circuiti, densi, limiti, uscite lunghe, ricarica, partenze) dà **1.528 casi, 0 errori**. Il programma a mano invece sbaglia subito: "modello 0; RTL 57005". In quei 1.528 casi `LLD` e scrittura cadono nello stesso ciclo solo 7 volte, mai sulla stessa riga.
- **Conseguenza:** anche la prova con "un valore a caso" del piano passerebbe a vuoto sui programmi. Se Vivado mettesse la lettura sulla porta che lavora dopo, un errore nei dati non lo vedrebbe nessuno prima della FPGA.
- **Rimedio:**
  1. correggere la frase del §3: lo stesso indirizzo di parola è vietato, la stessa riga no, e lì i 3 quarti non scritti devono uscire giusti;
  2. memoria di prova: a caso **solo** la parola scritta in quel ciclo, le altre 3 col loro valore;
  3. una prova a mano: tutte le 12 coppie di quarti diversi, `LLD` a L − 2 cicli dalla `LST`, anche a cavallo di due periodi. Un guasto "tutta la riga sporca" deve essere visto;
  4. nell'elenco per la prossima sintesi: controllare nel rapporto che la lettura stia sulla porta A e la scrittura sulla B.

### M1. MEDIO (10/10): con i 271 programmi l'anello verso l'host non si riempie mai, quindi la prova 4 ha bisogno di un programma suo
- **Il piano dice** (§4, prova 4): l'host smette di leggere "finché ogni FPGA ha un messaggio pronto e niente posto nell'anello (registro 23 che cresce)". Non dice con quale programma.
- **Conto fatto su tutti i 271:** se l'host non legge, i crediti non tornano e ogni FPGA si ferma dopo Q copie per lotto. Verso l'host restano al più **48 righe** (testate comprese); l'anello più piccolo ne ha **512** (A almeno 9, `scambio-pcim/host/fnxs_host.h`, `fnxs_turn_on`).
- Con A = 11 (la misura d'esempio di `fnxs_host.h:59`) i lotti da soli non lo riempiono con nessun programma: al più 1.024 righe (`NRIGHE`) + 256 testate = 1.280 su 2.048.
- **Rimedio:** scrivere nel piano A = 9 e un programma apposta. Il caricatore ne accetta uno con 60 lotti da 33 parole verso l'host e Q = 4: 720 righe. La prova deve fallire se il registro 23 non cresce in tutte le FPGA.

### M2. MEDIO (10/10): il percorso più lungo con le URAM viene sbagliato se si copia solo `stima_yosys.py`
- **Il piano dice** (§4, prova 6; §6): Yosys "in una copia di `stima_yosys.py`" dice il percorso più lungo e di quanti livelli cresce col selettore del quarto.
- Il conto sta in un altro file. `core-v4-shell/tempi_yosys.py:12` riconosce come registri solo `FD`, `RAMB`, `SRL`: la URAM finisce fra la logica (riga 52).
- **Misurato** su una rete con le 2 URAM: 288 uscite su 288 trattate come logica che si attraversa, 0 come partenza; 0 dei 135 ingressi contati come arrivo. Il percorso "indirizzo → URAM" non si vede e quello "URAM → selettore" parte dal posto sbagliato. In più `stima_yosys.py:167` si ferma davanti a `URAM288`.
- **Rimedio:** copiare e correggere tutti e due: URAM fra i registri, con il suo ritardo dal clock ai dati preso da un documento AMD e scritto con la fonte, e una colonna URAM nel conto. Un controllo: la rete deve avere partenze e arrivi da URAM.

### B1. BASSO (9/10): nella prova 2 "tutte le uscite e tutti i registri interni" non possono essere uguali
- `mem_q` da 16 bit diventa una riga da 64 più 2 bit (`core-v4/rtl/fnx4_core.sv:212, 278`). Con la memoria a caso, a ogni scrittura dell'host lettura e scrittura hanno lo stesso indirizzo, nel programma (r. 127-128) **e nei dati** (r. 271-273; il piano lo dice solo per il programma): `h_rd` è diverso e non conta. Le parole di programma mai caricate partono a caso (`banco/rtl4.py:70`; `modello/carica4.py:303` scrive solo quelle usate).
- **Rimedio:** elenco scritto delle eccezioni: `mem_q` si confronta dopo il selettore, `h_rd` solo per le letture, del programma solo le parole caricate.

### B2. BASSO (9/10): nella prova 1 alcune funzioni di `fnx_host.c` e i nomi delle porte non vanno bene così
- `fnxh_avvia` scrive sempre 1 (`fase3/host/fnx_host.c:143`), ma nella v4 quel dato è il numero della corsa (`fnx4_macchina.sv:134`); `fnxh_aspetta` accetta un solo Vcycle (r. 156); `fnxh_carica_core` non scrive Rd né la cassetta. La shell finta conosce `Vfnx_cl` e `ocl_awvalid` (`piattaforma_cl.cpp:21, 110`), il top ha `ocl_cl_awvalid`. `real_cores.cpp:141-148` legge `o_stato`, `o_j`, `o_errore`, che il top non ha.
- **Rimedio:** una riga nel piano: solo le funzioni di base (`fnxh_scrivi`, `_leggi`, `_blocco`, `_macch_*`), come fa già `core-v4-shell/banco/cl4.py`; shell finta copiata con i nomi del top; stato, j ed errori letti dai registri 2, 6 e 3, svuotando gli anelli mentre si aspetta.

### B3. BASSO (10/10): il lint di `core-v4-shell` non guarda il top, che adesso ha righe nostre
- `core-v4-shell/lint_f2.sh:16` toglie gli avvisi di `fnx_cl_f2`. Con un filo da 8 bit su `cl_sh_pcim_awid` (16 bit) quel filtro non dice niente; quello di `fase3/f2/lint_f2.sh:24` stampa `WIDTHEXPAND`.
- **Rimedio:** usare il filtro della fase 3 (ammessi solo i file di AWS e il banco N4). Senza guasti il top con lo scambio passa già pulito.

### B4. BASSO (9/10): "al più 7" registri verso i core non è il numero giusto
- 7 è l'andata e ritorno della porta dell'host. Dentro il core ci sono più di 12 registri in fila senza reset (`fnx4_core.sv:187-252`, L = 14), e il circuito stesso conta DP + L + salti + 4 = 35 cicli per svuotarsi a 8 × 8 (`fnx4_passo.sv:50`). Nessun danno: a motore fermo quei valori non si scrivono, e il bit è un livello.
- **Rimedio:** scrivere 35 al posto di 7, e tenere nella prova di 0x30 anche il reset più corto che l'host può fare.

## Le sezioni della skill
**Passo 0, dimensione.** Più di 8 file e 2 moduli: scatta la domanda sulla complessità. Si tiene la disposizione del piano, perché i file generati da sostituzioni evitano copie a mano ("deciso da Claude, da rivedere"). Nessun taglio: gli 8 punti di chiusura dell'incarico sono tutti nel piano.
**1. Architettura: 1 rilievo (A1).** Due forme confrontate: (a) lo scambio nel top davanti al ponte, come nel piano; (b) lo scambio dentro `fnx_macchina`. Si tiene (a): il ponte resta provabile da solo e serve anche alla strada B. Bandierine rosse: elenco tenuto a mano in due posti (0x30 e bit 4 nel circuito e nei documenti), coperto dalla prova 7.
**2. Qualità: 2 rilievi (B3, B4).** Il riuso è giusto: `fai_ponte.py`, `integration_top.py` e `patches.py` fanno già sostituzioni che si fermano se il testo cambia.
**3. Prove: 4 rilievi (M1, M2, B1, B2).**
```
0x30 scrivi/rileggi, core in reset ....... [coperto: prova 3]   bit 4 con scrittura/lettura .... [coperto: prova 3]
271 programmi dal top .................... [coperto: prova 1, vedi B2]
scambio pieno -> spegni -> rst -> riparti  [BUCO: manca il programma, M1]   senza rst fallisce [coperto: prova 4]
LLD e LST, stessa parola ................. [vietato dall'ISA, coperto dal modello]
LLD e LST, stessa riga, altra parola ..... [BUCO: A1]
W non multiplo di 4, oltre W ............. [coperto: §3 e caso "limiti" di prove4.py]
percorso con URAM ........................ [BUCO: M2]
```
**4. Velocità: nessun altro rilievo.** Il ponte non cambia i cicli per battuta; le prove lunghe vanno su GitHub (`prove4.py` intero: 1.967 s nell'ultima corsa salvata).
**Guasti possibili:** bit dimenticato a 1 → bit 4 (si vede); `rst` saltato → prova 4; anello mai pieno → M1; riga letta e scritta insieme → **A1, oggi muto: unico buco grave**.
**C'è già:** scambio, rubinetto OCL, parte host, banco dei core veri. **Fuori:** E3, K1, H1, sintesi. **TODO nuovi:** nessuno. **In parallelo:** no, i due pezzi toccano gli stessi file.

## Lavori
- [ ] **T1 (prima del pezzo 2)**: A1, frase del §3, memoria di prova, prova a mano con le 12 coppie, guasto "riga sporca", controllo delle porte nella sintesi.
- [ ] **T2 (prima della prova 4)**: M1, programma da almeno 513 righe verso l'host, A = 9.
- [ ] **T3 (prima della prova 6)**: M2, copia di `tempi_yosys.py` con le URAM.
- [ ] **T4**: B1-B4, quattro correzioni di testo nel piano.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 1 | ISSUES OPEN (registro di gstack non scritto) | 7 rilievi, 1 buco grave (A1) |
| CEO, Design, DX, Outside Review | non lanciate | fuori da questo incarico | 0 | — | — |

- **VERDICT:** ENG NON PULITO; dopo le correzioni serve un altro giro.

NO UNRESOLVED DECISIONS
