# Giro 11, revisione gstack `review` completa (full review, `--all-specialists`) del codice N5

Revisore: istanza di Claude separata. Ha ricevuto solo i file e la domanda, non i rapporti degli altri revisori né la
memoria del progetto. Data: 20/12/2026.

Bersaglio: `git diff 01063dc8 45a03b22` su `lab/rtl-fpga/fase1/fnxir/converti.py`, `lab/rtl-fpga/fase1/prova_pico.py`,
`lab/rtl-fpga/n5-clock/`, `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`,
`docs/rtl-fpga/contratti/FNX-IR-v2.md`; con più attenzione `git diff 67a7938c 45a03b22` sugli stessi percorsi
(`_fine_istruzione`, `posizioni_vere`, `_colonna_vera`, mappa di `copie_con_zeri`, `prova_pico.py`).

## Esito

**NON PULITO**: 1 critico, 0 alti, 1 medio, 0 bassi (provati).

1. CRITICO: il convertitore di 45a03b22 accetta un design valido e dà valori diversi da Verilator (0x4 contro 0x0
   al tick 0) quando un commento a blocco sta prima della dichiarazione del registro sulla stessa riga, per esempio
   una dichiarazione commentata `/*reg [3:0] u;*/ reg [3:0] u;`. C'era già con 67a7938c; con 01063dc8 si fermava.
2. MEDIO: le copie con gli zeri rendono non valido un design valido (`timeunit` dopo un'intestazione ANSI con una
   porta `output reg`; un modulo usato con due insiemi di parametri, uno con `always_ff` e uno con `always`):
   circt-verilog fallisce e la conversione si ferma con un messaggio sbagliato. C'era già con 67a7938c; 01063dc8 li
   accettava con 0 differenze.

## Cosa ha verificato / cosa NON ha verificato

Verificato:
- MISURATO: i 13 controesempi di questo rapporto (file in `/tmp/r47/casi/`, copiati qui sotto), ognuno con
  `prova2.py` (modi v2 e v0, semi 3 e 4, 200 tick attivi) e i tre convertitori: 45a03b22, 67a7938c e 01063dc8 (presi
  con `git archive`, caricati come `FNX_CONVERTI`).
- MISURATO: le colonne che Verilator scrive nell'albero `--json-only` letto dai file veri: un commento a blocco
  (anche su più righe) vale 1 colonna e una macro vale 0 colonne; un tab vale 1 (`/tmp/r47/bin/locs.py`, file
  `d2.v`, `d4.v`, `d1_tab.v`). `circt-verilog -E` mette uno spazio al posto di ogni commento, perciò le colonne del
  testo preprocessato (usato dalla sonda) tornano.
- MISURATO: `misura_giro11.sh` rifatto con il convertitore di oggi: le prime 48 righe sono identiche a
  `risultato_giro11.txt` (8 file con 0 differenze in 32 corse, 4 fermati, hash uguali). La frase di RISULTATI-n5.md
  "8 accettati con 0 differenze e 4 fermati" è confermata.
- MISURATO: prova a caso con un seme nuovo: `fuzz_n5.py 600 47 2 /tmp/r47/fuzz/s47`: 600 casi, 0 accettati diversi,
  46 accettati uguali, 554 fermati, 0 errori.
- MISURATO: i conteggi delle tre corse salvate in `fuzz/esiti/` (giro 11) rifatti dai file xz: 173/1827, 146/1854 e
  9 diversi/162/1829, come nella tabella di RISULTATI-n5.md.
- MISURATO: un caso del test cambiato da "si ferma" a "accettato con 0" (`r` che vale 4 o tiene se stesso, due
  clock) confrontato con Verilator: 0 differenze in 4 corse.
- Letti (non rifatti): `risultato_test_converti2.txt` (56 su 56), `risultato_test_forme.txt` (704 corse, 0 fermate),
  `risultato_due_pico.txt` (296 registri), `q5/risultato_t8_test_fase1.txt` (148 registri, sha 42c73f10…0c44,
  621.533 cicli): i numeri dei documenti corrispondono a questi file.

NON verificato:
- Non ho rifatto `test_converti2.py`, `test_forme.py`, PicoRV32 (`prova_pico.py`) né 2×PicoRV32 (tempo); ho solo
  controllato che i numeri dei documenti siano quelli dei file dei risultati.
- Non ho provato attributi `(* *)` con `;`, identificatori con escape, `translate_off`, macro che si espandono in una
  dichiarazione con il `;` fuori dalla macro (provati due casi: si fermano giusti).
- Strumenti della skill che qui mancano: codex (non installato, `CODEX_MODE: not_installed`), greptile, `gh pr`
  (nessuna PR), Agent (questa istanza non può lanciare sotto-agenti: gli specialisti e l'audit dei casi limite sono
  fatti a mano, uno per uno, in questa istanza), Aside/WebSearch (non servito), `gstack-review-log` e
  `gstack-learnings-*` (non installati in `~/.claude/skills/gstack`; usati da `/tmp/gstack/bin` solo
  `gstack-gate-diff`, `gstack-review-precision select` e `gate`, `gstack-banned-terms`, `gstack-approval-classes`).

## Step 0-1: piattaforma, base, ramo

- Base: non c'è una PR; la base è quella data dal compito (01063dc8, con 67a7938c per la parte nuova). HEAD del ramo
  `claude/agenti` è 76ba3209 (merge); `git diff 45a03b22 HEAD` sui percorsi del bersaglio è vuoto.
- `BASE_REFRESH`: non applicabile (confronto fra due commit). Modalità: `--all-specialists` → multi-agente;
  `gstack-review-precision select` (su tutto il diff da 01063dc8) stampa `Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting.` Sul bersaglio: circa 2.100 righe (codice: `converti.py` +534/-110 circa, test, prova a caso,
  script; il resto risultati e documenti).
- Modo collaboratore: non applicabile.

## Step 1.5: deriva dello scopo e piano

- `Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches).` Fonti di
  ripiego: messaggi dei commit 67a7938c..45a03b22 e la sezione 8 di RISULTATI-n5.md (correzioni del giro 10).
- Intento dichiarato (commit 45a03b22): lo 0 dopo la fine vera della dichiarazione (commenti e stringhe saltati; con
  una direttiva resta la sonda); posizioni del MLIR riportate ai file veri; 12 controesempi; test 56/56; PicoRV32.
- Scope Check: **DRIFT DETECTED** (solo per un requisito mancante, non per file fuori scopo).
  - Intent: niente `initial` dentro un commento e posizioni giuste per D2/D6.
  - Delivered: `_fine_istruzione`, `posizioni_vere`, `_colonna_vera`, mappa delle copie, 5 casi nuovi nei test,
    grammatica della prova a caso con commenti, `prova_pico.py` più stretto.
  - Plan items: 3 fatti, 1 parziale: "un `;` dentro un commento metteva l'`initial` nel commento: corretto" vale
    solo per i commenti dopo il nome; con un commento prima del nome sulla stessa riga l'`initial` va ancora nel
    commento (rilievo 1).
  - Diff read: full (6 file di codice e 3 documenti letti per intero nelle parti cambiate; risultati e controesempi
    letti a campione e confrontati con le misure).
  - Undeclared behavior changes: nessuna oltre a quelle scritte (PicoRV32: `eoi` e `pcpi_insn` tornano alla sonda,
    dichiarato).

## Step 2: checklist

Letti per intero: `review/checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
`references/specialist-dispatch.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
`sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, i 12 file di
`review/specialists/`, `qa/sections/exploratory.md`, `scope.md`, `system-functional.md`.

PR type: **application** (Python, script, documenti).

## Step 2.5: commenti dei bot

Non applicabile: nessuna PR, greptile non disponibile.

## Step 3: diff e scansioni

- Versione e coda (3.4): nessun file VERSION; saltato.
- Gate scan (`gstack-gate-diff 01063dc8`, su tutto il diff): `GATE_SUMMARY: listed=10 eligible=10 inspected=10
  unread=0 tagged={RH-13:8} ...`. Nel bersaglio solo 2 hunk, tutti e due in `n5-clock/fnxir2/test_converti2.py`,
  senza etichetta (tolgono righe): tre casi passano da "si ferma (senza valore iniziale tolto)" a "accettato con 0"
  e la memoria passa a "non tiene come memoria". Domanda del gate: la relaxation è giustificata da una misura
  visibile? Sì: le forme accettate sono confrontate con Verilator in `risultato_test_forme.txt` (nel diff) e ho
  rifatto un caso (0 differenze, sezione QA). Non è un rilievo. Gli 8 RH-13 sono in `luce-giro5-ia/`, fuori dal
  bersaglio.
- Banned terms: `BANNED_TERMS: none`. Approval classes: non lette (base non risolvibile come `origin/<base>`;
  nessun file `.gstack/approval-classes.json`). Slop scan: non disponibile.
- Learnings: non disponibili. Ricerca sul web: non servita.

## Step 4: passata critica (checklist, due passate)

Passata 1:
- SQL e dati, concorrenza, uscite di LLM: non applicabili (nessun DB, nessun LLM; i processi della prova a caso non
  condividono stato tranne la cartella delle copie, vedi sotto).
- Shell injection: `subprocess.run` sempre con lista di argomenti, nessun `shell=True`. Pulito.
- Enum e valori (forme nuove accettate): la forma nuova accettata è "registro senza valore iniziale a cui si scrive
  0 nella copia". Ho seguito ogni consumatore della posizione: `_inserisci_iniziali` (riga 1071), `_fine_istruzione`,
  la mappa (riga 1351), `posizioni_vere`, `_nome_da_loc`, `converti2._posizione` (D2/D6). Due difetti: rilievi 1 e 2.
- Gate integrity: vedi Step 3, nessun rilievo.

Passata 2: async, nomi di colonne, versioni, prompt, tempo, frontend, CI: non applicabili. Completeness gaps: i test
nuovi provano solo commenti dopo il nome (rilievo 1). Repo conventions: script bash e Python come il resto, va bene.

Controlli prima di "pulito" (sentinelle, effetti collaterali, ordine delle chiamate, guardie allargate):
- `mappa = {}` di default: con mappa vuota `posizioni_vere` restituisce il testo com'è. Va bene.
- `try/except ErroreConversione` intorno a circt-verilog (riga 859): rilancia con il percorso vero, `from None`:
  si perde la causa interna ma il messaggio resta. Va bene.
- Guardia allargata: la voce conta come "azzerata" appena `_inserisci_iniziali` trova un `;`, senza controllare che
  lo 0 sia davvero nel codice: è la causa del rilievo 1.
- Posizioni con intervallo (`"f":7:15 to :19`, misurato nel messaggio di `z_t17`): la colonna finale non si
  riporta al file vero. Nessun consumatore la legge (solo messaggi): non è un rilievo.

## Step 4.5: specialisti (a mano, uno per uno)

`Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
maintainability, simplification, cross-cutting.` Non c'è lo strumento Agent: ogni lista è applicata da questa
istanza, non da sotto-agenti con contesto nuovo.

| Specialista | Esito |
|---|---|
| security | NO FINDINGS (nessun confine di fiducia; sottoprocessi con liste; cartelle temporanee con `mkdtemp`, tolte a fine processo) |
| data-migration | NO FINDINGS (non ci sono migrazioni) |
| api-contract | 1 rilievo = rilievo 2 (un ingresso valido, accettato dalla versione di 01063dc8, ora finisce con un errore di circt-verilog) |
| design | NO FINDINGS (niente interfaccia grafica) |
| performance | NO FINDINGS (una chiamata in più a Verilator per file con zeri; le copie restano fino alla fine del processo: trascurabile) |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| testing | 1 rilievo, unito al rilievo 1: i test e la prova a caso mettono i commenti solo dopo il nome; quando un commento sta prima di un'altra dichiarazione sulla stessa riga la colonna di Verilator è sbagliata e quel registro va alla sonda, non allo 0 |
| maintainability | NO FINDINGS (consigli di stile solo: una riga del docstring di `copie_con_zeri` molto lunga) |
| simplification | NO FINDINGS |
| cross-cutting | conferma i rilievi 1 e 2; nessun altro |

`SPECIALIST REVIEW: 2 findings (2 critical, 0 informational) from 10 specialists` (stessi due rilievi della
passata principale). `PR Quality Score: 6.0/10`. `Simplification: lean already — nothing to cut.`

## Step 4.7: QA esplorativa (superficie funzionale)

Charter: contratto "stessi valori di Verilator copia 0 o fermata con un messaggio"; entrata `prova2.py` (strumento
del repo); isolamento: file in `/tmp/r47`, processi miei; scritture solo in `/tmp/r47` e nel rapporto. Lo strumento
`gstack-qa-evidence` non è installato: le prove sono i comandi qui sotto con il loro risultato. Il limite di 5 minuti e
12 prove della skill è stato superato apposta (il compito chiede le prove dei rilievi).

Comando di ogni prova: `/tmp/r47/bin/prova.sh FILE g11|g10|g9` (carica il `converti.py` scelto come `FNX_CONVERTI` e
lancia `prova2.py FILE --top q --clock clk=2 --tick 200 --semi 3,4` dalla radice del repo).

| File | 45a03b22 | 67a7938c | 01063dc8 |
|---|---|---|---|
| `e1_commento_prima.v` | DIVERSO, 0x4 contro 0x0 al tick 0 | DIVERSO | si ferma (tolto) |
| `e2_dich_commentata.v` | DIVERSO, 0x4 contro 0x0 al tick 0 | DIVERSO | si ferma (tolto) |
| `e3_dich_commentata_ff.sv` | DIVERSO, 0x4 contro 0x0 al tick 0 | DIVERSO | si ferma (tolto) |
| `e5_commento_su_due_righe.v` | DIVERSO, 0x4 contro 0x0 al tick 0 | DIVERSO | si ferma (tolto) |
| `b3_timeunit.sv` | errore di circt-verilog | errore di circt-verilog | 0 differenze |
| `c4_varianti_ff_dati.sv` | errore di circt-verilog | errore di circt-verilog | 0 differenze |
| `d1_tab.v` (tab e lettera accentata) | 0 differenze | – | – |
| `e4_porta_non_ansi.v` | 0 differenze | – | – |
| `g1_gate.v` (caso del test cambiato) | 0 differenze (clk=2, clk2=6@1) | – | – |
| `b1_macro.v`, `b2_macro_corpo.v` | si ferma (tolto), giusto | – | – |
| `c1_varianti.v`, `c2_varianti_ff.sv`, `c3_varianti_dati.v` | si fermano | – | anche 01063dc8 si ferma |
| `a2_genif_nobegin.sv` | errore di circt-verilog (riferimento a `genblk1`, non permesso da circt-verilog senza opzione) | – | – |

Prova a caso, seme nuovo 47, 600 casi, parallelismo 2: 0 accettati diversi, 46 uguali, 554 fermati, 0 errori. La
grammatica non mette commenti prima del nome di un registro con lo stesso nome alla colonna giusta, quindi non vede il
rilievo 1.

## Step 4.8: audit dei casi limite

`CODEX_MODE: not_installed` → "Codex not installed; outside coverage unavailable." L'audit Claude è fatto in questa
istanza (non un sotto-agente: lo strumento Agent manca), come ingegnere di sicurezza difensiva e di caos.

EDGE-CASE AUDIT (inline):
- FIXABLE, CRITICO: colonna di Verilator sbagliata dopo un commento a blocco o una macro sulla stessa riga; il
  controllo del nome si fa ingannare da un'occorrenza dello stesso nome nel commento (rilievo 1).
- FIXABLE, MEDIO: il testo inserito non si ricontrolla: se circt-verilog fallisce sulle copie, la conversione si
  ferma invece di riprovare senza copie (sonda) (rilievo 2).
- Controllati senza difetti: `;` e `*/` dentro stringhe; `//` dentro `/* */` e il contrario; backslash in fondo a una
  stringa (ritorna None, quindi sonda); porte non ANSI con `reg` a parte; due inserimenti nello stesso punto
  (`_colonna_vera` somma le lunghezze); percorso relativo e assoluto della copia (si prova prima il più lungo);
  lettere accentate prima del nome (le colonne in byte si calcolano dal file vero).

```
EDGE-CASE AUDIT SYNTHESIS (always-on):
  High confidence (found by multiple sources): rilievo 1 (checklist + testing + audit), rilievo 2 (checklist + api-contract + audit)
  Unique to the parent checklist/specialists: nessuno
  Unique to Claude edge-case audit: nessuno
  Unique to Codex: non disponibile
  Review sources: parent checklist/specialists ✓  Claude edge-case audit ✓ (stessa istanza)  Codex ✗
```

## Rilievi con le prove

### Rilievo 1, CRITICO: lo 0 finisce in un commento scritto prima del nome; differenza silenziosa

Dove: `lab/rtl-fpga/fase1/fnxir/converti.py:1325` (la posizione viene dall'albero di Verilator letto dai file veri,
`_albero_dei_file`), `:1071` (si controlla solo che alla colonna ci sia il nome), `:1088` e `:1081` (inserimento),
poi la voce va in `messe` e quindi in `senza_iniziale["azzerati"]`, e `registri_diversi_da_zero` non la guarda più.

```python
        if r >= len(righe) or righe[r][col:col + len(c["testo"])] != c["testo"] \
```

Causa (MISURATO con `locs.py`): nella posizione `loc` dell'albero `--json-only`, Verilator conta un commento a blocco
come **una** colonna (anche se va su più righe) e una macro come zero colonne. Su `  reg [3:0] t; /* abc */ reg [3:0]
u;` Verilator dà `u` alla colonna 28, la `u` vera è alla 36. Quasi sempre alla colonna sbagliata non c'è il nome e la
voce va alla sonda (giusto). Ma se lì c'è lo stesso nome, seguito da un carattere che non è una lettera, il controllo
passa: lo 0 (`initial u = 0;` o ` = 0`) si scrive dentro il commento, la voce conta come azzerata, nessuna sonda, e
circt-verilog sostituisce il registro con la costante. Succede, per esempio, con una dichiarazione commentata subito
prima di quella vera: `/*reg [3:0] u;*/ reg [3:0] u;` (la `u` del commento cade esattamente sulla colonna data da
Verilator).

Controesempio `e2_dich_commentata.v`:

```verilog
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  /*reg [3:0] u;*/ reg [3:0] u;
  reg [3:0] p = 4'd0;
  always @(posedge clk) begin if (c) u <= 4'd4; p <= p + x; end
  assign o0 = u; assign o1 = p;
endmodule
```

Comando: `/tmp/r47/bin/prova.sh /tmp/r47/casi/e2_dich_commentata.v g11`. Risultato (45a03b22, uguale con 67a7938c):

```
  seme 3 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 3 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 4 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 4 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
```

Il convertitore ha accettato (nessun `ErroreConversione`): la differenza la vede solo il banco di prova. Con
01063dc8: `registro senza valore iniziale tolto da circt-verilog: q.u (e,2:14,2:15)` (si ferma, giusto: la sonda
lavora sul testo di `circt-verilog -E`, dove ogni commento è uno spazio e le colonne di Verilator tornano).

La copia che va a circt-verilog (da `/tmp/r47/bin/copia.py`, caso `e1`): `/*          u; initial u = 0; */ reg [3:0] u;`.

Altre forme, stessi risultati (DIVERSO 0x4 contro 0x0 al tick 0 con 45a03b22 e 67a7938c, fermato con 01063dc8):
- `e3_dich_commentata_ff.sv`, modo "dichiarazione" (`always_ff`): `/*logic [3:0] u;*/ logic [3:0] u;` diventa
  `/*logic [3:0] u = 0;*/ ...`.
- `e5_commento_su_due_righe.v`, commento su due righe che finisce sulla riga della dichiarazione:
  ```verilog
    /* versione vecchia:
              u; */ reg [3:0] u;
  ```
  (12 spazi prima della `u` nel commento).
- `e1_commento_prima.v`: `  /*          u; */ reg [3:0] u;`.

Documenti che i file e le misure non confermano (stessa causa): `docs/rtl-fpga/contratti/FNX-IR-v2.md:134` dice che
l'`initial` nel commento è "corretto al giro 11"; `docs/rtl-fpga/n5-clock/RISULTATI-n5.md:54` elenca i casi in cui lo
0 non si scrive e si va alla sonda, ma non dice che una dichiarazione dopo un commento a blocco o una macro sulla
stessa riga ha la colonna sbagliata (di solito va alla sonda, a volte allo 0 nel commento).

Correzione proposta: prima di inserire, ricostruire la colonna vera contando ogni commento come fa Verilator (o
scandire la riga dall'inizio, con lo stato dei commenti aperti sulle righe prima, e rifiutare la voce se la colonna
cade in un commento o non torna); in più, dopo la conversione, controllare che ogni voce "azzerata" abbia davvero il
suo `initial` nel MLIR, altrimenti sonda. Test: i quattro file `e*` sopra.

Voto CRITICO: risultato sbagliato in silenzio su un design valido; regola gstack "Verified concrete behavioral defect
= CRITICAL". Il caso è raro (serve lo stesso nome nel commento alla colonna esatta), ma una dichiarazione commentata
subito prima di quella vera è codice che si scrive davvero.

### Rilievo 2, MEDIO: le copie rendono non valido un design valido; fermata sbagliata

Dove: `lab/rtl-fpga/fase1/fnxir/converti.py:855` (le copie vanno a circt-verilog senza ripiego) e `:859` (l'errore di
circt-verilog sulle copie diventa la fermata).

```python
        sorgente = _argomenti_circt_verilog(file_v, definizioni)[:-len(file_v)] + copie
```

Controesempio `b3_timeunit.sv` (porta ANSI `output reg` senza valore iniziale, poi `timeunit`):

```systemverilog
module q(input clk, input c, input [3:0] x, output reg [3:0] o0, output [3:0] o1);
  timeunit 1ns;
  reg [3:0] p = 4'd0;
  always @(posedge clk) begin o0 <= x; p <= p + x; end
  assign o1 = p;
endmodule
```

La copia diventa `module q(..., output [3:0] o1); initial o0 = 0;` e poi `timeunit 1ns;`, che lo standard vuole
prima di ogni altra cosa. 45a03b22 e 67a7938c:

```
ERRORE del convertitore: circt-verilog è fallito (1):
../../../tmp/r47/casi/b3_timeunit.sv:2:12: error: time scale declaration must come before all other items in scope
```

(il messaggio indica la riga 2 del file dell'utente, dove `timeunit` è già al primo posto). 01063dc8: `0 differenze`
in 4 corse su 4.

Controesempio `c4_varianti_ff_dati.sv` (modulo con due insiemi di parametri: con `P=1` scrive `t` con `always_ff`,
con `P=0` con `always`):

```systemverilog
module s #(parameter P = 0) (input clk, input [3:0] x, output [3:0] y);
  logic [3:0] t;
  if (P) begin : gf
    always_ff @(posedge clk) t <= x;
  end else begin : ga
    always @(posedge clk) t <= ~x;
  end
  assign y = t;
endmodule
module q(input clk, input [3:0] x, output [3:0] o0, output [3:0] o1);
  s #(.P(0)) u0(.clk(clk), .x(x), .y(o0));
  s #(.P(1)) u1(.clk(clk), .x(x), .y(o1));
endmodule
```

`stato_senza_iniziale` dà due voci per la stessa variabile (una "dichiarazione", una "initial") e la copia diventa
`logic [3:0] t = 0; initial t = 0;`: l'`initial` è vietato con `always_ff`. 45a03b22 e 67a7938c: `error: variable 't'
driven by always_ff procedure cannot be written to by any other process`. 01063dc8: `0 differenze` in 4 corse su 4.

Non è una differenza silenziosa (il contratto permette di fermarsi), ma è una fermata nuova su design che prima
passavano giusti, con un messaggio che non spiega la causa. Correzione proposta: se circt-verilog fallisce sulle
copie, rifare la conversione senza copie (le voci tornano alla sonda); e non scrivere `initial` per una variabile che
in un'altra variante è scritta da `always_ff`.

## Confidence calibration e verifica prima del rapporto

`gstack-review-precision gate --repo . --read-only --format text` sui due rilievi (JSONL in `/tmp/r47/gate.jsonl`):

```
Pre-Landing Review: 2 issues (2 critical, 0 informational)
[CRITICAL] (confidence: 10/10, blocking: yes) lab/rtl-fpga/fase1/fnxir/converti.py:1071 (also: lab/rtl-fpga/fase1/fnxir/converti.py:1088) — ...
[CRITICAL] (confidence: 9/10, blocking: yes) lab/rtl-fpga/fase1/fnxir/converti.py:855 — ...
```

Nella scala di gstack tutti e due sono CRITICAL (difetto di comportamento verificato); nella scala del progetto il
rilievo 2 è MEDIO perché il convertitore si ferma e non dà valori sbagliati.

## Step 5: Fix-First

Revisione di sola lettura (il compito vieta di toccare il codice): nessuna correzione applicata, nessuna domanda.
Tutti e due i rilievi sono ASK (cambiano il comportamento visibile). Riuso del codice condiviso (5.0): nessuna
proposta. Rilievi saltati in giri precedenti: non letti (il compito vieta i rapporti degli altri revisori).

## Step 5.8: risultato

```
Pre-Landing Review: 2 issues (2 critical, 0 informational)
[CRITICAL] (10/10) lab/rtl-fpga/fase1/fnxir/converti.py:1071 - 0 scritto in un commento prima del nome (colonna di Verilator sbagliata dopo un commento a blocco): registro sostituito da circt-verilog con la costante, 0x4 contro 0x0 al tick 0
[CRITICAL] (9/10) lab/rtl-fpga/fase1/fnxir/converti.py:855 - copie con gli zeri non valide (timeunit dopo l'intestazione ANSI; always_ff in una variante e always in un'altra): circt-verilog fallisce, fermata su design che 01063dc8 accettava giusto
Gate edits: 2 listed, 2 read, 0 findings — 0 kept, 0 restored, 0 open (scansione su tutto il diff da 01063dc8: listed=10, 8 RH-13 fuori dal bersaglio)
```

`gstack-review-log` non è installato: il risultato non è registrato. COMPLETED: sì per checklist, specialisti (a mano)
e audit (in questa istanza); copertura esterna (Codex) mancante.

## Voti del progetto

| # | Rilievo | Voto | 67a7938c | 01063dc8 |
|---|---|---|---|---|
| 1 | 0 scritto in un commento prima del nome: differenza silenziosa (0x4 contro 0x0, tick 0) | CRITICO | c'era (stesso risultato) | no: si fermava |
| 2 | copie non valide (timeunit; always_ff e always in due varianti): fermata sbagliata | MEDIO | c'era (stesso errore) | no: 0 differenze |

Esito: **NON PULITO** (1 critico, 0 alti, 1 medio, 0 bassi).
