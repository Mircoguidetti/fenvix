# plan-eng-review, giro 2, del "Piano B UVM anticipato" in PIANO-v4 (commit 1b6e92e, 19/12/2026)

Bersaglio (fisso, nominato da chi ha chiesto la revisione): il commit `1b6e92e`, che corregge i rilievi del giro 1
(`01-plan-eng-review.md`, `02-plan-ceo-review.md`, `revisore-esterno.md`) in `docs/rtl-fpga/PIANO-v4.md` (§2, §3, §4,
fase 5, fase 5b, §7, §9), `docs/rtl-fpga/mercato/MERCATO.md` e `lab/rtl-fpga/piano-b-uvm/`. Diff:
`git diff 2dbad82 1b6e92e -- docs/rtl-fpga/PIANO-v4.md docs/rtl-fpga/mercato lab/rtl-fpga/piano-b-uvm`. Dopo
`1b6e92e` il ramo ha solo un merge (`61bd6b0`) che non tocca questi file (`git diff 1b6e92e HEAD` su di essi: vuoto).
Domanda: le correzioni sono giuste e complete, il resto del piano non le contraddice, i numeri tornano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programma, rifatto oggi in `/tmp/gp2/`, copia da `git archive 1b6e92e`):** `margine.py` e
  `margine.awk` danno uscite identiche fra loro e ai file salvati `risultato_margine.txt` e
  `risultato_margine_awk.txt` (tre `diff` vuoti). Terzo modo, con `bc`: 4 × 0,8064 / 1,0855 × 1,22 = 3,6253 €;
  8 h = 7,2505 €; tetto × 1,65 = 5,9817 e 11,9634 €; 5b 17-30 h = 2,125-3,75 g e 8,63-15,23 g al ritmo della fase 2;
  fase 5 74-121 h = 9,25-15,125 g, 13,5 − 15,125 = −1,625; rimedio 106 e 102,67 h. Tutti i numeri del piano
  (r. 499-504, 535, 574-576, 619, 667) tornano. Il giro 1 scriveva "tetto 5,99": il piano dice 5,98, che è giusto.
  Prezzo 0,8064 $/h in `lab/rtl-fpga/dati/listino-14-12/prezzi_price_list_api.csv` r. 3 (MISURATO), cambio e IVA in
  `piano-v4/costi_v4.py` r. 18, regola del tetto r. 12-13.
- **Verificato (dati, due modi):** in `mercato/dati/gruppi-per-azienda.csv` C1 = 83 su 280; 81 con UVM, 21 con
  simulatore a pagamento, 19 con tutti e due; A+B = 18 (Python e awk, stessi numeri). La frase nuova del piano
  (r. 520-521) è giusta.
- **Verificato (comando):** OpenTitan UART al commit della prova: `negedge rst_ni` 9 + 1 + 2 + 2 = 14 volte
  (`grep -c` su `hw/ip/uart/rtl/*.sv`). Ultimo tag di Verilator oggi: `v5.054` (`git ls-remote --tags`), quindi U5c
  parte 1 oggi non si rifà (come dice la riga).
- **Verificato (esperimento):** `prova1.sh` r. 5 ed `esegui.sh` r. 8 fanno `source /home/claude/strumenti/ambiente.sh`,
  che mette `/home/claude/strumenti/inst/bin` (Verilator 5.054) davanti al `PATH`: un Verilator messo prima nel
  `PATH` da chi lancia lo script viene scavalcato (prova sotto, rilievo E9).
- **Verificato (esperimento, 0 €):** il convertitore v2 (`n5-clock/fnxir2/converti2.py verilog --top uart ...
  --clock clk_i=2`) sui 49 file RTL della UART di OpenTitan **non arriva in fondo**: ucciso dal kernel per memoria
  dopo 497 s (macchina da 15 GB). `circt-verilog --ir-hw` sugli stessi file passa in meno di 1 s; il passo che esplode
  è `converti.py` r. 154-156 (`--mlir-print-ir-before-all --mlir-print-ir-module-scope`, uscita tenuta tutta in
  memoria): scritto su disco, 1,16 GB e 271 copie del modulo in 240 s, non finito (rilievo E10). Nota: questa prova ha
  superato il limite dell'80% della memoria della sessione (il processo ucciso era mio; nessun altro processo toccato).
- **Verificato (fonti, oggi):** AMD UG973 "Feature Availability by Subscription Tier": XSIM Basic "Limited (50 K
  instance max)", "The features not listed below are available in all tiers without restriction", UVM e DPI non
  nominati. Guida AWS F2 "RTL Simulation Guide for HDK Design Flow": "Compile and run using XSIM by default", "This
  developer AMI comes with pre-installed Vivado tools and license"; non dice su quali tipi di istanza vale la licenza.
- **Verificato (lettura):** FNX-IR v2 r. 36-38 accetta il reset attivo basso nella forma `negedge porta`; §4 r. 85-98
  ferma altre forme; §5 r. 104-136 dà le regole del guscio per il reset (fermate: "senza fermata il modello sbaglia").
  `PROGETTO-n5.md` r. 179: "Il guscio vero si costruisce nella fase 5" (rilievo E11).
- **NON verificato:** che i banchi pubblici di U5 (ancora da scegliere) passino il convertitore: E10 lo prova solo per la
  UART. Che il guscio dia gli stessi tempi in xsim, VCS, Xcelium o Questa (si prova con P2/P3). Che la licenza
  dell'AMI valga su m7i (fonte muta). Le ore restano STIMATE da chi ha scritto il piano.

## Skill e modo

- gstack `plan-eng-review` 1.0.0 (`~/.claude/skills/gstack`, non modificata), letta per intero (`SKILL.md`,
  `sections/preamble.md`, `sections/review-sections.md` r. 1-1789). `gstack-skill-start` con
  `GSTACK_SESSION_KIND=spawned`: `SKILL_START_PROTO: 1`, `TELEMETRY: off`, `SESSION_KIND: spawned`; blocco
  "spawned-session" seguito: nessuna AskUserQuestion, a ogni domanda la raccomandazione, segnata "deciso da Claude, da
  rivedere"; nessun consenso dato, nessuna configurazione cambiata, nessun controllo degli aggiornamenti.
- Scope gate: eccezione 2 (bersaglio nominato: commit e file). Tipo: piano (B).
- Brain context: `product` e `recent-decisions` vuoti. Design doc: "No design doc found"; CEO plan: "No CEO plan
  found". Offerta di `/office-hours` saltata (sessione spawned). Aside: `NEEDS_ASIDE`; usati WebSearch e WebFetch, query
  senza nomi del progetto.
- Learnings: `CROSS_PROJECT: unset`; la domanda cambierebbe la configurazione di gstack: non fatta (il compito vieta
  altre scritture; deciso da Claude, da rivedere). `gstack-learnings-search`: nessun learning.
- Storia: `git log -- PIANO-v4.md lab/rtl-fpga/piano-b-uvm` → `1b6e92e`, `2dbad82`, `95f13e0`...; nessun revert.
  `gstack-decision-search --scope branch`: vuoto. `gstack-review-read`: `NO_REVIEWS`. `TODOS.md`: assente.
- File scritti: solo questo rapporto. Test Plan, compiti JSONL, registro delle revisioni e learnings di gstack **non
  salvati** (il compito vieta altri file): strada "Report-back outcome" della skill; il comando del registro è in fondo.

## Scope Challenge

**A. Cosa c'è già.** Le correzioni riusano tutto quello del giro 1: `mercato/uvm/` (script del banco), `guscio-slang/
prova.py`, `svdpi.h`, xsim (UG900), l'AMI F2 con XSIM, `converti2.py` e il contratto FNX-IR v2 di N5. Nessuna
ricostruzione. **Minimo:** le correzioni sono testo e conti; nessun lavoro da rimandare. **Complessità:** file cambiati
dal commit 7 (`PIANO-v4.md`, `MERCATO.md`, `margine.py`, `margine.awk`, `margine.dati`, due uscite), classi nuove 0:
sotto 8 file, la parte B (domande di struttura) non scatta. **Ricerca:** nessun modello architetturale nuovo rispetto
al giro 1 (le fonti di P2 sono rilette sopra) **[Layer 1]**.

**Righe di realtà** (`gstack-plan-reality rows --phase eng`, livello 1):

| Premessa | Ricevuta | Esito |
|---|---|---|
| C1 = 83: 81 UVM, 21 simulatore a pagamento | `gruppi-per-azienda.csv`, conto in Python e awk | vero |
| UART: 14 `negedge rst_ni` | `grep -c` su `hw/ip/uart/rtl/` | vero |
| FNX-IR v2 accetta `negedge porta` | `contratti/FNX-IR-v2.md:36` | vero |
| "U5c parte 1: `prepara.sh` ed `esegui.sh` così come sono, con un Verilator compilato a parte" | `prova1.sh:5`, `esegui.sh:8`, esperimento in `/tmp/gp2/vnuovo` | falso: lo script usa sempre 5.054 (E9) |
| ultimo tag di Verilator = ancora 5.054 | `git ls-remote --tags` | vero oggi |
| U5c parte 2: "conversione con FNX-IR v2, guscio, P0 e P1", 2-4 h; "NON VERIFICATO" che OpenTitan passi | `converti2.py` sulla UART: ucciso per memoria dopo 497 s | falso che sia non verificabile; oggi non passa (E10) |
| il guscio della UART è un guscio come G1-G4 | `PROGETTO-n5.md:179`, `FNX-IR-v2.md:122-136`, `PIANO-v4.md:455` | manca chi scrive le regole del reset nel guscio (E11) |
| UG973: XSIM Basic 50 K istanze; funzioni non elencate in tutti i livelli | UG973, letta oggi | vero, RIPORTATO |
| AMI F2: XSIM di serie, "pre-installed Vivado tools and license" | guida F2, letta oggi | vero, RIPORTATO |
| P2 voce B 3,63-7,25 €, tetto 5,98-11,96 € | `margine.py` = `margine.awk` = `bc` | vero |
| 5b 17-30 h, 2,1-3,8 g, 8,6-15,2 g | idem | vero |
| §1: solo le aggiunte del 17/12 hanno voci fuori dal tetto | `PIANO-v4.md:21` contro `:617-620` | incompleto (B1) |

- `REALITY: premise-table finding 12 premesse; 3 false o incomplete (E9, E10, E11), 1 incompleta (B1); unverified=2 (banchi di U5 nel convertitore; licenza dell'AMI su m7i) docs/rtl-fpga/PIANO-v4.md:477`
- `REALITY: already-done pass nessun commit dopo 1b6e92e sui file del piano (61bd6b0 è un merge su altri file); nessun git fetch, come chiesto docs/rtl-fpga/PIANO-v4.md:537`
- `REALITY: surface-check finding prova1.sh forza Verilator 5.054 con ambiente.sh: "così come sono" con un altro Verilator non regge (E9) lab/rtl-fpga/mercato/uvm/prova1.sh:5`
- `REALITY: binding-decisions pass decisione di Mirco del 19/12 (anticipare) e ordine UVM poi cocotb (17/12) rispettati; P2 e U5c parte 2 nella 5b fuori dal margine docs/rtl-fpga/PIANO-v4.md:515`
- `REALITY: numbers pass margine.py, margine.awk e bc danno gli stessi numeri; C1 81/21/19 ricontato lab/rtl-fpga/piano-b-uvm/risultato_margine.txt:5`
- `REALITY: deferred-asks pass nessuna issue collegata; i rimedi R1-R8 del giro 1 sono applicati, R9 solo in parte (B3) docs/rtl-fpga/PIANO-v4.md:479`
- `REALITY: pr-count pass nessuna PR: lavoro di documento sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:76`
- `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=2 verdict=complete` (`gstack-plan-reality check --phase eng` su questo file)

**C. Rilievi dello Scope Challenge:** quelli sopra, trattati nelle sezioni. **Esito: scope accepted as-is**
(MODE: FULL_REVIEW).

**Correzioni del giro 1, una per una (controllo di completezza):**

| Giro 1 | Correzione nel commit | Esito |
|---|---|---|
| E1/C1 (ALTO) banco UART dopo N5 | tabella 3 r. 77-78; U5c parte 2 r. 537-542; P3 prima su un banco di U5 r. 543-544 | giusta; ma la dipendenza non basta (E10, E11) |
| E2/C4/M1 Verilator del momento | U5c parte 1 con l'ultimo tag, senza cambiare `installa.sh` r. 477 | idea giusta, ma gli script la scavalcano (E9) |
| E3/C5 fonti di P2 | r. 527-536 | giusta (fonti rilette oggi) |
| E4/C6 costo P2 voce B | r. 535, 574, 619, 667 | giusta (3 modi) |
| E5/C2/B2 C1 "o" | r. 520-521 | giusta (ricontata) |
| C3 numero fuori dalla riga §2 | r. 522-524 | giusta |
| E6 due corse | U5c parte 1 e parte 2 | giusta |
| E7/C7 cosa P3 non verifica | r. 547-550 | giusta; costo non elencato in §7 (B2) |
| E8 ordine | r. 485 | giusta |
| B1 voce 8 | r. 655-656 | giusta |
| R9 prove di P0 e P1 | P0 anche su G0 (r. 478); P1 senza la prova a due casi | in parte (B3) |

## Sezione 1. Architettura

- **E10** **[INFORMATIONAL] (confidence: 9/10) (MEDIO) `PIANO-v4.md:537-542`, `:575` — U5c parte 2 aspetta "G4 e N5",
  ma oggi il convertitore non converte il chip della UART per memoria, non per il reset.** Il piano dice: "conversione
  con FNX-IR v2, guscio, P0 e P1. Se la conversione si ferma su altro (NON VERIFICATO: OpenTitan non è mai passato dal
  nostro convertitore), si scrive dove". La prova si poteva fare oggi a 0 € e l'ho fatta: `converti2.py verilog --top
  uart <49 file RTL> --clock clk_i=2` → ucciso per memoria dopo 497 s (15 GB); `circt-verilog --ir-hw --top=uart` sugli
  stessi file: uscita 0 in meno di 1 s (232 KB di MLIR). Il passo che esplode è `converti.py` r. 154-156, che chiede a
  `circt-verilog` il testo del modulo intero prima di ogni passo e lo tiene in memoria: su disco 1,16 GB e 271 copie in
  240 s, non finito. Quindi U5c parte 2 aspetta anche una correzione del convertitore (per esempio fermare la stampa al
  primo passo, che è il solo che il codice usa: `pezzi[1]`), lavoro che le 2-4 h non contano e che la tabella 3 (r. 77)
  non nomina. Il piano di riserva c'è già ("P3 usa solo un banco di U5"), quindi niente soldi a rischio: per questo
  MEDIO e non ALTO. Nota non provata: lo stesso passo vale per ogni chip che entra dalla strada Verilog, quindi anche
  per i chip dei banchi di U5. **Rimedio raccomandato (deciso da Claude, da rivedere):** nella riga U5c parte 2 e nella
  tabella 3 scrivere il risultato MISURATO (non passa, memoria, passo Q2g di `converti.py`) e la dipendenza da una
  correzione del convertitore (da stimare; lavoro del padrone del convertitore); togliere "NON VERIFICATO"; e
  aggiungere a U5c parte 1 (all'inizio della fase 5, 0 €) la prova del convertitore sui chip candidati di U5, così il
  limite si vede prima di scegliere i banchi.
- **E11** **[INFORMATIONAL] (confidence: 8/10) (MEDIO) `PIANO-v4.md:537-541`, `:455`, `:471-473` — nessuna riga mette nel
  guscio le regole del reset asincrono che FNX-IR v2 chiede.** FNX-IR v2 §5 (r. 122-136) elenca le fermate del guscio
  per il reset ("un reset che cambia più di una volta fra due tick attivi", "un reset attivo basso che scende prima del
  tick 0", ...) e dice "senza fermata il modello sbaglia"; `PROGETTO-n5.md` r. 179: "Il guscio vero si costruisce nella
  fase 5". Ma il guscio della fase 5 è scritto per chip a un clock senza reset asincrono (r. 455 "Vale solo per chip con
  un clock"; G1-G2 r. 471 "generatore del guscio dal FNX-IR"; G4 r. 473 prova sui 3 chip della fase 1), e U5c parte 2
  (2-4 h) dice solo "conversione con FNX-IR v2, guscio, P0 e P1". Il primo chip con reset asincrono che passa dal guscio
  è proprio la UART: senza quelle regole, un impulso di reset del banco UVM sparisce in silenzio (la `apply_reset` di
  OpenTitan, `clk_rst_if.sv` r. 279-305, mette il reset a un istante a caso fra due fronti). **Rimedio (deciso da
  Claude, da rivedere):** scrivere nella riga U5c parte 2 che il guscio deve avere le regole di FNX-IR v2 §5 per il
  reset, e stimarle (o dire che sono dentro le 2-4 h, con il motivo).

**Due forme (design-twice):** il commit non introduce un modulo o un'interfaccia nuova: una riga. **Bandierini rossi:**
nessuno nuovo; il bandierino 8 ("lista tenuta a mano") fra `margine.py` e `margine.dati` è voluto (secondo modo).

**Diagramma (dopo le correzioni, con i buchi di questo giro):**

```
 fase 5 (margine 13,5 g)                                                5b (fuori margine)
 U0 ── U5c p.1 ──► [ultimo tag Verilator] ──X── prova1.sh rimette 5.054 (E9)
 G0 ── P0(G0) ── G1-G2 (P1) ── G3 ── G4 (P0) ── U3..U5b ── prova finale ── P2 xsim ── K0..K2
                                                     │                        ▲ sì Mirco (A 0 €, B 3,63-7,25 €)
 N5 (thread suo, FNX-IR v2) ─────────────────────────┴──► U5c p.2: converti2 ──X── memoria (E10)
                                                                    └─ guscio con reset asincrono ──?── regole v2 §5 (E11)
                                                     P3 VCS/Xcelium/Questa: prima banco di U5, poi UART se U5c p.2 riesce
```

**Un guasto realistico per strada:** U5c parte 1 — lo script usa 5.054 e dà lo stesso esito: silenzioso (E9). U5c
parte 2 — il convertitore muore per memoria: visibile (processo ucciso), noto oggi (E10). Guscio della UART senza le
regole del reset — differenza silenziosa (E11). P2/P3 — come nel giro 1.

Disposizioni: E10 ed E11 rimedi raccomandati scelti (auto-decisione spawned, da rivedere; da applicare al piano dalla
sessione principale).

## Sezione 2. Qualità

- **E9** **[INFORMATIONAL] (confidence: 10/10) (MEDIO) `PIANO-v4.md:477` e `lab/rtl-fpga/mercato/uvm/prova1.sh:5` — "così
  come sono, con un Verilator compilato a parte" non si può: gli script rimettono Verilator 5.054.** `prova1.sh` r. 5 e
  `esegui.sh` r. 8 fanno `source /home/claude/strumenti/ambiente.sh`, che scrive
  `PATH="/home/claude/strumenti/inst/bin:...:$PATH"` (r. 1). Prova (oggi):
  ```
  prima: /tmp/gp2/vnuovo/bin/verilator
  dopo ambiente.sh (come in prova1.sh r. 5): /home/claude/strumenti/inst/bin/verilator
  Verilator 5.054 2026-11-01 rev v5.054
  ```
  I log (`log/obj_*.txt`) non scrivono la versione di Verilator, quindi chi lancia la prova con un Verilator nuovo
  rivede 29/26/3 e conclude, sbagliando, che anche il nuovo non compila: è il guasto del giro 1 (E2/M1) che torna in
  silenzio. **Rimedio (deciso da Claude, da rivedere):** la riga dice che `prova1.sh` ed `esegui.sh` prendono il
  Verilator da una variabile (per esempio `AMBIENTE=...`, con l'attuale come valore di partenza) e scrivono
  `verilator --version` nel log; è una modifica di 2 righe dentro le 1-2 h, ma "così come sono" va tolto.
- **B3** **[INFORMATIONAL] (confidence: 9/10) (BASSO) `PIANO-v4.md:479` — R9 del giro 1 applicato solo a metà.** R9
  ("approvato, da rivedere", `01-plan-eng-review.md`, Decision ledger) chiedeva P1 salvata come script con due casi
  (libreria solo `svdpi.h` → 0 simboli; libreria con `verilated.h` → più di 0) e P0 anche su un guscio vero. P0 su G0 c'è
  (r. 478); la riga di P1 non è cambiata nel diff e `revisore-esterno.md` non dice perché R9 non è applicato.
  **Rimedio:** aggiungere a P1 "prova con i due casi, salvata" o scrivere il motivo per non farlo.

Gestione degli errori: P0 e P1 come nel giro 1. Disposizioni: E9 e B3 rimedi raccomandati scelti (auto, da rivedere).

## Sezione 3. Prove

Framework: nessuna sezione `## Testing` in CLAUDE.md; prove in Python e script. Nessun framework nuovo proposto.

```
STRADE (piano dopo 1b6e92e)                              PROVE CHE LE PROTEGGONO
[+] U5c parte 1 (Verilator all'ultimo tag)
  ├── [★★  PROVATO] ultimo tag = 5.054 → non si rifà       git ls-remote (oggi)
  └── [GAP]         tag nuovo: lo script usa davvero quello? nessuna; oggi NO (E9)
[+] P0 su G0 e su G4
  ├── [★★★ PROVATO] $c, DPI-C standard, misto               guscio-slang/prova.py (giro 1)
  └── [GAP]         guscio vero di G0                        si fa con G0
[+] P1 solo svdpi.h
  └── [GAP]         prova salvata a due casi                 B3 (esperimento del giro 1 non salvato)
[+] U5c parte 2 (UART dopo N5)
  ├── [★★  PROVATO] reset `negedge porta` accettato in v2     n5-clock/fnxir2/test_forme.py (N5)
  ├── [GAP]         conversione della UART                   oggi muore per memoria (E10)
  └── [GAP]         regole del reset nel guscio              FNX-IR v2 §5, non assegnate (E11)
[+] P2 / P3
  └── [GAP] [→E2E] (headless) guscio + banco UVM in un altro simulatore: è la prova stessa, con il sì di Mirco

COPERTURA: 3/9 strade provate | QUALITÀ: ★★★ 1, ★★ 2 | GAP: 6 (1 E2E)
```

Prove da aggiungere (proposte, non costruite):
- U5c parte 1: `verilator --version` nel log. Value: protects=la prova usa il Verilator voluto; fails_when=ambiente.sh
  rimette 5.054; why_new=i log non hanno la versione; seam=none; no_claim=che il banco compili.
- U5c parte 1: conversione dei chip candidati di U5. Value: protects=i chip di U5 entrano nel convertitore; fails_when=
  il passo Q2g esaurisce la memoria; why_new=nessun chip multi-file SV provato; seam=none; no_claim=che il guscio giri.
- Regressione: nessun comportamento esistente cambia (testo del piano), nessuna prova di regressione obbligatoria.

**Test Plan (non salvato).** Branch: claude/agenti; Branch-Source: git-raw; Repo: Mircoguidetti/fenvix. Affected
Pages/Routes: nessuna. Key Interactions: P0 su ogni guscio; P1 su ogni libreria; U5c parte 1 con la versione nel log.
Edge Cases: tag nuovo di Verilator (Value sopra); chip multi-file nel convertitore (Value sopra). Critical Paths: guscio
+ banco UVM in xsim, poi in VCS/Xcelium/Questa, prima su un banco di U5. Tests to Retire: nessuno. Pending Decisions:
nessuna.

Disposizioni: le due prove sono raccomandazioni (auto, da rivedere), legate a E9 ed E10.

## Sezione 4. Prestazioni

Numeri rifatti in tre modi (sopra): tutti giusti. Il commit sposta 2-4 h (U5c parte 2) nella 5b, fuori dal margine:
il margine della fase 5 non cambia rispetto al giro 1 (4,25 g nel caso basso, −1,62 g nel caso alto senza rimedio,
0,25-0,67 g con il rimedio). Memoria: E10 è anche un rilievo di prestazioni (passo Q2g: 1,16 GB di testo in 240 s,
oltre 15 GB tenuti in memoria). Nessun altro rilievo.

- **B1** **[INFORMATIONAL] (confidence: 9/10) (BASSO) `PIANO-v4.md:21` — §1 dice che solo "le aggiunte del 17/12 hanno voci
  a pagamento fuori da questo tetto"**; dal commit anche P2 voce B del 19/12 è fuori dal tetto (r. 617-620). Il
  riassunto non è più completo. **Rimedio:** "Le aggiunte del 17/12 e del 19/12".
- **B2** **[INFORMATIONAL] (confidence: 8/10) (BASSO) `PIANO-v4.md:547-550` contro `:617-620` e `:666-668` — le ore di f2
  per far girare P3 sull'host di una f2** ("ore di f2 a pagamento, da stimare con P3, sì di Mirco") non sono nell'elenco
  "fuori da questa tabella" della §7 né nella §9 voce 10. **Rimedio:** aggiungerle ai due elenchi come "non stimate".

Disposizioni: B1 e B2 rimedi raccomandati scelti (auto, da rivedere).

## Riepilogo dei rilievi

| ID | Voto | Dove | In breve |
|---|---|---|---|
| E9 | MEDIO | PIANO r. 477; `prova1.sh` r. 5; `esegui.sh` r. 8 | "così come sono" con un altro Verilator: gli script rimettono 5.054, in silenzio |
| E10 | MEDIO | PIANO r. 537-542, 575, 77 | il convertitore muore per memoria sulla UART (MISURATO oggi): dipendenza non scritta, "NON VERIFICATO" verificabile |
| E11 | MEDIO | PIANO r. 537-541, 455, 471-473; FNX-IR v2 §5; PROGETTO-n5 r. 179 | regole del reset asincrono nel guscio non assegnate a nessuna riga |
| B1 | BASSO | PIANO r. 21 | §1 nomina solo le aggiunte del 17/12 fuori dal tetto |
| B2 | BASSO | PIANO r. 547-550, 617-620, 666-668 | ore di f2 per P3 sull'host non elencate |
| B3 | BASSO | PIANO r. 479 | R9 del giro 1 (prova di P1 a due casi) non applicato e non motivato |

Totale: **CRITICO 0, ALTO 0, MEDIO 3, BASSO 3.** Esito della skill secondo la regola del progetto: **PULITO** (0
critici e 0 alti provati); i 3 medi e i 3 bassi si correggono o si scrivono con il motivo, e la correzione ripassa da un
revisore nuovo.

## Voce esterna (Outside Voice)

Preflight: `codex_reviews` = `enabled`; `codex` non installato → `CODEX_MODE: not_installed`. Strada della skill:
Native fallback con agente di tipo Plan, TaskStop e timer in sottofondo. In questa istanza lo strumento Agent non c'è:
"Outside voice unavailable: Plan agent type not offered (Agent assente in questa istanza lanciata da un'altra); Codex
not installed. Fix: lanciare il revisore esterno dalla sessione principale. Continuing to planning decisions and
Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)". La regola di CLAUDE.md chiede comunque un'altra istanza di Claude con
solo i file e la domanda: **va lanciata dalla sessione principale**. Registro (non salvato):
`{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"61bd6b0"}`.
Tensione fra modelli: saltata.

## Decisioni finali

**TODOS.md:** assente nel repo; nessun TODO proposto (i rimedi sono correzioni del piano).

## Decision ledger

Sessione spawned: ogni scelta prende l'opzione raccomandata, "deciso da Claude, da rivedere". Nessuna rientra nei casi
1-5 di "Autorizzazione" di CLAUDE.md: la correzione del convertitore (E10) e la stima delle regole del reset (E11) si
**scrivono** nel piano, non si avviano.

| ID | Rilievo | Opzioni | Scelta | Stato |
|---|---|---|---|---|
| R10 | E9 | A) variabile per l'ambiente + versione nel log, togliere "così come sono" (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R11 | E10 | A) scrivere il risultato MISURATO, la dipendenza da una correzione del convertitore e la prova dei chip di U5 in U5c parte 1 (raccomandata); B) lasciare "NON VERIFICATO" | A | approvato (auto, da rivedere) |
| R12 | E11 | A) scrivere che il guscio della UART ha le regole di FNX-IR v2 §5 e stimarle (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R13 | B1 | A) "17/12 e 19/12" in §1 (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R14 | B2 | A) ore di f2 di P3 nei due elenchi, "non stimate" (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R15 | B3 | A) prova di P1 a due casi nella riga, o il motivo per non farla (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |

Approval readiness: PASS (R10-R15, ciascuna con l'auto-decisione della sessione spawned; nessuna applicata al piano
da questa istanza: il compito vieta di modificare il piano).

## NOT in scope

- Correggere il convertitore (passo Q2g): lavoro del padrone del convertitore, da stimare; qui solo il rilievo.
- Scegliere i banchi di U5: resta alla fase 5.
- Rimettere in discussione la decisione di Mirco del 19/12.

## What already exists

`mercato/uvm/` (script), `guscio-slang/prova.py`, `vltstd/svdpi.h`, xsim (UG900), l'AMI F2 con XSIM, `converti2.py` e
FNX-IR v2 (N5), il guscio di prova di N5 (`lab/rtl-fpga/n5-clock/guscio/`), `margine.*`. Riusati; nessuna
ricostruzione.

## Failure modes

| Strada | Guasto realistico | Prova o gestione | Silenzioso? |
|---|---|---|---|
| U5c parte 1 | lo script usa 5.054 invece del tag nuovo | nessuna (E9) | sì, ma con rimedio scritto (versione nel log) |
| U5c parte 2 | convertitore ucciso per memoria | il processo muore | no |
| guscio della UART | impulso di reset fra due fronti perso | regole di FNX-IR v2 §5, non assegnate (E11) | sì, se le regole mancano |
| P2 voce A | sopra 50 K istanze in BASIC | da contare in P2 | no |
| P1 | libreria con simboli di Verilator | `nm -D --undefined-only` | no |

Lacune critiche secondo la skill (nessuna prova, nessuna gestione e silenzioso): **2** (U5c parte 1 con la
versione sbagliata, E9; impulso di reset perso nel guscio della UART, E11). Sono lacune del piano come è scritto oggi,
con rimedio approvato (auto) R10 e R12; nel voto del progetto restano MEDIE, perché stanno in una prova da 1-2 h e
nella 5b, fuori dal cammino critico e senza spesa.

## Parallelizzazione

Sequential implementation, no parallelization opportunity (un thread della fase 5; la correzione del convertitore,
se Mirco la approva, è del padrone del convertitore e non tocca i file della fase 5).

## Implementation Tasks

`gstack-tasks prior --phase eng-review`: `PRIOR_TASKS: none`. JSONL non scritto (vietato dal compito).

- [ ] **T7 (P2, umano: ~20 min / CC: ~5 min)** — PIANO-v4, U5c parte 1 — togliere "così come sono", ambiente da
  variabile, versione nel log, prova del convertitore sui chip di U5
  - Surfaced by: Sezione 2 — E9; Sezione 1 — E10
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: con un `verilator` finto davanti al `PATH`, lo script stampa quella versione
- [ ] **T8 (P2, ~20 min / ~5 min)** — PIANO-v4, U5c parte 2 e tabella 3 — risultato MISURATO del convertitore,
  dipendenza da una sua correzione, regole del reset di FNX-IR v2 §5 nel guscio con stima — E10, E11
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: `converti2.py` sulla UART esce con 0 o con un messaggio, dopo la correzione
- [ ] **T9 (P3, ~10 min / ~2 min)** — PIANO-v4 §1, §7, §9, riga P1 — B1, B2, B3
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura

## Unresolved decisions

Nessuna decisione aperta in questa revisione (tutte auto-decise, da rivedere). Resta aperto, fuori dalle decisioni: il
revisore esterno (da lanciare dalla sessione principale).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (vedi riga `PLAN_REALITY` sotto), 2 unverified premises
- Architecture Review: 2 issues found (E10, E11)
- Code Quality Review: 2 issues found (E9, B3)
- Test Review: diagram produced, 6 gaps identified
- Performance Review: 2 issues found (B1, B2)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 2 critical gaps flagged (E9, E11; con rimedio proposto)
- Unresolved decisions: 0 in this review
- Outside voice: codex not installed; native fallback unavailable (Agent/Plan non offerto) — da lanciare dalla sessione principale
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)
- Esito per la regola del progetto: PULITO (C 0, A 0, M 3, B 3)

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 registrate (giro 2 in `04-plan-ceo-review-giro2.md`, non registrato) | — | — |
| Outside Review | codex (non installato) / Claude Plan (non offerto) | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvata nel registro: not persisted) | ISSUES OPEN | 6 issues (M 3, B 3), 2 critical gaps (E9, E11) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato); native fallback unavailable (Agent assente);
  nessuna revisione esterna completata in questa istanza.
- **VERDICT:** nessuna revisione CLEAR nel registro di gstack (registro non scritto: vietato dal compito); eng review
  required. Per la regola del progetto (0 critici, 0 alti) l'esito è PULITO, con 6 rilievi medi e bassi da correggere.

PERSIST: `~/.claude/skills/gstack/bin/gstack-review-log '{"skill":"plan-eng-review","timestamp":"2026-12-19T10:40:00Z","status":"issues_open","unresolved":0,"critical_gaps":2,"issues_found":6,"mode":"FULL_REVIEW","commit":"61bd6b0"}'`

NO UNRESOLVED DECISIONS
