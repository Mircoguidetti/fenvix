# Giro 13, revisione gstack `review` completa (full review, `--all-specialists`) del codice N5

- Chi sono: un'istanza di Claude separata. Ho ricevuto solo i file e la domanda, non le conclusioni di chi ha scritto il codice.
- Data: 21/12/2026
- Bersaglio: `git diff 01063dc8 87351feb` (con più attenzione `45a03b22..87351feb` e `1d63612f..87351feb`) su
  `lab/rtl-fpga/fase1/fnxir/converti.py`, `lab/rtl-fpga/fase1/prova_pico.py`, `lab/rtl-fpga/n5-clock/` (fnxir2, fuzz,
  controesempi), `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`,
  `docs/rtl-fpga/contratti/FNX-IR-v2.md`. Nel repo `HEAD` è 5d49f668 (un merge), ma su questi percorsi è identico a 87351feb
  (`git diff --stat 87351feb HEAD -- lab/rtl-fpga/fase1 lab/rtl-fpga/n5-clock docs/rtl-fpga/n5-clock docs/rtl-fpga/contratti` non stampa niente).
  Ho estratto i convertitori con `git archive` in `/tmp/r51/vecchio_<commit>` (87351feb, 1d63612f, 45a03b22, 01063dc8).

## Esito: NON PULITO

**1 CRITICO, 0 ALTI, 0 MEDI, 0 BASSI.**

Esiste un design Verilog valido: Verilator e circt-verilog lo accettano così com'è, e le due strade del `ifdef` hanno lo stesso
significato. Il convertitore di 87351feb lo **accetta**, e dal tick attivo 0 dà valori **diversi** da Verilator
(prova2, confronto stretto, modi v2 e v0). Il buco è entrato al giro 10 (67a7938c): 45a03b22, 1d63612f e 87351feb sbagliano,
01063dc8 si ferma come deve.

## Cosa ha verificato / cosa NON ha verificato

Verificato (comandi eseguiti, risultati qui sotto):
- Il controesempio del rilievo 1 con i convertitori di 87351feb, 1d63612f, 45a03b22 e 01063dc8 (prova2, semi del banco 13 e 29, modi v2
  e v0, 200 tick attivi). Ho anche guardato la copia che `copie_con_zeri` dà a circt-verilog: lo 0 finisce nella strada
  `ifdef VERILATOR`, che circt-verilog non compila.
- Una seconda forma con la stessa causa (direttiva `` `line ``): sbagliano 87351feb e 45a03b22, 01063dc8 si ferma.
- `misura_giro13.sh` rifatto con il convertitore di oggi: le 13 fermate di `risultato_giro13.txt` sono identiche, riga per riga.
- Prova a caso con semi nuovi, sul convertitore di oggi:
  - `fuzz_nomi.py 200 6203 1`: 34 accettati uguali, 166 fermati, 0 accettati diversi, 0 errori;
  - `fuzz_n5.py 150 5519 1`: 6 accettati uguali, 144 fermati, 0 accettati diversi.
  Nessuna delle due grammatiche genera una strada `ifdef` che Verilator e circt-verilog risolvono in modo diverso, quindi non
  potevano trovare il rilievo 1.
- Ho ricontato dagli `esiti/*.jsonl.xz` salvati la tabella del giro 13 in RISULTATI-n5.md, sezione 9:
  - fuzz_n5 semi 1 e 2: 0/156/1844 e 0/143/1857; con 1d63612f: 0/175/1825;
  - fuzz_nomi semi 1 e 2: 0/170/830 e 0/194/806; con 1d63612f: 49/423/528.
  Torna anche la frase "I 50 casi del seme 1 con solo nomi semplici sono tutti accettati e uguali": ho rigenerato i casi da
  `genera_nomi` con lo stesso seme e ne risultano 50 su 50 accettati uguali. Torna anche "253 casi" (423 − 170).
- Come Verilator conta le colonne (prova con `--json-only` in `/tmp/r51/col/c.v`): un tab vale 1 colonna, e un attributo `(* *)`
  prima del nome non sposta la colonna. Quindi qui `colonna_del_nome` non sbaglia.
- Lettura del codice: `testo_pulito`, `colonna_del_nome`, `_inserisci_iniziali`, `_fine_istruzione`, `copie_con_zeri`,
  `_albero_dei_file`, `posizioni_vere`, `_colonna_vera`, il ripiego senza copie in `mlir_da_verilog`,
  `registri_diversi_da_zero` (sonda), `stato_senza_iniziale`, `_colonna_mlir`/`leggi_albero` in `forme_negedge.py`, i casi nuovi
  di `test_converti2.py`, la lista `permessi` di `prova_pico.py`.

NON verificato:
- Non ho rifatto le altre prove a caso grandi (4000 + 2000 moduli) né `prova_pico.py` (621.533 cicli). Non ho rifatto i numeri delle
  sezioni 2-8 di RISULTATI-n5.md, a parte quelli elencati sopra.
- Non ho cercato fino in fondo altre differenze fra i preprocessori di Verilator e di circt-verilog oltre a `` `ifdef VERILATOR `` e
  `` `line ``: per esempio gli include risolti in modo diverso dalla cartella della copia. Quella strada la ferma comunque il
  controllo "file con lo stesso nome in cartelle diverse" di `forme_negedge`, per il caso che ho pensato.
- Non ho provato su D2/D6 (`forme_negedge`) la stessa causa (albero di Verilator sui file veri). Per ragionamento lì la posizione non
  coincide e la conversione si ferma (non è una differenza in silenzio), ma non l'ho provato.
- Il valore del rilievo è giudicato da me secondo la regola della skill (difetto di comportamento provato = CRITICAL). Lo strumento
  `gstack-review-precision gate`, che la skill chiede quando c'è almeno un CRITICAL, non è installato (vedi sotto).

## Come ho seguito la skill (gstack `review`, /tmp/gstack commit c2a5f2a)

La skill è eseguita a mano: in questa macchina non ci sono `~/.claude/skills/gstack/bin/*` né Codex, e io non ho lo strumento
Agent per lanciare sotto-agenti. Passo per passo:
- Step 0/1 (ramo e diff): il bersaglio è un intervallo di commit dato, non una PR; il diff non è vuoto (100 file, +3407/−211 da
  01063dc8). `BASE_REFRESH`: non eseguito, uso i commit dati. `gstack-review-log --start`, `gstack-gate-diff`,
  `gstack-contributor-mode`: assenti, **Gate integrity: UNAVAILABLE (helper non installato)**.
- Step 1.5 (scope e piano): nessun piano legato a questa revisione. Intento letto dai messaggi dei commit (giri 10-13) e da
  PROGETTO-n5.md. Niente fuori tema: i file cambiati sono quelli dei giri 10-13.
- Step 2: letti `checklist.md`, `sections/full-workflow.md`, `review-army.md`, `edge-case-audit.md`, `plan-completion.md`,
  `shared-code-reuse.md`. Step 2.5 (commenti dei bot): nessuna PR, non applicabile.
- Step 3/3.5 (diff, scansione dei gate): ho letto a mano i blocchi dei test. In `test_converti2.py` tre casi passano da "fermato"
  ad "accettato" (`None`). È un rilassamento giustificato da una decisione e da una misura visibili nel diff (giro 10, decisione
  di Mirco del 20/12, `misura_giro10.sh`/`risultato_giro10.txt`): non è un rilievo. In `prova_pico.py` la lista `permessi`
  si allarga a `trace_data` e `current_pc`, con il motivo scritto (sempre X in Verilator, `'bx` alla riga 1974). Giustificato,
  non è un rilievo. Termini vietati / slop scan: strumenti assenti.
- Step 3.6 (lezioni passate, ricerca sul web): strumenti assenti. Nessuna ricerca necessaria: la prova è un esperimento locale.
- Step 4 (passata critica, checklist Pass 1 e Pass 2):
  - PR type: mixed (codice Python, test, Markdown);
  - SQL, LLM, async e frontend: non applicabili;
  - Shell injection: `_esegui` usa liste, niente `shell=True`: pulito;
  - Enum/valori: il rilievo 1 è un caso di "ingresso accettato in più" (copie con gli 0) che un consumatore (circt-verilog, che
    usa il suo preprocessore) non tratta come pensato.
  - Sideways sweep: l'albero di Verilator sui file veri si usa in `copie_con_zeri` (`_albero_dei_file`) e in
    `forme_negedge.forme_negedge`. Il secondo, quando non trova la posizione, si ferma.
- Step 4.5 (Review Army, `--all-specialists`): `Dispatching 0 specialists` come sotto-agenti, perché lo strumento Agent non c'è.
  Ho applicato a mano, uno per uno, i 10 specialisti: testing, maintainability, security, performance, data-migration, api-contract,
  design, simplification, state-machines, cross-cutting.
  - testing: manca un test con `` `ifdef VERILATOR `` intorno a una dichiarazione (stessa causa del rilievo 1, non un rilievo a parte);
  - security: nessun rilievo (file temporanei con `mkdtemp`, nessuna shell);
  - performance: nessun rilievo (una corsa di Verilator in più per `copie_con_zeri`, accettabile);
  - maintainability e simplification (solo consigli): `converti.py` ha 2569 righe, solo un consiglio, non conta;
  - data-migration, api-contract, design, state-machines: non applicabili;
  - cross-cutting: il confine fra il preprocessore di Verilator e quello di circt-verilog, cioè il rilievo 1.
  Riuso di codice: `forme_negedge._colonna_mlir` riusa `C.colonna_del_nome` e `C.testo_pulito`. Bene, nessuna proposta.
- Step 4.7 (QA esplorativa): `../qa/sections/exploratory.md` esiste in /tmp/gstack ma l'installazione gstack no. Al suo posto ho
  fatto le prove dirette con prova2, sopra.
- Step 4.8 (edge-case audit, in linea): fatto qui. Ho guardato i casi limite dei preprocessori (`ifdef` di strumento, `` `line ``,
  include), tab, attributi, generate senza `begin` (non valido per i due strumenti: un blocco generate senza nome non si può
  nominare da fuori), variabili di package (circt-verilog lascia un processo, la conversione si ferma).
  `gstack-outside-voice --pass edge-case` / `CODEX_MODE: unavailable` (Codex non installato, nessun revisore esterno lanciato da me:
  questo rapporto è già quello di un'istanza separata).
- Confidence / precision gate: `gstack-review-precision gate` non installato. Ho verificato a mano il rilievo con prova eseguita,
  `path:line` e citazione (confidenza 10/10).
- Step 5 (Fix-First): revisione in sola lettura per richiesta. Nessuna modifica al repo, nessun commit. Il punto di approvazione
  "correggere o no" è **deciso da Claude, da rivedere**: si segnala soltanto.
- Step 5.8 (log): `gstack-review-log` assente. Il risultato è questo file.

```
Pre-Landing Review: 1 issue (1 critical, 0 informational)
[CRITICAL] (confidence: 10/10) lab/rtl-fpga/fase1/fnxir/converti.py:1379-1409 — copie_con_zeri cerca la dichiarazione nell'albero di Verilator sui file veri (preprocessore di Verilator, VERILATOR definita), ma circt-verilog compila le copie con il suo preprocessore: con la dichiarazione in strade `ifdef VERILATOR`/`else` (o dopo un `line) lo 0 finisce in testo morto, la voce risulta "messa", la sonda non parte e il registro viene sostituito da una costante.
Gate edits: none: i rilassamenti dei gate nel diff (test_converti2 da fermato ad accettato, permessi di prova_pico) sono giustificati da decisioni e misure visibili nel diff; scansione automatica dei gate UNAVAILABLE (helper non installato)
```

## Rilievo 1 — CRITICO: lo 0 si scrive dove circt-verilog non legge (preprocessore diverso), il registro resta senza valore iniziale e senza sonda

### Dove (codice di 87351feb)

- `lab/rtl-fpga/fase1/fnxir/converti.py:1379` `albero, file_di = _albero_dei_file(file_v, top, definizioni)`.
  `_albero_dei_file` (riga 1344) lancia `verilator --json-only` **sui file veri**, con il preprocessore di Verilator, che
  definisce `VERILATOR`.
- Righe 1386-1395: la posizione della dichiarazione viene da quell'albero (`posti[(modulo, nome)]`) e diventa `loc=f"x,{m.group(2)}"`
  per `_inserisci_iniziali` sul testo vero.
- Righe 1408-1409: le voci inserite vanno in `messe`, e in `mlir_da_verilog` (riga 853) diventano `senza_iniziale["azzerati"]`:
  non sono più fra i `candidati`, quindi `registri_diversi_da_zero` (la sonda) non le guarda.
- circt-verilog invece compila le copie con il **suo** preprocessore, dove `VERILATOR` non è definita (riga 855, `sorgente = ... + copie`).
- Questo contraddice la regola Q2f scritta nella docstring di `valori_iniziali_non_supportati` (righe 107-108): "Verilator legge il
  testo dopo il preprocessore di circt-verilog: macro, `ifdef` e include sono risolti come li risolve circt-verilog". Il controllo
  Q5 (`stato_senza_iniziale`) segue la regola, la scrittura dello 0 no.

### Controesempio (`/tmp/r51/t/a3_ifdef_public.v`, per intero)

```verilog
module q(input clk, input c, input [3:0] d, output [3:0] o, output [3:0] p);
`ifdef VERILATOR
  reg [3:0] r /* verilator public */;
`else
  reg [3:0] r;
`endif
  reg [3:0] s = 0;
  always @(posedge clk) if (c) r <= 4'd4;
  always @(posedge clk) s <= d;
  assign o = r;
  assign p = s;
endmodule
```

Le due strade dichiarano lo stesso registro, e cambia solo il commento `verilator public`. È una forma comune nei design veri
(annotazioni per Verilator sotto `` `ifdef VERILATOR ``). Verilator e circt-verilog la accettano senza modifiche. Il registro `s`
serve solo a usare il clock: senza di lui il convertitore si ferma con "la porta non è usata da niente" (file
`/tmp/r51/t/a1_ifdef.v`).

### Comando e risultato

Programma `/tmp/r51/corri.sh` (lo stesso schema di `misura_giro13.sh`: `prova2.prepara` + `prova2.corsa`, confronto stretto, semi
13 e 29, modi v2 e v0, 200 tick attivi; `FNX_CONVERTI` sceglie il converti.py):

```
$ for c in 87351feb 1d63612f 45a03b22 01063dc8; do echo "== $c"; FNX_CONVERTI=/tmp/r51/vecchio_$c/lab/rtl-fpga/fase1/fnxir/converti.py /tmp/r51/corri.sh a3_ifdef_public.v q 0; done
== 87351feb
  seme 13 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o diversa: interprete 0x4, verilator 0x0
  seme 13 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o diversa: interprete 0x4, verilator 0x0
  seme 29 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o diversa: interprete 0x4, verilator 0x0
  seme 29 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o diversa: interprete 0x4, verilator 0x0
== 1d63612f
  (le stesse 4 righe: DIFFERENZA al tick attivo 0, interprete 0x4, verilator 0x0)
== 45a03b22
  (le stesse 4 righe: DIFFERENZA al tick attivo 0, interprete 0x4, verilator 0x0)
== 01063dc8
ERRORE del convertitore: costrutto che circt-verilog 1.165 traduce in modo diverso da Verilator e dallo standard (registro senza valore iniziale tolto da circt-verilog: q.r (e,2:13,2:14)): circt-verilog lo sostituisce con una costante (il valore di reset o l'unico valore scr...
```

Con il repo così com'è, senza `FNX_CONVERTI`, il risultato è lo stesso: `/tmp/r51/corri.sh /tmp/r51/t/a2_ifdef.v q 0`, stessa forma
senza il commento, dà 4 DIFFERENZE al tick attivo 0, 0x4 contro 0x0.

### Perché: la copia data a circt-verilog

Script in linea con il converti.py di 87351feb: `valori_iniziali_non_supportati` e poi `copie_con_zeri` sul file sopra.

```
azzerare: [('r', 'e,2:13,2:14', 'initial')] candidati: []
messe: ['r'] mancate: []
module q(input clk, input c, input [3:0] d, output [3:0] o, output [3:0] p);
`ifdef VERILATOR
  reg [3:0] r /* verilator public */; initial r = 0;
`else
  reg [3:0] r;
`endif
...
```

`initial r = 0;` è scritto nella strada `VERILATOR`, che circt-verilog salta. Il registro che circt-verilog compila (riga 5) resta
senza valore iniziale, e circt-verilog lo sostituisce con la costante 4 (forma Q5). Verilator (copia 0) parte da 0. Siccome `r`
è fra i `messe`, la sonda non parte e il convertitore accetta.

### Stessa causa, seconda forma: `` `line `` (`/tmp/r51/t/a4_line.v`, per intero)

```verilog
module q(input clk, input c, input [3:0] d, output [3:0] o, output [3:0] p);
`ifdef MAI_DEFINITA
  reg [3:0] r;
`endif
`line 3 "/tmp/r51/t/a4_line.v" 0
  reg [3:0] r;
`line 7 "/tmp/r51/t/a4_line.v" 0
  reg [3:0] s = 0;
  always @(posedge clk) if (c) r <= 4'd4;
  always @(posedge clk) s <= d;
  assign o = r;
  assign p = s;
endmodule
```

Risultati:
- 87351feb (`/tmp/r51/corri.sh a4_line.v q 0`) e 45a03b22 (`FNX_CONVERTI=...`): 4 DIFFERENZE al tick attivo 0 (uscita o:
  interprete 0x4, verilator 0x0);
- 01063dc8: si ferma ("registro senza valore iniziale tolto da circt-verilog: q.r").

Verilator dice che `r` è alla riga 3, e la copia scrive lo 0 dentro `ifdef MAI_DEFINITA`. Questa forma è più rara (`` `line ``
compare soprattutto nel codice generato). La conto nello stesso rilievo: la causa è una sola.

### Documenti toccati dallo stesso rilievo

Queste frasi sono smentite dal controesempio:
- RISULTATI-n5.md, righe 30-31 e 227-231: "il convertitore scrive 0 in ogni registro semplice senza valore iniziale, come la copia
  0 di Verilator". Per `r` qui non lo scrive, e lo crede scritto.
- La lista "NON verificato" (righe 56-65, sotto "NON verificato" della riga 52), che elenca i casi in cui lo 0 non si dà e decide la sonda, non contiene questo caso.
- FNX-IR-v2.md, §4, "la dichiarazione si cerca nell'albero di Verilator letto dai file veri": descrive il metodo, ma non dice che
  può puntare a testo che circt-verilog non compila.

### Voto

CRITICO (gstack: CRITICAL, confidenza 10/10):
- è un risultato sbagliato in silenzio su un design valido accettato;
- c'era già da 45a03b22 (giro 10, 67a7938c), quindi non è nuovo del giro 13;
- 01063dc8 lo fermava.

### Correzione possibile (solo un'indicazione; scegliere è di Mirco)

Due strade:
- cercare la dichiarazione nello stesso albero che segue Q2f (testo dopo `circt-verilog -E`), riportandola ai file veri;
- oppure tenere lo 0 solo se Verilator letto con `-E` di circt-verilog e Verilator sui file veri danno la stessa posizione per la
  stessa variabile. Il caso più semplice: nessuna direttiva `` ` `` fra l'inizio del file e la dichiarazione, che è rigido.
  Altrimenti la voce torna alla sonda.

In tutti e due i casi servono un test con `` `ifdef VERILATOR `` e uno con `` `line ``, e una forma `ifdef` di strumento nella
grammatica di `fuzz_nomi.py`.

## Altre cose guardate, senza rilievi provati

- `colonna_del_nome` (giro 13): senza la ricerca sulla riga, se la colonna non si può usare la voce va alla sonda. Le 13 fermate dei
  `v_*` sono rifatte e identiche.
- `testo_pulito`: stringhe con escape e a capo, `//` dentro stringhe e nomi con escape, `\` a fine riga nelle macro: righe e colonne
  restano. Nessun controesempio trovato.
- `_fine_istruzione` / `_inserisci_iniziali`: cercato un `initial` scritto fuori dallo scope della variabile, con un generate a una
  sola voce senza `begin`. Non si può fare: un blocco generate senza nome non si può nominare da fuori, slang dà "cannot reference
  unnamed generate block", e la forma `g: if (...)` non è valida per nessuno dei due strumenti (`/tmp/r51/t/a5_gen.sv`,
  `/tmp/r51/t/a6_gen.sv`).
- Ripiego senza copie in `mlir_da_verilog`: gli `azzerati` tornano fra i `candidati` e la sonda li inserisce con 0 solo dopo averli
  svuotati. Coerente.
- `_colonna_mlir`/`leggi_albero`: se la colonna non si può usare, la variabile resta fuori e la conversione si ferma (sicuro).
- Variabile di package senza valore iniziale scritta in un blocco con fronte (`/tmp/r51/t/a7_pkg.sv`): `stato_senza_iniziale` la
  salta, ma circt-verilog lascia un `llhd.process` con `llhd.global_signal`, quindi non c'è una differenza in silenzio. Non è un rilievo.

## Riepilogo per il conteggio dei giri

- Rilievi provati: CRITICO 1, ALTO 0, MEDIO 0, BASSO 0.
- Esito: **NON PULITO**.
