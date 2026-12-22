# N5: più clock e reset asincrono (U6) — risultati del codice (18/12/2026)

Progetto: `PROGETTO-n5.md` (non pulito al giro 6; Mirco: "No, parto con il codice", 18/12 13:07 UTC, i punti aperti
si decidono con i test contro Verilator). Contratto: `docs/rtl-fpga/contratti/FNX-IR-v2.md`. Codice:
`lab/rtl-fpga/n5-clock/` (`fnxir2/`, `guscio/`, `q5/`). Strumenti: `bash lab/rtl-fpga/installa.sh` poi
`source /home/claude/strumenti/ambiente.sh` (circt-verilog e firtool 1.165, Verilator come in fase 1).

Etichette: MISURATO = rifatto da un programma salvato qui, con il file del risultato accanto; STIMATO = calcolo o
giudizio; RIPORTATO = detto da altri (revisori, fonti) e non rifatto qui.

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, programmi e risultati in `lab/rtl-fpga/n5-clock/`):
- FNX-IR v2 (testo, lettore stretto, calendario), convertitore v2, abbassamento a v0, interprete v2: contro Verilator
  (copia 0, confronto stretto di tutti i registri e memorie a ogni tick attivo) nei due modi "v2" (Interprete2) e
  "v0" (interprete della fase 1 sul `.fnx` abbassato), su 4 chip: `due.v`, `tre.v`, `cg2.fir` (nostri),
  `dpretet/async_fifo` (pubblico, commit 606b27e), più 2×PicoRV32 su due clock con la maschera P1 (piano B di D9).
- Che il banco veda gli errori: 17 guasti messi apposta tutti visti, e 19 corse giuste senza differenze
  (`risultato_test_guasti.txt`).
- Costo delle abilitazioni in istruzioni FNX-W (compilatore della fase 2 usato da fuori, non cambiato).
- Chip a un clock: test della fase 1 uguali prima e dopo; col piano C il `.fnx` di PicoRV32 è di nuovo identico a
  quello di prima di N5 (sha256 72a19ad2…cbeb, 142 registri; dal giro 10 al giro 14 aveva registri in più che valevano
  sempre 0) ed è uguale a Verilator per tutto il firmware (621.533 cicli, `prova_pico.py`, sezione 4).
- Correzione Q5 del convertitore v0 (D7): 42 controesempi su 42 fermati, 300 casi casuali (anche con sotto-moduli,
  argomenti `output` di funzioni, fronte nel corpo del blocco, `++` dentro un indice o dentro un argomento di una
  funzione, `++` su 1 bit, assegnamenti usati come espressione anche in `always @*`, funzioni che scrivono variabili del
  modulo, `<=` e `=` sulla stessa variabile) senza risultati sbagliati; dal giro 8 si ferma anche il registro senza
  valore iniziale che circt-verilog sostituisce con una costante diversa da 0 (dal giro 9 cercato nel suo modulo,
  anche per tipi packed, enum e variabili di stato scritte con `=`, e memorie scritte solo con costanti). Dal giro 10
  al giro 14 il convertitore scriveva 0 nei registri semplici senza valore iniziale in copie dei file; dal piano C
  (giro 14, regola di Mirco del 22/12) non più: ogni registro senza valore iniziale va alla sonda, e restano gli stop
  del giro 10 per le memorie che circt-verilog non tiene e per le variabili di interface. Controesempi dei revisori
  dei giri 8-14 (programmi `misura_giro8.sh` … `misura_giro14.sh` e `misura_giro14c.sh`, sezione 5), con il piano C:
  74 file, 13 accettati con 0 differenze contro Verilator, 61 fermati, 0 diversi; i convertitori dei giri di allora
  ne sbagliavano una parte in ogni giro (sezione 5 e §8). Fermate in più rispetto al giro 14: 18 file che il
  convertitore con gli 0 accettava giusti (registri che circt-verilog sostituisce con una costante diversa da 0:
  la sonda li ferma, il messaggio dice di dare un valore iniziale).
- Guscio (T10): 25 forme di banco SystemVerilog e 5 forme di banco C++ misurate contro Verilator.
- Prova a caso (sezione 9): 4000 moduli con i costrutti dei giri 5-7, registri senza valore iniziale, sotto-moduli
  con nomi di registro uguali, tipi packed, variabili di stato con `=`, sei forme di memoria, funzioni void con
  argomento `output`, registri in una `interface`, `always_ff`, commenti con `;`, commenti `/* */` prima della
  dichiarazione, identificatori con escape, macro e più dichiarazioni sulla stessa riga, due clock e reset: 0
  differenze silenziose; più 2000 moduli della prova mirata sui nomi (sezione 9): 0 (il convertitore del giro 12 ne
  dà 49 su 1000 nella prova mirata, quello del giro 11 2 su 2000 con la grammatica del giro 12, quello del giro 10 9 su 2000 con la grammatica del giro 11, quello del giro 9 90 su
  2000 con la grammatica del giro 10). Col piano C (giro 14): 4000 casi della prova grande e 2000 della prova mirata
  con le forme del giro 13 (`ifdef VERILATOR`, macro su due righe, `` `line ``), 0 differenze; il convertitore del giro
  13 ne sbaglia 120 su 1000 nella prova mirata (sezione 9).

NON verificato:
- Memorie (array unpacked) senza valore iniziale: si controlla che circt-verilog le tenga (come `seq.firmem`, che
  si contano perché perdono il nome; come registro-array con il loro nome; o con un registro per elemento, contati
  sulla posizione nel sorgente: dalla revisione del piano C esattamente uno per elemento, largo quanto l'elemento,
  con tutte le copie del modulo della stessa grandezza; prima un elemento scritto a pezzi nascondeva un elemento
  sostituito da una costante, risultato sbagliato). Dentro una `seq.firmem` o un registro-array non si controlla che
  circt-verilog non sostituisca con una costante un singolo elemento: nelle prove e nelle due revisioni non è
  successo, ma non è dimostrato.
- Sonda (dal piano C per tutti i registri senza valore iniziale che circt-verilog toglie): scrive i valori 1 e poi 0
  nella dichiarazione, in una copia del testo dopo il preprocessore di circt-verilog (lo stesso testo da cui viene
  l'albero di Verilator usato per le posizioni, Q2f), e vale solo se nel testo di circt-verilog il valore è arrivato
  al registro (`zeri_arrivati`); se no il registro si ferma. Il circuito che si converte è sempre quello dei file
  veri. Si accetta solo se i valori costanti di `next` e del reset del registro sono tutti 0; ogni altra forma si
  ferma (fermate di troppo possibili, non contate in generale). Non provata con forme più rare di quelle dei
  controesempi e della prova a caso.
- Dichiarazione per la sonda: nome e fine della dichiarazione si cercano in una copia del testo con commenti,
  stringhe e identificatori con escape sostituiti da spazi (stesse colonne; dal giro 12), perché Verilator conta un
  commento `/* */` come una colonna sola; con un commento, una stringa, un identificatore con escape o un backtick
  prima del nome sulla riga la sonda non scrive niente e il registro si ferma. Il riconoscimento è fatto a mano (non
  con il preprocessore): provato con i commenti `//` e `/* */` e con identificatori con escape, non con forme rare
  (stringhe con `;` in un valore iniziale, attributi `(* *)`). In un `generate for` il valore della sonda vale per
  tutte le copie del blocco.
- Controllo del giro 14 (`zeri_arrivati`, dal piano C solo per la sonda): legge il testo che circt-verilog 1.165
  stampa prima di llhd-deseq (`llhd.sig`, `llhd.assign`, `hw.constant`); controlla che in ogni hw.module del modulo
  ci sia un solo segnale con il nome del registro e che il valore della sonda ci sia arrivato. Per i tipi a 2 stati
  (`bit`, `int`) circt-verilog mette già 0 nella dichiarazione, quindi il valore 0 risulta sempre arrivato
  (rilievo del revisore esterno del giro 14): la sonda passa al valore 0 solo se il valore 1 è arrivato nello stesso
  posto. Se un'altra versione di circt-verilog stampa in un altro modo, nessun valore risulta arrivato e i registri si
  fermano (STIMATO dal codice, non provato con un'altra versione).
- D2/D6 dal giro 14: contano solo i blocchi della variabile con il nome del registro; un design che dà ai due
  strumenti due circuiti diversi con le stesse posizioni (`ifdef VERILATOR` con la stessa variabile scritta in modo
  diverso) non si vede: lì Verilator e circt-verilog simulano chip diversi anche senza il convertitore.
- Fermate di troppo: un registro packed (struct, array packed) senza valore iniziale che circt-verilog toglie si
  ferma anche quando la costante è 0 e il modello sarebbe giusto (la sonda non funziona sui tipi packed; nella prova
  a caso 15 casi del seme 1, sezione 9). Non è una differenza silenziosa; il messaggio dice di scriverlo come
  vettore di bit.
- Blocchi generate: il controllo del registro sparito li copre (prefisso `f_0.`), ma `prova2.py` non sa confrontare
  questi chip con Verilator (nomi H5), quindi non ci sono misure contro Verilator con generate.
- Velocità e risorse sulla FPGA: N5 non tocca compilatore né motore; nessuna prova su FPGA o su AWS (0 €).
- Chip dei clienti: i chip provati sono 4 più 2×PicoRV32; altri stili (più di 3 clock, clock gate diversi dalla
  cella di rocket-chip, reset sincronizzati a mano) non sono provati.
- Il guscio vero della fase 5: T10 prova un guscio di prova (modulo SV che campiona) e la funzione
  `tick_da_fronti()`; tempi delle uscite verso il banco del cliente e percorsi combinatori fra ingressi e uscite
  restano alla fase 5.
- La forma (h) (ingresso cambiato con `=` sul fronte) è una corsa: il guscio la ferma, ma senza fermata Verilator
  ha dato 0 differenze su questi semi; non dice che sia giusta in generale.

## 1. Cosa fa la v1 (in breve)

- Clock che arrivano da fuori, con rapporto intero e fase fissa, si dichiarano con `--clock NOME=PERIODO[@FASE]`.
  Il convertitore scrive FNX-IR v2 (un dominio per registro e per scrittura di memoria); `abbassa.py` la porta a una
  v0 con un clock solo (`fnx_clock_base`), un contatore `fnx_tick` e un'abilitazione per dominio. Verso il
  compilatore esce sempre una v0: compilatore e motore non cambiano.
- Reset asincrono attivo alto da porta, e attivo basso solo nella forma `negedge porta` (letta nell'albero di
  Verilator sui file originali); discesa del clock solo nella forma `negedge porta`.
- Porte di clock con abilitazione: solo la cella `EICG_wrapper.v` di rocket-chip (commit 052ab7b, controllo sha256),
  strada FIRRTL (decisione di Mirco D12). Il file si scarica nei test, non è nel repo.
- Si fermano con un messaggio (MISURATO in `risultato_test_converti2.txt`: 68 casi su 68 come atteso, 49 fermate e
  19 forme accettate): clock generati dentro il chip (divisore), clock usati come dati, `clock_mux` (strada FIRRTL),
  discesa o reset attivo basso in altre forme, reset da logica, porte di clock fatte con logica, clock non dichiarati
  o dichiarati e non usati, periodo dispari, fase ≥ P/2, registro o memoria scritti da più di un blocco `always`
  (con clock diversi o uguali), blocchi che circt-verilog lascia come processo (`llhd.process`) o traduce usando il clock come
  segnale (variabile temporanea scritta con `=` in un blocco con reset asincrono), `++` o `--` su un valore di 1 bit,
  assegnamento usato come espressione (ovunque), funzione o task che scrive una variabile non sua,
  variabile scritta con `<=` e anche con `=` nello stesso blocco con fronte, registro senza valore iniziale che
  circt-verilog sostituisce con una costante diversa da 0 (sonda; dal giro 10 al giro 14 ai registri semplici il
  convertitore dava 0, dal piano C non più, sezione 5), memoria senza valore iniziale che circt-verilog non tiene
  come memoria, e registro senza valore iniziale in una interface; più di 65.536 tick attivi (65.535 passa) e periodo
  comune oltre 4.194.304 tick base li ferma `abbassa.py`, prima del compilatore.

## 2. Prove contro Verilator (MISURATO)

| Prova | File | Corse | Esito |
|---|---|---|---|
| Testo v2, lettore stretto, calendario | `fnxir2/risultato_test_fnx2.txt` | 24 testi + 3 modelli sbagliati + 3 calendari | 0 falliti |
| Convertitore v2, fermate | `fnxir2/risultato_test_converti2.txt` | 68 casi | 68 come atteso |
| Guasti messi apposta (fronte perso, E=R, `Rp` sbagliato in 3 modi, fase sbagliata, abilitazione spostata, registro con valore iniziale e reset attivo basso) | `fnxir2/risultato_test_guasti.txt` | 17 guasti + 19 corse giuste | 36 come atteso (guasti visti, corse giuste 0 differenze) |
| Forme accettate da `test_converti2` (anche `negedge` clock e reset, `k++` su 2 bit, il caso a 65.535 tick attivi e il registro con reset asincrono che tiene se stesso, con valore iniziale, il registro senza valore iniziale che vale 0 o tiene se stesso, l'enum con reset al valore 0 e, dal giro 10, i registri senza valore iniziale a cui il convertitore dà 0, la memoria di un elemento e una memoria vera, una memoria piccola in un sotto-modulo con due parametri e, dal giro 11, i registri con un commento con `;` nella dichiarazione e quello in discesa dopo un registro azzerato sulla stessa riga e, dal giro 12, la variabile scritta con `always_ff` in una variante e con `always` nell'altra e, dal giro 13, il registro con un commento `/* */` prima del nome scritto solo con 0, accettato dalla sonda; i due registri con un commento `/* */` prima del nome accettati al giro 12 dal giro 13 si fermano e, dal giro 14, il registro dichiarato nei due rami di un `ifdef VERILATOR` scritto con dati, accettato dalla sonda); dal piano C (giro 14) gli 8 casi accettati grazie allo 0 si fermano e qui restano 17 forme, più le 2 memorie in sotto-moduli a tre parametri accettate dopo la correzione di `memorie_tolte` (19), con e senza `--public-flat-rw` | `fnxir2/risultato_test_forme.txt` | 608 × 400 tick attivi | 0 fermate; guasto E=R visto nei due |
| Cella di rocket-chip (`cg2.fir`) | `fnxir2/risultato_test_cella.txt` | 9 | 9 come atteso; con una porta AND Verilator dà differenze e il convertitore si ferma |
| `tre.v` (3 clock: 1:1:1, 1:2:3, 2:3:5 con fasi) e `async_fifo` (1:1, 1:1 sfasati, 1:2, 2:1, 2:3, 1:5) | `fnxir2/risultato_test_t6.txt` | 108 × 1000 tick attivi | 0 fermate; 322-952 stati diversi per corsa |
| 2×PicoRV32, clka=2, clkb=6@1, maschera P1 | `fnxir2/risultato_due_pico.txt` | 3 semi × 2 modi × 1000 tick attivi | 0 differenze, 284 registri e 2 memorie confrontati (come fino al giro 9; 300 al giro 10, 296 dal giro 11 al giro 14 con gli 0) |

2×PicoRV32: senza maschera il confronto stretto si ferma al seme 1 su `A/alu_out_0_q`, un bit che in Verilator dipende
da X (`'bx` nel sorgente); per questo si usa il piano B P1 scritto in D9: la maschera libera ~2,5 milioni di
bit-tick su 298 nomi (registri e memorie senza reset asincrono e non in discesa; ~2,5 milioni su 286 nomi fino al giro 9, su 302 al giro 10). Limite: sui nomi mascherati un
errore che si vede solo nei bit dipendenti da X non si vede. Comando: `python3 -I fnxir2/prova2.py
fnxir2/chip/due_pico.v $FNX_STRUMENTI/src-picorv32/picorv32.v --top due_pico --clock clka=2 --clock clkb=6@1
--reset a_resetn --reset b_resetn --tick 1000 --maschera-p1` (porte di reset come nel file del chip).

## 3. Costo delle abilitazioni (T7, MISURATO, `fnxir2/risultato_misura_t7.txt`)

Istruzioni FNX-W del `.fnx` abbassato contro lo stesso senza abilitazioni (compilatore della fase 2, `legalizza.py`):

| Chip | Rapporto | Tick attivi L | In più (forma `eq`) |
|---|---|---|---|
| tre (41 istr.) | 1:1:1 / 1:2:3 / 2:3:5 | 2 / 12 / 36 | +13 (32%) / +41 (100%) / +120 (293%) |
| async_fifo (88) | 1:1 / 1:2 / 2:3 / 1:5 | 1 / 3 / 5 / 6 | +0 / +21 (24%) / +26 (30%) / +29 (33%) |
| 2×PicoRV32 (4620, come fino al giro 9; 4654 al giro 10, 4638 dal giro 11 al giro 14 con gli 0) | 1:1 / 1:3 / 2:3 / 2:5 | 1 / 4 / 5 / 7 | +0 / +355 (8%) / +357 (8%) / +361 (8%) |

Lettura: il costo cresce con L (numero di tick attivi nel periodo comune), non con la grandezza del chip; sui chip
piccoli pesa molto, su un chip vero (2×PicoRV32) è ~8% (MISURATO su un solo chip grande: per altri chip STIMATO).
Costo in più non in istruzioni: un ciclo della v0 per ogni tick attivo, anche quando lavora un dominio solo.
La forma "maschera" (bit di una costante) costa uguale (L ≤ 2) o di più in istruzioni in tutti i casi misurati:
resta `eq` (opzione `abbassa(..., abilitazioni="maschera")` tenuta per misura).
Come arrivare a meno (STIMATO, non fatto): con L grande, abilitazioni calcolate da un contatore per clock invece di
un OR di confronti.

## 4. Chip a un clock uguali a prima (T8, MISURATO, `q5/risultato_t8_test_fase1.txt`)

Test della fase 1 prima e dopo la correzione Q5: `test_lettore` 24/24, `test_errori` 77/77, `test_banco` 16/16,
`test_albero_c0` 3/3, `test_misura` 5/5, `test_istanze` passato, `test_memorie` e `test_operazioni` con le stesse
righe finali, `test_divisore` 28×3 uguali. PicoRV32: `.fnx` con sha256 identico prima e dopo (72a19ad2…cbeb) fino
al giro 9. Dal giro 10 (0 scritto dal convertitore nei registri semplici senza valore iniziale) i test della fase 1
passano ancora tutti, e il `.fnx` di PicoRV32 cambia (975ec181…940a): 150 registri invece di 142, gli 8 in più
(`current_pc`, `eoi`, `irq_pending`, `irq_state`, `next_irq_pending`, `pcpi_insn`, `timer`, `trace_data`) valgono
sempre 0 e prima circt-verilog li sostituiva con 0. PicoRV32 contro Verilator con `fase1/prova_pico.py` (firmware
intero): 621.533 cicli con stato e uscite uguali, uscita del firmware "ok". `pcpi_insn`, `trace_data` e
`current_pc` sono sempre X in Verilator, come le uscite `pcpi_insn` e `trace_data` già dichiarate: aggiunti alla
lista dei nomi mai confrontati in modo stretto di `prova_pico.py`, con il motivo. Dal giro 11 (0 non scritto quando
fra il nome e la fine della dichiarazione c'è una direttiva) `eoi` e `pcpi_insn`, porte dichiarate prima di un
`ifdef` nell'intestazione del modulo, tornano alla sonda: circt-verilog li sostituisce con 0, come prima del giro 10,
e il `.fnx` ha 148 registri (sha256 42c73f10…0c44); contro Verilator ancora 621.533 cicli uguali e firmware "ok";
`pcpi_insn` tolto dalla lista dei nomi mai confrontati (resta l'uscita). Dopo le correzioni del giro 12 i test della
fase 1 danno le stesse righe e il `.fnx` di PicoRV32 è identico a quello del giro 11 (42c73f10…0c44, rifatto nella
stessa corsa con i due convertitori), contro Verilator 621.533 cicli uguali e firmware "ok". Col piano C (giro 14,
niente 0 scritti) il `.fnx` è di nuovo identico a quello di prima di N5 (72a19ad2…cbeb, 142 registri) e contro
Verilator 621.533 cicli uguali, firmware "ok" (`q5/risultato_t8_test_fase1.txt`, ultima sezione).

## 5. Correzione Q5 del convertitore v0 (T9, D7, MISURATO)

File cambiato: `lab/rtl-fpga/fase1/fnxir/converti.py` (`_conta_riferimenti`, `bloccanti_letti_da_altri_blocchi`,
`incrementi_di_un_bit`, `scritture_dentro_espressioni`, `stato_senza_iniziale`, `_scritture`, `_contesto`,
`copie_con_zeri`, `_inserisci_iniziali`, `_albero_dei_file`, `memorie_tolte`, `_elementi_per_nome`, `_elementi`,
`registri_diversi_da_zero`, `_valori_costanti`, `_moduli_hw`, `_registri_hw`, `_varianti`,
lettura dell'albero di Verilator dopo V3LinkJump).
Regola nuova (rovesciata): una variabile scritta con `=` in un blocco con fronte (o in una funzione o task chiamata
da lì) si accetta solo se nessun altro la nomina (filo, altro blocco, `always @*`, funzione, collegamento di una
porta di un sotto-modulo, uscita); si ferma anche se una funzione che la nomina è chiamata da fuori. "Scritta con `=`"
vuol dire ogni riferimento in scrittura che non sta a sinistra di un `<=`: anche gli argomenti `output`/`inout` di
una funzione o task, `++`, `+=`. Il collegamento di una porta (`PIN` nell'albero di Verilator) nomina la variabile
del sotto-modulo solo con `modVarp`, e conta. Sono blocchi con fronte anche quelli con il fronte nel corpo (`always
begin @(posedge clk); ... end`, `initial forever @(posedge clk)`). Una scrittura dentro il lato sinistro di un
assegnamento o dentro un argomento di una funzione o task in un blocco con fronte (`mm[k++] <= ...`,
`setv(mm[k++], v)`) si ferma sempre: circt-verilog la traduce diversa da
Verilator anche se k non esce dal blocco (buco che c'era già prima di N5). I buchi (porta di un sotto-modulo, giro 1;
argomento `output` di una funzione, giro 2; fronte nel corpo e `++` nell'indice, giro 3; `++` dentro un argomento
`output`, giro 4) li hanno trovati i revisori del codice. Al giro 5 la revisione gstack ha trovato la causa
vera dei buchi dei giri 3 e 4: circt-verilog 1.165 toglie la scrittura di un `++` o `--` su un valore di 1 bit
(con 2 bit o più, o con `k = k + 1`, è giusto). Ora si fermano (1) ogni `++`/`--` che scrive 1 bit, in qualsiasi
parte del design (riconosciuto dalla posizione del nodo POSTINC/PREINC/POSTDEC/PREDEC nell'albero di Verilator
dopo V3LinkJump, perché nell'albero finale è già `k = k + 1`) e (2) ogni assegnamento usato come espressione
(EXPRSTMT: `a ^ (k += 1)`, `k++` dentro un'espressione), dal giro 6 in qualsiasi parte del design, e (3) dal
giro 6 ogni funzione o task che scrive una variabile non sua (del modulo o gerarchica): `mm[k] <= g(a)` con
`k = k + 1` dentro `g` dava 4.994 differenze su 10.000 cicli. (2) e (3) fermano anche forme giuste (per esempio
`mm[k++] <= ...` con k di 2 bit): scelta prudente di D7. (4) dal giro 7 si ferma una variabile scritta con `<=` e
anche con `=` (o `++`, `+=`, argomento output) nello stesso blocco con fronte: circt-verilog perde il `<=` (`r <=
{r[0], a}; r = r + 1;` dava 7.510 differenze su 10.000 cicli). (5) dal giro 8 si ferma un registro senza valore
iniziale, scritto in un blocco con fronte, che circt-verilog sostituisce con una costante diversa da 0: succede
quando può valere solo una costante o tenere se stesso, e il modello darebbe la costante anche prima della prima
scrittura, dove Verilator dà X (0 nella copia 0). Dal giro 9 (dopo la rilettura del giro 8): valgono le variabili del
modulo (anche in un blocco generate) di tipo intero, enum o packed, scritte con `<=` o con `=`; il registro si cerca
nel suo modulo, in ogni hw.module che ne viene (uno per insieme di parametri), con il nome di circt-verilog
(prefisso `f_0.` del blocco generate), sul testo di circt-opt prima dell'appiattimento, non più nel testo intero
(dove un nome uguale in un altro modulo lo nascondeva); per ogni registro sparito la sonda rifà la conversione con
`initial NOME = type(NOME)'(1);` dopo la dichiarazione e legge le foglie costanti dei `comb.mux` del suo `next` e del
reset: si accetta solo se sono tutte 0; se il registro sparisce anche così (tiene solo se stesso, o è una
temporanea scritta con `=`) si rifà con `'(0)` e si accetta se sparisce anche lì o resta con valori 0. Per un tipo
packed la sonda non risponde (con `initial` su un tipo packed circt-verilog fa un `llhd.sig`, MISURATO): un registro
packed senza valore iniziale che circt-verilog toglie si ferma sempre, anche quando la costante è 0 (fermata di
troppo, sezione 9). Si ferma
anche una memoria (array unpacked) senza valore iniziale scritta in un blocco con fronte solo con costanti
(per gli array la sonda non si può fare: circt-verilog sbaglia il valore iniziale di un array, MISURATO). PicoRV32 ha
11 registri spariti (9 scritti con `<=` e 2 variabili scritte con `=`, `current_pc` e `next_irq_pending`; numero
corretto dopo il giro 9, rifatto dai due revisori), tutti accettati così, e fino al giro 9 il suo `.fnx` non cambiava. Casi: `rc.v` (reset asincrono, due clock) e
`cz.v` (senza reset, `if (x[0]) r2 <= fp(x[0])` cioè 4) con i convertitori di prima differenza al tick attivo 0 nei
modi v2 e v0, semi 1 e 2 (`cz.v` la sbaglia anche la versione intermedia 3abcbe62, che fermava solo con reset
asincrono); `rci.v` (con un valore iniziale) accettato con 0 differenze (`risultato_giro8.txt`, programma
`misura_giro8.sh`). I 10 controesempi della rilettura del giro 8 (`x_p2.v`, `x_n3.v` registro con lo stesso nome in
un sotto-modulo; `x_p9.v`, `x_g1.v` sotto-modulo usato due volte con parametri diversi; `x_p1.v` un altro registro
`r2_1`; `x_p5.v` registro `q` nel modulo `q`; `x_p7.v`, `x_p7b.v` array e struct packed; `x_bl.v` variabile di stato
scritta con `=`; `x_ua.v` memoria scritta con costanti) col convertitore di prima (32209875) danno differenze al tick
attivo 0 (9 in tutte e 4 le corse, `x_bl.v` al seme 1), ora si fermano tutti; `x_p4z.v` (porta con reset a 0 che
tiene se stessa) e `x_p6b.v` (enum con reset al valore 0) sono accettati con 0 differenze (prima `x_p6b.v` si
fermava senza motivo) (`risultato_giro9.txt`, programma `misura_giro9.sh`). Dal giro 10 al giro 14 (decisione di Mirco del
20/12, dopo il giro 9 non pulito; tolto col piano C del giro 14, vedi in fondo a questa sezione e §8) il metodo cambia: invece di cercare le forme in cui circt-verilog toglie un
registro, il convertitore scrive 0 (come la copia 0 di Verilator) in ogni variabile del modulo di tipo intero o enum
senza valore iniziale scritta solo in blocchi con fronte (`stato_senza_iniziale`, `_scritture`: ogni scrittura,
anche come argomento `output` di una funzione o task). Lo scrive in copie dei file del design con le stesse righe e lo
stesso nome (`copie_con_zeri`, `_inserisci_iniziali`; la dichiarazione si trova nell'albero di Verilator letto dai
file veri, `_albero_dei_file`): `initial NOME = 0;` dopo la dichiarazione, o ` = 0` nella dichiarazione per una
variabile scritta da `always_ff`. Con un valore iniziale circt-verilog tiene il registro, o lo sostituisce con il
valore iniziale, che è 0 (MISURATO: `y_a4.v`). Restano alla sonda del giro 9 solo i tipi packed, le porte e gli enum
scritti da `always_ff`, le variabili scritte anche fuori da un blocco con fronte e le dichiarazioni non trovate. Per le
memorie senza valore iniziale (a cui il valore iniziale non si può dare: circt-verilog lo perde, MISURATO) si
controlla che circt-verilog le tenga, in ogni hw.module che viene dal loro modulo: come `seq.firmem` (si contano: il
nome si perde), come registro-array con il loro nome, o con un registro per elemento messo da circt-verilog sul nome
della memoria nel sorgente (`memorie_tolte`, `_elementi_per_nome`, `_elementi`); altrimenti si fermano, qualunque sia
la forma. Si ferma anche ogni variabile di una interface senza valore iniziale scritta in un blocco con fronte. I 9
controesempi del giro 9 (`y_*`, programma `misura_giro10.sh`, `risultato_giro10.txt`): col convertitore del giro 9
(01063dc8) tutti e 9 diversi da Verilator al tick attivo 0 in tutte e 4 le corse; oggi `y_a4.v` e `y_b4.v`
(variabile scritta da una funzione con argomento `output`) accettati con 0 differenze, le 5 memorie (`y_b2.v`,
`y_c8.v` elementi costanti e con dati, `y_aif.sv` tenuta scritta a mano, `y_ag2.v` sotto-modulo con due parametri,
`y_aw.sv` scrittura di tutta la memoria) e le 2 interface (`y_if2.sv`, `y_ifin.sv`) fermate. Dei controesempi dei
giri 8 e 9 sui registri (`risultato_giro8.txt`, `risultato_giro9.txt`, `risultato_q5_giro3.txt`, ultime sezioni)
ora `rc.v`, `cz.v`, `k3.v` e `x_p2`, `x_n3`, `x_p9`, `x_g1`, `x_p1`, `x_p5`, `x_bl` sono accettati con 0 differenze,
`x_p7`, `x_p7b` (packed) e `x_ua` (memoria) fermati. Dopo il giro 10 (correzioni del giro 11): la fine della
dichiarazione si cerca saltando commenti e stringhe (`_fine_istruzione`), e con una direttiva o una macro in mezzo
lo 0 non si scrive (resta la sonda); le posizioni del MLIR fatto dalle copie si riportano ai file veri
(`posizioni_vere`, `_colonna_vera`: nome del file, e colonna dopo uno 0 scritto sulla stessa riga), così D2/D6 e i
nomi leggono la variabile giusta e i messaggi citano il file dell'utente. I 12 controesempi dei revisori del giro 10
(`z_*`, programma `misura_giro11.sh`, `risultato_giro11.txt`): col convertitore del giro 10 (67a7938c) `z_t1`,
`z_t5`, `z_t6`, `z_c1`, `z_c6` (commento con `;`), `z_t7` (`ifdef`, seme 1) e `z_t14` (D6 aggirato dalle colonne)
diversi da Verilator al tick attivo 0, `z_t8`, `z_t9`, `z_n1` fermati per sbaglio (D2) e `z_t17` con il file
temporaneo nel messaggio; oggi i 5 con commento e i 3 in discesa accettati con 0 differenze, `z_t7` fermato dalla
sonda, `z_t14` fermato per D6 come `z_t14b`, `z_t17` fermato con il nome del file dell'utente. Dopo il giro 11
(correzioni del giro 12): nome e fine della dichiarazione cercati in una copia senza commenti, stringhe e
identificatori con escape (`testo_pulito`, `colonna_del_nome`), ripiego senza copie se circt-verilog le rifiuta, e
D2/D6 con la colonna corretta allo stesso modo (`forme_negedge.py`). I 13 controesempi dei revisori del giro 11
(`w_*`, programma `misura_giro12.sh`, `risultato_giro12.txt`): col convertitore del giro 11 (45a03b22) i 6 con un
commento `/* */` prima del nome (`w_e1`, `w_e2`, `w_e3`, `w_e5`, `w_c1`, `w_c2`) e `w_a3d_esc` (identificatore con
escape, solo uscite) diversi da Verilator al tick attivo 0 (0x4 contro 0x0), `w_d4_d6` (D6 aggirato da un commento)
diverso (0x0 contro 0x5), i 4 con copie non valide (`w_b3`, `w_a6b` `timeunit`, `w_a7` `$bits(struct)`,
`w_c2_varianti_ff`) fermati per sbaglio da un errore di circt-verilog; oggi gli 11 accettati con 0 differenze in tutte
e 4 le corse (semi 1 e 2, modi v2 e v0) e `w_d4_d6`, `w_d4b_d6` fermati per D6 come devono. Dopo il giro 12
(ripiego del giro 11, decisione di Mirco del 21/12): se la colonna di Verilator non si può usare lo 0 non si scrive e
decide la sonda; i 6 `w_*` con un commento prima del nome ora si fermano (circt-verilog li sostituisce con 4), gli
altri 7 come sopra (ultima sezione di `risultato_giro12.txt`). I 13 controesempi dei revisori del giro 12 (`v_*`,
programma `misura_giro13.sh`, `risultato_giro13.txt`; nome con escape `\u ` uguale a `u`, o dato da una macro, con
un'altra `u` sulla riga in un attributo, in un altro modulo o in un blocco generate): col convertitore del giro 12
(1d63612f) 9 diversi da Verilator al tick attivo 0 (0x4 contro 0x0; `v_a4` e `v_r4` sulle sole uscite), `v_a1`
fermato dal banco (H5) e 3 fermati dal convertitore; oggi tutti e 13 fermati dal convertitore.
I 5 controesempi dei revisori del giro 13 (`u_*`, programma `misura_giro14.sh`, `risultato_giro14.txt`;
`ifdef VERILATOR` con la dichiarazione nei due rami `u_a2`, `u_a3`; `` `line `` `u_a4`, `u_r1`; macro su due righe
`u_r2`, sulle sole uscite; nei file con `` `line `` il percorso del file è scritto `@SELF@` e lo mette il programma):
col convertitore del giro 13 (87351feb) tutti e 5 diversi da Verilator al tick attivo 0 (0x4 contro 0x0); oggi tutti
e 5 fermati dal convertitore (lo 0 non arriva al registro, la sonda lo ferma).
I 7 controesempi dei revisori del giro 14 (`c14_*`, programma `misura_giro14c.sh`, `risultato_giro14c.txt`): con
l'albero di d5f512aa (giro 14) 6 diversi da Verilator (i 4 `c14_x*` con `bit`/`int` e `` `line `` o macro su due
righe, `c14_d6a` e `c14_d6c` con D6 aggirato da due `` `line ``) e `c14_d6b` fermato; col piano C i 4 `c14_x*`
uguali a Verilator (nessuno 0 scritto: il registro a 2 stati parte da 0 in tutti e due) e i 3 `c14_d6*` fermati da D6.
Piano C sui controesempi dei giri 8-14 (`misura_giro8.sh` … `misura_giro14.sh`, rifatti il 22/12): 67 file, 9
uguali, 58 fermati, 0 diversi; 18 file accettati giusti con gli 0 (giri 8-12) ora si fermano (la sonda: costante
diversa da 0). Uscite in fondo a ogni `risultato_giroN.txt` (sezione "convertitore del piano C").
- Controesempi (`prova-divisore/controesempi/`): prima della correzione 10 su 10 accettati con ~5.000 differenze
  (`risultato_q5.txt`); `po2.v` accettato dalla versione del giro 1 e `fo.v` da quella del giro 2, tutti e due con
  5.061/5.092/5.006 differenze (`risultato_po2_d7_giro1.txt`, `risultato_fo_giro2.txt`); i 4 del giro 3 (`kk.v`,
  `kl.v`, `qa.v`, `qe.v`, programma `misura_q5_giro3.sh`) accettati dalla versione del giro 2 con 2.483, 6.320,
  5.061 e 5.061 differenze al seme 7 (`risultato_q5_giro3_prima.txt`); i 2 del giro 4 (`fa.v`, `fi.v`) accettati
  dalla versione del giro 3 con 6.258 e 7.573 differenze al seme 7 (`risultato_q5_giro4_prima.txt`); i 3 del giro 5
  (`g3.v`, `f10.v`, `g8.v`) accettati dalla versione del giro 4 con 5.000/5.000/5.000, 4.938/4.907/4.993 e
  4.961/5.046/4.956 differenze (`risultato_q5_giro5_prima.txt`); i 4 del giro 6 (`f1.v`, `e2.v`, `ee1.v`,
  `ee2.v`) accettati dalla versione del giro 5 con 4.994, 4.947, 10.000 e 10.000 differenze al seme 7
  (`risultato_q5_giro6_prima.txt`); i 2 del giro 7 (`mx.v`, `me.v`) accettati dalla versione del giro 6 con
  7.510/7.512/7.496 e 7.477/7.575/7.603 differenze (`risultato_q5_giro7_prima.txt`); `k3.v` (giro 8) accettato
  dalla versione del giro 7 con 0 differenze in `prova_q.py`, che non mostra il valore prima del primo reset
  (`risultato_q5_giro8_prima.txt`; la differenza si vede con `rc.v`, sopra); fino al giro 9 42 su 42 fermati con "(Q5)"
  (`risultato_q5_dopo_D7.txt`, `risultato_q5_giro3.txt`, `risultato_giro8.txt` con `rc.v` e `cz.v`,
  `risultato_giro9.txt` con i 10 della rilettura del giro 8); dal giro 10 i registri senza valore iniziale (`k3.v`,
  `rc.v`, `cz.v` e 7 della rilettura) sono accettati con 0 differenze, gli altri restano fermati.
- 300 casi casuali (`q5/casi_q5.py`, seme 1; in 4 casi su 10 c'è un sotto-modulo con una porta di uscita
  registrata, in 3 su 10 una `function void` con un argomento `output`, in 2 su 10 un blocco con il fronte nel corpo,
  in 2 su 10 un `mm[kq++] <= ...` o un `setv(mm[kq++], ...)`, in 15 su 100 un `kc++`/`kc--` su 1 bit, in 15 su 100
  un `mr[kr] <= ... ^ (kr += 1'b1)`, in 15 su 100 un `wc = tc + (tc += 2'd1)` in un `always @*`, in 15 su 100 una
  funzione che scrive `kg` del modulo chiamata in `mg[kg] <= gk(...)`, in 15 su 100 `kd <= ...; kd = kd + 1`;
  Verilator con `--timing`), stessi casi per tutti i convertitori (tutte le righe rifatte con il generatore del giro 7):

| Convertitore | Accettati DIVERSI da Verilator | Accettati uguali | Fermati (Q5) | File |
|---|---|---|---|---|
| prima di D7 (88e5282e) | 58 | 105 | 137 | `risultato_casi_q5_vecchio.txt` |
| D7, giro 1 (2f2a04f4) | 35 | 55 | 210 | `risultato_casi_q5_d7_giro1.txt` |
| D7, giro 2 (b2494300) | 22 | 47 | 231 | `risultato_casi_q5_giro2.txt` |
| D7, giro 3 (02f40286) | 18 | 35 | 247 | `risultato_casi_q5_giro3.txt` |
| D7, giro 4 (8f1a7ef1) | 8 | 24 | 268 | `risultato_casi_q5_giro4.txt` |
| D7, giro 5 (22aaa04f) | 8 | 24 | 268 | `risultato_casi_q5_giro5.txt` |
| D7, giro 6 (bcda455f) | 5 | 21 | 274 | `risultato_casi_q5_giro6.txt` |
| D7, giro 7 (9c59ec4f) | 3 | 20 | 277 | `risultato_casi_q5_giro7.txt` |
| oggi | 0 | 19 | 281 | `risultato_casi_q5.txt` |

- Ogni versione di prima sbaglia almeno 3 casi (giro 7: 3, giro 6: 5). Il generatore non ha registri senza valore
  iniziale con reset asincrono: rifatto con il convertitore del giro 8, stesso risultato della riga "oggi". La forma `always @*` ora scrive
  `uw <= wc[0]` (al giro 6 scriveva `wc[0] ^ wc[1]`, che non poteva mostrare il buco: revisione gstack giro 7).
  I casi casuali non separano la versione del giro 4 da quella del giro 5 (in quei casi `mm` o `kq` sono nominati anche fuori dal
  blocco, e la regola di prima li ferma già): il buco del giro 4 si vede solo con `fa.v` e `fi.v`.
- Costo: il convertitore di prima traduceva giusti 105 casi su 300, quello nuovo ne accetta 19 (tutti giusti): più
  stretto, scelta di D7 (meglio fermarsi che sbagliare in silenzio). I casi sono fatti apposta per stare vicino a
  Q5, quindi questa quota non dice quanti chip veri si fermano (PicoRV32 e i chip di N5 passano). Il messaggio di
  errore porta in coda i consigli generici già presenti nella v0 (Q2g, H6-bis), che qui non servono: non cambiato
  perché è codice comune della fase 1.
- Chip a un clock dopo l'ultima correzione: test della fase 1 uguali; PicoRV32 con lo stesso sha256 fino al giro 9
  e di nuovo col piano C, dal giro 10 al giro 14 con registri in più che valgono sempre 0, e uguale a Verilator
  (`q5/risultato_t8_test_fase1.txt`, ultime sezioni; sezione 4). I 300 casi casuali con il convertitore del giro 11:
  stesso risultato della riga "oggi".

## 6. Guscio con più clock (T10, D10, MISURATO, `guscio/risultato_misura_t10.txt`)

Chip `due.v` (clka=2, clkb=6@1; due reset, uno attivo basso), 3 semi per forma, 3000 tick base per corsa. Banco SV:
Verilator `--binary --timing`, guscio di prova (`guscio/guscio.py`: modulo SV che campiona clock, reset e ingressi
nel suo `always` e scrive un registro, poi `tick_da_fronti()` ricava i tick attivi e Interprete2 li rigioca).

| Forma del banco | Banco | Esito | Regola |
|---|---|---|---|
| (a) ingressi e reset cambiati con `=` in un istante senza fronti | SV | 0 differenze | provata |
| (b) ingressi cambiati con `<=` sul fronte | SV | 0 differenze | provata: valgono dal tick dopo |
| (c) reset cambiati con `<=` sul fronte di clka | SV | 0 differenze | provata |
| (c2) reset cambiati con `<=` sul fronte di clkb | SV | 0 differenze | provata |
| (d) impulso di reset fra due tick attivi | SV | guscio FERMATO; senza fermata il modello sbaglia | fermata |
| (e) fronti dello stesso istante in due passi (`#0`) | SV | 0 differenze | provata |
| (g) clock diviso nel banco con `<=` | SV | guscio FERMATO; senza fermata il modello sbaglia | fermata |
| (g3) come (g) su un chip (`guscio/chip/g1.v`) dove il registro di clka non va su un'uscita | SV | guscio FERMATO; senza fermata il modello sbaglia | fermata |
| (g4) come (g3) con il clock fatto con `=` | SV | 0 differenze | provata |
| (g2) clock diviso nel banco con `=` | SV | 0 differenze | provata |
| (h) ingressi cambiati con `=` sul fronte | SV | guscio FERMATO (corsa) | fermata |
| (k) `--clock` diverso dal banco | SV | guscio FERMATO | fermata |
| (l) reset attivo alto a 1 dal valore iniziale della dichiarazione | SV | guscio FERMATO; senza fermata il modello sbaglia al tick 0 | fermata |
| (l2) reset attivo basso a 1 (tolto) dal valore iniziale | SV | 0 differenze | provata |
| (l3) reset attivo basso tolto (0 -> 1) prima del tick 0 | SV | 0 differenze | provata |
| (m) clock a 1 dal valore iniziale (prima discesa senza salita) | SV | guscio FERMATO | fermata |
| (n1) reset attivo basso a 1 dal valore iniziale, a 0 prima del tick 0 (T/2) | SV | guscio FERMATO; senza fermata il modello sbaglia al tick 0 | fermata |
| (n4) come (n1), a 0 al tempo 0 | SV | guscio FERMATO; senza fermata il modello sbaglia al tick 0 | fermata |
| (o1) chip `rb.v`, fasi ≥ 1: reset attivo basso a 1 dal valore iniziale, a 0 dopo il tempo del tick 0 e prima del primo tick attivo | SV | guscio FERMATO; senza fermata il modello sbaglia | fermata |
| (o2) chip `rb.v`, fasi ≥ 1: reset attivo basso a 1 dal valore iniziale, poi cambiato con `=` fra i fronti | SV | 0 differenze | provata |
| (o3) chip `rb.v`, fasi ≥ 1: impulso 1 -> 0 prima del primo tick attivo | SV | guscio FERMATO; senza fermata il modello sbaglia | fermata |
| (b2) come (b), con un ingresso che vale 8'h55 dalla dichiarazione | SV | 0 differenze | provata |
| (h2) ingresso a 8'h55 dalla dichiarazione, poi a 0 con `=` sul primo fronte | SV | guscio FERMATO (corsa) | fermata |
| (p1) reset attivo alto a 1 dal valore iniziale, tolto prima del tick 0 (T/2), poi come (a) | SV | 0 differenze | provata |
| (i) monitor del banco che legge le uscite dopo `#0` | SV | 0 differenze; il monitor legge le uscite di prima del fronte (1500/1500) | provata, con il limite scritto |
| (a) ingressi in un `eval` prima dei fronti (D9) | C++ | 0 differenze | provata |
| (f) ingressi (non reset) nello stesso `eval` dei fronti | C++ | 0 differenze | provata |
| (e) fronti dello stesso tick in `eval` diversi | C++ | differenze | non supportata (nessun guscio la vede) |
| (c) reset nello stesso `eval` dei fronti | C++ | differenze | non supportata (idem) |
| (d) impulso di reset a un tick non attivo | C++ | differenze | non supportata (idem) |

Totale: 25 forme SV (13 provate, 12 fermate dal guscio) e 5 forme C++ (2 provate, 3 non supportate). Le 3 forme C++
con differenze non passano dal guscio SV: un banco C++ che guida il chip direttamente non ha un guscio che le veda,
quindi vanno nel contratto come limite. Le forme (l), (l2), (l3), (m) sono state aggiunte al giro 1 dei revisori
del codice (il guscio non si fermava con un reset attivo alto a 1 dall'inizio), (n1), (n4), (g3), (g4) al giro 2
(il guscio non si fermava con un reset attivo basso che scende prima del tick 0, né con un clock fatto con `<=` se
le uscite non cambiavano), (o1)-(o3) al giro 3 (reset che scende dopo il tempo del tick 0 ma prima del primo tick
attivo, con le fasi ≥ 1: ora il guscio ricava il valore iniziale dalla prima riga R e conta un valore iniziale 1
come un cambio), (b2), (h2), (p1) al giro 4 (valore iniziale degli ingressi preso come 0; reset attivo alto a 1
dall'inizio che torna a 0 in tempo fermato senza motivo). Per (g) il guscio ora scrive in ogni riga un suo contatore che cresce con `<=` a ogni
fronte: due fronti dello stesso istante con contatori diversi vuol dire che uno è arrivato dopo le `<=`. Regole nel
contratto v2 §5.

## 7. Stime contro tempo usato

Stima del progetto: 10,75-14 giorni (STIMATO). Il codice T1-T10 è stato scritto in questo thread il 18/12; i
giorni-persona della stima non si confrontano con il tempo di Claude.

## 8. Revisioni del codice

- Giro 1: gstack `review` completo con `--all-specialists`, eseguito a mano da un'altra istanza di Claude
  (`gstack/25-review-codice.md`): **non pulito**, 2 alti (Q5: porta di uscita di un sotto-modulo accettata e
  sbagliata; guscio: reset attivo alto a 1 dall'inizio non fermato), 3 bassi (guasto di D9 sul registro con valore
  iniziale mancante; fermate scritte come misurate senza un test; conteggi sbagliati). Revisore esterno
  (`gstack/26-revisore-esterno-codice.md`): **non pulito**, 1 alto (lo stesso buco di Q5), 4 bassi (messaggio
  "porta non usata" sbagliato con un `llhd.process`; memoria scritta da due clock fermata con un messaggio che non
  spiega; conteggi; Interprete2 senza un suo `Rp`, scostamento da D8 non scritto). Il revisore esterno ha provato
  9 chip Verilog e 2 FIRRTL suoi nei casi supportati: 0 differenze.
  Correzioni: collegamenti `PIN` contati in Q5 con `po2.v` e casi con sotto-moduli; fermate del guscio "reset a 1 /
  clock a 1 prima del tick 0" con 4 forme nuove misurate; guasto sul registro `e` di `tre.v`; casi nuovi nel test
  del convertitore (`clock_mux`, limite 65.536, memoria a due clock, `llhd.process`) con messaggi chiari; conteggi;
  scostamento da D8 scritto nel progetto.
- Giro 2: gstack `review` completo (`gstack/27-review-codice-giro2.md`): **non pulito**, 1 alto (guscio: reset
  attivo basso a 1 dalla dichiarazione che scende prima del tick 0 non fermato), 2 bassi (messaggio "clock diversi"
  anche con un clock solo; conteggi). Rilievi del giro 1 controllati: corretti, tranne il guscio corretto in parte.
  Revisore esterno nuovo (`gstack/28-revisore-esterno-codice-giro2.md`): **non pulito**, 3 alti (Q5: scrittura
  attraverso un argomento `output` di una funzione accettata e sbagliata; guscio: clock fatto con `<=` non fermato
  se le uscite non cambiano; lo stesso reset attivo basso), 1 basso (messaggio "clock usato in logica" con una
  variabile temporanea). Il revisore esterno ha provato 26 corse su 3 chip suoi nei casi supportati: 0 differenze.
  Correzioni: ogni scrittura che non è un `<=` conta in Q5 (`fo.v`, casi con funzioni); contatore del guscio per le
  forme (g); riga di reset prima del tick 0 sempre un cambio; messaggi; 4 forme nuove misurate; conteggi.
- Giro 3: gstack `review` completo (`gstack/29-review-codice-giro3.md`): **non pulito**, 2 alti (Q5: `mm[k++] <= ...`
  accettato e sbagliato, regressione del giro 2 con k letta fuori; lo stesso con k solo nel blocco, che c'era già
  prima di N5), 1 basso (messaggio del guscio che parla di `=` con ingressi e clock fatti con `<=`). Rilievi del
  giro 2: tutti corretti; il contatore del guscio non dà fermate false. Revisore esterno nuovo
  (`gstack/30-revisore-esterno-codice-giro3.md`): **non pulito**, 3 alti (guscio: reset attivo basso a 1 dalla
  dichiarazione che scende prima del primo tick attivo con le fasi ≥ 1; Q5: `++` nell'indice; Q5: fronte nel corpo
  del blocco), 1 basso (registro scritto da due clock fermato con "nome ripetuto"). Il revisore esterno ha provato 2
  chip suoi nei casi supportati (0 differenze) e 21 forme non supportate (tutte fermate).
  Correzioni: bersaglio di un assegnamento calcolato a parte e ogni altra scrittura nel lato sinistro fermata; blocchi
  con il fronte nel corpo contati; valore iniziale dei reset dal primo cambio; messaggi; 4 controesempi Q5 e 3 forme
  del guscio nuove misurate.
- Giro 4: gstack `review` completo (`gstack/31-review-codice-giro4.md`): **non pulito**, 1 alto (Q5: `setv(mm[k++], v)`,
  `++` dentro un argomento `output` di una funzione, accettato e sbagliato; c'era già prima di N5), 2 bassi (guscio:
  reset attivo alto a 1 dalla dichiarazione che torna a 0 prima del tick 0 fermato anche se il modello è giusto;
  controllo del registro ripetuto con tempo che cresce col quadrato). Rilievi del giro 3: tutti corretti.
  Revisore esterno nuovo (`gstack/32-revisore-esterno-codice-giro4.md`): **pulito** (0 critici, 0 alti), 1 medio
  (guscio: valore iniziale di un ingresso non reset preso come 0), 1 basso (messaggio per un registro scritto da due
  blocchi, uno in discesa). Il revisore esterno ha provato 3 chip suoi nei casi supportati: 0 differenze.
  Correzioni: ogni scrittura dentro un argomento di una funzione o task in un blocco con fronte si ferma (`fa.v`,
  `fi.v`, generatore dei casi casuali); righe `V` del guscio; regola del reset attivo alto a 1 dall'inizio; insiemi nel
  controllo dei registri; messaggi; 3 forme del guscio nuove misurate.
- Giro 5 (ultimo concesso da CLAUDE.md): gstack `review` completo (`gstack/33-review-codice-giro5.md`): **non
  pulito**, 2 alti, tutti e due già presenti prima di N5 (stesso esito con `converti.py` di db4cba6b): (1) `++`/`--`
  su un valore di 1 bit in un blocco con fronte sparisce in circt-verilog 1.165 (`g3.v`: accettato, 5.000/5.000/5.000
  differenze, rifatto anche da chi scrive; con k di 2 bit o con `k = k + 1` 0 differenze); secondo il revisore è la
  causa vera dei buchi dei giri 3 e 4, che le regole di quei giri fermano solo in due posti; (2) scrittura nel lato
  destro con la stessa variabile nell'indice a sinistra (`g8.v` 4.961/5.046/4.956, `f10.v` 4.938/4.907/4.993).
  Rilievi del giro 4: tutti e 5 corretti. Revisore esterno nuovo (`gstack/34-revisore-esterno-codice-giro5.md`):
  **pulito**, 0 critici, 0 alti, 2 bassi (registro senza valore iniziale con reset, costante dopo il reset, tolto da
  circt-verilog: differenza solo prima del primo reset e dipendente da X, c'era già nella v0; i limiti di 65.536 tick
  attivi e del periodo comune li ferma `abbassa.py`, non `converti2`, e il limite del periodo comune non ha un caso
  di test). 13 misure rifatte dal revisore esterno, tutte uguali ai file. Dopo 5 giri il lavoro si è fermato;
  Mirco (19/12, scheda: "Sì, correggo e sesto giro") ha chiesto le correzioni e un sesto giro.
  Correzioni: ogni `++`/`--` che scrive 1 bit si ferma (albero di Verilator dopo V3LinkJump); ogni assegnamento
  usato come espressione in un blocco con fronte si ferma; 3 controesempi (`g3.v`, `f10.v`, `g8.v`) e 2 forme del
  generatore nuovi; 4 casi nuovi in `test_converti2` (anche il limite del periodo comune); frasi sui limiti di
  `abbassa.py` e limite del registro tolto da circt-verilog scritti nel contratto.
- Giro 6 (dopo il sì di Mirco del 19/12): gstack `review` completo (`gstack/35-review-codice-giro6.md`): **non
  pulito**, 2 alti, tutti e due già presenti prima di N5 (stesso esito con `converti.py` di db4cba6b): (1) funzione
  che scrive una variabile del modulo chiamata nella stessa istruzione che la legge (`f1.v` 4.994/4.967/4.951, anche
  in `always @*` 10.000 su 10.000); (2) il controllo degli assegnamenti usati come espressione gira solo nei blocchi
  con fronte (`always @*`, `always_comb`, funzioni usate da un `wire`: da 4.888 a 10.000 differenze). Rilievi del
  giro 5: tutti corretti (6 forme in più di `++` su 1 bit tutte fermate). Revisore esterno nuovo
  (`gstack/36-revisore-esterno-codice-giro6.md`): **non pulito**, 1 alto (lo stesso del punto 2: `always @* w = t +
  (t += 1)` 10.000/10.000/10.000; a due clock differenza al tick attivo 1). 13 misure rifatte, tutte uguali ai file;
  22 chip a più clock e 2 FIRRTL suoi, 8 forme del guscio nuove: nessuna differenza senza fermata. Dopo il giro 6
  il lavoro si è fermato; Mirco (19/12, scheda: "Sì, correggo e settimo giro") ha chiesto le correzioni e un
  settimo giro. Correzioni: assegnamenti usati come espressione fermati in tutto il design; funzioni e task che
  scrivono una variabile non loro fermati; 4 controesempi, 2 forme del generatore e 2 casi di `test_converti2` nuovi.
- Giro 7 (dopo il sì di Mirco del 19/12): gstack `review` completo (`gstack/37-review-codice-giro7.md`): **pulito**
  (0 critici, 0 alti, 0 medi), 1 basso (la forma `always @*` del generatore non vede il buco: con il convertitore del
  giro 6 `uw <= wc[0] ^ wc[1]` 0 differenze, `uw <= wc[0]` 10.000). Rilievi del giro 6: tutti e 3 corretti, più 9
  forme sue fermate. Revisore esterno nuovo (`gstack/38-revisore-esterno-codice-giro7.md`): **non pulito**, 1 alto
  già presente prima di N5 (stesso esito con db4cba6b): `<=` e poi `=` sulla stessa variabile nello stesso blocco con
  fronte, accettato e sbagliato (`mx.v` 7.510/7.512/7.496, `me.v` 7.477/7.575/7.603; a due clock `d2.v` sbaglia al
  tick attivo 1 nei modi v2 e v0). Tutte le misure rifatte dai due revisori sono uguali ai file. Dopo il giro 7 il
  lavoro si è fermato; Mirco (19/12: "Sì, ma prima del giro 8 aggiungi una prova a caso ... Il giro 8 si chiude solo
  con 0 differenze silenziose") ha chiesto la correzione, la prova a caso (sezione 9) e un ottavo giro. Correzioni:
  `<=` e `=` sulla stessa variabile fermati; 2 controesempi, 1 caso di `test_converti2` e 1 forma del generatore
  nuovi; la forma `always @*` del generatore ora scrive `uw <= wc[0]` (il basso).
- Giro 8 (dopo il sì di Mirco del 19/12, con la prova a caso della sezione 9): gstack `review` completo
  (`gstack/39-review-codice-giro8.md`): **pulito** (0 critici, 0 alti, 0 medi), 1 basso (il conteggio "43 su 43
  fermati" della prova a caso non veniva da un programma salvato: ora `fuzz/confronta.py` incrocia due corse, e gli
  esiti delle corse sono salvati in `fuzz/`). Rilievo del giro 7: corretto. Il revisore ha fatto anche una prova a caso
  sua, con un'altra grammatica (memorie, `case`, `?:`, più `<=` sullo stesso registro, registri senza valore
  iniziale): 134 casi, 111 accettati e uguali, 22 fermati, 1 accettato e DIVERSO, il registro senza valore iniziale
  con reset asincrono che tiene se stesso (`rc.v`), allora un limite scritto nel contratto e non un rilievo; ha
  proposto di scriverlo come limite o di fermarlo. Revisore esterno nuovo
  (`gstack/40-revisore-esterno-codice-giro8.md`): **pulito**, 0 rilievi; misure rifatte uguali ai file, prova a caso
  sua con un seme nuovo (977, 400 casi): 0 DIVERSI. Dopo il giro 8: per la condizione di Mirco ("Il giro 8 si chiude
  solo con 0 differenze silenziose") il registro senza valore iniziale tolto da circt-verilog ora si ferma (regola (5)
  della sezione 5, deciso da Claude, da rivedere: la scelta più prudente fra le due proposte), con 3 controesempi
  (`k3.v`, `rc.v`, `rci.v`), 2 casi di `test_converti2` e un ingrediente nuovo della prova a caso (registri senza
  valore iniziale che tengono se stessi); le corse della sezione 9 sono rifatte con questa grammatica. Con questa
  versione (commit 3abcbe62) il seme 1 ha dato 0 differenze, il seme 2 una: lo stesso registro senza reset (`cz.v`).
  Allora lo stop vale per ogni registro senza valore iniziale che circt-verilog sostituisce con una costante diversa
  da 0 (con la sonda descritta in sezione 5), con 1 controesempio e 2 casi di `test_converti2` in più, e le corse
  della sezione 9 sono rifatte da capo con questa versione.
- Rilettura delle correzioni dopo il giro 8 (19/12 sera): gstack `review` completo
  (`gstack/41-review-codice-giro8-rilettura.md`): **non pulito**, 0 critici, 2 alti, 1 medio; revisore esterno nuovo
  (`gstack/42-revisore-esterno-codice-giro8-rilettura.md`): **non pulito**, 0 critici, 2 alti, 2 bassi. Gli alti sono
  gli stessi per i due (rifatti anche da chi scrive, `p2.v` e `p7b.v`: differenza al tick attivo 0): (1) il nome del
  registro sparito si cerca in tutto il testo MLIR, quindi un registro con lo stesso nome in un altro modulo o in
  un'altra istanza, o un nome `NOME_1`, o il nome del modulo, nasconde il registro tolto (`p2.v` 0xd contro 0x0);
  (2) restano fuori i tipi packed (`struct packed`, `logic [1:0][3:0]`: 0x5a contro 0x0) e le variabili di stato
  senza valore iniziale scritte solo con `=` (`bl.v`); per i tipi packed il consiglio del messaggio (dare un valore
  iniziale) è vietato da Q2d. Medio: una memoria scritta solo con costanti sparisce anche lei (`ua.v`, 0x5 contro
  0x0), contro la frase del limite. Bassi: un enum che vale 0 si ferma senza motivo (la sonda `initial s = '0;` non
  vale per un enum); la frase sul seme 1 della versione intermedia non ha un file (rifatta dal revisore: vera). Tutti
  già presenti prima (il convertitore di e015fe7a accetta le stesse forme); la prova a caso non li può vedere perché
  genera un modulo solo, con tipi semplici. Misure rifatte dai due: tutte uguali ai file; prova a caso con semi nuovi
  (4141 e 4242, 300 casi ciascuno): 0 differenze. Lavoro fermato: decide Mirco se correggere e fare un altro giro.
- Correzioni della rilettura (Mirco 20/12: "Sì, correggo e giro 9"): alto (1) il registro si cerca nel suo modulo,
  e in ogni hw.module che circt-verilog ne ricava per i parametri (`s`, `s_0`, ...), con il nome che gli dà
  circt-verilog (prefisso dei blocchi generate compreso), non nel testo intero; alto (2) il controllo vale per ogni
  registro di tipo semplice, enum, array packed, struct e union, scritto con `<=` o con `=` in un blocco con fronte, e
  il messaggio per i tipi packed consiglia un vettore di bit con valore iniziale; medio: si ferma la memoria senza
  valore iniziale scritta solo con costanti; basso enum: la sonda usa `type(NOME)'(v)` e l'enum che vale 0 passa;
  basso del file: gli esiti delle corse di ogni seme sono salvati in `fuzz/esiti/` (anche quelli del giro 9). 12
  controesempi dei revisori copiati in `prova-divisore/controesempi/x_*.v`: 10 fermati, 2 forme giuste (`x_p4z.v`,
  `x_p6b.v`) accettate con 0 differenze; con il convertitore di 32209875 9 su 12 differiscono da Verilator al tick
  0 e uno (`x_bl.v`) con il seme 1 (`prova-divisore/controesempi/risultato_giro9.txt`). La prova a caso (sezione 9)
  ha ora sotto-moduli con nomi di registro uguali, tipi packed, variabili di stato con `=` e memorie.
- Giro 9 (20/12, dopo il sì di Mirco): gstack `review` completo (`gstack/43-review-codice-giro9.md`): **non pulito**,
  0 critici, 2 alti, 0 medi, 1 basso; revisore esterno nuovo (`gstack/44-revisore-esterno-codice-giro9.md`): **non
  pulito**, 0 critici, 2 alti, 0 medi, 1 basso. Rilievi del giro 8 (rilettura): corretti, e le misure di questo
  file rifatte dai due sono uguali (controesempi, test, tabella della sezione 9, i 39/22/17 casi, la frase sul
  `llhd.sig`); prove a caso con semi nuovi (4343, 4444, 4545; 1000 casi in tutto): 0 differenze. Alti, tutti già
  presenti con il convertitore di 32209875 e rifatti da chi scrive (differenza al tick attivo 0, semi 1, modi v2 e
  v0): (1) registro senza valore iniziale dentro una `interface` (`b.r <= 4'd4` sotto condizione): non è mai
  candidato, 0x4 contro 0x0; (2) variabile di stato scritta da una funzione con un argomento `output`
  (`if (c) setv(t, 4'd4)`): il controllo guarda solo `<=` e `=`, 0x4 contro 0x0; (3) memorie che circt-verilog toglie
  in forme diverse da "tutte le scritture costanti": un elemento costante e un altro con dati (`m[0] <= 5; m[1] <= d`,
  0x5 contro 0x0, contro la frase "una memoria scritta con dati resta `seq.firmem`"), tenuta scritta a mano
  (`else m[0] <= m[0]`), sotto-modulo con due parametri di cui uno a sole costanti, scrittura di tutta la memoria
  (`m <= '{5, 6}`); (4) è lo stesso tipo di (3) visto dai due revisori. Basso (tutti e due): "PicoRV32 ha 9 registri
  spariti", sono 11 (corretto qui sopra; la conclusione resta: `.fnx` identico). La prova a caso non genera queste
  forme. Lavoro fermato dopo il giro 9: decide Mirco.
- Cambio di metodo (Mirco 20/12, "Cambio metodo e giro 10"): invece di cercare i registri senza valore iniziale che
  circt-verilog toglie, il convertitore scrive 0 in ogni registro semplice (tipo semplice o enum, nel modulo) senza
  valore iniziale scritto in un blocco con fronte, in copie dei file del design con gli stessi nomi e le stesse righe
  (`initial NOME = 0;` dopo la dichiarazione, o `= 0` nella dichiarazione per le variabili di `always_ff`): la copia 0
  di Verilator fa lo stesso, e con un valore iniziale circt-verilog tiene il registro (MISURATO, `y_a4.v`). Questo
  copre anche le variabili scritte da funzioni con argomento `output` (alto 2). Resta la sonda di prima per i registri
  a cui il convertitore non può dare 0 (porte ed enum di `always_ff`, tipi packed). Le memorie senza valore iniziale
  si fermano se circt-verilog non le tiene come memoria (contando `seq.firmem`, registri-array con il nome e registri
  per elemento sulla posizione nel sorgente; alto 3 e 4); i registri di una `interface` senza valore iniziale si
  fermano tutti (alto 1), perché circt-verilog ignora il loro valore iniziale (MISURATO). Lo stop delle memorie è
  più stretto della frase della scelta ("ferma tutte le memorie senza valore iniziale"): fermarle tutte fermerebbe
  ogni memoria, anche quella di PicoRV32, perché Q2d vieta il valore iniziale degli array; deciso da Claude, da
  rivedere. Effetto su PicoRV32: 8 registri in più nel `.fnx` (sempre 0; 6 dal giro 11), sezione 4. Controesempi dei giri 8 e 9 e
  forme nuove della prova a caso: sezioni 5 e 9.
  La prova a caso del giro 10 ha trovato una fermata di troppo del controllo delle memorie (sotto-modulo usato con due
  parametri), corretta prima del giro 10 (sezione 9).
- Giro 10 (20/12, commit 67a7938c): gstack `review` completo (`gstack/45-review-codice-giro10.md`): **non pulito**,
  1 critico, 1 alto, 0 medi, 1 basso; revisore esterno nuovo (`gstack/46-revisore-esterno-codice-giro10.md`): **non
  pulito**, 0 critici, 1 alto, 0 medi, 1 basso. Misure di questo file rifatte dai due: uguali (controesempi, test
  51/51, PicoRV32 621.533 cicli e sha, 2×PicoRV32, `risultato_fuzz_giro10.txt`); prove a caso con semi nuovi (46,
  4517, 4519; 1000 casi in tutto): 0 differenze. Rilievi, tutti NUOVI (il convertitore di 01063dc8 fermava queste
  forme) e tutti dovuti alle copie con gli zeri; rifatti da chi scrive (`t5.v`, `c6.v`, `t14.v`: differenza al tick
  attivo 0): (1, critico per gstack, alto per l'esterno) `initial NOME = 0;` va dopo il primo `;` che segue il nome,
  anche dentro un commento (`output reg [3:0] o0, // uscita; ...`: 0x4 contro 0x0) o in un ramo `ifdef` spento, e
  la voce conta comunque come azzerata; (2, alto, gstack) il testo aggiunto sposta le colonne dei nomi dichiarati
  dopo sulla stessa riga, e il controllo D2/D6 legge la forma di un'altra variabile: `reg [3:0] a; reg [3:0] b;
  reg [3:0] c = 4'd0;` con `b` in `posedge` di un filo negato è accettato, 0x0 contro 0x5 (la frase "si ferma" del
  limite qui sopra era sbagliata); bassi: la stessa causa ferma per sbaglio un registro in discesa dichiarato dopo un
  registro azzerato sulla stessa riga (esterno), e i messaggi citano il file temporaneo invece di quello dell'utente
  (gstack). Lavoro fermato dopo il giro 10: decide Mirco.
- Correzioni del giro 10 (Mirco 20/12: "Sì, correggo e giro 11"): (1) la fine della dichiarazione si cerca saltando
  commenti e stringhe, e con una direttiva o una macro in mezzo lo 0 non si scrive e resta la sonda
  (`_fine_istruzione`); (2) le posizioni del MLIR fatto dalle copie si riportano ai file veri, colonne comprese
  (`posizioni_vere`): D2/D6 legge la variabile giusta; bassi: la fermata sbagliata in discesa sparisce con (2), e i
  messaggi citano il file dell'utente. 12 controesempi dei revisori copiati in `prova-divisore/controesempi/z_*`
  (sezione 5); 5 casi nuovi in `test_converti2.py` (3 accettati, provati contro Verilator in `test_forme`); la prova
  a caso ha commenti e più dichiarazioni sulla stessa riga (sezione 9). Effetto su PicoRV32: `eoi` e `pcpi_insn`
  tornano alla sonda (sezione 4).
- Giro 11 (20/12, commit 45a03b22): gstack `review` completo (`gstack/47-review-codice-giro11.md`): **non pulito**,
  1 critico, 0 alti, 1 medio; revisore esterno nuovo (`gstack/48-revisore-esterno-codice-giro11.md`): **non
  pulito**, 0 critici, 1 alto, 3 medi. Misure rifatte dai due: uguali (`misura_giro11.sh`, test 56/56, PicoRV32 sha,
  621.533 cicli e 148 registri, 2×PicoRV32 seme 1, conteggi della prova a caso); prove a caso con semi nuovi (47,
  4811; 1000 casi) e con la sonda forzata (4812, 400 casi): 0 differenze. Rilievo grave, lo stesso per i due e
  rifatto da chi scrive (`c1_comm.v`: 0x4 contro 0x0 al tick attivo 0): Verilator conta un commento `/* */` come una
  colonna sola, quindi con `/*reg [3:0] t;*/ reg [3:0] t;` la colonna data cade sul nome dentro il commento, il
  controllo del nome passa e lo 0 finisce nel commento (c'era già con 67a7938c; 01063dc8 lo fermava). Medi: un
  identificatore con escape che contiene `//` preso per un commento (nuovo in 45a03b22); copie che rendono il design
  non valido per circt-verilog (`timeunit` dopo una porta ANSI, `$bits(struct packed{...;...})` in una porta,
  stessa variabile scritta con `always_ff` in una variante e con `always` nell'altra: fermate sbagliate, da
  67a7938c); D6 che legge la forma di un'altra variabile per la stessa colonna spostata da un commento (c'era già
  con 01063dc8, forma molto artificiale). Lavoro fermato dopo il giro 11: decide Mirco.
- Correzioni del giro 11 (Mirco 21/12: "Sì, correggo e giro 12"): (1) il nome e la fine della dichiarazione si
  cercano in una copia del testo con commenti, stringhe e identificatori con escape sostituiti da spazi, con le stesse
  righe e colonne (`testo_pulito`); la colonna di Verilator si usa solo se prima di lei la riga non cambia pulendola e
  non ha backtick, altrimenti il nome deve comparire una volta sola sulla riga pulita, se no lo 0 non si scrive e resta
  la sonda (`colonna_del_nome`); (2) la fine dell'istruzione si cerca sul testo pulito, contando le parentesi, e salta
  `timeunit`/`timeprecision` che seguono l'intestazione; (3) se la stessa variabile ha una variante scritta con
  `always_ff`, lo 0 va nella dichiarazione per tutte, e nel modo "dichiarazione" un commento fra il nome e il `;`
  non impedisce più lo 0 (il controllo si fa sul testo pulito); (4) se circt-verilog rifiuta le copie, la conversione si rifà
  con i file veri senza 0 (resta la sonda per quei registri); (5) D2/D6 corregge la colonna di Verilator con la stessa
  funzione (`fnxir2/forme_negedge.py`; con un convertitore vecchio dato con FNX_CONVERTI si comporta come prima). 13
  controesempi dei revisori in `prova-divisore/controesempi/w_*` (sezione 5); 5 casi nuovi in `test_converti2.py`
  (61/61; uno con il nome ripetuto sulla riga resta alla sonda, uno si ferma per D6); la prova a caso ha commenti
  `/* */` prima della dichiarazione (sezione 9). Test della fase 1 con le stesse righe, `.fnx` di PicoRV32 identico al
  giro 11 e 621.533 cicli uguali (sezione 4), prove N5 e 300 casi Q5 come prima, controesempi dei giri 8-11
  (`misura_giro8.sh`…`misura_giro11.sh`) con gli stessi esiti delle ultime sezioni salvate.
- Giro 12 (21/12, commit 1d63612f): gstack `review` completo (`gstack/49-review-codice-giro12.md`): **non pulito**,
  0 critici, 1 alto; revisore esterno nuovo (`gstack/50-revisore-esterno-codice-giro12.md`): **non pulito**, 1
  critico. Misure rifatte dai due: uguali (`misura_giro12.sh`, `misura_giro11.sh`, test 61/61, PicoRV32 sha,
  conteggi della prova a caso); prove a caso con il seme nuovo 9137 (150 e 400 casi): 0 differenze. Rilievo, lo
  stesso per i due, nuovo in 1d63612f, rifatto da chi scrive (`r6_esc_attributo.sv`, `a2_esc_mod.v`: 0x4 contro 0x0
  al tick attivo 0; 45a03b22 li ferma): quando la colonna di Verilator non si può usare, `colonna_del_nome` prende
  l'unica occorrenza del nome sulla riga pulita, ma la dichiarazione vera può non esserci scritta alla lettera
  (identificatore con escape `\u ` uguale a `u`, che `testo_pulito` cancella, o nome dato da una macro); allora lo 0
  finisce su un'altra `u` della riga (attributo `(* u *)`, variabile di un altro modulo o di un blocco generate) e il
  registro vero, segnato come azzerato, non passa dalla sonda. Le frasi "provati identificatori con escape" e "se no
  lo 0 non si scrive (resta la sonda)" di FNX-IR-v2 §4 non valgono per questi casi. Lavoro fermato dopo il giro 12:
  decide Mirco.
- Correzione del giro 12 (Mirco 21/12, card: "Torno al ripiego del giro 11"): tolta da `colonna_del_nome` la ricerca
  dell'unica occorrenza del nome sulla riga pulita; se la colonna di Verilator non si può usare (prima di lei
  commento, stringa, identificatore con escape o macro, o lì non c'è il nome intero) lo 0 non si scrive e decide la
  sonda; vale anche per D2/D6 (`forme_negedge.py` usa la stessa funzione: senza colonna la variabile non ha forma e la
  conversione si ferma). Più fermate: i registri con un commento prima del nome che circt-verilog sostituisce con una
  costante diversa da 0 si fermano. 13 controesempi dei revisori in `prova-divisore/controesempi/v_*` (sezione 5);
  `test_converti2.py` 63/63 (i due casi con commento prima del nome accettati al giro 12 ora si fermano; nuovi: lo
  stesso registro scritto solo con 0, accettato dalla sonda, e l'identificatore con escape uguale al nome di un
  attributo, fermato); la prova a caso ha identificatori con escape e dichiarazioni date da macro (sezione 9). Test
  della fase 1 con le stesse righe, `.fnx` di PicoRV32 identico (42c73f10…0c44) e 621.533 cicli uguali, prove N5 e
  300 casi Q5 come prima, controesempi dei giri 8-11 con gli stessi esiti.
- Giro 13 (21/12, commit 87351feb): gstack `review` completo (`gstack/51-review-codice-giro13.md`): **non pulito**,
  1 critico; revisore esterno nuovo (`gstack/52-revisore-esterno-codice-giro13.md`): **non pulito**, 2 critici. Misure
  rifatte dai due: uguali (`misura_giro13.sh`, tabella del giro 13 della sezione 9, 253, 19, 50); prove a caso con
  semi nuovi (6203, 5519, 5003): 0 differenze. Rilievi, tutti già presenti dal giro 10 (67a7938c; 01063dc8 li
  fermava), rifatti da chi scrive (0x4 contro 0x0 al tick attivo 0): la posizione della dichiarazione viene
  dall'albero di Verilator, ma le copie le legge circt-verilog con il suo preprocessore, e le due cose possono non
  coincidere: (1) `` `ifdef VERILATOR `` con la dichiarazione nei due rami: lo 0 va nel ramo che circt-verilog salta
  (`a3_ifdef_public.v`, gstack); (2) `` `line `` che fa cadere la posizione di `q.t` sulla dichiarazione di `s.t` in un
  altro modulo (`R1_line.v`, esterno; anche gstack); (3) macro su due righe: Verilator dà la colonna della riga del
  corpo sulla riga dove si usa la macro, prima del backtick, e lì c'è `g.t` di un blocco generate (`R2_macro_due_righe.v`,
  esterno, sole uscite). In tutti e tre il registro vero è segnato come azzerato e non passa dalla sonda. Le frasi
  "scrive 0 in ogni registro semplice" e "nome dichiarato da una macro: resta la sonda" non valgono per queste forme.
  Lavoro fermato dopo il giro 13: decide Mirco.
- Correzione del giro 13 (Mirco 22/12, card: "Correggo alla radice e giro 14"; regola: "Il giro 14 è l'ultimo. Se
  non è pulito, passa a C"): dopo la conversione delle copie il convertitore legge il testo di circt-verilog prima di
  llhd-deseq e controlla, per ogni registro a cui ha scritto 0, che in ogni hw.module del suo modulo ci sia un solo
  segnale con quel nome con il valore 0 nella dichiarazione (`llhd.sig %c0`) o con un solo `llhd.assign` costante 0
  (`zeri_arrivati`, `_valori_iniziali_llhd`; gli `llhd.assign` con condizione, che vengono dalle scritture con `=` nei
  blocchi, non contano: MISURATO, senza questo 3 casi di `test_converti2` si fermavano per sbaglio). Le voci il cui 0
  non è arrivato tornano alla sonda e le copie si rifanno senza di loro (al più 3 volte); se un valore è arrivato a
  un segnale che non è suo (più valori iniziali, o uno diverso da quello della dichiarazione) si rifà tutto senza
  copie. Lo stesso controllo vale per i valori 1 e 0 della sonda: se non arrivano, la sonda non vale e il registro si
  ferma. 5 controesempi dei revisori in `prova-divisore/controesempi/u_*` (sezione 5); `test_converti2.py` 65/65 (2
  casi nuovi con `ifdef VERILATOR`: uno fermato, uno con dati accettato dalla sonda e provato contro Verilator in
  `test_forme`, 800 corse = 25 × 32, 0 fermate); la prova a caso mirata ha le 3 forme (sezione 9). Test della fase 1
  con le stesse righe, `.fnx` di PicoRV32 identico (42c73f10…0c44) e 621.533 cicli uguali, prove N5 e 300 casi Q5
  come prima, controesempi dei giri 8-13 con gli stessi esiti (MISURATO, `q5/risultato_t8_test_fase1.txt`).
- Giro 14 (22/12, commit d5f512aa): gstack `review` completo (`gstack/53-review-codice-giro14.md`): **non pulito**,
  1 critico, 1 basso; revisore esterno nuovo (`gstack/54-revisore-esterno-codice-giro14.md`): **non pulito**, 1
  critico, 1 basso. Rifatti da chi scrive (`prova-divisore/controesempi/misura_giro14c.sh`, `risultato_giro14c.txt`,
  albero di d5f512aa): (1, esterno) con tipi a 2 stati (`bit`, `int`) circt-verilog mette già 0 nella dichiarazione,
  quindi `zeri_arrivati` dava "arrivato" anche quando lo 0, per un `` `line `` o una macro su due righe, finiva dentro
  un blocco come `(r = 0)` e cambiava il circuito: 4 file `c14_x*`, accettati con differenze in 16 corse su 16 (per
  esempio registro r 0x0 contro 0x4); c'era dal giro 10. (2, gstack) D6 aggirato con due `` `line ``: due variabili con
  la stessa posizione, la chiave di `forme_negedge` teneva solo i blocchi di quella con la forma buona (`c14_d6c`, e
  `c14_d6a` con il `` `line `` dentro `` `ifndef VERILATOR ``, che Verilator applica anche nel ramo saltato): uscita o0 0x0 contro 0x5 in 8 corse su 8; c'era dal giro 12.
  Bassi (tutti e due): la prova a caso del giro 14 non era ancora nel repo (corse fermate quando il giro è risultato
  non pulito, sezione 9). Per la regola di Mirco ("Il giro 14 è l'ultimo. Se non è pulito, passa a C"): piano C.
- Piano C (22/12, deciso da Claude per la regola di Mirco, senza nuova domanda): il convertitore non scrive più 0 nei
  file; converte sempre i file veri, e ogni registro senza valore iniziale scritto in un blocco con fronte va al
  controllo del giro 9 (sonda, con il controllo del giro 14 che il valore della sonda arrivi al registro); restano gli
  stop di classe del giro 10 per le memorie che circt-verilog non tiene e per le variabili di interface. Tolte
  `copie_con_zeri`, `posizioni_vere` e il ciclo dei 3 tentativi. D2/D6: ogni blocco porta il nome della sua variabile
  e contano solo quelli con il nome del registro del MLIR. Effetto: i 7 file `c14_*` oggi 4 uguali a Verilator e 3
  fermati (D6), con d5f512aa 6 sbagliati; in `test_converti2.py` gli 8 casi accettati grazie allo 0 (anche la
  funzione con argomento `output` e le variabili di stato del giro 9) ora li ferma la sonda: 65/65 come atteso, 48
  fermate e 17 accettate.
- Memorie (22/12, richiesta di Mirco dopo il piano C, prova del lavoro U5 `g0-u0/u5/banchi/prove-d6/`
  `fpga_ram_varianti1-3.v`, commit fc245f5e): `memorie_tolte` fermava per sbaglio una memoria in un modulo usato con 3
  insiemi di parametri. Due errori di conteggio (riletti nel codice e misurati): la stessa memoria arrivava una volta
  per ogni copia del modulo fatta da Verilator (3 voci uguali) ed era contata in ogni variante; e la riga
  `seq.firmem.read_port` contava come una seconda memoria (per questo con 2 varianti passava). Corretti: una voce per
  nome, e solo `seq.firmem` conta. Le 3 forme passano e sono uguali a Verilator (`misura_memorie_varianti.sh`,
  `risultato_memorie_varianti.txt`); 3 casi nuovi in `test_converti2.py` (memoria vera con tre larghezze, accettata;
  memoria piccola con tre parametri di cui uno a sole costanti, fermata; memoria vera con tre parametri di cui uno a
  sole costanti, che circt-verilog tiene come `seq.firmem`, accettata): 68/68.
- Revisione unica del piano C (22/12, richiesta di Mirco: "Una revisione sola, poi N5 si chiude senza giro 16. Se la
  revisione trova una forma che dà un valore sbagliato in silenzio, quella forma deve fermarsi con un messaggio"):
  gstack `review` completo (`gstack/55-review-codice-pianoC.md`): **non pulito**, 2 critici, 1 alto, 1 basso;
  revisore esterno nuovo (`gstack/56-revisore-esterno-codice-pianoC.md`): **non pulito**, 2 critici, 1 alto, 2
  bassi. Le stesse 3 forme, tutte rifatte da chi scrive con `misura_pianoC.sh` (`risultato_pianoC.txt`, file `p_*`):
  (1) memoria divisa in un registro per elemento in un modulo le cui copie hanno un numero di elementi diverso (N=2 e
  N=3): con una voce sola per nome la copia grande passava con i registri della piccola e l'elemento scritto solo con
  una costante si vedeva diverso (0x50 contro 0x0); nato con la correzione delle memorie qui sopra. (2) elemento di
  memoria scritto a pezzi di bit: due registri stretti coprivano un altro elemento sostituito da una costante (0x5 o
  0x9 contro 0x0); c'era dal giro 10. (3) D6 aggirato con un `` `line `` dentro `` `ifdef VERILATOR ``/`` `ifndef
  VERILATOR ``: la stessa posizione indicava a Verilator e a circt-verilog due variabili con lo stesso nome in moduli
  diversi (0x0 contro 0x5); c'era già al giro 14. Bassi: la frase "`line visto solo da circt-verilog" su `c14_d6a` è
  sbagliata (Verilator applica il `` `line `` anche nel ramo saltato); fermata di troppo di una memoria con due
  grandezze; frasi "si ferma qualunque sia la forma" smentite da (1) e (2). Correzioni, tutte nel verso della
  fermata: (1) e (2) un array diviso in registri si accetta solo con esattamente un registro per elemento, largo
  quanto l'elemento, e solo se tutte le copie del modulo hanno lo stesso numero di elementi e la stessa larghezza;
  (3) D2/D6 confrontano il nome intero (prefisso del blocco generate compreso), blocchi di moduli diversi sulla stessa
  posizione fermano, e un design con una direttiva `` `line `` ferma ogni registro con discesa o reset attivo basso
  con un messaggio suo. I 9 file `p_*` oggi si fermano tutti (anche le 2 fermate di troppo dei revisori restano
  fermate); con l'albero di c4d21662 6 danno valori diversi da Verilator. Per la decisione di Mirco non c'è un giro
  16: queste correzioni non sono state rilette da un revisore.

## 9. Prova a caso (MISURATO, `lab/rtl-fpga/n5-clock/fuzz/`, chiesta da Mirco il 19/12 prima del giro 8)

Programma `fuzz/fuzz_n5.py`: ogni caso è un modulo piccolo con 2-6 registri e variabili locali dei blocchi, i
costrutti dei giri 5-7 mescolati (`++`/`--` su 1, 2 e 4 bit, `+=`/`-=`/`^=`, `x = x + 1`, variabili temporanee,
assegnamenti usati come espressione, `<=` e poi `=` sulla stessa variabile, funzioni che scrivono una variabile del
modulo, `always @*`) e, dopo il giro 8, registri senza valore iniziale e registri che tengono se stessi (`r <= r`);
dal giro 9 anche un sotto-modulo con parametro usato una o due volte con un registro che ha lo stesso nome di uno del
top (`r0`, `r0_1`, o `q` come il modulo), tipi packed (struct e array packed), variabili di stato scritte solo con
`=` e memorie (scritte con costanti o con dati);
due clock (anche in discesa, 6 calendari) e reset asincrono attivo alto e attivo basso. Per ogni caso: convertitore
v2; se accetta, confronto ciclo per ciclo contro Verilator (così com'è, copia 0, confronto stretto di tutti i
registri) nei modi v2 e v0, 200 tick attivi per modo. Analisi dei costrutti per esito: `fuzz/analisi.py`; confronto
di due corse sugli stessi casi: `fuzz/confronta.py`; esiti di ogni corsa in `fuzz/esiti/` (xz); il file dei risultati
`fuzz/risultato_fuzz_giro14.txt` lo scrive `fuzz/risultato_giro14.sh` (giro 14 e piano C),
`fuzz/risultato_fuzz_giro13.txt` `fuzz/risultato_giro13.sh` (giro 13, anche `fuzz_nomi.py`; generatore del commit 87351feb),
`fuzz/risultato_fuzz_giro12.txt` `fuzz/risultato_giro12.sh` (giro 12, generatore del commit 1d63612f), `fuzz/risultato_fuzz_giro11.txt`
`fuzz/risultato_giro11.sh` (giro 11, generatore del commit 45a03b22), `fuzz/risultato_fuzz_giro10.txt`
`fuzz/risultato_giro10.sh` (giro 10), `fuzz/risultato_fuzz_giro9.txt`
`fuzz/risultato_giro9.sh` (giro 9); quello del giro 8, `fuzz/risultato_fuzz.txt`, lo scrive `fuzz/risultato.sh` con il
generatore del commit 32209875.

Giro 14 e piano C (22/12, `fuzz/risultato_fuzz_giro14.txt`, scritto da `fuzz/risultato_giro14.sh`): grammatica di
`fuzz_n5.py` del giro 13; `fuzz_nomi.py` con 3 forme in più, quelle della revisione del giro 13: dichiarazione nei due
rami di un `` `ifdef VERILATOR ``, macro su due righe con lo stesso nome in un generate spento alla colonna data da
Verilator, `` `line `` che porta la dichiarazione sulla riga di un registro con lo stesso nome in un altro modulo. Le
corse col convertitore del giro 14 (d5f512aa) sono quelle fatte prima della revisione (il seme 2 e la prova grande
fermati quando il giro è risultato non pulito); le altre sono col piano C.

| Prova e convertitore | Casi | Accettati DIVERSI da Verilator | Accettati uguali | Fermati | Errori |
|---|---|---|---|---|---|
| `fuzz_n5`, piano C, seme 1 | 2000 | 0 | 104 | 1896 | 0 |
| `fuzz_n5`, piano C, seme 2 | 2000 | 0 | 102 | 1898 | 0 |
| `fuzz_n5`, giro 13 (87351feb), seme 1 (corsa del giro 13) | 2000 | 0 | 156 | 1844 | 0 |
| `fuzz_nomi`, piano C, seme 1 | 1000 | 0 | 120 | 880 | 0 |
| `fuzz_nomi`, piano C, seme 2 | 1000 | 0 | 133 | 867 | 0 |
| `fuzz_nomi`, giro 14 (d5f512aa), seme 1 | 1000 | 0 | 154 | 846 | 0 |
| `fuzz_nomi`, giro 13 (87351feb), seme 1 | 1000 | 120 | 154 | 726 | 0 |

- 0 differenze silenziose su 6000 casi col piano C (le due corse grandi rifatte dopo la correzione di
  `memorie_tolte`: stessi esiti caso per caso). Il convertitore del giro 13 sbaglia 120 casi su 1000 della prova
  mirata con le forme nuove (40 con `ifdef VERILATOR`, 38 con la macro su due righe, 62 con `` `line ``; un caso può
  avere più forme), che col piano C si fermano tutti (`confronta.py`: "tolto da circt-verilog", la sonda).
- La prova non ha tipi a 2 stati (`bit`, `int`): non poteva vedere il rilievo del revisore esterno del giro 14 (lo
  coprono i controesempi `c14_x*`, sezione 5).
- Il prezzo del piano C: casi accettati giusti con gli 0 che ora si fermano (la sonda: registro che circt-verilog
  sostituisce con una costante diversa da 0): nella prova grande 52 sul seme 1 (156 contro 104), nella prova mirata
  34 sul seme 1 (154 contro 120, quasi tutti con nomi semplici: 52 contro 18).

Giro 13 (21/12, `fuzz/risultato_fuzz_giro13.txt`, scritto da `fuzz/risultato_giro13.sh`): grammatica di
`fuzz_n5.py` del giro 12 più identificatori con escape uguali al nome in un attributo (`(* r2 *) reg [1:0] \r2 ;`,
con `always_ff`) e dichiarazioni date da una macro, le forme della revisione del giro 12; e una prova nuova, mirata,
`fuzz/fuzz_nomi.py`: moduli piccoli quasi sempre accettabili, 1-3 registri senza valore iniziale scritti con una
costante diversa da 0 (o con dati), dichiarati in 7 forme (nome semplice, escape con lo stesso nome in un attributo
o in un generate spento sulla riga, escape, macro, commento prima del nome con dentro la dichiarazione o il nome),
`always` o `always_ff`.

| Prova e convertitore | Casi | Accettati DIVERSI da Verilator | Accettati uguali | Fermati | Errori |
|---|---|---|---|---|---|
| `fuzz_n5`, oggi, seme 1 | 2000 | 0 | 156 | 1844 | 0 |
| `fuzz_n5`, oggi, seme 2 | 2000 | 0 | 143 | 1857 | 0 |
| `fuzz_n5`, giro 12 (1d63612f), seme 1 | 2000 | 0 | 175 | 1825 | 0 |
| `fuzz_nomi`, oggi, seme 1 | 1000 | 0 | 170 | 830 | 0 |
| `fuzz_nomi`, oggi, seme 2 | 1000 | 0 | 194 | 806 | 0 |
| `fuzz_nomi`, giro 12 (1d63612f), seme 1 | 1000 | 49 | 423 | 528 | 0 |

- 0 differenze silenziose su 6000 casi con il convertitore di oggi. La prova grande non vede il buco del giro 12 (0
  anche con 1d63612f: i casi con escape o macro accettati sono pochi, 3-8 per corsa, perché quasi sempre si fermano
  per altri costrutti); per questo c'è la prova mirata, dove il convertitore del giro 12 sbaglia 49 casi su 1000
  (tutti con un escape e un generate spento sulla riga con lo stesso nome), che oggi si fermano (`confronta.py`).
- Il prezzo del ripiego, scelto da Mirco: nella prova mirata 253 casi che il convertitore del giro 12 accettava
  giusti oggi si fermano (soprattutto commenti prima del nome); nella prova grande 19 (11 dalla sonda, 8 per D2/D6
  senza colonna). Nessun caso accettato oggi era fermato dal convertitore del giro 12. I 50 casi del seme 1 con solo
  nomi semplici sono tutti accettati e uguali.
- I registri con escape o macro accettati oggi (sonda: circt-verilog tiene il registro, per esempio scritto con dati)
  sono uguali a Verilator (casi che contengono la forma): 30 + 31 con escape, 27 + 34 con macro, 23 + 21 escape con attributo, 20 + 32 escape
  con generate spento (semi 1 + 2).

Giro 12 (grammatica del giro 12, 21/12, `fuzz/risultato_fuzz_giro12.txt`, scritto da `fuzz/risultato_giro12.sh`):
quella del giro 11 più le forme della revisione del giro 11: un commento `/* */` prima della dichiarazione di un
registro, sulla stessa riga con dentro la stessa dichiarazione (`/*reg [3:0] r2;*/ reg [3:0] r2;`) o su due righe con
dentro il nome (`/* versione vecchia:` a capo `r2; */ reg ...`).

| Convertitore | Casi | Accettati DIVERSI da Verilator | Accettati uguali | Fermati | Errori |
|---|---|---|---|---|---|
| oggi, seme 1 | 2000 | 0 | 181 | 1819 | 0 |
| oggi, seme 2 | 2000 | 0 | 162 | 1838 | 0 |
| giro 11 (45a03b22), seme 1 | 2000 | 2 | 162 | 1836 | 0 |

- 0 differenze silenziose su 4000 casi con il convertitore di oggi. Il convertitore del giro 11 sbaglia 2 casi del
  seme 1 (132: commento su due righe con dentro il nome; 1094: dichiarazione commentata sulla stessa riga): ora sono
  accettati e uguali (`confronta.py`). 17 casi che il convertitore del giro 11 fermava per sbaglio ora sono accettati
  e uguali (11 D2/D6 per la colonna spostata da un commento; 6 con registri senza valore iniziale a cui il
  convertitore del giro 11 non dava 0 e che la sonda fermava: colonna di Verilator spostata da un commento prima del
  nome, o commento fra il nome e il `;` di un registro scritto da `always_ff`, per esempio
  `reg [3:0] r1 /* r1; registro */;` nel caso 569); nessun caso accettato prima si ferma ora; 1819 fermati da tutti e
  due.
- Fra i 343 casi accettati (semi 1 e 2): 78 con un commento `/* */` prima della dichiarazione con dentro il nome, 88
  con un commento con `;` in una dichiarazione, 45 con più dichiarazioni sulla stessa riga: tutti uguali a Verilator.
- La prima versione del generatore metteva dentro il commento anche il commento della dichiarazione, e un commento a
  blocco non si annida: il Verilog non era valido. Corretta prima delle corse (la dichiarazione dentro il commento è
  senza il suo commento); nessuna corsa salvata con quella versione.

Giro 11 (grammatica del giro 11, 20/12, `fuzz/risultato_fuzz_giro11.txt`): quella del giro 10 più le forme della
revisione del giro 10, mirate sui registri a cui il convertitore scrive 0: commenti con `;` dentro la dichiarazione
(`/* r1; registro */` prima del `;`, `// nota; fine` dopo), due registri nella stessa dichiarazione su due righe con
un commento in mezzo, più dichiarazioni sulla stessa riga; con questo ingrediente ci sono sempre registri senza
valore iniziale, e metà di loro è scritta solo con una costante (`if (x[0]) r <= 4'd5;`).

| Convertitore | Casi | Accettati DIVERSI da Verilator | Accettati uguali | Fermati | Errori |
|---|---|---|---|---|---|
| oggi, seme 1 | 2000 | 0 | 173 | 1827 | 0 |
| oggi, seme 2 | 2000 | 0 | 146 | 1854 | 0 |
| giro 10 (67a7938c), seme 1 | 2000 | 9 | 162 | 1829 | 0 |

- 0 differenze silenziose su 4000 casi con il convertitore di oggi. Il convertitore del giro 10 sbaglia 9 casi del
  seme 1 (tutti con un commento con `;` dentro la dichiarazione di un registro senza valore iniziale: lo 0 finiva
  nel commento): ora sono accettati e uguali; 2 casi che fermava per sbaglio (D2, registro in discesa dopo un
  registro azzerato sulla stessa riga) ora sono accettati e uguali; nessun caso accettato prima si ferma ora.
- Una prima versione della grammatica (commenti messi a caso, senza scritture costanti) non vedeva il buco: 0
  differenze anche con il convertitore del giro 10 su 2000 casi (corsa non salvata, fermata a metà del seme 2);
  per questo la grammatica è stata mirata come sopra, e una prova breve (150 casi) ha dato subito un caso sbagliato
  col convertitore del giro 10 prima delle corse lunghe.
- Fra i 319 casi accettati (semi 1 e 2): 71 con un commento con `;` in una dichiarazione, 28 con più dichiarazioni
  sulla stessa riga, 23 con un registro senza valore iniziale dichiarato dopo un altro sulla stessa riga: tutti
  uguali a Verilator.

Giro 10 (grammatica del giro 10, 20/12, `fuzz/risultato_fuzz_giro10.txt`): quella del giro 9 più le forme della
rilettura del giro 9: variabile scritta da una funzione void con argomento `output`, registro dentro una `interface`,
`always_ff`, sei forme di memoria (solo costanti, dati, un elemento costante e uno con dati, tenuta scritta a mano,
scrittura di tutta la memoria, memoria di un elemento) e memoria nel sotto-modulo (costante quando il parametro è 0).

| Convertitore | Casi | Accettati DIVERSI da Verilator | Accettati uguali | Fermati | Errori |
|---|---|---|---|---|---|
| oggi, seme 1 | 2000 | 0 | 158 | 1842 | 0 |
| oggi, seme 2 | 2000 | 0 | 157 | 1843 | 0 |
| giro 9 (01063dc8), seme 1 | 2000 | 90 | 98 | 1812 | 0 |

- 0 differenze silenziose su 4000 casi con il convertitore di oggi. Con il convertitore del giro 9, 90 casi del seme
  1 sono accettati e diversi da Verilator (58 con un registro in una `interface`, 47 con una variabile scritta da una
  funzione con argomento `output`, 12 con una memoria scritta tutta insieme; un caso può averne più d'uno): ora 69 si
  fermano e 21 sono accettati e uguali (`confronta.py`).
- La prima corsa del seme 1 ha trovato una fermata di troppo del convertitore nuovo: in un sotto-modulo usato con
  due parametri, i registri per elemento di una memoria piccola si contavano solo nel primo `hw.module` (un'espressione
  regolare prendeva tutto il resto del testo). Corretta (`_elementi_per_nome`), con un caso nuovo in
  `test_converti2.py`; 4 casi del seme 1 passano da fermati ad accettati e uguali, nessun altro cambia (in fondo a
  `risultato_fuzz_giro10.txt`); le corse della tabella sono rifatte da capo con il convertitore corretto; il `.fnx` di
  PicoRV32 resta lo stesso (`q5/risultato_t8_test_fase1.txt`).
- Casi che il convertitore del giro 9 accettava uguali e quello di oggi ferma: 2 su 2000 (seme 1), tutti e due con
  un registro di `interface` scritto solo con 0: con i semi del banco 2-17 sono uguali a Verilator anche col
  convertitore del giro 9 (`fuzz/fermati_nuovi_giro10_seme1.txt`). Sono fermate di troppo dello stop di classe
  dell'interface (scelto apposta: circt-verilog ignora il valore iniziale delle variabili di interface). Casi
  fermati prima e accettati ora: 41 (38 fermati dal convertitore del giro 9 come registri senza valore iniziale
  tolti da circt-verilog, a cui ora il convertitore dà 0; 3 con altri messaggi sui clock).
- Fra i 315 casi accettati (semi 1 e 2): variabili scritte da una funzione con argomento `output` (108), `always_ff`
  (48), memorie scritte con dati (22), tenute a mano (27), di un elemento (19), nel sotto-modulo (13), registri senza
  valore iniziale (99), sotto-moduli (91): tutti uguali a Verilator.
- Mai accettati: registri di `interface` (stop di classe), memorie scritte solo con costanti, con un elemento
  costante e uno con dati, o tutte insieme (circt-verilog le toglie sempre in queste prove), tipi packed (come al
  giro 9). La riga "memoria scritta con costanti" di `analisi.py` contava ogni scrittura di `mm[0]`: ora conta solo la
  forma con sole costanti.

Giro 9 (grammatica del giro 9, 20/12, `fuzz/risultato_fuzz_giro9.txt`):

| Convertitore | Casi | Accettati DIVERSI da Verilator | Accettati uguali | Fermati | Errori |
|---|---|---|---|---|---|
| oggi, seme 1 | 2000 | 0 | 210 | 1790 | 0 |
| oggi, seme 2 | 2000 | 0 | 213 | 1787 | 0 |
| prima delle correzioni della rilettura (32209875), seme 1 | 2000 | 47 | 247 | 1706 | 0 |

- 0 differenze silenziose su 4000 casi con il convertitore di oggi. La prova vede i buchi della rilettura: con il
  convertitore di 32209875 47 casi del seme 1 sono accettati e diversi da Verilator, e tutti e 47 ora si fermano come
  registri tolti da circt-verilog (`confronta.py`, in `risultato_fuzz_giro9.txt`).
- Casi che il convertitore di 32209875 accettava uguali e quello di oggi ferma: 39 su 2000 (seme 1). Rifatti con il
  convertitore di 32209875 e i semi del banco 2-17 (`fuzz/fermati_nuovi.py`, `fuzz/fermati_nuovi_seme1.txt`): 22 sono
  diversi da Verilator con almeno un seme (variabile di stato `sv` scritta con `=` sotto una condizione: il seme 1
  del banco non l'aveva vista), 17 mai. I 17 sono tutti registri packed `pk`: 15 valgono 0 in circt-verilog e il
  modello sarebbe giusto (fermate di troppo: la sonda non funziona sui tipi packed, sezione 5); 2 hanno un reset
  asincrono attivo basso a un valore diverso da 0 e tengono se stessi, la forma di `rc.v` (giro 8), che il banco non
  vede perché parte con `rst_n` a 0, cioè col reset attivo. 2 casi fermati prima ora sono accettati e uguali
  (registro con reset a 0 che tiene se stesso).
- Fra i 423 casi accettati (semi 1 e 2) ci sono sotto-moduli (124, 54 usati due volte, 84 con il registro senza
  valore iniziale), variabili di stato scritte solo con `=` (89), memorie scritte con dati (73), registri senza valore
  iniziale (135) e che tengono se stessi (94), due clock usati (228), discesa (145), reset attivo alto (129) e basso
  (63): tutti uguali a Verilator.
- Tipi packed e memorie scritte con costanti: 0 casi accettati. Le memorie scritte solo con costanti si fermano per
  la regola nuova; i registri packed tolti da circt-verilog per la regola (5), quelli con dati per limiti che c'erano
  già prima di N5 (struct non supportate, array packed con reset asincrono S8c-bis, forma `hw.bitcast` non
  riconosciuta): la prova non dice niente sulla traduzione dei tipi packed, solo che si fermano.

Giro 8 (grammatica del giro 8, 19/12, `fuzz/risultato_fuzz.txt`, generatore del commit 32209875):

| Convertitore | Casi | Accettati DIVERSI da Verilator | Accettati uguali | Fermati | Errori |
|---|---|---|---|---|---|
| oggi, seme 1 | 2000 | 0 | 249 | 1751 | 0 |
| oggi, seme 2 | 2000 | 0 | 288 | 1712 | 0 |
| prima del giro 8 (28663af3), seme 1 | 2000 | 1 | 249 | 1750 | 0 |
| intermedio (3abcbe62, stop solo con reset asincrono), seme 2 | 2000 | 1 | 288 | 1711 | 0 |

- 0 differenze silenziose su 4000 casi con il convertitore di oggi. La prova vede i buchi: il convertitore di prima
  del giro 8 sbaglia il caso 1196 del seme 1 (registro senza valore iniziale con reset asincrono, che tiene se
  stesso), la versione intermedia il caso 1732 del seme 2 (`cz.v`, lo stesso senza reset); tutti e due ora si
  fermano (`confronta.py`, in `risultato_fuzz.txt`). Con la versione intermedia il seme 1 dava gli stessi esiti di
  oggi caso per caso: lo stop più largo non ha fermato nessun caso che prima era accettato e giusto.
- Con la grammatica di prima del giro 8 (senza registri senza valore iniziale) la stessa prova dava 0 differenze su
  4000 casi con il convertitore del giro 7 corretto, e 43 casi sbagliati (`<=` e `=` sulla stessa variabile) con
  quello di prima della correzione del giro 7 (`fuzz/risultato_fuzz.txt` del commit 28663af3; il conteggio "43 su
  43 fermati dopo" non veniva da un programma salvato, basso del giro 8, e quella grammatica non si rifà più).
- Fra i 537 casi accettati (semi 1 e 2) ci sono `++`/`--` su 2 e 4 bit (63), `+=`/`-=`/`^=` (80), `always @*`
  (256), discesa (177), reset attivo alto (61) e basso (64), due clock usati (178), registri senza valore iniziale
  (127) e registri che tengono se stessi (84): tutti uguali a Verilator.
- Limite (vale anche per il giro 9): le forme che il convertitore ferma (`++` su 1 bit, assegnamenti usati come espressione, `<=` e `=`, funzioni
  che scrivono variabili non loro) non hanno casi accettati: la prova dice che quando le contiene si ferma, non che
  sarebbero giuste. I casi sono piccoli e generati da una grammatica fissa (dal giro 9 anche con sotto-moduli,
  packed e memorie, senza blocchi generate): non dicono niente di altri costrutti.
