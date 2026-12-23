# Togliere alla radice gli errori silenziosi del traduttore: piano della prova (23/12/2026)

Avviata da Mirco il 23/12/2026 alle 09:14 UTC ("fai partire"). Scopo: capire **con una misura** se si può togliere la
causa delle forme Verilog che il convertitore (`lab/rtl-fpga/fase1/fnxir/converti.py`) traduce sbagliate senza
avvisare. Per Mirco non bastano né fermarsi con un messaggio né ripiegare su Verilator: il chip passa a velocità piena
con il risultato giusto. 0 €. Questa prova lavora su una **copia** del convertitore: non cambia `converti.py`,
`n5-clock/`, `g1-g2/`, `g0-u0/`. L'innesto nel convertitore vero è un passo dopo, con il sì di Mirco.

## Cosa ha verificato / cosa NON ha verificato

Verificato prima di scrivere il piano (MISURATO il 23/12/2026 su questa macchina, con una sonda fuori dal repo):
- **PicoRV32 non era "diverso per colpa degli X", ma per `(* full_case *)`.** Verilator ignora quell'attributo,
  circt-verilog no (prende l'ultima voce del `case`). Tolto dal testo dato a circt (9 punti su 10), PicoRV32 dà **0
  differenze strette, senza nessuna maschera**: 3 semi × 2000 tick, 151 registri. Con l'attributo si vede la
  differenza al tick 65, 1271 e 862. Nel decimo punto l'attributo si tiene, perché senza il filo diventa un latch.
- Le 14 forme note, in 25 file, rifatte con il convertitore di oggi (2 semi, 200 tick, modi v2 e v0): 14 forme su 14
  danno un valore diverso da Verilator in almeno un file; 2 file si fermano già oggi.
- **Una 15ª forma sbagliata in silenzio, nuova**, trovata cercando la causa: un registro con valore iniziale di cui un
  `always` scrive solo una parte dei bit. Ne basta uno: `reg [3:0] n = 4'd9; always @(posedge clk) if (a) n[1:0] <=
  x;` parte da 8 con il convertitore di oggi e da 9 con Verilator. È una forma comune ed è nel convertitore che il
  ramo usa adesso (file `x_init_pezzi`, due blocchi, e `gs_init_un_pezzo`, un blocco solo).
- **Una 16ª, trovata dal revisore esterno al giro 4**, anche nel convertitore di oggi: una memoria con reset
  asincrono, una scrittura e una lettura perde il reset. Un passo di circt (`seq-reg-of-vec-to-mem`) la trasforma in
  memoria e butta via reset e valore iniziale (file `mra1`, `mra3`, `memrsta`).
- **Una 17ª, trovata dal revisore esterno al giro 5** e rifatta qui, anche nel convertitore di oggi: un `always @(*)`
  che non legge nessuna variabile (`always @(*) eop = 1'b1;`). Verilator non lo esegue mai e il segnale resta 0
  (avviso `ALWNEVER`); circt-verilog mette la costante. `ax.v`: 1 contro 0 (4 corse su 4).
- Sonda della strada "radice" (sezione 3) sugli stessi 26 file: 24 file con **0 differenze, accettati**; 2 file si
  fermano perché la sonda dà a due registri diversi lo stesso nome leggibile (`f[0].k` e `f_0.k`; `\g.k ` e `g.k`). È
  il pezzo che manca alla sonda (sezione 3, passo 6).
- Dove si è cercato se la misura esiste già: `docs/rtl-fpga/` (n5-clock, fase1, g0-u0, g1-g2, mercato),
  `lab/rtl-fpga/` e il git log del ramo. Esistono già PicoRV32, due PicoRV32, `async_fifo`, Rocket (strada FIRRTL) e
  Gemmini. Nessuno dei 22 chip della sezione 5.3 è mai stato convertito.

NON verificato (lo misura questa prova):
- la strada "radice" su chip interi diversi da PicoRV32;
- quante delle prove di N5 cambiano esito: i revisori ne hanno rifatta una parte (al giro 5, con tutte le regole insieme,
  213 casi a caso che oggi passano su 213 passano ancora);
- la stima del piano B con Yosys (STIMATO, non costruito).

## 1. Causa vera, forma per forma

L'ipotesi di partenza era "i due programmi leggono due testi diversi" più "i nomi si scontrano". È vera **solo in
parte**. I meccanismi sono quattro, e il primo non dipende dal testo:

- **M1, il valore iniziale perso.** In Verilog un registro senza valore iniziale parte da X; Verilator (opzioni del
  progetto) parte da 0; circt-verilog lo considera libero e, se il registro non viene mai scritto con altro, **lo
  toglie o lo sostituisce con una costante**. Il convertitore di oggi se ne accorge confrontando nomi e posizioni fra
  i due programmi: ogni forma che inganna quel confronto passa in silenzio.
- **M2, il verso del fronte deciso per posizione.** Se un registro è scritto con `negedge` o con `posedge` di un filo
  negato si decide oggi abbinando la riga del sorgente fra i due programmi.
- **M3, due testi diversi.** I due preprocessori danno `__LINE__`, `__FILE__`, `` `ifdef VERILATOR ``, `\r` e ``
  `include `` diversi.
- **M4, `(* full_case *)`** (limite già scritto in `contratti/FNX-IR.md`, non fra le 14): un attributo per la sintesi
  che circt-verilog segue e i simulatori no. Il valore sbagliato è silenzioso. Della stessa famiglia (i due lettori
  danno un significato diverso allo stesso testo) è la 17ª forma, `always @(*)` senza letture.

| # | Forma (file della prova) | Meccanismo | Un testo unico da solo basta? |
| --- | --- | --- | --- |
| 1 | `` `line `` dopo un commento (`pm_d6_commento_prima_di_line`, `pm_c56_2_…`) | M2 | sì, ma resta M2 |
| 2 | `` `line `` in una macro (`pm_d6_line_in_macro`) | M2 | sì, ma resta M2 |
| 3 | `\r` senza `\n` (`pm_cr_commento`, `pm_cr_d6`) | M3 + M1, M3 + M2 | sì |
| 4 | nome che comincia con `__V` (`pm_nome_V_*`, 4 file) | M1 | **no** |
| 5 | `` `line `` in un file incluso solo per circt (`pm_d6_include_solo_circt`) | M3 + M2 | sì |
| 6 | nome uguale al nome codificato da Verilator di un altro (`pm_nome_codificato`) | M1 | **no** |
| 7 | `\r` in un file incluso da macro o `-D` (`pm_cr_include_*`, 3 file) | M3 + M1 | sì |
| 8 | variabile di generate con il nome di una memoria (`pm_gen_registro_prestato`) | M1 | **no** |
| 9 | `` `line `` dall'argomento di una macro (`pm_d6_line_da_argomento`, `pm_pezzo_costante_…`) | M2, M1 | sì |
| 10 | generate `f[0]` accanto a `f_0`; modulo chiamato `s_0` (`pm_gen_f0_e_blocco_f_0`, `pm_modulo_chiamato_s_0`) | M1 | **no** |
| 11 | `` `__LINE__ `` / `` `__FILE__ `` (`r65_conta_line`, `r66_file`) | M3 | sì |
| 12 | modulo con un nome che Verilator codifica, `k__x` (`r66_modulo_codificato`) | M1 | **no** |
| 13 | `` `line `` che porta un registro sul nome di una memoria (`r66_line_macro`) | M1 | sì, ma resta M1 |
| 14 | macro con default fra parentesi che costruisce `` `line `` (`r65_d6_line_argomento_default`) | M2 | sì, ma resta M2 |
| 15 | valore iniziale su un registro scritto a pezzi (`x_init_pezzi`) | M1, dentro circt | **no** |

`pm_nome_escape_punto` è un caso in più (nome con escape e punto), aperto e poi chiuso dalla patch: si tiene nella
prova.

Anche l'idea "nome unico nel testo" non basta e costa di più: riscrivere i nomi dentro il Verilog vuole un nostro
lettore di Verilog (un terzo lettore, con i suoi errori). Il nome unico si dà meglio **dopo**, nel formato intermedio,
dove ogni registro è già una riga sola.

## 2. Perché la causa si può togliere

Un errore silenzioso nasce quando il convertitore deve **indovinare** (quale registro è sparito, quale verso ha il
fronte) guardando nomi e righe. La strada scelta toglie la domanda: il valore iniziale viene scritto **prima** che
circt possa buttare via qualcosa, e il verso del fronte si legge dal circuito, non dalla riga del sorgente.

## 3. La strada: "radice"

Programmi esterni usati come sono: Verilator 5.054 e CIRCT 1.165.0 (`circt-verilog`, `circt-opt`, `mlir-opt`). Tutto
il nostro lavoro sta sul testo del formato intermedio che i programmi stampano e rileggono.

1. **Testo unico.** `verilator -E -P -Wno-fatal` con le stesse cartelle e definizioni del cliente, e fra un file e
   l'altro un nostro file di una riga con `` `default_nettype wire `` (Verilator lo rimette da solo a ogni file, nel
   testo unito no). Quel testo va a circt-verilog (con `-W no-multiple-always-assigns`, come Verilator) e ai nostri
   controlli. Dal testo per circt si tolgono `full_case` e `parallel_case` con la regola che c'è già in
   `g1-g2/programma.py` (stessa lunghezza, stesse posizioni). Se senza attributo un `case` diventa un latch,
   l'attributo si tiene **solo dove si dimostra che non cambia niente**: il selettore è un registro che riceve solo
   costanti, e tutte quelle costanti (e il valore iniziale) sono fra le voci del `case`. È il caso dell'unico punto di
   PicoRV32 (`mem_wordsize`, che riceve solo 0, 1 e 2). Altrimenti ci si ferma. Sempre dal testo per circt si tolgono
   (con spazi, stessa lunghezza) i blocchi `always @(*)` che Verilator segnala con `ALWNEVER` sul testo unico, alla
   posizione dell'avviso; se il blocco non si riconosce con certezza ci si ferma. Il **riferimento del confronto resta
   il chip originale**, compilato da Verilator dai file originali: se il testo unico cambiasse il significato, il
   confronto lo vedrebbe.
2. **Formato intermedio presto.** `circt-verilog --ir-llhd`: ogni variabile è ancora un segnale (`llhd.sig`).
3. **Modifica 1.** Ogni segnale senza valore iniziale riceve 0, cioè quello che fa Verilator con le opzioni del
   progetto; ogni segnale e ogni istanza riceve un nome unico nostro (`s1`, `s2`, …, `i1`, …) e una posizione unica.
   Tabella: numero → modulo, nome e posizione nel testo unico. Serve da sola per le variabili lette e mai scritte
   (`re_mai_scritta`); per i registri il valore lo mette la Modifica 2.
4. **Passi di circt a pezzi**, con la **Modifica 2**. Regole che il codice deve rispettare:
   - R1: nessun registro attraversa un passo di circt senza valore iniziale. Dopo ogni `llhd-deseq`, ogni registro
     nuovo riceve il valore iniziale del suo segnale (o del suo pezzo), di qualunque tipo (interi, array, struct), e
     un nostro segno. Se `llhd-deseq` ha già messo un valore (`initial q = 5`), si tiene quello;
   - R2: nel testo che va al convertitore ogni registro ha il nostro segno e un solo segnale di provenienza; se no ci
     si ferma. Nessun passo dopo può creare registri né trasformarli: `llhd-deseq` si toglie da `PASSI_CIRCT_OPT` e
     `seq-reg-of-vec-to-mem` (quello della 16ª forma) si toglie dalla catena;
   - R3: sugli array il valore iniziale si toglie solo dopo l'ultimo passo di circt;
   - R4: i giri di `llhd-deseq` si ripetono finché il testo non cambia più, almeno 2.

   Ordine di partenza, provato dai revisori sui 36 casi di `fuzz_n5` che oggi passano (36 su 36) e sulle forme: via le
   chiamate a `task` vuoti; `llhd-inline-calls`; tabella del verso (passo 5); il resto fino al primo `llhd-deseq`; fra
   un giro e l'altro `llhd-lower-processes, cse, canonicalize, llhd-remove-control-flow, cse, canonicalize,
   llhd-sig2reg, cse, canonicalize, llhd-hoist-signals, cse, canonicalize`. L'ordine può cambiare scrivendo il codice,
   le regole no: lo giudicano 5.1 e 5.2.
5. **Verso del fronte dal circuito.** Regola R5: il verso si legge quando i fili ci sono ancora tutti (dopo
   `llhd-inline-calls`, prima di `llhd-mem2reg`) e vale per tutti i giri. Per ogni segnale scritto da un processo con
   fronte si scrive in tabella quali fili osserva (`llhd.wait`), da quale origine vengono e con quante inversioni,
   seguendo i fili e i segnali con una sola assegnazione continua fino in cima (porta, uscita di un'istanza, registro
   o segnale scritto da un blocco senza fronte). Il verso di un registro è: inversioni fra l'origine e il suo clock (o
   reset) meno quelle della tabella; dispari = `negedge`, pari = `posedge`. Se l'origine non è nella tabella o ha due
   risposte, ci si ferma. Il primo valore segue Verilator: un `posedge` di un filo che parte da 1 scatta alla prima
   valutazione, un `negedge` no.
6. **Nomi leggibili**, solo per il banco e per chi guarda le onde: si leggono dall'albero di Verilator dello
   **stesso** testo unico, abbinati per istanza, posizione e indici del generate (tutte le copie di un `generate for`
   hanno la stessa posizione). Se restano due candidati il nome non si dà, e lo si dice. Un nome sbagliato non può
   cambiare un valore: può solo far fallire il confronto, che si vede.
7. Resto del convertitore uguale a oggi (`Convertitore2`, `abbassa.py`), senza i controlli che indovinavano
   (`stato_senza_iniziale`, `memorie_tolte`, `registri_diversi_da_zero`, `_forme_negedge`, regola `` `line ``).
   Restano la fermata sulle variabili di una `interface` (Verilator non le mostra al banco) e quella nuova su un
   **valore iniziale** che mescola cifre `z` e bit a 1 (oggi sbagliato in silenzio, trovato dai revisori; le altre
   forme con `z` sono giuste e passano).
8. **Avviso** (non fermata) per ogni registro con reset asincrono `posedge` di un filo negato: prima del primo reset
   il suo valore è quello che Verilator dà con `--public-flat-rw`; senza quell'opzione Verilator può dare 0, e un
   registro **senza** reset che dipende da lui può restare diverso anche dopo.
9. **Istruzioni che stampano** (`$display`, `$write` e simili): non cambiano nessun valore. Se il formato intermedio
   le tiene separate, si tolgono; se no ci si ferma come oggi.

Il **banco** è una copia di `banco2.py` e `vlib.cpp` in questa cartella, con quattro cambi: visita anche i blocchi
generate (quello di oggi li salta), legge i nomi con escape, aggiunge `--no-assert` (con ingressi a caso un `unique
case` fa morire Verilator), e **ricompone i registri scritti a pezzi** prima di confrontarli (oggi li salta: in 7 dei
24 file della sonda i registri confrontati erano zero).

Regola di costruzione: **nessun nome e nessuna posizione decide un valore.** Dove il codice non riconosce una riga del
formato intermedio, si ferma con un messaggio: mai proseguire.

Conseguenza conosciuta: il file `.fnx` di PicoRV32 non sarà uguale byte per byte a quello di oggi (8 registri in più,
sempre 0, che oggi circt toglie). La regressione si fa quindi contro Verilator, non con lo sha256 del file.

## 4. Cosa resta fuori anche se riesce

- **Forme che oggi si fermano e si fermeranno ancora** (provate una per una dalla sonda o dai revisori): valori
  iniziali di array e di porte, `initial` con memorie e `$readmemh`; clock generati o spenti da una porta logica
  (*clock gating*), discesa scritta come `posedge` di un clock negato, latch; registri `struct packed` e array packed;
  registri con e senza reset nello stesso blocco con reset asincrono; cicli `for` dentro un `always` o una funzione;
  fili assegnati a pezzi e uscite di istanze su pezzi di un filo; `logic rst; assign rst = ~rst_n`; registri a pezzi
  con reset asincrono; `initial` a pezzi; array di istanze; variabili di `interface`; memoria scritta da due `always`;
  ritardi `<= #1`; indice variabile su un array packed; memoria con reset asincrono (oggi sbagliata in silenzio, qui
  fermata); `case` con `full_case` che senza attributo è un latch e non si dimostra completo; clock o reset copiato in
  un `always @*` **insieme** a un registro morto nello stesso blocco con reset asincrono (`ck2`, oggi passa: si prova
  a tenerlo, se no è una regressione da scrivere); ingressi di istanze scollegati; `real`; codice C (`$c`, DPI) letto
  solo da Verilator; file con e senza `` `timescale `` insieme; un guasto di circt-verilog su una memoria scritta
  nello stesso blocco con un indice variabile e uno costante. Alcune sono **comuni nei chip veri**. Per Mirco anche
  queste devono passare: la prova sui chip pubblici (5.3) dice quante volte ognuna ferma un chip, e quella lista
  ordinata è il lavoro dopo. Se una è facile da far passare mentre si costruisce, si fa e si scrive, ma non entra nel
  criterio.
- Errori di circt-verilog che nessuno ha ancora visto. Nessuna prova finita può garantire zero errori su tutti i chip
  possibili: si toglie questa famiglia di cause, non la possibilità di un errore. Difesa che resta: il confronto con
  Verilator sul chip del cliente prima della consegna.
- Valori X veri: la prova usa le opzioni di Verilator fissate dal progetto (tutto parte da 0).
- Il riferimento usa `--public-flat-rw`, come tutto il progetto da fase 1. Con un reset negato (`posedge` di `~rst_n`)
  Verilator senza quell'opzione dà un altro valore **prima del primo reset**: con il filo che parte da X tutti e due i
  comportamenti sono possibili in un simulatore. Si tiene il riferimento del progetto, si avvisa (passo 8) e si
  controlla che dal primo reset in poi i valori siano uguali anche senza l'opzione (5.1).

## 5. Criterio, fissato prima di misurare

Confronto: stato (registri, anche ricomposti dai pezzi, e memorie) e uscite, **prima del primo fronte** e poi a ogni
tick, contro Verilator **sui file originali**, copia 0, modi v2 e v0, **uguaglianza stretta, senza maschera**. La
maschera per gli X usata in N5 non serve più (PicoRV32 è uguale senza, sezione in cima) e può coprire errori veri: un
revisore l'ha provato con quasi 2.000 valori sbagliati "coperti".

Esiti: *passa* (accettato, 0 differenze), *fermato* (messaggio), *diverso* (valore diverso, o nome non trovato),
*guasto* (il programma muore; vale come *diverso*). **Registri che ci sono in Verilator e mancano nel `.fnx`** (circt
ne toglie di inutili, anche oggi): il motivo si misura, non si suppone. *Costante*: in Verilator non cambia mai in
tutte le corse. *Morto*: cambia, ma in una corsa a parte lo si forza a valori a caso dentro Verilator a ogni tick e
uscite e registri confrontati restano uguali. Se non è né l'uno né l'altro, il caso è *diverso*. In 5.1 e 5.3 si
elencano per nome. Le variabili che Verilator non mostra si elencano a parte.

In 5.3 un caso conta come *passa* se, tolti costanti e morti, almeno il 90% dei bit di stato è confrontato, almeno
metà dei bit dei **registri** cambia almeno una volta e ogni memoria ha almeno una parola scritta e poi riletta; se no
è "poco provato". Si riportano sempre l'esito della **prima corsa** e quello finale, con le correzioni fatte in mezzo.
Al massimo 5 giri di correzioni, poi ci si ferma e si dice a Mirco cosa resta.

### 5.1 Le forme
- I 26 file (14 forme, la 15ª e `pm_nome_escape_punto`) più `gs_init_un_pezzo`, semi 1, 2, 3, 2000 tick. **Riesce se
  27 su 27 passano.** Un file fermato è un fallimento, come un file diverso.
- **Forme aperte dalla strada stessa**, trovate dai revisori nella sonda (oggi quasi tutte si fermano, nella sonda
  alcune erano sbagliate in silenzio), nella cartella `casi/aperte/`:
  - devono **passare**: le 2 del secondo `llhd-deseq` con un registro morto, `task` vuoto, `initial q = 5`, i 4 file
    del testo unico (tranne `$c`), i 3 generate, `re_mai_scritta`, `full_case` (2 file), le 7 forme con `z` che oggi
    passano, lettura fuori misura di una memoria, reset scritto su un filo e provato sull'altro (`T5`, `S1`), registro
    letto solo sotto un parametro spento (`g5`), clock o reset copiato in un blocco combinatorio (`ck8`, `rx3`),
    `always @(*)` senza letture (17ª forma: `ax`, `star2`, `star5`) e i suoi vicini giusti (`always @(*) x = P;` e
    `always_comb`);
  - devono **non essere diverse** (fermate ammesse): registro struct, array packed o memoria scritta tutta insieme con
    una costante (7 file), valore iniziale con `z` e 1 (2 file), memoria con reset asincrono (16ª forma, 3 file).
- Gli stessi 27 file con il convertitore di oggi: devono dare gli errori già visti (la prova vede gli errori).
- Guasti messi apposta nella copia, uno alla volta: tolta la Modifica 1; tolta la Modifica 2; verso del fronte
  invertito; testo di circt al posto del testo unico; un pezzo di registro con il valore iniziale sbagliato;
  `full_case` tenuto; `seq-reg-of-vec-to-mem` rimesso; blocco `ALWNEVER` lasciato nel testo. Il guasto 2 toglie il
  valore e lascia il segno, se no il controllo finale fermerebbe tutto. Ogni guasto deve far fallire almeno un file di
  questa sezione, e tutti tranne il primo con un *diverso*, non con una fermata.
- I 7 file con reset negato anche contro Verilator senza `--public-flat-rw`: uguali dal primo reset in poi.

### 5.2 Nessuna regressione
Per ogni caso si confrontano l'esito di oggi e quello di "radice". Ammesso: passa → passa, fermato → passa, fermato →
fermato, diverso → passa. **Non ammesso: passa → fermato, diverso → fermato (salvo il valore iniziale con `z` e 1 e la
memoria con reset asincrono, e un `full_case` non dimostrabile), qualunque cosa → diverso.** Uno di questi si corregge
o fa fallire il criterio.
- Controesempi dei giri 8-14, del piano C, della prova mirata, delle memorie e di Q5 (`prova-divisore/controesempi/`).
- Test automatici di N5 e della fase 1. Quelli che provano i controlli tolti dal passo 7 non hanno più oggetto: si
  elencano uno per uno, e il loro Verilog si confronta con Verilator.
- PicoRV32 con il firmware (`fase1/prova_pico.py`), due PicoRV32, `async_fifo`.
- Prova a caso con gli stessi semi delle prove già salvate (gli esiti di oggi si **leggono** da
  `n5-clock/fuzz/esiti/`, non si rifanno): `mem` 300, `vicine` 600, `bersaglio` 300, `bersaglio2` 200, `firmem` 200 e
  600 di `fuzz_n5`. Si riporta quanti casi arrivano al confronto (oggi 685 su 2.200), non solo quanti casi.

### 5.3 Chip pubblici veri, scelti ora
Due parti, perché i chip interi da soli non bastano: leggendo i sorgenti, i revisori hanno trovato in 18-19 dei 22
chip almeno una forma che si ferma **già oggi** (sezione 4). La causa di questa prova si misura su codice scritto da
altri con la parte B, e la parte A dice cosa manca per i chip interi.

**A. 22 chip interi.** Scaricati ma **non ancora convertiti**: la scelta è fatta guardando solo nomi, porte e
linguaggio. Parametri di default. Clock a periodo 2; secondo clock a periodo 6, fase 1 (nel seme 2 fase 0, così i due
clock salgono anche insieme); semi 1, 2, 3; 2000 tick. Ingressi a caso. **Reset**: nei semi 1 e 3 attivo per i primi
12 tick; nel seme 2 **spento per i primi 8**, poi attivo per 12, perché un reset attivo dal primo istante riscrive i
registri e nasconde proprio i valori iniziali sbagliati. Dopo, a ogni tick con probabilità 1 su 400 torna attivo per 4
tick (il banco di N5 lo cambia nel 5% dei tick e un chip come SHA-256, che vuole 64 passi di fila, non finirebbe mai).
Ai processori RISC-V la porta delle istruzioni riceve istruzioni valide a caso, non bit a caso. Un processo per chip.
L'elenco dei file di ogni chip si scrive in `chip.tsv` e si controlla con Verilator prima di convertire; il chip 21
vuole anche `pulp-platform/tech_cells_generic` (versione 0.2.14, la sua dipendenza scritta).

| # | Chip (top) | Sorgente e commit | Clock | Reset |
| --- | --- | --- | --- | --- |
| 1 | SERV (`serv_rf_top`) | olofk/serv f200eb2e | clk | i_rst |
| 2 | RISC-V ultraembedded (`riscv_core`) | ultraembedded/riscv 7ae6f803 | clk_i | rst_i |
| 3 | biRISC-V (`riscv_core`) | ultraembedded/biriscv 6af9c4be | clk_i | rst_i |
| 4 | DarkRISCV (`darkriscv`) | darklife/darkriscv 09cd9363 | CLK | RES |
| 5 | tinyriscv (`tinyriscv`) | liangkangnan/tinyriscv 7cb8c8aa | clk | rst (basso) |
| 6 | FemtoRV32 Gracilis (`FemtoRV32`) | BrunoLevy/learn-fpga f5ada24a | clk | reset (basso) |
| 7 | ZipCPU (`zipwb`) | ZipCPU/zipcpu 42606d2d | i_clk | i_reset |
| 8 | Ibex (`ibex_top`), SystemVerilog | lowRISC/ibex 85b41d55 | clk_i | rst_ni (basso) |
| 9 | CV32E40P (`cv32e40p_top`), SystemVerilog | openhwgroup/cv32e40p b353438f | clk_i | rst_ni (basso) |
| 10 | AES (`aes`) | secworks/aes 953247a7 | clk | reset_n (basso) |
| 11 | SHA-256 (`sha256`) | secworks/sha256 ccb3c08a | clk | reset_n (basso) |
| 12 | UART (`uart`) | alexforencich/verilog-uart 1b867e53 | clk | rst |
| 13 | I2C master (`i2c_master_top`) | freecores/i2c 3b067f00 | wb_clk_i | wb_rst_i, arst_i |
| 14 | FIFO AXI-Stream (`axis_fifo`) | alexforencich/verilog-axis 48ff7a7e | clk | rst |
| 15 | FIFO AXI-Stream a due clock (`axis_async_fifo`) | come 14 | s_clk, m_clk | s_rst, m_rst |
| 16 | Switch AXI-Stream (`axis_switch`) | come 14 | clk | rst |
| 17 | MAC Ethernet 1G (`eth_mac_1g`) | alexforencich/verilog-ethernet 77320a94 | rx_clk, tx_clk | rx_rst, tx_rst |
| 18 | FIFO bidirezionale a due clock (`async_bidir_fifo`) | dpretet/async_fifo 606b27eb | a_clk, b_clk | a_rst_n, b_rst_n (bassi) |
| 19 | Crossbar AXI (`axixbar`) | ZipCPU/wb2axip 2e8d3bc2 | S_AXI_ACLK | S_AXI_ARESETN (basso) |
| 20 | DMA AXI (`axidma`) | come 19 | S_AXI_ACLK | S_AXI_ARESETN (basso) |
| 21 | FIFO a due clock (`cc_cdc_fifo_gray`), SystemVerilog | pulp-platform/common_cells 1adcbe93 | src_clk_i, dst_clk_i | src_rst_ni, dst_rst_ni (bassi) |
| 22 | Arbitro (`cc_rr_arb_tree`), SystemVerilog | come 21 | clk_i | rst_ni (basso) |

VeeR EL2 è scaricato ma escluso prima di provarlo: i sorgenti si generano con uno script di configurazione.

**B. Tutti i moduli, uno per uno.** Regola meccanica, senza scelta a mano: ogni modulo definito nelle cartelle dei
sorgenti dei 19 archivi (non banchi di prova né modelli di simulazione) diventa a sua volta il top, con i parametri di
default, se Verilator lo compila e se ha almeno un registro. Le cartelle prese per ogni archivio si scrivono in
`chip.tsv` prima di convertire. Clock = porte usate su un fronte (dopo aver seguito i fili) e non reset. Reset = porte
larghe 1 bit con `rst`, `reset` o `clear` come pezzo del nome (mai `burst`, `first`, `strb`) o chiamate `res`. Il
verso del reset non si indovina: si prova **solo con Verilator** nei due versi e si tiene quello con più stati
diversi. Gli altri ingressi a caso. Un modulo uguale in due archivi conta una volta. Semi 1, 2; 1000 tick (200 se ha
una memoria oltre 4.096 parole). Un caso che supera 5 minuti è "troppo lento", contato a parte. Convertitore di oggi e
"radice".

**Criterio:** con "radice" 0 *diversi* fra chip e moduli; nessuno che oggi passa e con "radice" si ferma; **almeno 30
moduli che passano, di cui almeno 3 a due clock**. Sotto quel numero l'esito è "forme riuscite, codice vero non
misurato abbastanza". I guasti 2 e 3 di 5.1 si rifanno anche qui, sui primi 10 moduli in ordine di nome che passano e
in cui il guasto cambia **il valore iniziale o il verso di un registro che resta nel `.fnx`** (con valori iniziali e
di reset tutti 0 nessun ingresso può vederlo): almeno 5 su 10 devono dare *diverso*, se no gli ingressi non bastano e
si cambiano. Per i 22 chip interi non c'è un minimo: si riportano quanti passano, quanti si fermano e **per quale
forma**. Quel conto ordinato è il risultato più utile per il lavoro dopo. Se un caso è *diverso* si trova la causa e
si scrive di chi è: se è nostra si corregge, e si rifanno i casi che toccano quella parte e tutto il resto una volta
alla fine; se è di circt-verilog conta comunque come *diverso* e il criterio non è raggiunto. Si scrive anche la
grandezza del `.fnx` (operazioni e registri) oggi e con "radice", per vedere se la strada costa velocità.

**In più, dopo la prima corsa e contato a parte:** si prova a far passare le forme che fermano più chip, dalla più
facile. La prima candidata è il filo assegnato a pezzi (`assign w[3:0] = …; assign w[7:4] = …`, 10 chip su 22): gli
stessi file con `logic` al posto di `wire` passano già (4 su 4), quindi basta riscrivere il filo come segnale nel
formato intermedio, se i pezzi non si sovrappongono. Tetto: 3 ore. Non cambia l'esito della prova.

### 5.4 Esito
- **Riesce:** 5.1, 5.2 e 5.3 tutti veri. Si propone a Mirco l'innesto nel convertitore vero.
- **Forme riuscite, codice vero non misurato abbastanza:** 5.1 e 5.2 veri, 0 *diversi* in 5.3, ma meno di 30 moduli.
- **Riesce in parte:** 5.1 vero, con regressioni o chip diversi che restano dopo le correzioni: si dice quali.
- **Non riesce:** 5.1 falso. Si passa alla sezione 7.

## 6. Lavori, stime e dove girano

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Modulo `radice.py` (passi 1-5, 7-9) | 4 h | la sonda c'è già (circa 250 righe); va riscritta con un lettore del formato intermedio che si ferma su ogni riga non riconosciuta |
| Nomi leggibili (passo 6) | 2 h | due alberi da abbinare; generate, array di istanze, nomi con escape |
| Innesto sulla copia e test | 1,5 h | 5 funzioni sostituite; i test sono quelli di N5 |
| Banco: copia con generate, nomi con escape, registri ricomposti, reset e istruzioni nuovi; runtime di Verilator compilato una volta | 3 h | i revisori hanno provato già due dei cambi; il resto è sul confronto, che deve essere giusto prima di tutto |
| Elenchi dei file dei 22 chip e programma che prende i moduli uno per uno | 1,5 h | meccanico; le cartelle hanno strutture diverse |
| Misure 5.1-5.3, con le correzioni che ne escono | 5 h | circa 1 h di attesa per una corsa intera; dopo una correzione si rifanno solo i casi toccati, tutto una volta alla fine |
| Forme in più (tetto) | 3 h | fili a pezzi e, se resta tempo, la seconda della lista |
| Revisione finale (gstack e revisore esterno, 2-4 giri) e risultati | 4 h | N5 ha avuto bisogno di molti giri sulla stessa materia |

Totale circa 24 ore di lavoro (STIMATO; erano 15 prima delle revisioni, che hanno aggiunto il banco, i moduli uno per
uno e le forme in più).

**Dove gira.** Costo di un caso piccolo MISURATO qui (4 processori): conversione 0,8 s, due modelli Verilator 13,5 s,
corsa 0,02 s. Quasi tutto il tempo è ricompilare ogni volta il runtime di Verilator, uguale per tutti: compilato una
volta, un caso scende a circa 3-4 s (STIMATO).

| Prova | Durata qui | Si divide? | Su GitHub (macchine gratuite) | Scelta |
| --- | --- | --- | --- | --- |
| 5.1, circa 60 file × (oggi, radice, 8 guasti) | 10 min | sì, per file | installazione strumenti circa 5 min per macchina (MISURATO qui 4 min 54 s): più lento | qui |
| 5.2 controesempi e test (circa 200 file) | 10-15 min | sì | nessun guadagno | qui |
| 5.2 prova a caso, 2.200 casi | 30-40 min in sottofondo | sì, per caso | 8 macchine: 5 min più circa 5 di installazione (STIMATO), e ogni correzione vuole un push | qui |
| 5.3 A, 22 chip | 15-30 min; i più grandi qualche minuto l'uno | sì, per chip | memoria uguale (16 GB) | qui |
| 5.3 B, 400-500 moduli (STIMATO, conto sui testi) × 2 convertitori | 15-25 min | sì, per modulo | nessun guadagno | qui |

La memoria basta: 13 GB liberi, 4 lavori insieme (Ibex e CV32E40P da soli se serve). I risultati sono "passa o non
passa" e non dipendono dalla macchina. **Scelta: tutto in questo contenitore.** Se la prova a caso qui supera 90
minuti si propone GitHub a Mirco (un workflow che parte solo per `lab/rtl-fpga/traduttore-radice/`, macchine standard
gratuite, risultati letti dalle righe stampate, un caso uguale controllato nei due posti): serve il suo sì.

## 7. Piano B

In ordine, dal meno caro. Si passa al successivo solo se una misura dice che il precedente non regge.

| Piano | Cosa | Stima | Toglie la causa? | Rischio |
| --- | --- | --- | --- | --- |
| B1 | "radice" vale per i valori iniziali, ma un passo di circt spezzato si comporta diversamente su qualche chip: per quel passo si rifà la trasformazione nel nostro convertitore | 1-3 g | sì | più codice nostro |
| B2 | un solo lettore, **Yosys** non modificato con il lettore slang, e nostro lettore dalla sua netlist a FNX-IR (voce F della fase 1, `PIANO-v4.md`) | 7-14 g (stima già nel piano) | in parte: Yosys resta un lettore diverso da Verilator; ha un attributo per il valore iniziale (`init`), ma un registro senza valore iniziale resta X e va ancora portato a 0 | si rifanno tutte le prove di N5; memorie e più clock da riscrivere; il SystemVerilog si legge con un'aggiunta esterna |
| B3 | un solo lettore, **Verilator** stesso: il suo albero (`--json-only`) → FNX-IR. È il lettore del riferimento, quindi M2 e M3 spariscono | 12-20 g | sì per la lettura; i processi `always` li dobbiamo tradurre noi | il formato dell'albero cambia fra versioni; più codice nostro degli altri |

Tutte STIMATE, nessuna costruita qui. B2 usa lo stesso lettore di SystemVerilog (slang) di circt-verilog: gli errori
di slang resterebbero.

## 8. Cosa si consegna
- `lab/rtl-fpga/traduttore-radice/`: codice, script delle misure, file delle forme, risultati.
- `docs/rtl-fpga/traduttore-radice/RISULTATI.md` con la tabella passa / fermato / diverso, i motivi delle fermate e
  cosa resta fuori; rapporti delle revisioni in `gstack/`.

## 9. Revisioni del piano
| Giro | gstack `plan-eng-review` | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | `gstack/01`: 2 critici, 6 alti, 5 medi, 2 bassi | `gstack/02`: 1 critico, 4 alti, 6 medi, 1 basso | non pulito; la strada regge, corretti criterio, banco, tipi composti, secondo `llhd-deseq`, testo unico, maschera X, reset, stima |
| 2 | `gstack/03`: 0 critici, 2 alti, 6 medi, 4 bassi | `gstack/04`: 1 critico, 2 alti, 4 medi, 3 bassi | non pulito; corretti il verso letto solo al primo giro, l'ordine dei passi, il criterio dei chip (moduli uno per uno), la fermata sulle `z`; **tolta la maschera X**, perché la causa era `full_case` (misura in cima) |
| 3 | `gstack/05`: 0 critici, 1 alto, 1 medio, 1 basso | `gstack/06`: 0 critici, 1 alto, 0 medi, 2 bassi | non pulito; nessun nuovo errore silenzioso nella strada. Corretti: verso letto una volta dal formato del passo 2, tolta la regola "mai letti", stato confrontato prima del primo fronte, un seme con il reset spento all'inizio, verso dei reset misurato con Verilator |
| 4 | `gstack/07`: 0 critici, 2 alti, 3 medi, 2 bassi | `gstack/08`: 1 critico, 1 alto, 2 medi, 1 basso | non pulito; il critico è una 16ª forma silenziosa che c'è anche oggi. Corretti: passo di circt tolto, tabella del verso letta dopo l'espansione delle funzioni, regole separate dall'ordine dei passi, registri mancanti misurati, guasti solo dove cambiano il `.fnx`, `full_case` tenuto solo se dimostrato |
| 5 | `gstack/09`: **pulito**, 2 bassi | `gstack/10`: 1 critico, 1 basso | **non pulito**: il critico è la 17ª forma, che c'è anche oggi. Corretti nel testo il critico e i 3 bassi; la correzione **non è ancora stata riletta** |

**Stato: 5 giri, l'ultimo non pulito.** Per la regola di Mirco ci si ferma qui e si chiede a lui come andare avanti.

Scelte fatte da Claude su punti aperti dei revisori, da rivedere: la Modifica 1 resta (serve per le variabili mai
scritte); registri struct e array packed si fermano in questa prova; nessun secondo tentativo automatico senza la
definizione `VERILATOR`, perché rimetterebbe due testi diversi; minimo di 30 moduli.
