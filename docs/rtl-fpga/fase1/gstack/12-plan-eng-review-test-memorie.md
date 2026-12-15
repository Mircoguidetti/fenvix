# gstack plan-eng-review: decisioni nate dai test (R1, R2, Q1, Q2, Q3)

- Skill: gstack `plan-eng-review`, bersaglio: questo file (decisioni sul convertitore nate dai test S9).
  Decisioni "deciso da Claude, da rivedere".
- Nota onesta sull'ordine: R1 e R2 sono state scritte nel codice e provate **prima** di questa revisione (subito dopo
  il fallimento dei test), non dopo. Questa revisione le controlla adesso; se la revisione le rifiuta, si tolgono.
  Q1, Q2 e Q3 passano da qui prima di essere scritte.

## Fatti misurati (MISURATO, questa macchina, CIRCT firtool-1.165.0, Verilator 5.054)

1. `test_operazioni.py` (Verilog `^a`): circt-verilog produce `comb.parity`, che non era nella tabella S3. Il
   convertitore si è fermato con l'errore J2 ("operazione sconosciuta"), come previsto.
2. `test_operazioni.py`, larghezza 32: `$signed(a) / $signed(b)` con a = 0x80000000, b = 0xFFFFFFFF: interprete
   0x80000000 (risultato vero troncato), Verilator 0. Letto nel sorgente di Verilator 5.054
   (`include/verilated_funcs.h`, `VL_DIVS_III`, `VL_DIVS_QQQ`, `VL_MODDIVS_III`, `VL_MODDIVS_QQQ`): a 32 e 64 bit, con
   dividendo = minimo negativo e divisore = -1, Verilator restituisce 0 (per evitare la trappola della CPU). Alle altre
   larghezze (le funzioni `W` su parole larghe, e quelle con larghezze non 32/64 che passano dal tipo intero più largo)
   il risultato è quello troncato. Misurato a 7, 33, 65, 128 bit: interprete e Verilator uguali col risultato troncato.
3. `test_memorie.py`, caso `V_ARR`: un array di fili con assegnazioni elemento per elemento
   (`wire [7:0] x [0:3]; assign x[0] = a; ...`) esce da `circt-verilog --ir-hw` come `llhd.net` di tipo array,
   `llhd.net.array_get` con indice costante, `llhd.assign_net` per elemento e `llhd.prb_net` per leggerlo. Nessun passo
   di `circt-opt` lo toglie: provati `--llhd-sig2reg`, `--llhd-combine-drives`, `--llhd-hoist-nets` in varie sequenze,
   sempre 20 operazioni `llhd.*` rimaste. Oggi il convertitore si ferma con "forma di array non riconosciuta" (S3).
4. `output reg [7:0] r = 8'h5a` (valore iniziale su una porta, stile ANSI): `circt-verilog --ir-moore` dà
   `moore.variable` **senza** valore iniziale; il valore si perde dentro circt-verilog. Verilator invece lo usa. Lo
   stesso valore scritto nel corpo (`reg [7:0] r = 8'h5a;`) o con `initial s = 8'h33;` diventa
   `seq.firreg ... preset 90` / `preset 51` e funziona (caso `V_INIT`, 3000 cicli uguali).
5. firtool 1.165.0 non conosce `firrtl.annotations.PresetAnnotation` ("Unhandled annotation"); nei file di intestazione
   del dialetto FIRRTL di CIRCT non c'è nessun "preset". Sulla strada firtool quindi `seq.firreg` non ha mai `preset`:
   i registri senza reset partono da X.

## Decisioni

- **R1 (comb.parity).** Si traduce nel convertitore in `extract` di ogni bit e catena di `xor` (risultato 1 bit).
  Alternativa scartata: aggiungere un'operazione `parity` a FNX-IR. Motivo: FNX-IR resta piccola (il contratto con la
  fase 2 e 3 ha meno operazioni da tradurre in hardware); la parità è rara e il costo è w operazioni per w bit.
  Rischio: un `comb.parity` molto largo diventa una catena lunga (profondità w); accettato per v0, contato nel
  rapporto se servirà.
- **R2 (divisione con segno, minimo negativo / -1).** L'interprete copia Verilator: 0 a 32 e 64 bit, troncato alle
  altre larghezze. È la stessa regola di K4 (divisione per zero = valore di Verilator): il riferimento del prodotto è
  Verilator, i clienti lo usano già. Il Verilog dice X per la divisione per zero, ma per questo caso dice "troncato";
  quindi qui Verilator si allontana dal linguaggio solo a 32/64 bit. Scelta: seguire Verilator e scriverlo nel
  contratto FNX-IR come comportamento dichiarato di `divs`/`mods`. Alternativa scartata: risultato del linguaggio e
  confronto libero su quel caso; più giusta in teoria, ma il confronto con Verilator fallirebbe senza dire perché.
- **Q1 (array di fili con assegnazioni per elemento).** Il convertitore riconosce questa forma esatta:
  un `llhd.net` di tipo `!hw.array<N x T>`, i cui soli usi sono `llhd.net.array_get` con indice costante (ognuno
  usato solo da un `llhd.assign_net`, senza ritardo) e `llhd.prb_net`. Ogni elemento deve avere **esattamente un**
  assegnamento. Il valore letto (`prb_net`) diventa un array costruito con quegli N valori, cioè lo stesso modello
  di `hw.array_create` già usato (indice hw k = valore assegnato all'elemento k). Qualsiasi altra forma (elemento
  senza assegnamento, due assegnamenti, indice variabile, altri usi, `llhd.net` non array con usi diversi) resta
  un errore che ferma la conversione (J2). Un `llhd.net` scalare con un solo `assign_net` e soli `prb_net` diventa un
  passaggio diretto (come `hw.wire`).
  Alternative: (a) un passo CIRCT: non c'è (fatto 3); scriverne uno vorrebbe dire modificare CIRCT, vietato.
  (b) riscrivere il Verilog del cliente: vietato (non si tocca il sorgente). (c) errore e basta: perde una forma
  comune nel Verilog scritto a mano. Scelta (d) = Q1.
- **Q2 (valore iniziale su una porta ANSI).** Il valore si perde dentro circt-verilog (fatto 4), quindi il convertitore
  non può vederlo nell'IR. Prima di chiamare circt-verilog, si leggono i file Verilog con un controllo di testo: per
  ogni intestazione di modulo, nell'elenco delle porte (dopo l'eventuale `#(...)` dei parametri) si cerca un `=` fuori
  dalle parentesi. Se c'è, la conversione si ferma con errore e messaggio che dice di spostare il valore nel corpo del
  modulo. Commenti e stringhe tolti prima del controllo. Alternativa scartata: ignorare (risultato sbagliato in
  silenzio: il peggior caso possibile). Limite dichiarato: il controllo di testo non capisce le macro (`` `define ``
  che scrivono porte); un `=` nascosto in una macro sfugge. Il confronto con Verilator lo troverebbe comunque al
  primo ciclo, ma solo se quel registro è confrontato.
- **Q3 (preset sulla strada firtool).** Nessun lavoro: firtool non produce `preset` (fatto 5). Il test della strada
  firtool usa reset sincrono e registri senza reset (valore iniziale X, confronto libero P1); il preset K2 si prova
  sulla strada Verilog (`V_INIT`). Scritto nel contratto FNX-IR.

## Sezioni 1-4 (plan-eng-review)

- Architettura: Q1 vive in `converti.py` accanto a `_array` (stesso posto delle altre forme di array); Q2 vive in
  `mlir_da_verilog` (prima di circt-verilog), funzione separata e testata da sola. R1 in `_converti_op`.
- Qualità: un solo posto per ogni regola; R2 sta nella tabella `ops.py` (unico posto delle semantiche).
- Test: `V_ARR` (Q1, con mux tra array), test negativi per Q1 (elemento senza assegnamento, due assegnamenti) e per
  Q2 (porta con `= valore`, e un parametro con `=` che non deve dare errore); R1 e R2 coperti da
  `test_operazioni.py` (sette larghezze, valori speciali).
- Prestazioni: nessun effetto misurabile (Q2 legge i file una volta; Q1 è lineare negli usi).

## Sezioni della skill: rilievi

1. Architettura. [P3] (confidenza 8/10) Q1: la lettura di un solo elemento passando dalla rete
   (`net.array_get` -> `prb_net`) non era prevista nella prima stesura e avrebbe dato errore su Verilog valido.
   Disposizione: accettato, aggiunto sopra. Due forme considerate per Q1: (a) tradurre la rete nel convertitore
   (scelta), (b) un passo prima del convertitore che riscrive il testo MLIR. (a) tiene la regola in un posto solo
   (accanto a `_array`); (b) sarebbe un secondo lettore dell'IR (bandiera rossa "due modi per un compito").
   Nessuna delle otto bandiere rosse sulla forma scelta.
2. Qualità. [P3] (7/10) Q2 dà errore anche sul valore predefinito di un ingresso SystemVerilog
   (`input logic a = 1'b0`), che è legale. Disposizione: accettato come limite (errore, mai risultato sbagliato);
   scritto nel contratto.
3. Test. Nessun problema oltre ai test già elencati; regola di regressione: il caso `V_ARR` fallisce senza Q1
   (misurato: errore S3), il test negativo di Q2 fallisce senza Q2.
4. Prestazioni. Nessun problema trovato.

Voce esterna (revisore indipendente, altra istanza di Claude): vedi sotto.

### Voce esterna, giro 1: NON PULITO (1 ALTO, 1 MEDIO)

- ALTO (provato con circt-verilog e Verilator): Q2 guardava solo l'intestazione ANSI. Nello stile non-ANSI
  (`module m(clk, r); ... output reg [7:0] r = 8'h5a;`) il valore si perde allo stesso modo (firreg senza preset,
  Verilator parte da 0x5a) e il controllo non lo vedeva. Correzione **Q2b**: il controllo parte da ogni parola
  `input`, `output`, `inout` (intestazione o corpo, anche dentro funzioni e task) e legge fino al primo `;` o alla `)`
  che chiude l'elenco; un `=` singolo fuori dalle parentesi in quel tratto ferma la conversione. Così copre ANSI e
  non-ANSI con una sola regola. Falsi errori accettati: argomenti con valore predefinito di funzioni SystemVerilog
  (errore, mai risultato sbagliato).
- MEDIO (provato sull'IR): una catena `assign x[i] = x[i-1] + 1` dentro `generate` legge l'elemento con
  `hw.array_get(prb_net(x), costante)`; costruire l'array intero creava un falso anello combinatorio. Correzione
  **Q1b**: `hw.array_get` con indice costante su `prb_net` di una rete Q1 va direttamente al valore assegnato a
  quell'elemento; l'array intero si costruisce solo per indici variabili. Nuovo test `V_CATENA`.

## Esito

Accettate R1, R2, Q1, Q2, Q3, Q1b, Q2b. Q1b e Q2b sono state riviste nel giro del codice (`13-review-codice.md`):
il revisore ha provato le porte non-ANSI (fermate) e le catene (uguali a Verilator) e ha trovato un altro modo di
aggirare Q2 (`` `include ``), corretto lì.

## Scope Challenge (plan-eng-review)

- File toccati: `fnxir/converti.py`, `fnxir/ops.py`, `test/test_memorie.py`, test negativi (nuovo file), contratto
  FNX-IR (documento). Meno di 8 file, nessuna classe nuova: passo B saltato. Esito: scope accettato com'è.
- Cosa esiste già: `_array` e il modello di `hw.array_create` (Q1 lo riusa); il controllo J2 (Q1 e Q2 tornano lì per
  ogni forma non riconosciuta).
- Ricerca: nessun nuovo schema architetturale (niente servizi, concorrenza o infrastruttura); ricerca web non
  necessaria per la skill. I fatti vengono da prove sugli strumenti installati.

## Righe di realtà

| riga | esito | ricevuta |
|---|---|---|
| premise-table | pass, unverified=0 | fatti 1-5 sopra, ognuno con comando o file; fatto 2: `verilated_funcs.h:1320-1347` (installato in `strumenti/inst/share/verilator/include/`) |
| already-done | pass | `git log origin/claude/agenti --since=2026-12-15 -- lab/rtl-fpga/fase1`: nessun commit di altri; grep `parity/array_get/preset`: nessuno |
| surface-check | pass | opzioni usate verificate con `circt-opt --help` (`--llhd-combine-drives`, `--llhd-hoist-nets`, `--llhd-sig2reg` esistono) e `firtool --annotation-file` (usata nel test) |
| binding-decisions | pass | `gstack-decision-search`: nessuna decisione registrata; decisioni vincolanti del progetto: J2 (errore se forma sconosciuta), K4 (semantica di Verilator), regola "strumenti esterni non modificati": Q1-Q3 le rispettano |
| numbers | pass | 3000 cicli per caso, 20 operazioni llhd rimaste: `[measured: test/test_memorie.py, comando circt-opt]` |
| deferred-asks | pass | nessuna issue collegata |
| pr-count | pass | nessuna PR: push sul ramo `claude/agenti` (regola del progetto) |

REALITY: premise-table pass unverified=0 docs/rtl-fpga/fase1/gstack/12-plan-eng-review-test-memorie.md:8
REALITY: already-done pass nessun commit concorrente lab/rtl-fpga/fase1/fnxir/converti.py:1
REALITY: surface-check pass opzioni verificate con --help lab/rtl-fpga/fase1/fnxir/converti.py:28
REALITY: binding-decisions pass J2 K4 rispettate docs/rtl-fpga/fase1/PROGETTO-fase1.md:1
REALITY: numbers pass misurati lab/rtl-fpga/fase1/test/test_memorie.py:1
REALITY: deferred-asks pass nessuna issue docs/rtl-fpga/fase1/gstack/12-plan-eng-review-test-memorie.md:1
REALITY: pr-count pass nessuna PR docs/rtl-fpga/fase1/gstack/12-plan-eng-review-test-memorie.md:1

## Aggiunta (giro 3 del revisore sul codice): decisione Q2c

Fatto (revisore giro 3, provato): il controllo Q2 sul testo si aggira ancora in modi nuovi a ogni giro: `=` messo in
un file incluso da solo, identificatori "escaped" con `"` (`\x"`), e dà falsi errori (`` `include `` dentro una
stringa, `` `include <...> ``). Ogni toppa sul testo ne apre un'altra: il difetto è la forma, non il dettaglio.

- Nota onesta sull'ordine: Q2c è stata provata nel codice (prove con `verilator -E`) prima di scrivere questo
  rapporto; il rapporto e la revisione esterna vengono subito dopo e, se la rifiutano, si torna indietro.
- **Q2c (scelta):** il controllo legge il testo **dopo il preprocessore di Verilator** (`verilator -E -P`, strumento
  già installato e usato così com'è), con le stesse definizioni `-D` e le cartelle dei file come cartelle di
  inclusione. Include (anche `<...>` e con nome da macro), macro e commenti sono già risolti dallo strumento che fa da
  riferimento. Il lettore riconosce gli identificatori "escaped" (da `\` al primo spazio). Le stesse cartelle vanno a
  circt-verilog (`-I` e `--isystem`), così i due strumenti vedono gli stessi file.
- Alternative scartate: (a) continuare a correggere il lettore di include e macro: è riscrivere un preprocessore,
  male; (b) confrontare tutti i valori iniziali di Verilator (`--json-only`) con i `preset` di FNX-IR: più generale ma
  più lavoro e un secondo lettore di un formato esterno; resta come piano B se Q2c mostra un buco.
- Limite che resta: nessuno noto sul testo; il controllo cerca ancora solo il `=` nelle dichiarazioni di porta.
- Sezioni della skill: architettura (un solo punto, `_preprocessa` + `porte_con_valore_iniziale`), qualità (tolte
  `_file_con_inclusi` e le regole sulle macro), test (`test_errori.py`: 16 errori attesi, 2 Verilog validi che devono
  passare, 1 avviso), prestazioni (una chiamata in più a Verilator per conversione, sotto il secondo su PicoRV32,
  da misurare nella prova completa).

## Aggiunta (giro 4 del revisore): decisione Q2d, sostituisce Q2c

Fatti (revisore giro 4, provati con circt-verilog e Verilator): circt-verilog perde il valore iniziale anche per le
variabili di un'**interface** (`logic [7:0] v = 99`) e per gli **array unpacked** (`reg [7:0] m [0:1] = '{3, 4}`),
non solo sulle porte; il controllo Q2c guardava solo le porte. In più Verilator definisce `VERILATOR` e
circt-verilog no, quindi i due preprocessori potevano vedere testi diversi; e Q2c dava falsi errori sugli argomenti
predefiniti delle funzioni. Il piano B scritto per Q2c era proprio leggere l'albero di Verilator.

- Nota onesta sull'ordine: Q2d è stata provata nel codice prima di questo paragrafo; la revisione esterna viene
  subito dopo.
- **Q2d (scelta):** il convertitore legge l'albero di Verilator (`verilator --json-only -UVERILATOR`, strumento non
  modificato: include, macro e define già risolti, `VERILATOR` non definito come per circt-verilog). Ogni variabile o
  porta di un modulo o di un'interface con valore nella dichiarazione (`hasUserInit`) è accettata **solo** se è una
  variabile semplice (tipo intero o enum) dentro un modulo: è la forma che circt-verilog tiene (MISURATO: corpo di
  moduli e sotto-moduli, `logic`, `reg`, `int`, enum, dentro generate). Tutto il resto (porte, interface, array,
  struct, array packed) ferma la conversione con il nome e la posizione. Parametri, fili con assegnamento e
  argomenti di funzioni/task non contano (non sono stati iniziali). È una lista di forme permesse, non di forme
  vietate: una forma nuova che circt-verilog perde si ferma da sola.
- Tolti: il lettore del testo (`porte_con_valore_iniziale`, commenti, include) e il preprocessore `-E`: un solo modo.
- Limiti: il controllo vede solo i valori nella dichiarazione; i blocchi `initial` li trasforma CIRCT in `preset`
  (MISURATO anche dentro un'interface) o restano processi che fermano la conversione (array). Il design deve passare
  da Verilator (che è il riferimento del prodotto); un design che solo circt-verilog accetta si ferma qui.
- Test: `test_errori.py` 24 casi (porte ANSI/non-ANSI/incluse/macro/escaped, interface, array unpacked, ramo
  `ifdef VERILATOR`; Verilog valido: stringhe, `<...>`, argomenti predefiniti).

## Aggiunta (giro 5 del revisore): decisione Q2e, completa Q2d

Skill: plan-eng-review (sezioni architettura, qualità, test, prestazioni), scritta **prima** del codice.

Fatti (revisore giro 5, provati con l'interprete FNX-IR e con Verilator 5.054): una variabile **statica locale** di un
blocco procedurale o di una funzione (`always ... begin static logic [7:0] s = 55; s = s + a; ...`, o la stessa cosa
dentro una `function`) passa la conversione, ma circt-verilog 1.165 non la tiene come stato: la sostituisce con il
valore iniziale a ogni attivazione. Uscita FNX 0, 56, 56, 56 contro Verilator 0, 56, 57, 58. Succede anche senza
valore iniziale (`s = s + a` con `s` locale statica). Q2d guardava solo le variabili del corpo di un modulo (il
contenitore cambiava solo su MODULE/IFACE/FUNC/TASK, quindi una variabile in un `begin` sembrava "del modulo").

Fatti miei (MISURATO, `verilator --json-only` su un caso di prova): Verilator segna il tempo di vita di ogni
variabile (`lifetime`: VSTATICI/VSTATICE statica, VAUTOMI/VAUTOME automatica); le variabili locali delle funzioni
Verilog-2001 (`function [7:0] f; reg [7:0] t; t = x + 1; ...`) sono **statiche** per lo standard, ed è una forma
comune: fermarle tutte darebbe falsi errori su design normali. Una locale statica dà un risultato diverso solo se
viene **letta prima di essere scritta** in un'attivazione (porta un valore da un'attivazione all'altra).

- **Q2e (scelta):** per ogni variabile statica (`lifetime` VSTATIC*) dichiarata in un blocco procedurale o in una
  funzione/task (genitore BEGIN, FORK, FUNC, TASK; non MODULE, IFACE, GENBLOCK, PACKAGE):
  1. se ha un valore nella dichiarazione (`hasUserInit`): errore "valore iniziale su una variabile statica locale";
  2. altrimenti è accettata **solo** se la prima istruzione del suo blocco che la nomina (in ordine, al primo livello,
     saltando l'inizializzazione statica che Verilator aggiunge da solo, `INITIALSTATICSTMT`) è un assegnamento
     bloccante dell'intera variabile (`ASSIGN` con a sinistra il solo riferimento alla variabile) che a destra non la
     legge. Tutto il resto (prima lettura dentro un `if`, scrittura di un pezzo, scrittura dentro un ramo, lettura
     prima) ferma la conversione: "variabile statica locale che può portare un valore tra due attivazioni:
     dichiararla automatic o assegnarla tutta all'inizio del blocco".
  È di nuovo una lista di forme permesse (una sola forma sicura), non di forme vietate.
- Alternative scartate: (a) fermare tutte le locali statiche: falsi errori sulle funzioni Verilog-2001 comuni;
  (b) un'analisi completa "scritta prima di letta" con rami e cicli: più codice e più casi da sbagliare; si fa solo se
  la forma semplice dà falsi errori su un design vero (piano B); (c) confrontare con lo stato che Verilator tiene dopo
  le sue ottimizzazioni: richiede di leggere il C++ generato, un secondo formato esterno.
- Falsi errori possibili e dichiarati: una locale statica scritta tutta in ogni ramo di un `if` prima di essere letta
  è sicura ma viene fermata; rimedio per chi scrive il design: `automatic` o un assegnamento all'inizio.
- Test (`test_errori.py`): errori attesi per locale statica con valore iniziale in `always` e in `function`, locale
  statica letta prima di essere scritta (`s = s + a`), scritta solo in un ramo; validi: funzione Verilog-2001 con
  locale scritta subito, `begin : blk logic u; u = ...` in `always`, funzione `automatic`. PicoRV32 deve passare
  ancora (ha solo un task vuoto, MISURATO con grep).
- Prestazioni: nessuna chiamata in più (stesso albero di Q2d).
- Deciso da Claude, da rivedere.

## Aggiunta (giro 6 del revisore): decisioni Q4 (cicli nei processi) e Q2e-bis

Skill: plan-eng-review (architettura, qualità, test, prestazioni), scritta **prima** del codice; i fatti sotto sono
prove fatte per raccoglierli, non codice del convertitore.

Fatti (revisore giro 6, poi riprovati da me, MISURATO):
- Un ciclo `for` dentro un blocco `always @(posedge clk)` o dentro una funzione chiamata da lì dà un FNX-IR
  sbagliato **senza errore**: `c = 0; for (i = 0; i < 8; i = i + 1) c = c + a[i]; o <= c;` diventa `o = 0`
  (interprete 0x0, Verilator 0x3). Non dipende dalle variabili locali: succede anche con variabili del modulo.
- Dove nasce (letto con `--mlir-print-ir-after-all` di circt-verilog): prima di `llhd-deseq` il processo ha il ciclo
  giusto (`^bb4`/`^bb5` con la somma); dopo `llhd-deseq` il registro `o` prende la costante 0 invece del valore
  calcolato dal ciclo. È un errore del passo `llhd-deseq` di CIRCT 1.165 sui processi con un ciclo interno.
- Un ciclo in un blocco combinatorio (`always @*`, `always_comb`, funzione in `assign`) si ferma già con un errore
  (resta `llhd.combinational`, J2). PicoRV32 non ha cicli nei processi che arrivano a `llhd-deseq` (i suoi `for` sono
  in un `initial` spento e in moduli non usati): 0 trovati.
- Falso errore Q2e: in Verilog-2001 il corpo di una funzione con più istruzioni sta in `begin ... end`; Q2e guardava
  solo il primo livello e fermava `function f; reg [7:0] t; begin t = x + 1; f = t; end endfunction`, che con il
  controllo spento dà 200 cicli uguali a Verilator.

- **Q4 (scelta):** circt-verilog viene chiamato con `--mlir-print-ir-before=llhd-deseq` (opzione standard di MLIR,
  strumento non modificato): stampa il testo esatto che entra in `llhd-deseq`. Il convertitore cerca in ogni
  `llhd.process` un ciclo fra i blocchi che non passa da `llhd.wait`; se c'è, la conversione si ferma con la
  posizione nel sorgente: "ciclo (for/while) in un processo: CIRCT 1.165 lo traduce male (Q4)". Si guarda il punto
  esatto dove nasce l'errore, non il sorgente, così un ciclo che CIRCT ha già tolto (costante, ramo spento) non dà un
  falso errore.
- **Q2e-bis:** `_scritta_tutta_per_prima` entra in un `begin ... end` senza nome (BEGIN) quando è la prima istruzione
  che nomina la variabile, e applica la stessa regola alle sue istruzioni.
- Alternative scartate per Q4: (a) un nostro giro di passi `circt-opt` con lo srotolamento prima di `llhd-deseq`:
  provato, `llhd-unroll-loops` non lavora sui `llhd.process` (nessun cambiamento, MISURATO); (b) fermare ogni `for`
  dal sorgente (albero di Verilator): falsi errori sui cicli che CIRCT toglie; (c) correggere CIRCT: vietato
  (strumenti esterni non modificati).
- Piano B se i cicli servono a un design vero: provare la versione di CIRCT più nuova (solo cambio di versione dello
  strumento, con tutti i test rifatti); poi un nostro passo che srotola i cicli a numero fisso nel testo prima di
  `llhd-deseq` (formato nostro in mezzo, strumenti non toccati). La strada FIRRTL (Rocket) non ha cicli: firtool
  produce solo logica già srotolata.
- Test: `test_errori.py` aggiunge un ciclo in `always @(posedge)`, uno in una funzione chiamata da lì e uno in un
  `initial` spento con `if (0)` (deve passare); `test_memorie.py` aggiunge alla V_LOCALI una funzione Verilog-2001 con
  `begin ... end`. PicoRV32 rifatto per intero.
- Prestazioni: nessuna chiamata in più (la stampa esce dalla stessa esecuzione di circt-verilog; MISURATO dopo).
- Aggiunto durante il codice (rifacendo i casi del revisore): una locale statica letta con il nome gerarchico
  (`o <= blk.u; u = a;`) passava Q2e (Verilator la scrive come VARXREF, non VARREF) e dava un risultato diverso
  (interprete 0x0, Verilator 0x52, MISURATO; c'era già al commit 81b9a3a). Ora contano anche i VARXREF, e una locale
  statica nominata fuori dal suo blocco ferma la conversione.
- Conto dei giri del revisore: la catena aperta dopo l'ultimo PULITO (giro 3) è al giro 3 (giri 4, 5, 6 non puliti);
  il prossimo è il 4 di 5.
- Deciso da Claude, da rivedere.

## Aggiunta (revisione completa `review --all-specialists` sulle correzioni Q2c-Q4): decisione Q2f

Skill: plan-eng-review, scritta **prima** del codice. Fatti dagli specialisti (rapporto
`fase1/gstack/15-review-codice-q2-q4.md`, ognuno provato con un comando):
- (data-migration, audit casi limite) Verilator definisce da solo anche `verilator`, `verilator3`, `SYSTEMVERILOG`,
  `coverage_block_off`, `VERILATOR_TIMING`; circt-verilog definisce `__slang__`. Un valore iniziale perso dentro un
  `ifdef` su una di queste macro passa il controllo Q2d e il FNX-IR esce sbagliato in silenzio.
- (audit casi limite) Con due cartelle che hanno un file incluso con lo stesso nome, Verilator (cartelle in ordine) e
  circt-verilog (prima la cartella del file che include) leggono file diversi: stesso effetto.
- (performance) La visita ricorsiva dell'albero di Verilator cade con `RecursionError` su una catena di 600
  `else if` (prima di Q2d il file si convertiva); e `_riferimenti` rivisita tutto l'albero per ogni variabile locale:
  1000 locali, 29 s (MISURATO dallo specialista).
- Mio, guardando il codice per questa decisione: il convertitore passa di nuovo `--llhd-deseq` in `circt-opt`
  (`PASSI_CIRCT_OPT`) sui processi che circt-verilog lascia; Q4 guardava solo il testo che entra nel `llhd-deseq` di
  circt-verilog.

- **Q2f (scelta):** un solo testo per i due strumenti. Il convertitore chiede a circt-verilog il testo dopo il suo
  preprocessore (`circt-verilog -E`, opzione standard, con gli stessi `-I`, `--isystem`, `-D` della conversione) e
  dà **quel** testo a Verilator per il controllo (Q2d/Q2e). Così macro, `ifdef` e include sono già risolti come li
  risolve circt-verilog; le differenze di macro e di cartelle spariscono per costruzione, senza elenchi da tenere.
  La conversione vera resta sui file originali (le posizioni nel sorgente servono per i nomi, H5/I2).
- Visita dell'albero senza ricorsione (pila esplicita); i riferimenti si contano una volta sola per variabile in un
  dizionario; i riferimenti di ogni blocco si contano una volta per blocco; per ogni istruzione una volta sola.
- Q4 anche su `circt-opt`: `--mlir-print-ir-before=llhd-deseq` pure lì, e lo stesso controllo dei cicli.
- `cf.switch` su più righe (audit, latente: circt-verilog 1.165 non ne produce, MISURATO dallo specialista): le righe
  di un'operazione si uniscono finché le parentesi quadre si chiudono, prima di leggere i salti.
- Alternative scartate: elenco di `-U` per le macro di Verilator (va tenuto a mano a ogni versione, e non risolve gli
  include); dare il testo di circt-verilog anche alla conversione (si perdono le posizioni nei file originali).
- Test: macro `verilator` minuscola, `SYSTEMVERILOG`, due cartelle con lo stesso include, catena di 1000 `else if`
  (deve convertire), `while` e `repeat` in un processo con clock, locale statica nominata da un altro blocco (ramo
  "fuori dal suo blocco", mai provato prima: rilievo maintainability).
- Deciso da Claude, da rivedere.
