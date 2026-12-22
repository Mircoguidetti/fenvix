# N5, giro 14: revisione del codice con la skill gstack `review` (full review, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

Verificato (MISURATO, comandi e risultati sotto; programmi e file in `/tmp/r53`, copiati qui dove servono):
- Un design valido, con lo stesso circuito per i due strumenti (nessun `ifdef`), accettato dal convertitore di
  d5f512aa e diverso da Verilator al tick attivo 0 in tutte e 4 le corse (semi 3 e 5, modi v2 e v0): controllo D6
  (reset attivo basso non nella forma `negedge porta`) aggirato con due direttive `` `line `` (rilievo 1, `d6c.v`).
  Anche con `` `line `` dentro un `` `ifndef VERILATOR `` (`d6a.v`). Il buco c'è da 1d63612f (giro 12): i convertitori
  di 45a03b22 e 01063dc8 fermano lo stesso file.
- I 5 controesempi del giro 13 (`misura_giro14.sh`): rifatti, tutti e 5 fermati come in `risultato_giro14.txt`.
- `test_converti2.py`: rifatto, 65 su 65 come atteso (come `risultato_test_converti2.txt`).
- Prova a caso `fuzz_nomi.py` con il seme nuovo 8821, 1 processo, 400 casi: 0 accettati diversi da Verilator (80
  uguali, 320 fermati).
- Controllo a mano di `zeri_arrivati` / `_valori_iniziali_llhd` / il ciclo dei 3 tentativi in `mlir_da_verilog` /
  `sonda_con`: testo di circt-verilog 1.165 prima di llhd-deseq per `reg r;`, `reg s = 0;`, `initial t = 0;`
  (MISURATO: `llhd.sig : <i4>` senza valore, `llhd.sig %c0_i4`, `llhd.assign %t, %c0_i4`), quindi il controllo
  "valore nella dichiarazione" non è vero per caso su un registro senza valore iniziale.
- Colonne con tabulazioni: Verilator e circt-verilog danno la stessa colonna (`tab.v`, 2:12 per i due). `` `line ``
  semplice: Verilator e circt-verilog danno la stessa riga logica (`ln.v`, 20:13 per i due).

NON verificato:
- Altre forme che fanno coincidere due variabili sulla stessa chiave (file, riga, colonna) oltre a `` `line ``
  (per esempio file inclusi trovati in modo diverso dai due preprocessori): non cercate.
- La variante D2 (discesa) dello stesso buco: con un filo negato come clock il convertitore si ferma prima per D5
  (`d2c.v`, MISURATO), quindi non è un secondo caso; altre forme di D2 non cercate.
- `memorie_tolte` / `_elementi_per_nome` con `` `line `` (stessa lettura della riga vera al numero di riga logico):
  solo letto, nessun controesempio costruito; non è un rilievo.
- Il resto del diff 01063dc8..d5f512aa fuori dalle funzioni nominate nella richiesta è stato letto, non provato.
- Le corse a caso del giro 14 dell'autore (in `/tmp/n5fz/g14`, in corso): non toccate e non lette come risultato.

## Chi, quando, cosa

- Revisore: istanza di Claude (Opus 5.5) lanciata come revisore del codice, con solo i file e la domanda.
- Data: 22/12/2026.
- Repo `/home/user/fenvix`, ramo `claude/agenti`, HEAD 608887ec.
- Bersaglio: `git diff 01063dc8 d5f512aa -- lab/rtl-fpga/fase1 lab/rtl-fpga/n5-clock docs/rtl-fpga/n5-clock
  docs/rtl-fpga/contratti/FNX-IR-v2.md` (6.622 righe cambiate), con più attenzione a `87351feb..d5f512aa` (1.047
  righe) e `1d63612f..d5f512aa`.
- Domanda: per ogni design accettato, stessi valori di Verilator (copia 0, `--x-initial 0`) a ogni tick, o fermata
  con un messaggio.

## Esito

**NON PULITO**: 1 CRITICO, 0 ALTI, 0 MEDI, 1 BASSO.

```
Pre-Landing Review: 2 issues (1 critical, 1 informational)
[CRITICAL] (confidence: 10/10) lab/rtl-fpga/n5-clock/fnxir2/forme_negedge.py:93,144-145 — D6 aggirato con `line: la
  variabile il cui nome non si ritrova sulla riga vera viene tolta dalla chiave, e la chiave resta all'altra variabile
[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/n5-clock/RISULTATI-n5.md:46-50,648 — prova a caso del giro 14 citata
  ma non ancora nel repo; lo "0 differenze" in testa vale per il convertitore del giro 13
Gate edits: none: nessun test, soglia o controllo allentato nel diff (solo casi aggiunti a test_converti2 e test_forme)
```

## Come è stata eseguita la skill (passi e sostituzioni)

Il binario gstack non è installato: ogni comando `gstack-*` è stato sostituito a mano come scritto qui.
- Preambolo (`gstack-skill-start`): assente → modo degradato (sessione interattiva, niente telemetria).
- Step 0-1 (base, diff): la base è data dalla richiesta (01063dc8..d5f512aa), non da `origin/HEAD`; `git diff --stat`
  e `--numstat` letti; niente file non tracciati (`git status` pulito).
- Step 1.5 (scope, `plan-completion.md`): piano = `PROGETTO-n5.md` (decisione del 22/12 "Correggo alla radice e giro
  14") e §8 di `RISULTATI-n5.md`. Voce del piano: "controllo nel testo di circt-verilog che ogni 0 sia arrivato al suo
  registro, se no sonda" → FATTO (`zeri_arrivati`, ciclo in `mlir_da_verilog`, controllo anche in `sonda_con`).
  Nessuna deriva di scopo nel bersaglio.
- Step 2 (checklist): letta tutta. Tipo di PR: **mixed** (Python, shell, Markdown). Pass 1: SQL, LLM e HTML non
  applicabili (niente database, niente LLM); race: niente stato condiviso fra processi (cartelle temporanee per
  processo); shell injection: tutti i `subprocess` hanno liste di argomenti, niente `shell=True`; enum: le 3 forme
  nuove di `fuzz_nomi.FORME` sono lette da `risultato_giro14.sh` (ciclo su `FORME`); gate integrity: `gstack-gate-diff`
  assente, letti a mano i diff di `test_converti2.py`, `risultato_test_*.txt`, `fuzz_*.py`: solo aggiunte di casi,
  nessuna soglia o asserzione allentata. Pass 2: completezza (rilievo 1 è anche un buco di completezza del giro 14:
  la stessa causa del giro 13 resta su D2/D6), repo conventions: ok.
- Step 2.5 (commenti di bot): nessuna PR, niente da leggere.
- Step 3.4-3.6: `gstack-next-version`, `gstack-banned-terms`, slop scan, learnings: assenti → saltati. Ricerca web:
  non necessaria (strumenti locali, comportamento misurato).
- Step 4 (passo critico) e Step 4.5 (Review Army, `--all-specialists`): la skill vuole un sotto-agente per ogni
  specialista; la richiesta vieta altri revisori, quindi ogni lista (`testing`, `maintainability`, `security`,
  `performance`, `data-migration`, `api-contract`, `simplification`, `state-machines`, `reliability`,
  `testing-reliability`, `targeted`, `cross-cutting`) è stata applicata a mano, in questo stesso giro. Esiti per
  specialista: testing → nessun test per il rilievo 1 (D6 con `` `line ``), che è il rilievo stesso; reliability /
  state-machines → il ciclo dei 3 tentativi converge sempre (insieme `azzerare` che si restringe), nessun rilievo;
  security / data-migration / api-contract → non applicabili (nessun confine di fiducia, nessun dato persistente,
  nessuna API pubblica cambiata); performance → fino a 3 corse in più di circt-verilog per conversione e una in più
  nella sonda (con `--mlir-print-ir-before`): costo, non difetto; maintainability / simplification → nessun rilievo
  bloccante; cross-cutting → rilievo 1 (confine fra `converti.py` e `forme_negedge.py`, che usa `colonna_del_nome`).
  Design: non applicabile (niente interfacce grafiche). `SPECIALIST REVIEW: 1 finding (1 critical, 0 informational)
  from 12 specialists` (fatti a mano), PR Quality Score 8/10.
- Step 4.7 (QA esplorativa): non c'è un'app; le prove funzionali sono i confronti con Verilator (`prova2.py`) sotto,
  più `test_converti2.py` e `misura_giro14.sh` rifatti.
- Step 4.8 (edge-case audit): fatto in linea (`EDGE-CASE AUDIT (inline)`), con la rubrica "defensive-security and
  chaos engineer": rilievo 1 (posizioni non uniche); niente altro di provato. Revisore esterno della skill (Codex):
  `CODEX_MODE: not_installed`; per la richiesta non si lancia un'altra istanza.
- Confidence gate (`gstack-review-precision gate`, obbligatorio con un CRITICAL): assente; fatto a mano con il
  controesempio sotto (riga di codice citata, ingresso che la raggiunge, traccia, risultato misurato).
- Step 5 (Fix-First): revisione in sola lettura per la richiesta: nessuna correzione, nessun commit.
- Step 5.8 (`gstack-review-log`): assente; il registro è questo file. `status: issues_found`, `critical: 1`,
  `completed: true` (tutte le liste lette e applicate a mano), `converged: true` (nessuna modifica).

## Rilievo 1 — CRITICO: D6 aggirato con `` `line `` (risultato sbagliato in silenzio)

**Dove.** `lab/rtl-fpga/n5-clock/fnxir2/forme_negedge.py:93` e `:143-147` (da 1d63612f), usati da
`lab/rtl-fpga/n5-clock/fnxir2/converti2.py:233`:

```python
# forme_negedge.py:93  (_colonna_mlir: la riga si legge nel file vero con il numero di riga di Verilator)
    c = C.colonna_del_nome(righe[riga - 1], pulite[riga - 1], colonna - 1, nome)
# forme_negedge.py:141-147  (leggi_albero)
            if percorsi is not None:
                colonna = _colonna_mlir(percorsi.get(m.group(1), ""), int(m.group(2)), colonna,
                                        str(var.get("origName", var.get("name", ""))), cache)
                if colonna is None:
                    continue
            pos = (lettere[m.group(1)], int(m.group(2)), colonna)
            forme.setdefault(pos, []).append(voci)
# converti2.py:233  (_sorgente_negedge)
        blocchi = self.forme_negedge.get(_posizione(op.loc))
```

**Meccanismo.** La chiave di D2/D6 è (nome del file, riga, colonna). Con `` `line `` due variabili possono avere la
stessa riga logica, per Verilator e per circt-verilog (MISURATO: tutti e due rispettano `` `line ``, `ln.v`). Fino al
giro 11 i blocchi delle due variabili finivano sotto la stessa chiave e bastava un blocco in forma sbagliata per
fermare. Dal giro 12 `_colonna_mlir` legge la riga del **file vero** al numero di riga **logico**: per una delle due
variabili lì c'è il nome dell'altra, `colonna_del_nome` dà None e i suoi blocchi vengono tolti (`continue`). La chiave
resta con i soli blocchi dell'altra variabile, e il registro tolto, che nel MLIR ha la stessa posizione, legge la
forma dell'altra: D6 passa. La frase del docstring "una variabile il cui nome non si ritrova sulla riga resta fuori
(la conversione si ferma, mai accettata in silenzio)" (`forme_negedge.py:98-100`, anche `:12-13`) non è vera: restare
fuori dalla chiave non ferma niente se la chiave c'è per un'altra variabile.

**Controesempio** (`/tmp/r53/c/d6c.v`; `@SELF@` = percorso del file, come nei controesempi `u_*`):

```verilog
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`line 8 "@SELF@" 0
  reg [3:0] b = 4'd0;
`line 6 "@SELF@" 0
  // registro k
  // (stessa colonna)
  reg [3:0] k = 4'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  always @(posedge clk or posedge rst) if (rst) b <= 4'd5; else b <= b + x;
  assign o0 = b; assign o1 = k;
endmodule
```

`b` (riga vera 4) e `k` (riga vera 8) hanno tutti e due la riga logica 8, colonna 13. `b` ha il reset da un filo
negato (`posedge rst`, forma vietata da D6); `k` ha `negedge rst_n`. Controllo: lo stesso file senza le tre righe
`` `line ``/commento (`d6b.v`) si ferma per D6 come deve.

Comandi e risultati (MISURATO, 22/12/2026):

```
$ cd /home/user/fenvix && source /home/claude/strumenti/ambiente.sh
$ RESET_N=rst_n /tmp/r53/prog/misura.sh /tmp/r53/c/d6c.v      # convertitore di d5f512aa
== d6c.v
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x0, verilator 0x5
$ RESET_N=rst_n /tmp/r53/prog/misura.sh /tmp/r53/c/d6b.v      # stesso design senza `line
== d6b.v
ERRORE del convertitore: registro b: reset attivo basso non scritto come `negedge porta` nel sorgente: non supportato (D6; ...)
$ # chiavi di forme_negedge e posizioni del MLIR per d6c (file con @SELF@ sostituito: d6c_x.v)
('d6c_x.v', 8, 13) [[('POS', True), ('NEG', True)]]            # solo il blocco di k; quello di b è stato tolto
    %k = seq.firreg %x clock %clk reset async %0, %c0_i4 preset 0 : i4 loc(#loc7)
    %b = seq.firreg %1 clock %clk reset async %0, %c5_i4 preset 0 : i4 loc(#loc7)
#loc7 = loc(".../tmp/r53/c/d6c_x.v":8:13)
$ # convertitori di prima (FNX_CONVERTI, converti.py del commit in una copia di fase1/fnxir)
--- 45a03b22   ERRORE del convertitore: registro k: reset attivo basso non scritto come `negedge porta` ... (D6 ...)
--- 01063dc8   ERRORE del convertitore: registro k: reset attivo basso non scritto come `negedge porta` ... (D6 ...)
--- 1d63612f   seme 3 modo v2: DIFFERENZA ... interprete 0x0, verilator 0x5   (e le altre 3 corse uguali)
--- 87351feb   seme 3 modo v2: DIFFERENZA ... interprete 0x0, verilator 0x5   (e le altre 3 corse uguali)
```

Variante con `` `line `` visto solo da circt-verilog (`/tmp/r53/c/d6a.v`, stesso circuito per i due strumenti):

```verilog
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1);
  wire rst = ~rst_n;
`ifndef VERILATOR
`line 9 "@SELF@" 0
`endif
  reg [3:0] b = 4'd0;
`ifndef VERILATOR
`line 9 "@SELF@" 0
`endif
  reg [3:0] k = 4'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) k <= 4'd0; else k <= x;
  always @(posedge clk or posedge rst) if (rst) b <= 4'd5; else b <= b + x;
  assign o0 = b; assign o1 = k;
endmodule
```

Risultato (d5f512aa e 87351feb): 4 corse su 4 `uscita o0 diversa: interprete 0x0, verilator 0x5` al tick attivo 0.

Il banco: `/tmp/r53/prog/misura.sh` è `misura_giro14.sh` con la lista dei file da riga di comando e i reset dati con
`RESET_N` (passati a `prova2.corsa` come in `prova2.py --reset`); stessa macchina (`prova2.prepara`, `prova2.corsa`,
semi 3 e 5, modi v2 e v0, 200 tick attivi).

**Perché è CRITICO.** È esattamente la domanda: design valido (Verilog standard, `` `line `` è una direttiva del
preprocessore usata da chi concatena o genera file), accettato, valori diversi da Verilator dal primo tick, nessun
messaggio. È la stessa causa del giro 13 (la posizione data da Verilator non identifica la variabile che legge
circt-verilog), che la correzione del giro 14 ha chiuso solo per gli 0 (`zeri_arrivati`) e non per D2/D6, che usano
la stessa posizione. Nella regola della skill: difetto di comportamento verificato → CRITICAL.

**Frasi dei documenti smentite** dalla misura:
- `docs/rtl-fpga/contratti/FNX-IR-v2.md:86-87` (§4): "il convertitore si ferma con un messaggio" per "reset attivo
  basso non nella forma `negedge porta`".
- `docs/rtl-fpga/n5-clock/RISULTATI-n5.md:110-112` (§1): "Si fermano con un messaggio ...: discesa o reset attivo
  basso in altre forme".
- `lab/rtl-fpga/n5-clock/fnxir2/forme_negedge.py:12-13` e `:98-100`: "se le posizioni non coincidono con quelle del
  MLIR la variabile non si trova e la conversione si ferma (mai accettata in silenzio)".

**Direzione della correzione** (non fatta: revisione in sola lettura). Non togliere una variabile dalla chiave quando
il nome non si ritrova: o fermare la conversione per ogni registro con discesa o reset basso la cui chiave è stata
"perduta" da un'altra variabile, o, meglio, rendere la chiave non ambigua (per esempio fermarsi se due variabili di
Verilator hanno la stessa riga e colonna logiche, o se una riga logica non corrisponde alla riga vera, cioè se il
file ha `` `line ``). Il controllo va rifatto con `d6a.v` e `d6c.v` (devono fermarsi) e `d6b.v`.

## Rilievo 2 — BASSO: prova a caso del giro 14 citata ma non nel repo

`RISULTATI-n5.md:648` (§8, correzione del giro 13) dice "la prova a caso mirata ha le 3 forme (sezione 9)", e la testa
del file (`:46-50`, "Verificato") dà "4000 moduli ... 0 differenze silenziose; più 2000 moduli della prova mirata sui
nomi: 0". Prova:

```
$ ls lab/rtl-fpga/n5-clock/fuzz/risultato_fuzz_giro14.txt
ls: cannot access 'lab/rtl-fpga/n5-clock/fuzz/risultato_fuzz_giro14.txt': No such file or directory
$ sed -n 652,837p docs/rtl-fpga/n5-clock/RISULTATI-n5.md | grep -c 'giro 14'
0
```

`risultato_giro14.sh` c'è, ma il file dei risultati no e la §9 si ferma al giro 13: i numeri in testa sono del
convertitore del giro 13 (87351feb), non di quello di d5f512aa, e la frase non lo dice. Per la regola di CLAUDE.md lo
stato delle prove si legge nel file dei risultati: va scritto che le corse del giro 14 sono in corso, o aggiunti i
risultati. Non cambia il codice.

## Controlli fatti senza rilievi (con le prove)

- `zeri_arrivati` e il ciclo dei 3 tentativi: ogni voce deve avere nel suo hw.module un solo segnale col suo nome e
  un solo `llhd.assign` costante 0 (modo "initial") o `llhd.sig %c0` senza `llhd.assign` (modo "dichiarazione").
  Uno 0 "di troppo" su una variabile senza valore iniziale che non è una voce è innocuo (la copia 0 di Verilator dà 0
  a tutto); una variabile con valore iniziale diverso o con più valori iniziali va in `altrove` e si rifà tutto
  senza copie. Un inserimento finito nel posto sbagliato toglie la voce al giro dopo, quindi non resta nel modello.
  Non ho trovato un caso accettato sbagliato per questa strada (casi `s1.v`, `s2.v`: variabile di stato scritta con
  `=` mandata alla sonda da un commento o da `ifdef VERILATOR`: tutti e due fermati).
- Registri packed e porte `always_ff` alla sonda (`p1.sv`: porta scritta da `always_ff` con bit costanti): 4 corse
  su 4 con 0 differenze; `p2.sv`-`p4.sv` fermati per altri motivi (Q2g, `llhd.prb`).
- `misura_giro14.sh`: rifatto, i 5 `u_*` fermati (uguale a `risultato_giro14.txt`).
- `test_converti2.py`: rifatto, "risultati: 65 su 65 come atteso".

## Prova a caso (seme nuovo, 1 processo)

`python3 -I lab/rtl-fpga/n5-clock/fuzz/fuzz_nomi.py 400 8821 1 /tmp/r53/fz/nomi8821` (convertitore di d5f512aa):
400 casi su 400: 80 accettati uguali a Verilator, 320 fermati, 0 accettati diversi, 0 errori (`/tmp/r53/fz/nomi8821.log`). La grammatica di `fuzz_nomi.py` non ha `` `line `` sulla chiave di D6 né reset da filo negato, quindi
non può vedere il rilievo 1.

## Registro (al posto di `gstack-review-log`)

```json
{"skill":"review","status":"issues_found","critical":1,"informational":1,"completed":true,"converged":true,
 "findings":[
  {"severity":"CRITICAL","confidence":10,"path":"lab/rtl-fpga/n5-clock/fnxir2/forme_negedge.py","line":144,
   "category":"correctness","summary":"D6 aggirato con `line: chiave (file,riga,colonna) ambigua, la variabile il cui nome non si ritrova sulla riga vera viene tolta e il registro sbagliato legge la forma dell'altra","fingerprint":"lab/rtl-fpga/n5-clock/fnxir2/forme_negedge.py:144:correctness"},
  {"severity":"INFORMATIONAL","confidence":8,"path":"docs/rtl-fpga/n5-clock/RISULTATI-n5.md","line":648,
   "category":"docs","summary":"prova a caso del giro 14 citata ma assente; 0 differenze in testa è del giro 13","fingerprint":"docs/rtl-fpga/n5-clock/RISULTATI-n5.md:648:docs"}]}
```
