# Togliere alla radice gli errori silenziosi del traduttore: piano della prova (23/12/2026)

> **Superato il 24/12/2026 da `PIANO.md`.** Questa strada teneva due lettori del Verilog (circt-verilog e Verilator) e li metteva d'accordo a mano: in 8 giri
> sono uscite 28 forme diverse più 5 cause nuove. Resta qui per le forme (sezione 1), le raccolte (sezione 5.4) e la storia delle revisioni (sezione 9).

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
- **Una 18ª, trovata dalle raccolte di test scritte da altri** (sezione 5.4) alla prima prova piccola, anche nel
  convertitore di oggi: un bit, un pezzo o una parola di memoria letti o scritti con un indice **calcolato a una
  larghezza diversa** nei due programmi (`v[i - 3]`, `v[i]` con `i` più largo del necessario, `v[n]` con `n` stretto e
  con segno, `stack[sp-1]` su `[0:15]`).
- **Una 19ª, trovata dal revisore esterno al giro 6**, anche nel convertitore di oggi: `input [0:31] v; v[i +: 4]` con
  `i` di 4 bit. circt calcola `i + 3` in 4 bit, quindi è sbagliato **anche con un indice valido**. Stessa causa della 18ª.
- **Una 20ª, trovata da VlogHammer** (sezione 5.4) nella prima corsa grande, anche nel convertitore di oggi: `4'd2 ** a` con
  `a` più largo del risultato. circt taglia l'esponente alla larghezza della base, quindi `4'd2 ** 5'd18` dà 4 invece di 0.
- **Una 21ª, trovata da VlogHammer** nella seconda corsa grande, anche nel convertitore di oggi: conti fra costanti che contengono
  X, scritte (`4'b1x0x`) o nate da una divisione per zero (`~(4'd3 / 4'd0)`). Verilator fa il conto a quattro valori e mette 0
  al posto di X **solo alla fine**; circt mette 0 subito, prima degli altri conti. Nella terza corsa è uscita anche nei **parametri**: se un `generate if` dipende
  da `8'b1xxx0000 >= 8'd3` i due programmi costruiscono circuiti diversi (`casi/expressions/x_parameter_generate.sv`).
- **Una 22ª, trovata dal generatore di costanti** (5.1), anche nel convertitore di oggi: `localparam P = '1;` senza tipo né larghezza. Per lo
  standard e per Verilator P è 1 bit, per circt 32 bit. `y2.sv` (ora `casi/expressions/untyped_one_width.sv`): 0xFF contro 0x1.
- **Una 23ª, trovata dal generatore di costanti** nella terza corsa, anche nel convertitore di oggi: un `case` con tante voci costanti quanti
  sono i valori del selettore, ma con una voce **ripetuta** e nessuna uguale a 0 (`case (s) 1: 2: 3: 1: default:` su 2 bit). circt-verilog
  crede che le voci coprano tutto e butta via il `default`: 0x4 contro 0x21. La causa si legge nel suo codice (`Statements.cpp:594-634`): il
  controllo si ferma alla prima voce, il conto resta 0 e 0 vuol dire "coperto tutto".
- **Una 24ª, una 25ª e una 26ª, trovate scrivendo un file per ogni costrutto del linguaggio** (170 file, più le varianti di queste tre: 269 in tutto,
  `casi/constructs/`), anche nel convertitore di oggi. 24ª: `{<<{d}}` o `{>>{a, b}}` messo in un registro più largo: per lo standard (11.4.14.3) e per Verilator i bit
  vanno a sinistra e gli zeri a destra, circt li mette al contrario (`stream_bits.sv`: 0x7A contro 0x7A00). Se lo stesso `{<<{d}}` arriva a una porta
  o all'argomento di una funzione, Verilator non lo sposta: per questo si legge dal suo albero. 25ª: un numero con la virgola messo in un intero va
  **arrotondato**, circt lo tronca (`t = 1.6` dà 1 contro 2; `real_half.sv`: 0x88 contro 0xD1). I parametri interi (`integer D = CLK * 1.0 / BAUD`) erano già giusti.
  26ª: `unique if (a) … else if (b) …` con `a` e `b` vere **insieme**. Per lo standard è una violazione da segnalare, ma si esegue lo stesso il primo ramo vero (12.4.2, letto nel testo della modifica 1345 di Accellera, non nel libro IEEE; corretto alla ventesima lettura: qui c'era scritto "il risultato è libero"); Verilator avvisa e non
  esegue nessun ramo (`V3Assert.cpp`, `visit(AstIf)`), circt esegue il primo (`unique_zero_if.sv`: 0x5E contro 0x0).
- La prima correzione della 17ª e della 18ª (togliere testo dove c'è l'avviso, tagliare l'indice ai bit del vettore)
  **era sbagliata**: il giro 6 ha trovato casi che oggi passano e con quella correzione no. Il motivo è uno: imitava
  Verilator con una regola nostra invece di **leggere** cosa ha fatto Verilator. Rifatta così (sezione 3, passo 2,
  "tabella dall'albero") e provata nella sonda (numeri sotto).
- **Una causa comune, trovata dai due revisori al giro 7: le costanti che decidono la forma del circuito** (27ª forma, nella tabella della sezione 1). Parametri,
  larghezze, ripetizioni e rami di `generate` li calcola circt-verilog da solo, e la sonda li confrontava con Verilator solo per le cifre X scritte nel testo. Se i
  due programmi danno valori diversi nasce un altro circuito, senza avviso: una funzione con una variabile mai azzerata, `'1` passato da fuori a un parametro senza
  tipo, `{<<{}}` dentro un parametro, `unique if` in una funzione che calcola un parametro. Ora si confrontano **tutti** (sezione 3, passo 2, "tutta l'elaborazione").
  Con lo stesso giro: 28ª forma, `shortreal` (32 bit per circt, 64 per Verilator), e altri modi di scrivere `x / x`. Dei 61 file dei due revisori il
  convertitore di oggi ne sbaglia **almeno 44 in silenzio**, la sonda 0: 36 passano, 23 si fermano, 2 hanno un riferimento non definito in Verilator.
- Tutti i file noti insieme, `casi/attesi.tsv` (602: forme, forme aperte, giro 6, indici, espressioni, costrutti, giro 7, costanti): 430 passano, 170 si fermano
  con un messaggio, 2 hanno un riferimento non definito o instabile; **nessuno è diverso**. I primi 483 rifatti anche su GitHub nella corsa 5.
- Sonda della strada "radice" (sezione 3) sugli stessi 26 file: 24 file con **0 differenze, accettati**; 2 file si
  fermano perché la sonda dà a due registri diversi lo stesso nome leggibile (`f[0].k` e `f_0.k`; `\g.k ` e `g.k`). È
  il pezzo che manca alla sonda (sezione 3, passo 6).
- Dove si è cercato se la misura esiste già: `docs/rtl-fpga/` (n5-clock, fase1, g0-u0, g1-g2, mercato),
  `lab/rtl-fpga/` e il git log del ramo. Esistono già PicoRV32, due PicoRV32, `async_fifo`, Rocket (strada FIRRTL) e
  Gemmini. Nessuno dei 22 chip della sezione 5.3 è mai stato convertito.

NON verificato (lo misura questa prova):
- la strada "radice" su chip interi diversi da PicoRV32;
- quante forme sbagliate restano nella strada "radice" su codice scritto da altri: è lo scopo della sezione 5.4 (la prova piccola
  ha misurato il convertitore di oggi, non la strada nuova);
- quante delle prove di N5 cambiano esito: i revisori ne hanno rifatta una parte (al giro 5, con tutte le regole insieme,
  213 casi a caso che oggi passano su 213 passano ancora);
- la stima del piano B con Yosys (STIMATO, non costruito).

## 1. Causa vera, forma per forma

L'ipotesi di partenza era "i due programmi leggono due testi diversi" più "i nomi si scontrano". È vera **solo in
parte**. I meccanismi sono sei, e il primo non dipende dal testo:

- **M1, il valore iniziale perso.** In Verilog un registro senza valore iniziale parte da X; Verilator (opzioni del
  progetto) parte da 0; circt-verilog lo considera libero e, se il registro non viene mai scritto con altro, **lo
  toglie o lo sostituisce con una costante**. Il convertitore di oggi se ne accorge confrontando nomi e posizioni fra
  i due programmi: ogni forma che inganna quel confronto passa in silenzio.
- **M2, il verso del fronte deciso per posizione.** Se un registro è scritto con `negedge` o con `posedge` di un filo
  negato si decide oggi abbinando la riga del sorgente fra i due programmi.
- **M3, due testi diversi.** I due preprocessori danno `__LINE__`, `__FILE__`, `` `ifdef VERILATOR ``, `\r` e ``
  `include `` diversi.
- **M4, lo stesso testo con due significati.** `(* full_case *)` (limite già scritto in `contratti/FNX-IR.md`, non fra
  le 14): un attributo per la sintesi che circt-verilog segue e i simulatori no. Della stessa famiglia è la 17ª forma,
  `always @(*)` senza letture: Verilator non lo esegue mai, circt-verilog mette la costante. E la 23ª, il `case` che circt crede completo, la
  24ª (`{<<{d}}` allineato al contrario) e la 25ª (virgola troncata invece che arrotondata): tre errori di circt-verilog. La 26ª (`unique if` violato)
  non è un errore di nessuno dei due: lo standard lascia libera la scelta. E la 21ª, le cifre X: lo standard
  dice quando diventano 0 o 1 solo per il simulatore, e i due programmi scelgono momenti diversi.
- **M5, l'indice calcolato a due larghezze.** Verilator porta l'indice di una lettura o di una scrittura a
  `log2b(indice più alto dichiarato) + 1` bit (`V3Width.cpp:1269-1282` e `1383-1402`), con il segno che risulta dal
  contesto e con i conti intermedi a 32 bit; poi, se esce dalla fine, la lettura dà 0 (l'elemento più basso se è un
  `struct`) e la scrittura non avviene (`V3Unknown.cpp:388-560`). circt-verilog fa il conto alla larghezza dell'indice
  scritto nel sorgente. Quando il conto fa il giro, esce o ha il segno, i due usano bit diversi (forme 18 e 19). Della
  stessa famiglia sono la potenza (forma 20) e il segno delle estensioni: circt allunga con il segno, o già allungate se
  sono costanti, anche i valori che lo standard vuole allungati con gli zeri. Oggi queste ultime fermano il convertitore.

- **M6, le costanti calcolate due volte.** Ogni programma calcola per conto suo i parametri e poi costruisce il circuito. Dove i due conti danno valori
  diversi (cifre X, valori senza larghezza, funzioni, numeri con la virgola) vengono fuori due circuiti diversi, e niente nel resto della strada lo vede,
  perché dopo quel punto il valore è già diventato una forma. Le forme 21 e 22 sono casi particolari di questa.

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
| 16 | memoria con reset asincrono (`mra1`, `mra3`, `memrsta`) | M1, dentro circt | **no** |
| 17 | `always @(*)` che non legge variabili (`ax`, `star2`) | M4 | **no** |
| 18 | indice più largo, più stretto o con segno, su vettori e memorie (`casi/indice/`) | M5 | **no** |
| 19 | vettore o memoria `[0:N]` con `+:` o un conto nell'indice (`casi/giro6/est/idx2/k8`, `k19`) | M5 | **no** |
| 20 | potenza con l'esponente più largo della base (`casi/expressions/power*`) | M5 | **no** |
| 21 | conti fra costanti con cifre X (`casi/expressions/x_*`) | M4 | **no** |
| 22 | parametro senza tipo con valore `'0` o `'1` (`casi/expressions/untyped_*`) | M5 | sì, scrivendo `1'b1` |
| 23 | `case` con voci ripetute (`casi/expressions/case_repeated*`) | M4 | sì, scrivendo `casez` in quel punto |
| 24 | `{<<{d}}` in un posto più largo (`casi/constructs/stream_*`) | M4 | **no** |
| 25 | numero con la virgola messo in un intero (`casi/constructs/real_*`) | M4 | **no** |
| 26 | `unique if` con due condizioni vere insieme (`casi/constructs/unique_*`) | M4 | sì, scrivendo il controllo di Verilator |
| 27 | parametro, larghezza o ramo di `generate` calcolato in due modi (`casi/giro7/`) | M6 | **no** |
| 28 | `shortreal` (`casi/giro7/esterno/*sr*`) | M6 | sì, scrivendo `real` |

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
   PicoRV32 (`mem_wordsize`, che riceve solo 0, 1 e 2). Altrimenti ci si ferma. Il **riferimento del confronto resta
   il chip originale**, compilato da Verilator dai file originali: se il testo unico cambiasse il significato, il
   confronto lo vedrebbe.
   `unique if` diventa un `if` normale con davanti il controllo di Verilator scritto in Verilog (`if (!$onehot0({|(b), |(a)})) ; else if (a) …`,
   `sonda/unique_if.py`). In un `always_comb` senza valore di partenza il ramo saltato vuol dire tenere il valore vecchio, cioè un latch: lì ci si ferma.
   Se `unique if` sta in una funzione che calcola una costante, Verilator lì esegue il primo ramo come un `if` normale: circt-verilog legge anche il testo **non**
   riscritto e, se due condizioni sono vere insieme, lo rifiuta lui, e ci si ferma.
   Altre cinque riscritture del testo (`sonda/normalize.py`): `shortreal` diventa `real` (28ª forma); `'1` passato da fuori a un parametro senza tipo diventa
   `1'b1` (per nome e per posto; con `defparam` ci si ferma); le righe `` `line `` del cliente si tolgono, perché spostano i numeri di riga dei due
   programmi (le macro lì sono già espanse); `= '1` diventa `= 1'b1` nei parametri senza tipo (22ª forma; se il valore arriva
   per altre strade ci si ferma), e `:+` diventa `: +`, perché lì Verilator conta una colonna in più fino a fine riga (`verilog.l:952`,
   l'unico posto del suo lettore che torna indietro) e gli abbinamenti per posizione non tornavano: 33 file di VlogHammer su 300, che si fermavano per questo.
2. **Tabella dall'albero di Verilator (Modifica 3).** Sul testo unico Verilator stampa il suo albero subito dopo aver
   deciso le larghezze (`--json-only --dumpi-tree-json 3`, passo `width`) e il primo albero dopo. Da lì si legge, per
   posizione nel testo e **copia per copia del modulo** (seguendo le istanze dal top):
   - per ogni lettura o scrittura con indice variabile, il conto dell'indice come lo fa Verilator (nodi `SEL` e `ARRAYSEL`);
   - quali blocchi `always` Verilator ha tolto: presenti nel primo albero e assenti nel secondo;
   - quali valori allunga con zeri e quali con il segno (`EXTEND`, `EXTENDS`).

   La tabella si applica al primo formato di circt (`circt-verilog --import-only --mlir-print-debuginfo`), dove ogni
   accesso con indice è ancora una riga sua (`moore.dyn_extract`, `moore.dyn_extract_ref`):
   - il conto dell'indice si **rifà** con le operazioni e le larghezze di Verilator, usando i valori già letti da circt;
   - fuori misura: la lettura dà 0 (o l'elemento più basso, dove Verilator fa così), la scrittura si salta;
   - il blocco tolto da Verilator si toglie se manca in tutte le copie; se manca solo in alcune ci si ferma;
   - ogni `moore.sext` e `moore.zext` prende il segno di Verilator (è la forma Q2g, che oggi ferma il 91% di VlogHammer). Si
     abbina **una estensione alla volta**: circt dà il pezzo di testo intero, Verilator un punto (il segno dell'operazione, il
     `?`, la `[`, l'apostrofo di una conversione), quindi il punto si calcola dal pezzo e si controllano anche larghezza e tipo di
     nodo. La prima versione abbinava per inizio del testo: in `(a < b) - 1` scambiava l'estensione di `a` con quella del
     confronto, ed è l'unico *diverso* dei primi 4.000 casi a caso;
   - le costanti che circt ha già allungato (`4'sd11` scritto come `-5` su 12 bit) si riscrivono con la stessa regola;
   - la potenza si fa alla larghezza dell'esponente e si taglia dopo;
   - il **valore di ogni costante** (letterale, parametro, scelta fra costanti) si legge dall'albero di Verilator nello stesso punto;
     con cifre X il conto si fa a quattro valori come Verilator (`sonda/four_state.py`). Se una costante con X entra in un conto
     o in un confronto con delle variabili ci si ferma: il valore di Verilator dipende dall'ordine delle sue semplificazioni;
   - **tutta l'elaborazione** (`sonda/elaboration.py`): `circt-verilog -g` stampa ogni parametro, e ogni variabile di `generate for`, con il valore e la larghezza, copia
     per copia del modulo; Verilator li ha nel suo albero. Si confrontano in ordine: valore e larghezza di ogni parametro (anche array e testi), numero di giri dei `generate for`, numero e
     larghezza di variabili e porte, istanze, e quante volte è stato costruito ogni assegnamento scritto dentro un `generate`. Se una cosa sola è diversa, o se
     un valore non si sa leggere, ci si ferma con nome e riga. Sui 792 file di altri che passavano non ne ferma nessuno (MISURATO);
   - i **parametri** si guardano nell'albero di prima del calcolo (`sonda/constant_x.py`): se il valore nasce da un conto con cifre X o da
     una divisione per zero, si confrontano i due valori in ogni punto d'uso e ci si ferma se sono diversi o se decidono la forma del
     circuito (`generate`, intervalli). `localparam DC = 4'bxx01;` scritto e basta va bene;
   - un `case` che circt crede completo per errore (23ª forma) si riconosce rifacendo il suo controllo sulle voci; il testo unico si
     riscrive con `casez` in quel punto, dove circt quel controllo non lo fa, e si rilegge (`sonda/case_items.py`). Senza cifre X, Z o `?` nelle voci le
     due parole vogliono dire la stessa cosa; se ci sono, ci si ferma;
   - `{<<{d}}` allargato: se nell'albero di Verilator in quel punto c'è lo spostamento a sinistra, gli zeri vanno a destra; se non c'è, resta com'è;
   - i conti con la virgola fra costanti si rifanno in doppia precisione, come Verilator, e il passaggio a intero arrotonda (`$rtoi` tronca, come vuole
     lo standard, e oltre 32 bit ci si ferma); se il numero non è una costante ci si ferma (`sonda/real_values.py`). Le funzioni usate solo per calcolare parametri si tolgono dal
     testo: circt le lascia anche se nessuno le chiama più, e una funzione con `real` fermava tutto;
   - `x / x` con x = 0: Verilator dà 1 se i due operandi sono la stessa variabile **dopo le sue semplificazioni** (`(b | 0) / b`, `{b[7:4], b[3:0]} / b`), 0 se la
     divisione resta, e 0 anche se trasforma tutta l'espressione in una **tabella** di valori già calcolati (succede con pochi bit di ingresso e tante operazioni).
     I due operandi si calcolano su 64 gruppi di valori a caso (`sonda/divisions.py`): se sono diversi la divisione è normale; se sono sempre uguali si leggono **tutti** gli
     alberi che Verilator scrive, passo per passo, e si guarda in quale passo la divisione sparisce. Se non si capisce ci si ferma. Verilator non guarda
     attraverso le variabili (provato: filo, blocco combinatorio, argomenti di una funzione, due registri uguali);
   - gli argomenti di una funzione o di un `task` usati come indice: circt non scrive dove sono usati, quindi si controlla il **nome** invece del punto;
   - gli attributi con un valore (`(* nome = "testo" *)`) si tolgono: circt li stampa e poi non li sa rileggere;
   - un'estensione con il segno senza il suo nodo di Verilator, se il suo valore arriva a qualcosa, ferma il convertitore.

   **Ricontrollo dentro il traduttore:** ogni indice rifatto viene calcolato con 40 gruppi di valori e confrontato con lo
   stesso calcolo fatto sull'albero di Verilator, e ogni variabile usata deve stare nello stesso punto del testo. Se non
   torna, o se un nodo non si riconosce, ci si ferma con riga e colonna. Il testo modificato torna a
   `circt-verilog --format=mlir --ir-llhd`: ogni variabile è ancora un segnale (`llhd.sig`). La sonda è
   `sonda/tabella.py`. Restano fermate: elementi impaccati di un numero di bit che non è una potenza di 2 quando
   l'indice può fare il giro, scritture verso un `{a[i], b[j]}`, costanti che Verilator riordina fra loro.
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
24 file della sonda i registri confrontati erano zero). Sono tutti già nella sonda (`sonda/bench_generate.py`, `sonda/bench_all.py`), insieme alle porte con
indici negativi (`[3:-4]`). Un pezzo che non si riesce ad abbinare si stampa (`NOT COMPARED`). Le corse 1-5 sono state fatte **senza** i registri ricomposti.

Dal giro 7 il banco **non si ferma alla prima differenza**: dopo ogni fronte elenca tutti i registri, le memorie e le uscite diversi e rimette nel nostro
modello il valore di Verilator, così ogni registro si giudica da solo e un errore non sporca quelli che lo leggono. Un registro si scusa come "riferimento instabile" solo se Verilator
stesso gli dà due valori partendo dallo stesso stato e dagli stessi ingressi, e come "riferimento indefinito" solo se la riga segnalata da gcc scrive
**quel** registro. Se ne resta anche uno solo diverso, il caso è *diverso*. Prima un registro incerto poteva nascondere un errore vero nello stesso file (`mask.sv`).

**Lingua del codice** (regola di Mirco del 23/12): tutto il codice nuovo è in inglese, cioè nomi dei file e delle cartelle,
funzioni, variabili, commenti, messaggi d'errore, test, workflow e messaggi di commit. Il codice vero va in
`lab/rtl-fpga/traduttore-radice/front/` (`tree_table.py` la tabella, `lowering.py` i passi di circt, `patch.py` l'innesto,
`names.py` i nomi, `compare.py` il banco). Sonda, casi e generatori che esistono già restano come sono: tradurli è un lavoro a
parte.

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
  ritardi `<= #1`; indice variabile su un array packed; `always @(a or d)` con la lista incompleta e `always @*` con `<=`; `wand`, `wor`, `tri0`, `tri1`; `union`, `inside`, primitive `udp`; `{<<{d}}` più largo della destinazione; uscita con segno di un'istanza collegata a un filo di larghezza diversa; `task` con
  uscite chiamato in un blocco con il clock; conti che mescolano cifre X e variabili; memoria con reset asincrono (oggi sbagliata in silenzio, qui
  fermata); `case` con `full_case` che senza attributo è un latch e non si dimostra completo; clock o reset copiato in
  un `always @*` **insieme** a un registro morto nello stesso blocco con reset asincrono (`ck2`, oggi passa: si prova
  a tenerlo, se no è una regressione da scrivere); ingressi di istanze scollegati; `real` che dipende da un ingresso; codice C (`$c`, DPI) letto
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
Si corregge finché escono errori veri e nuovi; se due giri di fila danno lo stesso tipo di errore si cambia metodo e si scrive quale (regola di Mirco del
23/12). Un errore silenzioso aperto non si chiude mai.

### 5.1 Le forme
- I 26 file (14 forme, la 15ª e `pm_nome_escape_punto`) più `gs_init_un_pezzo`, semi 1, 2, 3, 2000 tick. **Riesce se
  27 su 27 passano.** Un file fermato è un fallimento, come un file diverso.
- **Forme aperte dalla strada stessa**, trovate dai revisori nella sonda (oggi quasi tutte si fermano, nella sonda
  alcune erano sbagliate in silenzio), nella cartella `casi/aperte/`:
  - devono **passare**: le 2 del secondo `llhd-deseq` con un registro morto, `task` vuoto, `initial q = 5`, i 4 file
    del testo unico (tranne `$c`), i 3 generate, `re_mai_scritta`, `full_case` (2 file), le 7 forme con `z` che oggi
    passano, lettura fuori misura di una memoria, reset scritto su un filo e provato sull'altro (`T5`, `S1`), registro
    letto solo sotto un parametro spento (`g5`), clock o reset copiato in un blocco combinatorio (`ck8`, `rx3`),
    `always @(*)` senza letture (17ª forma: `ax`, `star2`, e `star5` con l'involucro che usa il clock) e i suoi vicini
    giusti (`always @(*) x = P;` e `always_comb`), indici (18ª e 19ª forma: i 5 file di `casi/indice/`);
  - gli **88 file del giro 6** (`casi/giro6/`): devono passare i 79 che passano nella sonda; gli altri non possono
    essere diversi;
  - devono **non essere diverse** (fermate ammesse): registro struct, array packed o memoria scritta tutta insieme con
    una costante (7 file), valore iniziale con `z` e 1 (2 file), memoria con reset asincrono (16ª forma, 3 file).
- Gli stessi 27 file con il convertitore di oggi: devono dare gli errori già visti (la prova vede gli errori).
- Guasti messi apposta nella copia, uno alla volta: tolta la Modifica 1; tolta la Modifica 2; verso del fronte
  invertito; testo di circt al posto del testo unico; un pezzo di registro con il valore iniziale sbagliato;
  `full_case` tenuto; `seq-reg-of-vec-to-mem` rimesso; blocco che Verilator toglie lasciato dov'è; indice lasciato come lo fa circt; controllo
  "fuori misura" tolto; segno delle estensioni lasciato come lo fa circt; costanti con X fatte da circt; parametri senza tipo non
  riscritti; `case` con voci ripetute lasciato com'è; `{<<{d}}` lasciato come lo fa circt; virgola troncata; `unique if` lasciato com'è; potenza lasciata come la fa circt;
  elaborazione non confrontata; `x / x` sempre 0; `shortreal` lasciato com'è. Sono 21. Il guasto 2 toglie il
  valore e lascia il segno, se no il controllo finale fermerebbe tutto. Ogni guasto deve far fallire almeno un file di
  questa sezione, e tutti tranne il primo con un *diverso*, non con una fermata. Quale guasto prova quale forma: Modifica 1 → 4, 6, 8, 10, 12; Modifica 2 e pezzo di registro → 15;
  verso → 1, 2, 5, 9, 14; testo di circt → 3, 7, 11, 13; `seq-reg-of-vec-to-mem` → 16; blocco tolto → 17; indice, "fuori misura" e segno → 18, 19; potenza → 20; costanti con X → 21; parametri
  senza tipo → 22; `case` → 23; `{<<{}}` → 24; virgola → 25; `unique if` → 26; elaborazione → 27; `shortreal` → 28; `full_case` e `x / x` → i loro file.
- **Casi a caso** (`casi/a-caso/`), cambio di metodo deciso dopo il giro 6: due giri di fila avevano trovato lo stesso tipo
  di errore, e a mano se ne provano poche decine. **Sei** programmi scrivono moduli:
  - `genera1.py`: indici semplici, fino a 5 a modulo;
  - `genera2.py`: indici difficili, 3 a modulo (divisioni, resti, scelte, `$signed`, allargamenti, concatenazioni, memorie a due
    indici, enum, blocchi combinatori), con i limiti dichiarati a caso nei due versi;
  - `genera3.py`: espressioni, 6 a modulo (operandi con e senza segno da 1 a 33 bit, tutte le operazioni, parametri, conversioni,
    funzioni, `case`, `if`, assegnamenti composti);
  - `gen_constants.py`: conti fra costanti, con cifre X, `'0` e `'1`, parametri con e senza tipo, conversioni;
  - `gen_structure.py`: struttura, 4 pezzi a modulo (moduli dentro moduli con porte e parametri di larghezza e segno diversi, lo
    stesso modulo due volte con parametri diversi, `generate for` e `if`, funzioni, macchine a stati con `enum`, `case`, `casez`,
    `casex`, registri a pezzi, valori iniziali, reset sincroni e asincroni, due versi del clock, memorie). È stato aggiunto perché
    gli altri quattro provano le espressioni ma non come i moduli stanno insieme;
  - `gen_parameters.py` (dal giro 7): le costanti che decidono la forma. Moduli con parametri di 15 tipi, valori da fuori per nome, per posto e con `defparam`, `'0`
    e `'1`, cifre X, funzioni con cicli e variabili non azzerate, usati in `generate`, larghezze, ripetizioni ed espressioni; divisioni con lo stesso operando scritto in 13 modi.
    I revisori del giro 7 avevano trovato i loro errori proprio in posti che nessuno dei cinque generatori scriveva. Primi 112 casi qui: 78 passano, 34 si fermano, 0 diversi.

  A questi si aggiunge, dal 23/12 sera, **un file per ogni costrutto** (`casi/constructs/`, 269 file con le varianti): i generatori rifanno migliaia di volte le stesse parole del
  linguaggio, quindi una parola che non scrivono non la provano mai. L'elenco viene dallo standard e dal sorgente di circt-verilog 1.165 che legge il
  Verilog (`Expressions.cpp`, `Statements.cpp`, `Structure.cpp`, solo lettura). Ha trovato la 24ª, la 25ª e la 26ª forma.

  **Riesce se su 4.000 casi mai usati per correggere ci sono 0 *diversi* e 0 *guasti***; se ne esce uno si corregge e si rifà con
  4.000 semi nuovi. Un caso in cui è Verilator a morire sul file originale (consuma tutta la memoria) si conta a parte, "senza
  riferimento". Corse già fatte con la sonda (MISURATO su GitHub, 23/12/2026):

  | Corsa | Semi | Passano | Fermati | Diversi | Senza riferimento | Causa dei diversi |
  | --- | --- | --- | --- | --- | --- | --- |
  | 1 (run 51370374158) | 100000-103999, generatori 1 e 2 | 3.594 | 395 | 1 | 10 | estensione abbinata a quella sbagliata |
  | 2 (run 51385260846) | 200000-203999, metà `genera3` | 3.385 | 598 | 9 | 8 | 8 nostri: `x / x` e costanti dentro una conversione, corretti; 1 è un errore di Verilator (sotto) |
  | 3 (run 51399915675) | 300000-303999, un quarto `gen_constants` | 3.398 | 586 | 6 | 10 | tutti dal generatore di costanti: 5 parametri calcolati con cifre X, 1 è la 23ª forma; corretti |
  | 4 (run 51410873938) | 400000-403999, un quarto `gen_structure`, un quarto `gen_constants` | 3.270 | 723 | 2, più 3 guasti | 2 | 1 costante con X scelta da `? :`, 1 `x / x` su 33 bit; i guasti: spostamento negativo (2) e una costante di 0 bit; corretti tutti |
  | 5 (run 51420841656) | 500000-503999, come la 4 | 3.328 | 670 | **0**, e 0 guasti | 2 | nessuno. I file di altri di questa corsa: 0 valori sbagliati |
  | 6 (run 51436748158) | 600000-603999, un quarto `gen_parameters`, con il banco nuovo | in corso mentre si rilegge questo piano | | | | |

  La corsa 5 da sola soddisfaceva il criterio, ma il giro 7 ha poi trovato errori in posti che i generatori non scrivevano: 0 su 4.000 vale solo per quello che i
  generatori sanno scrivere. Per questo ogni errore trovato a mano diventa prima un generatore e poi una correzione, e il criterio vale sull'**ultima** corsa, con tutti i generatori.

  Nella corsa 4 sono passati anche i 1.651 file di altri: 791 passano (oggi 424), 529 si fermano, 325 saltati, **0 valori sbagliati**, 1 guasto del banco
  (corretto), 1 instabile, 1 lento, 3 senza riferimento.

  **Riferimento sbagliato di Verilator:** per `4'd2 ** x` in un conto oltre 32 bit Verilator scrive `1U << x`, che in C++ non è definito da
  x = 32 in su. Lì il valore giusto è 0 e Verilator dà altro. Il programma lo riconosce da solo: ogni *diverso* si rifà con il modello
  compilato con il controllo degli spostamenti di gcc (`-fsanitize=shift-exponent`), e conta come "riferimento indefinito" solo se la
  riga segnalata scrive proprio il registro diverso. Si elenca per nome, mai in silenzio.
- **Casi noti in un comando solo:** `casi/attesi.tsv` ha i 602 file di questa sezione con top, reset, clock ed esito atteso;
  `casi/rifai.py` li rifà e stampa solo quelli cambiati. Gira anche su GitHub a ogni corsa.
- I 7 file con reset negato anche contro Verilator senza `--public-flat-rw`: uguali dal primo reset in poi.

### 5.2 Nessuna regressione
Per ogni caso si confrontano l'esito di oggi e quello di "radice". Ammesso: passa → passa, fermato → passa, fermato →
fermato, diverso → passa. **Non ammesso: passa → fermato (salvo un `full_case` non dimostrabile e un conto che mescola cifre X e variabili, come
`4'bxx00 + a` o un parametro che vale X per circt e non per Verilator: 3 file di VlogHammer su 300, uno di Verilator e `cfunx`, dove oggi il valore torna solo per caso),
qualunque cosa → diverso.** Uno di questi si corregge o fa fallire il criterio.
**Diverso → fermato** è ammesso solo se il messaggio dice riga e motivo, e si elenca per nome fra le forme da far passare: un errore che si vede è meglio di uno che
non si vede, ma per Mirco non è risolto. Oggi sono: valore iniziale con `z` e 1, memoria con reset asincrono, memoria scritta tutta insieme (`memone`), funzione che calcola un parametro con una
variabile non azzerata, `{<<{}}` dentro un parametro, `'1` dato con `defparam`, `$rtoi` oltre 32 bit.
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
L'elenco dei file di ogni chip si scrive in `chips.tsv` e si controlla con Verilator prima di convertire; il chip 21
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
`chips.tsv` prima di convertire. Clock = porte usate su un fronte (dopo aver seguito i fili) e non reset. Reset = porte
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
formato intermedio, se i pezzi non si sovrappongono. Tetto: 3 ore. Non cambia l'esito della prova. L'ordine viene dal conto delle 560 fermate sui
1.651 file di altri (MISURATO, corsa 3): fili a pezzi 97, `always @(a or b)` 77 (con la lista completa Verilator lo tratta come `@*`: si
riscrive così, stessa lunghezza, dopo aver controllato nel suo albero che la lista è completa), cicli `for` dentro un blocco 43,
estensioni di 1 bit che non si abbinano 37, processi che circt non trasforma 18.

### 5.4 Raccolte di test scritte da altri (decisa da Mirco il 23/12/2026)

La domanda di Mirco: *"se invece ce ne sono altri 200 gravi?"*. Un revisore prova a mano qualche decina di file a giro:
che non trovi più niente non dimostra che non ce ne siano. Lo dimostrano meglio migliaia di file che non abbiamo
scritto noi, passati tutti dal traduttore e confrontati con Verilator da un programma. **Il lavoro si chiude con questa
sezione, non con un giro di revisione pulito.**

**Prova piccola già fatta** (MISURATO il 23/12/2026, **convertitore di oggi**, un modulo a caso per file, 300 file per
raccolta, 2 semi × 200 tick × 2 modi; programmi in `lab/rtl-fpga/traduttore-radice/raccolte/`):

| Raccolta | Confrontati | Uguali | Sbagliati in silenzio | Fermati | Altro (non si può confrontare) |
| --- | --- | --- | --- | --- | --- |
| ChiBench (codice vero) | 103 | 102 | 0 | 178 | 1 riferimento instabile (sotto), 2 con registri nei generate che il banco di oggi non legge, 4 traduttore morto, 1 lento, 12 saltati |
| Yosys | 146 | 145 | **1** | 139 | 1 traduttore morto, 14 saltati |
| ivtest | 63 | 63 | 0 | 92 | 145 saltati (quasi tutti senza uscite) |
| Verilator | 53 | 53 | 0 | 100 | 6 traduttore morto, 141 saltati |
| VlogHammer | 27 | 20 | **7** | 273 | — |
| VTR (40 file) | 23 | 23 | 0 | 16 | 1 saltato |
| sv-tests (31 file, 19 con un modulo utile) | 16 | 16 | 0 | 3 | 12 saltati |
| Verismith (40) | 2 | 2 | 0 | 38 | — |
| TransFuzz (40) | 0 | 0 | 0 | 40 | — |
| **Totale (1.651 file)** | **433** | **424** | **8** | 879 | |

- Gli 8 sbagliati in silenzio hanno **una causa sola**, la 18ª forma. Con la strada nuova sono tutti uguali. Nessuna delle 17 forme di prima è uscita: sono rare nel codice degli altri, oppure questa rete non le
  vede. Per saperlo c'è il conto "quanto è fitta la rete", sotto.
- Nel codice vero (ChiBench) il convertitore di oggi ha 0 errori silenziosi su 103 moduli. Con 103 si può dire solo
  "meno del 3%": per questo servono migliaia.
- Uno dei 103 era diverso per colpa del **riferimento**: `pkts_hdr[i*8 +: 48]` su 1.024 bit, quando esce dalla fine,
  in Verilator legge memoria a caso e lo stesso modello dà valori diversi a ogni corsa (rifatto con un file di 3
  righe). Lì nessun traduttore può essere uguale. Regola sotto, "riferimento instabile".

**Quali raccolte.** "Moduli utili" = con almeno un ingresso e un'uscita, compilati da soli da Verilator 5.054 (contati
con il solo Verilator, senza convertire). Il resto sono banchi di prova senza porte: non c'è niente da confrontare.

| Raccolta (commit) | Licenza | File | Moduli utili | Confrontabili oggi | Si usa? |
| --- | --- | --- | --- | --- | --- |
| **ChiBench**, codice vero preso da GitHub (`lac-dcc/chimera` 2d152eb1) | mista per file: MIT, Apache, BSD, circa 1 su 4 GPL; la raccolta in sé GPL-3 | 48.533 (47.088 leggibili sotto 200 kB, **32.053 con testo diverso**) | circa 13.800 file diversi con almeno un modulo utile, circa 24.100 moduli (STIMATO dal revisore esterno su 1.000 file) | 34% | **sì**, è quella che somiglia ai chip dei clienti |
| Test di **Verilator** (7620f663) | CC0 e altre libere, scritta in ogni file | 4.007 | 929 | 18% | sì, tutta |
| **ivtest** di Icarus (eb2f75a2) | GPL-2 | 4.915 | 481 | 21% | sì, tutta |
| Test di **Yosys** (9e486d9d) | ISC | 566 | 926 | 49% | sì, tutta: la più fitta |
| Circuiti di **VTR** (7ddb1861) | MIT e altre | 700 | 2.390 | 58% (23 su 40) | sì, tutta: circuiti veri |
| **sv-tests** (f1a5ad2d) | ISC | 1.028 | 20, in 19 file (rifatto il conto) | 16 su 19 | sì, ma aggiunge poco: quasi tutti sono banchi senza porte |
| **VlogHammer**, espressioni a caso (in `chimera`) | ISC il generatore | 3.000 | 3.000 | 9% | **sì**: ha trovato la 18ª forma. Il 91% si ferma per una forma sola (valore con segno allungato in un'espressione senza segno, errore di circt già conosciuto): è la prima delle "forme in più" |
| **Verismith**, moduli a caso (in `chimera`) | GPL-3 il generatore | 3.000 | circa 14.500 (STIMATO da 500) | 5% (2 su 40) | sì, 1 modulo per file; serve solo se si toglie la stessa forma |
| **TransFuzz**, netlist a caso (in `chimera`) | come sopra | 3.000 | 3.000 | 0 su 40 | sì, **ma oggi vale zero**: si ferma sui fili assegnati a pezzi e sul clock usato come dato. Conta solo se quella forma in più riesce |
| **ChiGen**, moduli a caso (in `chimera`) | GPL-3 | 3.000 | 12 su 500 | — | **no**: Verilator stesso rifiuta 488 file su 500 |

**Licenze.** I file delle raccolte **non entrano nel repo** (è pubblico; ivtest e una parte di ChiBench sono GPL):
`raccolte/scarica.py` prende solo quelli dell'elenco, per commit. Nel repo entrano i nomi con l'esito e, per ogni forma
trovata, un file minimo scritto da noi. Le righe stampate su GitHub non contengono pezzi di sorgente.

**Regola dei moduli.** Come in 5.3 B: ogni modulo utile diventa a sua volta il top. Se non ha un clock, un involucro
nostro, generato, mette i suoi ingressi a caso e ne registra le uscite. Semi 1 e 2, 400 tick, modi v2 e v0. `$stop` e
`$finish` nel modello di Verilator non fanno niente (`VL_USER_STOP`, `VL_USER_FINISH`, previsti da Verilator).

**Doppioni.** Prima di estrarre si calcola l'impronta di ogni modulo (testo senza commenti, spazi e nome) su **tutte** le
raccolte, ChiBench compresa: un'impronta conta una volta sola, e un'impronta di un lotto già aperto non entra in un
lotto di esame. I 2.462 file di ChiBench presi da `steveicarus/ivtest` si escludono per indirizzo.

**Come si conta ogni modulo tradotto.**
- *Diverso* (valore diverso) e *guasto* (il traduttore o il modello muore): **contano sempre come errore**, anche se il
  modulo muove pochi bit. Lotto pulito = 0 diversi e 0 guasti fra **tutti** i moduli tradotti.
- *Uguale*, ma meno di metà dei bit di registri e uscite (tolti i costanti) cambia almeno una volta: "poco provato", non
  si conta fra i confrontati. Il filtro vale **solo** per i moduli uguali.
- *Senza riferimento*: è Verilator a rifiutare il file originale o a morire (una porta con il nome del modulo, porte a tre
  stati). Non c'è con cosa confrontare; si elenca per nome.
- *Lento* (oltre 150 s): non è un errore e non è un confrontato; si elenca per nome.
- *Fermato*: si stampa il motivo, per la lista ordinata delle forme da far passare.

**Riferimento instabile.** Una fetta letta oltre la fine di un vettore largo in Verilator legge la memoria accanto: se
lì c'è un altro registro il valore è sbagliato ma uguale a ogni corsa, quindi rifare la corsa non basta (provato dai due
revisori). Ogni modulo *diverso* si rifà con il solo Verilator compilato anche con `-fno-expand` (opzione di
Verilator, cambia solo come scrive le fette) e con `MALLOC_PERTURB_` diverso. Se le uscite di Verilator non sono uguali
fra loro, il riferimento lì non è definito (per esempio `{a, b} / {a, b}` con tutti 0: per lo standard è X, e Verilator dà 1
o 0 secondo come semplifica): il confronto vale fino al tick prima e il modulo si conta a parte, con il
nome. Se sono uguali il modulo resta *diverso*. Provato: 4 instabili su 4 riconosciuti, 2 sani su 2 lasciati stare.

**Sicurezza.** Sono file di sconosciuti e il modello compilato gira da noi: si saltano quelli con `$system`, `$c` e
`$cpure`, DPI, le direttive `` `systemc_* `` (eseguono C++) o che leggono e scrivono file. Ogni
caso ha un tetto di tempo (150 s), una cartella propria e un tetto di memoria di 3 GB **per processo** (4 casi insieme,
macchine da 16 GB). Il workflow ha solo il permesso di leggere il repo.

**Lotti chiusi, per non ingannarci da soli.**
1. *Lotto di lavoro*: tutte le raccolte tranne ChiBench, più 1.500 moduli di ChiBench (compresi i 300 già visti). Si
   guarda, si corregge, si rifà.
2. *Lotto di esame*: moduli di ChiBench **mai aperti**, uno per file, in un ordine a caso con un seme scritto qui
   (20261223), finché i confrontati sono almeno **3.000** (circa 8.800 moduli, STIMATO dal 34%; meno se la strada nuova ne
   ferma di meno). Si apre una volta sola, quando il lotto di lavoro è a 0. **Vale la prima corsa.** 0 errori
   silenziosi: il lavoro è chiuso. Anche uno solo: si trova la causa, si toglie, si rifanno tutti i lotti già aperti, e
   serve un **lotto di esame nuovo**.
3. ChiBench basta per **2** lotti di esame, non per 3: il secondo usa i file rimasti (circa 3.500) e gli altri moduli mai
   aperti dei file già usati (circa 10.000), che si assomigliano di più fra loro e lo si scrive accanto al risultato. Se nessuno dei
   2 è pulito ci si ferma e si dice a Mirco quanti errori ha dato ogni lotto: se il numero scende la strada converge, se
   non scende si passa a B3 (un lettore solo).

**Cosa dimostra e cosa no.** 0 errori su 3.000 moduli presi a caso vuol dire, con sicurezza al 95%, meno di 1 modulo
sbagliato su 1.000 **fra i moduli come quelli di ChiBench che il traduttore accetta** (regola del 3: 3 / 3.000), se è
pulito il **primo** lotto. Se si chiude al secondo il limite giusto è 1,23 su 1.000, perché si è provato due volte. Non vuol
dire zero su tutti i chip possibili: nessuna prova lo può dire. I moduli sono spesso piccoli: per i chip interi c'è 5.3.
Le altre raccolte non sono prese a caso, sono scritte per mettere in difficoltà i lettori di Verilog: servono a trovare
errori, non a calcolare la percentuale.

**Tre conti che si riportano sempre**, anche se il risultato è bello:
- *quanto è fitta la rete*: per ognuna delle 28 forme si toglie dalla strada nuova il pezzo che la cura (gli stessi
  guasti di 5.1) e si conta in quanti moduli del lotto di lavoro si vede. Le forme che nessuna raccolta vede si scrivono
  per nome: lì lo 0 vale solo per i nostri casi;
- *quante cause nuove* in ogni lotto e quante viste una volta sola (stima di Chao di quelle che mancano ancora);
- *quanti si fermano e per quale forma*: la lista ordinata del lavoro dopo.

**Quando esce una forma nuova** si cerca di toglierne la causa (tetto 3 ore a forma). Se non basta, la forma si ferma con
un messaggio e si scrive fra quelle che restano da far passare: mai lasciarla in silenzio, mai contarla come risolta.
Il conto degli errori resta stretto: uguaglianza con Verilator, nessuna maschera.

### 5.5 Esito
- **Riesce:** 5.1, 5.2 e 5.3 veri, e in 5.4 un lotto di esame mai visto con 0 diversi e 0 guasti alla prima corsa. Si
  propone a Mirco l'innesto nel convertitore vero.
- **Forme riuscite, codice degli altri non pulito:** 5.1 e 5.2 veri, ma nessuno dei 2 lotti di esame è a 0, oppure in 5.3
  meno di 30 moduli passano. Si dicono a Mirco gli errori di ogni lotto e la tendenza.
- **Riesce in parte:** 5.1 vero, con regressioni o chip diversi che restano dopo le correzioni: si dice quali.
- **Non riesce:** 5.1 falso. Si passa alla sezione 7.

## 6. Lavori, stime e dove girano

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Moduli `tree_table.py`, `lowering.py` e `patch.py` (passi 1-5, 7-9) | 6 h | la sonda c'è già (2.857 righe); va riscritta con un lettore del formato intermedio che si ferma su ogni riga non riconosciuta |
| Nomi leggibili (passo 6) | 2 h | due alberi da abbinare; generate, array di istanze, nomi con escape |
| Innesto sulla copia e test | 1,5 h | 5 funzioni sostituite; i test sono quelli di N5 |
| Banco: copia con generate, nomi con escape, registri ricomposti, reset e istruzioni nuovi; runtime di Verilator compilato una volta | 3 h | i revisori hanno provato già due dei cambi; il resto è sul confronto, che deve essere giusto prima di tutto |
| Elenchi dei file dei 22 chip e programma che prende i moduli uno per uno | 1,5 h | meccanico; le cartelle hanno strutture diverse |
| Raccolte (5.4): programma dei moduli, impronta, "poco provato", riferimento instabile, lotti, workflow | 3 h | la prova piccola c'è già e gira uguale qui e su GitHub (`raccolte/`, `github/`); mancano i controlli e i lotti |
| Misure 5.1-5.3, con le correzioni che ne escono | 5 h | circa 1 h di attesa per una corsa intera; dopo una correzione si rifanno solo i casi toccati, tutto una volta alla fine |
| Raccolte: correzioni delle forme nuove che escono | 9 h | 3 forme da 3 h (STIMATO: la prova piccola ne ha data 1 in 1.651 file; la 18ª e la 19ª insieme hanno voluto circa 5 h con le prove, perché la prima correzione era sbagliata). Se sono di più la stima cresce, e si dice subito |
| Forme in più (tetto) | 3 h | il valore con segno allungato è già tolto dalla tabella; ora i fili a pezzi e i vettori impaccati |
| Revisione finale (gstack e revisore esterno, 2-4 giri) e risultati | 4 h | N5 ha avuto bisogno di molti giri sulla stessa materia |

Totale circa 38 ore di lavoro (STIMATO; erano 24 prima delle raccolte e 36 prima della tabella dall'albero).

**Dove gira** (rifatto il 23/12/2026 con le raccolte; il sì di Mirco a GitHub è delle 13:58 UTC). Il conto di prima era per 2.200
casi e pochi file. Costi MISURATI con il convertitore di oggi: un modulo **confrontato** costa 12,5 s di un
processore occupato (27 casi, GitHub, runtime di Verilator già compilato), uno **fermato** 0,9 s, uno saltato 0,1 s.
Quasi tutto è compilare i due modelli di Verilator.

*Prova uguale nei due posti, già fatta:* gli stessi 180 file, 60 per raccolta, su due macchine GitHub (`ubuntu-24.04`, 4
processori, 16 GB, una AMD EPYC 9V45 e una 9V74; run 51350990803) e qui: **180 esiti uguali su 180**, e negli 8
diversi anche il primo valore sbagliato è lo stesso. Strumenti: 292 e 350 s di installazione,
41 e 63 s per scaricare i file. L'installazione scende tenendo gli strumenti nella cache di Actions (10 GB gratis, separata dallo
spazio dei file salvati che è pieno): circa 30 s dal secondo giro (STIMATO, si misura alla prima corsa).

| Prova | Qui (4 processori) | Si divide? | Su GitHub, 16 macchine | Scelta |
| --- | --- | --- | --- | --- |
| 5.1, 602 file × (oggi, radice) e circa 60 × 21 guasti | circa 80 min (MISURATO: 2 s a caso con 4 insieme) | sì, per file | circa 5 min più installazione, nella stessa corsa dei casi a caso | **GitHub**; qui solo i file toccati da una correzione |
| 5.1 casi a caso, 4.000 | circa 3 h (11 s a caso, 4 insieme) | sì, per caso | MISURATO: 17-24 min per 250 casi a macchina, più circa 6 di strumenti: **circa 30 min** | **GitHub** |
| 5.2 controesempi e test (circa 200 file) | 10-15 min | sì | nessun guadagno | qui |
| 5.2 prova a caso, 2.200 casi | 30-40 min in sottofondo | sì, per caso | circa 10 min, ma usa un altro programma da adattare; qui gira mentre GitHub fa le raccolte | qui |
| 5.3 A, 22 chip | 15-30 min; i più grandi qualche minuto l'uno | sì, per chip | memoria uguale (16 GB), nessun guadagno | qui |
| 5.3 B, 400-500 moduli × 2 convertitori | 25-40 min | sì, per modulo | circa 10 min, stesso programma delle raccolte | **GitHub** |
| 5.4 lotto di lavoro, circa 15.200 moduli | circa 7 h a corsa | sì, per modulo | **circa 30 min** | **GitHub** |
| 5.4 lotto di esame, circa 8.800 moduli | circa 6 h | sì, per modulo | **circa 27 min** | **GitHub** |
| 5.4 "quanto è fitta la rete", 21 guasti sui soli moduli che passano (il modello di Verilator si riusa) | circa 5 h | sì | circa 24 min, in una corsa a parte | **GitHub** |

In tutto, con 5 corse del lotto di lavoro, 2 di esame e i guasti: circa 52 h di attesa qui contro circa 4 h su GitHub
(STIMATO; i tempi sono rifatti con la strada nuova, che ne fa passare quasi il doppio di quella di oggi: nelle corse 4 e 5 i 1.651 file di altri hanno voluto circa 3 min a
macchina, su 16). Se le forme in più
riescono, VlogHammer e Verismith si confrontano quasi tutti: altre 5 h a corsa qui, 20 minuti su GitHub. **Scelta: le raccolte e i moduli uno per uno su GitHub, il resto qui.** Workflow
`.github/workflows/traduttore-radice.yml`: parte solo quando cambiano `github/corsa.txt` o `github/parti.json` di
questa cartella; macchine standard, gratuite sui repo pubblici; al massimo 16 insieme su 20, per lasciarne 4 agli altri
lavori; i risultati si leggono dalle righe stampate. Prima di ogni corsa grande si rifanno i 180 file uguali: se uno
cambia, la corsa non conta. I risultati sono "uguale o diverso" e non dipendono dalla macchina. Versioni: stesso
Verilator, stesso CIRCT, stesso g++ 13.3; Python 3.12 là e 3.13 qui. Se GitHub è fermo o lento, le stesse prove girano
qui in sottofondo.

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
- `lab/rtl-fpga/traduttore-radice/`: codice, script delle misure, file delle forme, elenchi ed esiti delle raccolte
  (senza i loro file), risultati.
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
| 6 (corto) | `gstack/11`: 4 critici, 2 alti, 1 medio, 8 bassi | `gstack/12`: 6 critici, 1 alto, 3 medi, 7 bassi | non pulito; i critici sono le due correzioni nuove (17ª e 18ª forma) sbagliate in alcuni casi, una 19ª forma, H6 che è un avviso e non una fermata, e la regola "poco provato" che toglieva dal conto moduli sbagliati. Corretti tutti: tabella dall'albero, ricontrollo dentro il traduttore, casi a caso, regole e numeri di 5.4 |
| 7 (corto) | `gstack/13`: 3 critici, 2 alti, 2 medi, 2 bassi | `gstack/14`: 5 critici, 1 alto, 3 medi, 2 bassi | non pulito; quasi tutti i critici hanno **una causa sola**, le costanti che decidono la forma (27ª forma). Cambiato metodo: non si corregge più un parametro alla volta, si confronta tutta l'elaborazione. Corretti anche: `shortreal`, `x / x` scritto in modi diversi, `unique if` nelle funzioni che calcolano un parametro, indice passato a una funzione (una regressione), il banco che nascondeva un errore dietro un registro incerto, `$rtoi` oltre 32 bit, messaggi incomprensibili, stime. I 61 file dei revisori sono in `casi/giro7/` |

Dopo il giro 5 ci si è fermati e si è chiesto a Mirco. Il 23/12/2026 (13:18 UTC) ha scelto: un giro corto
sull'ultima correzione e sulla sezione 5.4, e se è pulito si costruisce. Alle 13:58 UTC ha detto sì a GitHub per le
raccolte. Lo stesso giorno le istruzioni del progetto hanno tolto il numero massimo di giri: si continua finché un giro
trova problemi veri e nuovi, e se due giri trovano lo stesso tipo di problema **si cambia metodo**. È quello che si è
fatto qui: gli errori sugli indici non si cercano più a mano, li cercano i casi a caso (5.1).

Cambiato dopo il giro 7, da rileggere: sezione in cima (causa comune), sezione 1 (M6, righe 27 e 28), passi 1 e 2 ("tutta l'elaborazione", `x / x`, argomenti di
funzione, riscritture), banco, 5.1 (guasti e quale forma provano, sesto generatore, corsa 5), 5.2 (eccezioni), tempi della sezione 6. La 20ª e la 21ª le ha trovate
VlogHammer, la 22ª e la 23ª il generatore di costanti, la 24ª, la 25ª e la 26ª i file per costrutto: cioè le prove automatiche, non i revisori.
Prima del giro 8 le correzioni nuove sono state attaccate con altri 35 file (`casi/constants/`, nomi `dv`, `dw`, `el`, `fa`, `sa`, `sb`): 1 valore sbagliato (la tabella di Verilator, sopra) e 2
fermate inutili (parametri array; `generate for` uno dentro l'altro con larghezze diverse), corretti.

Scelte fatte da Claude su punti aperti dei revisori, da rivedere: la Modifica 1 resta (serve per le variabili mai
scritte); registri struct e array packed si fermano in questa prova; nessun secondo tentativo automatico senza la
definizione `VERILATOR`, perché rimetterebbe due testi diversi; minimo di 30 moduli.
