# plan-eng-review, giro 4, del "Piano B UVM anticipato" in PIANO-v4 (commit f40c67a, 19/12/2026)

Bersaglio (fisso, nominato da chi ha chiesto la revisione): il commit `f40c67a`, che corregge i rilievi del giro 3
(`05-plan-eng-review-giro3.md`, `06-plan-ceo-review-giro3.md`, `07-review-giro3.md`, `revisore-esterno.md` giro 3) in
`docs/rtl-fpga/PIANO-v4.md` (fase 5, fase 5b, §1, §3, §4, §7, §9) e negli script `lab/rtl-fpga/mercato/uvm/`. Diff:
`git diff 8aa7aca f40c67a -- docs/rtl-fpga/PIANO-v4.md docs/rtl-fpga/piano-b-uvm lab/rtl-fpga/piano-b-uvm
lab/rtl-fpga/mercato/uvm`. Dopo `f40c67a` il ramo ha `208fc15`, `2812658`... `049db18` (lavoro sulla licenza Vivado e
merge): `git diff f40c67a HEAD` sui percorsi del bersaglio è vuoto (0 righe). Domanda: le correzioni sono giuste e
complete, il resto del piano non le contraddice.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (esperimento, 0 €, copia del banco in `/tmp/gp4/W` con `cp -a /home/claude/uvmprova` e le cartelle
  `obj_*` tolte; script presi da `git archive f40c67a` in `/tmp/gp4/repo`).** Prova A, l'uso scritto nel piano con un
  Verilator **vero** in un'altra cartella e due percorsi **relativi**: da `/tmp/gp4`,
  `LOG=logA FNX_VERILATOR_DIR=vb bash .../esegui.sh /tmp/gp4/W`, dove `vb/verilator` è uno script che scrive una riga
  in `chiamate.txt` e poi fa `exec` del Verilator 5.054 vero. Risultato: 6 chiamate passano da `vb` (1 `--version` e le
  5 compilazioni, anche quella dell'esempio dopo `cd ex`), `logA/` creato in `/tmp/gp4/logA` (percorso reso assoluto
  prima del `cd`), `versione.txt` = `Verilator 5.054 2026-11-01 rev v5.054`, esiti `obj_core` 29 errori, `obj_12a` 26,
  `obj_12b` 3 ("Exiting due to N error(s)"), `obj_ex_run.txt` `UVM_ERROR : 0`, `UVM_FATAL : 0`, `uscita 0`, uscita dello
  script 0. Sono gli stessi numeri dei riassunti salvati in `mercato/uvm/log/`. La frase del piano (r. 478, "provato
  ... stessi esiti 29/26/3 e `UVM_ERROR 0`") è **giusta**. Durata: l'esempio di Antmicro ricompila da zero (155 s,
  per il nuovo `rm -rf obj_ex`); memoria usata al massimo 8.409 MB su 16.087 (52%, sotto l'80%).
- **Verificato (esperimento, catture QA in `/tmp/gp4/qa/.qa-evidence/001-004`, banco vuoto `/tmp/gp4/Wv`):**
  001 cartella che non esiste → uscita 2 e "cartella FNX_VERILATOR_DIR non trovata" (giusto, come dice
  `revisore-esterno.md`); 002 cartella che esiste ma senza `verilator` dentro (il prefisso
  `/home/claude/strumenti/inst` invece di `inst/bin`) → uscita 0, nessun avviso, `versione.txt` = 5.054: il PATH ripiega
  sul Verilator di `ambiente.sh` in silenzio (rilievo E15); 003 cartella con un `verilator` che non parte →
  `versione.txt` di 0 byte, il messaggio solo a schermo e nei `.log`, uscita 0 (E15); 004 cartella di lavoro `W`
  sbagliata → `cd` fallisce, lo script continua nella cartella da cui è lanciato e il nuovo `rm -rf obj_ex` cancella la
  `obj_ex` di quella cartella (con un file dentro), uscita 0 (B8).
- **Verificato (esperimento, codice del banco della fase 1):** una "sonda" fatta come `out` in più ferma il banco di
  confronto. `lab/rtl-fpga/fase1/banco/verilator.py` r. 51-60 (`controlla_porte`, regola H5) vuole che le porte del
  modello di Verilator siano **esattamente** clock, `in` e `out` del FNX-IR. Prova in `/tmp/gp4/sonda/` con un modulo di
  3 righe (filo interno `w`), Verilator 5.054 `--cc`, `controlla_porte` di `f40c67a`: con le sole porte "passa"; con la
  sonda `("w",1)` fra le uscite `ErroreVerilator porte diverse fra Verilator e FNX-IR (H5): solo in Verilator [], solo
  in FNX-IR [('OUT', 'w', 1)]`. Rilievo E14.
- **Verificato (programma, due modi):** `python3 -I margine.py` e `awk -F';' -f margine.awk margine.dati` danno uscite
  identiche ai file salvati (`cmp` senza differenze); il commit non tocca `lab/rtl-fpga/piano-b-uvm/`. 5b 23-42 h,
  2,88-5,25 g, 11,67-21,32 g; rimedio 15,00 e 18,33 h tolte (con U4 3-5 h: 9-18,3 h, come scrive il totale della 5b).
- **Verificato (comando):** ultimo tag di Verilator oggi `v5.054` (`git ls-remote --tags`); `bin/verilator` r. 219-220
  del 5.054 installato legge `$ENV{VERILATOR_BIN}` (il motivo del cambio di nome è giusto); `tb.sv` r. 84-87 e
  `uart_core.sv` r. 78 (`assign rx_enable = ...`) e r. 242 (`.q_o(rx_sync)`) come scritto nel piano.
- **NON verificato:** che `circt-verilog` tenga i nomi dei fili (la conversione della UART non finisce, giro 2); un
  Verilator più nuovo di 5.054 (non esiste); i file sorgente letti dalla prova A sono quelli di `/home/claude/uvmprova`
  (i percorsi assoluti in `uart_abs.f`), solo letti. Le ore restano STIMATE da chi ha scritto il piano.

## Skill e modo

- gstack `plan-eng-review` 1.0.0 (`~/.claude/skills/gstack`, non modificata), letta per intero: `SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` r. 1-1788. `gstack-skill-start` con
  `GSTACK_SESSION_KIND=spawned` e `GSTACK_HOME=/tmp/gp4/gstate`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`,
  `SESSION_KIND: spawned`, `QUESTION_TUNING: false`, `SESSION_ID: 514-1797677392-fa56726c`. Blocco "spawned-session"
  seguito: nessuna AskUserQuestion; a ogni domanda la raccomandazione, segnata "deciso da Claude, da rivedere"; nessun
  consenso dato, nessuna configurazione cambiata, nessun controllo degli aggiornamenti, telemetria spenta.
- Scope gate: eccezione 2 (bersaglio nominato: commit e file). Tipo: piano (B).
- Brain context: `product` e `recent-decisions` "brain unreachable; no cache". Design doc: "No design doc found"; CEO
  plan: nessuno. Offerta di `/office-hours` saltata (sessione spawned). Aside: `NEEDS_ASIDE: Linux`; WebSearch usato
  (query senza nomi del progetto).
- Learnings: `CROSS_PROJECT: unset`; la domanda cambierebbe la configurazione di gstack: non fatta (il compito vieta
  altre scritture; deciso da Claude, da rivedere). `gstack-learnings-search`: nessun learning.
- Storia: `git log -- PIANO-v4.md lab/rtl-fpga/piano-b-uvm lab/rtl-fpga/mercato/uvm` → `f40c67a`, `8aa7aca`, `1b6e92e`,
  `2dbad82`...; `--grep=revert`: niente. `gstack-decision-search --scope branch`: vuoto. `gstack-review-read`:
  `NO_REVIEWS`. `TODOS.md`: assente. Problema che torna: lo script di U5c parte 1 è al quarto giro (giro 1 M1, giro 2
  E9, giro 3 E12, ora E15): ogni giro chiude il guasto provato e lascia una parte del rimedio approvato.
- File scritti nel repo: solo questo rapporto. Test Plan, compiti JSONL, registro delle revisioni e learnings **non
  salvati** (il compito vieta altri file): strada "Report-back outcome"; il comando del registro è in fondo.

## Scope Challenge

**A. Cosa c'è già.** Le correzioni riusano gli script del banco, `ambiente.sh`, la forma `out` del FNX-IR e la ricerca
dei nomi di G1-G2. **Minimo:** testo del piano e poche righe di script. **Complessità:** file cambiati dal commit fuori
dai rapporti di revisione: `PIANO-v4.md`, `RISULTATI-UVM.md`, `esegui.sh`, `prova1.sh` = 4 file; classi nuove 0. Sotto
le soglie (8 file, 2 classi): la parte B salta. **Ricerca** (schema nuovo: sonde dei segnali interni): WebSearch
"FPGA emulation internal signal probes exposed as outputs testbench hierarchical references DUT"; risultati generici
(pagine "FPGA debugging" di MathWorks, letto solo il titolo) **[Layer 1]**: negli strumenti di debug i punti di prova
interni sono marcati a parte dalle porte (nuclei di debug), non sono porte normali; la sonda del piano come `out`
normale si scontra con il nostro banco (E14) **[Layer 3]**. **TODOS:** assente.

**Righe di realtà** (`gstack-plan-reality rows --phase eng`, livello 1):

| Premessa | Ricevuta | Esito |
|---|---|---|
| `FNX_VERILATOR_DIR` fa usare un altro Verilator a tutte e 5 le compilazioni | prova A: 6 chiamate da `vb` | vero |
| cartella relativa resa assoluta una volta | prova A (`vb`, `logA` relativi) | vero |
| "stessi esiti 29/26/3 e `UVM_ERROR 0`" | prova A, `logA/*.txt` | vero |
| uscita 2 se la cartella non c'è | cattura 001 | vero |
| la versione usata finisce in `versione.txt` | cattura 002 (5.054 con una cartella sbagliata), 003 (0 byte) | vero solo se la cartella contiene un Verilator che parte (E15) |
| rimedio R16 del giro 3 (cartella "controllata", `2>&1`) applicato | `esegui.sh:9-12`, `:18` | in parte (E15) |
| `rm -rf obj_ex` impedisce di far girare un eseguibile vecchio | `esegui.sh:19`; cattura 004 | vero, ma cancella anche fuori da `W` se `cd` fallisce (B8) |
| sonda = `out` in più, "nessun cambio al contratto" | `banco/verilator.py:57-60`; prova in `/tmp/gp4/sonda` | falso nella pratica (E14) |
| `rx_enable`, `rx_sync` sono fili; `rx_sync_q1/q2` registri | `uart_core.sv:78`, `:242`, `:247-256` | vero |
| §3: G5 dipende da G1-G2 e G4, "i segnali interni si leggono con la ricerca dei nomi" | `PIANO-v4.md:78` contro `:554-558` | contraddetto dalla correzione (B7) |
| 5b 23-42 h, rimedio 9-18,3 h | `margine.py` = `margine.awk` = file salvati | vero |
| §9 voce 10 con la sonda | `PIANO-v4.md:688-691` | vero |

- `REALITY: premise-table finding 12 premesse; 1 falsa (E14), 2 vere solo in parte (E15), 1 contraddetta (B7); unverified=2 (nomi dei fili tenuti da circt-verilog; Verilator più nuovo) docs/rtl-fpga/PIANO-v4.md:557`
- `REALITY: already-done pass dopo f40c67a solo commit e merge sulla licenza Vivado; git diff f40c67a HEAD sui file del bersaglio vuoto; nessun git fetch (vietato dal compito) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: surface-check finding la sonda come out è respinta dal controllo H5 del banco (controlla_porte); FNX_VERILATOR_DIR non è letta da Verilator (bin/verilator r. 219 legge solo VERILATOR_BIN) lab/rtl-fpga/fase1/banco/verilator.py:57`
- `REALITY: binding-decisions pass decisione di Mirco del 19/12 (anticipare) e ordine UVM poi cocotb rispettati; G5, U5c parte 2, P2 restano nella 5b docs/rtl-fpga/PIANO-v4.md:516`
- `REALITY: numbers pass margine.py e margine.awk uguali ai file salvati; 29/26/3 e UVM_ERROR 0 rifatti (prova A) lab/rtl-fpga/piano-b-uvm/risultato_margine.txt:5`
- `REALITY: deferred-asks pass nessuna issue collegata; rimedi R16-R20 del giro 3: R17, R18, R19, R20 applicati, R16 in parte (E15) lab/rtl-fpga/mercato/uvm/esegui.sh:9`
- `REALITY: pr-count pass nessuna PR: lavoro di documento sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:77`
- `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=2 verdict=complete` (`gstack-plan-reality check --phase eng`
  su questo file, lanciato dopo averlo scritto)

**C. Rilievi dello Scope Challenge:** quelli sopra, trattati nelle sezioni. **Esito: scope accepted as-is.**

**Controllo delle correzioni del giro 3:**

| Rilievo del giro 3 | Correzione in `f40c67a` | Esito |
|---|---|---|
| E12 / C13 / rilievo 1 (ALTO) `VERILATOR_BIN` letto da Verilator | `FNX_VERILATOR_DIR`, assoluta, uscita 2 se manca | giusta e provata con un Verilator vero (prova A); parte del rimedio R16 mancante (E15) |
| E13 / C14 (MEDIO) G5 e i fili | sonda `out` nel convertitore, "da stimare" con §9 voce 10 | giusto il cosa e il chi; sbagliato "nessun cambio al contratto" (E14); §3 non aggiornata (B7) |
| B4 / C15 prova del convertitore sui chip di U5 | frase "quando si scelgono i banchi di U5 il loro chip si passa prima dal convertitore" (r. 548-549) | fatta (nella 5b e non nella riga di U5: nota, non rilievo) |
| B5 / C16 cartella relativa | resa assoluta prima del `cd` | giusta (prova A) |
| B6 / C17 totale della 5b | nota "non contano la correzione del convertitore e la sonda ... né il rimedio" | giusta, numeri rifatti |
| B1 esterno `LOG` | istruzioni con `LOG`, `LOG` reso assoluto | giusta (prova A con `LOG` relativo) |

## Sezione 1. Architettura

- **E14** **[INFORMATIONAL] (confidence: 9/10) (MEDIO) `docs/rtl-fpga/PIANO-v4.md:556-558` — la sonda come `out` in
  più non è "nessun cambio al contratto": il banco di confronto la respinge e il guscio la farebbe diventare una porta.**
  Riga citata: "Per i fili serve una "sonda" nel convertitore: una `out` in più per ogni nome interno che il banco legge
  (nessun cambio al contratto, `out` esiste già)". Codice che la contraddice, `lab/rtl-fpga/fase1/banco/verilator.py`
  r. 57-60: `attese = {("IN", clock, 1)} | {("IN", n, w) for n, w in ingressi} | {("OUT", n, w) for n, w in uscite}` /
  `if trovate != attese: raise ErroreVerilator(...)`. Prova (sopra): una sonda fra le uscite → `ErroreVerilator ... solo
  in FNX-IR [('OUT', 'w', 1)]`. Il banco è quello di G4 ("prove del guscio contro Verilator", r. 474) e della fase 1;
  il generatore del guscio di G1-G2 prende le porte da `in`/`out` ("le porte sono già nel FNX-IR", r. 472), quindi una
  sonda diventerebbe una porta del guscio che il chip non ha. Servono quindi un segno che distingua le sonde dalle
  porte (una riga nuova o una regola sui nomi nel contratto, con il cambio di versione che FNX-IR chiede, "Ogni cambio
  alza la versione", `FNX-IR.md` r. 3) e i cambi nel banco e nel generatore del guscio: non solo "lavoro sul
  convertitore". **Perché MEDIO e non ALTO:** 0 €, 5b fuori dal cammino critico, il lavoro è già "da stimare" e con il
  sì di Mirco (§9 voce 10), e il guasto sarebbe rumoroso (H5 ferma), non silenzioso. **Rimedio raccomandato (deciso da
  Claude, da rivedere):** nella riga di G5 togliere "nessun cambio al contratto" e scrivere che la sonda chiede un segno
  nel FNX-IR (padrone del contratto, thread della fase 1/N5, versione nuova) e i cambi in `banco/verilator.py`
  (`controlla_porte`) e nel generatore del guscio, tutti dentro il "da stimare" di §9 voce 10.

**Due forme (design-twice):** confine nuovo = le sonde dei segnali interni. Forma 1 (piano): `out` normali. Forma 2: una
riga propria, per esempio `sonda NOME %VALORE` (o `out` con nome gerarchico e una regola scritta), che il banco e il
guscio trattano a parte (il banco confronta la sonda con il segnale interno di Verilator, il guscio la mette nel
sotto-modulo finto). La forma 2 nasconde la differenza porta/sonda in un solo posto (il contratto) invece di lasciarla
indovinare a ogni lettore; costa un cambio di versione. Scelta: rimedio di E14, pendente (R26). **Bandierini rossi:**
(2, "informazione ripetuta") la regola "metti la cartella davanti nel PATH" è ancora in tre punti (`esegui.sh:18`,
`:20`, `prova1.sh:7`), ma ora con un valore assoluto calcolato una volta: non è più un guasto (B5 chiuso). Nessun
altro.

**Diagramma (dopo `f40c67a`, con i buchi di questo giro):**

```
 fase 5 (margine 13,5 g)                                              5b (fuori margine)
 U0 ── U5c p.1: FNX_VERILATOR_DIR=dir ─┬─ dir con verilator che parte ─► versione + 29/26/3 ✓ (prova A)
                                       ├─ dir assente ─► uscita 2 ✓ (001)
                                       ├─ dir senza verilator ─► 5.054 in silenzio ✗ (E15, 002)
                                       └─ verilator che non parte ─► versione.txt vuoto (E15, 003)
 G0 ── G1-G2 ── G3 ── G4 (banco H5: porte = in/out) ── U3..U5b ── prova finale
                        ▲
                        └── sonda come `out` ─X─ H5 ferma (E14)
 N5 ── correzione del convertitore + sonda (sì di Mirco) ──► G5 ──► U5c p.2 (UART)
 §3 r. 78: G5 ◄── solo G1-G2 e G4 (manca la sonda: B7)
```

**Un guasto realistico per strada:** U5c parte 1 con la cartella del prefisso invece di `bin` → di nuovo 5.054, stessi
29/26/3, nessun avviso (E15). G5 con le sonde come `out` → il banco H5 si ferma (E14, rumoroso). Disposizioni: E14
rimedio raccomandato scelto (auto, da rivedere), R26.

## Sezione 2. Qualità

- **E15** **[INFORMATIONAL] (confidence: 9/10) (MEDIO) `lab/rtl-fpga/mercato/uvm/esegui.sh:9-12`, `:18` — il rimedio
  approvato R16 del giro 3 è applicato a metà: la cartella non si controlla e la versione si scrive senza `2>&1`.**
  R16 (`05-plan-eng-review-giro3.md`, Decision ledger, "approvato (auto, da rivedere)") chiedeva: nome nuovo, cartella
  assoluta **"e controllare che contenga un `verilator` eseguibile"**, `verilator --version 2>&1`, prova con un Verilator
  vero. Righe di `f40c67a`:
  ```
  esegui.sh:10  FNX_VERILATOR_DIR=$(cd "$FNX_VERILATOR_DIR" && pwd) || { echo "cartella FNX_VERILATOR_DIR non trovata"; exit 2; }
  esegui.sh:18  ( source ...ambiente.sh; if [ -n "${FNX_VERILATOR_DIR:-}" ]; then PATH=$FNX_VERILATOR_DIR:$PATH; fi; verilator --version > "$LOG/versione.txt" )
  ```
  Si controlla solo che la cartella esista. Cattura 002: con `FNX_VERILATOR_DIR=/home/claude/strumenti/inst` (il
  prefisso d'installazione, senza `verilator` dentro: `ls` dà `bin include lib share`) lo script esce con 0, nessun
  messaggio, `versione.txt` = 5.054 e le compilazioni usano 5.054. Il piano scrive solo `FNX_VERILATOR_DIR=<cartella>`
  (r. 478; `/cartella/bin` solo in `RISULTATI-UVM.md` r. 51), e chi compila Verilator con `make install` ottiene proprio
  un prefisso con dentro `bin/`: è lo sbaglio più probabile. L'esito sarebbe di nuovo 29/26/3, cioè "il Verilator nuovo
  non compila ancora il banco", un dato sbagliato che sembra giusto; lo si vede solo leggendo `versione.txt`. Cattura
  003: con un `verilator` che non parte, `versione.txt` ha 0 byte (l'errore va solo a schermo); qui le uscite 127 nei
  riassunti lo mostrano. **Perché MEDIO e non ALTO:** 0 €, il passo oggi non si fa (ultimo tag 5.054), `versione.txt`
  dice la versione a chi lo legge, e il commit non dichiara il controllo come fatto ("uscita 2 se la cartella non c'è"
  in `revisore-esterno.md` è vero). **Perché non BASSO:** l'errore dà in silenzio il dato sbagliato proprio sulla domanda
  del passo, e la parte mancante era nel rimedio approvato. **Rimedio raccomandato (deciso da Claude, da rivedere):**
  dopo la r. 10 `[ -x "$FNX_VERILATOR_DIR/verilator" ] || { echo "nessun verilator eseguibile in $FNX_VERILATOR_DIR";
  exit 2; }`; r. 18 `verilator --version > "$LOG/versione.txt" 2>&1`; nel piano (r. 478) `<cartella>/bin` o "la
  cartella che contiene il programma `verilator`"; rifare le catture 002 e 003 (uscita 2, messaggio in `versione.txt`).
- **B8** **[INFORMATIONAL] (confidence: 9/10) (BASSO) `lab/rtl-fpga/mercato/uvm/esegui.sh:13`, `:19` — il nuovo
  `rm -rf obj_ex` gira anche quando `cd "$W"` è fallito.** `esegui.sh:13` `cd "$W"` senza controllo (lo script ha solo
  `set -u`); `esegui.sh:19` `rm -rf obj_ex`. Cattura 004: lanciato da `/tmp/gp4/cwdprova` (con `obj_ex/importante.txt`)
  con `W=/tmp/gp4/W-sbagliata`: "cd: ... No such file or directory", poi `obj_ex` sparisce dalla cartella di lancio, lo
  script scrive lì `prova1.sh`, `obj_*.log`, `diag1/` ed esce con 0. Lanciato per sbaglio dalla cartella del banco
  vero (`/home/claude/uvmprova`) con un `W` scritto male, cancellerebbe la sua `obj_ex` (si rifà in 155 s). Le scritture
  nella cartella di lancio c'erano già prima del commit; la cancellazione è nuova. **BASSO:** cancella solo una
  cartella di nome `obj_ex` che si rigenera, e serve un `W` sbagliato. **Rimedio:** `cd "$W" || { echo "cartella di
  lavoro non trovata"; exit 2; }`.
- **B9** **[INFORMATIONAL] (confidence: 9/10) (BASSO) `esegui.sh:5`, `:17` — commenti rimasti a `log/`.**
  `esegui.sh:17` "la versione va in log/versione.txt", `:5` "I riassunti degli errori vanno in log/<nome>.txt": con
  `LOG` (l'uso che il piano chiede per U5c parte 1) vanno in `$LOG`. **Rimedio:** "in `$LOG` (per difetto `log/`)".

Gestione degli errori: `esegui.sh` esce con 0 anche quando tutto fallisce (catture 002-004): preesistente, scritto come
"NOT in scope" nel giro 3. Disposizioni: E15, B8, B9 rimedi raccomandati scelti (auto, da rivedere), R27-R29.

## Sezione 3. Prove

Framework: nessuna sezione `## Testing` in CLAUDE.md; nessun framework nuovo proposto.

```
STRADE (dopo f40c67a)                                         PROVE CHE LE PROTEGGONO
[+] U5c parte 1 (esegui.sh, prova1.sh)
  ├── [★★★ PROVATO] Verilator vero in altra cartella, relativa   prova A (6 chiamate, 29/26/3, UVM_ERROR 0)
  ├── [★★  PROVATO] cartella che non esiste → uscita 2           cattura 001
  ├── [GAP]         cartella senza verilator → 5.054 in silenzio cattura 002 (E15)
  ├── [GAP]         verilator che non parte → versione.txt vuoto cattura 003 (E15)
  ├── [GAP]         W sbagliato → rm -rf fuori da W              cattura 004 (B8)
  └── [★★  PROVATO] LOG relativo, riassunti di 5.054 intatti     prova A (logA a parte)
[+] G5 (sonde dei fili)
  └── [GAP]         sonda come out → H5 ferma                    /tmp/gp4/sonda (E14)
[+] margine (5b)
  └── [★★★ PROVATO] margine.py = margine.awk = file salvati

COPERTURA: 4/8 strade con prova ★★ o più | GAP: 4
```

Prove da aggiungere (proposte, non costruite):
- Catture 002 e 003 rifatte dopo il rimedio di E15. Value: protects=con una cartella senza verilator eseguibile lo
  script si ferma con 2 e versione.txt dice l'errore; fails_when=il controllo -x o il 2>&1 mancano; why_new=la prova del
  19/12 copre solo la cartella assente; seam=none; no_claim=che un Verilator nuovo compili il banco.
- Cattura 004 dopo il rimedio di B8. Value: protects=con W sbagliato nessun file fuori da W è toccato; fails_when=cd
  non controllato; why_new=nessuna prova copre W sbagliato; seam=none; no_claim=nessuno oltre protects.
- G5: banco di confronto su un chip con un filo letto da una sonda. Value: protects=il banco confronta le sonde con i
  segnali interni di Verilator invece di fermarsi; fails_when=la sonda è una out normale; why_new=controlla_porte vede
  solo porte; seam=none; no_claim=che la UART converta.
- Regressione: senza `FNX_VERILATOR_DIR` e senza `LOG` gli script fanno quello di prima (le righe `if` non scattano):
  nessuna prova di regressione obbligatoria.

**Test Plan (non salvato).** Branch: claude/agenti; Branch-Source: git-raw; Repo: Mircoguidetti/fenvix. Affected
Pages/Routes: nessuna. Key Interactions: `esegui.sh` con `FNX_VERILATOR_DIR` e `LOG`. Edge Cases: cartella senza
`verilator` (Value come sopra), `verilator` che non parte, `W` sbagliato. Critical Paths: U5c parte 1 con il tag nuovo
(prova A come modello). Tests to Retire: nessuno. Pending Decisions: R26-R30.

## Sezione 4. Prestazioni

Il nuovo `rm -rf obj_ex` fa ricompilare sempre l'esempio di Antmicro: 155 s misurati (prova A), voluto. Memoria
massima 52% della macchina. Numeri del margine invariati e rifatti. Nessun rilievo di prestazioni.

- **B7** **[INFORMATIONAL] (confidence: 9/10) (BASSO) `docs/rtl-fpga/PIANO-v4.md:78` — la tabella delle dipendenze
  contraddice la correzione di G5.** Riga: "| G5 (5b) | G1-G2 (ricerca dei nomi) e G4 | i segnali interni si leggono
  con la ricerca dei nomi |". Dopo `f40c67a` la riga di G5 (r. 554-558) dice che 2 segnali su 4 sono fili, che la
  ricerca dei nomi non li vede e che serve la sonda nel convertitore (sì di Mirco, §9 voce 10). §1 dice che le fasi
  partono "quando esiste il pezzo che usano (tabella 3)": dalla tabella G5 potrebbe partire senza la sonda. Messo qui
  perché riguarda l'ordine del lavoro. **BASSO:** 5b, 0 €, il testo di G5 (dove si fa il lavoro) è giusto.
  **Rimedio:** "| G5 (5b) | G1-G2 e G4; per i fili, la sonda (E14, sì di Mirco §9 voce 10) | i registri si leggono con
  la ricerca dei nomi, i fili con le sonde |".

Nota, non rilievo: la prova del convertitore sui chip di U5 (B4 del giro 3) sta nel paragrafo di U5c parte 2 della 5b
(r. 548-549) e non nella riga di U5 della fase 5; il momento ("quando si scelgono i banchi") è quello chiesto. Si può
spostare nella riga di U5 per chi legge solo la tabella.

## Riepilogo dei rilievi

| ID | Voto | Dove | In breve | Prova |
|---|---|---|---|---|
| E14 | MEDIO | PIANO r. 556-558; `banco/verilator.py:57-60` | sonda come `out` respinta dal banco H5 e trasformata in porta: non è "nessun cambio al contratto" | `/tmp/gp4/sonda`: `ErroreVerilator ... [('OUT','w',1)]` |
| E15 | MEDIO | `esegui.sh:9-12`, `:18`; PIANO r. 478 | R16 a metà: cartella senza `verilator` → 5.054 in silenzio; versione senza `2>&1` | catture 002, 003 |
| B7 | BASSO | PIANO r. 78 | §3 dice che G5 legge tutto con la ricerca dei nomi | r. 78 contro r. 554-558 |
| B8 | BASSO | `esegui.sh:13`, `:19` | `rm -rf obj_ex` dopo un `cd` non controllato | cattura 004 |
| B9 | BASSO | `esegui.sh:5`, `:17` | commenti a `log/` invece di `$LOG` | lettura |

Totale: **CRITICO 0, ALTO 0, MEDIO 2, BASSO 3.** Esito della skill secondo la regola del progetto: **PULITO** (0 critici
e 0 alti provati). I medi e i bassi vanno corretti (o scritti con il motivo) e la correzione ripassa da un revisore
nuovo.

## Voce esterna (Outside Voice)

Preflight: `codex_reviews` non impostato; `codex` non installato → `CODEX_MODE: not_installed`. "Running the outside
voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`." Strada della skill: Native
fallback con agente di tipo Plan, TaskStop e timer in sottofondo. In questa istanza lo strumento Agent non c'è: "Outside
voice unavailable: Plan agent type not offered (Agent assente in questa istanza lanciata da un'altra); Codex not
installed. Fix: lanciare il revisore esterno dalla sessione principale. Continuing to planning decisions and Approval
readiness. (OUTSIDE_VOICE_UNAVAILABLE)". La regola di CLAUDE.md chiede comunque un'altra istanza di Claude con solo i
file e la domanda: **va lanciata dalla sessione principale**. Registro (non salvato):
`{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"049db18"}`.
Tensione fra modelli: saltata.

## Decisioni finali

**TODOS.md:** assente nel repo; nessun TODO proposto (i rimedi sono correzioni del piano e degli script).

## Decision ledger

Sessione spawned: ogni scelta prende l'opzione raccomandata, "deciso da Claude, da rivedere". Nessuna rientra nei casi
1-5 di "Autorizzazione" di CLAUDE.md: i rimedi si **scrivono** nel piano e negli script; il cambio del contratto FNX-IR
di E14 non si fa ora, si scrive come parte del lavoro "da stimare" già nel sì di §9 voce 10.

| ID | Rilievo | Opzioni | Scelta | Stato |
|---|---|---|---|---|
| R26 | E14 | A) togliere "nessun cambio al contratto", scrivere segno delle sonde nel FNX-IR (versione nuova, padrone del contratto), cambi in `controlla_porte` e nel generatore del guscio, tutto nel "da stimare" di §9 voce 10 (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R27 | E15 | A) controllo `-x "$FNX_VERILATOR_DIR/verilator"` con uscita 2, `--version ... 2>&1`, `<cartella>/bin` nel piano, catture 002-003 rifatte (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R28 | B7 | A) riga 78 di §3 con la sonda (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R29 | B8 | A) `cd "$W" \|\| exit 2` (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R30 | B9 | A) commenti con `$LOG` (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |

Approval readiness: PASS (R26-R30, ciascuna con l'auto-decisione della sessione spawned; nessuna applicata da questa
istanza: il compito vieta di modificare il piano e gli script).

## NOT in scope

- Scrivere il segno delle sonde nel contratto o cambiare il banco: lavoro del padrone del contratto, con il sì già
  elencato in §9 voce 10.
- Far uscire `esegui.sh` con un codice diverso da 0 quando le compilazioni falliscono: preesistente.
- Rimettere in discussione la decisione di Mirco del 19/12.

## What already exists

`mercato/uvm/` (script già corretti per il nome e la cartella relativa), `ambiente.sh`, `margine.*`, FNX-IR v0/v2
(`out`, nomi con `/` per registri e memorie), `banco/verilator.py` (`controlla_porte`, regola H5: è il punto da
cambiare per le sonde), `converti.py`/`converti2.py`. Riusati; nessuna ricostruzione.

## Failure modes

| Strada | Guasto realistico | Prova o gestione | Silenzioso? |
|---|---|---|---|
| U5c parte 1, cartella del prefisso | di nuovo 5.054, stessi 29/26/3 | nessuna (solo `versione.txt`) | sì (E15) |
| U5c parte 1, verilator che non parte | `versione.txt` vuoto | uscite 127 nei riassunti | no |
| U5c parte 1, `W` sbagliato | `obj_ex` cancellata fuori da `W` | nessuna | sì, uscita 0 (B8) |
| G5, sonda come `out` | il banco H5 si ferma | `ErroreVerilator` | no (E14) |

Lacune critiche secondo la skill (nessuna prova, nessuna gestione e silenzioso): **2** (E15 cartella del prefisso, B8
`W` sbagliato), con rimedio raccomandato R27 e R29.

## Parallelizzazione

Sequential implementation, no parallelization opportunity (testo del piano e poche righe di script dello stesso
thread; il cambio del contratto per le sonde è del padrone del FNX-IR e non tocca questi file).

## Implementation Tasks

`gstack-tasks prior --phase eng-review`: `PRIOR_TASKS: none`. JSONL non scritto (vietato dal compito).

- [ ] **T13 (P2, umano: ~30 min / CC: ~5 min)** — `mercato/uvm/esegui.sh` — controllo del `verilator` nella cartella,
  `2>&1`, `cd` controllato, commenti
  - Surfaced by: Sezione 2 — E15, B8, B9
  - Files: `lab/rtl-fpga/mercato/uvm/esegui.sh`, `docs/rtl-fpga/PIANO-v4.md` (r. 478)
  - Verify: catture 002, 003, 004 rifatte: uscita 2 con messaggio; prova A invariata
- [ ] **T14 (P2, ~20 min / ~5 min)** — PIANO-v4, G5 e §3 — sonda con segno nel contratto e chi la fa; riga 78
  - Surfaced by: Sezione 1 e 4 — E14, B7
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura; quando si fa, prova del banco con una sonda

## Unresolved decisions

Nessuna decisione aperta in questa revisione (tutte auto-decise, da rivedere). Resta aperto, fuori dalle decisioni: il
revisore esterno (da lanciare dalla sessione principale).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (riga `PLAN_REALITY` sopra), 2 unverified premises
- Architecture Review: 1 issue found (E14)
- Code Quality Review: 3 issues found (E15, B8, B9)
- Test Review: diagram produced, 4 gaps identified
- Performance Review: 1 issue found (B7, ordine del lavoro)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 2 critical gaps flagged (E15, B8; con rimedio proposto)
- Unresolved decisions: 0 in this review
- Outside voice: codex not installed; native fallback unavailable (Agent/Plan non offerto) — da lanciare dalla sessione principale
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)
- Esito per la regola del progetto: PULITO (C 0, A 0, M 2, B 3)

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 registrate (giro 4 in `09-plan-ceo-review-giro4.md`, non registrato) | — | — |
| Outside Review | codex (non installato) / Claude Plan (non offerto) | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvata nel registro: not persisted) | ISSUES OPEN | 5 issues (M 2, B 3), 2 critical gaps (E15, B8) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); native fallback unavailable (Agent assente);
  nessuna revisione esterna completata in questa istanza.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (registro non scritto: vietato dal compito); eng review
  required. Per la regola del progetto l'esito è PULITO: 0 critici e 0 alti provati; 2 medi e 3 bassi da correggere.

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-19T11:00:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"issues_found":5,"mode":"FULL_REVIEW","commit":"049db18"}'`

NO UNRESOLVED DECISIONS
