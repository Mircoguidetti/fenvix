# Giro 12, revisione gstack `review` completa (full review, `--all-specialists`) del codice N5

- **Chi:** istanza di Claude separata (Opus 5.5), ha ricevuto solo i file del repository e la domanda; non ha visto
  le conclusioni di chi ha scritto il codice (ha letto i documenti del bersaglio, che fanno parte della revisione).
- **Data:** 21/12/2026.
- **Bersaglio:** `git diff 01063dc8 1d63612f` su `lab/rtl-fpga/fase1/fnxir/converti.py`,
  `lab/rtl-fpga/fase1/prova_pico.py`, `lab/rtl-fpga/n5-clock/` (soprattutto `fnxir2/forme_negedge.py`,
  `fnxir2/test_converti2.py`, `fuzz/`, `prova-divisore/controesempi/`), `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`,
  `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md`; con più attenzione
  `git diff 45a03b22 1d63612f` (testo_pulito, colonna_del_nome, _inserisci_iniziali, _fine_istruzione, ripiego senza
  copie in mlir_da_verilog, _colonna_mlir/leggi_albero).
- **Esito: NON PULITO** — 0 CRITICO, **1 ALTO**, 0 MEDIO, 0 BASSO (provati). Per la classificazione interna della
  skill `review` il rilievo è `CRITICAL` (difetto di comportamento verificato: risultato sbagliato in silenzio);
  nella scala del progetto lo voto ALTO perché la forma che lo fa scattare è rara (vedi sotto). In tutti e due i casi
  il giro non è pulito.

Tutti i file di questa revisione sono in `/tmp/r49/` (controesempi in `/tmp/r49/ce/`). Nessun file del repository è
stato cambiato, nessun commit, nessun push.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (rifatto da me, oggi):**
- Letti per intero i diff `45a03b22..1d63612f` del codice (converti.py, forme_negedge.py, test_converti2.py,
  fuzz_n5.py, analisi.py) e dei documenti; letto il contesto in converti.py (stato_senza_iniziale, copie_con_zeri,
  posizioni_vere, registri_diversi_da_zero, mlir_da_verilog) e converti2.py (uso di forme_negedge).
- `misura_giro12.sh` con il convertitore di 1d63612f: righe **uguali** a quelle salvate in
  `prova-divisore/controesempi/risultato_giro12.txt` (`diff` vuoto; `/tmp/r49/misura_giro12_rifatta.txt`).
- `misura_giro11.sh` con il convertitore di 1d63612f: righe **uguali** alla parte "convertitore di oggi" di
  `risultato_giro11.txt` (`/tmp/r49/misura_giro11_rifatta.txt`).
- `test_converti2.py`: **61 su 61 come atteso**, file uguale a `fnxir2/risultato_test_converti2.txt`; 25 accettati e
  36 fermate (conteggio delle righe), come scritto in RISULTATI-n5.md.
- PicoRV32 convertito con 1d63612f: sha256 del `.fnx` **42c73f10…0c44**, 148 registri, come scritto.
- Numeri della prova a caso del giro 12 ricontati dagli esiti salvati (`fuzz/esiti/*.xz`): 181/162 accettati, 343 in
  tutto, 78 = 40 + 38, 88 = 45 + 43, 45 = 29 + 16; seme 1, 45a03b22 → oggi: 2 DIVERSI → uguali, 17 fermati → accettati
  (11 con messaggio D2/D6, 6 con messaggio della sonda Q5), 0 accettati → fermati. Tutto come nei documenti.
- Prova a caso nuova, **seme 9137, 400 casi** (grammatica del giro 12, 2 processi): 0 accettati DIVERSI, 36 accettati
  uguali, 364 fermati, 0 errori (`/tmp/r49/fuzz9137/esiti.jsonl`).
- Controesempi scritti a mano (sezione "Rilievi"), provati con `prova2.py` (confronto stretto) e con il confronto delle
  sole uscite (come `misura_giro12.sh` fa per `w_a3d_esc.v`), con i convertitori di 1d63612f, 45a03b22 e 01063dc8.
- Altre forme provate che **non** danno errori: colonne di Verilator con tabulazioni e con attributi `(* *)` (giuste);
  `timeunit` tre righe sotto l'intestazione (le copie non piacciono a circt-verilog, il ripiego senza copie funziona e
  il design è accettato); due `initial` sulla stessa variabile in due varianti di un modulo (0 differenze); scrittura
  gerarchica in un `initial` (fermata, J2); la stessa forma del rilievo nel modo "dichiarazione" (`always_ff`) e
  nella sonda (porta scritta da `always_ff`): fermate.

**NON verificato:**
- I 621.533 cicli di PicoRV32 contro Verilator e il 2×PicoRV32 (non rifatti: ho controllato solo lo sha del `.fnx`).
- Le prove N5 complete (`test_forme`, `test_t6`, `test_guasti`, 300 casi Q5) e i giri 8-10 dei controesempi.
- Il diff `01063dc8..45a03b22` è stato letto ma riesaminato meno a fondo (già rivisto nei giri 10 e 11).
- Strumenti della skill che mancano o non si applicano: Codex non c'è (nessuna "outside voice" Codex: questo rapporto
  è la revisione di un'istanza separata); lo strumento per lanciare sotto-agenti (Agent) non c'è in questa sessione,
  quindi i 10 specialisti e la revisione "cross-cutting" li ho fatti io uno per uno; i programmi `gstack-*` non sono
  installati in `~/.claude/skills/gstack`, li ho lanciati da `/tmp/gstack/bin` dove `bun` c'è
  (`gstack-gate-diff`, `gstack-diff-scope`, `gstack-review-precision select` e `gate`); i passi che scrivono log o
  stato di gstack (`gstack-review-log`, learnings, telemetria) non li ho fatti (revisione in sola lettura).

## Rilievi

### ALTO 1 — `colonna_del_nome`: il ripiego prende un'altra variabile con lo stesso nome; lo 0 va in un altro modulo e il registro vero resta senza 0 (risultato sbagliato in silenzio, nuovo in 1d63612f)

**Dove:** `lab/rtl-fpga/fase1/fnxir/converti.py:1117-1118` (`colonna_del_nome`), usato da `_inserisci_iniziali`
(riga 1143) per le copie con gli zeri:

```python
    trovati = [m.start() for m in re.finditer(rf"(?<![\w$\\]){re.escape(nome)}(?![\w$])", pulita)]
    return trovati[0] if len(trovati) == 1 else None
```

**Cosa succede.** Quando la colonna di Verilator non passa il controllo, il nome si cerca nella riga pulita e "deve
esserci una volta sola". Ma la dichiarazione vera può non comparire nella riga pulita come nome semplice:
- dichiarata con un identificatore con escape, `reg [3:0] \t ;` (per lo standard `\t` e `t` sono lo stesso nome;
  Verilator e circt-verilog lo trattano così), che `testo_pulito` sostituisce con spazi;
- oppure dichiarata da una macro senza argomento (`` `DICH_T ``).

Se sulla stessa riga c'è **un'altra** variabile `t` (di un altro modulo o di un blocco generate), quella è "l'unica"
occorrenza: `initial t = 0;` va dopo il suo `;`, cioè nell'altro modulo o nel blocco generate, dove `t` è un'altra
variabile. Il registro vero risulta fra le voci "messe" (azzerati), quindi non passa nemmeno alla sonda
(registri_diversi_da_zero); circt-verilog lo sostituisce con la costante scritta (il difetto Q5 che lo 0 doveva
evitare) e il modello parte da 4 dove Verilator dà 0.

**Controesempio 1** — `/tmp/r49/ce/a2_esc_mod.v` (identificatore con escape, due moduli):

```verilog
module s(input clk, input [3:0] x, output [3:0] y);
  reg [3:0] t;
  always @(posedge clk) t <= x;
  assign y = t; endmodule module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1); reg [3:0] \t ;
  s u(.clk(clk), .x(x), .y(o1));
  always @(posedge clk) if (c) \t  <= 4'd4;
  assign o0 = \t ;
endmodule
```

Valido: `verilator --lint-only --top-module q` senza errori, `circt-verilog --ir-hw --top=q` riuscito (file vero,
senza copie).

```
$ source /home/claude/strumenti/ambiente.sh
$ python3 -I lab/rtl-fpga/n5-clock/fnxir2/prova2.py /tmp/r49/ce/a2_esc_mod.v --top q --clock clk=2 --tick 200 --semi 3,5
q: clock {'clk': (2, 0)}, periodo comune 2, 1 tick attivi, contatore 0 bit
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
```

Con i convertitori di prima (stesso file, `FNX_CONVERTI`, programma `/tmp/r49/con_conv.sh` uguale al modo usato da
`misura_giro12.sh`):

```
45a03b22: ERRORE del convertitore: ... (registro senza valore iniziale tolto da circt-verilog: q.t (e,4:116,4:118)) ...
01063dc8: ERRORE del convertitore: ... (registro senza valore iniziale tolto da circt-verilog: q.t (e,4:116,4:118)) ...
```

Quindi il problema è **nuovo in 1d63612f** (prima la colonna di Verilator, che cade sul `\`, non passava il controllo
e la voce andava alla sonda, che ferma).

Il meccanismo, visto direttamente (copia scritta da `copie_con_zeri` per questo file):

```
azzerare: q t e,4:116,4:118 initial
azzerare: s t e,2:13,2:14 initial
messe [('q', 't'), ('s', 't')] mancate []
module s(input clk, input [3:0] x, output [3:0] y);
  reg [3:0] t; initial t = 0;
  always @(posedge clk) t <= x;
  assign y = t; initial t = 0; endmodule module q(...); reg [3:0] \t ;
  ...
```

`q.t` è segnato come messo, ma il suo `initial t = 0;` è finito nel modulo `s` (dopo `assign y = t;`).

**Controesempio 2** — `/tmp/r49/ce/a3_macro.v` (macro senza argomento, nessun identificatore con escape):

```verilog
`define DICH_T reg [3:0] t;
module s(input clk, input [3:0] x, output [3:0] y);
  reg [3:0] t;
  always @(posedge clk) t <= x;
  assign y = t; endmodule module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1); `DICH_T
  s u(.clk(clk), .x(x), .y(o1));
  always @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t;
endmodule
```

```
$ python3 -I lab/rtl-fpga/n5-clock/fnxir2/prova2.py /tmp/r49/ce/a3_macro.v --top q --clock clk=2 --tick 200 --semi 3,5
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 5 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
45a03b22 e 01063dc8: ERRORE del convertitore: ... registro senza valore iniziale tolto da circt-verilog: q.t (e,5:116,5:117) ...
```

**Controesempio 3** — `/tmp/r49/ce/a4_macro_gen.sv` (un solo modulo, la seconda `t` in un blocco `generate`):

```systemverilog
`define DICH_T reg [3:0] t;
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  `DICH_T for (genvar i = 0; i < 1; i++) begin : f reg [3:0] t;
    always @(posedge clk) t <= x; assign o1 = t; end
  always @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t;
endmodule
```

Con `prova2.py` il confronto stretto si ferma prima per un limite del banco (`copertura dei nomi sotto il 100% (H5):
mancano in Verilator ['f_0.t']`, una differenza dichiarata, non silenziosa); confrontando solo le uscite, come
`misura_giro12.sh` fa per `w_a3d_esc.v` (programma `/tmp/r49/solo_uscite.py`, stesso codice di quella parte di
`misura_giro12.sh`, semi 3 e 5):

```
oggi (1d63612f):
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator senza --public-flat-rw 0x0
  seme 3 modo v0: DIFFERENZA: ... interprete 0x4, verilator senza --public-flat-rw 0x0
  seme 5 modo v2: DIFFERENZA: ... interprete 0x4, verilator senza --public-flat-rw 0x0
  seme 5 modo v0: DIFFERENZA: ... interprete 0x4, verilator senza --public-flat-rw 0x0
45a03b22: ERRORE del convertitore: ... registro senza valore iniziale tolto da circt-verilog: q.t (e,3:13,3:14) ...
```

**Perché ALTO e non MEDIO/CRITICO.** È esattamente quello che la domanda chiede: un design valido, accettato, con
valori diversi da Verilator, e il convertitore di prima lo fermava. La forma però è rara: serve un nome dichiarato in
modo che non si veda come nome semplice sulla riga (escape di un nome semplice, o macro senza argomento) **e** un'altra
variabile con lo stesso nome sulla stessa riga in un altro modulo o blocco. Per la regola della skill `review` resta
un difetto verificato (`CRITICAL`, `gstack-review-precision gate`: "1 critical, confidence 9/10, blocking: yes").

**Fratelli controllati (stessa causa, contati qui):** nel modo "dichiarazione" (`always_ff`) la stessa forma dà
`assign y = t = 0;`, che circt-verilog rifiuta: ripiego senza copie e sonda, fermato (`/tmp/r49/ce/a7_esc_ff.sv`).
Nella sonda (`registri_diversi_da_zero`, stesso `_inserisci_iniziali` sul testo di `circt-verilog -E`) lo
`initial t = 1;` di una porta scritta da `always_ff` finisce anch'esso nel modulo sbagliato (visto con
`_inserisci_iniziali`: `[(3, 15, ' initial t = 1;')]`, riga del modulo `s`), ma nelle mie prove circt-verilog rifiuta
il testo della sonda ("inferred register has conflicting initial drivers") e la conversione si ferma
(`/tmp/r49/ce/a6_sonda_porta_ff.sv`): non ho trovato un caso sbagliato lì, quindi non è un rilievo a parte.
In `forme_negedge.py` (D2/D6) la chiave sbagliata non coincide con la posizione del MLIR del registro, che quindi non ha
forme e si ferma: nessun caso accettato per sbaglio trovato.

**Documenti toccati dallo stesso errore.** `FNX-IR-v2.md` §4 e `RISULTATI-n5.md` (NON verificato, giro 12) dicono che
se il nome compare una volta sola sulla riga pulita lo 0 si scrive lì, e che i casi che restano alla sonda sono
"commento o macro prima del nome quando il nome compare più di una volta": non dicono che l'unica occorrenza può essere
di un'altra variabile. Si correggono insieme al codice.

**Correzione proposta (non applicata, revisione in sola lettura):** nel ripiego accettare l'occorrenza solo se non è
prima della colonna di Verilator (un commento `/* */` contato come una colonna può solo spostare la colonna di
Verilator a sinistra della vera, quindi la vera è ≥ di quella data) e solo se la riga non ha né `` ` `` né `\` prima
dell'occorrenza trovata (macro e identificatori con escape possono nascondere il nome); altrimenti voce non messa
(sonda). Con questa regola i tre controesempi tornano alla sonda (in `a2`/`a3` la colonna di Verilator è 115, quella
trovata circa 13; in `a4` c'è un backtick prima). Aggiungere i tre file ai controesempi e un caso in
`test_converti2.py`.

## Passi della skill (`/tmp/gstack/review/SKILL.md`, gstack c2a5f2a)

- **Step 0-1 (base e diff):** base data dal chiamante (01063dc8 e 45a03b22, HEAD 1d63612f, albero pulito).
  `gstack-diff-scope 45a03b22`: BACKEND, TESTS, DOCS, AUTH true (AUTH per nomi di file, non c'è autenticazione).
  `gstack-review-precision select --all-specialists`: modo multi-agent, 10 specialisti (security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting);
  `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting.` — fatti da me uno per uno (manca lo strumento Agent).
- **Step 1.5 (piano):** il piano è la decisione del giro 12 in `PROGETTO-n5.md` e RISULTATI §8: (1) testo pulito e
  colonna del nome, (2) fine dell'istruzione con parentesi e `timeunit`, (3) "dichiarazione" per tutte le varianti,
  (4) ripiego senza copie, (5) D2/D6 con la colonna corretta. Tutti e cinque fatti nel codice. Scope drift: nessuno.
- **Step 2 (checklist), Pass 1:** SQL, concorrenza, LLM: non applicabili. Shell injection: `subprocess.run` con lista
  di argomenti, nessun `shell=True`/`os.system`/`eval` nei file del bersaglio. Enum/valori: il valore nuovo è il
  modo "dichiarazione" per tutte le voci della stessa dichiarazione; seguito in `_inserisci_iniziali`, nella sonda
  (stessa funzione) e in `copie_con_zeri`: coerente. Gate integrity: `GATE_SUMMARY: listed=7 eligible=6 inspected=6
  unread=0 tagged={RH-13:6}`; i 6 RH-13 sono `# noqa: E402` in file fuori dal bersaglio (`luce-giro5-ia/strette/`),
  ordine degli import, non un cancello allentato: nessun rilievo. Il diff dei test (`test_converti2.py`) aggiunge 5
  casi, non ne toglie.
- **Pass 2:** completezza: manca un test per il ripiego con nome nascosto (è il rilievo). Coerenza documenti: vedi
  rilievo; i numeri dei documenti sono giusti (sezione "Verificato"). Nota non contata: in RISULTATI-n5.md manca un
  punto dopo "(sezione 5)" prima di "Dei 13 controesempi" (refuso).
- **Specialisti:** testing → il rilievo ALTO 1 (caso mancante); security → file temporanei con `tempfile`, pulizia con
  `atexit`, nessun dato esterno: niente; performance → `testo_pulito` lineare, cache dei file in `forme_negedge`:
  niente; api-contract → `leggi_albero(…, percorsi=None)` compatibile, `hasattr(C, "colonna_del_nome")` per i
  convertitori vecchi: niente; data-migration, design, state-machines: non applicabili; maintainability e
  simplification (solo consigli, non contati): niente di serio; cross-cutting → il ripiego senza copie: provato con
  `timeunit` lontano dall'intestazione (copie rifiutate, rifatto sui file veri, accettato), comportamento come da
  documento.
- **Step 4.7 (prove):** misure rifatte e prova a caso nuova (sopra).
- **Step 4.8 (casi limite, "defensive-security and chaos engineer"):** fatto inline; ha prodotto i controesempi del
  rilievo e le forme provate senza errori elencate sopra. `CODEX_MODE: not_installed` (Codex assente).
- **Confidence/gate:** `gstack-review-precision gate --read-only --diff-base 45a03b22`:
  `Pre-Landing Review: 1 issues (1 critical, 0 informational)`, `[CRITICAL] (confidence: 9/10, blocking: yes)
  lab/rtl-fpga/fase1/fnxir/converti.py:1117`. `Gate edits: none` (nessun cancello allentato nel bersaglio).
- **Step 5 (fix-first):** sola lettura, nessuna correzione applicata. Punti di approvazione della skill: scelta la
  raccomandazione (riportare senza correggere) — deciso da Claude, da rivedere.

## Esito

**NON PULITO**: CRITICO 0, ALTO 1, MEDIO 0, BASSO 0.
