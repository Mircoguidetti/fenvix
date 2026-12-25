# G1-G2: generatore del guscio dal FNX-IR e ricerca dei nomi in C++ (22/12/2026)

Piano: `docs/rtl-fpga/PIANO-v4.md` fase 5, r. 474 ("G1-G2: generatore del guscio dal FNX-IR, DPI-C sopra
`libmotore.so`, ricerca dei nomi in C++", 11-17 h) e `docs/rtl-fpga/testbench-clienti/STIMA.md` §3 (G1 8-12 h, G2
3-5 h). Tutto in questa cartella; motore, compilatore, convertitore, G0 e N5 usati da fuori, nessun loro file cambiato.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** la ricerca dei nomi in C++ contro Python (elenco, letture, scritture di ingressi e
  registri) su 5 programmi, con una versione rotta apposta che la prova prende; il guscio generato contro il chip
  simulato da Verilator, ciclo per ciclo, sul chip di prova con porte fino a 200 bit (anche 2 istanze e il programma
  diviso su 2 FPGA), su un chip con porte `signed` e un'uscita costante, e su PicoRV32 fino alla fine del firmware con
  i banchi di G0 (anche quello UVM), anche con il programma diviso su 2 FPGA (91 scambi); tre gusci rotti apposta (bit
  sbagliato, uscite in ritardo, file `.fnxm` sbagliato) e un guscio senza segno che le prove prendono; i valori X e Z e
  i bit sopra la larghezza sulle porte di ingresso, chiamando da C++ la funzione DPI-C generata (con due copie rotte di
  `guscio_comune.cpp` che la prova prende); nomi ambigui (`a.b` e `a/b`), un ingresso e un registro con lo stesso
  nome, nomi di registro con caratteri speciali e un `.fnxm` in una cartella con spazio e virgolette; porte alla
  vecchia maniera (anche con il segno solo in `reg signed`), intervalli crescenti e spostati, porte con un tipo con
  nome (typedef, anche in un package e uno dentro l'altro, enum, parametro di tipo), porte `[0:0]`, il valore delle
  uscite al tempo 0 (con un guscio senza valore iniziale che la prova prende) e un'uscita a registro scritta da fuori
  (il guscio si ferma); quello che il convertitore accetta ma dice che va diverso (una scrittura in memoria con un
  indice più largo, un'asserzione concorrente nel chip) ferma `genera.py`, e così un bit di un vettore scelto con un
  indice che può uscire e i `unique`/`priority`, che il convertitore accetta senza dirlo; le macro che il chip prova
  con `ifdef`: un banco (o un file compilato prima) che ne cambia una ferma il guscio con il nome della macro, e i
  casi normali (header comune al banco, `ifdef VERILATOR`, `undef` del chip) danno le righe del chip (7 chip di prova,
  giri 18-22); un chip di più file con una macro fra i file, un sotto-modulo con una precisione del tempo più fine
  (nello stesso file e in due file) e un header in un'altra cartella dato con `-I` danno le righe del chip (revisione
  da capo, 23/12); dal giro 23 lo stato del tempo e delle macro che il chip lascia ai file prima e dopo si misura con
  Verilator e delle sonde, e i chip di prova con `timescale in fondo, file di soli `define con un `timescale,
  `resetall, `timeprecision in un sotto-modulo, `begin_keywords, include nella cartella di lavoro e valore di serie
  in un header danno le righe del chip (o fermano il guscio quando il banco cambia la macro); dal giro 24 anche un
  sotto-modulo che prende il `timescale del file prima, `undefineall (in mezzo e in fondo), `resetall con un
  `unconnected_drive di un file prima e `ifdef VERILATOR_TIMING; dal giro 26 le macro del banco che cambiano il chip
  si misurano con il preprocessore di Verilator (un file prima e un `+define+` per nome), e 10 chip di prova nuovi
  (nomi di `ifdef` scritti in forme strane, guardie, header letto solo in un ramo, `undef` in una macro, `+define+` che
  vince sul `define del chip), più 12 nel giro 27 (guardie di un altro header, tre nomi insieme, nomi incollati, macro
  lasciate ai file dopo, `undef` in fondo a un chip di due file, `__LINE__`, macro di Verilator), più 12 nel giro 28 (18 casi)
  (dichiarazioni fuori dai moduli, `ifdef` su una macro con argomenti, `define nel corpo di una macro, macro di
  Verilator tolte con `-U` e `--no-timing`, direttiva dopo `endmodule`, macro lasciate al banco dopo, modulo con lo
  stesso nome), dal giro 30 anche package con il suo `timescale`, direttive dopo un'etichetta, `bind` del banco nel
  chip e nei suoi sotto-moduli (collegati o no), letture gerarchiche e parametri del chip cambiati dal banco, e la
  prova a caso `fuzz_env.py` (sezione "Prova a caso dell'ambiente"); dal giro 35 il guscio ripete le direttive del chip e
  confronta il testo delle sue macro (163 casi fissi in `cases/`, sezioni "Giro 35"-"Giro 44"; girano su GitHub Actions con `prova_casi.sh`): tutti questi casi
  danno le righe del chip o fermano il guscio. Tutto rifatto da zero da `rifai_g12.sh` (sezione "Rifatto da zero").
- **NON verificato:** il guscio in un simulatore a 4 stati (VCS, Xcelium, Questa, xsim): Verilator è a 2 stati, quindi
  il ramo dei valori X e Z è provato solo chiamando la funzione DPI-C da C++ (`prove/prova_x.cpp`), non da un
  simulatore che passa X davvero; in un simulatore che fa girare un fronte del clock al tempo 0 prima degli `initial`
  il guscio si ferma con un messaggio ("fronte prima che il guscio sia aperto") invece di andare avanti; prima del
  primo fronte le uscite a registro valgono il valore iniziale del registro nel FNX-IR (dato già nella dichiarazione
  della porta, quindi anche al tempo 0: `prova_vecchio.sh`), dove il chip senza valore iniziale in un simulatore a 4
  stati darebbe X; la scrittura delle memorie (non
  si può fare da fuori, sotto); un registro con il
  padrone su un posto di arrivo dello scambio (PicoRV32 su 2 FPGA ha 91 scambi, ma nessun padrone di registro è un
  posto di arrivo: il ramo "registro letto dalla fotografia" di `nomi.cpp` non è mai stato eseguito con un caso vero,
  e con questo compilatore non si può, perché gli arrivi dello scambio sono solo posti di ingressi `x:NOME`,
  `compila_fpga.py`, revisore esterno del giro 2; in `nomi.cpp` le voci di tipo uscita si leggono dalla fotografia, e
  quel ramo è provato da `prova_nomi.py`, ma il guscio legge le sue uscite come registri, dal padrone); chip con più
  clock o reset asincrono (fuori da G1, sotto); porte struct impacchettate e array a più dimensioni (il
  convertitore si ferma prima con un messaggio, "di tipo !hw.struct<...> non supportato": revisore gstack del giro 4);
  `force` su un'uscita a registro è provato solo a mano (si ferma come la scrittura gerarchica,
  `/home/claude/agw/forza`), non in `rifai_g12.sh` (`force` su un'uscita costante invece sì, `banco/tb_pos.sv`);
  `force` e poi `release` su un'uscita che nel chip è un filo (`assign q = r`): il guscio, dove l'uscita è un
  registro, tiene il valore forzato fino al fronte dopo e poi si ferma, dove il chip torna subito al valore del filo e
  va avanti (revisore esterno del giro 4, BASSO: mai un valore sbagliato oltre il fronte, ma una fermata dove il chip
  va); `` `define `` dati al simulatore: `genera.py` non passa `-D` al convertitore, quindi un chip la cui logica
  cambia con un `define` va convertito con il `define` già scritto nel sorgente (revisore esterno del giro 4, aperto;
  dal giro 18 un banco che definisce una macro controllata dal chip ferma il guscio alla compilazione, vedi sotto; un
  `define` senza `ifdef` cambiato da `+define+` invece no: in Verilator vince la riga di comando, e per quel banco
  serve il chip vero, revisori del giro 19, aperto). Al tempo 0
  l'ordine fra gli `initial` del banco e quello del guscio non è fissato dallo standard. Dal giro 34 quello che le uscite
  fanno al tempo 0 si misura facendo girare il chip da solo in Verilator (`time_zero` in `genera.py`): un'uscita che
  cambia al tempo 0 cambia anche nel guscio, una che ha già il valore ce l'ha anche nel guscio
  (`chip/time_zero.sv`, `chip/initial_outputs.v`).
- **Dove ho cercato prima di scrivere:** il guscio a mano di G0 (`g0-u0/guscio/`), il guscio di prova di N5
  (`n5-clock/guscio/guscio.py`: campiona e rigioca in Python, non chiama il motore, quindi non è un guscio da
  generare ma la regola dei tempi per G3/U6), l'interfaccia C del motore (`fase2/modello/motore.cpp`, `extern "C"`),
  il formato `.fnxm` (`fase2/modello/esporta.py`), FNX-IR v0 e v2 (`docs/rtl-fpga/contratti/`). Nessun generatore del
  guscio dal FNX-IR esisteva nel repository: `grep -rl DPI-C` in `lab/rtl-fpga` trova i gusci a mano di G0 e U0, la
  prova di slang di `mercato/guscio-slang/` (un modulo di 4 righe) e `g0-u0/agenti/genera.py`, che scrive il guscio
  a mano di PicoRV32 ripetuto N volte (porte fisse, sopra `guscio_multi.cpp`), non un guscio generato da un FNX-IR.

## Risultato in breve

Sì, G1 e G2 funzionano sui chip con un clock e senza reset asincrono (un blocco con più di un fronte ferma
`genera.py`, come gli avvisi del convertitore: sotto): il guscio generato dà le stesse uscite del chip simulato da Verilator a
ogni ciclo, anche con porte oltre 64 bit e con porte `signed`, e PicoRV32 dietro il guscio generato finisce il firmware
con il banco UVM di G0 (UVM_ERROR 0, stessa impronta del chip); con il programma diviso su 2 FPGA lo stesso, con il
banco della traccia (il banco UVM è stato fatto girare solo su 1 FPGA). Il guscio
generato riproduce 13 uscite su 18 di PicoRV32 (quello a mano di G0: 6): con il convertitore di oggi (dopo i commit 47210950 e
5b6af70b di N5) 10 registri e 3 costanti (`pcpi_insn`, `eoi`, `trace_data`); con quello di prima (fino a 2f214d97) 11 registri e 2
costanti.
Le altre 5 (`mem_la_*`) non sono registri (logica fra registri e porta), sono G3 e restano a X.

Una dipendenza vera trovata: **scrivere una memoria da fuori non si può** senza una funzione in più nel motore
(sotto). Serve per `uvm_hdl_deposit` su una memoria e per caricare una memoria del chip dal banco (U3).

## Cosa c'è

| File | Cosa fa |
| --- | --- |
| `nomi.cpp`, `nomi.h` | G2: legge le sezioni dei nomi del `.fnxm` (IN, REG, OUT, MEM, SCAMBI) e dà per ogni nome i posti (core, registro); legge e scrive lo stato con le funzioni C del motore. Regole in testa al file |
| `guscio_comune.cpp`, `.h` | G1, parte comune: apre un'istanza (motore + nomi), controlla lo sha256 del `.fnxm`, a ogni fronte scrive gli ingressi, fa un Vcycle, legge le uscite; X e Z contati (o fermata con `+FNXG_X_FERMA`) |
| `genera.py` | G1: chip (Verilog o `.fnx`) -> `.fnxm`, `guscio_TOP.sv` (stesso nome e porte del chip), `guscio_TOP.cpp` (DPI-C del chip), resoconto |
| `programma.py` | dal FNX-IR al `.fnxm` con compilatore e motore della fase 2 (stessa strada di `prepara_pico.py` di G0) |
| `chip/largo.v`, `chip/gerarchia.v`, `chip/segno.v`, `chip/vecchio.v`, `chip/tipi.v`, `chip/pos.v`, `chip/bl.v`, `chip/bl_corpo.v`, `chip/bl_sempre.v`, `chip/bl_ombra.v`, `chip/bl_funzione.sv`, `chip/bl_xref.sv`, `chip/ar.v`, `chip/ar_xref.v`, `chip/mem_fuori.v`, `chip/sva.sv`, `chip/bit_fuori.v`, `chip/unico.sv`, `chip/bit_dentro.v`, `chip/tagliato.v`, `chip/caso_pieno.v`, `chip/reset_ni.v`, `chip/reset_axi.v`, `chip/reset_lungo.v`, `chip/reset_quattro.v`, `chip/timer.v`, `chip/trappola.v`, `chip/scala.v`, `chip/unita.sv`, `chip/spinta.v`, `chip/registro_fisso.v`, `chip/stella_spazio.v`, `chip/unita_dentro.sv`, `chip/attributo_include/`, `chip/attributo_tre.v`, `chip/unico_tutti.sv`, `chip/generato.v` | chip di prova nostri: porte di 1-200 bit e memoria da 130 bit; nomi con il percorso; porte `signed`, un'uscita costante e una porta chiamata `g`; porte alla vecchia maniera; porte con un tipo con nome; porte in un altro ordine e un registro che il convertitore fa costante; un'uscita scritta con `=` (anche con il fronte nel corpo del blocco) e una variabile locale con il nome della porta; un'uscita scritta da una funzione e una scritta con il nome gerarchico (`bl.q = s`); un reset asincrono interno (anche con `ar.clk`, `ar.rst`); una memoria scritta con un indice più largo (avviso H6 del convertitore); un'asserzione concorrente nel chip; un bit di un vettore letto e scritto con un indice che può uscire; un `unique case`; indici variabili che non possono uscire; un indice già tagliato da Verilator; `(* full_case *)`; un reset `rst_ni`; un reset AXI `aresetn` con un secondo reset di verso opposto; registri in un `generate` |
| `prova_nomi.py` | prova di G2 (sotto) |
| `prova_largo.sh`, `prova_largo_piu.sh`, `banco/tb_largo.sv`, `banco/tb_largo2.sv` | prove di G1 sul chip di prova |
| `prova_segno.sh`, `banco/tb_segno.sv`, `banco/tb_strano.sv`, `banco/tb_amb.sv` | segno delle porte, uscita costante, porta `g`, nomi con caratteri speciali, registri `a.b` e `a/b` dietro il guscio (G1) |
| `prova_vecchio.sh`, `banco/tb_vecchio.sv`, `banco/tb_tipi.sv`, `banco/tb_scrivi.sv`, `banco/tb_pos.sv`, `banco/tb_bl.sv`, `banco/tb_scala.sv`, `banco/tb_unita.sv`, `banco/tb_spinta.sv`, `banco/tb_registro.sv`, `banco/tb_stella_spazio.sv`, `chip/macro_banco.v`, `chip/macro_verilator.v`, `chip/macro_serie.v`, `chip/macro_dentro.v`, `chip/macro_corpo.v`, `chip/macro_header/`, `chip/macro_tolta.v`, `banco/tb_macro_*.sv`, `banco/prima_macro_header_tolta.sv`, `banco/prima_macro_tolta.sv` (giri 18-22: le macro che il chip prova con `ifdef`) | porte alla vecchia maniera, intervalli `[0:7]` e `[8:1]`, segno solo in `reg signed`, valore iniziale al tempo 0 e 1, tipi con nome, `[0:0]`, uscita a registro scritta da fuori, porte collegate per posizione, uscita costante forzata da fuori, uscita scritta al tempo 0, uscita scritta con `=` che fa da clock (G1) |
| `prova_x.sh`, `prove/prova_x.cpp` | X, Z e bit sopra la larghezza sulle porte di ingresso, chiamando da C++ la funzione DPI-C generata (G1) |
| `prova_pico.sh`, `banco/tb_pico_porte.sv`, `esadecimale.py` | prova di G1 su PicoRV32 con i banchi di G0 |
| `prova_semi.py`, `risultati/semi.txt` | quante volte il confronto a ingressi a caso prende un guasto noto, cambiando il seme |
| `directives.py` | le direttive e le macro del chip ripetute nel guscio, e la prova con il preprocessore (giro 35) |
| `prova_casi.sh`, `cases/round35/`, `cases/round36/`, `cases/round37/`, `cases/round38/`, `cases/round39/`, `cases/round40/`, `cases/round41/` | casi fissi delle direttive, delle macro, delle netlist e delle uscite al tempo 0 (giri 35-41) |
| `prova_lettore.py`, `cases/lettore_safe.txt` | errori messi apposta nel lettore delle direttive (giri 35 e 36) |
| `rifai_g12.sh` | tutte le prove da una cartella nuova |

## Come funziona il guscio generato

- Il modulo SV ha lo stesso nome del chip, le stesse porte con le stesse larghezze e lo stesso segno; ogni istanza apre
  il suo modello del motore (`chandle fnx_g`; i nomi che cominciano con `fnx_` sono vietati alle porte), quindi due
  istanze dello stesso chip hanno due stati (provato).
- Il segno delle porte non è nel FNX-IR: `genera.py` lo legge dal sorgente con Verilator (`--json-only`, usato così com'è,
  la stessa strada di `n5-clock/fnxir2/forme_negedge.py`). Con il solo `.fnx` si ferma, a meno di `--nessun-segno`, che toglie
  anche gli intervalli del sorgente (tutte le porte `[w-1:0]`) e l'ordine (clock, ingressi, uscite). Il
  segno conta quando il banco collega un'uscita a un filo più largo (estensione con il segno della porta): provato con
  `chip/segno.v`, dove il guscio senza segno dà una traccia diversa dalla riga 1.
- Nomi e percorsi scritti nel C++ e nel SV generati passano da `testo_c` (ogni byte fuori da `[A-Za-z0-9_./$:-]` in
  ottale); il nome del chip e delle porte deve essere un identificatore semplice, se no `genera.py` si ferma.
- Ingressi, uscite e stato (registri e memorie) hanno tre elenchi di nomi separati in `nomi.cpp`
  (`fnxn_trova_in`, `fnxn_trova_out`, `fnxn_trova`), come nel FNX-IR: un ingresso, un'uscita e un registro possono
  avere lo stesso nome, qualunque sia. Il guscio cerca i nomi esatti (`fnxn_trova_esatto`, senza cambiare `.` in
  `/`), quindi un chip con i registri `a.b` e `a/b` si apre (provato).
- Segno e intervallo di ogni porta (`[0:7]`, `[8:1]`, anche `[0:0]`) si leggono dal sorgente, anche per le porte alla
  vecchia maniera (`output [7:0] q; reg [7:0] q;`) e per i tipi con nome: `genera.py` segue il tipo (typedef, enum,
  parametro di tipo) fino a quello che ha l'intervallo. Le uscite a registro hanno il valore iniziale nella
  dichiarazione della porta; l'`initial` del guscio non le riscrive, controlla che valgano il valore iniziale del
  registro nel motore e si ferma se no: una scrittura del banco al tempo 0 lo ferma invece di essere cancellata (se il
  banco scrive dopo l'`initial` del guscio, la ferma il controllo del primo fronte; revisore esterno del giro 5).
- A ogni fronte, prima del Vcycle, il guscio controlla che ogni uscita a registro abbia ancora il valore che le ha
  dato: se il banco l'ha scritta da fuori (`dut.q = ...`, `force`), il registro vero è nel motore e il guscio non lo
  sa cambiare, quindi si ferma ("l'uscita q e' stata scritta da fuori") invece di andare avanti con valori diversi dal
  chip. Il banco vede il valore scritto fino a quel fronte, come nel chip; un'altra uscita che nel chip è lo stesso
  registro (`assign q2 = q1`) invece resta al valore di prima fino al fronte, poi il guscio si ferma (revisore esterno
  del giro 5, BASSO). Lo stesso controllo vale per le uscite costanti; un'uscita costante che nel chip è un filo
  (`assign k = 8'h5a`) con `force` e `release` fra due fronti prima del giro 4 dava la stessa traccia del chip, ora
  ferma il guscio al fronte dopo (revisore gstack del giro 5, BASSO: con un messaggio, scritto qui).
- A ogni fronte di salita del clock: valori delle porte di ingresso (presi prima delle `<=` dello stesso istante, come
  G0) -> parole da 16 bit -> motore (in tutti i posti di ogni parola) -> Vcycle -> uscite `<=`, o `=` per le uscite
  che nel chip cambiano con `=` in un processo svegliato da un fronte (`uscite_bloccanti` in `genera.py`, dall'albero
  di Verilator): un `always` o un `initial` con un fronte in qualunque punto, nella lista di sensibilità o nel corpo
  (`always begin @(posedge clk); q = ...`, `initial forever @(posedge clk) q = ...`; revisori del giro 6), con le
  variabili riconosciute per indirizzo e non per nome (una variabile locale che si chiama come la porta non conta).
  Conta ogni scrittura che non è il bersaglio di un `<=` (gli accessi WR e RW dei riferimenti a una variabile, per nome
  o per nome gerarchico, VARREF e VARXREF, come il convertitore): `=`, l'argomento `output` o `ref` di una funzione o
  di un task, `++`, `+=`, `bl.q = s` (revisori gstack dei giri 7 e 8, `chip/bl_funzione.sv`, `chip/bl_xref.sv`).
  Una funzione o un task che scrive variabili del modulo dal suo corpo, o un task che aspetta un fronte o un tempo,
  fermano `genera.py`. Così chi usa l'uscita come clock (un'altra istanza, un `@(posedge q)` del banco) vede il valore
  nello stesso punto del passo del chip (`chip/bl.v`, `bl_corpo.v`, `bl_sempre.v`, `bl_ombra.v`, `bl_funzione.sv`,
  `banco/tb_bl.sv`). Un banco che legge l'uscita con un processo svegliato dallo stesso fronte del clock (`s2 = q` in un
  `always @(posedge clk)`) è in corsa con il chip: con il fronte nel corpo del blocco (`bl_corpo.v`, `bl_sempre.v`)
  Verilator dà un valore nel chip e un altro nel guscio (revisore gstack del giro 7, MEDIO, scritto qui: lo standard
  non fissa l'ordine, IEEE 1800 §4.7).
  `uscite_bloccanti` segue anche `assign porta = var` e la porta di un'istanza (`.y(porta)`), ma oggi il convertitore
  ferma prima con un messaggio i chip che scrivono così un'uscita con `=` (revisori del giro 6), quindi nessuna prova
  passa di lì. Con il solo `--fnx` non si sa: tutte cambiano con `<=`, e il resoconto e il modulo lo scrivono; un'uscita
  collegata attraverso un'espressione (`assign q = {a, b}` con `a` scritta con `=`) non è seguita. Un'uscita scritta con
  `=` e ripresa come ingresso dello stesso chip (`.d(q)`) nel chip in Verilator dà a chi la legge il valore nuovo, nel
  guscio (e nel FNX-IR) quello vecchio, come vuole lo standard per una corsa così (IEEE 1800 §4.7): limite scritto
  qui (revisore esterno del giro 6, aperto). Prima del primo fronte le
  uscite hanno il valore iniziale dei registri.
- Un'uscita è riprodotta solo se nel FNX-IR è un registro (`out NOME %r`: dopo il Vcycle il registro ha il valore dopo
  il fronte, che è quello della porta del chip) o una costante (`out NOME %c` con `%c = const`: nel guscio
  un'uscita `reg` con il valore nella dichiarazione, o da un `initial` se nel chip cambia al tempo 0, controllata a ogni fronte: se il banco la scrive o la forza da
  fuori, il guscio si ferma, perché nel chip può essere un registro che tiene il valore scritto, come `eoi`). Ogni altra uscita è G3: `genera.py` si ferma e le elenca, oppure con `--senza` le lascia a X. PicoRV32:
  `mem_la_read`, `mem_la_write`, `mem_la_addr`, `mem_la_wdata`, `mem_la_wstrb`; costanti, con il convertitore di oggi,
  `pcpi_insn`, `eoi` e `trace_data` (`picorv32.fnx` di `g12r6/pico-2` r. 2297, 2300 e 2302: `out ... %168` con `%168 =
  const 32 #0`, `out trace_data %2137` con `%2137 = const 36 #0`; fino al giro 3 solo le prime due). Nel sorgente `eoi`
  è un registro messo a 0 e cambiato solo con gli interrupt (`picorv32.v` r. 1476, 1512, 1668: IRQ spenti di default);
  `pcpi_insn` riceve `'bx` quando PCPI è spento (r. 1038) e `trace_data` quando la traccia è spenta (r. 1455): il
  convertitore scrive quelle X come 0, quindi il guscio dà 0 dove un simulatore a 4 stati darebbe X. In Verilator (2
  stati) il chip dà 0 anche lui con `--x-assign 0` o con quello di serie (`fast`); con `--x-assign 1` o `unique` dà
  altri valori (revisore esterno del giro 17, BASSO: `assign k = 4'bx01x`, chip `1011` o `0011`, guscio `0010`), ma
  sono bit X, che la regola P1 non conta come bit stretti, e l'impronta `altre` non distingue le costanti da X (revisione gstack del giro 2).
- Il `.fnxm` ha lo sha256 scritto nel modulo generato: un file di un'altra compilazione si ferma con un messaggio
  (provato con il file del programma su 2 FPGA dato al guscio di quello su 1).
- Le porte sono nell'ordine del sorgente (l'albero di Verilator le dà in quell'ordine, anche alla vecchia maniera con
  le dichiarazioni in un altro ordine), quindi il banco può collegarle per nome o per posizione (`banco/tb_pos.sv`).
- Il rapporto del convertitore (revisore esterno del giro 8): il convertitore della fase 1 accetta alcune cose che nel
  motore vanno diverse dal chip in Verilator e lo scrive nel suo rapporto (avvisi H6 e H6-ter: una memoria o un array
  letto o scritto con un indice che può uscire; scartate `verif.*`: asserzioni, `assume` e `cover` concorrenti). Nella
  fase 1 queste differenze le prendeva il confronto con Verilator; dietro il guscio quel confronto non c'è. Prima
  `programma.py` buttava il rapporto e il guscio dava valori diversi in silenzio (memoria di 8 parole con un indice di
  4 bit: chip `a8`, guscio `af`) o un test che doveva fallire passava (asserzione del chip persa). Ora `genera.py` si
  ferma su ogni avviso (tranne "registro senza nome", che non cambia il comportamento) e su ogni scartata `verif.*`,
  `sim.*`, `sv.*` o modulo esterno, e li elenca (`chip/mem_fuori.v`, `chip/sva.sv`); con `--accetta-rapporto` fa il
  guscio e li scrive nel resoconto e in testa al modulo ("ATTENZIONE, accettato"). Così si fermano anche chip che danno
  la stessa traccia del chip (`mw5`, `mw6` del revisore esterno del giro 8, anche con il banco che manda l'indice fuori,
  6 e 7: il perché non l'ho cercato): lì serve `--accetta-rapporto`. PicoRV32 e i nostri chip non hanno avvisi. Con
  `--fnx`, anche insieme a `--verilog`, il rapporto non c'è (il convertitore non passa di lì): il resoconto lo dice, e
  `--accetta-rapporto` con il solo `--fnx` è un errore. `$display`, `$finish` e le asserzioni immediate scritte
  (`assert (...)`) li ferma già il convertitore (provato: "operazione sconosciuta llhd.prb").
- Quello che il convertitore accetta senza dirlo (revisori dei giri 9): G1 lo cerca nell'albero di Verilator
  (`controlla_albero` in `genera.py`) e lo mette con le righe del rapporto, quindi ferma `genera.py` allo stesso modo
  (`--accetta-rapporto` per andare avanti). (a) Un bit o un pezzo di un vettore scelto con un indice variabile che può
  uscire (`d[d[3:0]]`, `v[d[7:4] +: 4]`, `q[d[3:0]] <= en` su 8 bit): fuori misura Verilator taglia l'indice in
  lettura e non scrive, il FNX-IR fa un'altra cosa (revisori: chip `01`, guscio `00`; chip `80`, guscio `00`); il
  convertitore lo lasciava al confronto con Verilator della fase 1 (`fase1/fnxir/FNX-IR.md` r. 181-191). G1 calcola il
  valore più grande e più piccolo dell'indice (costanti, `+`, `-`, `*` e `<<` per una costante, `&`, `?:`; ogni altra
  cosa vale da 0 a 2^larghezza - 1; un indice allargato con il segno, `EXTENDS`, da -2^(w-1), revisore gstack del giro
  10) e si ferma se il pezzo può uscire: un indice che non esce davvero ma che G1 non sa limitare ferma lo stesso. Non
  è completo: un indice che Verilator ha già tagliato nel suo albero (`d[{en, d[6:4]}]`) o il segno nell'indice di una
  memoria non si vedono qui (revisori del giro 10); per questi c'è il confronto a ingressi a caso (sotto). (b) `unique`, `unique0` e `priority` su `case` e `if`, e
  `// synopsys full_case parallel_case`: asserzioni implicite che il chip in Verilator controlla ("Assertion failed")
  e il motore no. Un `unique` o `priority` `case` con `default` e rami tutti costanti e diversi non può fallire e
  non ferma (revisore gstack del giro 10, MEDIO: è la forma che consiglia la guida di stile di lowRISC), e nemmeno senza
  `default` se i rami costanti e diversi sono tutti i valori del selettore (revisore esterno del giro 17, BASSO:
  `chip/unico_tutti.sv`, 4 valori su 2 bit, o un enum di 4 stati su 2 bit). Un enum con meno stati dei valori dei suoi
  bit (3 stati su 2 bit, la forma comune delle macchine a stati) si ferma: con il valore che manca l'asserzione di
  Verilator scatta, e dall'albero non si sa che il registro non lo prende mai; anche `0: 1: 2: 3:` senza larghezza,
  perché Verilator porta il selettore a 32 bit (revisori del giro 18, BASSO: il testo diceva "tutti gli stati di un
  enum"). Fermate prudenti con il messaggio; `casez` e rami
  variabili sì. Gli attributi `(* full_case, parallel_case *)` Verilator non li controlla, ma CIRCT li usa come la
  sintesi (con nessun caso vero prende l'ultimo: revisore esterno del giro 10, chip `00`, guscio `22`). Fino al giro
  14 li prendeva solo il confronto a ingressi a caso, che però non arriva a un caso dietro un indirizzo fisso a 32 bit
  (revisore esterno del giro 15, MEDIO: `chip/registro_fisso.v`, chip `00`, guscio `22`). Dal giro 15 `programma.py`
  dà al convertitore una copia del file senza i nomi `full_case` e `parallel_case` negli attributi (stesse righe e
  colonne, controllato; la copia accanto al file vero, con un nome che comincia con `.fnx_senza_case_`, cancellata
  alla fine, anche con SIGTERM, anche se arriva mentre la copia si scrive o si cancella (revisore gstack del giro 18,
  BASSO: con un chip da 150 MB la copia restava 3 volte su 3, ora 0 su 3; dopo si rimette la maschera dei segnali di
  prima, revisore gstack del giro 19, BASSO: con SIGTERM già bloccato `genera.py` usciva con 143); con SIGKILL resta; così gli `include` relativi trovano gli stessi file, anche `../`): sono indicazioni per la sintesi, che il
  simulatore ignora, e così il motore fa come il simulatore. `chip/caso_pieno.v` e `chip/registro_fisso.v` ora danno
  la traccia del chip; il resoconto dice quanti nomi sono stati tolti. Se un attributo così arriva da un `include` o
  da una macro, `genera.py` si ferma con un messaggio, anche se il file non ne ha di scritti (dal giro 16: prima il
  controllo partiva solo con un attributo nel file, e un `full_case` solo nell'include passava; revisore gstack del giro
  16, MEDIO). `always @(* )` con uno spazio è la lista di sensibilità, non un attributo (revisore esterno del giro 16,
  ALTO: G1 lo prendeva per un attributo fino al primo `*)` del file, e in `chip/stella_spazio.v` toglieva le due
  scritture dei registri; ora dà la traccia del chip). Se senza quei nomi il convertitore si ferma, si converte il
  file vero e il resoconto e il modulo lo dicono con una riga "ATTENZIONE" (la differenza resta possibile, il
  confronto a ingressi a caso la prova): è il caso di PicoRV32, dove `(* full_case *) case (mem_wordsize)` a 2 bit con
  3 voci in un `always @*` per il simulatore è un latch, che il FNX-IR non ha ("operazione sconosciuta llhd.prb"), e
  dove i 26 nomi restano (MISURATO, stesso `.fnxm` di prima, sha256 924658ef...). Il `// synopsys full_case` scritto come commento resta al
  punto (b) qui sopra. Provato su tutti i
  chip dei revisori del giro 9 (fra 7981ade9 e 7453f5fa cambiano 22 chip su 105: quelli fermati in più, fra cui `u1`
  e `z5`, che davano già la traccia del chip; revisore gstack del giro 10) e su
  `chip/bit_fuori.v`, `chip/unico.sv` (fermati) e `chip/bit_dentro.v` (non fermato, traccia uguale al chip).
- Il confronto a ingressi a caso (revisori del giro 10, `confronto_casuale.py`). Il convertitore della fase 1 traduce
  alcune cose in modo diverso da Verilator senza dirlo, e un giro di revisione dopo l'altro ne ha trovate di nuove
  (giri 8, 9, 10). Invece di aggiungere un controllo per ogni caso, `genera.py` con `--verilog` fa ora, prima di
  scrivere il guscio, lo stesso confronto della fase 1 (`fase1/banco/confronto.py`, usato così com'è: due Verilator
  con x-assign 0 e 1, uscite, registri e memorie a ogni fronte) fra il chip e il suo FNX-IR nell'interprete, con
  ingressi a caso. Le corse sono 8000 cicli l'una (2000 fino al giro 13): una con ogni bit a caso al 50% (seme 7) e, se il chip ha ingressi
  di 1 bit con un nome da reset (`rst` o `reset` in qualunque punto del nome: `rst_ni`, `nrst`, `rstb`, `aresetn`,
  `S_AXI_ARESETN`, `HRESETn`, `PRESETn`, `srst`; anche `burst` e `first`, che allora hanno solo qualche corsa in più),
  una corsa per ogni combinazione dei versi di quei reset (fino a 4 reset tutte, cioè 2, 4, 8 o 16 corse; con di più
  tutti alti, tutti bassi e quelle con un solo reset di verso diverso dagli altri), e per ognuna due corse, con i
  reset attivi nei primi 3 cicli e poi nel 2% dei cicli: in tutta la corsa (il chip riparte dal reset circa 160 volte
  in 8000 cicli) e solo nel primo quarto (poi almeno 6000 cicli di fila fuori dal reset). Semi da 8 in su. Con la sola
  corsa con i reset in tutta la corsa il chip non restava mai fuori dal reset più di 264 cicli di fila e un contatore
  che scatta a 300 (un timer, un divisore di baud) con un guasto dopo passava (revisore esterno del giro 13, ALTO: chip
  `00`, guscio `22` al ciclo 304; `chip/reset_lungo.v`, `chip/timer.v`); con la sola corsa con i reset nel primo
  quarto (giro 13) un processore che va in trap con un'istruzione a caso lavorava pochi cicli (PicoRV32 63 invece di
  289) e un guasto dopo pochi cicli di lavoro passava (revisore gstack del giro 14, ALTO: 3 su 8 processori di prova
  fermati, `chip/trappola.v` passava e con un banco normale dava `22` invece di `00` al ciclo 18). Con le due corse si
  fermano tutti e 8, `reset_lungo`, `timer` e `trappola`. Quanto spesso il confronto prende un guasto noto, cambiando
  il seme (`prova_semi.py`, `risultati/semi.txt`, MISURATO): con 2000 cicli `timer` 14 volte su 20, `trappola` 15 su
  20, `reset_lungo` 20 su 20; con 8000 cicli `timer` 10 su 10 e `trappola` 10 su 10. Per questo le corse sono
  passate a 8000 cicli: PicoRV32 costa 130 s invece di 107 (MISURATO, `genera.py` intero). Queste misure sono del giro
  14, quando il guasto di `timer`, `trappola` e `reset_lungo` era un `(* full_case *)` (i chip di b9298e14); dal giro
  15 l'attributo non va più al convertitore e il guasto dei chip dei reset è un bit letto con un indice di 4 bit su 8
  (come `chip/tagliato.v`, quando `d[4]` = 1): si fermano tutti nella corsa attesa, le misure sui semi non sono
  rifatte con il guasto nuovo. Con più di 3 reset le
  combinazioni erano 8 a caso, 6 diverse con 4 reset, e mancava `!rst_ni || !rst_aon_ni || !trst_ni || sw_rst_i`
  (revisore gstack del giro 13, BASSO). Prima si riconoscevano solo i nomi che cominciano con `rst`/`reset` e si facevano due corse, tutti alti e tutti
  bassi: un reset AXI `aresetn`, o due reset di verso opposto (`!rst_ni || sw_rst`), lasciavano il chip in reset e il
  guscio diverso dal chip passava (revisori del giro 12: chip `00`, guscio `22`; `chip/reset_axi.v`). Il verso non si indovina dal nome:
  prima si faceva, e con `rst_ni` (stile lowRISC, attivo basso preso per alto) il chip restava in reset il 98% dei
  cicli e un guasto dopo 7 cicli fuori dal reset passava (revisori del giro 11, ALTO: chip `00`, guscio `22`). Alla
  prima differenza si ferma. Se il chip ha reset, ogni corsa parte con 6 cicli non confrontati con i reset a 0 e poi a
  1 (un reset in tutti e due i versi): senza, nella corsa con il verso sbagliato si confrontavano gli stati prima di
  ogni reset, che nel chip sono X, e PicoRV32 si fermava al ciclo 0 (`cpu_state` a 0 non è nessun caso del suo
  `(* parallel_case, full_case *) case (cpu_state)`: Verilator non fa niente, il FNX-IR prendeva l'ultimo caso e
  metteva `set_mem_do_rdata` a 1; `g12r13/pico`; in PicoRV32 gli attributi restano, vedi sopra). Una differenza che c'è solo prima del primo reset non si vede: un banco che non fa il reset
  all'inizio può vedere il guscio diverso dal chip. Prende tutti gli 11 chip dei revisori del giro 10 (indice con segno `sg2`, `sg3`, `sgw`, `sgm`; indice già
  tagliato `o7`, `o8`, `o10`, `o11`; `full_case` `a5`, `a9`, `a10`: fermati fra il ciclo 0 e il 16; dal giro 15 i tre
  `full_case` non hanno più la differenza: `genera.py` passa, con 1, 2 e 2 nomi tolti e 8000 cicli uguali, MISURATO) e passa sui chip
  normali (PicoRV32: cinque corse da 8000 cicli uguali, 142 registri e 1 memoria; i nostri chip: circa 20-25 s l'uno).
  Il resoconto dice anche, per ogni corsa, quanti bit-ciclo dello stato sono confrontati in modo stretto e quali nomi
  mai, perché X in Verilator (revisore gstack del giro 11, MEDIO). In PicoRV32 (`g14r1`, 8000 cicli): corsa a caso 39%
  e 8 nomi mai stretti, fra cui la memoria `cpuregs`, senza valore iniziale; reset attivi alti (il chip quasi sempre in
  reset) 22% e 72 nomi, e con i reset solo nel primo quarto 39% e 15; reset attivi bassi 43% e 7 nomi, e con i reset
  solo nel primo quarto 46% e 6 nomi: in queste due `cpuregs` è confrontata in modo stretto (nel giro 13, con 2000
  cicli e i reset solo nel primo quarto, non lo era in nessuna corsa). Un chip con registri che la fase 1 non sa nominare (un
  registro in un blocco `generate`, H5) prima si fermava con "danno valori diversi", un messaggio falso (revisore
  gstack del giro 11, MEDIO): ora si confrontano solo le uscite e il resoconto lo dice ("SOLO SULLE USCITE",
  `chip/generato.v`). Prende anche
  `chip/mem_fuori.v` con `--accetta-rapporto` (la scrittura fuori misura che il convertitore dice con l'avviso H6 dà
  davvero una memoria diversa al ciclo 9): per fare il guscio lo stesso servono `--accetta-rapporto` e
  `--senza-confronto`. È una
  prova, non una dimostrazione: una differenza che gli ingressi a caso non toccano in 8000 cicli passa (per esempio
  uno stato raro), e allora resta solo il banco vero dell'utente contro il chip. Un chip che il Verilator della fase 1
  non costruisce (`--no-timing`: il fronte nel corpo del blocco, `bl_corpo.v`, `bl_sempre.v`) ferma `genera.py`;
  `--senza-confronto` fa il guscio lo stesso, scritto nel resoconto e nel modulo ("NON FATTO"). Un reset con un nome
  che non si riconosce riceve solo bit a caso: allora il chip esce dal reset solo per pochi cicli di fila. Un guasto
  che si vede solo più di 3/4 dei cicli dopo l'ultimo reset (6.000 con 8.000 cicli) non si vede, e uno che si vede
  solo dopo un tratto lungo senza reset e con il chip che lavora si vede meno spesso: `--cicli-confronto N` allunga le
  corse. Con
  `--cicli-confronto` sotto 1 `genera.py` si ferma (prima scriveva "1 cicli uguali": revisore gstack del giro 11).
- Limiti scritti nel modulo e in `genera.py`: un clock; nessun parametro (il guscio è per i valori con cui il chip è
  stato convertito; un `#(...)` nell'istanza non si costruisce).
- `timescale`, direttive e `define` del file del chip (revisore esterno del giro 14, ALTO): valgono anche per i file
  compilati dopo (IEEE 1800 §22.5.1, §22.7), quindi un banco senza `timescale` suo compilato dopo il chip prende
  quello del chip, e un suo `ifdef vede le macro del chip. Il guscio non li aveva: con il chip `#5` erano 5 ns e il
  banco faceva 12 cicli, con il guscio 5 ps e 12.000 cicli, senza avvisi. Ora `genera.py` li legge con il
  preprocessore di Verilator (`-E`, gli `include` già dentro; `--dump-defines` per le macro che restano alla fine dei
  file, meno quelle che Verilator ha da solo; con `-Wno-fatal`, così una macro ridefinita non ferma: revisore gstack
  del giro 15, BASSO) e li scrive nel guscio. Dopo il modulo vanno le direttive (`timescale`, `default_nettype`,
  `unconnected_drive`, `resetall`, `celldefine`) e i `timeunit`/`timeprecision` fuori dai moduli, nello stesso
  ordine, e i `define`. In testa vanno il `timescale` e l'`unconnected_drive` che valgono dove comincia il modulo del
  chip, e i `timeunit`/`timeprecision` fuori dai moduli scritti prima: contano anche per le porte del chip (revisore
  esterno del giro 15: `timeunit 1ns;` fuori dal modulo, ALTO, il guscio faceva 12.000 cicli invece di 12;
  `unconnected_drive pull1`, BASSO, un ingresso scollegato valeva 1 nel chip e 0 nel guscio). `chip/scala.v` con
  `banco/tb_scala.sv` compilato dopo dà la stessa riga con il chip e con il guscio ("a 120ns d 61 q 62", 12 cicli);
  lo stesso `chip/unita.sv` con `banco/tb_unita.sv` ("a 120ns d 41 q 42", 12 Vcycle) e `chip/spinta.v` con
  `banco/tb_spinta.sv` ("d 41 q 41"). I moduli si riconoscono dalle parole `module`, `interface`, `package`, `class`
  e simili all'inizio di un'istruzione. Un `timeunit`/`timeprecision` scritto dentro il modulo del chip va dentro il
  modulo del guscio: in Verilator 5.054 vale anche per i moduli compilati dopo senza un tempo loro (V3LinkLevel.cpp;
  revisore gstack del giro 16, ALTO: il guscio faceva 12.000 cicli invece di 12; `chip/unita_dentro.sv` con
  `banco/tb_unita.sv` ora 12 Vcycle). Quelli dentro gli altri moduli dei file del chip non si copiano. Limite: con il solo `--fnx` non ci sono i file del chip e non si leggono (scritto
  nel modulo). Un `define dato al banco (`+define+` o un file compilato prima) che il file del chip controlla con
  `ifdef`, `ifndef` o `elsif` cambierebbe il chip e non il guscio, fatto con le macro che ha `genera.py` (solo quelle
  di Verilator; revisore esterno del giro 18, MEDIO: con `+define+LUNGO` il banco dopo il chip faceva 20 cicli e dopo
  il guscio 5, senza avvisi; lo stesso con un `timescale scelto con `ifdef`). Dal giro 18 il guscio comincia con un
  controllo per queste macro (prese dai file del chip e dai loro `include`, senza commenti): se dove si compila il
  guscio lo stato è diverso da
  quello con cui è fatto, il guscio non compila e l'errore di Verilator ha il nome della macro
  (`FNX_GUSCIO_FERMO_la_macro_LUNGO_e_definita_nel_banco...`). **Da qui fino alla fine del punto è la storia: dal giro 35 tutta
  questa parte (circa 900 righe) è sostituita da `directives.py`, sezione "Giro 35".** Nel giro 19 il controllo era solo per le macro che, con `-D` o
  `-U` una alla volta, cambiavano il testo del chip, e le guardie degli include erano riconosciute anche con un valore:
  così uscivano dal controllo il valore di serie (`ifndef PASSO` / `define PASSO 8'h01`, con `+define+PASSO=8'h05` chip
  `q 45`, guscio `q 41` senza avvisi) e due macro una dentro l'altra (revisori del giro 20, ALTO e MEDIO). Dal giro 20
  si controllano tutte, con la strada "solo le forme già provate": non si controllano solo due forme, ognuna con la sua
  prova. (a) Una macro che il chip definisce o toglie (`define`, `undef`) fuori da ogni `ifdef` prima di provarla:
  da lì il suo stato non dipende dal banco, e un banco compilato prima che include lo stesso header del chip non ferma
  il guscio; se la macro è in un header con la guardia (b) e il banco ha già letto l'header, il chip lo salta: allora il
  guscio controlla che la macro abbia lo stato che l'header le lascia (revisore gstack del giro 21, BASSO: un file
  compilato prima includeva l'header e poi toglieva la macro, chip `q 42`, guscio `q 41`; ora
  `banco/prima_macro_header_tolta.sv` ferma il guscio con `FNX_GUSCIO_FERMO_la_guardia_CFG_MH_VH_e_definita_ma_la_macro_MH_VELOCE...`) (revisori del giro 19, MEDIO; `chip/macro_header/` con `banco/tb_macro_header.sv`, "5 cicli, q 51" con il
  chip e con il guscio). (b) La guardia che copre tutto un header (`ifndef X` / `define X` ... `endif` fino alla fine
  del file), se X non si usa mai come `` `X `` nei file letti: una X usata così è un valore di serie e si controlla
  (revisore esterno del giro 23, MEDIO: `ifndef PASSO` / `define PASSO 8'h01` / `define BASE` / `endif`, con
  `+define+PASSO=8'h05` chip `q 45`, guscio `q 41` senza avvisi; ora `chip/serie_header/` ferma il guscio con il nome
  della macro). Nel giro 23 la regola era "`define X` senza valore", e così il `define CFG_MH_VH 1` di
  `chip/macro_header/` fermava il guscio per sbaglio (revisore gstack del giro 24, MEDIO). Un `` `undefineall `` del
  chip toglie le sue macro ma non quelle della riga di comando: da lì nessuna macro è più fissata dal chip (revisore
  esterno del giro 24, MEDIO: `define VELOCE`, `undefineall`, `ifdef VELOCE`, con `+define+VELOCE` chip `q 42`, guscio
  `q 41`; ora `chip/undefineall.v` ferma il guscio), e un `` `undefineall `` del chip si ripete dopo il guscio
  (`chip/undefineall_coda.v` con `banco/prima_undefineall.sv`: "5 cicli, q 44" con tutti e due). Un `ifdef` sul
  parametro di una macro (`define OPZ(nome, si, no) `ifdef nome ...`) prova un nome che sceglie chi la usa: forma non
  provata, `genera.py` si ferma (`chip/macro_parametro.v`, ora `cases/round44/ifdef_on_call/mr.v`: si confronta; revisore esterno del giro 24, MEDIO, prima controllava
  "nome" e dava chip `q 42`, guscio `q 41`); lo stesso per un nome incollato (`ifdef USA_``n`, `chip/macro_incollata.v`, ora `mp.v`;
  revisori del giro 25, MEDIO) e per ogni `ifdef` il cui nome non si legge da qui. Una guardia che il chip prova anche
  fuori dal suo header (`ifdef GU_CFG_VH` nel chip) non è solo una guardia e si controlla (revisore esterno del giro
  25, MEDIO: con un file prima che include lo stesso header chip `q 42`, guscio `q 41`; ora `chip/guardia_provata/`
  ferma il guscio con il nome della guardia). Dal giro 25, con un `undefineall` in qualsiasi punto dei file (anche in un
  ramo che non si prende o nel corpo di una macro) nessuna macro è fissata dal chip: si controllano tutte quelle provate.
  Anche questa parte delle macro è una regola scritta a mano: dal giro 21 al 25 ogni giro ha trovato un MEDIO dello
  stesso tipo (una forma di `ifdef` che sfuggiva). Per la regola di Mirco il metodo è cambiato nel giro 25: invece di
  aggiungere ogni volta la forma nuova, le forme che il codice non legge con sicurezza (include non seguito, nome
  incollato o parametro, `ifdef` senza un nome semplice) fermano `genera.py` con il motivo. Il giro 26 ha mostrato che
  questo non bastava: la frase del giro 25 "ogni forma ... ferma" era falsa, perché il codice riconosceva le forme con
  le stesse espressioni regolari che sbagliavano (revisori del giro 26, MEDIO: `` `ifdef \ `` con il nome a capo e
  `` `ifdef `SCELTA `` dentro un `define`, un commento `// ... \` dentro una macro, chip `q 42`, guscio `q 41` senza
  avvisi; BASSO: un `` `endif `` dentro una stringa). **Secondo cambio di metodo (giro 26): le macro del banco che
  cambiano il chip si misurano con il preprocessore di Verilator**, non si leggono (`_measured_macros` in `genera.py`).
  Per ogni nome scritto nei file che Verilator legge (anche nei commenti: più nomi, mai meno; PicoRV32 890 nomi), un
  file prima del chip con `` `define NOME FNX_PROBE_VALUE ``: se il testo del chip dopo `verilator -E` cambia, il nome
  si controlla. Poi tutti i nomi definiti insieme, togliendone uno alla volta (due macro una dentro l'altra); se con
  tutti definiti il chip non passa il preprocessore, un livello alla volta. La regola scritta a mano resta e si unisce
  (più macro, mai meno). **Giro 27** (gstack NON PULITO con un ALTO, esterno pulito con 4 MEDI: sempre macro), la misura
  si allarga, sempre misurata: (1) dopo il chip si mette un file sonda che usa ogni macro che il chip lascia alla fine,
  così conta anche una macro del banco che cambia solo quello che il chip lascia ai file dopo (`chip/state_after_chip.v`:
  con `TB_LUNGO` prima, chip "20 cicli, q 53", prima il guscio "5 cicli, q 44", ora fermato); (2) i nomi provati sono
  anche quelli che escono da questa sonda, quindi anche un nome fatto incollando (`` `define SCELTA VEL``OCE ``,
  `chip/pasted_name.v`); (3) una guardia si prova includendo il suo header prima del chip, come fa un banco: conta se
  cambia il testo (`chip/guard_other_header/`, ALTO del giro 27: `` `ifndef A_VH `include "b.vh" `endif ``, chip `q 42`,
  guscio `q 41`; `chip/guard_tested_next_line/`), e non conta per l'header comune (`chip/guard_around_include/`); la
  regola scritta a mano del giro 26 su `` `ifndef X `include `endif `` (quella che ha dato l'ALTO) e quella del giro 25
  sulle guardie provate fuori sono tolte; (4) con tutti i nomi definiti, togliendone uno alla volta, si ripete senza i
  nomi trovati finché non se ne trovano di nuovi (`chip/three_names.v`: `ifdef A `ifdef B `ifndef C`), e se alla fine il
  testo con tutti quelli rimasti è ancora diverso da quello senza nessuno `genera.py` si ferma (forma non provata); (5)
  `--dump-defines` con più file stampa un elenco dopo ogni file: si prende l'ultimo (`chip/undef_last_file/`: un
  `` `undef `` in fondo al secondo file, chip "20 cicli", prima il guscio "5 cicli"; `chip/two_files_redefine/` prima
  fermava `genera.py`); (6) le direttive di Verilator (`protect`, `verilog`...) non entrano nemmeno nella misura degli
  `` `undef `` (`chip/protect_comment/`). Limite che resta, scritto: la misura prova nessun nome, ogni nome da solo, e
  tutti meno uno ripetuto; un insieme di nomi che conta solo in una scelta più strana (alcuni definiti e altri no) non
  è provato in ogni combinazione, che sarebbero 2^890 su PicoRV32. Un
  `` `undef `` del chip, anche dentro una macro, si misura allo stesso modo con un file prima e uno dopo (revisore
  gstack del giro 26, BASSO: `chip/undef_in_macro.v`, ora "5 cicli, q 44" con tutti e due). **Trovato misurando:** in
  Verilator 5.054 un `+define+`/`-D` sulla riga di comando vince anche sui `` `define `` del chip (avviso
  `DEFOVERRIDE`, MISURATO), un file prima no. Quindi un banco che compila con `+define+X_PASSO=8'd5` cambiava il chip
  (`q 45`) e non il guscio (`q 41`), e nessun giro l'aveva visto. Ora `genera.py` misura anche questo (un `-D` per
  nome) e per quelle macro il guscio, dentro il suo modulo, ridefinisce la macro con un valore sentinella
  (`FNX_PROBE_SENTINEL`, dentro `lint_save`/`lint_off REDEFMACRO`/`lint_restore`), ne confronta il testo e la toglie:
  un `-D` vince sulla ridefinizione, il confronto sbaglia e il guscio non compila e dice quale
  (`FNX_GUSCIO_FERMO_macro_X_PASSO_overridden_by_a_command_line_define`, `chip/guard_around_include/`); i `define` dopo
  il modulo rimettono i valori del chip. Così si ferma con un `-D` di qualsiasi valore, anche quello finale del chip
  (giro 27, MEDIO: `chip/redefined_at_end.v`, prima chip `q 42`, guscio `q 41`), e non dipende da `` `__LINE__ ``
  (giro 27, BASSO: prima un chip con `` `__LINE__ `` in una macro non compilava mai, `chip/line_macro.v`). Per le macro
  di Verilator (`SV_COV_OK`...) si confronta il valore di Verilator (`chip/verilator_macro.v`). Un header del chip
  letto anche dal banco prima non lo ferma. PicoRV32: le stesse 15 macro controllate di prima, più 4 controllate così
  (`FORMAL_KEEP`, `PICORV32_V`, `assert`, `debug`), stesso `.fnxm`, `genera.py` 3m01s invece di 2m20s (MISURATO, a
  macchina scarica). Dal giro 27 il controllo con la sentinella vale per ogni macro che il chip lascia definita, non
  solo per quelle che un `-D` con `FNX_PROBE_VALUE` cambia: un `-D` con un altro valore può cambiare quello che il chip
  fa in fondo (`chip/define_value_at_end.v`: `` `define TOGLI `ifdef `SEL `undef TB_N `endif ``, con
  `+define+SEL=VERILATOR` chip "20 cicli", prima il guscio "5 cicli", ora fermato; trovato da me correggendo il giro 27).
  `prova_vecchio.sh` con i chip dei giri 26-27: esito 0, 33m15s (MISURATO, prima di `chip/define_value_at_end.v`). **Giro 28** (gstack PULITO con 2 MEDI, esterno NON PULITO con un ALTO e 4 MEDI): (1) ALTO, nuovo tipo:
  le dichiarazioni fuori dai moduli (`` import ipkg::*; `` o una `localparam` a livello di file) in Verilator 5.054
  stanno in un'unica unità di compilazione con i file del banco prima e dopo, e il guscio non le ha (chip `q 45`,
  guscio `q 41`; `chip/unit_import.sv`, `chip/unit_localparam.sv`): ora `genera.py` si ferma su ogni cosa fuori dai
  moduli, dalle interfacce e dai package che non sia una direttiva o un `timeunit`/`timeprecision` (forma non provata;
  nessun altro chip di prova e non PicoRV32 si fermano, MISURATO); (2) MEDIO: un modulo, un'interfaccia o un package
  del banco con lo stesso nome di uno del chip (una cella di libreria): Verilator tiene il primo che legge (`MODDUP` è
  solo un avviso, MISURATO), quindi con il chip uno dei due cambia l'altro e con il guscio no (chip `q 50`, guscio
  `q 41`). Ora il guscio ha un segnaposto con il nome di ogni altro modulo, interfaccia e package del chip, e
  controlla che sia rimasto il suo: se il banco ne ha uno uguale, prima o dopo, o usa un modulo del chip, il guscio non
  compila e dice quale (`FNX_GUSCIO_FERMO_module_inc8_also_defined_by_the_bench`; errore vero anche con `-Wno-fatal` e
  `-Wno-PINNOTFOUND`, MISURATO); un `primitive`, un `config` o un `checker` nel chip fermano `genera.py`; (3) MEDIO: un
  `` `ifdef `` sul risultato di una macro con argomenti (`` `ifdef `USE(FAST) ``) ferma `genera.py`
  (`chip/macro_call_ifdef.v`, ora `cases/round44/ifdef_on_call/fn.v`: si confronta); (4) MEDIO, trovato da tutti e due: l'elenco di `--dump-defines` si tagliava male quando
  una riga del corpo di una macro comincia con `define (`chip/define_in_body.v`, `chip/macro_body_define.v`): ora un
  elemento nuovo comincia solo se la riga prima non finisce con `\`; (5) MEDIO: le macro di Verilator si tolgono anche
  con `-U` (`-UVERILATOR`) e `VERILATOR_TIMING` con `--no-timing`, e ora si misurano così (`chip/verilator_name.v`,
  `chip/verilator_timing_name.v`); (6) MEDIO gstack: una macro del banco che fa definire al chip una macro nuova per i
  file dopo (`chip/define_after_chip.v`): ora si confronta il testo del chip più le macro che lascia alla fine, invece
  di una sonda che usava le macro finali; così non si ferma più per una macro lasciata e mai usata
  (`chip/unused_macro_left.v`, BASSO gstack); (7) BASSI: una direttiva dopo `endmodule` sulla stessa riga
  (`chip/directive_after_endmodule.v`) e una macro di Verilator controllata anche con un valore
  (`chip/verilator_macro_value.v`). **Terzo cambio di metodo (regola di Mirco del 23/12: i giri 27 e 28 hanno trovato
  lo stesso tipo di problema):** `fuzz_env.py` scrive a caso chip (direttive, macro su più righe, macro con dentro
  `ifdef` e `undef`, header con la guardia, un sotto-modulo, dichiarazioni fuori dai moduli, un secondo file) e banchi
  (un file prima con direttive e a volte un modulo con lo stesso nome, direttive in testa al banco, `+define+` e `-U`
  sulla riga di comando, a volte `--no-timing`), e per ogni caso controlla che il guscio dia le stesse righe del chip
  (anche `$printtimescale` e il testo di ogni macro) o si fermi. Risultati sotto, "Prova a caso dell'ambiente". `prova_vecchio.sh` con i 12 chip
  (18 casi) del giro 28 in più: esito 0, 53m21s (MISURATO, con la prova a caso che girava insieme).
  **Giro 29** (gstack NON PULITO con un ALTO e 4 MEDI, esterno NON PULITO con un ALTO e 2 MEDI): (1) ALTO esterno,
  nato dal giro 28: una macro su più righe che finisce con una riga vuota si mangiava, nel guscio, la macro dopo
  (chip `width 8 q 43`, guscio `width 4 q 3`; `chip/body_empty_last_line.v`), e il controllo finale non lo vedeva
  perché confrontava insiemi di righe; MEDI gstack: una riga `// ... \` e poi una riga del corpo che comincia con
  `define (`chip/comment_body_define.v`), e una riga del corpo `` `define TB_N 8 `` che faceva saltare l'`undef` del
  chip (`chip/undef_body_line.v`). **Quarto cambio di metodo:** l'elenco di `--dump-defines` non si legge più con
  regole (dove ricomincia l'ordine, dove una riga finisce con `\`), perché il testo è ambiguo (MISURATO: una riga di
  commento con `\` nel corpo e una riga vuota in fondo al corpo si stampano tutte e due vuote). Si legge esatto: la
  corsa si fa con un file vuoto in fondo, quindi l'uscita finisce con lo stesso elenco due volte e l'ultimo elenco è
  quella metà; una riga che comincia con `define è una macro nuova solo se quel nome è definito alla fine, misurato
  con un `ifdef per nome in un file dopo il chip; se un nome definito comincia due righe `genera.py` si ferma. Ogni
  macro si confronta con le sue righe, in ordine (`final_macros`, `macro_key`); (2) ALTO gstack e MEDIO esterno: una
  dichiarazione sulla stessa riga di una direttiva (`` `default_nettype wire import ipkg::*; ``, o `` `resetall
  import ...`` uscito da una macro) sfuggiva all'arresto del giro 28 (chip `q 44`, guscio `q 41`): ora ogni direttiva
  si toglie solo con i suoi argomenti (`DIRECTIVE_ARGS`), e il resto della riga conta (`chip/unit_import_sameline.sv`
  ferma `genera.py`); (3) MEDIO gstack: un `ifdef su una macro che, attraverso altre macro, chiama una macro con
  argomenti (`` `define SEL `USE(FAST) ``, `` `ifdef `SEL ``) ora ferma `genera.py` (`chip/indirect_call_ifdef.v`, ora `cases/round44/ifdef_on_call/ic.v`: si confronta);
  (4) MEDIO esterno: il segnaposto del package non aveva i nomi del package, e un banco che lo importa vedeva il suo
  `K` (chip `K 01`, guscio `K 09`): ora il guscio ha il package del chip stesso (il suo testo dopo `verilator -E`) con
  in più il segno `FNX_GUSCIO_FERMO_package_N_also_defined_by_the_bench` (`chip/package_import.sv`; anche un banco
  che usa un tipo del package del chip, `banco/tb_chip_package.sv`, prima non compilava: BASSO gstack); (5) MEDIO
  gstack e BASSO esterno: `endmodule : nome` fermava `genera.py` con un motivo falso (`chip/end_label.v`), ora
  l'etichetta si salta; (6) BASSO gstack: un sotto-modulo con un nome con escape (`\inc8$1`) dava un errore interno
  (`chip/escaped_sub.v`), ora il segnaposto lo scrive con lo spazio dopo; (7) BASSO esterno: due fronti di salita del
  clock nello stesso istante (`#0`): nel chip il secondo legge i registri prima dell'aggiornamento del primo, il
  motore ha già fatto un Vcycle (chip `q 01 at 45`, guscio `q 01 at 35`): ora il guscio si ferma mentre gira, con il
  motivo (`chip/clock_glitch.v`); (8) BASSI gstack sui conti di questo file (12 chip del giro 28, non 14 o 15) e sulla
  frase del banco che usa un modulo del chip: corretti. BASSO esterno, corretto prima del giro 31 (sotto): una porta di tipo
  `enum` nel guscio era un vettore (`logic [1:0]`): gli stessi bit, ma `$typename` e `.name()` sul segnale del guscio
  davano un'altra cosa (`p STOP` nel chip, `p 2` nel guscio).
  `fuzz_env.py` ha le forme nuove (righe vuote, commenti con `\` e righe `define nei corpi, `ifdef su una chiamata
  attraverso un'altra macro, package del chip importato o rifatto dal banco, etichette, direttiva e dichiarazione
  sulla stessa riga, fronti doppi), e correndo con le correzioni ha trovato da solo due difetti veri: (a) rifacendo
  una riga di commento il guscio metteva uno spazio prima della `\`, e il testo della macro cambiava (chip
  `"      8'd2"`, guscio `"       8'd2"` con la macro trasformata in stringa): ora la `\` va senza spazio e il
  confronto finale vede anche uno spazio; (b) una guardia che il banco definisce da sé con un altro valore
  (`` `define H_VH A `` prima del chip): il chip salta l'header e tiene `A`, il guscio riscriveva il valore
  dell'header (chip `H_VH=A`, guscio `H_VH=`). Ora per ogni macro che il chip lascia ma che tiene il valore dato
  prima dal banco (misurato: definita prima, alla fine ha un altro valore che senza) il guscio, dentro il modulo,
  confronta il valore del banco con quello che lascia il chip, e se sono diversi non compila
  (`FNX_GUSCIO_FERMO_macro_H_VH_defined_before_the_wrapper_with_another_value`); con lo stesso valore (il banco che
  include lo stesso header) passa. `prova_vecchio.sh` con i 13 chip del giro 29 (21 casi):
  esito 0, 69m13s (MISURATO, con la prova a caso e PicoRV32 che giravano insieme; dopo si è aggiunto
  `chip/guard_bench_value/`, provato da solo e da `rifai_g12.sh`). PicoRV32: esito 0, stesso `.fnxm` 924658ef...,
  le stesse 15 macro controllate e le stesse 4 controllate con la sentinella; `prova_pico.sh` 17m48s a macchina piena
  (MISURATO).
  **Giro 30** (gstack NON PULITO con un ALTO e un MEDIO, esterno NON PULITO con un ALTO e un MEDIO), tipi nuovi:
  (1) ALTO gstack: il package del chip copiato dopo il modulo del guscio prendeva il `timescale` del guscio e non il
  suo (package a 1us/1ns con un task `#3`: chip `at 3030000`, guscio `at 33000`); in più Verilator prende l'unità di
  tempo di tutta la simulazione dal primo elemento (MISURATO). Ora gli altri moduli, interfacce e package del chip
  stanno dalla stessa parte del modulo in cima (prima o dopo il modulo del guscio), nell'ordine del chip e ognuno dopo
  le direttive che lo precedono nel chip (`chip/package_timescale/`, "at 3030000" con tutti e due; le sonde del tempo
  confrontano il risultato); (2) MEDIO gstack: una direttiva dopo `endmodule : nome` o dopo un commento
  `/*verilator ...*/` sulla stessa riga non si ripeteva dopo il guscio (chip `y 1`, guscio `y 0`): ora ogni direttiva
  fuori da una stringa conta, con i suoi argomenti (`chip/end_label_directive.v`, `chip/comment_directive.v`, "y 1"
  con tutti e due); (3) ALTO esterno: un `bind` del banco collegato a un segnale interno del chip (`.cnt(cnt)`, anche
  con `.*` e con un `checker`) trovava nel guscio un filo implicito a 0, senza avvisi (chip `cnt 1 2 3 4`, guscio
  `cnt 0`), e la frase "un banco che legge segnali interni non si costruisce" era falsa per `bind`. Ora il modulo del
  guscio ha un segno (fino al giro 33 un'istanza di un modulo vuoto, dal giro 33 un blocco `generate` vuoto) con il nome
  di ogni segnale, `localparam` e istanza del chip in cima, e ogni segnaposto le ha con i nomi del suo modulo, porte
  comprese (letti dall'albero di Verilator): un `bind` collegato o una lettura gerarchica non si costruiscono
  (MISURATO: "Found definition of 'cnt' as a GENBLOCK but expected a variable"; `chip/bind_inner.v`, `chip/bind_sub.v`,
  `chip/hierarchy.v` con `dut.u_m.t`). Un `bind` senza collegamenti in un sotto-modulo (`bind inc8 mon u();`, con
  `%m`) metteva un'istanza in `fnx_dup_N` e non nell'istanza vera (percorso diverso): ora il guscio copia l'albero
  delle istanze del chip, con gli stessi nomi, i blocchi `generate` (anche quelli senza nome, `genblk2`), i cicli
  (`g[0]`, `g[1]`) e gli array di istanze, e ogni istanza è un segnaposto: lo stesso numero di istanze legate, con gli
  stessi percorsi (`chip/hierarchy.v`, `chip/bind_sub.v`, righe uguali; per l'ordine in cui partono, giro 33 sotto).
  Versioni diverse dello stesso modulo: dal giro 32; una forma che la copia non sa scrivere ferma `genera.py` dal
  giro 33. Un modulo del chip che il chip non usa non ha più
  `fnx_dup_N` (nel chip un `bind` non ci mette niente): non serve il controllo, perché un modulo del banco con lo
  stesso nome lo usa il banco anche con il chip, o si ferma sul segnaposto; (4) MEDIO esterno: un parametro del chip cambiato
  dal banco (`#(.STEP(5))`, `#(5)`, `defparam`) passava con `-Wno-PINNOTFOUND` (chip `q 24`, guscio `q 8`): ora il
  modulo del guscio ha i parametri del chip con lo stesso nome, ordine e valore (quello elaborato) e non si
  costruisce se il banco ne cambia uno (`FNX_GUSCIO_FERMO_parameter_STEP_changed_by_the_bench`); con lo stesso
  valore, o letto (`dut.STEP`), passa (`chip/top_parameter.v`). Un nome del
  chip che comincia con `fnx_` o `FNX_` ferma `genera.py` (per i parametri di tipo vedi il giro 31). Il revisore esterno ha detto anche, leggendo il codice e
  senza prova, che `stop_run` di `fuzz_env.py` poteva contare un `$fatal` del banco: la classe chiede il messaggio
  `guscio fz:` del guscio, che i banchi della prova non stampano mai (lasciato così, scritto). `fuzz_env.py` ha le
  forme nuove (package con il suo `timescale` e un task con un ritardo, prima o dopo il modulo; direttiva dopo
  un'etichetta o un commento; parametro del chip cambiato dal banco; segnale interno letto o collegato in un `bind`;
  `bind` senza collegamenti nel chip e nel sotto-modulo). Risultati: sotto, "Prova a caso dell'ambiente".
  Trovati da me con le prove, prima di finire: PicoRV32 si fermava con un errore interno, perché un `else if` di un
  `generate` è nell'albero di Verilator un blocco senza nome e senza scope suo (il suo `genblk1` è del modulo): ora
  la copia lo salta (`chip/generate_else_if.v`, stessi percorsi); `prova_vecchio.sh` si fermava due volte: su
  `chip/parole.v`, che ha un segnale `logic` (parola riservata in SystemVerilog, il chip è Verilog-2001 con
  `begin_keywords`), ora scritto con l'escape (`\logic `), e su `chip/eredita/`, perché il segnaposto del sotto-modulo
  messo prima del modulo del guscio non aveva il suo `timeunit 1ns` e Verilator prende l'unità di tutta la simulazione
  dal primo elemento (sonda "timescale prima": chip `timeunit(-9)`, guscio `timeunit(0)`; le sonde l'hanno fermato,
  non è passato): ora il segnaposto ha il `timeunit`/`timeprecision` del modulo del chip. PicoRV32 (`prova_pico.sh`): esito 0, stesso `.fnxm`
  924658ef..., stesse impronte dei banchi di G0 (`tutto 05a0b1b32028b015`) e UVM senza errori, 30m01s a macchina piena
  (MISURATO); il guscio rifatto dopo con il `genera.py` finale è uguale a quello provato, a parte un percorso relativo
  in un commento e il percorso del `.fnxm` (MISURATO, `diff`). I 33 casi dei revisori dei giri 29-30 rifatti con il
  `genera.py` finale: come attesi (righe uguali o fermata). **`prova_vecchio.sh` NON finita:** l'ultima corsa, con il
  `genera.py` finale, ha generato i gusci di tutti i chip (anche gli 8 nuovi del giro 30) e si è fermata a metà dei
  casi (`undef_body_line_before`, giro 29) perché la macchina è stata spenta: i controlli finali non sono stati
  valutati. **Il giro 30 non è chiuso:** manca `prova_vecchio.sh` intera, poi il giro 31 (gstack e revisore esterno
  nuovi). Vedi `docs/rtl-fpga/g1-g2/CONSEGNA-giro30.md`.
  Un `ifdef` su un nome che non si può definire (`` `verilog ``, una direttiva) non
  conta. I file si leggono nell'ordine, seguendo gli `include` (anche quelli in un ramo che non si prende), cercati
  come li cerca Verilator (prima le cartelle `-I`); contano anche gli `ifdef` scritti dentro il corpo di un `define`
  (revisori del giro 21, MEDIO: con `+define+GRANDE` chip `q 12`, guscio `q 11` senza avvisi; ora
  `chip/macro_corpo.v` ferma il guscio). Gli `include` si cercano come per il testo unico (sotto, "Opzione `-I`"): le
  `-I`, la cartella di lavoro, poi le cartelle dei file del chip (giro 22: solo le `-I`; revisore esterno del giro 24,
  BASSO, il testo diceva ancora così). Un `undef` del file del chip vale anche per i file dopo: se toglie una
  macro che il banco aveva già definito, il guscio la toglie anche lui dopo il modulo (revisore esterno del giro 22,
  BASSO: il banco dopo il chip vedeva `PIU` non definita, dopo il guscio definita; ora tutti e due "non definita").
  Stato del tempo misurato, non calcolato (giro 23, cambio di metodo). Tre giri di fila hanno trovato lo stesso tipo
  di errore nella precisione del tempo, ognuno un ALTO con valori diversi senza avvisi: un sotto-modulo più fine (la
  revisione da capo: con la cima a 1ns/100ps e il sotto-modulo a 1ns/1ps il banco con `#1.25` faceva 40 fronti e `q 76`
  con il chip, 38 e `q 70` con il guscio; il testo dei giri 21-22, "cambia solo il numero che stampa `%t`", era falso),
  poi, con la regola scritta a mano per correggerlo, un `timescale più fine senza moduli dopo e un `resetall prima del
  modulo (giro 23: chip 25 fronti, guscio 21, e il contrario). In Verilator 5.054 la precisione di tutta la
  simulazione è la più fine fra quelle unite: un `timescale conta solo dove dopo si apre un modulo, un `timeunit` o
  `timeprecision` conta sempre, un `resetall` azzera quello che è stato unito prima (letto dal revisore gstack del giro
  23 nel sorgente di Verilator). Per la regola di Mirco (stesso tipo di problema due giri di fila: si cambia metodo),
  `genera.py` non calcola più la precisione con delle regole: la misura. Intorno ai file del chip e intorno al guscio
  mette dei moduli sonda mai usati (`SONDE` in `genera.py`: uno senza `timescale` suo con `#1.25`, uno con
  `timescale 1s/1s` e `#2.4`) e fa girare `verilator --cc` (senza compilare il C++, meno di un secondo), che scrive
  nel C++ l'unità e la precisione della simulazione, l'unità di ogni sonda e i ritardi già nell'unità della
  simulazione. Sei prove (`PROVE_TEMPO`): banco dopo il chip senza e con un `timescale suo, banco prima, banco prima e
  niente dopo, un file prima con 1fs (vede un `resetall), un `timescale prima senza moduli (lo prende un chip che non
  ne ha uno suo). Se il guscio dà una precisione diversa, `genera.py` gli aggiunge in fondo un modulo vuoto
  `fnx_precisione_TOP` con la `timeprecision` misurata del chip e misura di nuovo; se resta una differenza si ferma
  ("stato del tempo diverso fra chip e guscio con le sonde"). Lo stesso per le macro che restano alla fine
  (`--dump-defines` del chip e del guscio, devono essere uguali). Provati con i loro banchi, chip e guscio con la stessa
  riga: `chip/precisione.v` (cima 1ns/1ns, sotto 1ns/1ps, "21 fronti, q 3d"), `chip/precisione_due/` (due file, "40
  fronti, q 76"), `chip/precisione_dentro.sv` (`timeprecision 1ps` dentro un sotto-modulo, che nella revisione da
  capo fermava `genera.py`: ora "21 fronti, q 3d" con tutti e due; il modulo in cima ha anche lui `timeunit` e
  `timeprecision` dentro, perché con il solo `timescale fuori il convertitore si ferma, "design element does not have a
  time scale defined but others in the design do": fermata, non valori diversi), `chip/tempo_coda.v` (`timescale in fondo, "25
  fronti, q 49"), `chip/tempo_defs/` (file di `define con un suo `timescale, "25 fronti, q 49"),
  `chip/tempo_resetall.v` ("21 fronti, q 3d"). Nel giro 23 la sonda "un `timescale prima" era a 10ns/10ps, più grossa di
  quasi tutti i chip, e non vedeva un sotto-modulo che si apre prima del `timescale del chip e ne prende uno dal file
  prima (revisore gstack del giro 24, ALTO: con un file prima a 1ns/1ps chip 4049 fronti e `q d2`, guscio 4065 e `q
  e2`, senza avvisi). Ora la sonda è a 1s/1fs, e il guscio ha in testa un modulo vuoto `fnx_eredita_TOP` (con i
  `timeunit`/`timeprecision` di quel sotto-modulo) che si apre allo stesso punto: `chip/eredita/` dà "4065 fronti, q e2"
  senza file prima e "4049, q d2" con `banco/prima_eredita.sv`, con il chip e con il guscio. In testa al guscio vanno
  anche un `resetall` e un `nounconnected_drive` scritti prima del modulo del chip (revisore esterno del giro 24, BASSO:
  un `unconnected_drive pull1` di un file prima restava per il guscio e non per il chip, `q 41` contro `q 40`; ora
  `chip/resetall_spinta.v` con `banco/prima_spinta.sv` "q 40" con tutti e due). Le macro alla fine si confrontano anche
  con un file prima che ne definisce una sua, e un `undefineall` del chip si misura con il preprocessore di Verilator
  (una macro di un file prima, provata in un file dopo: `--dump-defines` non lo vede, revisore gstack del giro 25,
  BASSO): il guscio lo ripete solo se vale davvero (`chip/undefineall_ramo.v`, dentro un ramo che non si prende, "20
  cicli" con tutti e due; `chip/undefineall_macro.v`, dentro una macro, "5 cicli" con tutti e due). Il preprocessore gira con `--timing`, come il
  banco con `--binary`, quindi `VERILATOR_TIMING` è definita (revisore esterno del giro 24, BASSO: il guscio si fermava
  sempre con un messaggio che dava la colpa al banco; ora `chip/verilator_timing.v` "q 42" con tutti e due; un banco
  con `--no-timing` ferma il guscio con il nome della macro). Le sonde vedono quello che Verilator fa con i file del chip in questo
  ordine; un banco che dà i file in un altro ordine non è provato (aperto, revisore esterno del giro 23). Un banco
  che legge segnali interni del chip (`dut.u_core.pc`) o li collega in un `bind` non si costruisce con il guscio (dal
  giro 30 il guscio ha un'istanza con ogni nome interno, dal giro 31 anche per tipi, valori di enum, `let` e funzioni:
  prima un `bind` collegato trovava un filo implicito a 0, revisori esterni dei giri 30 e 31, ALTI): fermata, non valori diversi. `uvm_hdl_read` su un percorso del chip legge per
  nome mentre gira, e nel guscio non trova il segnale (errore mentre gira; non provato con UVM, aperto). Se un `include` non si trova da qui (anche in un ramo che non si
  prende), o se Verilator legge un file che qui non si è letto, dal giro 25 `genera.py` si ferma ("macro del chip:
  `include ... non trovato ... forma non provata"): nei giri 20-24 in quel caso si controllavano tutte le macro provate,
  ma senza i controlli sui parametri delle macro e sulle guardie, e due revisori del giro 25 (MEDIO) hanno mostrato chip
  `q 42`, guscio `q 41` (`chip/include_mancante.v`, ora `cases/round44/ifdef_on_call/mi.v`: si confronta). Fra due header con lo stesso nome si prende il primo nell'ordine di
  Verilator, come Verilator (nel giro 21 si fermava il controllo: revisore gstack del giro 21, BASSO). `chip/macro_serie.v`
  con `+define+PASSO=8'h05` e `chip/macro_dentro.v` con `+define+FPGA +define+USA_DSP`: il chip cambia ("q 45",
  "q 42") e il guscio non si costruisce, con il nome della macro; senza define le righe del chip ("q 41"). Fino al giro
  34 un header con un valore di serie, incluso anche da un file compilato prima, fermava il guscio anche con lo stesso
  valore: dal giro 35 no. Le macro di Verilator che il chip controlla
  (`VERILATOR`, `SYSTEMVERILOG`...): dalla revisione da capo il convertitore, il confronto e i controlli dell'albero
  ricevono tutti lo stesso testo, già passato dal preprocessore di Verilator (sotto), quindi prendono il ramo di
  Verilator come il chip (prima il FNX-IR prendeva l'altro ramo: revisore esterno del giro 19, MEDIO). Ora
  `chip/macro_verilator.v` (`ifdef VERILATOR`) dà "q 41" con il chip e con il guscio, e in un simulatore senza
  `VERILATOR` il guscio non compila (provato con `circt-verilog -E`; anche quando il ramo di `VERILATOR` ha solo
  commenti `lint_off`, aperto). Un banco che
  definisce da solo la guardia di un header del chip, con macro sue al posto di quelle dell'header, dava valori diversi
  senza avvisi (revisore esterno del giro 19, BASSO: chip `q 10`, guscio `q 13`); dal giro 21 il guscio non si
  costruisce se una macro che il chip prova ha uno stato diverso da quello che l'header le lascia
  (`..._la_guardia_CFG_VH_e_definita_ma_la_macro_USA_PIU_non_e_definita`: revisore gstack del giro 22, BASSO, il testo
  diceva ancora "valori diversi"). Dal giro 34, con la guardia già definita ogni macro che l'header lascia deve anche
  avere il valore dell'header, se no il guscio non si costruisce (`chip/header_macros/`; fino al giro 33 qui c'era
  scritto che Verilator dava un avviso `REDEFMACRO`: falso, il revisore esterno ha trovato un chip `cnt 10` e un guscio
  `cnt 200` senza avvisi). Una macro che
  ha solo circt-verilog (`__slang__`) non conta più: il convertitore riceve il testo senza `ifdef`. `chip/macro_banco.v`
  con `banco/tb_macro_banco.sv`: senza `+define+` le stesse righe ("5 cicli, q 51"); con `+define+LUNGO` il chip fa 20
  cicli e il guscio non si costruiva (dal giro 35 ne fa 20 anche il guscio, che ripete l'`ifdef` del chip). PicoRV32 ha 15 macro controllate (`DEBUG`, `RISCV_FORMAL`,
  `PICORV32_TESTBUG_001`...; 12 nel giro 19, quando la prova con `-D` toglieva le tre `PICORV32_TESTBUG_003`-`005`
  dentro `RISCV_FORMAL`: revisori del giro 20, BASSO): il banco UVM non ne definisce nessuna. Limite: per un banco che ne definisce una serve il
  chip vero, perché `genera.py` non ha un `--define` (il guscio si ferma, non dà valori diversi); il passo dopo è un
  `--define` di `genera.py`, con la sua prova.

  **Un solo testo per tutto (revisione da capo, 23/12).** Fino al giro 22 il convertitore riceveva i file del chip uno
  per uno: circt-verilog senza `--single-unit` li prende come unità separate, quindi una macro definita in un file
  (`defines.v`) e provata in un altro prendeva nel FNX-IR l'altro ramo (revisore gstack, ALTO: chip `q 42`, guscio
  `q 41`, il confronto a caso non arriva allo stato raro). Ora `genera.py` passa i file del chip una volta sola da
  `verilator -E` (con le righe `` `line ``, così i messaggi danno file e riga veri) e dà quel testo, scritto in
  `-o/chip-TOP.e.v`, al convertitore, al confronto con Verilator e ai controlli dell'albero: tutti vedono lo stesso
  chip che vede Verilator. `chip/ordine/` (`def.v` e `ordine.v`) con `banco/tb_ordine.sv` dà "q 42" con il chip e con
  il guscio. Il controllo delle macro del banco resta sui file veri, perché lì servono gli `ifdef`. Effetti visti:
  PicoRV32 dà lo stesso `.fnxm` (sha256 924658ef...) e lo stesso "ATTENZIONE: 26 tenuti"; un `full_case` che arriva
  solo da un include ora si vede nel testo e si toglie come gli altri, quindi `chip/attributo_include/` non ferma più
  `genera.py` ("2 tolti", confronto a caso 8000 cicli uguali; la fermata del giro 16 serviva solo perché prima non si
  vedeva).

  **Opzione `-I` e header scelti dal banco (revisione da capo, revisore gstack, BASSO e MEDIO).** Gli `include` si
  cercano come li cerca Verilator 5.054: prima nelle cartelle `-I DIR` date a `genera.py` (anche più volte,
  nell'ordine), poi nella cartella di lavoro (provato: con lo stesso header in tutte e due Verilator prende quello
  della `-I`); poi, solo se lì non c'è, nelle cartelle dei file del chip, che Verilator non guarda (lì il banco con il
  chip vero non si costruisce, quindi non ci sono valori diversi da confrontare). Nel giro 23 la cartella di lavoro
  veniva dopo quelle dei file (revisore esterno, MEDIO: con `./cfg.vh` a 05 e `rtl/cfg.vh` a 01 e nessuna `-I`, chip
  `q 45`, guscio `q 41`); ora `chip/cartella_lavoro/`, con `genera.py` e il banco chiamati da lì, dà `q 45` con tutti
  e due. `chip/separati/` (header in un'altra cartella) passa con `-I chip/separati/include` ("q 43" con il chip e con
  il guscio) e senza si ferma con "Cannot find include file". Il guscio è il chip fatto con gli header che ha letto
  `genera.py`: se il banco si costruisce con un `-I` che trova un header diverso con lo stesso nome (revisore gstack,
  MEDIO: `proj/ic_cfg.vh` con `8'h05` al posto di quello accanto al chip con `8'h01`, chip `q 45`, guscio `q 41`), il
  guscio non lo può sapere, perché nel costruire il guscio i file del chip non si compilano affatto. Per questo il
  resoconto scrive "file del chip letti da Verilator" con il percorso e lo sha256 di ognuno: `genera.py` va chiamato
  con gli stessi `-I` del banco e dalla stessa cartella di lavoro, e questa riga dice quali file sono entrati. È un limite
  scritto, non una correzione: il passo dopo è leggere direttamente il file di opzioni del banco (`-f`), con la sua
  prova.

  **Cosa cambia per chi usa `genera.py` da fuori (cocotb K1 legge la cartella a 6db27969):** una nuova opzione `-I
  DIR`; un file in più in `-o` (`chip-TOP.e.v`, il testo dato al convertitore); una riga in più nel resoconto ("file
  del chip letti da Verilator...") e una sullo stato del tempo e delle macro misurati con le sonde; in fondo al guscio,
  quando la precisione misurata lo chiede, un modulo vuoto `fnx_precisione_TOP` (con `lint_off MULTITOP`); in testa,
  quando un sotto-modulo del chip si apre prima del suo `timescale, un modulo vuoto `fnx_eredita_TOP`, e un `resetall`
  o `nounconnected_drive` se il chip li ha prima del modulo; il preprocessore con `--timing`; gli
  `include` si cercano anche nella cartella da cui si chiama `genera.py`, prima che accanto ai file del chip. Dal
  giro 26: dentro il modulo del guscio, per le macro del chip che un `+define+` cambierebbe, una `localparam string
  fnx_macro_N` e un blocco `if` con il nome `fnx_stop_N`; dal giro 27 la macro si ridefinisce con `FNX_PROBE_SENTINEL`
  fra `/* verilator lint_save */` e `/* verilator lint_restore */` e si toglie subito (`` `undef ``), e la macro
  `FNX_STR_CHECK` si toglie subito dopo; una frase in più nel resoconto ("chip macros checked against a command-line define..."); più
  macro controllate con `ifdef` (misurate); un chip con `endmodule` e `module TOP` sulla stessa riga non sposta più
  le direttive, e se il modulo in cima non si trova `genera.py` si ferma. Dal giro 28: in fondo al guscio, dopo il
  suo modulo, un segnaposto con il nome di ogni altro modulo, interfaccia e package dei file del chip (un parametro
  `FNX_GUSCIO_PLACEHOLDER` e un filo `FNX_GUSCIO_FERMO_..._also_defined_by_the_bench`), e dentro il modulo del guscio
  un'istanza di ognuno (`fnx_dup_N`); un banco che usa direttamente un modulo del chip prima non compilava ("Cannot
  find module"), ora non compila: con le porte collegate l'errore è quello di Verilator sulla riga del banco
  (`PINNOTFOUND`, "Pin not found"), senza porte o con `-Wno-PINNOTFOUND` è
  `FNX_GUSCIO_FERMO_module_N_of_the_chip_used_outside_the_wrapper` (revisore gstack del giro 29, BASSO: la frase di
  prima diceva sempre il secondo);
  `genera.py` si ferma su un chip con dichiarazioni fuori dai moduli, con un `primitive`, `config` o `checker`, o con
  un `` `ifdef `` su una macro con argomenti. Dal giro 29: il package del chip è copiato nel guscio (al posto del
  segnaposto vuoto), con in più una `localparam bit FNX_GUSCIO_FERMO_package_N_also_defined_by_the_bench`; nel modulo
  del guscio due variabili in più (dal giro 36 `fnx_edges`, `fnx_edges_done`) e un `$fatal` nuovo quando arrivano due fronti
  del clock nello stesso istante; `genera.py` si ferma anche su una dichiarazione scritta sulla stessa riga di una
  direttiva e su un `ifdef su una chiamata di macro attraverso un'altra macro; `endmodule : nome` e i nomi con escape
  passano. Dal giro 30: il modulo del guscio ha i parametri del chip in cima (`module TOP #(parameter STEP = 8'h1)`,
  con il valore elaborato scritto come costante senza tipo, `8'h1`, `32'sh8`) e per ognuno un blocco `if` con il nome
  `fnx_stop_param_P`; dentro il modulo un'istanza con il nome di ogni segnale, `localparam` e istanza del chip (moduli
  vuoti `FNX_GUSCIO_FERMO_inner_name_N_of_the_chip_used_by_the_bench`, scritti in fondo al file) e la copia
  dell'albero delle istanze del chip (istanze dei segnaposto con i nomi del chip, blocchi `generate` con il nome del
  chip, anche `genblkN`, cicli con `genvar fnx_gvN`, array di istanze); `fnx_dup_N` resta solo per i moduli che il
  chip non usa o quando la copia non si può fare, e il controllo del segno legge il segnaposto dal suo percorso
  (`u_m.u_l.FNX_GUSCIO_FERMO_...`); i segnaposto prima del modulo in cima stanno prima del modulo del guscio, con le
  direttive del chip fra uno e l'altro, e ogni segnaposto è fra `lint_save` e `lint_restore`; `genera.py` si ferma su
  un parametro con un valore che non sa scrivere (non intero e non reale; con un reale serve `--senza-confronto`) e
  su un nome del chip che comincia con `fnx_` o `FNX_`; un banco che cambia un parametro del chip o collega in un
  `bind` un nome interno non si costruisce più (prima passava). Le
  porte, i comandi di prima e gli altri file generati non cambiano: PicoRV32 ha lo stesso `.fnxm`. Chip prima
  accettati che ora vanno diversamente: `chip/attributo_include/` passa (sopra); un header tutto dentro `ifndef X` con
  `define X` con un valore ora ha X fra le macro controllate (il guscio si ferma se il banco la cambia). Un chip con
  `` `begin_keywords `` in testa (forma della fase 1, Q2f-bis) passa come prima: il testo unico ha una sola
  `begin_keywords` in testa e una sola `end_keywords` in fondo, se il convertitore accetta i file veri (revisore
  gstack del giro 23, MEDIO: con il testo unico si fermava sempre; `chip/parole.v`, "q 42" con tutti e due, `.fnxm`
  f9141421..., lo stesso di `6db27969`).

### Prima del giro 31 (24/12)

- **`prova_vecchio.sh` intera, la prova che mancava:** esito 0 in 528 s (MISURATO, `risultati/prova_vecchio-giro31.txt`),
  con il `genera.py` del giro 30 più le due modifiche qui sotto.
- **Porta di tipo `enum`** (BASSO esterno del giro 29, limite scritto): se il tipo ha un nome in un package del chip, il
  guscio, che ha già la copia del package, dichiara la porta con quel tipo (`input wire p::st_t d`, `output var
  p::st_t q`) e mette i valori del motore con il cast. `.name()`, `%p` e `$typename` sulla porta del guscio danno le
  stesse righe del chip (`chip/enum_port.sv`, `banco/tb_enum_port.sv`: ingresso, uscita a registro, uscita costante,
  typedef di un enum, enum a 2 stati). Un enum dichiarato senza package (dentro il modulo) resta un vettore: limite.
  `fuzz_env.py` ha la forma nuova; i semi dei giri prima danno gli stessi chip (374 su 400 fra 500 e 899, gli altri 26
  sono quelli con l'enum; MISURATO).
- **Tempo delle prove.** `genera.py` lancia Verilator centinaia di volte solo per il preprocessore, e quasi tutto il
  tempo era il programma Perl che lo avvia (114 ms contro 7 ms, stessa uscita): ora chiama `verilator_bin`. Su 4 chip
  (`bl`, `h`, `rb`, `wt`) da 15,6-22,6 s a 4,3-6,9 s, con il guscio uguale byte per byte (a parte la cartella del
  `.fnxm`; MISURATO). `prova_vecchio.sh` fa girare 4 casi indipendenti alla volta (`FNX_POOL=1` per uno alla volta) e
  `rifai_g12.sh` lancia insieme le prove indipendenti: nessuna prova tolta. Facoltativo: `OBJCACHE=ccache`.
- `run_case.sh` (prima fuori dal repository): un banco con il chip e con il guscio, stessi file e opzioni.

### Giro 31 (24/12)

Non pulito: 1 ALTO, 1 MEDIO e alcuni BASSI (`docs/rtl-fpga/g1-g2/gstack/63-...` e `64-...`). Corretti:

- **ALTO (gstack ed esterno): un `bind` del banco che usa un nome che il chip importa da un package, o il valore di un
  enum del modulo, trovava nel guscio un filo implicito a 0** (chip `mon idle 1 ok 1`, guscio `mon idle 0 ok 1`; è lo
  stesso effetto dell'ALTO esterno del giro 30, con altri nomi). Ora il modulo del guscio e i segnaposto ripetono gli
  `import` del modulo del chip, quelli nel suo scope e non quelli dentro funzioni o blocchi (`_module_imports`), e hanno
  un'istanza anche con il nome di ogni tipo, valore di enum, `let`, funzione e task dichiarati nel modulo, e dei nomi
  dentro i blocchi `generate`. Con i nomi importati il guscio dà le righe del chip (`chip/bind_package_names.sv`); con i
  nomi propri del modulo non si costruisce e dice quale (`chip/bind_own_names.sv`, 7 forme).
- **MEDIO (gstack ed esterno): ordine delle istanze** di un `bind` senza collegamenti con array `[0:N]` e cicli che
  scendono: la copia dell'albero segue l'ordine del chip, e scrive anche i cicli con un passo diverso da 1
  (`chip/tree_order.sv`, 37 istanze, righe uguali nello stesso ordine).
- **Cambio di metodo.** I giri 30 e 31 hanno trovato tre volte lo stesso tipo di difetto (nomi interni del chip visti
  dal banco), quindi invece di un altro giro uguale c'è `fuzz_scope.py`: scrive chip a caso con 26 forme di
  dichiarazione, 5 combinazioni di `import`, parametri e istanze, prova ogni nome in 6 forme (`bind` nel chip, in
  un'istanza sola, nel sotto-modulo con e senza una porta, lettura gerarchica, nome letto da dentro il modulo legato)
  e confronta le righe. Ha trovato altri quattro difetti che nessun revisore aveva visto, tutti corretti: un ciclo
  `for (genvar i = ...)`, la forma più comune, faceva buttare via tutta la copia dell'albero in silenzio (e con più di
  un'istanza nel ciclo `genera.py` moriva con un errore interno di Python); `$bits(tipo)`
  di un tipo del modulo dava 1, anche di un parametro di tipo di un sotto-modulo; un `let` dava 0; un parametro di tipo del chip in cima non fermava niente (qui sotto era scritto che lo faceva).
- **Parametri:** un parametro di tipo del chip in cima è ripetuto nel guscio com'è scritto, e un banco che lo cambia
  non costruisce il guscio (`chip/type_parameter.sv`); un parametro con un tipo enum di un package tiene il tipo
  (`chip/enum_parameter.sv`; BASSO esterno).
- Quando la copia dell'albero non si può fare (due versioni elaborate dello stesso sotto-modulo con istanze diverse) il
  resoconto lo diceva con il motivo ("NOT COPIED"). Dal giro 32 le versioni diverse si copiano; dal giro 33 una forma
  che non si sa copiare ferma `genera.py`, e il "NOT COPIED" non c'è più.
- BASSI: uscita enum a 2 stati lasciata a X con `--senza` (il guscio non si costruiva mai); un valore `real` nel chip
  ferma `genera.py` con un messaggio (prima il confronto a caso moriva dentro Verilator; con `--senza-confronto` il
  guscio si fa); `prova_vecchio.sh` toglie i log vecchi dalla sua cartella prima di partire; il limite dello stack come
  lo alza il programma che avvia Verilator; `run_case.sh` rifà il motore se il suo sorgente cambia; il messaggio del
  confronto che non si costruisce comincia dal primo errore; provati gli arresti mai provati (`chip/stops/`).

**Limiti scritti nel giro 31 (BASSI, fermate o testo, mai valori sbagliati).** `$typename` di una porta `int`, `byte` o
`bit [7:0]` dà nel guscio il vettore `logic` con la stessa larghezza e lo stesso segno, e di un parametro `logic [7:0]`
dà `bit[7:0]` (scritto qui nel giro 31 "tutti gli altri usi danno gli stessi valori": falso per i parametri con un
intervallo, corretto nel giro 32, sotto; Soluzione per `$typename`: scrivere la parola del tipo com'è nell'albero;
non fatta perché serve solo a chi stampa il nome del tipo). Un chip con una porta che si chiama come il suo package
(`input mode::mode_t mode`) ferma `genera.py`: come modulo in cima non lo costruisce Verilator stesso ("VARSCOPE 'mode'
has the same name as instance"), quindi il confronto a caso non si può fare; con `--senza-confronto` il guscio si fa.
Un parametro di tipo che usa un `localparam` scritto nella stessa intestazione ferma `genera.py`.

### Giro 32 (24/12)

Non pulito: 2 ALTO, 4 MEDIO e alcuni BASSI (`docs/rtl-fpga/g1-g2/gstack/65-...` e `66-...`), quasi tutti dello stesso
tipo dei giri 30 e 31. **Cambio di metodo nel generatore, non solo nella prova:** fino al giro 31 `genera.py` aveva un
elenco dei tipi di nome da coprire (segnali, costanti, tipi, valori di enum...) e ogni giro ne trovava uno che mancava.
Ora non c'è più un elenco:

- **Nomi:** ogni parola scritta nel testo di un modulo del chip (dopo il preprocessore) che non è una parola del
  linguaggio ha un segno con quel nome nel guscio, tolti solo i nomi che il guscio ha davvero: quelli dei package che
  il modulo usa, dei moduli, e delle istanze copiate in quello stesso modulo (`_marked_names`). In più ci sono sempre i nomi
  dichiarati nel modulo, letti dall'albero che Verilator fa del sorgente prima di togliere quello che non si usa
  (`source_names`), anche se un package ha lo stesso nome (difetto trovato dalla prova a caso nuova: chip 6, guscio 1), e
  i valori di enum che il testo non scrive (`R[2:4]`). Così un `bind` che usa un nome interno non può
  trovare un filo implicito a 0. `chip/shared_names.sv`: il segnale `count` con un'istanza `count` in un altro modulo
  (ALTO), il secondo nome di un `localparam type`, l'enum scritto in un `localparam type`, l'array di enum, la funzione
  che rende un tipo di un package.
- **Parametri del chip in cima (ALTO):** il guscio li dichiara con il tipo elaborato, con intervalli, dimensioni, segno e
  tipo del package (`chip/packed_parameter.sv`, righe uguali anche per `TAB[1]`, `MSK[7]`, `MAXV > -1`, `CFG.b`). Un
  parametro senza tipo cambiato con lo stesso valore ma reale (`#(.K(2.0))`, MEDIO) ferma il guscio con il nome.
- **Albero delle istanze (MEDIO):** ogni versione elaborata di un sotto-modulo è copiata con le sue istanze, e un
  parametro in più nel segnaposto (`FNX_GUSCIO_V`) dice a Verilator quali istanze sono la stessa versione
  (`chip/sub_versions.v`: 3 larghezze, 2 versioni con istanze diverse, un ciclo con `if (i == 1) ... else`, 17 istanze).
  Nel giro 32 qui era scritto che partono nell'ordine del chip e che il limite delle versioni diverse non c'era più:
  falso in generale (giro 33, sotto).
- **Nome con escape con `//` dentro (MEDIO):** non è più preso per un commento (`chip/escaped_import.sv`).
- BASSI: un parametro di tipo con una struct, un enum o una union scritti lì ferma `genera.py` con un messaggio
  (`chip/stops/type_parameter_struct.sv`: la copia sarebbe un altro tipo, e il guscio non si costruirebbe mai); il
  confronto a caso gira in un processo suo, così un valore stringa o `real` che fa morire Verilator diventa un messaggio
  di `genera.py`; ogni nome che comincia con `fnx_` o `FNX_` ferma `genera.py`; un chip Verilog 2001 con un segnale
  `import` non è più fermato (`chip/keyword_name.v`); con `-Wall` il guscio non ha avvisi suoi (prima fermavano la
  costruzione; ne mancava uno, SIMILARNAME, tolto nel giro 33).
- **`fuzz_scope.py` più severa:** esce con 0 solo se tutti i chip danno righe uguali (prima bastava un chip uguale); 34
  forme di dichiarazione, anche nel sotto-modulo, con nomi in comune fra i due moduli; 6 elenchi di parametri con forme
  diverse; versioni diverse dei sotto-moduli; tolta la forma "un'istanza sola", mai valida in Verilator. Risultati
  sotto, "Prova a caso dei nomi interni".

**Limiti scritti nel giro 32.** (1) Una funzione dentro un blocco `generate` letta con il suo percorso (`g.f(d)`) non
costruisce il guscio con il messaggio di Verilator "Can't find definition of 'f' in dotted task/function: 'g.f'": dice il
nome, ma non `FNX_GUSCIO`. (2) (Tolto nel giro 34: il confronto a caso legge anche i nomi con `//`.) (3) Un nome scritto in un modulo del chip ferma il `bind` anche se
nel chip non è una dichiarazione (per esempio il nome di una porta di un sotto-modulo usato solo in `.nome(...)`):
con il chip quel `bind` prende un filo implicito, con un avviso; il guscio si ferma. È una fermata in più, mai un valore
sbagliato.

### Giro 33 (24/12)

Non pulito: 2 ALTO e alcuni MEDI e BASSI (`docs/rtl-fpga/g1-g2/gstack/67-...` e `68-...`). Corretti:

- **Parametro cambiato con lo stesso numero in un'altra larghezza o segno (ALTO).** Un parametro senza tipo e con un
  valore di serie scritto come espressione (`-3`, `~8'h0F`, `W * 2`) prende la larghezza e il segno del valore che gli dà
  il banco, e la logica del chip cambia: `#(.OFFSET(OFF8))` con `OFF8 = -3` a 8 bit, chip `q 258`, guscio `q 2`, senza
  avvisi. Ora il guscio confronta anche larghezza, segno e tipo e si ferma con il nome del parametro
  (`chip/parameter_width.v`: 6 forme si fermano, lo stesso valore scritto uguale passa).
- **Rami di un `generate if` con lo stesso nome di blocco, o senza nome (ALTO/MEDIO).** La copia dell'albero delle
  istanze si buttava via in silenzio e un `bind` in un sotto-modulo non metteva niente. Ora i rami sono scritti come
  `if ... else if ...` con lo stesso nome (`chip/same_block_names.sv`), i nomi di una netlist con un buco (`u[0]`,
  `u[2]`) come sono (`chip/netlist_names.v`), e una forma che non si sa copiare ferma `genera.py`.
- **Primo valore di un'uscita (MEDIO).** Dato da un `initial` nel chip, lo dà un `initial` anche nel guscio: un
  `always @(posedge ready)` del banco vede il cambio al tempo 0 come con il chip (`chip/initial_outputs.v`).
- **Ordine delle istanze legate (ALTO per un revisore, MEDIO per gli altri): difeso e scritto come limite.** Quando un
  `bind` mette istanze in più moduli del chip, l'ordine in cui partono i loro `initial` può essere diverso da quello del
  chip. IEEE 1800-2017 4.7: l'ordine fra processi della stessa regione non è fissato, lo sceglie il simulatore. MISURATO:
  lo stesso chip senza guscio cambia ordine con un'opzione di Verilator (`a1 f1 a0 f0`; con `-fno-inline`
  `f0 a0 f1 a1`), quindi un banco che ne dipende è già rotto con il chip. Stesse istanze, stessi percorsi, stesse righe:
  cambia solo l'ordine. Per avvicinarsi al chip i segni dei nomi interni ora sono blocchi `generate` vuoti
  e non istanze: l'inline di Verilator conta le istanze, e così l'ordine torna quello del chip in molti dei casi dei
  revisori. La prova a caso lo conta a parte (`other_order`).
- **Header che non lascia la sua guardia come un header normale** (trovato da `fuzz_env.py`, semi 704 e 1191: un header
  che toglie la propria guardia con `undef`, o con `undefineall`): il guscio ora controlla la guardia. In più, se il
  banco definisce da solo la guardia di un header, il guscio si ferma anche quando manca una macro che il chip lascia ma
  non prova (`chip/guard_state/`). Una macro definita con sé stessa (`define A `A`) ferma `genera.py` (semi 736 e 869).
- BASSI: SIMILARNAME con `-Wall`; un `kill` di `genera.py` ferma anche il processo del confronto; frasi vecchie di questo
  file (l'ordine, `-Wall`, "limite che non c'è più"); provati gli arresti mai provati (`chip/stops/`).

**Cambio di metodo nella prova:** `fuzz_scope.py` ora cambia anche due parametri per chip (stesso valore in altra
larghezza, segno o tipo, o altro valore) e guarda i cambi di `q` al tempo 0; ha rami con lo stesso nome e senza nome,
struct, blocchi `always` con un nome, `.name()` di un enum. Ha trovato subito un difetto nelle correzioni di questo giro
(seme 11: guscio che non si costruiva con un array di istanze in due versioni), corretto.

**Limiti scritti nel giro 33 (fermate, mai valori sbagliati, tolto l'ordine sopra).** (1) Alcune fermate dicono il nome
interno ma non `FNX_GUSCIO`: `dut.st.name()`, il campo di una struct (`dut.req.v`), una variabile di un blocco con un
nome ("Can't find definition of ... in dotted ..."), `defparam dut.u_s.DW` ("Instance attempts to override ..."). (2) Un
banco costruito senza `--top-module` e un chip con un modulo che nessuno usa: Verilator prende come cima anche il
segnaposto di quel modulo, e il guscio si ferma. (3) Con un nome con escape che contiene `.`, `[` o `/` (o `//`) il
confronto a caso della fase 1 si fermava ("ValueError"): tolto nel giro 34. (4) Errore interno di Verilator 5.054
("TimeQ is less than 1") quando un modulo del chip ha un `timescale` più fine della precisione che Verilator dà alla
simulazione: il chip lo dà anche lui se usa `$time` o `$fatal`; il guscio ha un `$fatal`, quindi non si costruisce (seme
1103 di `fuzz_env.py`). (5) L'arresto "the scope of the imports of a chip module is not clear" non è provato: nessuna
forma accettata da Verilator, fra quelle cercate, ci arriva.

### Giro 34 (24/12)

Non pulito: 2 ALTO, alcuni MEDI e BASSI (`docs/rtl-fpga/g1-g2/gstack/69-...` e `70-...`). Corretti:

- **Uscite costanti a 0 al tempo 0 (ALTO, tre revisori; nato dal giro 33).** `assign ready = 1'b1` nell'albero di
  Verilator è un nodo `INITIAL`, e la regola del giro 33 lo prendeva per un `initial`: un banco che legge `ready` al
  tempo 0 aveva 1 dal chip e 0 dal guscio. Cinque revisori in due giri hanno trovato forme lette male nei due sensi
  (`always_comb`, `always @*`, un sotto-modulo che passa il valore, dichiarazione e `initial` insieme, un ramo che non si
  prende). **Cambio di metodo:** non si legge più il sorgente, si misura. `genera.py` costruisce il chip da solo con una
  sonda, lo fa girare 17 volte (16 con valori a caso in quello che nessuno ha ancora scritto) e guarda per ogni uscita il
  valore prima degli `initial` del chip, quello alla fine del tempo 0 e quante volte cambia. Costa 2,3 s su 13,8
  (MISURATO su `chip/initial_outputs.v`). Rifatti i 97 casi dei revisori: nessuno con un valore diverso in silenzio, a
  parte la corsa fra `initial` scritta nei limiti qui sotto.
- **Un'uscita da un `always @*` che non legge niente (MEDIO).** Non parte mai: nel chip resta al primo valore, nel motore
  vale la costante. La stessa misura lo vede e `genera.py` si ferma (`chip/stops/comb_constant.v`).
- **Macro di un header del chip cambiata dal banco (ALTO, revisore esterno; vecchio).** Un file prima del chip include
  l'header del chip e poi dà a una sua macro un altro valore (un timeout più corto per la simulazione): il chip salta
  l'header e usa quel valore, il guscio no (chip `cnt 10`, guscio `cnt 200`). Ora `genera.py` include ogni header da solo,
  misura le macro che lascia, e il guscio non si costruisce se la guardia è definita e una macro manca o ha un altro
  testo, anche con argomenti e valori di serie (`chip/header_macros/`, 5 forme fermate). Un banco che include l'header e
  basta va come con il chip, anche con `ifndef W `define W 8`, che prima fermava il guscio senza motivo.
- **Celle di una netlist (MEDIO, in parte nato dal giro 33).** `\cnt_reg[0]` e `\cnt_reg[1]` di due celle diverse, `\r_reg` con
  `\r_reg[0]`, `\m_reg[0][1]`, `\g[0].r` fermavano `genera.py`. Ora sono scritte una per una con lo stesso percorso
  (`chip/netlist_cells.v`), e il confronto a caso legge i registri con questi nomi (`confronto_casuale.py`, 10 registri
  confrontati a ogni fronte su quel chip).
- **Valore di serie di un parametro (MEDIO).** Se Verilator tiene il valore di serie quando il banco dà lo stesso numero in
  un'altra larghezza dipende da come è scritto (`2`, `(2)`, `'0` sì, `-3` e `signed` con `8'hFD` no): ora è riscritto come
  nel chip (`chip/parameter_text.sv`). 682 combinazioni di 31 valori di serie rifatte: 377 accettate, tutte con lo stesso
  valore, larghezza e segno del chip; le altre si fermano, e nessuna senza motivo (MISURATO).
- BASSI: `genera.py` fermato con un segnale (TERM o HUP) lasciava processi vivi con HUP e, trovato dalla prova nuova, una
  ventina di file temporanei con tutti e due: ora non resta niente (provato in `prova_vecchio.sh`); frasi vecchie
  nei commenti e in questo file; `suite vecchio` rimessa nelle prove su GitHub Actions.

**Limiti scritti nel giro 34.** (1) Un registro che solo un `initial` scrive, collegato a un'uscita: Verilator ne legge il
valore anche prima dell'`initial` e poi lo fa cambiare al tempo 0; il guscio non sa fare le due cose e `genera.py` si
ferma (`chip/stops/initial_only.v`). (2) Un modulo legato con `bind` dentro il chip che al tempo 0 legge un'uscita data
dall'`initial` di un sotto-modulo può vedere il valore di prima nel chip e quello dopo nel guscio (caso `t4` del revisore
esterno: `c 0` e `c 11`): è una corsa fra due `initial`, e lo standard non fissa chi parte prima (IEEE 1800-2017 4.7).
(3) (Tolto nel giro 35: anche le macro con `__LINE__`, `__FILE__` e stringhe si confrontano.) (4) Un'istanza legata dal banco con il nome di una parola dichiarata in quel modulo
del chip (per esempio un `genvar`) ferma il guscio con un messaggio di Verilator e non nostro. (5) Due arresti della copia
delle istanze ("cannot copy", "no check") non sono provati: nessun chip fra quelli cercati ci arriva.

### Giro 35 (24/12)

Non pulito: 2 ALTO, alcuni MEDI e BASSI (`docs/rtl-fpga/g1-g2/gstack/71-...` e `72-...`). L'ALTO di gstack (un `timescale` in
un header con la guardia, che il banco ha già letto) e quasi tutti i MEDI sono dello stesso tipo dei giri 18-34: il banco
ha un altro stato del preprocessore. **Cambio di metodo**, con un piano letto da gstack `plan-eng-review` e da due revisori
esterni (`docs/rtl-fpga/g1-g2/PIANO-direttive.md`, `gstack/73-...`):

- Il guscio non scrive più l'**effetto** delle direttive del chip con i controlli per i casi previsti: **ripete le
  direttive come sono scritte**, nello stesso ordine e dentro gli stessi `ifdef` (`directives.py`; tolte circa 900 righe da
  `genera.py`). Dove il chip usa una macro, il guscio ne scrive il testo in una stringa e il suo modulo la confronta con quella
  del giorno in cui è stato fatto (`FNX_GUSCIO_FERMO_macro_X_not_the_one_of_the_chip`); un ramo che il chip non aveva preso, se
  una parte dell'`ifdef` ha testo del chip, ferma la costruzione (`FNX_GUSCIO_FERMO_la_macro_X_e_definita_nel_banco...`).
- Prima di scrivere il file, `genera.py` passa chip e guscio nel preprocessore in molti contesti (ogni nome definito prima o con
  `-D`, tutti, coppie, header già letti, macro cambiate dopo, un altro `timescale`): il guscio si ferma, o testo, direttive e
  macro finali sono uguali. Un errore del lettore ferma `genera.py`: `prova_lettore.py` legge male apposta, uno alla volta,
  ogni pezzo trovato in 24 chip di prova, e nessun errore deve passare con un guscio che può sbagliare.
- `prova_casi.sh` con `cases/round35/`: 54 casi dei revisori del giro 35 e del piano (chip e guscio con lo stesso banco, le
  stesse opzioni e lo stesso file prima). In `prova_vecchio.sh` otto casi che prima fermavano il guscio ora danno le righe del
  chip (`macro_banco` con `LUNGO`, `state_after_chip_before`, `define_value_at_end_def`, `define_after_chip_before`,
  `guard_bench_value_before`, `guard_state_a`, `guard_state_b`, `header_macros_string`); gli altri hanno solo il nome
  nuovo della fermata.
- **Celle di una netlist con il nome base (ALTO, revisore esterno; nato dal giro 34).** Un `bind` su `count_reg` con le celle
  `\count_reg[0]`... leggeva un filo a 0: ora il nome base è segnato e il guscio non si costruisce.
- Due gusci con un modulo o un package dello stesso nome ma diverso (MEDIO): il segno ha un'impronta del testo, e si fermano.
- Uscite che nel chip sono un `assign` (anche costanti): sono un `assign` anche nel guscio, quindi uguali anche con
  `--public-flat-rw` (`cases/round35/tie_off`).
- BASSI: la misura del tempo 0 gira nel processo figlio (un segnale non lascia niente: provato in tutte e due le fasi); due
  registri con lo stesso nome senza la `\` si confrontano solo sulle uscite; `fuzz_env.py` conta come errore un `genera.py`
  che si rompe, e ha forme nuove (stringhe con `\`, `ifdef` negli argomenti, moduli scritti da una macro, `begin_keywords`, file
  senza l'ultimo a capo, `include` che manca in un ramo non preso).

**Limiti scritti nel giro 35** (tutte fermate, nessun valore sbagliato). (1) Una macro usata dal chip con dentro un nome con
escape (`\cnt[0]`) o tre virgolette non si può scrivere in una stringa: si controlla che l'abbia definita il chip, quindi se
il banco ha già letto quell'header il guscio si ferma (`escaped_used_header`). (2) Una macro cambiata dal banco solo in un
commento o negli spazi ferma il guscio. (3) Se il ramo di un `ifdef` non preso ha lo stesso testo di quello preso, il guscio si ferma
lo stesso (`chip/macro_dentro.v` con il solo `FPGA`). (4) Un header con dei package già letto dal banco (non da un altro
guscio) ferma il guscio. (5) Un uso di macro che dà insieme direttive e testo ferma `genera.py`.

### Giro 36 (24/12)

Non pulito: 2 ALTO e una decina di MEDI, quasi tutti nati dalla parte riscritta nel giro 35 (`docs/rtl-fpga/g1-g2/gstack/74-...` e
`75-...`; il revisore esterno da solo: 0 CRITICO, 0 ALTO, 5 MEDIO). Il metodo del giro 35 resta: nessun revisore ha trovato una
direttiva ripetuta male. Corretto, con un caso in `cases/round36/` per ognuno:

- **Macro del banco fatta con un'altra macro (ALTO).** Con `` `define DATA_W `WIDTH `` nel banco e un chip che dopo cambia `WIDTH`,
  il guscio confrontava `DATA_W` una volta sola (chip `r 32`, guscio `r 24`). Ora ogni uso si confronta di nuovo dopo ogni
  `define` o `undef` del chip, anche dentro un package (`bench_macro`, `bench_macro_package`, `package_between`).
- **`__LINE__` e `__FILE__` in una macro usata in un package (ALTO).** Il package copiato aveva le righe del guscio (chip `ID 30`,
  guscio `ID 100`). Ora ogni pezzo del package ha la riga e il file del chip, anche per i messaggi di `$error`, e i file si chiamano come li
  chiama Verilator (`line_in_package`, `error_in_package`).
- Macro con un nome con escape definita due volte dal chip: il guscio sa **quale** `define` vale (`escaped_twice`). Due moduli
  uguali tranne gli spazi in una stringa non hanno più la stessa impronta (`space_in_string`).
- Fermate senza motivo tolte: argomenti di una macro su più righe, macro che fanno una stringa del loro argomento, un commento non
  UTF-8, header con la guardia che si includono fra loro (il lavoro cresceva senza limite), nomi di modulo con un trattino.
- **Uscite costanti che vengono da una cella o da un `always_comb`, con `--public-flat-rw`** (l'opzione che aggiunge cocotb): il tempo 0
  si misura anche con quell'opzione, e il guscio usa la forma che dà gli stessi cambi (`public_outputs`).
- Banco C++ che non fa mai avanzare il tempo: i due fronti "nello stesso istante" ora si contano, non si leggono dall'orologio
  (`time_not_advanced`).
- **Prove più severe.** `genera.py` prova da solo anche: ogni ramo di un `ifdef` dentro altri `ifdef`, tutte le coppie di nomi (fino a 40),
  una macro fatta con un'altra, il testo dei package. Rimesso apposta il primo difetto ALTO, ora `genera.py` si ferma da solo. `prova_lettore.py`
  (31 chip) boccia ogni errore accettato che non è nell'elenco `cases/lettore_safe.txt`: con il confronto finale spento apposta prima passava,
  ora no. `fuzz_env.py` scrive da sola le forme trovate a mano dai revisori, e conta come errore anche un errore di
  Python nascosto in un messaggio. `prova_casi.sh` guarda anche il codice di uscita e le cartelle che nessuna tabella nomina.

**Limiti scritti nel giro 36.** (1) Con `--x-initial unique` e `+verilator+rand+reset+2` un registro senza valore iniziale parte a caso
nel chip e da 0 nel guscio (chip `201 202 1 2`, guscio `1 2 1 2`): per lo standard prima del reset vale X, e un banco che lo legge
non è ben definito. (2) Il nome di un header in `__FILE__`, dentro un package, è quello che Verilator dà con le `-I` passate a
`genera.py`: se il banco ne usa altre, può essere scritto in un altro modo. (3) Fermate: una macro con `` `" `` o con le virgolette in un
commento, se il testo non è una stringa sola, e il banco ha già letto l'header che la definisce; un byte non UTF-8 in una stringa o in
un attributo; un segnale con il commento `/*verilator public*/` scritto da un `always_comb`; una guardia definita a mano senza
leggere l'header. (4) I nomi di modulo come li scrive Yosys (`\$_DFF_P_`) con un valore iniziale fermano il convertitore della fase 1
("registro senza valore iniziale"), non il guscio.

### Giro 37 (24/12)

**Pulito**: 0 CRITICO e 0 ALTO dai quattro specialisti gstack e dal revisore esterno (`docs/rtl-fpga/g1-g2/gstack/76-...` e
`77-...`). I MEDI sono corretti, con i casi in `cases/round37/`, tranne uno che è il limite 1 qui sotto:

- Una direttiva `` `line `` messa nel package copiato poteva spezzare un operatore o un nome fatto da una macro (`operator_macro`,
  `name_macro_package`). Nato nel giro 36.
- Le macro costanti con una stringa si confrontavano per valore, e Verilator perde i byte `\000` e la forma `\"`: due testi diversi
  sembravano uguali. Ora anche i bit devono essere uguali (`string_value_*`).
- Un commento `// synopsys full_case` del chip non arrivava nel guscio dentro un package (`case_comment`). Un package con prototipi,
  `import "DPI-C"` o `typedef class` fermava `genera.py` (`package_functions`, `package_prototypes`).
- Tre header che si includono fra loro (`headers_three`): il lavoro cresceva in modo esponenziale. Anche i chip veri con molti header sono più
  veloci: `riscv_csr_regfile` 17 s, `e203_exu_oitf` 12 s, `mor1kx_pic` 7 s (solo la parte delle direttive).
- Con `-Wall` il package copiato dava avvisi che il chip non dà (`wall_package`).
- Trovato dalla prova a caso su GitHub Actions, non dai revisori: con uno `specparam` nel chip e `--public-flat-rw` Verilator 5.054
  scrive un C++ che non si compila, e la misura del tempo 0 fermava `genera.py`. Con quell'opzione il chip non si costruisce in nessun
  banco, quindi la seconda misura ora si salta, solo per quell'errore (`specparam`).

**Limiti scritti nel giro 37** (nessuno dà un valore sbagliato dopo il tempo 0, tranne il 7). (1) Una costante che arriva all'uscita da un filo di un sotto-modulo,
con Verilator `-O0`: al tempo 0 il banco può leggere 0 dal chip e 1 dal guscio; per lo standard è una corsa fra processi. (2) `genera.py` si
ferma per colpa del convertitore o del banco della fase 1, non del guscio: porte o registri con `__` nel nome o con un nome con escape, porte
con il nome di una parola del C++ (`template`), intervalli con un indice negativo (`[2:-1]`), `parameter string` nel modulo in cima, blocchi
`specify`. Un chip con uno `specparam` ferma il confronto a ingressi a caso di `genera.py`: il messaggio dice di usare `--senza-confronto`. (3) Con un
linguaggio vecchio per tutti i file (`--default-language 1364-2005`) il guscio, che è SystemVerilog, non si costruisce. (4) L'ordine fra le righe
di due `always @(uscita)` diversi del banco può cambiare. (5) Il limite 3 del giro 36 vale anche quando prima c'è il guscio di un altro chip
che usa lo stesso header (per esempio `registers.svh` di PULP o `prim_assert.sv` di OpenTitan): il guscio si ferma. (6) Il limite 2 (`__FILE__`) vale anche
per il file del chip, che si chiama come è stato dato a `genera.py`. (7) Nei testi delle macro che non sono costanti le stringhe si confrontano
per valore, quindi `"\101"` e `"A"` sono uguali (stessi bit), e in una macro che non è una costante `{"a","b",q}` e `{"a\",\"b",q}` sembrano uguali e non lo sono: **questo è
l'unico caso conosciuto di valore sbagliato in silenzio**, e vuole un banco che ridefinisce una macro del chip con le virgolette spostate così
(dal giro 38; `\000` invece si confronta). (8) Un header che manca quando gira `genera.py`, in un ramo non preso, e che da solo prova una
macro: `genera.py` non può saperlo; il guscio si ferma se il banco poi lo trova (`missing_header_found`), e `prova_lettore.py` tiene i tre errori
di quel punto nel suo elenco.

### Giro 38 (24/12)

Rilettura delle correzioni del giro 37: **pulito** (0 CRITICO, 0 ALTO da tre specialisti gstack e dal revisore esterno, `.../78-...` e `79-...`), ma con 5
MEDI, quattro nati proprio in quelle correzioni e tutti e quattro fermate senza motivo. Corretti, con 15 casi in `cases/round38/`:

- Un `ifdef` che cambia solo una direttiva o un commento `lint_off` fermava `genera.py`: il confronto fra i contesti ora guarda il testo senza le direttive (che si
  confrontano a parte) e senza i commenti che non cambiano il chip (`lint_in_ifdef`, `timescale_guard_alone`, `lint_in_package_ifdef`).
- Macro con `__FILE__`, o che sono un elenco (`"T", 8`): il confronto sui bit le scriveva come una costante sola. Ora si confrontano i bit del **testo** della macro, che è
  sempre una stringa sola, e il valore solo per una costante vera (`file_macro*`, `list_*`). Così si prende anche `\000` in una macro che non è costante: era un valore sbagliato in
  silenzio, c'era già prima (`bits_of_text_other`: chip `q 3 6 9 12`, guscio `q 4 8 12 0`; ora il guscio non si costruisce).
- L'espressione regolare delle costanti poteva non finire mai (`constant_and_name`): tolta.
- Un commento per Verilator dopo `endpackage` (`comment_after_package`); un numero come `` `MAJ.5 `` e una macro vuota in mezzo a un operatore, in un package.
- `prova_lettore.py` accettava ogni errore dell'elenco anche se diventava più grave: ora ogni riga ha il suo tipo.

**Cambio di metodo.** I giri 37 e 38 hanno trovato solo difetti dello stesso tipo (fermate senza motivo con forme di macro nuove), quindi invece di un altro giro uguale li cerca una prova
automatica: `fuzz_env.py` (`text_forms`) scrive macro con testi a caso (stringhe con `\`, `__FILE__`, elenchi di argomenti), che il banco può cambiare, e commenti e direttive da soli in un `ifdef`; e
conta come errore (`PROOF_STOP`) ogni volta che `genera.py` si ferma perché il suo stesso controllo dice che il guscio è sbagliato. Prima una fermata così contava come normale. Ha
trovato subito una forma: un `` `undefineall `` dopo una macro con un nome con escape; ora la fermata dice il motivo.

Limite: un commento per Verilator sopra la guardia di un header fa rileggere l'header a ogni `include` (14 header che si includono tutti: 12 s invece di 2).

### Giro 39 (24/12)

**Non pulito**: 1 ALTO (uno specialista gstack; per il revisore esterno 0 ALTO), 4 MEDIO (`.../80-...` e `81-...`). Corretti, con 13 casi in `cases/round39/`:

- **Il ritardo scritto su un filo (ALTO, c'era già da sempre).** `wire [7:0] #7 w = r;`: il convertitore della fase 1 lo dimentica senza dirlo, e il guscio dava i valori
  senza ritardo (chip `6000 q 3, 16000 q 3, 26000 q 10`, guscio `q 3, q 10, q 17`). Le altre forme di ritardo si fermavano già. Ora `genera.py` legge i ritardi dall'albero di Verilator
  e si ferma (`net_delay`, `net_delay_input`).
- **Un tempo usato come valore (MEDIO, valore sbagliato in silenzio).** `localparam [15:0] STEP = 10ns;` vale 10 o 10000 secondo il `` `timescale `` che lascia il banco. Il giro 38 lo faceva passare con
  una guardia, e senza un `` `timescale `` nel chip passava anche prima. Ora `genera.py` si ferma (`time_value`). Il confronto fra i contesti ora toglie solo un elenco di direttive e commenti che non
  cambiano il chip, invece di tutti: `` `unconnected_drive ``, `timing_off` e `full_case` in un `ifdef` contano (`case_comment_in_ifdef*`).
- Una costante fra parentesi tonde si confronta di nuovo per valore (`text_round_brackets*`); con bit x o z non ferma più (`text_with_x_and_z`).
- Con `-Wall`, i commenti `lint_off` e `lint_on` intorno a un package valgono come nel chip (`wall_comment_*`).
- Bassi: la parola `` `timescale `` in una stringa, un esponente fatto da una macro, le righe `PROOF_STOP` non stampate su GitHub Actions, casi per le fermate nuove.

### Giro 40 (24/12)

**Non pulito**: 1 ALTO, trovato da tutti e due i revisori, 3 MEDIO (`.../82-...` e `83-...`). Corretti, con 10 casi in `cases/round40/`:

- **I controlli sull'albero di Verilator guardavano solo i moduli (ALTO, c'era già).** Un ritardo su un filo di una `interface`, e in una `interface` o in una funzione di un package un indice che può uscire o un
  `unique case`, passavano in silenzio (chip `20 q 3, 30 q 10`, guscio `20 q 10, 30 q 17`). Ora i controlli guardano anche le interface e le funzioni dei package che il chip chiama; una funzione che
  nessuno chiama non ferma (`interface_*`, `package_*`).
- `$exit` nel chip era dimenticato (`exit_in_chip`); un `lint_restore` dopo un package fermava `genera.py` (`lint_restore_after_package`).
- I commenti per Verilator che non cambiano il chip sono ora una lista sola, usata dal confronto e dal guscio (`harmless_comment_in_ifdef`); `# 10ns`, un nome con un escape e un commento non sono tempi usati
  come valore (`units_not_values`).
- `prova_casi.sh` costruisce il chip anche per i casi in cui `genera.py` si deve fermare.

Lo specialista gstack ha anche provato 182 forme di chip (pilotaggi, reti speciali, UDP, eventi, `casex`/`casez`, segno, divisioni, latch, chiamate di sistema) alla ricerca di altre cose dimenticate: si fermano o danno le righe del chip.

**Limite.** Un tempo usato come valore ferma `genera.py` anche quando il chip ha il suo `` `timescale `` o `timeunit` e il valore non può cambiare, e anche in una costante che la logica non usa.

### Giro 41 (24/12)

**Pulito**: 0 CRITICO e 0 ALTO dallo specialista gstack e dal revisore esterno (`.../84-...` e `85-...`); 1 MEDIO e 5 BASSO. Con 4 casi in `cases/round41/`:

- Un commento `timing_off` prima di un package (MEDIO, c'era già): i ritardi dei suoi task non contano nel chip e contavano nel guscio (chip `5 q 0`, guscio `8 q 11`). Ora il package copiato ha lo stato del chip
  (`timing_off_before_package`; dal giro 43 `genera.py` si ferma).
- Un commento per Verilator con dentro un altro commento, e `public_flat_rw @(...)`, in un `ifdef` (`comment_in_comment`, `public_with_event_*`).

**Limiti** (fermate di `genera.py` con il loro messaggio): `$exit` in un task che nessuno chiama; `#(10ns)` fra parentesi, che ha la stessa forma di un parametro; un `lint_restore` dentro un package il cui `lint_save` è prima.

### Giro 42 (24/12)

Rilettura delle 20 righe corrette nel giro 41 (un revisore nuovo, con la lista di gstack): **pulito** (0 CRITICO, 0 ALTO), con 1 MEDIO nato in quelle righe (`.../86-...`). Lo stato di `timing_off` in Verilator ricomincia a
ogni file e `lint_save`/`lint_restore` lo salvano insieme agli avvisi: il guscio non lo sapeva, e un package di un altro file perdeva i suoi ritardi (chip `10 q 3`, guscio `5 q 0`). Un commento `public_flat_rw` con un testo dopo conta sempre (`public_with_text_in_ifdef`).

### Giro 43 (24/12)

Un revisore nuovo sulle correzioni del giro 42: **pulito** (0 CRITICO, 0 ALTO), 2 MEDIO e 2 BASSO (`.../87-...`), ancora sullo stato di `timing_off` (un header che finisce, un `lint_save` a metà fra package e chip).
**Cambio di metodo:** tre giri di fila sullo stesso punto rarissimo, quindi il guscio non insegue più quello stato. Se il chip ha un commento `timing_off` **e** un suo package ha ritardi o attese, `genera.py` si ferma e lo dice
(casi `timing_*` in `cases/round41/`); senza ritardi nel package va come prima (`timing_off_no_waits`).

**Limite** (mai un valore, solo avvisi in più o in meno, che fermano la costruzione se il banco non usa `-Wno-fatal`): un `lint_off` o `lint_on` scritto in un header vale, per il package copiato dopo, anche se l'header è finito; e un `lint_save` aperto in un file e chiuso in un altro non si segue.

### Giro 44 (24/12)

Un revisore nuovo sulla fermata del giro 43: **pulito** (0 CRITICO, 0 ALTO), 2 MEDIO e 1 BASSO (`.../88-...`). La fermata non vedeva un `fork` (che con `timing_off` diventa `begin`) né un ritardo dopo un nome come `\w"`:
corretti (`timing_off_fork`, `timing_off_fork_in_class`, `timing_off_escaped_name`). **Limite** (il BASSO): con `timing_off` nel chip ogni `#` di un package conta come ritardo, anche quello di `class C #(...)`: `genera.py` si ferma.

**Prove intere.** Su GitHub Actions (commit `cf0acf4f`, giro 40) `nomi`, `largo`, `largo-piu`, `segno`, `x`, `nomi-rotto`, `pico` e `lettore` passano. `vecchio` e `casi` fallivano per 8 attese vecchie, non per valori diversi:
6 chip per cui `genera.py` doveva fermarsi (un `` `ifdef `` su una chiamata di macro, su un parametro di macro o su un nome incollato, una macro definita con sé stessa, un header che non si trova in un ramo non preso) ora si
confrontano e danno le stesse righe; con la macro definita dal banco le righe sono uguali o il guscio si ferma col suo nome (`cases/round44/`, 12 casi). E `empty_macro_in_operator` ha un `full_case` in una funzione di package, che
dal giro 40 è nel resoconto (ora la prova usa `--accetta-rapporto`). L'ottava cercava nel resoconto una frase che non c'è più
(`macro_verilator`): ora cerca la fermata nel guscio. Quattro di queste attese fallivano senza dirlo: ora `prova_vecchio.sh` stampa la riga di ogni attesa che non torna.

## Prove (MISURATO, Xeon 2,8 GHz, 4 core)

Numeri della corsa di `rifai_g12.sh` (sezione sotto); le prime corse a mano hanno dato gli stessi.

**G2, `prova_nomi.py` (200 cicli a caso per chip):**

| Programma | Nomi | Registri (con copie) | Scambi | Letture uguali a veloce | Scritture di registri, stato uguale all'interprete |
| --- | --- | --- | --- | --- | --- |
| `largo`, F = 1 | 29 | 8 (1 copia) | 0 | 6.600 | 105 |
| `largo`, F = 2 | 29 | 8 (1 copia) | 0 | 6.600 | 123 |
| `gerarchia`, F = 1 | 10 | 2 (0 copie) | 0 | 2.400 | 60 |
| `picorv32`, F = 1 | 169 | 142 (46 copie) | 0 | 38.400 | 105 |
| `picorv32`, F = 2 | 169 | 142 (161 copie) | 91 | 38.400 | 117 |

PicoRV32 con il convertitore della fase 1 di oggi (dopo i commit 47210950 e 5b6af70b di N5); con quello di prima (fino al giro 3) 175
nomi, 148 registri (67 e 147 copie), 89 scambi, 39.600 letture, 84 e 105 scritture: il FNX-IR è cambiato, la prova
passa con tutti e due.

In ogni programma anche gli ingressi scritti da C++ danno lo stesso stato degli ingressi scritti da Python, e i 4
errori (nome sconosciuto, bit sopra la larghezza, scrittura di un'uscita, scrittura di una memoria) si fermano con il
loro messaggio. In `gerarchia` i nomi con il percorso (`u0/q`, `u0/m`, ...) si trovano anche con i punti (`u0.q`).
Con due FNX-IR scritti a mano: due registri `a.b` e `a/b` (la ricerca di `a.b` si ferma, "nome ambiguo"; `a/b` dà il
suo registro); un ingresso, un'uscita e registri che si chiamano `x`, `in:x` e `o` (si caricano e si trovano separati,
ognuno nel suo elenco: `fnxn_trova_in`, `fnxn_trova_out`, `fnxn_trova`).
Versione rotta (`--rotto`, le copie non si scrivono): presa su ogni programma con copie, ai cicli 7-49 ("dopo le
scritture dei registri lo stato è diverso dall'interprete"); `gerarchia`, senza copie, saltato.

**G1 sul chip di prova (`prova_largo.sh`, 5.000 cicli; `prova_largo_piu.sh`, 3.000 cicli):** porte di 1, 4, 7, 33,
64, 65, 128, 130 e 200 bit. Il guscio generato dà la stessa traccia del chip simulato da Verilator (tutte le uscite a
registro a ogni ciclo, 5.000 righe); anche con due istanze con ingressi diversi e con il programma diviso su 2 FPGA. Il
guscio con un bit sbagliato al Vcycle 5 dà una traccia diversa alla riga 5; quello con le uscite in ritardo alla riga 1;
il guscio con il file `.fnxm` di un'altra compilazione si ferma ("non è il file .fnxm da cui è stato generato").
Nota: `largo` diviso su 2 FPGA ha 0 scambi (il compilatore mette tutto su un FPGA); lo scambio fra FPGA dietro il
guscio è provato con PicoRV32 (91 scambi, sotto).

**G1, segno e nomi (`prova_segno.sh`, 5.000 cicli):** `chip/segno.v` ha 5 porte `signed` (lette dal sorgente: `a`,
`b`, `k`, `m`, `s`), un'uscita costante `k` (nel guscio `assign k = 16'hbeef;`, controllata a ogni fronte) e una porta chiamata `g`; il banco
collega le uscite a fili più larghi. Guscio generato: stessa traccia del chip in Verilator; guscio dello stesso FNX-IR
con `--nessun-segno`: diversa in tutte le 5.000 righe (riga 1: `m` = -3 arriva al banco come `fffd` dal chip e dal
guscio con il segno, come `00fd` dal guscio senza; `k` come `ffffbeef` contro `0000beef`).
`genera.py` con il solo `--fnx` si ferma. Un chip scritto a mano con il registro di uscita chiamato `a"b\c?` più un
byte di controllo, con il `.fnxm` in una cartella `cartella "strana"`: il C++ generato ha `"a\042b\134c\077\001"`, il
modulo il percorso con `\040` e `\042`, e il banco dà q = d del ciclo prima per 200 cicli su 200.

**G1, porte come sono scritte nel sorgente (`prova_vecchio.sh`, 3.000 cicli):** `chip/vecchio.v` (porte alla vecchia
maniera, `[0:7]`, `[8:1]`, `m` con il segno solo in `reg signed`, valori iniziali) e `chip/tipi.v` (typedef in un
package `[8:1]`, typedef di typedef `[0:7]`, enum `[0:2]`, parametro di tipo `[0:3]`, typedef signed `[5:2]`, `[0:0]`).
I banchi scrivono le uscite, bit letti con il nome gerarchico e un confronto con segno (`dut.m < 0`, `dut.qs < 0`).
Guscio generato: stessa traccia del chip in Verilator per tutti e due, anche la riga del tempo 0 (`t0 5a 81`). Prese:
il guscio senza intervalli e segno (`--nessun-segno`) dà una traccia diversa (`vecchio` dalla riga del tempo 1,
`tipi` dalla riga 1) e con `tipi` non si costruisce nemmeno (`dut.q1[0]` senza intervallo); il guscio senza valore
iniziale nella dichiarazione si ferma al tempo 0 ("al tempo 0 l'uscita q non vale il valore iniziale"; fino al giro 4,
quando l'`initial` riscriveva le uscite, dava `t0 00 00`). `banco/tb_scrivi.sv` scrive `dut.q = 8'h40` fra due fronti: il chip va
avanti da 41, il guscio si ferma al fronte dopo con il messaggio. `chip/pos.v` con `banco/tb_pos.sv`, che collega le
porte per posizione (`pos dut (clk, q, d, k, e)`): guscio uguale al chip; il guscio con le porte nell'ordine clock,
ingressi, uscite (`--nessun-segno`) dà una traccia diversa dalla riga 1. Con `force dut.k = 8'h01` (k è un registro
nel chip, una costante nel FNX-IR) il chip va avanti con k = 01, il guscio si ferma ("l'uscita costante k e' stata
scritta da fuori"). Con `+define+TEMPO0` `banco/tb_scrivi.sv` scrive `dut.q = 8'h40` al tempo 0: il chip va avanti
da 41, il guscio si ferma al tempo 0. `chip/bl.v` (q scritta con `=` nel fronte) con `banco/tb_bl.sv`, dove q[0] fa
da clock a un'altra istanza e a un processo del banco: guscio uguale al chip (riga 4: `4 04 06 06`); il guscio dello
stesso FNX-IR senza sorgente, che scrive q con `<=`, dà una traccia diversa dalla riga 1. Con lo stesso banco
`chip/bl_corpo.v` e `chip/bl_sempre.v` (fronte nel corpo) sono viste come `=` e danno la traccia del chip;
`chip/bl_ombra.v` (variabile locale `q` scritta con `=`, porta `q` con `<=`) è vista come `<=` e dà la traccia del chip
(riga 4: `4 04 09 09`, diversa da quella di `bl`). `chip/bl_funzione.sv` (q scritta dall'argomento `output` di una
funzione) e `chip/bl_xref.sv` (q scritta con `bl.q = s`) sono viste come `=` e danno la traccia del chip. `chip/ar.v`
(reset asincrono su un registro interno) e `chip/ar_xref.v` (lo stesso con `ar.clk`, `ar.rst`) fermano `genera.py`
("un blocco di ar ha più di un fronte"). `chip/mem_fuori.v` e `chip/sva.sv` fermano `genera.py` ("il convertitore ha
accettato il chip ma dice che nel motore può andare diverso"); `mem_fuori` con `--accetta-rapporto` fa il guscio con
l'avviso nel resoconto e nel modulo. `chip/bit_fuori.v` (2 righe: lettura e scrittura) e `chip/unico.sv` fermano
`genera.py` dall'albero di Verilator; `chip/bit_dentro.v` con `banco/tb_bit.sv` no, e dà la traccia del chip.
`chip/tagliato.v` lo ferma solo il confronto a ingressi a caso (ciclo 3); `chip/caso_pieno.v` dal giro 15 passa, con
"2 tolti" nel resoconto; `bl_corpo.v`
senza `--senza-confronto` si ferma perché il Verilator del confronto non si costruisce; i guscio di `vecchio`, `tipi`,
`pos` e `bl` hanno "8000 cicli uguali" nel resoconto. `chip/reset_ni.v` (reset `rst_ni`, guasto dopo 15 cicli fuori
dal reset) si ferma nella corsa "reset attivi bassi"; `chip/reset_axi.v` nella corsa "aresetn basso, sw_rst alto";
`chip/reset_lungo.v` (guasto dopo 300 cicli fuori dal reset) nella corsa "reset attivi bassi, reset rari solo nel
primo quarto"; `chip/reset_quattro.v` (4 reset) nella corsa "rst_ni basso, rst_aon_ni basso, trst_ni basso, sw_rst_i
alto"; `chip/timer.v` e `chip/trappola.v` in una corsa con i reset; `chip/scala.v` (`timescale` e `define`) con
`banco/tb_scala.sv` compilato dopo dà la stessa riga con il chip e con il guscio;
`chip/generato.v` non si ferma, confronto solo sulle uscite.

**G1, X e Z (`prova_x.sh`, 3.000 cicli, chiamando da C++ `fnxg_largo_ciclo`):** due istanze con gli stessi ingressi,
una pulita e una con 48.108 bit in X o Z (dove l'altra ha 0) e 18.000 pezzi da 32 bit con bit a caso sopra la
larghezza: uscite uguali a ogni ciclo; alla chiusura il guscio elenca i 10 ingressi con X o Z. Con `x_ferma` si ferma
al primo X ("ingresso a7: X o Z al Vcycle 0"). Due copie rotte di `guscio_comune.cpp` sono prese: senza `& ~b` le
uscite si separano al ciclo 3; senza la maschera della larghezza la scrittura si ferma al ciclo 0 ("bit accesi sopra
la larghezza"). Se una copia rotta non si costruisce, la prova esce con 1 (prima, con il ciclo in una sotto-shell,
dava `esito: 0`: revisore esterno del giro 8; provato con una copia che non si compila).

**G1 su PicoRV32 (`prova_pico.sh`, firmware della fase 1, 621.533 cicli):**

| Variante | Esito | `tutto` (6 uscite di G0) | `altre` (7 uscite nuove: 4 registri, 3 costanti) |
| --- | --- | --- | --- |
| chip simulato da Verilator | OK | 05a0b1b32028b015 | 232cf090af3908ad |
| guscio generato | OK, 621.533 Vcycle | 05a0b1b32028b015 | 232cf090af3908ad |
| guscio generato, programma su 2 FPGA (91 scambi) | OK, 621.533 Vcycle | 05a0b1b32028b015 | 232cf090af3908ad |
| guscio con le uscite in ritardo | fermato dal controllo del banco ("G0 base: ERRORE: nessun trap") | - | - |
| guscio con un bit sbagliato al Vcycle 5 (nell'uscita più larga, `mem_addr`) | OK | 5ecfc5aeca77d195 (diversa) | 232cf090af3908ad |
| guscio generato, `tb_base.sv` di G0 | OK | | |
| guscio generato, banco UVM di G0 (UVM 2017) | UVM_ERROR 0, UVM_FATAL 0, impronta 68aff4b0567ced7e | | |

`tutto` è lo stesso valore del chip in Verilator di G0 (`g0-u0/risultati/rifai.txt` r. 11). `altre` è cambiata
rispetto al giro 1 (d8761d28b06f77ad) perché ora conta anche `pcpi_insn` ed `eoi`. `prova_pico.sh` ora controlla che
il ritardo sia preso dal controllo del banco (non da un altro errore) e che la corsa rotta finisca con le impronte
(una delle due impronte deve cambiare). Numeri della corsa del giro 4 (`g12r6/pico-2`), con il convertitore della fase 1
di oggi: `trace_data` ora è una costante, quindi il bit rotto (sempre nell'uscita più larga, la prima a 32 bit) cade in
`mem_addr` e cambia `tutto`. Fino al giro 3, con il convertitore di prima, `trace_data` era un registro, il bit rotto
cadeva lì e cambiava solo `altre` (ee8cbafef9e9b8f5), un'uscita che i banchi di G0 non leggono: è per questo che c'è
`banco/tb_pico_porte.sv`. Tutte le altre impronte sono uguali con i due convertitori.

**Velocità (`misura_velocita.sh`, 10 ripetizioni alternate, `tb_base.sv` di G0; misurata il 22/12 7:32-7:46 UTC sul
guscio del commit 28fe850f, prima delle correzioni dei giri 1-3; non rifatta. Le correzioni aggiungono a ogni fronte il
controllo `fnx_g == null` e un confronto per ogni uscita a registro o costante (13 in PicoRV32), contro un ciclo di circa 67 µs:
STIMATO sotto il rumore della misura, non misurato):** guscio a mano di G0 66,86 µs per
ciclo, guscio generato 67,67 µs; differenza per ripetizione +0,81 µs di media (+1,2%), −0,14 µs di mediana, da −6,17 a
+9,76 (`analisi_velocita.py`, `risultati/`). Quindi nessuna differenza misurabile: il rumore della macchina (deriva da
59,6 a 76,1 µs nella stessa serie) è più grande. Tutti e due sono più lenti dei 37,56 µs misurati da G0 il 21/12 con
lo stesso guscio a mano (`g0-u0/RISULTATI.md` r. 106): la macchina oggi è più lenta, non il guscio (stessa variante; `motore.cpp` e
`g0-u0/guscio/` senza commit dopo il 21/12, `git log`). I numeri assoluti di oggi non vanno usati per la velocità del prodotto.

### Prova a caso dell'ambiente (giro 28, cambio di metodo)

Cosa conta: i casi in cui il banco compilato con il guscio vede un ambiente diverso da quello che vede con il chip
(macro, `ifdef, header e guardie, `+define+`/`-U`, `timescale e le altre direttive, dichiarazioni fuori dai moduli,
nomi dei moduli). Comando: `python -I fuzz_env.py --genera genera.py --work DIR --seeds 100:199 --variants 4 -j 1`:
100 chip a caso, 4 banchi a caso per chip, 400 casi, 62m35s (MISURATO, insieme a `prova_vecchio.sh`), riassunto in
`risultati/fuzz-env-s100-199.txt` (una riga per caso). Ogni banco stampa `$printtimescale`, la riga `q` con `$time`
dopo 3 fronti e il testo di 6 macro (o "no X"); conta "uguale" solo se tutte le righe sono uguali.

| Esito | Casi | Cosa vuol dire |
| --- | --- | --- |
| uguale | 115 | il guscio dà tutte le righe del chip |
| fermato dal guscio | 133 | il guscio non compila e dice quale macro (120: `ifdef` o `define` del chip cambiati dal banco o dalla riga di comando, 1 guardia di un header) o quale modulo (13: `fz_sub` anche nel banco) |
| fermato da `genera.py` | 66 | 35 dichiarazioni fuori dai moduli; 14 un header che include sé stesso in un ramo non preso (G1 segue anche quei rami, e si ferma); 10 macro finali del guscio diverse da quelle del chip (il chip ridefinisce `VERILATOR` o lascia una macro con un `ifdef` dentro: il controllo finale di `genera.py` lo vede e si ferma); 7 il chip da solo non passa il convertitore (usa una macro che solo il banco definisce) |
| scartato | 86 | il chip stesso non compila con quel banco (nessun riferimento) |
| **sbagliato** | **0** | il guscio compila, gira e dà righe diverse dal chip |
| **sbagliato in costruzione** | **0** | il chip compila, il guscio no, senza un nome `FNX_GUSCIO_FERMO` |

Giro 29, con le forme nuove di `fuzz_env.py` (sopra) e le correzioni del giro 29: semi 200:299, 400 casi, 46m57s
(MISURATO, insieme a `prova_vecchio.sh`), riassunto in `risultati/fuzz-env-s200-299.txt`. Due corse prima di questa,
sulle stesse correzioni a metà, hanno trovato i due difetti (a) e (b) del giro 29 (sopra); questa è la corsa intera
dopo, con il `genera.py` che si mette nel repository.

| Esito | Casi | Cosa vuol dire |
| --- | --- | --- |
| uguale | 99 | il guscio dà tutte le righe del chip |
| fermato dal guscio | 105 | 78 macro dell'`ifdef` cambiata dal banco, 9 macro cambiata da `+define+`, 3 guardie, 2 guardie definite dal banco con un altro valore, 8 package `fz_pkg` anche nel banco, 5 modulo `fz_sub` anche nel banco |
| fermato mentre gira | 1 | due fronti del clock nello stesso istante |
| fermato da `genera.py` | 81 | 49 `ifdef su un nome fatto da una chiamata di macro (la forma nuova `SEL2`), 16 dichiarazioni fuori dai moduli, 10 header che include sé stesso, 3 nessun nome da solo spiega il cambio, 3 il chip da solo non passa il convertitore |
| scartato | 114 | il chip stesso non compila con quel banco |
| **sbagliato** | **0** | |
| **sbagliato in costruzione** | **0** | |

Giro 30, con le forme nuove del giro 30 (package con il suo `timescale` e un task con un ritardo, direttiva dopo
un'etichetta o un commento, parametro cambiato dal banco, segnale interno letto o collegato in un `bind`, `bind` senza
collegamenti) e le correzioni del giro 30: semi 400:499, 400 casi, 1h03m (MISURATO dai tempi dei file, 05:34-06:37 UTC, con
PicoRV32 e `prova_vecchio.sh` che giravano insieme), riassunto in `risultati/fuzz-env-s400-499.txt`. La corsa ha
contato 9 "sbagliati in costruzione": tutti erano fermate giuste del guscio (un `bind` o una lettura `dut.fz_cnt` che
trova l'istanza con il nome interno: "Found definition of 'fz_cnt' as a CELL"), che la regola della prova non
conosceva; la regola ora le conosce e guarda solo le righe `%Error` (una riga di avviso `TIMESCALEMOD` nomina anche i
moduli del guscio), e il riassunto è riclassificato con la regola nuova sui file di ogni caso (nessun caso resta
"sbagliato in costruzione"). Durante la corsa `genera.py` è cambiato tre volte (blocchi `generate` senza scope,
moduli non usati senza `fnx_dup_N`, nomi che sono parole riservate): nessuno dei chip della prova ha quelle forme, e
per mostrarlo ogni guscio della corsa è rifatto con il `genera.py` finale e confrontato (`regen_check.sh` in `/home/claude/agw/g30`, fuori dal repository): 51 gusci su 51 uguali (i semi in cui `genera.py` ha fatto un guscio) byte per byte, a parte il percorso del `.fnxm` (MISURATO).

| Esito | Casi | Cosa vuol dire |
| --- | --- | --- |
| uguale | 69 | il guscio dà tutte le righe del chip (fra questi 13 con un `bind` senza collegamenti nel chip, 16 con un `bind` collegato a una porta, 3 con lo stesso valore del parametro, 3 con il task del package con il suo `timescale`) |
| fermato dal guscio | 110 | 74 macro dell'`ifdef` cambiata dal banco, 7 macro cambiata da `+define+`, 15 `bind` o lettura gerarchica di un nome interno, 8 parametro cambiato dal banco, 5 + 1 modulo `fz_sub` anche nel banco (5 con "Parameter not found: FNX_GUSCIO_PLACEHOLDER" sull'istanza della copia dell'albero) |
| fermato mentre gira | 4 | due fronti del clock nello stesso istante |
| fermato da `genera.py` | 89 | 21 `ifdef su un nome fatto da una chiamata di macro, 18 dichiarazioni fuori dai moduli, 16 il chip da solo non passa il convertitore, 15 header che include sé stesso, 10 macro finali diverse, 4 stato del tempo diverso misurato dalle sonde (una forma che il guscio non sa rifare: fermata), 4 due righe di `--dump-defines` con lo stesso nome, 1 Verilator `-E` |
| scartato | 128 | il chip stesso non compila con quel banco |
| **sbagliato** | **0** | |
| **sbagliato in costruzione** | **0** | (9 prima della riclassificazione, sopra) |

Rifatto in un secondo modo: i conteggi della tabella sono quelli stampati da `fuzz_env.py` e quelli contati con
`awk '{print $3}' summary.txt | sort | uniq -c` sul riassunto: uguali. Limite: la prova a caso trova i difetti che i
suoi pezzi sanno scrivere (i nomi e le direttive in `fuzz_env.py`); un pezzo nuovo che un revisore trova si aggiunge
lì. I casi fermati non dicono se fermarsi serviva davvero (se il chip cambiava): sono fermate, non righe sbagliate.

## Dipendenze e cose fuori da G1-G2 (con la soluzione)

1. **Scrittura delle memorie (dipendenza vera, motore).** Il motore non ha una funzione C che scriva una memoria
   (`motore.cpp`, `extern "C"`: solo `fnxm_scrivi_v` e `fnxm_scrivi_c`, sui registri dei core; le memorie sono in un
   vettore suo, `M`). `fnxn_scrivi` su una memoria si ferma con "serve fnxm_scrivi_m". Soluzione: una funzione di 3
   righe nel motore, `fnxm_scrivi_m(m, core, indirizzo, parola)` (stessa forma di `fnxm_scrivi_v`), con la sua prova;
   il file è del motore (fase 2), quindi la aggiunge il suo padrone. Serve per U3 (`uvm_hdl_deposit` su una memoria e
   memorie del chip caricate dal banco, per esempio con `$readmemh` dentro il chip). La lettura delle memorie va già
   (dalla fotografia, `fnxm_stato`).
2. **Uscite che non sono registri: G3** (piano r. 475), come dice il piano. Il guscio di G1 le ferma o, con
   `--senza`, le lascia a X; in un simulatore a 2 stati come Verilator quella X vale 0, e un banco che la legge non se
   ne accorge (revisore esterno del giro 7, BASSO): `--senza` va usato solo per uscite che il banco non legge, come le
   `mem_la_*` di PicoRV32 con i banchi di G0.
3. **Più clock e reset asincrono:** il guscio di G1 campiona solo il fronte di salita del suo clock. Il convertitore
   v0 accetta un reset asincrono su un registro (forma S8c-bis) ma lo legge solo al fronte del clock: se il registro è
   un'uscita il FNX-IR la dà come G3, se è interno il guscio darebbe valori diversi dal chip (revisore esterno del giro
   7, ALTO: chip `10 11 12`, guscio `00 01 02`). Per questo `genera.py` si ferma su ogni blocco con più di un fronte,
   anche scritti con nomi gerarchici (`chip/ar.v`, `chip/ar_xref.v`; con il solo `--fnx` il controllo non c'è, perché manca il sorgente). I chip di FNX-IR
   v2 (N5) vogliono le regole di campionamento di FNX-IR v2 §5 (misurate da N5 con `guscio.py`): è U6 più G3. Il chip
   dell'adder (l'unico banco UVM pubblico che passa oggi il convertitore di N5, `g0-u0/u5/banchi/RISULTATI.md`) ha il
   reset asincrono, e nel suo FNX-IR v2 l'uscita non è un registro: `out sum %15` con `%15 = mux 9 %9 %14 %13` (il
   registro `sum` è `%13`; `/home/claude/agw/u5r/adder.fnx2` r. 34, 19 e 10, scritto da `converti2.py`). Quindi è G3
   (e in più `genera.py` legge solo FNX-IR v0: un chip v2 va prima abbassato, `n5-clock/fnxir2/abbassa.py`).

4. **ISA v4** (`lab/rtl-fpga/isa-v4/`, proposta del 22/12: due Vcycle in volo e stato in doppia copia): se entra nel
   motore, `nomi.cpp` va rifatto sulla forma nuova dello stato (quale copia si legge e si scrive fra due Vcycle). Oggi
   il motore è quello della fase 2, e `nomi.cpp` ne segue le regole.

## Revisioni

| Giro | gstack `review` (full, `--all-specialists`) | Revisore esterno | Cosa è cambiato |
| --- | --- | --- | --- |
| 1 | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 5 BASSO (`docs/rtl-fpga/g1-g2/gstack/01-review-giro1.md`) | PULITO: 0 CRITICO, 0 ALTO, 3 MEDIO, 4 BASSO (`.../02-revisore-esterno-giro1.md`) | ALTO: il segno delle porte si perdeva (letto ora dal sorgente con Verilator, `chip/segno.v` e `prova_segno.sh`). MEDI: nomi scritti nel C++ e nel SV senza escape (`testo_c`, prova con nomi strani); ramo X/Z e nomi ambigui verificabili qui (`prova_x.sh`, prova 7 di `prova_nomi.py`); porta `g` contro il chandle `g` (ora `fnx_g`, porta `g` in `chip/segno.v`); uscite costanti (ora `assign`, PicoRV32 13 uscite su 18). BASSI: ingresso e registro con lo stesso nome (prefisso `in:`); controlli più stretti in `prova_pico.sh`; `fnx_da_v2` tolto da `programma.py`; 27 minuti; frase sull'adder con la riga del suo FNX-IR; `largo` su 2 FPGA ha 0 scambi (PicoRV32 su 2 FPGA dietro il guscio aggiunto). Punti aperti scritti in "NON verificato": fronte al tempo 0 in altri simulatori, uscite prima del primo fronte |
| 2 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 5 BASSO (`.../03-review-giro2.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO (`.../04-revisore-esterno-giro2.md`) | MEDI: porte alla vecchia maniera (`output [7:0] q; reg [7:0] q;`) fermavano `genera.py` (ora lette con `isPrimaryIO`); intervalli `[0:7]` e `[8:1]` scritti `[7:0]` (un bit letto con il nome gerarchico era sbagliato in silenzio: ora l'intervallo del sorgente; `chip/vecchio.v`, `prova_vecchio.sh`). BASSI: tre elenchi di nomi separati e ricerca esatta nel guscio (registro `in:x`, registri `a.b` e `a/b` dietro il guscio: `banco/tb_amb.sv`); valore iniziale delle uscite anche al tempo 0 (nella dichiarazione della porta); `pcpi_insn` è `'bx` nel sorgente e `altre` non distingue costanti da X (scritto); banco UVM solo su 1 FPGA (scritto); velocità misurata sul guscio del giro 1 (scritto); 30% della stima, non un quarto; il guscio legge le uscite dal padrone (scritto); errori del convertitore come messaggio, non traceback |
| 3 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO (`.../05-review-giro3.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO (`.../06-revisore-esterno-giro3.md`) | MEDI: porte con un tipo con nome (typedef, enum, parametro di tipo) perdevano l'intervallo (trovato da tutti e due: ora si segue il tipo, `chip/tipi.v`); un'uscita a registro scritta da fuori cambiava solo la porta (ora il guscio si ferma, `banco/tb_scrivi.sv`; `force` provato a mano). BASSI: porta `[0:0]` scritta senza intervallo (ora `[0:0]`); la prova del tempo 0 non prendeva un guscio senza valore iniziale (ora legge al tempo 0 da un `initial` a parte e una variante senza valore iniziale deve dare un'altra traccia); porta alla vecchia maniera con segno in una prova (`m` in `chip/vecchio.v`); corsa al tempo 0 fra `initial` con un'uscita usata come clock (scritto in "NON verificato"); testi (`in:x`, controlli a ogni fronte e velocità, tempo con i giri 2 e 3). Aperto dal revisore esterno: il banco UVM non l'ha rifatto per il disco pieno (rifatto qui, "Rifatto da zero") |
| 4 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`.../07-review-giro4.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO (`.../08-revisore-esterno-giro4.md`) | ALTO: un banco che collega le porte per posizione dava valori sbagliati in silenzio (le porte erano in ordine clock, ingressi, uscite): ora nell'ordine del sorgente (`chip/pos.v`, `banco/tb_pos.sv`). MEDIO (trovato da tutti e due): un'uscita costante nel FNX-IR, che nel chip è un registro, scritta o forzata da fuori dava un valore diverso dal chip: ora è `reg` con il valore nella dichiarazione e il guscio si ferma (`+define+SCRIVI_K`). BASSI: `force` e `release` su un'uscita che nel chip è un filo (scritto fra i limiti); `--nessun-segno` toglie anche gli intervalli (scritto); le porte struct le ferma il convertitore (testo corretto); tempo con tutte le corse. Aperto: `define` non passati al convertitore (scritto). PicoRV32 con il convertitore di oggi (cambiato da N5 dopo 2f214d97): rifatto, "Rifatto da zero" |
| 5 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`.../09-review-giro5.md`) | NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 2 BASSO (`.../10-revisore-esterno-giro5.md`) | ALTI: una scrittura del banco su un'uscita al tempo 0 era cancellata dall'`initial` del guscio, senza messaggio (rifatto anche da me: chip 41, 42, 43, 44, guscio 5b, 5c, 5d, 5e; ora l'`initial` non riscrive e controlla, `+define+TEMPO0` in `banco/tb_scrivi.sv`); un'uscita che nel chip cambia con `=` nel fronte, usata come clock, dava ingressi diversi (ora `genera.py` la riconosce dall'albero di Verilator e il guscio la scrive con `=`: `chip/bl.v`, `banco/tb_bl.sv`). BASSI: due uscite dello stesso registro scritte da fuori, uscita costante che nel chip è un filo con `force` e `release` (scritti fra i limiti); messaggio "nessun clock" per un chip con solo costanti (corretto); testi su PicoRV32 con 3 costanti e `trace_data` `'bx` (corretti); `chip/pos.v` con le dichiarazioni in un altro ordine dell'intestazione (consiglio, fatto). Il 5° giro non pulito: per la regola dei 5 giri mi sono fermato e l'ho detto; il sesto giro è partito con la scelta consigliata (istruzioni del progetto, "QUANDO SI CHIUDONO LE REVISIONI", sì di Mirco del 22/12: con un rilievo medio, alto o critico si corregge e si rifà il giro) |
| 6 | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO (`.../11-review-giro6.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO (`.../12-revisore-esterno-giro6.md`) | ALTO (trovato da tutti e due): `uscite_bloccanti` vedeva il fronte solo nella lista di sensibilità, non nel corpo (`always begin @(posedge clk); q = ...`, `initial forever @(posedge clk) q = ...`): ora cerca il fronte in tutto il blocco (`chip/bl_corpo.v`, `chip/bl_sempre.v`). MEDIO (tutti e due): le variabili si confrontavano per nome, e una variabile locale con il nome della porta faceva scrivere la porta con `=`: ora per indirizzo (`chip/bl_ombra.v`). BASSI: con il solo `--fnx` il resoconto diceva "[]" (ora "non si sa", anche nel modulo); conto del tempo; U5, ostacoli della MMU (corretto). Aperto: uscita scritta con `=` e ripresa come ingresso dello stesso chip (scritto fra i limiti) |
| 7 | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO (`.../13-review-giro7.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 2 BASSO (`.../14-revisore-esterno-giro7.md`) | ALTI (due diversi): un'uscita scritta dall'argomento `output` di una funzione non era vista come `=` (ora conta ogni scrittura che non è un `<=`, dagli accessi WR e RW dei VARREF; e una funzione o un task che scrive variabili del modulo dal corpo ferma `genera.py`); un reset asincrono su un registro interno dava valori diversi in silenzio (ora ogni blocco con più di un fronte ferma `genera.py`, `chip/ar.v`). Invece di correggere solo i due casi, due regole generali, provate su tutti i chip dei revisori dei giri 6 e 7 (`/home/claude/agw/rev-g12-*6/c`, `*7/c`). MEDIO: banco che legge l'uscita allo stesso fronte, corsa (scritto). BASSI: `--senza` vale 0 in Verilator (scritto); errori del compilatore ora come messaggio; conto del tempo |
| 8 | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 1 BASSO (`.../15-review-giro8.md`) | NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 1 BASSO (`.../16-revisore-esterno-giro8.md`) | ALTO gstack: `uscite_bloccanti` guardava solo i VARREF, non i nomi gerarchici (VARXREF): `bl.q = s` non era visto come `=` e `always @(posedge ar.clk or posedge ar.rst)` non fermava (ora tutti e due, in tutti i punti; `chip/bl_xref.sv`, `chip/ar_xref.v`). ALTI esterno (stessa causa): `programma.py` buttava il rapporto del convertitore, e una scrittura in memoria con un indice più largo (avviso H6: chip `a8`, guscio `af`) o un'asserzione concorrente del chip persa passavano in silenzio: ora `genera.py` legge il rapporto e si ferma su avvisi e scartate con un effetto, `--accetta-rapporto` per andare avanti scritto (`chip/mem_fuori.v`, `chip/sva.sv`). BASSI: docstring di `uscite_bloccanti` (corretta); `prova_x.sh` dava `esito: 0` se una copia rotta non si costruiva (ora niente sotto-shell e servono le due righe fallite) |
| 9 | NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 2 BASSO (`.../17-review-giro9.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 0 BASSO (`.../18-revisore-esterno-giro9.md`) | ALTO (trovato da tutti e due): un bit o un pezzo di un vettore letto o scritto con un indice che può uscire dava valori diversi in silenzio, e il convertitore non lo dice nel rapporto (ora `controlla_albero` lo trova nell'albero di Verilator e ferma `genera.py`; `chip/bit_fuori.v`, e `chip/bit_dentro.v` che non si deve fermare). ALTO gstack, MEDIO esterno: `unique`, `priority` e `full_case parallel_case` sono asserzioni implicite perse (ora fermano `genera.py`, `chip/unico.sv`; il testo sulle asserzioni immediate corretto). BASSI: il perché di `mw5` (corretto: il banco manda l'indice fuori, la traccia è uguale lo stesso); con `--fnx` e `--verilog` insieme il rapporto manca (scritto) e `--accetta-rapporto` con il solo `--fnx` ora è un errore |
| 10 | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO (`.../19-review-giro10.md`) | NON PULITO: 0 CRITICO, 2 ALTO, 0 MEDIO, 0 BASSO (`.../20-revisore-esterno-giro10.md`) | ALTI (tre diversi, stessa causa dei giri 8 e 9: il convertitore traduce diverso da Verilator senza dirlo): indice con segno (`EXTENDS`), indice già tagliato nell'albero di Verilator, attributo `(* full_case *)` che CIRCT usa come la sintesi. Invece di un controllo in più per ogni caso, `genera.py` fa ora il confronto della fase 1 a ingressi a caso fra chip e FNX-IR prima di scrivere il guscio (`confronto_casuale.py`): prende tutti gli 11 chip dei revisori; in più `EXTENDS` nel controllo del sorgente. MEDIO: un `unique case` con `default` e rami costanti fermava per sbaglio (ora no). BASSI: 22 chip cambiati, non 20 (corretto); 107%, non 108% (corretto) |
| 11 | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 1 BASSO (`.../21-review-giro11.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO (`.../22-revisore-esterno-giro11.md`) | ALTO (trovato da tutti e due): il confronto a ingressi a caso indovinava il verso del reset dal nome, e con `rst_ni`, `rst_l`, `nrst`, `rstb` il chip restava in reset quasi sempre (ora una corsa con tutti i bit a caso e due con i reset nei due versi, `chip/reset_ni.v`). MEDI: registri in un `generate` fermavano con un messaggio falso (ora confronto solo sulle uscite, scritto, `chip/generato.v`); bit mai confrontati in modo stretto non detti (ora nel resoconto). BASSO: `--cicli-confronto 0` (ora si ferma) |
| 12 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`.../23-review-giro12.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO (`.../24-revisore-esterno-giro12.md`) | ALTO esterno, MEDIO gstack (stesso caso): i reset dei bus AXI (`aresetn`, `S_AXI_ARESETN`, `HRESETn`, `PRESETn`) non si riconoscevano e il guscio diverso dal chip passava (ora `rst` o `reset` in qualunque punto del nome). MEDIO esterno, BASSO gstack: due reset di verso opposto, con le sole corse tutti alti e tutti bassi uno restava sempre attivo (ora una corsa per ogni combinazione dei versi; `chip/reset_axi.v`). BASSO (tutti e due): i numeri dei bit mai stretti di PicoRV32 erano del giro 11 (corretti con quelli di `g12r14`) |
| 13 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`.../25-review-giro13.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO (`.../26-revisore-esterno-giro13.md`) | ALTO esterno: con i reset rari in tutta la corsa il chip non restava mai fuori dal reset più di 264 cicli e un guasto dopo un contatore a 300 passava (ora reset rari solo nel primo quarto; `chip/reset_lungo.v`). BASSO gstack: con 4 reset 8 combinazioni a caso ne davano 6 diverse (ora tutte le 16; con di più tutti uguali e uno diverso). BASSO gstack: commenti di `confronta` e di `MAX_COMBINAZIONI` vecchi (corretti) |
| 14 | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 1 BASSO (`.../27-review-giro14.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO (`.../28-revisore-esterno-giro14.md`) | ALTO gstack: con i reset rari solo nel primo quarto un processore che va in trap lavorava pochi cicli e un guasto passava (ora due corse per verso, e 8000 cicli di serie; `chip/trappola.v`, `chip/timer.v`, `prova_semi.py`). ALTO esterno: il guscio non aveva il `timescale` e i `define` del file del chip, e un banco compilato dopo cambiava senza avvisi (ora li ripete; `chip/scala.v`, `banco/tb_scala.sv`). BASSO gstack: le 16 combinazioni con 4 reset senza prova (ora `chip/reset_quattro.v`) |
| 15 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`.../29-review-giro15.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO (`.../30-revisore-esterno-giro15.md`) | ALTO esterno: `timeunit`/`timeprecision` fuori dal modulo si perdevano come il `timescale` (ora ripetuti; `chip/unita.sv`). MEDIO esterno: un `(* full_case *)` dietro un indirizzo fisso a 32 bit il confronto a ingressi a caso non lo toccava e il guscio dava `22` invece di `00` (ora il convertitore riceve il chip senza `full_case`/`parallel_case`, che il simulatore ignora; `chip/registro_fisso.v`; i chip dei reset hanno un altro guasto). BASSO esterno: `unconnected_drive` non valeva per le porte del guscio (ora anche in testa; `chip/spinta.v`). BASSO gstack: `verilator -E` senza `-Wno-fatal` fermava un chip con una macro ridefinita (corretto). BASSO gstack: "circa 40 volte" nella docstring, con 8000 cicli circa 160 (corretto) |
| 16 | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO (`.../31-review-giro16.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 0 BASSO (`.../32-revisore-esterno-giro16.md`) | ALTO esterno: `always @(* )` con uno spazio preso per un attributo fino al primo `*)` (ora non è un attributo; `chip/stella_spazio.v`). ALTO gstack: `timeunit` dentro il modulo del chip, che in Verilator vale per i moduli dopo (ora dentro il modulo del guscio; `chip/unita_dentro.sv`). MEDIO gstack: `full_case` solo da un `include` passava (ora il controllo parte sempre; `chip/attributo_include/`). BASSO gstack: `include "../"` rotto dalla cartella delle copie (ora la copia sta accanto al file vero). BASSO gstack: il motivo dell'ATTENZIONE su più righe rompeva il commento del guscio (ora su una riga). Note: commenti dei chip dei reset e della docstring del confronto (corretti) |
| 17 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`.../33-review-giro17.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`.../34-revisore-esterno-giro17.md`) | MEDIO gstack: con due voci tolte in coda restava una virgola (`(* keep, *)`), il convertitore si fermava e G1 tornava al file vero (ora la virgola resta solo fra due voci tenute; 0 sbagliate su 2.340 liste provate; `chip/attributo_tre.v`). BASSO gstack: il messaggio dell'ATTENZIONE nominava la copia (corretto). BASSO gstack: con SIGTERM la copia restava (ora si cancella, provato: uscita 143, nessuna copia). BASSO esterno: `unique case` con tutti i valori senza `default` fermava (ora no; `chip/unico_tutti.sv`). BASSO esterno: frase sulle X in Verilator (corretta) |
| 18 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`.../35-review-giro18.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO (`.../36-revisore-esterno-giro18.md`) | MEDIO esterno: un `+define+` del banco che il file del chip controlla con `ifdef` (anche per il `timescale`) cambiava il chip e non il guscio, senza avvisi (ora il guscio non compila e dice quale macro; `chip/macro_banco.v`, `banco/tb_macro_banco.sv`). BASSO gstack: SIGTERM mentre la copia si scrive o si cancella la lasciava (ora no: 0 su 3 con 150 MB). BASSO gstack ed esterno: "tutti gli stati di un enum" falso con meno stati dei valori dei bit (testo corretto: lì si ferma). Aperti, non contati: `full_case = "a,b"` con una virgola nel valore; con la cartella non scrivibile il messaggio nominerebbe la cartella temporanea; `$urandom` del banco spostato da Verilator quando il chip non legge un ingresso; simulatori diversi da Verilator non provati |
| 19 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO (`.../37-review-giro19.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO (`.../38-revisore-esterno-giro19.md`) | MEDIO gstack ed esterno: il controllo delle macro fermava il guscio quando il banco, compilato prima, include lo stesso header del chip (ora solo le macro che cambiano il chip con `-D`/`-U`; `chip/macro_header/`). MEDIO esterno: il convertitore non ha `VERILATOR` e il FNX-IR prendeva l'altro ramo, con il controllo al contrario (ora gliela dà `genera.py`; `chip/macro_verilator.v`). BASSO gstack: dopo la cancellazione SIGTERM sbloccato sempre (ora la maschera di prima). BASSO esterno: guardia di un header definita dal banco (scritta fra i limiti, con il motivo). Aperti: `define` senza `ifdef` cambiato da `+define+` (scritto); `__slang__` (scritto) |
| 20 | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 1 BASSO (`.../39-review-giro20.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO (`.../40-revisore-esterno-giro20.md`) | ALTO (tutti e due): la correzione del giro 19 toglieva dal controllo il valore di serie di una macro (`ifndef PASSO` / `define PASSO 8'h01`): con `+define+PASSO=8'h05`, o un file della scheda compilato prima, chip `q 45`, guscio `q 41` senza avvisi. MEDIO esterno: due macro una dentro l'altra, nessuna controllata. Cambio di strada (sì di Mirco del 23/12 alla proposta del coordinatore, per un ALTO): si controllano tutte le macro provate dal chip, tranne due forme provate (`chip/macro_serie.v`, `chip/macro_dentro.v`, `chip/macro_header/`). BASSO (tutti e due): "15 macro" di PicoRV32 erano 12 nel giro 19 (ora di nuovo 15, testo corretto) |
| 21 | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO (`.../41-review-giro21.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO (`.../42-revisore-esterno-giro21.md`) | MEDIO (tutti e due): un `ifdef` scritto dentro il corpo di un `define` non si vedeva più (ora sì; `chip/macro_corpo.v`). BASSI gstack: `include` cercati in un ordine diverso da Verilator (ora come Verilator, e con due file diversi con lo stesso nome si controllano tutte); un file compilato prima include l'header e toglie una sua macro (ora il guscio controlla lo stato che l'header lascia; `banco/prima_macro_header_tolta.sv`); "non si toglie niente" (testo corretto) |
| 22 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (`.../43-review-giro22.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO (`.../44-revisore-esterno-giro22.md`) | Giro pulito con solo BASSI: per la regola di chiusura (sì di Mirco del 22/12) si correggono, si rifanno le prove automatiche e si chiude senza un altro giro. BASSI gstack: header cercato anche nella cartella di lavoro (ora solo nelle `-I`); testo del limite della guardia ormai falso (corretto); docstring e resoconto (corretti). BASSI esterno: `undef` del chip non ripetuto nel guscio (ora sì, provato: `chip/macro_tolta.v`); `timescale` più fine in un sotto-modulo cambia solo `%t` (scritto fra i limiti con il motivo). Aperti: segnali interni letti dal banco (scritto) |
| da capo (23/12) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO (`.../45-revisione-da-capo-gstack.md`) | NON PULITO: 0 CRITICO, 1 ALTO (`.../46-revisione-da-capo-esterno.md`) | Revisione da capo chiesta dal piano (fase finita molto dopo la stima) e da Mirco, fatta da chi non ha scritto il codice, con la domanda "la struttura regge o sono 22 giri di toppe?". Risposta di tutti e due: il nucleo regge (guscio, C++, nomi, controlli del convertitore); le ~250 righe di preprocessore fatte a mano con le espressioni regolari sono toppe. Si rifà solo quella parte: un solo testo di `verilator -E` per convertitore, confronto e controlli. ALTO gstack: macro fra file diversi (circt-verilog senza `--single-unit`), chip `q 42`, guscio `q 41`; corretto con il testo unico, `chip/ordine/`. ALTO esterno: precisione più fine in un sotto-modulo, 40 contro 38 fronti; corretto con il modulo vuoto di precisione, `chip/precisione.v`, `chip/precisione_due/`, e fermata per la forma non provata `chip/precisione_dentro.sv`. MEDIO gstack: header diverso scelto dal `-I` del banco; limite scritto (il guscio non compila i file del chip) con l'elenco dei file letti e il loro sha256 nel resoconto. BASSO gstack: nessuna opzione `-I`; aggiunta, `chip/separati/`. Note senza voto: parametro `da` non usato in `trova` (tolto); `except ErroreGuscio: raise` non è inutile (evita che l'errore venga riscritto come errore del compilatore: commento aggiunto); `(* attr *) module` non riconosciuto come inizio di modulo (ora sì); il ramo `alias`/istanze di `uscite_bloccanti` non si raggiunge (già scritto, resta come seconda difesa) |
| 23 | NON PULITO: 0 CRITICO, 2 ALTO, 1 MEDIO, 2 BASSO (`.../47-review-giro23.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 0 BASSO (`.../48-revisore-esterno-giro23.md`) | Stesso tipo di problema della revisione da capo (precisione del tempo): per la regola di Mirco del 23/12 si cambia metodo, lo stato del tempo e delle macro si misura con le sonde di Verilator invece di calcolarlo (sopra, "Stato del tempo misurato"). ALTO gstack R1 e esterno R1 (lo stesso): modulo vuoto anche dopo un `timescale senza moduli, chip 25 fronti, guscio 21; `chip/tempo_coda.v`, `chip/tempo_defs/`. ALTO gstack R2: `resetall prima del modulo, chip 21, guscio 25; `chip/tempo_resetall.v`. MEDIO gstack R3: `begin_keywords si fermava sempre; `chip/parole.v`. MEDIO esterno R2: cartella di lavoro dopo le cartelle dei file; `chip/cartella_lavoro/`. MEDIO esterno R3: header con valore di serie preso per una guardia; `chip/serie_header/`. BASSI gstack: commento di `chip/precisione.v` con i numeri a rovescio, commenti di `attributo_include` e `prova_vecchio.sh` vecchi; corretti. La skill `review` è partita "forked" e ha dato al revisore solo un elenco con 1 rilievo: le prove le ha fatte il revisore stesso, scritto nel rapporto |
| 24 | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO (`.../49-review-giro24.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 4 BASSO (`.../50-revisore-esterno-giro24.md`) | Il metodo delle sonde regge, una sonda era troppo grossa. ALTO gstack: sotto-modulo che prende il `timescale del file prima (sonda a 10ns/10ps non lo vedeva); sonda a 1s/1fs e modulo `fnx_eredita_TOP`, `chip/eredita/`. MEDIO gstack: guardia `define X_VH 1` non più riconosciuta (regola nuova: X mai usata come `X), `chip/macro_header/` di nuovo "q 51". BASSO gstack: `serie_header` senza `-I` nello script. MEDI esterni: `undefineall` non letto (`chip/undefineall.v`), `ifdef` sul parametro di una macro (fermata, `chip/macro_parametro.v`). BASSI esterni: `undefineall` in fondo (`chip/undefineall_coda.v`), `resetall`/`nounconnected_drive` in testa (`chip/resetall_spinta.v`), `VERILATOR_TIMING` (`--timing`, `chip/verilator_timing.v`), testo vecchio sulle cartelle degli include. Tutti con la prova dei revisori rifatta prima e dopo la correzione |
| 25 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO (`.../51-review-giro25.md`) | PULITO: 0 CRITICO, 0 ALTO, 3 MEDIO, 0 BASSO (`.../52-revisore-esterno-giro25.md`) | Pulito per tutti e due, ma con MEDI provati (chip `q 42`, guscio `q 41`), quindi si corregge e si rifà il giro. MEDI, gli stessi nei due rapporti: il ramo prudente con un `include` non trovato perdeva i controlli dei giri 21 e 24 (ora fermata, `chip/include_mancante.v`); `ifdef` su un nome incollato (fermata, `chip/macro_incollata.v`); guardia provata anche fuori dall'header (ora controllata, `chip/guardia_provata/`). BASSI gstack: `undefineall` in un ramo non preso o in una macro (ora misurato, `chip/undefineall_ramo.v`, `chip/undefineall_macro.v`); "rifatto da zero" scritto prima della corsa (la corsa di questo giro è sotto, "Rifatto da zero"). Stesso tipo di MEDIO dal giro 21 (forme di `ifdef`): cambio di metodo, ogni forma non letta con sicurezza ferma `genera.py` |
| 26 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO (`.../53-review-giro26.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO (`.../54-revisore-esterno-giro26.md`) | Pulito per tutti e due, ma con MEDI provati, quindi si corregge e si rifà il giro. MEDI: `` `ifdef \ `` con il nome a capo e `` `ifdef `SCELTA `` dentro un `define`, un commento `// ... \` in una macro con un `ifdef` sul parametro (tutti chip `q 42`, guscio `q 41`); una guardia provata fuori dall'header con l'header in un ramo non preso; "rifatto da zero" con l'ultima corsa del giro 22. BASSI: regressione su un header con la guardia scritta anche intorno all'`include`; `undef` dentro una macro; `endif` in una stringa; `endmodule module TOP` sulla stessa riga; un commento `\` in una macro fermava `genera.py`. Terzo giro di fila con lo stesso tipo di MEDIO (forme di `ifdef`): secondo cambio di metodo, le macro del banco si misurano con il preprocessore di Verilator (sopra, "macro"); trovato misurando che un `+define+` vince sui `define del chip, ora controllato. Chip nuovi: `chip/macro_name_next_line.v`, `chip/macro_name_from_macro.v`, `chip/guard_untaken/`, `chip/guard_around_include/`, `chip/undef_in_macro.v`, `chip/comment_backslash_param.v`, `chip/directive_in_string.v`, `chip/endmodule_same_line.v`, `chip/comment_backslash_macro.v`, `chip/header_untaken_branch/` (un nome provato solo in un header che Verilator legge quando un'altra macro è definita: lo vede la lettura che segue ogni `include`). `prova_vecchio.sh` (30 min, MISURATO) ha trovato un errore del controllo nuovo: con `` `define OPZ `ifdef `SCELTA ... `` il guscio si fermava anche senza `+define+`, perché `SCELTA` era definita solo dopo il modulo; ora il guscio ripete i `define` del chip prima del controllo |
| 27 | NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 2 BASSO (`.../55-review-giro27.md`) | PULITO: 0 CRITICO, 0 ALTO, 4 MEDIO, 4 BASSO (`.../56-revisore-esterno-giro27.md`) | ALTO: la regola del giro 26 su `` `ifndef X `include "h" `endif `` prendeva la guardia di un altro header (chip `q 42`, guscio `q 41`; ora le guardie si misurano includendo l'header, `chip/guard_other_header/`). MEDI: tre nomi che contano solo insieme (`chip/three_names.v`); nome incollato (tutti e due, `chip/pasted_name.v`); guardia provata fuori con `` `ifdef \ `` a capo (`chip/guard_tested_next_line/`); `undef` in fondo al secondo file di un chip (`chip/undef_last_file/`); `+define+` con il valore finale del chip (`chip/redefined_at_end.v`); una macro del banco che cambia solo quello che il chip lascia dopo (`chip/state_after_chip.v`). BASSI: `__LINE__` in una macro (tutti e due, `chip/line_macro.v`); `protect` in un commento (`chip/protect_comment/`); due file che ridefiniscono una macro fermavano `genera.py` (`chip/two_files_redefine/`); `SV_COV_OK` con `+define+` (`chip/verilator_macro.v`); trovato da me: un `+define+` con un altro valore (`chip/define_value_at_end.v`); "rifatto da zero" con l'ultima corsa del giro 22 (corsa nuova sotto). Ancora lo stesso tipo (macro): la misura del giro 26 resta, e si allarga (sonda dopo il chip, guardie incluse, ripetizione, ultimo elenco di `--dump-defines`, valore sentinella) invece di aggiungere regole scritte a mano; due regole a mano sono tolte |
| 28 | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO (`.../57-review-giro28.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 4 MEDIO, 2 BASSO (`.../58-revisore-esterno-giro28.md`) | ALTO, tipo nuovo: dichiarazioni fuori dai moduli (`import` a livello di file, `localparam`), che Verilator divide con i file del banco (chip `q 45`, guscio `q 41`): ora `genera.py` si ferma (`chip/unit_import.sv`, `chip/unit_localparam.sv`). MEDI: elenco di `--dump-defines` tagliato male con una riga `define nel corpo di una macro (tutti e due), `ifdef su una macro con argomenti (ora si ferma), macro di Verilator tolte con `-U` e `--no-timing` (ora misurate così), macro del banco che fa definire al chip una macro per i file dopo (ora si confrontano testo e macro finali), modulo del banco con il nome di un modulo del chip (ora segnaposto nel guscio, che si ferma). BASSI: direttiva dopo `endmodule` sulla stessa riga, macro di Verilator usata come valore, macro lasciata e mai usata che fermava, "Rifatto da zero" non aggiornato (ora sì). Per la regola di Mirco (stesso tipo di problema in due giri) si cambia metodo: prova a caso `fuzz_env.py` (sezione "Prova a caso dell'ambiente"). |
| 29 | NON PULITO: 0 CRITICO, 1 ALTO, 4 MEDIO, 4 BASSO (`.../59-review-giro29.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 3 BASSO (`.../60-revisore-esterno-giro29.md`) | ALTO esterno: una macro che finisce con una riga vuota si mangiava la macro dopo (nato dal giro 28). ALTO gstack e MEDIO esterno: una dichiarazione sulla stessa riga di una direttiva sfuggiva all'arresto del giro 28. MEDI: righe del corpo di una macro lette male in `--dump-defines` (due casi), `ifdef su una chiamata di macro attraverso un'altra, package del chip senza i suoi nomi nel guscio, `endmodule : nome`. BASSI: nome con escape, banco che usa un tipo del package del chip, fronti doppi, conti e una frase di questo file. Porta `enum` scritta come limite, con la soluzione. Quarto cambio di metodo: l'elenco delle macro si legge esatto (corsa con un file vuoto in fondo e `ifdef per nome) invece che con regole; `fuzz_env.py` con le forme nuove ha trovato altri due difetti, corretti, poi 400 casi nuovi con 0 sbagliati. |
| 30 | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 0 BASSO (`.../61-review-giro30.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 0 BASSO (`.../62-revisore-esterno-giro30.md`) | Tipi nuovi, non lo stesso dei giri 28-29. ALTO gstack: il package del chip copiato dopo il modulo del guscio prendeva il `timescale` del guscio (chip `at 3030000`, guscio `at 33000`): ora gli altri elementi del chip stanno dalla stessa parte del modulo in cima, nell'ordine del chip e con le sue direttive in mezzo (`chip/package_timescale/`). MEDIO gstack: direttiva dopo `endmodule : nome` o dopo un commento sulla stessa riga non ripetuta (chip `y 1`, guscio `y 0`; `chip/end_label_directive.v`, `chip/comment_directive.v`). ALTO esterno: `bind` del banco collegato a un segnale interno del chip, filo implicito a 0 nel guscio: ora un'istanza con ogni nome interno, e la copia dell'albero delle istanze del chip per i `bind` senza collegamenti (`chip/bind_inner.v`, `chip/bind_sub.v`, `chip/hierarchy.v`). MEDIO esterno: parametro del chip cambiato dal banco con `-Wno-PINNOTFOUND` (chip `q 24`, guscio `q 8`): ora i parametri sono nel guscio e un valore diverso non si costruisce (`chip/top_parameter.v`). Nota senza prova dell'esterno su `stop_run` (vedi sopra). Forme nuove in `fuzz_env.py` |
| 31 | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 5 BASSO (`.../63-review-giro31.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 5 BASSO (`.../64-revisore-esterno-giro31.md`) | ALTO di tutti e due: un `bind` che usa un nome importato da un package o un valore di enum trovava un filo a 0 (sezione "Giro 31"). Stesso tipo del giro 30: cambio di metodo, `fuzz_scope.py`. |
| 32 | NON PULITO: 0 CRITICO, 2 ALTO, 4 MEDIO, 5 BASSO (`.../65-review-giro32.md`) | NON PULITO: 0 CRITICO, 2 ALTO, 2 MEDIO, 4 BASSO (`.../66-revisore-esterno-giro32.md`) | Ancora nomi del chip visti dal banco, più i parametri con intervalli e segno (sezione "Giro 32"); `fuzz_scope.py` più severa. |
| 33 | NON PULITO: 0 CRITICO, 2 ALTO, 4 MEDIO, BASSI (`.../67-review-giro33.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 3 MEDIO, 1 BASSO (`.../68-revisore-esterno-giro33.md`) | ALTO: parametro cambiato con lo stesso numero in un'altra larghezza; blocchi con lo stesso nome (sezione "Giro 33"). |
| 34 | NON PULITO: 0 CRITICO, 2 ALTO, 5 MEDIO, BASSI (`.../69-review-giro34.md`) | NON PULITO: 0 CRITICO, 2 ALTO, 2 MEDIO, 3 BASSO (`.../70-revisore-esterno-giro34.md`) | ALTI: uscite costanti a 0 al tempo 0 (nato dal giro 33) e macro di un header cambiata dal banco (vecchio). Cambio di metodo: il tempo 0 si misura con il chip (sezione "Giro 34"). |
| 35 | NON PULITO: 0 CRITICO, 1 ALTO, alcuni MEDIO e BASSO (`.../71-review-giro35.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 1 BASSO (`.../72-revisore-esterno-giro35.md`) | ALTI: `timescale` in un header già letto dal banco (vecchio, dello stesso tipo dei giri 18-34) e nome base delle celle di una netlist (nato dal giro 34). Cambio di metodo: il guscio ripete le direttive del chip (sezione "Giro 35"). |
| 36 | NON PULITO: 0 CRITICO, 2 ALTO, 11 MEDIO, una decina di BASSO (`.../74-review-giro36.md`) | PULITO: 0 CRITICO, 0 ALTO, 5 MEDIO, 1 BASSO (`.../75-revisore-esterno-giro36.md`) | ALTI, nati dal giro 35: macro del banco fatta con un'altra macro che il chip cambia; `__LINE__` in una macro usata in un package (sezione "Giro 36"). Il metodo resta; i contesti provati da `genera.py` e le prove sono più larghi. |
| 37 | PULITO: 0 CRITICO, 0 ALTO, circa 8 MEDIO, una decina di BASSO (`.../76-review-giro37.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO (`.../77-revisore-esterno-giro37.md`) | MEDI corretti (sezione "Giro 37"); le correzioni passano da un revisore nuovo (giro 38). |
| 38 | PULITO: 0 CRITICO, 0 ALTO, 4 MEDIO, 5 BASSO (`.../78-review-giro38.md`) | PULITO: 0 CRITICO, 0 ALTO, 3 MEDIO, 1 BASSO (`.../79-revisore-esterno-giro38.md`) | MEDI, quasi tutti fermate senza motivo nate nel giro 37, corretti (sezione "Giro 38"). |
| 39 | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 6 BASSO (`.../80-review-giro39.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO (`.../81-revisore-esterno-giro39.md`) | ALTO vecchio: il ritardo su un filo dimenticato dal convertitore. Corretto con i MEDI (sezione "Giro 39"). |
| 40 | NON PULITO: 0 CRITICO, 1 ALTO, 2 MEDIO, 4 BASSO (`.../82-review-giro40.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 2 BASSO (`.../83-revisore-esterno-giro40.md`) | Lo stesso ALTO: i controlli non guardavano interface e package. Corretto (sezione "Giro 40"). |
| 41 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (`.../84-review-giro41.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`.../85-revisore-esterno-giro41.md`) | MEDIO corretto (sezione "Giro 41"). |
| 42 | (solo il revisore qui a destra, con la lista di gstack: 20 righe) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO (`.../86-revisore-giro42.md`) | MEDIO e BASSO corretti (sezione "Giro 42"). |
| 43 | (solo il revisore qui a destra, con la lista di gstack: 30 righe) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO (`.../87-revisore-giro43.md`) | Terzo giro sullo stesso punto: cambiato metodo, `genera.py` si ferma (sezione "Giro 43"). |
| 44 | (solo il revisore qui a destra, con la lista di gstack: 25 righe) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 1 BASSO (`.../88-revisore-giro44.md`) | MEDIO corretti, BASSO scritto come limite (sezione "Giro 44"). |
| 45 | (solo il revisore qui a destra, con la lista di gstack: 5 righe e le prove spostate) | PULITO: nessun rilievo di nessun voto (`.../89-revisore-giro45.md`) | Niente da correggere. |
| 46 | (solo il revisore qui a destra, con la lista di gstack: solo prove cambiate) | PULITO: nessun rilievo di nessun voto (`.../90-revisore-giro46.md`) | Niente da correggere. |
| 47 | PULITO: nessun rilievo di nessun voto (`.../91-review-giro47.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`.../92-revisore-esterno-giro47.md`) | Giro di chiusura, completo, su tutto quello cambiato dal giro 41. Il BASSO c'era già: scritto come limite (sezione "Giro 43"). **G1-G2 chiuso.** |

## Rifatto da zero

**Chiusura (24/12, codice del commit `6d943c67`, giro 47; MISURATO).** Tutte le 11 prove passano. Sul container: `nomi` 323 s, `nomi-rotto` 330 s, `largo` 59 s, `largo-piu` 90 s, `segno` 30 s, `x` 57 s, `lettore` 176 s, `casi`
315 s, `vecchio` 604 s; `pico` su GitHub Actions 12 minuti; `scope` 31 semi (4500:4530), nessun valore diverso. `vecchio` aveva una sola attesa che non tornava (una frase del resoconto che non c'è più): corretta quella riga e riprovata da sola, non l'intera corsa.
Prova a caso `fuzz_env.py`, semi 13200:13249: 200 casi, 24 uguali, 87 fermate con il loro messaggio, 89 scartati (il chip non gira), 0 sbagliati. I semi 13250:13699 e gli altri di `fuzz_scope.py` girano su GitHub Actions
(corsa 51668821484).

`bash rifai_g12.sh CARTELLA_NUOVA` rifà tutte le prove (nomi, nomi con la versione rotta, chip di prova, altre prove
sul chip di prova, segno e nomi, X e Z, porte come sono scritte nel sorgente con le scritture da fuori e le uscite
scritte con `=`, PicoRV32 con i banchi di G0 e quello UVM). Corsa del 24/12 sul commit `5d13fb85` (correzioni del
giro 29, con i 13 chip del giro 29 in `prova_vecchio.sh`), in `/home/claude/agw/g30r1`: 8 passi su 8 come attesi,
uscita 0, 7.077 s (225 + 240 + 90 + 166 + 80 + 84 + 4.512 + 1.680; MISURATO, con le correzioni e le prove del giro
30 che giravano insieme, quindi più lenta). Il riassunto è in `risultati/risultato-rifai.txt`. Corsa del 24/12 sul commit `4a890fbe` (correzioni del
giro 28, con i 12 chip del giro 28 in `prova_vecchio.sh`), in `/home/claude/agw/g29r1`: 8 passi su 8 come attesi,
uscita 0, 5.858 s (222 + 226 + 73 + 120 + 75 + 73 + 4.103 + 966; MISURATO, con le revisioni del giro 29 che giravano
insieme). Il riassunto è in `risultati/risultato-rifai.txt`. Corsa del 23-24/12 sul commit `4d5ed132` (correzioni del
giro 27, con i 22 chip di prova dei giri 26-27 in `prova_vecchio.sh`), in `/home/claude/agw/g28r1`: 8 passi su 8 come
attesi, uscita 0, 4.851 s (221 + 230 + 86 + 143 + 73 + 68 + 3.008 + 1.022; MISURATO, con altre prove che giravano
insieme sulla stessa macchina, quindi i tempi sono più lunghi del solito). Corsa del 23/12 dopo le correzioni dei BASSI del giro 22 (l'ultima: il giro 22 è pulito per tutti e due con solo
BASSI, quindi si chiude senza un altro giro), in `/home/claude/agw/g22r1` (15:05-15:44 UTC): 8 passi su 8 come attesi,
uscita 0, 2334 s (244 + 233 + 60 + 136 + 58 + 58 + 877 + 668). Il riassunto è in `risultati/risultato-rifai.txt`. Riga
nuova: `macro_tolta` (con il file prima che definisce la stessa macro, "q 41, MT_PIU non definita" con il chip e con il
guscio).
Corsa del 23/12 dopo le correzioni del giro 21, in
`/home/claude/agw/g21r1` (13:37-14:14 UTC): 7 passi su 8 come attesi; `vecchio` si è fermato per due errori di
`prova_vecchio.sh` stesso (un blocco nuovo usava la variabile `MH` e il guscio di `macro_header` prima che ci fossero:
"MH: unbound variable", poi "Cannot find file"), non di G1. Corretto lo script, `prova_vecchio.sh` rifatta da sola in
`/home/claude/agw/g21r1-vecchio` (14:28-14:42 UTC): uscita 0, 826 s. In tutto 2.299 s (229 + 237 + 61 + 118 + 46 + 48 +
826 + 734). Il riassunto, con la corsa rifatta in fondo, è in `risultati/risultato-rifai.txt`. Righe nuove:
`macro_corpo` (senza define "q 41" con il chip e con il guscio; con `+define+GRANDE` chip "q 42", guscio non costruito
con `GRANDE` nel messaggio) e `macro_header` con `banco/prima_macro_header_tolta.sv` (chip "q 52", guscio non costruito
con `FNX_GUSCIO_FERMO_la_guardia_CFG_MH_VH_e_definita_ma_la_macro_MH_VELOCE_non_e_definita`).
Corsa del 23/12 dopo le correzioni del giro 20, in
`/home/claude/agw/g20r1` (12:37-13:13 UTC): 8 passi su 8 come attesi, uscita 0, 2.169 s (237 + 259 + 67 + 121 + 49 +
52 + 775 + 609). Il riassunto è in `risultati/risultato-rifai.txt`. Cambiano le righe nuove di `macro_serie` e
`macro_dentro` (senza define "q 41" con il chip e con il guscio; con i define il chip dà "q 45" e "q 42" e il guscio non
si costruisce, con `PASSO` e `FPGA` nel messaggio) e, nel resoconto di PicoRV32, di nuovo 15 macro controllate.

Cosa resta accettato dopo il cambio di strada del giro 20 (regola del coordinatore, sì di Mirco del 23/12). Il cambio
tocca solo il controllo delle macro, dove è venuto l'ALTO; il resto di `genera.py` è come nel giro 19, e se un ALTO
viene da un'altra parte si fa lo stesso lì. Restano accettati, con le stesse righe del chip, tutti i chip e i banchi
della corsa sopra: i 6 passi di nomi, largo, segno e X; tutti i chip di `prova_vecchio.sh` con i loro banchi, compilati
senza define o con i define che il chip non controlla (`SENZA_Q1`, `SCRIVI_K`, `TEMPO0` sono del banco); PicoRV32 con il
banco UVM (15 macro controllate, nessuna definita dal banco). Non sono accettati, e il guscio non si costruisce con il
nome della macro: un banco che definisce, o un file compilato prima che definisce, una macro che il chip controlla
prima di definirla (`chip/macro_banco.v` con `+define+LUNGO`, `chip/macro_serie.v` con `+define+PASSO=8'h05`,
`chip/macro_dentro.v` con `+define+FPGA +define+USA_DSP`, dal giro 21 `chip/macro_corpo.v` con `+define+GRANDE` e
`chip/macro_header/` dopo `banco/prima_macro_header_tolta.sv`); anche quando il valore è lo stesso (un header con un valore
di serie incluso da un file compilato prima del guscio: lì si compila il guscio prima, o si usa il chip vero).

Corsa del 23/12 dopo le correzioni del giro 19, in
`/home/claude/agw/g19r1` (11:36-12:11 UTC): 8 passi su 8 come attesi, uscita 0, 2.148 s (343 + 263 + 67 + 120 + 47 +
51 + 700 + 557). Il riassunto è in `risultati/risultato-rifai.txt`. Cambiano le righe nuove di `macro_header` (banco
compilato prima con lo stesso header: "5 cicli, q 51" con il chip e con il guscio) e `macro_verilator` ("q 41" con il
chip e con il guscio); `macro_banco` come prima.
Corsa del 23/12 dopo le correzioni del giro 18, in
`/home/claude/agw/g18r1` (10:32-11:07 UTC): 8 passi su 8 come attesi, uscita 0, 2.120 s (246 + 239 + 59 + 100 + 46 +
50 + 704 + 676). Il riassunto è in `risultati/risultato-rifai.txt`. Cambiano le righe nuove di `macro_banco` (senza
`+define+` "5 cicli, q 51" con il chip e con il guscio; con `+define+LUNGO` il chip fa 20 cicli e il guscio non si
costruisce, con `FNX_GUSCIO_FERMO_la_macro_LUNGO_e_definita_nel_banco...`) e, nel resoconto di PicoRV32, le 15 macro
controllate; il banco UVM di PicoRV32 passa come prima.
Corsa del 23/12 dopo le correzioni del giro 17, in
`/home/claude/agw/g17r1` (09:02-09:48 UTC): 8 passi su 8 come attesi, uscita 0, 2.791 s (400 + 377 + 84 + 141 + 60 +
68 + 838 + 823). Il riassunto è in `risultati/risultato-rifai.txt`. Rispetto alla corsa del giro 16 cambiano le righe
nuove di `attributo_tre` e `unico_tutti`. Tutti i passi sono più lenti (anche quelli che non sono cambiati, per esempio
`nomi` 400 s invece di 256): la macchina era più carica (MISURATO con `uptime`, carico 1,4-1,6 a metà corsa).
Corsa del 23/12 dopo le correzioni del giro 16, in
`/home/claude/agw/g16r1` (07:38-08:13 UTC): 8 passi su 8 come attesi, uscita 0, 2.093 s (256 + 228 + 61 + 103 + 46 +
56 + 656 + 687). Il riassunto è in `risultati/risultato-rifai.txt`. Rispetto alla corsa del giro 15 cambiano le righe
nuove di `stella_spazio`, `unita_dentro` e `attributo_include` e la riga delle direttive nei resoconti ("dentro il
modulo"); `vecchio` dura di più (656 s invece di 481) per i tre chip nuovi.
Corsa del 23/12 dopo le correzioni del giro 15, in
`/home/claude/agw/g15r2` (06:15-06:43 UTC): 8 passi su 8 come attesi, uscita 0, 1.708 s (218 + 216 + 55 + 96 + 42 +
45 + 481 + 555). Il riassunto è in `risultati/risultato-rifai.txt`. Rispetto alla corsa del giro 14 cambiano
`caso_pieno` (ora passa, "2 tolti"), i cicli di `reset_ni`, `reset_quattro` e `trappola` (il guasto nuovo), le righe
nuove di `registro_fisso`, `unita` e `spinta`, e nel resoconto di PicoRV32 la riga del rapporto ("ATTENZIONE: 26
`full_case`/`parallel_case` tenuti") e quella delle direttive; le corse del confronto di PicoRV32 sono uguali. La prima
corsa dopo il giro 15 (`g15r1`) si è fermata al primo passo: senza gli attributi PicoRV32 non si convertiva, e la
correzione è il ritorno al file vero descritto sopra.
Corsa del 23/12 dopo le correzioni del giro 14, in
`/home/claude/agw/g14r1` (04:55-05:23 UTC): 8 passi su 8 come attesi, uscita 0, 1.696 s (224 + 218 + 55 + 99 + 45 +
47 + 455 + 553). Il riassunto è in `risultati/risultato-rifai.txt`. Rispetto alla corsa del giro 13 (`g13r1`,
03:25-03:54 UTC, 8 su 8, 1.738 s) cambiano le righe nuove di `reset_quattro`, `timer`, `trappola` e `scala`, i cicli
dove si fermano `reset_ni`, `reset_axi` e `reset_lungo` (le corse sono due per verso, con altri semi, e di 8000 cicli),
e nei resoconti "8000 cicli uguali", le cinque corse di PicoRV32 e la riga delle direttive. Dopo la corsa è cambiato
solo il testo di quella riga (prima "timescale `timescale 1 ns / 1 ps, 5 righe", come nel riassunto; ora "`timescale
1 ns / 1 ps, 5 righe dopo il modulo"), provato con `chip/scala.v`. Fra la corsa del giro 12
(`g12r15`, 02:18-02:54 UTC, 8 su 8, 2.100 s) e quella del giro 13 cambiavano la riga nuova di `reset_lungo` e, nel resoconto di PicoRV32, "reset rari
fino al ciclo 500, poi mai" e i numeri della corsa con i reset attivi bassi (39% e 15 nomi invece di 41% e 11). Fra
la corsa del giro 11 (`g12r14`, 2.335 s) e quella del giro 12 cambiava solo la riga nuova di `reset_axi`. Fra la corsa del giro 10 e quella del
giro 11 cambiavano le righe di `reset_ni` e `generato` e il testo del confronto nei resoconti (reset riconosciuti, tre
corse, bit stretti). Prima del giro 11, `g12r13` (00:31-01:03 UTC) si era fermata in PicoRV32: la corsa con il reset nel verso sbagliato confrontava
gli stati prima di ogni reset (sopra); corretto con i 6 cicli di reset nei due versi, rifatto tutto. La corsa del
giro 10, `g12r12` (22:55-23:36 UTC, 2.461 s), aveva 7 passi su 8, con il passo `vecchio` rifatto a parte in
`g12r12/vecchio-2` (esito atteso vecchio per `mem_fuori`). Il confronto a ingressi a caso allunga le prove (circa
20-25 s per ogni `genera.py` con `--verilog`). Fra la corsa del giro 9 (`g12r11`, 2.019 s) e quella del giro 10
cambiavano le righe nuove di `tagliato`, `caso_pieno`, `bl_corpo` con e senza confronto, `mem_fuori` e la riga del
confronto nei resoconti; fra quella del giro 8 (`g12r10`, 2.209 s) e quella del giro 9 le righe di `bit_fuori`,
`unico` e `bit_dentro`. Fra la corsa del giro 7 (`g12r9`, 1.988 s) e quella
del giro 8 cambiavano le righe nuove di `ar_xref`, `mem_fuori` (anche con `--accetta-rapporto`), `sva` e `bl_xref`, e la riga
"rapporto del convertitore: niente che vada diverso" di PicoRV32. Rispetto alla corsa del giro 6 (`g12r8`, 2.073 s)
anche le due righe di `ar` e `bl_funzione`; rispetto a quella del giro 5 (`g12r7`, 1.876 s) anche le tre
di `bl_corpo`, `bl_sempre` e `bl_ombra`. Rispetto alla corsa del giro 4 (`g12r6`, con PicoRV32
rifatto da solo in `g12r6/pico-2` perché il limite di 30 minuti dei comandi lanciati in fondo l'aveva fermato) cambiano
solo le righe nuove di `prova_vecchio` (`vecchio-senza-inizio`, tempo 0, `bl`) e la riga "uscite che cambiano con ="
(PicoRV32: nessuna);
PicoRV32 dà gli stessi numeri (`.fnxm` 924658ef..., 91 scambi, impronte, UVM 68aff4b0567ced7e). Il convertitore della
fase 1 è cambiato da N5 dopo il commit 2f214d97 (bd6b160a, 47210950, 5b6af70b): con quello di prima (`g12r5`, giro 3)
PicoRV32 aveva `.fnxm` 97eeb9e1..., 11 registri e 2 costanti, 89 scambi, il bit rotto in `altre`; le impronte del chip,
del guscio, del programma su 2 FPGA e del banco UVM sono le stesse con i due convertitori. Le corse di prima: `g12r6`
(giro 4), `g12r5` (giro 3), `g12r4` (giro 2: il passo `nomi` si era fermato su un `substr(4)` rimasto in `nomi.cpp`,
preso dalla prova stessa), `g12r3` (giro 1), `g12r`, `g12r2`. La misura di velocità è a parte (`misura_velocita.sh`, a
macchina ferma): `risultati/velocita.csv`, `velocita.txt`, `analisi_velocita.txt`.

## Tempo

Stima del piano: 11-17 h per G1-G2 (STIMATO, fatta prima di G0). Tempo reale (MISURATO con l'orologio, 22/12): prima
versione dalle 6:30 alle 8:20 UTC (circa 1 h 45 min di lavoro mio più circa 1 h di macchina), correzioni del giro 1
dalle 8:40 alle 10:50 UTC insieme ai giri 3-7 dei banchi di U5 (circa 1 h 30 min mio, più 30 min della corsa da zero),
correzioni del giro 2 dalle 10:53 alle 12:08 UTC (commit 6876c057 e d676fbc1, circa 1 h 15 min di orologio con le
corse), correzioni del giro 3 dalle 13:00 alle 13:45 UTC circa con la corsa da zero, correzioni del giro 4 dalle 14:30
alle 15:35 UTC circa con le corse, correzioni del giro 5 dalle 16:22 alle 17:05 UTC circa con la corsa da zero, correzioni del giro 6 dalle 17:30
alle 18:15 UTC circa con la corsa da zero, correzioni del giro 7 dalle 18:35 alle 19:35 UTC circa con la corsa da zero, correzioni del giro 8 dalle 20:02 alle
20:45 UTC circa con la corsa da zero, correzioni del giro 9 dalle 21:17 alle 22:04 UTC circa con la corsa da zero, correzioni del giro 10 dalle 22:36 alle
23:50 UTC circa con la corsa da zero, correzioni del giro 11 dalle 00:30 alle 01:45 UTC circa (23/12) con due corse da
zero, correzioni del giro 12 dalle 02:17 alle 02:57 UTC circa con la corsa da zero, correzioni del giro 13 dalle 03:20 alle
04:00 UTC circa con la corsa da zero, correzioni del giro 14 dalle 04:25 alle 05:30 UTC circa con le misure dei semi e
la corsa da zero, correzioni del giro 15 dalle 05:55 alle 06:50 UTC circa con due corse da zero (la prima fermata da
PicoRV32 senza gli attributi `full_case`, vedi sopra), correzioni del giro 16 dalle 07:10 alle 08:15 UTC circa con la
corsa da zero, correzioni del giro 17 dalle 08:55 alle 09:50 UTC circa con la corsa da zero, correzioni del giro 18 dalle 10:25 alle
11:10 UTC circa con la corsa da zero, correzioni del giro 19 dalle 11:30 alle 12:15 UTC circa con la corsa da zero, correzioni del giro 20 dalle 12:20 alle
13:15 UTC circa con la corsa da zero, correzioni del giro 21 dalle 13:20 alle 14:45 UTC circa con la corsa da zero (con
i due errori dello script di prova e la sua corsa rifatta), correzioni dei bassi del giro 22 dalle 14:55 alle 15:45 UTC
circa con la corsa da zero.
In tutto, contando anche le ore di macchina della prima versione e del giro 1 (1 h 45 + 1 h + 1 h 30 +
30 min + 1 h 15 + 45 min + 1 h 05 + 43 min + 45 min + 1 h + 43 min + 47 min + 1 h 14 + 1 h 15 + 40 min + 40 min + 1 h 05
+ 55 min + 1 h 05 + 55 min + 45 min + 45 min + 55 min + 1 h 25 + 50 min), circa 24 h 15 min, il 221% della stima
bassa (1.457 min su 660): FUORI dalla forchetta 11-17 h, di circa 7 h 15 min. Il totale passa la forchetta solo con i
ventidue giri di correzione: la prima versione è stata circa 2 h 45 min, e i
giri hanno trovato casi d'angolo nuovi ogni volta (un ALTO in quasi ogni giro dal 4 al 16; il giro 17 è il primo pulito per tutti e due i revisori, con un MEDIO; i giri 18 e 19 puliti per tutti e due, con dei MEDI; il giro 20 di nuovo con un ALTO, portato dalla correzione del 19; il giro 21 pulito per tutti e due, con un MEDIO; il giro 22 pulito per tutti e due con solo BASSI, e si chiude). Per la regola del progetto
il codice è stato riletto da capo, e la revisione gstack e quella esterna sono chieste come rilettura da capo di ogni
file. Perché la prima versione è stata così corta, per quanto lo vedo: la stima è
stata fatta prima di G0, che ha dato il guscio a mano, i banchi e le prove rotte da copiare; l'interfaccia C del
motore è piccola (leggi e scrivi un registro di un core, Vcycle, fotografia); e due pezzi della stima non ci sono
perché non si possono fare qui: la scrittura delle memorie (dipendenza dal motore, sopra) e il ramo X/Z provato in un
simulatore a 4 stati (serve un simulatore commerciale o xsim). Le uscite che non sono registri erano già fuori (G3).
