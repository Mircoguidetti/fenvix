# 59 — Review gstack della prova mirata, giro 2 (22/12/2026)

Skill gstack `review`, full review con `--all-specialists`, eseguita a mano da un'altra istanza di Claude (gstack non è
installato come comando: ho letto `SKILL.md`, le sezioni `full-workflow`, `review-army`, `edge-case-audit`,
`plan-completion`, `shared-code-reuse`, `preamble`, `checklist.md` e gli specialisti, e li ho applicati io ai file).
Oggetto: commit 6ad8319c (ramo `claude/agenti`, HEAD cce02ead) e la correzione preparata non applicata
(`docs/rtl-fpga/n5-clock/correzione-prova-mirata.patch`). Nessun file del repo cambiato tranne questo rapporto; nessun
commit, nessun push. Lavoro e prove in `/tmp/r59`; al massimo 3 processi alla volta.

## Cosa ha verificato / cosa NON ha verificato

Verificato (con comandi eseguiti):
- Alberi: `/tmp/r59/nuovo` = `git archive 7065644b lab/rtl-fpga` (i tre file del convertitore sono uguali in HEAD
  cce02ead: `git diff --stat 7065644b HEAD` su `fase1/fnxir` e `n5-clock/fnxir2` è vuoto); `/tmp/r59/fix` = copia di
  `/tmp/pm/fix`. Le righe `+`/`-` della patch del repo sono identiche al diff fra i due alberi (`PATCH_UGUALE`).
- `bash risultato_prova_mirata.sh` rifatto dagli esiti salvati: uscita identica a `risultato_prova_mirata.txt`.
- Ogni numero delle tabelle e del riassunto di `PROVA-MIRATA.md` confrontato con `risultato_prova_mirata.txt` e con
  gli esiti (`/tmp/r59/esiti/pm_*.jsonl`): tornano, salvo quelli del rilievo 3.
- Controlli caso per caso sugli esiti: i 3 DIVERSI del convertitore vecchio (vicine 315, bersaglio 85 e 209) oggi si
  fermano con "memoria senza valore iniziale che circt-verilog non tiene come memoria"; i 26 V3 "uguale -> fermato"
  hanno tutti il messaggio `` `line ``; i 43 B2 "fermato -> uguale" della correzione hanno tutti un elemento scritto a
  pezzi (`e*_pezzi_*`), e nessun B2 a pezzi è accettato dal convertitore del ramo.
- Rifatti i primi 30 casi `bersaglio2` (seme 1) con l'albero corretto: 30 su 30 con lo stesso esito e la stessa forma
  di `pm_fix_b2` (11 uguali, 19 fermati).
- `misura_prova_mirata.sh` rifatto sui due alberi: uscite identiche alle due sezioni di
  `prova-divisore/controesempi/risultato_prova_mirata.txt`.
- `test_converti2.py` sull'albero corretto: "68 su 68 come atteso", uscita 0 (`/tmp/r59/test_converti2_fix.txt`).
- Cercato forme vicine alle 3 corrette che danno un valore diverso da Verilator senza fermarsi, nei due alberi
  (`prova2.prepara` + `prova2.corsa`, modi v2 e v0, semi 1, 3, 5, 200 tick attivi): rilievi 1 e 2. Provato anche,
  senza trovare errori: `` `line `` in un file incluso letto anche da Verilator (si ferma), registro dichiarato da una
  macro dentro `` `ifdef VERILATOR `` (si ferma), colonne con tabulazioni (circt-verilog conta i byte come
  `_testo_da_loc`), array con valore iniziale nella dichiarazione per aggirare il conto delle `seq.firmem` (si ferma
  prima, Q2).
- Rilievi dei giri precedenti (gstack/57, gstack/58): sezione "Rilievi del giro 1".

NON verificato:
- Non ho rifatto le corse da 1000 casi (`mem`, `vicine`) né quelle del convertitore vecchio c4d21662: i loro numeri
  sono ricontati dagli esiti salvati, non rigenerati (solo 30 casi `bersaglio2` rigenerati).
- Non ho rifatto PicoRV32, `test_fnx2`, `test_guasti`, `test_cella`, `test_t6`, `test_forme`, `misura_t7`, `due_pico`,
  i 300 casi Q5, i controesempi dei giri 8-14 e del piano C, né la prova U5 con la correzione.
- Per la parte nuova di `converti.py` (registri a pezzi attribuiti dal testo) non ho trovato un controesempio con le
  forme provate (tabulazioni, indici fuori intervallo, concatenazioni, pezzi costanti); non è una dimostrazione.
- Specialisti: lo strumento per lanciare altre istanze (Agent) non c'è in questa sessione; gli specialisti
  (testing, maintainability, security, performance, simplification, reliability, targeted, cross-cutting) li ho
  applicati io, uno dopo l'altro, sugli stessi file. Codex non è installato (`CODEX_MODE: not_installed`): il
  revisore esterno lo lancia chi ha chiesto la revisione. I programmi `gstack-*` non ci sono: niente registro della
  revisione, niente `gstack-review-precision gate` (i rilievi CRITICI sono provati con i comandi qui sotto).

## Rilievi

### Rilievo 1 — CRITICO: un nome che comincia con `__V` salta tutto il controllo Q5-quinquies (memorie e registri); le forme corrette p_c56_3 e p_r55_mem_varianti_elementi tornano a dare un valore sbagliato in silenzio

Domande (b) e (c). Vale per il convertitore del ramo e per quello con la patch.

Codice: `lab/rtl-fpga/fase1/fnxir/converti.py:971` (uguale nei due alberi), in `stato_senza_iniziale`:

```python
        if "fronte" not in w or n.get("hasUserInit") or str(n.get("name", "")).startswith("__V") \
                or n.get("varType") not in ("VAR", "PORT"):
            # __V...: variabili fatte da Verilator, non nel testo
            continue
```

Un nome scritto dall'utente che comincia con `__V` è Verilog legale; Verilator e circt-verilog lo accettano. La
variabile non entra né in `"array"` né in `"candidati"`, quindi `memorie_tolte` e `registri_diversi_da_zero` non la
guardano: circt-verilog la sostituisce con una costante e il convertitore accetta.

File 1, `/tmp/r59/casi/c56_3_V.v` (p_c56_3_memoria_elemento_diviso.v con `mem` rinominato `__Vmem`):

```verilog
module cima (input clk, input w, input a, input [3:0] d, output [3:0] q);
  reg [3:0] __Vmem [0:1];
  always @(posedge clk) if (w) begin
    __Vmem[0][3:2] <= d[3:2];
    __Vmem[0][1:0] <= ~d[1:0];
    __Vmem[1] <= 4'd9;
  end
  assign q = __Vmem[a];
endmodule
```

File 2, `/tmp/r59/casi/r55_varianti_V.v` (p_r55_mem_varianti_elementi.v con `sm` rinominato `__Vsm`):

```verilog
module t(input clk, input a, input [7:0] x, output [7:0] y);
  wire [3:0] y0, y1;
  s #(.N(2)) u0(.clk(clk), .x(x[3:0]), .a(a), .y(y0));
  s #(.N(3)) u1(.clk(clk), .x(x[3:0]), .a(a), .y(y1));
  assign y = {y1, y0};
endmodule
module s #(parameter N = 3)(input clk, input [3:0] x, input a, output [3:0] y);
  reg [3:0] __Vsm [0:N-1];
  always @(posedge clk) if (a) begin __Vsm[0] <= x; __Vsm[1] <= x + 4'd1; __Vsm[N-1] <= (N > 2) ? 4'd5 : x; end
  assign y = __Vsm[N-1] ^ __Vsm[0];
endmodule
```

File 3, `/tmp/r59/casi/reg_V.v` (registro semplice, la forma Q5-quinquies di base):

```verilog
module t(input clk, input a, input [7:0] x, input [3:0] r, output [7:0] y, output [7:0] z);
  reg [3:0] __Vq;
  reg [3:0] p = 4'd0;
  always @(posedge clk) begin if (a) __Vq <= 4'd4; p <= x[3:0]; end
  assign y = {p, __Vq};
  assign z = 8'd0;
endmodule
```

Comando: `/tmp/r59/prova.sh ALBERO FILE TOP - clk=2` (stesso schema di `misura_pianoC.sh`: `prova2.prepara` con
`--clock clk=2`, poi `prova2.corsa` modi v2 e v0, semi 1, 3, 5, 200 tick attivi). Uscite complete in
`/tmp/r59/risultati_rilievi.txt`; uguali nei due alberi (`/tmp/r59/nuovo` e `/tmp/r59/fix`):

```
== c56_3_V.v (p_c56_3 con mem -> __Vmem), top cima
ACCETTATO
  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita q diversa: interprete 0x9, verilator 0x0
  seme 1 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita q diversa: interprete 0x9, verilator 0x0
  seme 3 modo v2: DIFFERENZA: ... interprete 0x9, verilator 0x0     (seme 3 v0 uguale; seme 5: 0 differenze)
== r55_varianti_V.v (p_r55_mem_varianti_elementi con sm -> __Vsm), top t
ACCETTATO
  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x50, verilator 0x0
  ... (6 corse su 6: DIFFERENZA)
== reg_V.v (registro __Vq), top t
ACCETTATO
  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita y diversa: interprete 0x4, verilator 0x0
  ... (6 corse su 6: DIFFERENZA)
== controllo: p_c56_3 originale (nome mem)
FERMATO: ErroreConversione costrutto che circt-verilog 1.165 traduce in modo diverso ... (memoria senza valore
iniziale che circt-verilog non tiene come memoria: cima.mem (e,2:13,2:16)) ...
```

Anche `reg_q.v` (lo stesso file con il nome `q`) si ferma con "registro senza valore iniziale tolto da circt-verilog".
L'unica differenza è il nome. Correzione possibile (non provata): togliere il filtro sul nome e riconoscere le
variabili di Verilator in un altro modo (per esempio: il nome non compare nel testo alla posizione `loc`), oppure,
più prudente, fermare la conversione se un file del design contiene un identificatore che comincia con `__V`.

### Rilievo 2 — CRITICO: la regola `` `line `` di D6 si aggira ancora con una direttiva in un file incluso solo da circt-verilog (`` `ifndef VERILATOR `` + `` `include ``); il rilievo CRITICO di gstack/58 non è chiuso dalla patch

Domande (b) e (c). Vale per il convertitore del ramo e per quello con la patch.

Codice (albero con la patch): `lab/rtl-fpga/n5-clock/fnxir2/forme_negedge.py:204-211`: la direttiva si cerca solo nei
file di `meta.values()`, cioè i file letti da **Verilator**. Un file incluso dentro `` `ifndef VERILATOR `` lo legge solo
circt-verilog: il suo `` `line `` sposta le posizioni del MLIR e nessuno lo vede. `_posizioni_sicure` (parte memorie
della patch) qui non conta: si ferma su `` `include ``, ma la regola D6 è un'altra.

Cartella `/tmp/r59/casi/d6_incl` (la forma di p_r55_d6_ifdef_line con il `` `line `` spostato in un file che Verilator
non legge; `@SELF@` = percorso di q.v, `@DIR@` = cartella, sostituiti da `prova_dir.sh`).

`q.v`:

```verilog
module s(input clk, input rst_n, input [3:0] x, output [3:0] o);
  reg [3:0] k = 4'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  assign o = k;
endmodule
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifdef VERILATOR
  reg [3:0] k = 4'd0;
`else
`include "@DIR@/y.vh"
`endif
  always @(posedge clk or posedge rst) if (rst) k <= 4'd5; else k <= k + x;
  s u(.clk(clk), .rst_n(rst_n), .x(x), .o(o1));
  assign o0 = k;
endmodule
```

`y.vh`:

```verilog
`line 2 "@SELF@" 0
  reg [3:0] k = 4'd0;
```

I due strumenti vedono lo stesso circuito (la stessa dichiarazione `reg [3:0] k = 4'd0;`, lo stesso blocco
`always`); cambia solo la posizione che circt-verilog dà a `q.k`: riga 2 colonna 13 di q.v, dove Verilator ha `s.k`
scritto con `negedge rst_n`. Il convertitore prende la forma di `s.k` per `q.k` (che invece è `posedge` di un filo
negato) e accetta.

Comando: `/tmp/r59/prova_dir.sh ALBERO /tmp/r59/casi/d6_incl q rst_n clk=2` (come `prova.sh`, con la cartella
copiata). Uscita, uguale nei due alberi:

```
ACCETTATO
  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 1 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
```

È lo stesso valore sbagliato del rilievo CRITICO di gstack/58 (0x0 contro 0x5 al tick 0). Il documento dice "la
direttiva si cerca in tutto il testo di ogni file letto da Verilator" (sezione 4): è vero, ma non basta, e la sezione
"NON verificato" non nomina questo caso. `circt-verilog -E` non aiuta: nel testo preprocessato la direttiva sparisce
(provato). Correzione possibile (non provata): cercare `` `line `` anche nei file nominati da ogni `` `include `` dei
file letti (a testo, senza guardare gli `` `ifdef ``, con i percorsi `-I`), e fermare se un `` `include `` non si
risolve; oppure fermare D2/D6 quando un file ha un `` `include `` dentro un ramo `` `ifdef ``/`` `ifndef ``/`` `else ``.

### Rilievo 3 — BASSO: tre frasi di `PROVA-MIRATA.md` non tornano con i file dei risultati

Domanda (a). Una sola causa (testo del documento), tre punti:

1. Sezione 2, riga 103: "tipo `bit` 261". Nel generatore l'etichetta `bit` vuol dire due cose diverse:
   `tipo = r.choice(["reg", "logic", "bit"])` e la scrittura `s == "bit"` (`m[..][i] <= b[0];`), tutte e due con
   `forma.append`/`forma += [...]` "bit" (`prova_mirata.py`, `genera_mem` e `_scritture_mem`). Conto rifatto rigenerando
   il testo dei 673 casi accettati di `pm_nuovo_mem` (`python3 -I /tmp/r59/conta_bit.py
   /tmp/r59/esiti/pm_nuovo_mem.jsonl mem`, stesso `random.Random(seme * 1000003 + k)` di `conta_firmem.py`, con
   controllo che la forma rigenerata sia quella salvata):
   `{'accettati': 673, 'tipo_bit': 134, 'scrittura_bit': 165, 'etichetta_bit': 261}`. I casi con memoria di tipo `bit`
   sono 134, non 261 (in `firmem`: 48 di tipo `bit` su 63 con l'etichetta). La copertura resta ampia; il numero è
   sbagliato.
2. Sezione 2, riga 107: "memoria piccola che circt-verilog non tiene come memoria (86)", fra le "forme che il
   convertitore non accetta per classe". Dagli esiti, gli 86 casi sono memorie da 8 a 64 elementi (d16 23, d64 10,
   d8 8, d32 8, il resto in sotto-moduli da 16-64), che circt-verilog sostituisce in tutto o in parte con costanti e
   che il convertitore ferma: sono proprio la forma a rischio del punto 1, presa con un messaggio, non "piccole" né
   fermate "per classe". La risposta al punto 1 resta giusta (nessun valore sbagliato in silenzio), ma il documento
   nasconde che in 86 casi su 1000 circt-verilog non ha tenuto la memoria.
3. Sezione 1, riga 58: "Tre famiglie:" seguito da cinque famiglie (`mem`, `vicine`, `bersaglio`, `firmem`,
   `bersaglio2`).

## Rilievi del giro 1 (gstack/57, gstack/58): sono chiusi?

- gstack/57 ALTO (`mem` non produce mai una `seq.firmem`): chiuso. Famiglia `firmem`: 168 accettati, 64 con
  `seq.firmem`, 0 diversi (`risultato_prova_mirata.txt`).
- gstack/57 BASSO (`conta_firmem.py` contava le istruzioni): chiuso (`for f in set(forme[k])`, un caso conta una volta).
- gstack/57 BASSO (commenti di `memorie_tolte`): chiuso nella patch.
- gstack/58 CRITICO (`` `line `` dopo un commento o in una macro): chiuso per quelle due forme (i 3 file `pm_d6_*`,
  `pm_c56_2_*` si fermano con la patch, rifatto), **non chiuso come classe**: rilievo 2 di questo giro.
- gstack/58 MEDIO (nessun caso "elemento a pezzi" arrivava al confronto): chiuso. `bersaglio2`: 43 casi B2 con pezzi
  accettati e uguali a Verilator con la patch, 0 diversi; controllato caso per caso.

## Conti controllati e giusti (non sono rilievi)

- Tabella 2: `mem` 1000 = 673 + 327 + 0; `firmem` 200 = 168 + 32 + 0. Forme a rischio: `cost_cost` 117,
  `cost_dati` 138, `tiene_cost` 183, `pezzi_cost` 152, `case` 132, `costante_per_P` 268; `firmem`: `cost` 35,
  `cost_per_P` 45. `conta_firmem`: 673 registro-array in `mem`; 64 `seq.firmem` + 104 registro-array in `firmem`.
- Tabella 3.1: `vicine` 290/710/0 (vecchio: 1 DIVERSO, caso 315); `bersaglio` 56/244/0 (vecchio: casi 85, 209);
  `bersaglio2` 37/163/0.
- 3.2: 26 V3 e 2 V1 "uguale -> fermato" in `vicine`; 8 B1 in `bersaglio`.
- Sezione 4: 0 diversi su 1000 + 300 + 300 + 100 + 200 = 1900 casi con la patch; 43 B2 "fermato -> uguale"; nessun
  altro esito cambia (confronti 0 su `mem`, `firmem`, `vicine`, `bersaglio`); `test_converti2` 68 su 68 (rifatto).
- Tabella 3.3: rifatta sui due alberi, identica.

## Pre-Landing Review (formato gstack)

```
Scope Check: CLEAN — i file del commit sono quelli chiesti (prova in file separati, patch non applicata, rapporti).
Plan completion audit: not run (nessun piano legato al ramo; intento dalla richiesta di Mirco e dal messaggio del commit).
Gate edits: none — il commit non tocca test né controlli (la patch non è applicata e non cambia test).
Codex: not installed; outside coverage unavailable (il revisore esterno lo lancia il chiamante).
Specialisti: applicati in sequenza da questa istanza (nessuno strumento Agent): nessun rilievo in più oltre a 1-3.
Pre-Landing Review: 3 issues (2 critical, 1 informational)
[CRITICAL] (confidence: 10/10) lab/rtl-fpga/fase1/fnxir/converti.py:971 — nome `__V...` escluso da Q5-quinquies: valore sbagliato in silenzio
[CRITICAL] (confidence: 10/10) lab/rtl-fpga/n5-clock/fnxir2/forme_negedge.py:204 (patch) / :202 (ramo) — `line in un file incluso solo da circt-verilog aggira D6
[INFORMATIONAL] (confidence: 10/10) docs/rtl-fpga/n5-clock/PROVA-MIRATA.md:58,103,107 — tre frasi non tornano con i risultati
```

## Verdetto

**Non pulito.** Rilievi provati: 2 CRITICI (rilievo 1: nome che comincia con `__V`, nei due alberi; rilievo 2:
`` `line `` in un file incluso solo da circt-verilog, nei due alberi), 0 ALTI, 0 MEDI, 1 BASSO (rilievo 3: tre frasi
del documento). I conti delle corse tornano; i rilievi del giro 1 sono chiusi tranne la classe del CRITICO di gstack/58.
