# Giro 10, revisione gstack `review` completa (full review, `--all-specialists`) del codice N5

Chi scrive: un'istanza di Claude separata (Opus 5.5), che ha ricevuto solo i file e la domanda; 20/12/2026. Non ha letto i rapporti
precedenti in `docs/rtl-fpga/n5-clock/gstack/` né la memoria del progetto.

Bersaglio: `git diff 01063dc8 67a7938c` limitato a `lab/rtl-fpga/fase1/fnxir/converti.py`, `lab/rtl-fpga/fase1/prova_pico.py`,
`lab/rtl-fpga/n5-clock/` e ai documenti `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`,
`docs/rtl-fpga/contratti/FNX-IR-v2.md`. Domanda: il codice cambiato ha errori (differenze silenziose contro Verilator copia 0,
fermate sbagliate, frasi dei documenti non confermate)?

## Cosa ha verificato / cosa NON ha verificato

Verificato:
- MISURATO: 2 differenze silenziose nuove (il convertitore di 01063dc8 le fermava), con file di prova, comando e valori
  (rilievi 1 e 2). Ripetute con lo strumento di evidenze di gstack (`gstack-qa-evidence`, prove 001 e 002 in `/tmp/r45/qa`).
- MISURATO: 2 fermate sbagliate nuove (il convertitore di 01063dc8 accettava con 0 differenze): parte del rilievo 2.
- MISURATO: i messaggi di errore indicano la copia temporanea al posto del file dell'utente (rilievo 3).
- MISURATO: le misure dei documenti che ho rifatto sono uguali: `misura_giro10.sh` (9 controesempi: 2 accettati con 0 differenze,
  5 memorie e 2 interface fermate), `misura_giro8.sh` (`rc.v`, `rci.v`, `cz.v` con 0 differenze), `test_converti2.py` (51 su 51 come
  atteso), sha256 del `.fnx` di PicoRV32 `975ec181…940a` con 150 registri, `prova_pico.py` (621.533 cicli uguali, firmware "ok",
  nomi mai stretti = i 5 dichiarati), `risultato_giro10.sh` sugli esiti salvati (file rigenerato identico: 0/158/1842, 90/98/1812,
  0/157/1843).
- MISURATO: prova a caso con semi nuovi: `fuzz_n5.py 400 4517 2` (31 accettati uguali, 369 fermati, 0 diversi) e
  `fuzz_n5.py 200 4519 2` (13 accettati uguali, 187 fermati, 0 diversi). La grammatica del generatore non scrive commenti né più
  dichiarazioni sulla stessa riga: non può vedere i rilievi 1 e 2.
- MISURATO: forme che ho provato e che sono giuste o si fermano bene: porta non ANSI con `reg` a parte (`t3.v`, `t4.v`, 0
  differenze), sotto-modulo con due parametri (`g2.v`, 0 differenze), enum con reset al valore 2 (`g3.sv`, 0 differenze), registro
  in un blocco generate (`g4.v`: registro tenuto con `preset = 0`), task che scrive una variabile del modulo (`t2.v`, fermato),
  variabili di package e di `$unit` (`t17.sv`, `t18.sv`, fermate), memorie inizializzate in `initial` (`t20.v`, `t21.v`,
  fermate), porta array e array a due dimensioni (`m3.sv`, `m4.sv`, fermate), memoria con un elemento costante (`m2.sv`, 0
  differenze), registro packed o porta di `always_ff` con commento (`t15.sv`, `t16.sv`, fermati: la sonda lavora sul testo dopo il
  preprocessore, senza commenti).
- La modifica di `prova_pico.py` (3 nomi in più fra i "mai confrontati in modo stretto"): giustificata dal sorgente
  (`current_pc = 'bx;` riga 1974, `trace_data <= 'bx;` riga 1455, `pcpi_insn <= WITH_PCPI ? ... : 'bx` riga 1038 di
  `picorv32.v`) e dalla corsa di `prova_pico.py` rifatta.

NON verificato:
- Le corse a caso da 2000 casi dei documenti non le ho rifatte (ho rigenerato il file dei risultati dagli esiti salvati e fatto
  600 casi con semi nuovi).
- `risultato_test_forme.txt` (576 × 400 tick), `risultato_due_pico.txt`, `risultato_misura_t7.txt` e la tabella dei costi FNX-W
  non li ho rifatti.
- Registri in un `generate for`: il banco dà "copertura dei nomi sotto il 100%" anche col convertitore di prima (`g1i.v`), quindi
  non ho potuto confrontare i valori; non è un rilievo su questo codice.
- La frase "dentro una memoria che circt-verilog tiene non si controlla che un elemento non sia sostituito con una costante": non
  ho trovato un controesempio e non l'ho cercato a fondo.

## Step 0 — piattaforma e base

Nessuna PR (non si apre: lo vieta il compito). Base data dal compito: `01063dc8`; testa `67a7938c` (= HEAD del ramo
`claude/agenti`). `gh pr view`, `glab`: non usati (niente PR).

## Preambolo e strumenti di gstack

gstack non è installato in `~/.claude/skills/gstack/` (solo il clone in `/tmp/gstack`, commit c2a5f2a). `gstack-skill-start` e
`gstack-review-log` non ci sono come installazione: modo degradato, nessun registro di revisione salvato. Ho usato dal clone, con
`bun`: `gstack-diff-scope`, `gstack-gate-diff`, `gstack-review-precision select` e `gate`, `gstack-banned-terms`,
`gstack-approval-classes`, `gstack-contributor-mode`, `gstack-qa-evidence`. Mancano: codex (`CODEX_MODE: not_installed`),
greptile, `gh pr`, Aside. Lo strumento Agent non c'è in questa istanza: specialisti e audit dei casi limite fatti da me in linea,
uno per uno (sotto).

## Step 1 — ramo e diff

Diff non vuoto (36 file nel bersaglio, +1223/−203). `BASE_REFRESH`: non serve (intervallo di commit fisso).
`CONTRIBUTOR_MODE: off` (nessuna PR). `gstack-review-precision select --all-specialists`:
`REVIEW_MODE: multi-agent`, `edgeCaseAuditMode: subagent`, "Dispatching 10 specialists: security, data-migration, api-contract,
design, performance, state-machines, testing, maintainability, simplification, cross-cutting." (calcolato su tutto
`01063dc8..HEAD`, 5826 righe; nel bersaglio le righe sono 1426). Il compito chiede anche gli altri file di `specialists/`
(reliability, targeted, testing-reliability): applicati anche quelli.

## Step 1.5 — deriva dello scopo e piano

`Plan completion audit: not run (no plan is bound to this branch and no docs/designs/ file matches).` Fonti di riserva: messaggio
del commit 67a7938c e la decisione scritta in `PROGETTO-n5.md` ("Cambio metodo e giro 10"): 0 nei registri semplici senza valore
iniziale in copie dei file, stop delle memorie che circt-verilog non tiene e dei registri di interface. Nessun `TODOS.md`.

```
PLAN COMPLETION AUDIT (fonte: commit 67a7938c + PROGETTO-n5.md)
  [DONE]     0 nei registri semplici senza valore iniziale, in copie con le stesse righe — converti.py copie_con_zeri/_inserisci_iniziali
             (ma vedi rilievo 1: in alcuni testi lo 0 non arriva)
  [DONE]     stop delle memorie non tenute — memorie_tolte, _elementi_per_nome
  [DONE]     stop dei registri di interface — stato_senza_iniziale["interfacce"]
  [DONE]     test N5 51/51, PicoRV32, controesempi, prova a caso — rifatti in parte, uguali (sopra)
  [PARTIAL]  "stesse righe e stesso nome": le righe restano, le colonne no (rilievo 2)
COMPLETION: 4/5 DONE, 1 PARTIAL
```

Deriva: nessuna (i file toccati sono quelli del lavoro). Requisito mancante: nessun test per commenti, `ifdef` o più nomi sulla
stessa riga nelle copie.

## Step 2 — checklist

Lette: `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`, `gate-integrity.md`. `PR type: mixed`
(Python = application, `*.sh` = scripts/tooling, Markdown in `docs/`).

## Step 2.5 — commenti dei bot

Greptile e `gh pr` mancano: nessun commento letto.

## Step 3 — diff, scansioni, contesto

- Diff letto per intero (`converti.py`, `prova_pico.py`, test, fuzz, script, documenti) con i chiamanti: `mlir_da_verilog`,
  `prova2.prepara`, `converti2._sorgente_negedge`, `forme_negedge.forme_negedge`, `_nome_da_loc`.
- 3.4 coda delle versioni: non applicabile (niente VERSION).
- 3.5 Gate scan (`gstack-gate-diff 01063dc8`):
  `GATE_SUMMARY: listed=4 eligible=4 inspected=4 unread=0 tagged={RH-13:2} unmatched=102 ...`. I due RH-13 sono in
  `lab/rtl-fpga/luce-giro5-ia/tile/genera_tile.py`, fuori dal bersaglio. Nel bersaglio: 2 blocchi letti di
  `test_converti2.py` (attese cambiate da "fermato" ad "accettato"): giustificati dalla decisione scritta e da una misura che ho
  rifatto (`misura_giro10.sh`, `test_converti2.py` 51/51). Nessun rilievo di gate.
- Termini vietati: `BANNED_TERMS: none`. Classi di approvazione: `APPROVAL_SOURCE_UNAVAILABLE` (base non su origin). Slop scan:
  non disponibile.
- 3.6 Learnings: non disponibili (gstack non installato). Ricerca sul web: non serviva.

## Step 4 — passata critica (checklist)

Passata 1:
- SQL & Data Safety, Race Conditions, LLM Output Trust Boundary: `Not applicable (PR type: mixed): niente SQL, concorrenza, LLM`.
- Shell Injection: `subprocess` con liste, niente `shell=True`: pulito.
- Enum & Value Completeness: la nuova regola allarga ciò che si accetta (registri senza valore iniziale). Seguito ogni consumatore
  delle posizioni del sorgente: `_nome_da_loc` legge la copia (giusto), `forme_negedge` legge i file originali (sbagliato:
  rilievo 2).
- Gate Integrity: vedi 3.5, nessun rilievo.
- Approval Classes: non controllabile (sopra).

Passata 2: Async/Sync, Column/Field, LLM Prompt, Time Window, Timing-Dependent Tests, Keyboard loops, View/Frontend, Distribution:
non applicabili. Type Coercion at Boundaries: colonne di Verilator (byte) contro indici Python (caratteri): una lettera accentata
prima del nome fa solo "dichiarazione non trovata" (va al controllo vecchio), non è un errore. Completeness Gaps: rilievi 1 e 2
(manca la gestione dei commenti e delle colonne spostate, poche righe). Repo Conventions: pulito.

Controlli prima di "pulito" (sentinelle, effetti collaterali, ordine delle chiamate, guardie allargate): la guardia allargata è
proprio "voce messa" anche quando l'`initial` è finito in un commento (rilievo 1).

Sideways sweep: stessa radice del rilievo 1 nella sonda di `registri_diversi_da_zero`? No: la sonda lavora sul testo di
`circt-verilog -E`, senza commenti (`t15.sv`, `t16.sv` fermati giusti). Stessa radice del rilievo 2 in altri consumatori di
posizioni: cercati `_posizione(`, `_nome_da_loc(`, `istanze.marchio_*`: solo `forme_negedge` usa le posizioni dei file originali.

## Step 4.5 — Review Army (specialisti, fatti in linea perché lo strumento Agent manca)

Dispatching 13 specialists: testing, maintainability, security, performance, data-migration, api-contract, design, simplification,
state-machines, cross-cutting, reliability, targeted, testing-reliability. Ognuno applicato da me, uno per uno, sul diff:
- testing: manca un test per `_inserisci_iniziali` con commento o `ifdef` dopo il nome, e per due registri in discesa sulla stessa
  riga (uniti ai rilievi 1 e 2, con test proposto).
- testing-reliability: come testing.
- maintainability: messaggi con il percorso della copia (rilievo 3). Osservazione non contata: `_CARTELLE_ZERI` non viene tolta
  nei processi figli di `multiprocessing` (escono senza `atexit`): restano cartelle `/tmp/fnx_zeri_*` di pochi KB.
- security: NO FINDINGS (cartelle con `mkdtemp`, niente shell).
- performance: NO FINDINGS (una corsa di Verilator e una di circt-opt in più; PicoRV32 si converte in 2,8 s, MISURATO).
- data-migration: NO FINDINGS (nessuna migrazione).
- api-contract: il contratto della CLI è il messaggio di errore: rilievo 3. Nient'altro.
- design: NO FINDINGS (`SCOPE_FRONTEND=false`, nessun file di interfaccia).
- simplification (consiglio): NO FINDINGS da contare.
- state-machines: NO FINDINGS (nessuna macchina a stati; `gstack-state-matrix` non eseguito).
- reliability: rilievi 1 e 2 (risultato sbagliato in silenzio).
- targeted (gate): rilievo 1 (la voce risulta messa anche se non lo è: controllo che fallisce aperto) e rilievo 2 (il controllo
  D6 legge la forma di un'altra variabile).
- cross-cutting: rilievo 2 (confine fra copie e file originali).

## Step 4.7 — QA esplorativa (funzionale)

Superficie: funzionale (CLI `prova2.py` contro Verilator). Isolamento: file solo in `/tmp/r45`. Prove con
`gstack-qa-evidence`: 001 (`t5.v`) e 002 (`t14.v`, con `--after 001`), complete, uscita 0, differenze come sotto. Le altre prove
sono comandi ripetibili (`/tmp/r45/p.sh FILE nuovo|vecchio`, che chiama `prova2.py --top q --clock clk=2 --tick 200 --semi 1,2`;
con `vecchio` usa `converti.py` di 01063dc8 preso con `git archive`).

## Step 4.8 — audit dei casi limite

`EDGE-CASE AUDIT (inline):` fatto da me (non c'è lo strumento Agent per un sotto-agente). Risultati: rilievi 1, 2, 3.
Voce esterna (codex): `CODEX_MODE: not_installed`, copertura esterna mancante. Nota: questa istanza è essa stessa il revisore
separato chiesto dalle regole del progetto.

## Rilievi

### Rilievo 1 — CRITICO: lo 0 finisce in un commento (o in un ramo `ifdef` spento) e il registro è accettato sbagliato

Dove: `lab/rtl-fpga/fase1/fnxir/converti.py:1077-1084` (`_inserisci_iniziali`, modo "initial"):

```python
        rr, cc = r, col + len(c["testo"])
        while rr < len(righe) and ";" not in righe[rr][cc:]:
            rr, cc = rr + 1, 0
        ...
        punti.append((rr, righe[rr].index(";", cc) + 1, f" initial {c['testo']} = {espr};"))
        fatte.append(c)
```

Il primo `;` dopo il nome si cerca nel testo grezzo del file (le copie si fanno dai file veri, con i commenti), anche dentro un
commento. La voce va fra le "fatte", quindi in `azzerati`, e non torna fra i candidati: nessun controllo la riprende. Prima di
67a7938c la sonda lavorava sul testo dopo il preprocessore (senza commenti) e lo stesso registro si fermava.

Prova (`/tmp/r45/t/t5.v`, porta ANSI con un commento normale):

```verilog
module q(
  input clk,
  input c,
  output reg [3:0] o0, // uscita registrata; vale 4 dopo c
  output reg [3:0] o1
);
  always @(posedge clk) o1 <= o1 + 4'd1;
  always @(posedge clk) if (c) o0 <= 4'd4;
endmodule
```

Comando: `python3 -I lab/rtl-fpga/n5-clock/fnxir2/prova2.py /tmp/r45/t/t5.v --top q --clock clk=2 --tick 200 --semi 1,2`

```
67a7938c:  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
           (uguale nei modi v0 e con il seme 2)
01063dc8:  ERRORE del convertitore: ... registro senza valore iniziale tolto da circt-verilog: q.o0 (e,4:20,4:22) ...
```

Copia scritta da `_inserisci_iniziali` (chiamata a mano sullo stesso testo):
`output reg [3:0] o0, // uscita registrata; initial o0 = 0; vale 4 dopo c` → `fatte 1 mancate 0`.

Stessa radice, altre forme provate (tutte accettate sbagliate da 67a7938c, fermate da 01063dc8):
- `t1.v`: `reg [3:0] t, // stato; vedi sotto` / `p;` → uscita o0 interprete 0x4, verilator 0x0 al tick 0, 4 corse su 4.
- `t6.v`: `reg [3:0] t /* stato; 4 bit */;` → uscita o0 0x4 contro 0x0 al tick 0, 4 corse su 4.
- `t7.v`: `reg [3:0] t,` poi `` `ifdef LARGO p; `else p2; `endif `` (LARGO non definito), t con reset asincrono a 3 che tiene se
  stesso → seme 1: uscita o0 interprete 0x3, verilator 0x0 al tick 0 (seme 2: 0 differenze).

Correzione proposta: dopo aver scritto le copie, rileggere l'albero di Verilator delle copie e controllare che ogni variabile
azzerata abbia davvero il suo `initial`/valore iniziale; le altre tornano fra i candidati. Oppure cercare il `;` saltando commenti
e direttive. Test proposto (in `test_converti2.py`): il caso `t5.v` deve fermarsi o dare 0 differenze.

Fingerprint: `lab/rtl-fpga/fase1/fnxir/converti.py:1078:reliability`. Confidenza 10/10. `gstack-review-precision gate`: tenuto,
"blocking: yes".

### Rilievo 2 — ALTO: le copie spostano le colonne e il controllo D6 legge la forma di un'altra variabile

Dove: `converti.py:851` (le copie) e `lab/rtl-fpga/n5-clock/fnxir2/converti2.py:233`
(`blocchi = self.forme_negedge.get(_posizione(op.loc))`). `forme_negedge.py` legge i file originali, mentre le posizioni del MLIR
vengono dalle copie. Un nome dichiarato sulla stessa riga dopo un registro azzerato ha nella copia un'altra colonna; se a quella
colonna nell'originale c'è un'altra variabile, il controllo D2/D6 legge la sua forma.

Prova della differenza silenziosa (`/tmp/r45/t/t14.v`; la colonna di b nella copia è quella di c nell'originale):

```verilog
module q(input clk, input rst_n, input [3:0] x, output [3:0] o0, output [3:0] o1, output [3:0] o2);
  reg [3:0] a; reg [3:0] b;   reg [3:0] c = 4'd0;
  wire rst = ~rst_n;
  always @(posedge clk) a <= x;
  always @(posedge clk or posedge rst) if (rst) b <= 4'd5; else b <= a + x;
  always @(posedge clk or negedge rst_n) if (!rst_n) c <= 4'd0; else c <= c;
  assign o0 = a; assign o1 = b; assign o2 = c;
endmodule
```

Comando: `prova2.py /tmp/r45/t/t14.v --top q --clock clk=2 --reset rst_n --tick 200 --semi 1,2`

```
67a7938c:  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o1 diversa: interprete 0x0, verilator 0x5
           (uguale nei modi v0 e con il seme 2)
01063dc8:  ERRORE del convertitore: registro b: reset attivo basso non scritto come `negedge porta` nel sorgente: non supportato (D6 ...)
```

Controprova: lo stesso con `reg [3:0] a;` su una riga a parte (`t14b.v`, colonne non spostate) → 67a7938c ferma b con lo stesso
messaggio D6. Contro il Verilator senza `--public-flat-rw` (`prova2.corsa_senza_pfrw`) è 0 differenze: è proprio il caso che D6
dice di fermare perché le due risposte di Verilator non sono uguali.

Fermate sbagliate della stessa radice (accettate con 0 differenze da 01063dc8, 4 corse su 4):
- `t8.v`: `reg [3:0] a; reg [3:0] b;` con `always @(negedge clk)` → "clock in discesa non scritto come `negedge porta`" (D2).
- `t9.sv`: `logic [3:0] r1, r2;` con due `always_ff @(negedge clk)` → stesso messaggio. Con le dichiarazioni su righe diverse
  (`t10.v`) passa con 0 differenze.

Frase dei documenti non confermata: `FNX-IR-v2.md` ("per un registro in discesa o con reset attivo basso la conversione si ferma
(D2/D6) anche se sarebbe giusta") e `RISULTATI-n5.md` ("fermata di troppo; STIMATO leggendo il codice"): la fermata di troppo c'è
(`t8`, `t9`), ma lo stesso spostamento può anche far accettare in silenzio una forma vietata (`t14`). Voto ALTO e non CRITICO perché
serve che le colonne coincidano.

Correzione proposta: dare a `forme_negedge` gli stessi file letti da circt-verilog (le copie), oppure riportare le posizioni della
copia a quelle dell'originale con gli spostamenti noti. Test proposto: `t9.sv` deve passare, `t14.v` fermarsi.

Fingerprint: `lab/rtl-fpga/fase1/fnxir/converti.py:851:cross-cutting`. Confidenza 10/10. `gstack-review-precision gate`: tenuto.

### Rilievo 3 — BASSO: i messaggi di errore indicano la copia temporanea

Quando si fanno le copie, i messaggi che riportano posizioni del MLIR indicano il file copiato in `/tmp/fnx_zeri_*`, che sparisce a
fine processo. Prova (`t17.sv`, variabile di package scritta da un blocco con fronte, più un registro azzerato):

```
67a7938c:  operazione sconosciuta llhd.prb alla riga MLIR 34 ("../../../tmp/fnx_zeri_42xyzkpn/0_ru3x2_h2/t17.sv":7:15 to :19) (J2)
01063dc8:  operazione sconosciuta llhd.prb alla riga MLIR 34 ("../../../tmp/r45/t/t17.sv":7:15 to :19) (J2)
```

Riga e colonna restano giuste (stesso nome di file), quindi l'utente trova il punto; è solo meno chiaro. Correzione: rimettere il
percorso vero nei messaggi.

## Confidence Calibration e riepilogo pre-landing

```
Pre-Landing Review: 3 issues (2 critical, 1 informational)
[CRITICAL] (confidence: 10/10) lab/rtl-fpga/fase1/fnxir/converti.py:1078 — initial NOME = 0 messo nel commento o nel ramo `ifdef spento: registro accettato sbagliato (t5.v: o0 0x4 contro 0x0)
[CRITICAL] (confidence: 10/10) lab/rtl-fpga/fase1/fnxir/converti.py:851 — colonne spostate nelle copie: D6 aggirato (t14.v: o1 0x0 contro 0x5) e fermate sbagliate D2 (t8.v, t9.sv)
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/fase1/fnxir/converti.py:851 — messaggi con il percorso della copia temporanea (t17.sv)
Gate edits: 2 listed, 2 read, 0 findings (nel bersaglio; i 2 RH-13 sono fuori bersaglio, in luce-giro5-ia/tile/genera_tile.py)
```

(Nella scala del progetto: CRITICAL della skill = rilievi 1 e 2, che qui valgono CRITICO e ALTO; INFORMATIONAL = rilievo 3, BASSO.)

## Step 5 — Fix-First

Revisione di sola lettura: nessuna correzione applicata, nessun commit, nessuna PR. Rilievi 1 e 2: ASK (correzione a chi scrive il
codice). Rilievo 3: correzione meccanica, lasciata a chi scrive il codice.

## Step 5.8 — registro

`gstack-review-log` non è installato: nessun registro salvato. Valori: `status: issues_found`, `critical: 2`, `informational: 1`,
`completed: false` per la copertura mancante (codex assente, specialisti e audit dei casi limite fatti in linea, non da
sotto-agenti), `converged: true` (nessuna modifica).

## Esito

**NON PULITO**: 1 CRITICO, 1 ALTO, 0 MEDI, 1 BASSO (tutti provati).

1. CRITICO — `initial NOME = 0` scritto dentro un commento o un ramo `ifdef` spento: registro accettato con valore diverso da
   Verilator (`t5.v`: o0 0x4 contro 0x0 al tick 0). Nuovo in 67a7938c: 01063dc8 lo fermava.
2. ALTO — le copie spostano le colonne: il controllo D6 legge la forma di un'altra variabile (`t14.v`: o1 0x0 contro 0x5 al tick
   0) e ci sono fermate sbagliate D2 (`t8.v`, `t9.sv`). Nuovo in 67a7938c. La frase dei documenti "si ferma" non basta: può anche
   accettare sbagliato.
3. BASSO — messaggi di errore con il percorso della copia temporanea.
