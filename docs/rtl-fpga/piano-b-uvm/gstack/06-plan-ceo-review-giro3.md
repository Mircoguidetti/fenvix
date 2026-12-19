# plan-ceo-review, giro 3, del "Piano B UVM anticipato" in PIANO-v4 (commit 8aa7aca, 19/12/2026)

Bersaglio (fisso): il commit `8aa7aca`, correzioni del giro 2 (`03`, `04`, `revisore-esterno.md` giro 2) in
`docs/rtl-fpga/PIANO-v4.md` (fase 5, fase 5b, §1, §3, §4, §7, §9), `lab/rtl-fpga/mercato/uvm/` (`prova1.sh`,
`esegui.sh`, `RISULTATI-UVM.md`) e `lab/rtl-fpga/piano-b-uvm/` (`margine.*`). Modo: **HOLD SCOPE** (deciso da Claude, da
rivedere, come chiesto nel compito). La decisione di Mirco del 19/12 ("Sì, anticiparlo", `PIANO-v4.md:516`) non si
rimette in discussione. Rapporto tecnico gemello: `05-plan-eng-review-giro3.md` (stessi fatti, rilievi E12, E13,
B4-B6).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programma, tre modi):** `margine.py` e `margine.awk` rifatti in `/tmp/gp3/` (copia da
  `git archive 8aa7aca`): uscite uguali fra loro e ai file salvati (cattura QA 003, `TRE_UGUALI`); terzo modo con `bc`:
  5b 23-42 h = 2,875-5,25 g con 8 h al giorno e 11,67-21,32 g con il ritmo della fase 2; P2 voce B 3,6252-7,2504 €.
  Il piano scrive 23-42 h, 2,9-5,3 g, 11,7-21,3 g (r. 591): giusto. Margine della fase 5 invariato (G5 e U5c parte 2
  stanno nella 5b).
- **Verificato (esperimento, 0 €):** l'opzione `VERILATOR_BIN=<cartella>` aggiunta a `prova1.sh:7` ed `esegui.sh:10-11`
  non funziona con un Verilator vero, perché `VERILATOR_BIN` è la variabile che lo script `verilator` stesso legge come
  nome del programma da lanciare (`bin/verilator` r. 219 in 5.054 e nel ramo `master` di oggi; `docs/guide/environment.rst`
  r. 78-82). Con la cartella vera di 5.054: `uscita 126` in ogni compilazione, `log/versione.txt` di 0 byte (cattura
  002). Con il `verilator` finto del 19/12 tutto passa (cattura 001), perché il finto non legge la variabile. Con una
  cartella relativa le righe 10 e 11 usano due Verilator diversi (cattura 004).
- **Verificato (comando):** ultimo tag di Verilator oggi `v5.054` (`git ls-remote --tags`). Un nome che Verilator non
  legge (`FNX_VERILATOR_DIR`) con lo stesso Verilator vero dà `--version` 5.054 e `--lint-only` con uscita 0.
- **Verificato (lettura):** `tb.sv` r. 84-87 (4 segnali interni letti dal banco); `uart_core.sv` r. 78
  (`rx_enable` filo), r. 242 (`rx_sync` uscita di un'istanza), r. 247-256 (`rx_sync_q1`, `rx_sync_q2` registri);
  `FNX-IR.md` §2 r. 37-45 (nomi solo per `in`, `reg`, `mem`, `out`). `converti.py` r. 154-156 (passo Q2g) non cambiato
  dopo `8aa7aca` (il merge `3cc9a6d` tocca solo Q5).
- **Verificato (panorama, WebSearch, solo titoli):** i lavori sull'accelerazione dei banchi SystemVerilog trattano a
  parte i riferimenti gerarchici dal banco dentro il DUT (DVCon: "Off to the races with your accelerated SystemVerilog
  testbench", "UVM and emulation: how to get your ultimate testbench acceleration speed-up") **[Layer 1]**.
- **NON verificato:** che `circt-verilog` tenga i nomi dei fili interni (la conversione della UART non finisce); che i
  chip dei banchi di U5 passino il convertitore; un Verilator più nuovo di 5.054 (non esiste); il testo dei lavori DVCon
  (letti solo i titoli). Le ore restano STIMATE.

## Skill e modo

- gstack `plan-ceo-review` 1.0.0 (`~/.claude/skills/gstack`, non modificata), letta per intero: `SKILL.md` (175 righe),
  `sections/preamble.md`, `sections/checklist.md`, `sections/review-sections.md` (1933 righe).
  `gstack-skill-start` con `GSTACK_SESSION_KIND=spawned` e `GSTACK_HOME=/tmp/gp3/gstate`: `SKILL_START_PROTO: 1`,
  `TELEMETRY: off`, `QUESTION_TUNING: false`; blocco "spawned-session" seguito (nessuna AskUserQuestion; raccomandazione
  presa e segnata "deciso da Claude, da rivedere"; nessun consenso, nessuna scrittura di configurazione, nessun
  controllo degli aggiornamenti).
- Step 0 (piattaforma e base): nessuna PR; nessun `git fetch` né `gh` (vietati dal compito). Brain context vuoto.
  Design doc: nessuno; offerta di `/office-hours` saltata (spawned). Learnings: `CROSS_PROJECT: unset`, domanda non
  fatta (cambierebbe la configurazione di gstack; deciso da Claude, da rivedere); nessun learning. Aside: `NEEDS_ASIDE`;
  WebSearch e WebFetch con query senza nomi del progetto.
- **Mode handoff** (`gstack-ceo-mode-handoff "HOLD SCOPE" --decisions "none"`), copiato com'è:
  `Mode: HOLD SCOPE; approved decisions: none.` Applicazione: si controlla che le correzioni del giro 2 reggano, senza
  aggiungere né togliere voci di scope. Provenienza: istruzione esplicita del compito; nessuna domanda fatta. No new
  approach decision was needed.
- File scritti nel repo: solo questo rapporto (e il gemello `05`, e `07`). Registro delle revisioni, decisioni, compiti
  JSONL, learnings: **non salvati** (il compito vieta altri file); i campi sono in fondo.

## PRE-REVIEW SYSTEM AUDIT

- `git log --oneline -5`: `3cc9a6d` (merge, non tocca i file del bersaglio: `git diff 8aa7aca HEAD` su di essi vuoto),
  `8aa7aca` (bersaglio), `7875113`, `9b55ab2`, `9c59ec4`. `git stash list`: vuoto. Albero: pulito tranne i rapporti di
  questo giro.
- TODO/FIXME nei file toccati: nessuno. `TODOS.md`: assente. Nessun revert.
- **Storia che torna:** il Verilator da usare in U5c parte 1 è al terzo giro di rilievi (giro 1 M1 esterno; giro 2
  E9/C9 e M1 esterno; ora E12/C13). Ogni volta la correzione è stata provata con uno strumento finto o non provata.
  Segnale per il CEO: la regola "verifico prima" di CLAUDE.md non è stata applicata alla correzione stessa.
- UI: nessuna (Sezione 11 saltata).

## Step 0

### 0A. Premessa

Problema vero (invariato): i banchi UVM scritti per VCS (OpenTitan UART: 29/26/3 errori in Verilator 5.054, MISURATO)
non entrano nella strada Verilator; il Piano B li porta nel simulatore del cliente con il guscio standard. Le
correzioni del giro 2 aggiungono G5 (i banchi veri guardano dentro il chip) e rendono esplicito che la UART aspetta N5
e una correzione del convertitore. La premessa regge. Effetto sulla premessa: la prova "un banco solo VCS gira con noi"
(la UART) ora dipende da N5, dal convertitore e da G5; G5, come scritto, copre solo i registri (C14). Il ripiego "P3
usa solo un banco di U5" c'è (r. 548).

### 0B. Codice che c'è già e righe di realtà

Riusati: `mercato/uvm/` (script, banco scaricato in `/home/claude/uvmprova`), `ambiente.sh`, `margine.*`, FNX-IR v1/v2,
`converti.py`/`converti2.py`, `guscio-slang/prova.py`, `svdpi.h`, xsim, AMI F2. Niente ricostruito.

| Premessa | Ricevuta | Esito |
|---|---|---|
| `VERILATOR_BIN=<cartella>` fa usare un altro Verilator | `esegui.sh:10-11`, `prova1.sh:7`, `bin/verilator:219`, cattura 002 | falso con un Verilator vero (C13) |
| "provato con un `verilator` finto" prova la correzione | cattura 001 contro 002 | no: il finto non legge la variabile (C13) |
| ultimo tag = 5.054, U5c parte 1 non si rifà oggi | `git ls-remote --tags` | vero |
| G5: valori dalla ricerca dei nomi | `uart_core.sv:78`, `:242`; `FNX-IR.md:37-45` | vero per 2 segnali su 4 (C14) |
| U5c parte 2 aspetta N5 e il convertitore | `PIANO-v4.md:77`, `:543-548` | vero |
| R11 del giro 2 (prova del convertitore sui chip di U5) | `PIANO-v4.md:478` | non applicata, senza motivo (C15) |
| 5b 23-42 h, 2,9-5,3 g, 11,7-21,3 g | `margine.py` = `margine.awk` = `bc` | vero |
| il totale della 5b dice tutto il costo della UART | `PIANO-v4.md:591` contro `:547` | incompleto (C17) |
| §1, §7, §9 con le aggiunte del 19/12 e le ore di f2 per P3 | `PIANO-v4.md:21`, `:634-635`, `:685` | vero |

- `REALITY: premise-table finding 9 premesse; 2 false (C13), 1 vera solo in parte (C14), 2 incomplete (C15, C17); unverified=2 (nomi dei fili tenuti da circt-verilog; chip dei banchi di U5 nel convertitore) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: already-done pass dopo 8aa7aca solo il merge 3cc9a6d, che non tocca i file del bersaglio; nessun git fetch, come chiesto lab/rtl-fpga/fase1/fnxir/converti.py:154`
- `REALITY: surface-check finding VERILATOR_BIN è letto da Verilator stesso: la correzione del giro 2 si scontra con lo strumento (C13) lab/rtl-fpga/mercato/uvm/esegui.sh:10`
- `REALITY: binding-decisions pass decisione di Mirco del 19/12 (anticipare) e ordine UVM poi cocotb (17/12) rispettati docs/rtl-fpga/PIANO-v4.md:516`
- `REALITY: numbers pass margine.py, margine.awk e bc danno gli stessi numeri lab/rtl-fpga/piano-b-uvm/risultato_margine.txt:5`
- `REALITY: deferred-asks pass nessuna issue collegata; rimedi del giro 2 applicati tranne R11 a metà (C15) docs/rtl-fpga/PIANO-v4.md:478`
- `REALITY: pr-count pass nessuna PR: documento sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:77`
- `PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=2 verdict=complete` (`gstack-plan-reality check --phase ceo` su questo file)

### 0C. Stato sognato

```
  OGGI (8aa7aca)                        QUESTO PIANO (corretto)                  IDEALE A 12 MESI
  opzione per un altro Verilator   ---> U5c p.1 con un Verilator vero      --->  un banco UVM scritto per VCS gira
  che con un Verilator vero fallisce;   provato; G5 con fili e registri;         nel simulatore del cliente con il
  G5 senza i fili; UART dietro N5       UART dopo N5 + convertitore              nostro motore, S_c pubblicato
```
Il piano va verso l'ideale; C13 e C14 sono buchi sul cammino, non deviazioni.

### 0D-0E. Alternative e modo

Nessuna scelta di approccio aperta (scope deciso da Mirco il 19/12). Modo dal compito: HOLD SCOPE.

### 0G. Analisi HOLD SCOPE

1. Complessità: 9 file cambiati dal commit fuori dai rapporti (`PIANO-v4.md`, `RISULTATI-UVM.md`, `esegui.sh`,
   `prova1.sh`, `margine.py`, `margine.awk`, `margine.dati`, due uscite), 0 classi nuove. Sopra la soglia di 8: sfida
   fatta. Ogni file serve: testo del piano, i due script che lanciano Verilator, i conti in due modi voluti da
   CLAUDE.md con le loro uscite. Si potrebbe togliere una riga (la scelta del Verilator in un solo punto di
   `esegui.sh`, C16), non un file.
2. Minimo: le correzioni sono testo, 3 righe di script e 1 riga di dati; nessun lavoro rimandabile.
3. Invarianti: "0 € in più nella fase 5", "P2 e P3 solo con un sì", "il margine della fase 5 non si allarga con la
   5b": rispettati (G5 e U5c parte 2 nella 5b; ore di f2 per P3 "da stimare" in §7 e §9).

### 0I. Interrogazione nel tempo (per chi fa la fase 5 e la 5b)

```
  ORA 1 (fondamenta):   U5c p.1 con il tag nuovo: VERILATOR_BIN=<cartella> → uscita 126 ovunque (C13);
                        con un nome che Verilator non legge: va. Prova con un Verilator VERO, non finto.
  ORE 2-3 (nucleo):     G0 + P0; P1 dentro G1-G2 (con le due librerie).
  ORE 4-5 (integraz.):  5b: G5 sui 4 segnali del banco → 2 registri trovati, 2 fili senza nome (C14);
                        U5c p.2 dopo N5 e dopo la correzione del convertitore (§9 voce 10).
  ORE 6+ (prove):       P2 xsim; P3 su un banco di U5 (chip non provato nel convertitore: C15), poi la UART.
```
Blocchi di fattibilità: C13 (U5c parte 1 con un Verilator vero), C14 (G5 sulla UART). Scelte aperte: nessuna
(auto-decise, sotto).

## Sezione 1. Architettura

**Current scope:** modo HOLD SCOPE (istruzione del compito); nessuna riga di scope nuova; accettato: P0, P1, U5c
parte 1 nella fase 5; G5, U5c parte 2 e P2 nella 5b; P3 a parte con il sì; rimandato o rifiutato: niente.

```
 fase 5 ── G0 ─ P0 ─ G1-G2 (P1) ─ G3 ─ G4 (P0) ─ U3..U5b ─ prova finale ──► 5b: P2 ─ K0..K2
   └ U5c p.1: VERILATOR_BIN=<cartella> ──X── letto dal wrapper di Verilator: uscita 126 (C13)
 N5 ─ FNX-IR v2 ─ correzione del convertitore (sì di Mirco) ─► U5c p.2 (UART, fermate del reset)
                                                                   ▲
                    G5: sotto-moduli finti ── registri: ricerca dei nomi ✓
                                          └── fili (rx_enable, rx_sync): nessun nome nel FNX-IR ──? (C14)
                    P3: prima un banco di U5 (chip non provato nel convertitore, C15), poi la UART
```
Accoppiamento nuovo: G5 → G1-G2 (scritto) e → convertitore per i fili (non scritto, C14). Punto unico di guasto: il
convertitore per la strada Verilog (come nel giro 2). Ritiro: `git revert 8aa7aca`, pochi minuti.

**Rilievi (con prova):**
- **C14 (MEDIO)** = E13. Prova: `uart_core.sv` r. 78 `assign rx_enable = reg2hw.ctrl.rx.q;` (filo), r. 242
  `.q_o(rx_sync)` (uscita di un'istanza); `FNX-IR.md` r. 37-45: nomi solo per `in`, `reg`, `mem`, `out`. La ricerca
  dei nomi di G1-G2 trova i registri `rx_sync_q1`/`rx_sync_q2`, non i due fili. Serve un pezzo nel convertitore (per
  esempio una riga `out` in più, una "sonda", per ogni nome che il banco legge) che le 4-8 h di G5 non nominano. 5b,
  0 €, ripiego scritto: MEDIO.

Decision gate: rimedio raccomandato preso (auto, da rivedere), riga R22 sotto.

## Sezione 2. Mappa errori e rimedi (a livello di capacità)

```
  CAPACITÀ                   | COSA PUÒ ANDARE STORTO                      | CLASSE
  ---------------------------|---------------------------------------------|---------------------------
  U5c p.1, cartella assoluta | il wrapper lancia la cartella: uscita 126   | strumento non parte (C13)
  U5c p.1, cartella relativa | righe 10 e 11 con Verilator diversi         | versione sbagliata (C16)
  U5c p.1, esegui.sh         | tutte le compilazioni falliscono, uscita 0  | errore non propagato (preesistente)
  G5                         | filo del banco senza nome nel FNX-IR        | elaborazione ferma o valore sbagliato (C14)
  U5c p.2 converti           | memoria esaurita al passo Q2g               | processo ucciso (giro 2)
  P0 / P1 / P2 / P3          | come nel giro 2                             | gestite

  CLASSE                     | GESTITA? | AZIONE                                   | CHI LO VEDE
  ---------------------------|----------|------------------------------------------|------------------------
  strumento non parte        | N ← GAP  | nome non letto da Verilator (R21)        | log (uscita 126); script esce 0
  versione sbagliata         | N ← GAP  | cartella resa assoluta una volta (R24)   | nessuno (silenzioso)
  errore non propagato       | N        | fuori scope (preesistente)               | chi legge i log
  valore sbagliato           | N ← GAP  | sonde del convertitore o altro (R22)     | nessuno se prende il valore sbagliato
  processo ucciso            | S        | il kernel lo ferma                        | chi lancia
```

## Sezione 3. Sicurezza e minacce

Nessuna superficie nuova: la variabile d'ambiente è letta solo da chi lancia lo script sulla sua macchina. Spese: P2
voce B e P3 con il sì di Mirco; ore di f2 per P3 ora elencate in §7 (r. 634-635) e §9 voce 10 (r. 685). Nessun segreto
nei file del commit (letti: testo, conti, 3 righe di script). No issues found.

## Sezione 4. Flussi di dati e casi limite

```
 VERILATOR_BIN ──► PATH dello script ──► verilator (wrapper Perl) ──► legge VERILATOR_BIN come nome del binario
   ombra: cartella assoluta ──► exec della cartella ──► uscita 126 (C13)
   ombra: cartella relativa ──► riga 10 da $W, riga 11 da $W/ex ──► due Verilator diversi (C16)
   ombra: variabile vuota ──► nessun cambio (comportamento di prima) ✓
 banco ──► dut.uart_core.<nome> ──► guscio G5 ──► registro: ricerca dei nomi ✓ / filo: ? (C14)
```
Casi limite: tag uguale a 5.054 ("non si rifà", gestito); tag nuovo con l'opzione scritta: C13.

## Sezione 5. Qualità

`margine.*`: intestazione "cosa conta", dati separati, uscite salvate, rifatti uguali. Rilievi:
- **C13 (ALTO)** = E12. Prova: `bin/verilator` r. 219 (`my $basename = ($ENV{VERILATOR_BIN} || ...)`), uguale in
  `master`; documentata in `environment.rst` r. 78-82; cattura 002: con la cartella vera di 5.054 ogni compilazione
  esce con 126 e `versione.txt` è vuoto, mentre `esegui.sh` esce con 0. Il piano (r. 478) e `RISULTATI-UVM.md`
  (r. 51-52) dicono che l'opzione funziona e che è "provata"; la prova usava un finto che non poteva vedere il guasto.
  Perché ALTO: la correzione di un rilievo del giro 2 non lo chiude, il passo fallisce nel 100% dei casi con un
  Verilator vero, e il piano scrive come verificato ciò che non lo è (regola "Verifica" di CLAUDE.md). Perché non
  CRITICO: 0 €, guasto rumoroso nei log, passo non da fare oggi (ultimo tag 5.054), fuori dal cammino critico, poche
  righe da cambiare.
- **C16 (BASSO)** = B5. Prova: cattura 004 (`riga 10: vb/bin/verilator`, `riga 11:
  /home/claude/strumenti/inst/bin/verilator`). L'uso scritto è con percorso assoluto: BASSO; si chiude con il rimedio
  di C13.

## Sezione 6. Prove

Diagramma delle strade e delle prove: `05-plan-eng-review-giro3.md`, Sezione 3 (7 strade, 4 gap). Prova da venerdì
alle 2 di notte: U5c parte 1 il giorno in cui esce Verilator 5.056, con l'opzione come è scritta: tutto a 126, e il
riassunto dice "uscita 0". Prova del QA ostile: un Verilator **vero** in un'altra cartella (non un finto). Prova di
caos: banco che legge un filo interno (G5). Mancano: le due prove proposte in `05` (Verilator vero; G5 su un filo e un
registro).

## Sezione 7. Prestazioni

Numeri del margine giusti (tre modi). Memoria: passo Q2g del convertitore invariato (giro 2). No issues found oltre
a C17 (che è di conto, non di velocità):
- **C17 (BASSO)** = B6. Prova: `PIANO-v4.md:591` "23-42 h con G5, U5c parte 2 e P2" senza la nota che la correzione del
  convertitore (r. 547: "da stimare e da chiedere a Mirco") non è contata.

## Sezione 8. Osservabilità

`log/versione.txt` è la cosa giusta da avere, ma con `verilator --version > file` senza `2>&1` resta vuoto proprio
quando il Verilator non parte (cattura 002: 0 byte, l'errore va a schermo). Parte di C13 (rimedio R21).

## Sezione 9. Rilascio

Nessuna migrazione; ritiro `git revert 8aa7aca`. Le ore di f2 per P3 sono ora in §7 e §9 (C12 del giro 2 chiuso).
- **C15 (BASSO)** = B4. Prova: R11 del giro 2 ("approvato (auto, da rivedere)", `03-plan-eng-review-giro2.md`, Decision
  ledger) chiedeva anche la prova del convertitore sui chip candidati di U5 dentro U5c parte 1; `PIANO-v4.md:478` non
  la ha, e `revisore-esterno.md` (giro 2) non dice perché. Rischio di rilascio: P3 su un banco di U5 il cui chip non è
  mai passato dal convertitore.

## Sezione 10. Traiettoria

Debito nuovo: G5 senza il modo di leggere i fili (C14) è debito di conoscenza che si paga nella 5b. Reversibilità
5/5 (testo e 3 righe). Fra 12 mesi un ingegnere nuovo, leggendo "provato con un `verilator` finto", si fiderebbe
dell'opzione: è il danno di C13 sul lungo periodo.

## Sezione 11. Design e UX

SKIPPED (no UI scope).

## Rilievi CEO (con prova e voto)

| ID | Voto | Prova | Rimedio raccomandato (deciso da Claude, da rivedere) |
|---|---|---|---|
| C13 | ALTO | `bin/verilator` r. 219; `environment.rst` r. 78-82; cattura 002 (uscita 126, `versione.txt` 0 byte); cattura 001 (il finto passa) | nome che Verilator non legge (es. `FNX_VERILATOR_DIR`), cartella resa assoluta e controllata all'inizio di `esegui.sh`, `--version 2>&1`, prova con un Verilator vero; correggere PIANO r. 478 e RISULTATI-UVM r. 51-52 |
| C14 | MEDIO | `uart_core.sv:78`, `:242`; `FNX-IR.md:37-45` | scrivere in G5 come si leggono i fili (sonde del convertitore o altro), chi lo fa, e la stima o "da stimare" insieme alla correzione del convertitore |
| C15 | BASSO | R11 in `03` contro `PIANO-v4.md:478` | prova del convertitore sui chip candidati di U5 in U5c parte 1, o motivo scritto |
| C16 | BASSO | cattura 004 | chiuso dal rimedio di C13 (cartella assoluta una volta) |
| C17 | BASSO | `PIANO-v4.md:591` contro `:547` | nota nel totale della 5b: "più la correzione del convertitore, da stimare (§9 voce 10)" |

Corrispondenza con il rapporto eng: C13 = E12, C14 = E13, C15 = B4, C16 = B5, C17 = B6.
Correzioni del giro 2 (C8-C12): C8 giusta (MISURATO, dipendenza scritta) ma senza la prova dei chip di U5 (C15); C9
**non funziona** (C13); C10 giusta; C11 giusta (r. 21); C12 giusta (r. 634-635, 685). A1 esterno (segnali interni):
giusta nel cosa (G5), incompleta nel come (C14).

Totale CEO: **CRITICO 0, ALTO 1, MEDIO 1, BASSO 3.** Esito della skill per la regola del progetto: **NON PULITO**
(1 alto provato: C13).

## Voce esterna (Outside Voice)

Preflight: `codex_reviews` non impostato (abilitato per difetto); `codex` non installato → `CODEX_MODE: not_installed`.
Native fallback: serve un agente di tipo Plan con TaskStop e un timer; in questa istanza (lanciata da un'altra) lo
strumento Agent non c'è → "Outside voice unavailable: Plan agent type not offered; Codex not installed. Fix: lanciare il
revisore esterno dalla sessione principale. Continuing to planning decisions and Approval readiness.
(OUTSIDE_VOICE_UNAVAILABLE)". Per CLAUDE.md il revisore esterno (un'altra istanza di Claude con solo i file e la
domanda) **va lanciato dalla sessione principale**; senza, il lavoro non è finito. Registro (non salvato):
`{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"3cc9a6d"}`.

## TODO

HOLD SCOPE: nessun TODO (i rimedi sono riparazioni dello scope accettato). `TODOS.md` assente.

## Decision ledger

| ID e padrone | Contratto e prova | Attuale | Proposto | Stato | Approvazione esatta e scope |
|---|---|---|---|---|---|
| MODE (0E) | compito del chiamante | — | HOLD SCOPE | approvato | "modo HOLD SCOPE (deciso da Claude, da rivedere)" nel compito |
| R21 / C13 (Sez. 5, fase 5) | vedi tabella | `VERILATOR_BIN=<cartella>`, "provato con un finto" | nome non letto da Verilator, cartella assoluta, `2>&1`, prova con un Verilator vero, frasi corrette | approvato (auto, da rivedere) | `esegui.sh`, `prova1.sh`, PIANO r. 478, RISULTATI-UVM r. 51-52 |
| R22 / C14 (Sez. 1, 5b) | vedi tabella | G5 solo con la ricerca dei nomi | come si leggono i fili, chi, stima | approvato (auto, da rivedere) | solo testo della riga di G5; la parte nel convertitore non si avvia (lavoro nuovo: sì di Mirco, §9 voce 10) |
| R23 / C15 (Sez. 9, fase 5) | vedi tabella | prova dei chip di U5 assente | aggiunta, o motivo scritto | approvato (auto, da rivedere) | riga U5c parte 1 |
| R24 / C16 (Sez. 5) | vedi tabella | cartella relativa possibile | chiuso da R21 | approvato (auto, da rivedere) | `esegui.sh` |
| R25 / C17 (Sez. 7, 5b) | vedi tabella | totale senza nota | nota sul convertitore | approvato (auto, da rivedere) | riga Totale della 5b |

Nessuna scelta rientra nei casi 1-5 di "Autorizzazione" (nessuna spesa, nessun lavoro nuovo avviato, nessuna modifica
fuori dal progetto: i rimedi si scrivono nel piano e negli script). Approval readiness: PASS (MODE, R21-R25, ciascuna
con l'istruzione del compito o l'auto-decisione della sessione spawned; nessuna applicata da questa istanza).

## NOT in scope

- Scrivere le sonde di C14 o correggere il convertitore: lavoro del padrone del convertitore (N5), con il sì di Mirco
  già elencato in §9 voce 10.
- Far uscire `esegui.sh` con un codice diverso da 0 quando le compilazioni falliscono: preesistente (cattura 002
  `rc=0`; nessun `set -e` già prima del commit).
- Rimettere in discussione la decisione di Mirco del 19/12.

## What already exists

`mercato/uvm/` (script, opzione da correggere), `ambiente.sh`, `margine.*`, FNX-IR v1/v2 (la forma `out NOME %VALORE`
serve alle sonde di C14), `converti.py`/`converti2.py`, `guscio-slang/prova.py` (slang può estrarre i nomi gerarchici
letti dal banco), `svdpi.h`, xsim, AMI F2. Riusati; nessuna ricostruzione.

## Dream state delta

Con R21-R25 il piano arriva a "guscio portabile provato in xsim e in un simulatore a pagamento su un banco di U5" a 0 €
nella fase 5 e con un sì nella 5b, con U5c parte 1 pronta a girare il giorno del tag nuovo. Manca, rispetto all'ideale,
la prova su un banco che oggi non gira in Verilator (la UART), condizionata dal convertitore e da C14.

## Error & Rescue Registry

Righe di capacità della Sezione 2: 6 strade, 3 lacune (C13 strumento non parte, C16 versione sbagliata, C14 valore
sbagliato), ciascuna con padrone (thread della fase 5; per la parte del convertitore il thread N5) e verifica
richiesta (Verilator vero in un'altra cartella; cartella relativa; G5 su un filo e un registro).

## Failure Modes Registry

```
  CODEPATH            | FAILURE MODE                   | RESCUED? | TEST? | USER SEES?        | LOGGED?
  --------------------|--------------------------------|----------|-------|-------------------|--------
  U5c p.1, assoluta   | wrapper lancia la cartella:126 | N        | N     | uscita 126 nei log| S (script esce 0)
  U5c p.1, relativa   | due Verilator diversi          | N        | N     | Silent            | N   → CRITICAL GAP finché R24 non è scritto
  G5, filo            | valore preso dal posto sbagliato| N       | N     | Silent            | N   → CRITICAL GAP finché R22 non è scritto
  U5c p.2 converti    | memoria esaurita               | S        | S     | processo ucciso   | S
  P0 / P1 / P2        | come nel giro 2                | S        | S/N   | uscita 1 / errore | S
```
Conteggio: 2 critical gaps nel senso della skill (C16 BASSO e C14 MEDIO per il progetto: uso scritto assoluto; 5b con
ripiego). C13 non è "silenzioso" (si vede nei log), ma è il rilievo più serio: la correzione non funziona.

## Diagrammi prodotti

Architettura (Sezione 1), errori (Sezione 2), flusso di dati con ombre (Sezione 4), stato sognato (0C), sequenza nel
tempo (0I). Macchina a stati, rilascio e ritiro: non applicabili (documento e script; ritiro = `git revert`).
**Stale Diagram Audit:** `PIANO-v4.md`, gli script e `margine.*` non hanno diagrammi ASCII; nessuno da aggiornare.

## Implementation Tasks

`gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`. JSONL non scritto (vietato dal compito).

- [ ] **T13 (P1, umano: ~1 h / CC: ~10 min)** — `esegui.sh`, `prova1.sh`, PIANO r. 478, RISULTATI-UVM r. 51-52 — C13, C16
  - Files: `lab/rtl-fpga/mercato/uvm/esegui.sh`, `lab/rtl-fpga/mercato/uvm/prova1.sh`,
    `lab/rtl-fpga/mercato/uvm/RISULTATI-UVM.md`, `docs/rtl-fpga/PIANO-v4.md`
  - Verify: copia di `inst/` in un'altra cartella (Verilator vero): `versione.txt` non vuoto, nessuna `uscita 126`;
    cartella relativa: stesso Verilator alle righe 10 e 11
- [ ] **T14 (P2, ~20 min / ~5 min)** — PIANO-v4, riga di G5 — C14
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura contro `uart_core.sv` r. 78, 242 e `FNX-IR.md` §2
- [ ] **T15 (P3, ~10 min / ~2 min)** — PIANO-v4, U5c parte 1 e totale della 5b — C15, C17
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura

## Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | 8aa7aca corregge C8-C12; merge 3cc9a6d fuori|
  | Step 0               | HOLD SCOPE dal compito; nessuna scelta nuova |
  | Section 1  (Arch)    | 1 issue found (C14)                         |
  | Section 2  (Errors)  | 6 error paths mapped, 3 GAPS                |
  | Section 3  (Security)| 0 issues found, 0 High severity             |
  | Section 4  (Data/UX) | 4 edge cases mapped, 3 unhandled            |
  | Section 5  (Quality) | 2 issues found (C13, C16)                   |
  | Section 6  (Tests)   | Diagram produced (in 05), 4 gaps            |
  | Section 7  (Perf)    | 1 issue found (C17)                         |
  | Section 8  (Observ)  | 1 gap found (parte di C13)                  |
  | Section 9  (Deploy)  | 1 risk flagged (C15)                        |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 1           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 6 rows, 3 GAPS                              |
  | Failure modes        | 5 total, 2 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not installed; native unavailable     |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 5 (architettura, errori, dati, 0C, 0I)      |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 0                                           |
  | Reality rows         | 7/7 rows (PLAN_REALITY), 2 unverified       |
  +====================================================================+
```
Voto del progetto: **NON PULITO** (C 0, A 1, M 1, B 3).

## Unresolved Decisions

Nessuna (tutte auto-decise, da rivedere). Fuori dalle decisioni resta il revisore esterno, da lanciare dalla sessione
principale.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (non registrata: not persisted) | ISSUES OPEN | mode: HOLD_SCOPE, 5 issues (A 1, M 1, B 3), 2 critical gaps |
| Outside Review | codex (non installato) / Claude Plan (non offerto) | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (`05-plan-eng-review-giro3.md`, non registrata) | ISSUES OPEN | 5 issues (A 1, M 1, B 3), 2 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); native fallback unavailable (Agent assente);
  nessuna revisione esterna completata in questa istanza.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (registro non scritto: vietato dal compito). Per la regola
  del progetto l'esito è NON PULITO: 1 alto provato (C13).

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-ceo-review","timestamp":"2026-12-19T11:30:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"3cc9a6d"}'`

NO UNRESOLVED DECISIONS
