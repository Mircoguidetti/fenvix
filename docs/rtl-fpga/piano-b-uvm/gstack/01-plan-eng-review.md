# plan-eng-review del "Piano B UVM anticipato" in PIANO-v4 (commit 2dbad82, 19/12/2026)

Bersaglio (fisso, nominato da chi ha chiesto la revisione): il commit `2dbad82`, che aggiorna
`docs/rtl-fpga/PIANO-v4.md` (sezioni 2, 3, 4, fase 5, fase 5b, sezione 9 voce 10) con P0, P1, U5c, P2, P3, e i file
`lab/rtl-fpga/piano-b-uvm/` (margine in due modi); più i ritocchi di riferimento in `mercato/MERCATO.md` e
`mercato/uvm/RISULTATI-UVM.md`. Decisione di partenza (di Mirco, 19/12/2026, "Sì, anticiparlo"): il guscio
SystemVerilog con DPI-C si prepara da subito anche per il simulatore a pagamento del cliente. Questa revisione non
la rimette in discussione: controlla dipendenze, ore, margine, prove e piani B.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (programma, rifatto oggi su una copia in `/tmp/gp1/`):** `piano-b-uvm/margine.py` e `margine.awk`
  danno uscite identiche fra loro e ai file salvati `risultato_margine.txt` e `risultato_margine_awk.txt` (`diff`
  vuoto); `ordine-uvm/margine.py` e `margine.awk` idem. I due gruppi di conti si attaccano: 71-115 h "già nel piano"
  (nuovo file) = 71-115 h "nuovo" (vecchio file); 71+3 = 74, 115+6 = 121; 74/8 = 9,25, 121/8 = 15,12;
  13,5 − 15,12 = −1,62; rimedio 121 − (5 + 20/2) = 106 h = 13,25 g (margine 0,25), 121 − (5 + 20·2/3) = 102,67 h =
  12,83 g (margine 0,67); 5b con P2 15-26 h = 1,88-3,25 g; ritmo 33,5/66: 37,56-61,42 g e 7,61-13,20 g. Il totale della
  tabella della fase 5 (78-131 h; 68-111 h sul modello C++) = 75-125 + 3-6 e 65-105 + 3-6.
- **Verificato (programma):** P0. `pyslang==9.1.0` installato con `--only-binary :all:` in `/tmp/gp1/venv-slang`;
  `prova.py solo_verilator.sv standard.sv misto.sv` esce con 1 e l'uscita è identica a `guscio-slang/uscita.txt`.
- **Verificato (esperimento):** P1. Con lo `svdpi.h` di Verilator 5.054 (`vltstd/svdpi.h`): una libreria DPI che usa
  solo `svdpi.h` ha 0 simboli indefiniti di Verilator in `nm -D --undefined-only` (resta solo `svGetScope`, standard);
  la stessa funzione che usa `verilated.h` ne ha 5 (`VerilatedContext::VerilatedContext()`, `Verilated::t_s`, ...).
  La prova di P1 distingue i due casi. (Con il codice di Verilator compilato dentro la libreria resta comunque 1 simbolo
  debole `TLS init function for Verilated::t_s`: la prova lo vede ancora.)
- **Verificato (esperimento):** il convertitore FNX-IR v0 (`fase1/fnxir/converti.py`) rifiuta un registro con reset
  asincrono attivo basso (`posedge clk or negedge rst_n`): "reset asincrono non preso direttamente da un ingresso di 1
  bit (attivo basso, ...): non supportato in v0", uscita 2; lo stesso registro con reset attivo alto passa (uscita 0).
  La UART di OpenTitan al commit della prova (`/home/claude/uvmprova/ot`, scaricato il 18/12) ha `negedge rst_ni` in
  `uart_core.sv` (9 volte), `uart_rx.sv` (2), `uart_tx.sv` (2), `uart_reg_top.sv` (1).
- **Verificato (rete):** da questa macchina `www.amd.com`, `account.amd.com`, `download.amd.com`, `www.xilinx.com` e
  `docs.amd.com` danno 403 dal proxy ("this session's network settings don't allow this host"): la rete verso AMD è
  chiusa, come dice il piano.
- **Verificato (fonti, lette oggi con WebFetch):** AMD UG900 2025.2, pagina UVM: "By default, Vivado simulator
  supports UVM version 1.2", in xsim da solo con `-L uvm`; pagina `-sv_lib`: "The xelab command references the shared
  library through the switch -sv_lib". Pagina delle licenze di Vivado: BASIC "Cost: $0", "Annual License (requires
  free renewal)", Simulation "Limited Features", Windows e Linux spuntati. AMD UG973 (Feature Availability by
  Subscription Tier): "XSIM Simulation: Limited (50 K instance max)" per Basic; "Features not listed are available in
  all tiers without restriction" (UVM e DPI non sono nella tabella). Guida AWS F2 "RTL Simulation Guide for HDK
  Design Flow": "supports RTL-level simulation using Vivado XSIM, Synopsys VCS or Siemens Questa"; "Compile and run
  using XSIM by default"; l'AMI di sviluppo "comes with pre-installed Vivado tools and license". Forum Altair 66837:
  "DSim Free Individual License is supported until September 1, 2026".
- **Verificato (dati):** in `lab/rtl-fpga/mercato/dati/gruppi-per-azienda.csv` il gruppo C1 ha 83 aziende: 19 con
  UVM e simulatore a pagamento, 62 solo UVM, 2 solo simulatore a pagamento (contato in awk e in Python: stessi
  numeri).
- **NON verificato:** che il guscio dia gli stessi tempi al fronte (G3) in VCS, Xcelium o Questa come in Verilator
  (l'ordine delle chiamate DPI nello stesso istante può cambiare fra simulatori): si prova solo con P2/P3. Che il
  Vivado BASIC per Linux stia nel disco di questa macchina (52 GB liberi): dimensione dell'installazione non letta
  (sito AMD chiuso). Che la licenza dell'AMI AWS valga su m7i (la prova di licenza del 19/12 non ha ancora
  `RISULTATI.md`). Le ore (1-2 h, 4-8 h) sono STIMATE da chi ha scritto il piano: giudicate, non misurate.

## Skill e modo

- gstack `plan-eng-review` 1.0.0 (in `~/.claude/skills/gstack`, non modificata). `gstack-skill-start` eseguito con
  `GSTACK_SESSION_KIND=spawned` (sessione lanciata da un'altra): SKILL_START_PROTO 1, TELEMETRY off, nessun controllo
  degli aggiornamenti; blocco "spawned-session" seguito: nessuna AskUserQuestion, a ogni domanda la raccomandazione,
  segnata "deciso da Claude, da rivedere"; nessun consenso dato, nessuna configurazione cambiata.
- Scope gate: eccezione 2 (bersaglio nominato: il commit e il file). Tipo: piano (B).
- Brain context: digest `product` e `recent-decisions` vuoti (freddi). Design doc: "No design doc found"; CEO plan:
  "No CEO plan found". Offerta di `/office-hours`: saltata (sessione spawned, come dice la skill).
- Learnings: `CROSS_PROJECT: unset`; la domanda (abilitare la ricerca fra progetti) cambierebbe la configurazione di
  gstack: non fatta, perché il compito vieta di modificare altro (deciso da Claude, da rivedere). Ricerca nel progetto:
  nessun learning.
- Ricerca web: Aside non installato (`NEEDS_ASIDE`); usati WebSearch e WebFetch, query senza nomi del progetto.
- Storia: `git log --oneline -3 -- docs/rtl-fpga/PIANO-v4.md` → `2dbad82`, `95f13e0`, `d2d7dd1`; nessun revert
  (`--grep=revert` vuoto). Il ramo remoto locale `origin/claude/agenti` è `2dbad82` (nessun `git fetch`, come chiesto).
- File scritti: solo questo rapporto. Il Test Plan, il file dei compiti JSONL e il registro delle revisioni di gstack
  (`gstack-review-log`) non sono salvati: il compito vieta altri file. Sono riportati qui sotto come **non salvati**
  (strada "Report-back" della skill); il comando del registro è in fondo al rapporto finale per chi lo vuole lanciare.

## Scope Challenge

**A. Cosa c'è già (riuso).** `mercato/uvm/prepara.sh`, `esegui.sh`, `prova1.sh` (U5c li riusa così come sono);
`mercato/guscio-slang/prova.py` (P0 lo riusa); `svdpi.h` dello standard, già in Verilator (`vltstd/svdpi.h`); xsim con
UVM 1.2 e `-sv_lib` (UG900); l'AMI AWS con Vivado e XSIM, già usata dal piano per 5 + 10 h di simulazione con il kit AWS
(PIANO r. 342 e 369, `costi_v4.py` r. 8-10). Ricerca di pratica corrente: la libreria DPI-C che usa solo `svdpi.h` e
si carica con `-sv_lib` è la strada standard (UG900; MathWorks HDL Verifier genera componenti DPI-C "cross-platform"
per più simulatori) **[Layer 1]**: il piano non inventa niente qui.

**Minimo che ottiene lo scopo.** P0 (controllo del guscio) e P1 (lato C solo standard) costano 2-4 h e tolgono due
modi certi in cui il guscio non entrerebbe in un altro simulatore: sono il minimo giusto. U5c è un collaudo da 1-2 h.
P2 e P3 restano fuori dal margine e con un sì: giusto. Niente da rimandare.

**Complessità.** File del piano cambiati dal commit: 8 (3 documenti, 5 file nuovi di calcolo e uscite); classi o
servizi nuovi: 0. Sono 8 file, quindi la parte B scatta per conteggio; ma 4 dei 5 file nuovi sono dati e uscite di un
conto (`margine.dati`, due `risultato_*`) e non lavoro da costruire. Domanda di struttura `plan-eng-review-structure`
(sessione spawned: si prende la raccomandazione): **Original arrangement** (3 documenti + cartella `piano-b-uvm/` con
programma, secondo modo, dati e uscite) contro **Smaller arrangement** (stesso conto dentro `ordine-uvm/`, 2 file in
meno ma il conto del 17/12 cambierebbe dopo le sue revisioni). Raccomandazione e scelta: Original arrangement, perché
non tocca un conto già rivisto e la regola del progetto chiede programma e secondo modo salvati con i dati (deciso da
Claude, da rivedere). Nessun taglio di funzioni proposto. Registro di scope: `feature answers: nessuna (nessun taglio
proposto); structure: A (Original arrangement, auto-decisione spawned); accepted scope: P0, P1, U5c nella fase 5, P2
nella 5b, P3 a parte, come nel commit; pending remedies: E1-E8`.

**Esito dello Scope Challenge:** *scope accepted as-is* (MODE: FULL_REVIEW).

**Righe di realtà** (`gstack-plan-reality rows --phase eng`, righe di livello 1; nessuna di livello 2 per questo
bersaglio, che non tocca dipendenze di codice, database o prestazioni misurate):

| Premessa | Ricevuta | Esito |
|---|---|---|
| OpenTitan UART non compila con Verilator 5.054: 29, 26, 3 errori | `RISULTATI-UVM.md` tabella "Risultati"; rifatta da zero il 18/12 (stessi conteggi) | vero (MISURATO nel file; non rifatta oggi) |
| `$c` compila con Verilator, slang dà `unknown-sys-name`, `prova.py` esce con 1 | `guscio-slang/uscita.txt`; rifatta oggi: `diff` vuoto, uscita 1 | vero |
| P1: `nm -D --undefined-only` vede i simboli di Verilator | esperimento in `/tmp/gp1/p1`: 0 contro 5 | vero |
| xsim: UVM 1.2 di serie, `-sv_lib` | UG900 (letto oggi) | vero, RIPORTATO |
| Vivado BASIC 0 $, rinnovo annuale gratuito, simulazione "Limited Features" | pagina delle licenze AMD (letta oggi) | vero, RIPORTATO; il limite è scritto in UG973: 50 K istanze (E3) |
| rete verso AMD chiusa | `curl` → 403 dal proxy su 5 nomi AMD | vero |
| Vivado AWS: "se la sua licenza comprende il simulatore (da leggere prima)" | guida F2 HDK: XSIM di serie, AMI con "Vivado tools and license"; PIANO r. 342, 369 | già risolto dalle fonti (E3) |
| DSim gratuito fino al 1/9/2026 | forum Altair 66837 | vero, RIPORTATO |
| C1 = "aziende con UVM e simulatore a pagamento", 83 | `gruppi-per-azienda.csv`: 19 con tutti e due, 62 solo UVM, 2 solo simulatore | falso nella forma (E5) |
| 18 aziende con Verilator | A 7 + B 11, `MERCATO.md` r. 43-45 | vero |
| U5c "si rifà dopo G4 con il guscio"; banco di U5c per P3 | FNX-IR §5 e prova del convertitore: reset attivo basso non supportato; UART usa `negedge rst_ni` | falso senza N5 (E1) |
| U5c "con il Verilator del momento" | `installa.sh` r. 47-48: v5.054 e hash fissati | il Verilator del momento è 5.054 (E2) |

- `REALITY: premise-table finding 12 premesse; 3 false o già risolte (E1, E3, E5), 1 fissata a 5.054 (E2); unverified=2 (tempi DPI in un simulatore a pagamento; licenza AMI su m7i) docs/rtl-fpga/PIANO-v4.md:476`
- `REALITY: already-done pass origin/claude/agenti = 2dbad82, nessun commit dopo; U5c ripete una misura già fatta due volte (E2) lab/rtl-fpga/mercato/uvm/RISULTATI-UVM.md:56`
- `REALITY: surface-check pass nm -D --undefined-only provato; prova.py provato; -sv_lib e -L uvm in UG900; installa.sh fissa v5.054 lab/rtl-fpga/installa.sh:47`
- `REALITY: binding-decisions pass decisione di Mirco del 19/12 rispettata; ordine UVM poi cocotb (17/12) rispettato: P2 nella 5b prima di K0, fuori dal margine docs/rtl-fpga/PIANO-v4.md:513`
- `REALITY: numbers finding margine rifatto in due modi, identico; C1 descritto come "UVM e simulatore a pagamento" ma è "o" (E5); costo di P2 voce B non scritto (E4) docs/rtl-fpga/PIANO-v4.md:518`
- `REALITY: deferred-asks pass nessuna issue; la decisione di Mirco chiede il guscio pronto per il simulatore del cliente: P0, P1 la coprono a 0 € docs/rtl-fpga/PIANO-v4.md:520`
- `REALITY: pr-count pass nessuna PR: lavoro di documento sul ramo claude/agenti, commit 2dbad82`

**C. Rilievi dello Scope Challenge.** Nessuno in più di quelli sotto (E1-E8 nascono dalle sezioni 1-4 e dalle righe
di realtà).

## Sezione 1. Architettura

Rilievi (formato della skill: gravità gstack, fiducia, file:riga; tra parentesi il voto del progetto):

- **E1** **[CRITICAL] (confidence: 9/10) (ALTO) `docs/rtl-fpga/PIANO-v4.md:76`, `:476`, `:528` — il banco di U5c non può
   girare sul motore: manca la dipendenza dal reset asincrono attivo basso (N5).** Il piano dice: r. 76 "U5c ... si
   rifà dopo G4 con il guscio"; r. 476 "se no, si scrive dove si ferma ed è il primo banco per la prova del Piano B
   (P2 o P3)"; r. 528 "P3, VCS, Xcelium o Questa, una volta, sul banco di U5c e su un banco di U5". Prova: FNX-IR §5
   (r. 128-129) mette fuori dal supporto v0 il "reset asincrono che non è direttamente una porta di ingresso di 1 bit
   attiva alta (attivo basso, ...)"; il convertitore, provato oggi su `always @(posedge clk or negedge rst_n)`, esce
   con 2 e il messaggio "attivo basso ... non supportato in v0", mentre lo stesso registro con reset attivo alto passa
   (uscita 0); la UART di OpenTitan usa `negedge rst_ni` in `uart_core.sv` (9), `uart_rx.sv` (2), `uart_tx.sv` (2),
   `uart_reg_top.sv` (1). Quindi con il motore di oggi il chip di quel banco non si converte, il guscio non esiste per
   lui, e né la ripetizione "con il guscio" né P2/P3 "sul banco di U5c" sono possibili. Il lavoro che lo toglie è N5
   ("più clock e reset asincrono", 8,5-11,5 g, sì di Mirco, sezione 9 voce 9 e sezione 11), che la tabella 3 (r. 77)
   non mette fra le dipendenze di P2 e P3. Danno concreto: P3 costa una licenza; la prima prova pagata fallirebbe sul
   suo primo banco per un motivo noto oggi. **Rimedio raccomandato (deciso da Claude, da rivedere):** nella tabella 3
   e nella riga di U5c scrivere che il banco di U5c entra sul guscio solo dopo il reset asincrono attivo basso (N5, o
   una voce più piccola del convertitore da stimare, con il sì di Mirco perché è lavoro nuovo); P3 fa la prima prova
   su un banco di U5 il cui chip passa il convertitore, e il banco di U5c solo dopo N5. Nota fuori dal diff: lo stesso
   limite pesa su U5 ("banchi UVM pubblici ... su chip con un clock", r. 475): il solo banco UVM pubblico provato finora
   (OpenTitan) ha il reset attivo basso; conviene scegliere i banchi di U5 anche con questo filtro (quanti altri lo
   abbiano non l'ho contato).
- **E3** **[INFORMATIONAL] (confidence: 9/10) (MEDIO) `PIANO-v4.md:524-527` — P2: due domande scritte come aperte hanno
   già la risposta nelle fonti.** Voce A: "simulazione a 'Limited Features': se UVM e DPI-C ci sono si legge come
   primo passo di P2". UG973 dice cosa è limitato: "XSIM Simulation: Limited (50 K instance max)" e "Features not
   listed are available in all tiers without restriction" (UVM e DPI non sono elencati). Voce B: "se la sua licenza
   comprende il simulatore (da leggere prima)". La guida AWS F2 dice "Compile and run using XSIM by default" e che
   l'AMI "comes with pre-installed Vivado tools and license"; il piano stesso conta già 5 h e 10 h di "simulazione con
   il kit AWS" su m7i (r. 342 e 369), che di serie è XSIM. **Rimedio:** scrivere i due fatti (RIPORTATO) e la
   domanda vera che resta: per la voce A, se guscio e banco stanno sotto 50 K istanze (il guscio sostituisce il chip,
   quindi è probabile, da contare in P2); per la voce B, che la licenza valga su m7i (è la prova di licenza del 19/12).
   Effetto: P2 voce B si può fare nella stessa macchina e nella stessa sessione di una simulazione del kit della 3a o
   della 3, invece di una sessione a parte.

**Due forme (design-twice).** Il commit non introduce un modulo nuovo con un'interfaccia pubblica nuova: il guscio
c'era già (G0-G4). Una riga: la seconda forma sarebbe un guscio diverso per ogni simulatore (uno per Verilator con le
sue chiamate, uno standard per gli altri); il piano sceglie un guscio solo, standard, provato con P0 e P1: nasconde di
più dietro meno (una libreria, un modulo), e toglie il bandierino 6 ("due modi di fare una cosa"). Bandierini rossi:
nessuno nuovo. Il rischio di "lista tenuta a mano" (bandierino 8) c'è fra `margine.py` e `margine.dati` (stesse ore in
due posti), ma è voluto: è il secondo modo indipendente che la regola del progetto chiede.

**Diagramma del flusso del Piano B (come lo scrive il piano, con il buco di E1):**

```
           fase 5 (margine 13,5 g)                               5b (fuori margine)        a parte
 inizio ── U0 ── U5c(1) ──► ... G1-G2 (P1: solo svdpi.h) ── G3 ── G4 (P0: slang, 0/0) ── U3..U5b ── prova finale ── P2 xsim ── K0..K2
             │                                                    │                                   ▲ sì Mirco
             │  Verilator 5.054 fissato (installa.sh) ──► stesso esito del 18/12 (E2)                 │
             └─ U5c(2) dopo G4 "con il guscio" ──X── chip UART: reset attivo basso, FNX-IR v0 lo rifiuta (E1)
                                                                    P3 VCS/Xcelium/Questa ◄── sì Mirco + licenza
                                                                    └─ banco di U5c ──X── serve N5 (E1)
```

**Un guasto realistico per strada nuova:** P0 — il generatore del guscio usa un costrutto che slang non conosce come
funzione di sistema ma che VCS rifiuta (non è una funzione `$...`): P0 passa, P3 fallisce; coperto solo da P2/P3 (non
silenzioso: errore di compilazione nel simulatore). P1 — la libreria si collega con `libmotore.so` compilata con un
compilatore C++ diverso da quello del simulatore del cliente: si vede al caricamento (`-sv_lib`), errore chiaro. U5c —
vedi E1 ed E2. Nessun guasto silenzioso nuovo.

Disposizioni: E1 rimedio raccomandato scelto (auto-decisione spawned, da rivedere; da applicare al piano dalla
sessione principale); E3 idem.

## Sezione 2. Qualità

- **E2** **[INFORMATIONAL] (confidence: 9/10) (MEDIO) `PIANO-v4.md:476` e `lab/rtl-fpga/installa.sh:47-48` — U5c "si rifà
   con il Verilator del momento", ma il Verilator del progetto è fissato a 5.054.** `installa.sh` scarica `-b v5.054` e
   controlla l'hash `bbb60a40...`; `prova1.sh` usa `ambiente.sh` di quell'installazione. Con gli script "così come
   sono" la prova ripete una misura già fatta due volte con lo stesso Verilator e lo stesso banco (`RISULTATI-UVM.md`,
   "Rifatta da zero ... stessi conteggi di errori (29, 26, 3, 33)"): il ramo "se compila, entra fra i banchi di U5" non
   può accadere. **Rimedio:** U5c prova anche l'ultimo rilascio di Verilator del momento, installato a parte a versione
   fissa (stessa regola delle versioni fisse), oppure la riga dice che è una ripetizione e che il valore arriva solo
   quando `installa.sh` sale di versione (chi e quando lo decide).
- **E6** **[INFORMATIONAL] (confidence: 9/10) (BASSO) `PIANO-v4.md:76` contro `:476` — "si rifà dopo G4 con il guscio"
   contro "con `prepara.sh` ed `esegui.sh` così come sono".** `esegui.sh` compila il banco con il chip in Verilator
   (`-f uart_abs.f`), senza guscio: così com'è non può girare "con il guscio". Anche senza E1, la seconda corsa con il
   guscio è un lavoro diverso (lista dei file con il guscio al posto del chip) che le 1-2 h non contano. **Rimedio:**
   una sola frase: dopo G4 la seconda corsa è "così com'è"; con il guscio è parte di U5 (se compila) o di P2/P3 (se
   no, dopo N5).
- **E8** **[INFORMATIONAL] (confidence: 8/10) (BASSO) `PIANO-v4.md:483-485` e `MERCATO.md:382` — posto di P0, P1, U5c
   nell'ordine del thread non scritto; MERCATO dice slang "appena il guscio esiste (G0)", il piano "dentro G4".** Il
   paragrafo "Ordine nel thread della fase 5" elenca G0, U0, G1-G4, U3-U5b, C6, non le voci nuove. **Rimedio:**
   aggiungere "U5c accanto a U0; P1 dentro G1-G2; P0 su G0 (il guscio a mano, pochi minuti) e su ogni guscio generato
   in G4": così un costrutto proprio di Verilator si vede prima di scrivere il generatore.

Gestione degli errori: P0 esce con 1 (file con errori o funzioni sconosciute) e con 2 senza file (provato nel codice
di `prova.py`); P1 ha un criterio scritto (nessun simbolo di Verilator). Debito tecnico nuovo: nessuno.
Disposizioni: E2, E6, E8 rimedi raccomandati scelti (auto-decisione, da rivedere).

## Sezione 3. Prove

Quadro del framework: progetto senza `## Testing` in CLAUDE.md; prove in Python e script (`fase1/test/`,
`guscio-slang/prova.py`, `mercato/uvm/esegui.sh`). Nessun framework nuovo proposto.

```
STRADE (piano)                                              PROVE CHE LE PROTEGGONO
[+] P0 controllo slang del guscio
  ├── [★★★ PROVATO] $c solo, DPI-C standard, misto           guscio-slang/prova.py + 3 file (rifatto oggi, uguale)
  ├── [★★  PROVATO] uscita 2 senza file                       prova.py r. 7-9 (letto)
  └── [GAP]         costrutto non standard che non è $...     nessuna prova: solo P2/P3 lo vedono
[+] P1 lato C solo svdpi.h
  ├── [★★★ PROVATO] 0 simboli Verilator contro 5               /tmp/gp1/p1 (oggi; da salvare quando P1 si fa)
  └── [GAP]         libreria caricata davvero con -sv_lib      P2 (xsim) o P3
[+] U5c collaudo OpenTitan UART
  ├── [★★★ PROVATO] stessi errori in due corse da zero          RISULTATI-UVM.md (18/12)
  ├── [GAP]         Verilator più nuovo                          E2
  └── [GAP]         banco sul guscio                             E1 (serve N5)
[+] P2 xsim / P3 simulatore a pagamento
  └── [GAP] [→E2E] (headless) guscio + banco UVM in un altro simulatore: è la prova stessa, con il sì di Mirco

COPERTURA: 4/8 strade provate | QUALITÀ: ★★★ 3, ★★ 1 | GAP: 4 (1 E2E, 2 legati a E1/E2)
```

Prove da aggiungere al piano (non costruite qui):
- P1 salvata come script con i due casi (libreria standard → 0; libreria con `verilated.h` → >0), così la prova
  stessa ha una prova. Value: protects=il lato C del guscio non dipende da Verilator; fails_when=qualcuno include
  verilated.h nel lato C; why_new=nessun file oggi; seam=none; no_claim=che il simulatore del cliente carichi davvero
  la libreria (P2/P3).
- P0 con un quarto esempio: un guscio generato vero (G0 a mano) dentro `prova.py`. Value: protects=il guscio di G0 è
  standard per slang; fails_when=G0 usa $c o simili; why_new=i 3 esempi sono finti; seam=none; no_claim=che VCS lo
  accetti.
- Regola di regressione: nessun comportamento esistente cambia (il commit aggiunge voci), quindi nessuna prova di
  regressione obbligatoria.

**Test Plan (non salvato: il compito vieta file oltre ai due rapporti).** `# Test Plan` / Generated by
/plan-eng-review on 2026-12-19 / Branch: claude/agenti / Branch-Source: git-raw / Repo: Mircoguidetti/fenvix.
Affected Pages/Routes: nessuna (niente interfaccia). Key Interactions: P0 su ogni guscio; P1 su ogni libreria del
guscio. Edge Cases: costrutto non `$...` non standard (Value: vedi P0); libreria con codice di Verilator dentro (Value:
vedi P1). Critical Paths: guscio + banco UVM in xsim (P2), poi in VCS/Xcelium/Questa (P3), su un chip che passa il
convertitore (E1). Tests to Retire: nessuno. Pending Decisions: nessuna.

Disposizioni: le due prove proposte sono raccomandazioni (auto-decisione, da rivedere), da aggiungere alle righe P0 e
P1 se la sessione principale le accetta.

## Sezione 4. Prestazioni

Nessun rilievo nuovo. Il margine è rifatto in due modi (sopra): caso basso restano 4,25 g; caso alto si supera di
1,62 g senza rimedio; con il rimedio restano 0,25-0,67 g; con il ritmo della fase 2 37,6-61,4 g, cioè la fine si sposta
(come già prima del commit: 36-58 g). Il commit aggiunge 3-6 h su 71-115 h (4,2-5,2%). La velocità del banco con un
simulatore a pagamento (S_c) non è misurata: la dà P3 (`MERCATO.md` §6). Il limite di 50 K istanze di xsim BASIC (E3)
riguarda P2, non il prodotto. Scala: ore di lavoro, nessuna corsa ripetuta.

- **E4** **[INFORMATIONAL] (confidence: 8/10) (BASSO) `PIANO-v4.md:527` e `:597-600` — costo di P2 voce B non scritto e voce
   assente dall'elenco "fuori dalla tabella" della sezione 7.** La voce B usa "ore a pagamento" di m7i.4xlarge; la
   sezione 7 elenca le voci fuori dal tetto (corri da solo, FPGA della 5b, ore in più di C6, licenze del simulatore
   commerciale) ma non queste ore. Conto (due modi, Python e awk, `0,8064 $/h / 1,0855 × 1,22`, listino
   `dati/listino-14-12/`): 4-8 h = 3,63-7,25 € con IVA; con la regola del tetto (× 1,5, + 10%) 5,99-11,96 €.
   **Rimedio:** scrivere il costo nella voce B e aggiungerla all'elenco della sezione 7.
- **E7** **[INFORMATIONAL] (confidence: 7/10) (BASSO) `PIANO-v4.md:531-532` — "si verifica con P3".** P3 è definita come
   "una volta, sul banco di U5c e su un banco di U5", per S_c: non gira sull'host di una f2 né con il server delle
   licenze di un cliente; quindi non verifica che "il simulatore del cliente gira sull'host della f2, con il suo server
   delle licenze". **Rimedio:** o P3 si fa sull'host di una f2 con una licenza flottante (e lo si scrive, con il costo
   delle ore), o la frase dice che P3 non lo verifica e che i termini della licenza sono del cliente.

Disposizioni: E4 e E7 rimedi raccomandati scelti (auto-decisione, da rivedere).

## Numeri (riga di realtà "numbers") — rilievo E5

- **E5** **[INFORMATIONAL] (confidence: 10/10) (MEDIO) `PIANO-v4.md:517-518` — "le aziende con UVM e simulatore a
   pagamento (gruppo C1, 83 su 280)".** C1 è "UVM **o** un simulatore a pagamento senza Verilator" (`MERCATO.md`
   r. 45-46: "83 nominano UVM o un simulatore a pagamento senza Verilator (C1)"). Conto oggi su
   `mercato/dati/gruppi-per-azienda.csv` (awk e Python, stessi numeri): delle 83, 19 nominano UVM e un simulatore a
   pagamento, 62 solo UVM, 2 solo il simulatore. **Rimedio:** "le aziende che nominano UVM o un simulatore a pagamento
   senza Verilator (gruppo C1, 83 su 280; 21 nominano un simulatore a pagamento, per le altre 62 è probabile ma non
   scritto, `STIMA.md` r. 45-47)". Il motivo della decisione regge (C1 è più di 4 volte A+B), ma il numero va detto
   per quello che conta. Lo stesso rilievo è nel rapporto CEO (02), dove pesa sul motivo.

## Riepilogo dei rilievi

| ID | Voto | Dove | In breve |
|---|---|---|---|
| E1 | ALTO | PIANO r. 76, 476, 528 | banco di U5c (UART, reset attivo basso) non entra nel motore senza N5: manca la dipendenza per P2/P3 |
| E2 | MEDIO | PIANO r. 476; installa.sh r. 47-48 | "Verilator del momento" = 5.054 fissato: U5c ripete il 18/12 |
| E3 | MEDIO | PIANO r. 524-527 | limiti di BASIC (50 K istanze) e XSIM nell'AMI AWS già scritti nelle fonti |
| E5 | MEDIO | PIANO r. 517-518 | C1 è "UVM o simulatore a pagamento": 19 su 83 nominano tutti e due |
| E4 | BASSO | PIANO r. 527, 597-600 | costo di P2 voce B (3,63-7,25 €) assente, voce fuori dalla sezione 7 |
| E6 | BASSO | PIANO r. 76 contro 476 | "con il guscio" contro "così come sono" |
| E7 | BASSO | PIANO r. 531-532 | P3 non verifica il server delle licenze sull'host f2 |
| E8 | BASSO | PIANO r. 483-485; MERCATO r. 382 | posto di P0/P1/U5c nell'ordine; slang a G0 o a G4 |

Totale: **CRITICO 0, ALTO 1, MEDIO 3, BASSO 4.** Esito della skill: **NON PULITO** (1 ALTO provato).

## Voce esterna (Outside Voice)

Preflight: `CODEX_MODE: not_installed` (Codex non installato). Strada della skill: Native fallback con un agente di
tipo Plan, TaskStop e un comando in sottofondo. In questa istanza lo strumento Agent non c'è (nessun tipo Plan
offerto): strada "unavailable" della skill, senza lanciare nulla.
"Outside voice unavailable: Plan agent type not offered (Agent tool assente in questa istanza lanciata da un'altra);
Codex not installed. Fix: lanciare il revisore esterno dalla sessione principale. Continuing to planning decisions
and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)". La regola di CLAUDE.md chiede comunque un'altra istanza di
Claude con solo i file e la domanda: **va lanciata dalla sessione principale** (come nei giri precedenti del
progetto); senza quel giro questo lavoro non è finito. Registro (non salvato, vedi sopra):
`{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"Plan agent type not offered; codex not installed","phase":"plan-review","commit":"2dbad82"}`.
Tensione fra modelli: saltata (nessun revisore completato).

## Decisioni finali

**TODOS.md:** il repo non ha `TODOS.md`; nessun TODO proposto (i rimedi sono correzioni del piano, non lavori
rimandati).

## Decision ledger

Sessione spawned: ogni scelta prende l'opzione raccomandata, segnata "deciso da Claude, da rivedere". Nessuna rientra
nei casi 1-5 di "Autorizzazione" di CLAUDE.md (nessuna spesa, nessun lavoro nuovo avviato: il rimedio di E1 dice di
**chiedere** il sì per N5 o per una voce più piccola, non la avvia).

| ID | Rilievo | Opzioni | Scelta | Stato |
|---|---|---|---|---|
| R1 | E1 | A) scrivere la dipendenza da N5 per il banco di U5c e fare la prima prova P3 su un banco di U5 che passa il convertitore (raccomandata); B) lasciare così | A | approvato (auto, da rivedere); da applicare al piano |
| R2 | E2 | A) U5c prova anche l'ultimo Verilator, a versione fissa (raccomandata); B) dire che è una ripetizione | A | approvato (auto, da rivedere) |
| R3 | E3 | A) scrivere i due fatti RIPORTATI e la domanda che resta (raccomandata); B) lasciare la lettura in P2 | A | approvato (auto, da rivedere) |
| R4 | E5 | A) correggere la frase con 83 = 19 + 62 + 2 (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R5 | E4 | A) costo 3,63-7,25 € (tetto 5,99-11,96 €) in P2 voce B e nella sezione 7 (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R6 | E6 | A) una frase che separa le due corse (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R7 | E7 | A) la frase dice cosa P3 non verifica (raccomandata); B) P3 sull'host f2 con licenza flottante (costo in più) | A | approvato (auto, da rivedere) |
| R8 | E8 | A) ordine scritto e P0 anche su G0 (raccomandata); B) lasciare | A | approvato (auto, da rivedere) |
| R9 | prove P0/P1 | A) aggiungere le due prove proposte (raccomandata); B) no | A | approvato (auto, da rivedere) |

Approval readiness: PASS (R1-R9, ciascuna con l'auto-decisione della sessione spawned; nessuna applicata al piano da
questa istanza: il compito vieta di modificare il piano).

## NOT in scope

- Rimettere in discussione la decisione di Mirco del 19/12 (anticipare il Piano B): fuori dal compito.
- Scegliere i banchi di U5: resta alla fase 5 (con il filtro del reset di E1 come nota).
- Stimare N5 per il solo reset attivo basso: lavoro nuovo, chiede il sì di Mirco.
- CORE-V-VERIF come secondo banco (`MERCATO.md` §8): non nel commit; HOLD.

## What already exists

`mercato/uvm/` (script del banco OpenTitan), `mercato/guscio-slang/prova.py`, `vltstd/svdpi.h` di Verilator, xsim di
Vivado (UG900), l'AMI F2 con XSIM (guida HDK), `ordine-uvm/margine.*` (base del conto nuovo, riusata e non toccata).
Il piano li riusa tutti; nessuna ricostruzione.

## Failure modes

| Strada | Guasto realistico | Prova o gestione | Silenzioso? |
|---|---|---|---|
| U5c seconda corsa / P3 sul banco UART | il convertitore rifiuta il chip (reset attivo basso) | il convertitore esce con 2 e un messaggio | no, ma è noto oggi e non scritto (E1) |
| U5c prima corsa | stesso Verilator 5.054, stesso esito | nessuna | no, ma non dà informazione (E2) |
| P0 | costrutto non standard che non è `$...` | nessuna prova; P2/P3 | no (errore del simulatore) |
| P1 | ABI C++ diversa al caricamento | errore di `-sv_lib` | no |
| P2 voce A | sopra 50 K istanze in BASIC | da contare in P2 | no |

Lacune critiche (nessuna prova, nessuna gestione e silenzioso): **0**.

## Parallelizzazione

Sequential implementation, no parallelization opportunity (un solo thread della fase 5; P2 nella 5b dopo la prova
finale).

## Implementation Tasks

`gstack-tasks prior --phase eng-review`: non lanciato con scrittura; i compiti non sono salvati in JSONL (vietato dal
compito).

- [ ] **T1 (P1, umano: ~30 min / CC: ~5 min)** — PIANO-v4 — scrivere la dipendenza da N5 per il banco di U5c (tabella
  3, riga U5c, P3) e la prima prova P3 su un banco di U5 che passa il convertitore
  - Surfaced by: Sezione 1 — E1
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: `converti.py` sul chip scelto per P3 esce con 0
- [ ] **T2 (P2, ~15 min / ~3 min)** — PIANO-v4 — U5c con l'ultimo Verilator a versione fissa, o "ripetizione" — E2
- [ ] **T3 (P2, ~15 min / ~3 min)** — PIANO-v4 — P2: 50 K istanze (UG973) e XSIM nell'AMI (guida F2) — E3
- [ ] **T4 (P2, ~10 min / ~2 min)** — PIANO-v4 — frase su C1 (19 + 62 + 2) — E5
- [ ] **T5 (P3, ~10 min / ~2 min)** — PIANO-v4 — costo P2 voce B e sezione 7 — E4
- [ ] **T6 (P3, ~10 min / ~2 min)** — PIANO-v4 — E6, E7, E8 (frasi) e le due prove di P0/P1

## Unresolved decisions

Nessuna decisione aperta in questa revisione (tutte auto-decise, da rivedere). Resta aperto, fuori dalle decisioni: il
revisore esterno (da lanciare dalla sessione principale).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=2 verdict=complete`), 2 unverified premises
- Architecture Review: 2 issues found (E1, E3)
- Code Quality Review: 3 issues found (E2, E6, E8)
- Test Review: diagram produced, 4 gaps identified
- Performance Review: 2 issues found (E4, E7); issues_found (4 sezioni, con i 4 gap di prova) = 11
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex not installed; native fallback unavailable (Agent/Plan non offerto in questa istanza) — da lanciare dalla sessione principale
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)
- Rilievo dei numeri (E5): fuori dalle quattro sezioni, contato a parte

## Appendice A. Copia del bersaglio (parte di PIANO-v4.md cambiata dal commit, invariata)

Il piano intero è `git show 2dbad82:docs/rtl-fpga/PIANO-v4.md` (715 righe); qui il diff del commit su quel file, così
com'è:

```diff
diff --git a/docs/rtl-fpga/PIANO-v4.md b/docs/rtl-fpga/PIANO-v4.md
index 7e37b47..d4846c1 100644
--- a/docs/rtl-fpga/PIANO-v4.md
+++ b/docs/rtl-fpga/PIANO-v4.md
@@ -44,6 +44,9 @@ Architettura, concorrenti, vincolo F2 (le 8 FPGA si parlano solo tramite la memo
 restano quelli del piano v3, sezioni "Cosa costruiamo", "Concorrenti", "Vincolo F2" e "Prezzi": sono fatti
 verificati in 4 giri di revisore e non cambiano. Cambiano i costi (sezione 7).
 Aggiunta del 16/12/2026: Lotus (MIT, stesso metodo nostro su 8 FPGA) e FireAxe in `CONCORRENTI-16-12.md`.
+Nota del 19/12/2026: sulla riga "cosa vendiamo e a chi" di questa sezione lo studio di mercato trova da 1 a 4
+aziende (`mercato/MERCATO.md`, ricontrollato); il Piano B UVM anticipato (fase 5) serve ad arrivare alle aziende con
+UVM e simulatore a pagamento. La riga resta questa: cambiarla è una decisione di Mirco (sezione 9 voce 8).
 
 ## 3. Cosa dipende da cosa, e perché
 
@@ -70,6 +73,8 @@ Regola: un lavoro aspetta un altro solo se usa la sua uscita. Altrimenti va in p
 | Fase 5, prova finale | fine fase 4 | la prova è sul SoC grande sulle 8 FPGA |
 | Giro "corri da solo", parte 1 (fase 4) | regola nell'ISA (padrone dell'ISA, aggiunta del 17/12) | il giro tiene fermi gli ingressi, che l'ISA v1 oggi vieta (§6) |
 | UVM (fase 5, U0 e U3-U5b) | U0: guscio a mano di G0; U3-U5b: guscio generato (G1-G4); stesso thread | UVM gira sul guscio; come tutto il motore oggi vale solo per chip con un clock (FNX-IR §1); per i chip con più clock serve prima il lavoro sui più clock (U6, sezione 9 voce 9) |
+| Piano B anticipato (fase 5: P0, P1; U5c a parte) | P0 e P1: guscio generato (G1-G4); U5c: solo Verilator e `installa.sh` | P0 e P1 controllano il guscio, quindi lo aspettano; U5c usa il banco di OpenTitan e Verilator, non il guscio, e si rifà dopo G4 con il guscio |
+| P2 (xsim, nella 5b) e P3 (simulatore a pagamento) | G4 e un sì di Mirco | provano il guscio in un simulatore che non è Verilator; P2 chiede un account e la rete verso AMD, P3 una licenza |
 | Fase 5b (cocotb, K0-K2) | guscio della fase 5 (G1-G4); per ordine, UVM finita e prova finale della fase 5 | il motivo tecnico è il guscio, che cocotb usa così com'è; il resto è un ordine, non un fatto tecnico: Mirco ha deciso il 17/12/2026 prima UVM e poi cocotb, e dopo la prova finale cocotb non sta né nel margine della fase 5 né sul cammino critico (sezione 6, fase 5b) |
 | Fase 6, riga di comando e CI | sintesi della fase 4 (giorno 63,5) | la riga di comando avvia l'immagine FPGA finale |
 | Fase 6, prova di un estraneo | fine fase 5 | l'estraneo usa i testbench veri |
@@ -111,8 +116,9 @@ modi (visita ricorsiva in Python, rilassamento avanti e indietro in awk): stesso
 **Margini (STIMATI, giorni che un'attesa può durare in più senza spostare la fine):** quota F2 10 g (può arrivare
 fino al 09/01/2027); quota Standard 15,5 g; sì di Mirco alla fase 2 e alla fase 3: 0,5 g ciascuno, quindi su quei due
 sì ogni giorno di ritardo oltre la mezza giornata sposta la fine di un giorno; sì alla 3a 19,5 g, alla fase 4 10 g,
-alla fase 5 13,5 g, alla fase 6 8 g. Le aggiunte del 17/12 ("corri da solo", cocotb, UVM) non sono in questo
-calendario: il loro effetto è scritto nella fase 5, sotto la tabella del banco del cliente (UVM, poi cocotb).
+alla fase 5 13,5 g, alla fase 6 8 g. Le aggiunte del 17/12 ("corri da solo", cocotb, UVM) e del 19/12
+(Piano B anticipato: P0, P1, U5c nel margine della fase 5, +3-6 h; P2 nella 5b) non sono in questo calendario: il loro
+effetto è scritto nella fase 5, sotto la tabella del banco del cliente (UVM, poi cocotb).
 
 **Quanti thread insieme:** al massimo 3 thread di costruzione nello stesso momento, in tre periodi: 24-25/12/2026
 (fasi 1, 2, 3a), 02-03/01/2027 (fasi 2, 3a, 3) e 01-03/02/2027 (fasi 3, 4, 5).
@@ -467,14 +473,17 @@ su lr10 quando il banco tocca il chip a ogni ciclo (STIMATO, `lab/rtl-fpga/testb
 | U3: accesso "da dietro" ai registri (`uvm_hdl_*`): UVM compilato senza `UVM_NO_DPI`, con le funzioni C `uvm_hdl_*` scritte da noi sopra la ricerca dei nomi; `force` e `release` fermati con un messaggio | 5-8 h | i banchi UVM usano spesso il backdoor; NON VERIFICATO che Verilator accetti questa variante; vale sul modello C++: su FPGA l'host scrive solo ingressi e scambi (ISA §2 punto 4 e §6, "Posti dell'host"), quindi lì il deposito si ferma con un messaggio finché l'ISA non lo permette (da stimare) |
 | U4: asserzioni legate al chip con `bind`: restano solo quelle sulle porte, le altre si elencano | 3-5 h | metterle nel motore è un lavoro grande (40-80 h), dopo |
 | U5: prove su 2-3 banchi UVM pubblici che girano in Verilator, su chip con un clock | 12-20 h | stesso esito e stessa copertura con e senza guscio |
+| U5c (Piano B anticipato, 19/12): collaudo sul banco UVM della UART di OpenTitan, con `lab/rtl-fpga/mercato/uvm/prepara.sh` ed `esegui.sh` così come sono, all'inizio accanto a U0 e di nuovo dopo G4 | 1-2 h | è un banco scritto per VCS che il 18/12 non compila con Verilator 5.054 (29 errori con UVM 2020.3.1, 26 con UVM 1.2, 3 senza la definizione `VERILATOR`; MISURATO, `mercato/uvm/RISULTATI-UVM.md`); si rifà con il Verilator del momento: se compila, entra fra i banchi di U5; se no, si scrive dove si ferma ed è il primo banco per la prova del Piano B (P2 o P3) |
+| P0 (Piano B anticipato): controllo slang su ogni guscio generato, dentro G4 | 1-2 h | il Piano B compila il guscio nel simulatore del cliente, e Verilator accetta anche costrutti suoi (`$c` compila con uscita 0); slang (`pyslang==9.1.0`, `--only-binary :all:`, cartella isolata) segnala le funzioni di sistema proprie di Verilator con l'avviso `unknown-sys-name`, che `lab/rtl-fpga/mercato/guscio-slang/prova.py` conta ed esce con 1 (MISURATO su 3 esempi, `guscio-slang/LEGGIMI.md`). Il guscio passa G4 solo con 0 errori e 0 funzioni sconosciute |
+| P1 (Piano B anticipato): il lato C del guscio usa solo `svdpi.h` (lo standard IEEE 1800), mai `verilated.h`; prova: `nm -D --undefined-only` sulla libreria del guscio non deve nominare simboli di Verilator | 1-2 h | il simulatore del cliente carica la stessa libreria con `-sv_lib` (VCS, Xcelium, Questa; per xsim RIPORTATO in AMD UG900) e lì le funzioni di Verilator non esistono |
 | U5b: prove UVM scritte apposta per ogni caso di G3 (attese di fronte, uscite dello stesso ciclo) | 6-10 h | le prove che prima faceva K2 con cocotb (`STIMA.md` §3, K2: 6-10 h); K2 resta nella 5b per cocotb |
 | C6: su FPGA, il guscio usa il giro "corri da solo" (fase 3 e 4) | 10-20 h | prove su 1 FPGA (PicoRV32, Rocket, SoC medi): 5-10 h di f2.6xlarge dentro le 40 h già previste (sezione 7); prova sul SoC grande sulle 8 FPGA: il test UVM fa da banco della prova finale, dentro le sue 5 h di f2.48xlarge. 0 € in più, deciso da Claude, da rivedere; se servono ore in più, 2,23 €/h su f2.6xlarge e 17,80 €/h su f2.48xlarge, con il sì di Mirco. Nessuna sintesi in più. Su FPGA la fotografia di G3 non si può ripristinare: l'host scrive solo le parole degli ingressi e le destinazioni degli scambi (ISA §2 punto 4 e §6, "Posti dell'host"); quindi su FPGA vale il piano B di G3 (uscite solo al fronte) finché il padrone dell'ISA non aggiunge la scrittura dello stato (da stimare) |
-| **Totale** | **75-125 h di lavoro, 0 € in più** | 65-105 h sul modello C++ (guscio 33-52 h più UVM 26-43 h, come "UVM da solo, con il guscio" in `STIMA.md` §4, più U5b 6-10 h), il resto su FPGA dentro le ore della prova finale |
+| **Totale** | **78-131 h di lavoro, 0 € in più** | 68-111 h sul modello C++ (guscio 33-52 h più UVM 26-43 h, come "UVM da solo, con il guscio" in `STIMA.md` §4, più U5b 6-10 h, più P0, P1 e U5c 3-6 h del Piano B anticipato), il resto su FPGA dentro le ore della prova finale |
 
 **Ordine nel thread della fase 5** (un lavoro alla volta): G0 e U0 all'inizio, dopo l'installazione (dicono subito se
 la strada regge con UVM); G1-G4 e U3-U5b dopo le primitive e i riscv-tests sul modello, prima della prova finale; C6
 dentro la prova finale. Calendario non ricalcolato (STIMATO, `lab/rtl-fpga/ordine-uvm/margine.py`, rifatto in
-`margine.awk` con lo stesso risultato): guscio e UVM (65-105 h) e la parte 1 nel runtime host (6-10 h; F4.1 ha 3 g prima
+`margine.awk` con lo stesso risultato): guscio e UVM (65-105 h, senza le voci del 19/12 scritte nel paragrafo dopo) e la parte 1 nel runtime host (6-10 h; F4.1 ha 3 g prima
 di spostare F4.2 e 10 g prima di spostare la fine, e la fase 5 la aspetta) usano il margine della fase 5: con 8 h al
 giorno sono 8,9-14,4 giorni: nel caso basso stanno nei 13,5 giorni (restano 4,6 giorni), nel caso alto li superano di
 0,9 giorni senza il rimedio qui sotto, e con il rimedio sono 12,1-12,5 giorni e restano 1,0-1,4 giorni (U5 su 3 o 2 banchi) (con cocotb al posto di
@@ -486,6 +495,12 @@ non cambiato dall'ordine nuovo). Rimedio se il margine non basta (caso alto, o r
 primo banco pubblico passano nella fase 5b, prima di cocotb (3-5 h più 6-13,3 h, cioè 9-18,3 h fuori dal margine, STIMATO: U5
 diviso in parti uguali fra 2 o 3 banchi), deciso da Claude, da rivedere.
 
+**Con il Piano B anticipato (19/12/2026)** P0, P1 e U5c aggiungono 3-6 h al margine della fase 5: in tutto 74-121 h,
+9,25-15,1 giorni con 8 h al giorno; nel caso basso restano 4,25 giorni, nel caso alto si supera di 1,6 giorni senza il
+rimedio, e con il rimedio sono 12,8-13,3 giorni e restano 0,25-0,67 giorni (U5 su 2 o 3 banchi). Con il ritmo della
+fase 2 sarebbero 37,6-61,4 giorni (STIMATO, `lab/rtl-fpga/piano-b-uvm/margine.py`, rifatto in `margine.awk`: stesso
+risultato). Il cammino critico non cambia: le voci nuove sono tutte sul modello C++, prima della prova finale.
+
 Le ore sono di lavoro (8 h = un giorno di lavoro), non giorni di calendario del piano, che contano con un altro ritmo
 (fase 2: 26 g del piano più 7,5 g di un memo per circa 66 h, `fase2/PROGETTO-fase2.md` r. 231).
 
@@ -495,10 +510,31 @@ con un clock (i 3 chip della fase 1 e banchi UVM pubblici a un clock), e il lavo
 offrire UVM o cocotb su un chip del cliente con più clock. Non ha ancora fase né padrone: si stima e si chiede a Mirco
 (sezione 9, voce 9). Deciso da Claude, da rivedere.
 
-**Piano B (UVM):** se Verilator non regge i banchi UVM (G0, U0 o U5), la stessa strada con il simulatore commerciale
-del cliente (VCS, Xcelium, Questa): il nostro lavoro non cambia, ma le licenze in un servizio cloud sono NON VERIFICATE
-e ogni passo che costa si chiede prima a Mirco; intanto la fase 5b (cocotb) si anticipa e parte subito dopo G4, così
-il primo prodotto ha comunque un banco del cliente. Se U3 non va, il banco usa l'accesso "dal davanti" (bus del chip)
+**Piano B (UVM), anticipato (decisione di Mirco del 19/12/2026, "Sì, anticiparlo"):** la stessa strada con il
+simulatore a pagamento del cliente (VCS, Xcelium, Questa): il guscio è SystemVerilog con DPI-C, che quei simulatori
+leggono, e il cliente tiene il suo banco UVM e la sua licenza. Prima scattava solo se G0, U0 o U5 fallivano; ora si
+prepara da subito, perché la prova del 18/12 dice già che un banco UVM vero scritto per VCS (OpenTitan UART) non compila
+con Verilator così com'è (MISURATO, `mercato/uvm/RISULTATI-UVM.md`), e lo studio di mercato dice che le aziende con
+UVM e simulatore a pagamento (gruppo C1, 83 su 280) sono molte più di quelle con Verilator (18) (`mercato/MERCATO.md`,
+ricontrollato in `mercato/ricontrollo/RICONTROLLO.md`). La strada principale resta Verilator per i banchi che ci girano
+(U0, U5). Cosa cambia nel lavoro, a 0 €: P0, P1 e U5c nella tabella qui sopra, così il guscio nasce già adatto al
+simulatore del cliente. Cosa resta da provare, e costa o chiede un sì:
+- **P2, xsim (simulatore di Vivado), 4-8 h, nella 5b prima di cocotb:** primo simulatore non Verilator su cui provare
+  guscio e DPI-C (UVM 1.2 di serie e `-sv_lib`, RIPORTATO da AMD UG900). Voce A: Vivado con la licenza BASIC, 0 $ con
+  rinnovo annuale gratuito (RIPORTATO, pagina delle licenze di AMD), dove però la simulazione è a "Limited Features":
+  se UVM e DPI-C ci sono si legge come primo passo di P2; servono un account AMD e la rete verso AMD, oggi bloccata da
+  questa macchina (sì di Mirco, sezione 9 voce 10). Voce B: il Vivado dell'immagine FPGA di AWS sulla m7i della fase 3a
+  o 3, se la sua licenza comprende il simulatore (da leggere prima), con ore a pagamento (sì di Mirco).
+- **P3, VCS, Xcelium o Questa, una volta, sul banco di U5c e su un banco di U5:** è la prova vera del Piano B e dà
+  S_c sui nostri design (`mercato/MERCATO.md` §6). Serve una licenza o un account: costo e sì di Mirco a parte. DSim
+  gratuito non c'è più (supportato fino al 1/9/2026, RIPORTATO, forum Altair).
+- Le licenze del cliente in un servizio cloud restano NON VERIFICATE: sulle FPGA il simulatore del cliente gira
+  sull'host della f2, con il suo server delle licenze; si verifica con P3.
+- Se G0, U0 o U5 falliscono anche sui banchi che oggi girano in Verilator, la fase 5b (cocotb) si anticipa e parte
+  subito dopo G4, come prima, così il primo prodotto ha comunque un banco del cliente. Deciso da Claude, da rivedere: la
+  5b non si anticipa solo per U5c, perché la strada Verilator va ancora misurata sui banchi che ci girano.
+
+Altri piani B della fase 5: se U3 non va, il banco usa l'accesso "dal davanti" (bus del chip)
 e si dichiarano i registri non visibili (+2-4 h). Se G3 non va, v1 aggiorna le uscite solo al fronte e ferma con un
 messaggio i test che le leggono prima. Se 1,4-2,1× è troppo poco, si vende il test lungo (3×) e la strada "a
 transazioni" degli emulatori (driver sintetizzabili nel motore, 80-160 h più il lavoro del cliente, STIMATO molto
@@ -517,7 +553,8 @@ critico: nessun lavoro della fase 6 usa cocotb.
 | --- | --- | --- |
 | K0: cocotb 2.0 a versione fissa, un test su PicoRV32 sul guscio già fatto, misura del costo di cocotb per ciclo (la parte cocotb della vecchia G0) | 2-3 h | Verilator e guscio esistono già dalla fase 5; resta solo l'installazione di cocotb e un test (STIMATO, stima nuova del 17/12) |
 | K1-K2: cocotb sul guscio e prove per ogni caso di G3 | 9-15 h | flusso normale di cocotb con Verilator |
-| **Totale** | **11-18 h di lavoro, 0 € con Verilator** | sopra la fase 5 (guscio già fatto): 1,4-2,3 giorni con 8 h al giorno, 5,6-9,1 giorni con il ritmo della fase 2 (`lab/rtl-fpga/ordine-uvm/margine.py`) |
+| P2 (Piano B anticipato, fase 5): guscio e DPI-C in xsim, con un banco UVM 1.2; solo con il sì di Mirco | 4-8 h | prima di K0: è il primo simulatore non Verilator su cui gira il guscio; fuori dal cammino critico come il resto della 5b |
+| **Totale** | **11-18 h di lavoro, 0 € con Verilator; 15-26 h con P2** | con P2: 1,9-3,3 giorni con 8 h al giorno, 7,6-13,2 con il ritmo della fase 2 (`lab/rtl-fpga/piano-b-uvm/margine.py`); senza P2: sopra la fase 5 (guscio già fatto): 1,4-2,3 giorni con 8 h al giorno, 5,6-9,1 giorni con il ritmo della fase 2 (`lab/rtl-fpga/ordine-uvm/margine.py`) |
 | In più, su FPGA: giro "corri da solo" già fatto in fase 3-5, solo prove | 0-4 h: su 1 FPGA fino a 8,90 € (f2.6xlarge), sul SoC grande fino a 71,21 € (f2.48xlarge) | da chiedere con la 5b |
 
 **Piano B:** se K0 mostra che cocotb non regge il guscio, una libreria VPI nostra che carica la libreria VPI di cocotb
@@ -605,6 +642,9 @@ numero vero esiste già. Con questo calendario il numero vero arriva il 26/02/20
    più clock; sì alle prove su FPGA della fase 5b (cocotb). Ordine già deciso da Mirco il 17/12/2026: UVM in fase 5,
    cocotb dopo, nella 5b. Voce precedente: sì alla 5b (UVM) dopo i numeri della fase 4, e prima il sì al lavoro sui
    più clock nel motore.
+10. **Piano B UVM anticipato (deciso da Mirco il 19/12/2026), quando servono:** sì a P2 (account AMD per Vivado BASIC e
+   rete verso AMD da aprire nell'ambiente, oppure ore della m7i se il Vivado di AWS comprende il simulatore) e, a
+   parte, sì a P3 (licenza o account di VCS, Xcelium o Questa, con il costo davanti).
 
 ## 10. Revisione gstack e revisore esterno
 
```

## Suppressed findings (appendice)

- (confidence: 4/10) L'ordine delle chiamate DPI nello stesso istante può dare in VCS/Xcelium/Questa tempi diversi da
  Verilator per G3 (fotografia, uscite dello stesso ciclo). Nessuna prova possibile senza un altro simulatore: lo
  coprono P2 e P3. Non conta come rilievo (regola del progetto: solo rilievi provati).
- (confidence: 3/10) Spazio su disco per Vivado BASIC su Linux (52 GB liberi qui): dimensione non letta, sito AMD
  chiuso da questa macchina.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 (questa sessione la fa dopo, file 02) | — | — |
| Outside Review | codex non installato; native fallback (Plan) non offerto | Independent 2nd opinion | 0 | unavailable | nessuna revisione esterna completata in questa istanza |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 (non salvato nel registro di gstack) | ISSUES OPEN | 11 issues, 0 critical gaps (rilievi del progetto: CRITICO 0, ALTO 1, MEDIO 3, BASSO 4) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | nessuna interfaccia |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (Codex non installato; Agent di tipo Plan non offerto a questa
  istanza). Il revisore esterno (altra istanza di Claude, solo file e domanda) va lanciato dalla sessione principale.
- **VERDICT:** nessuna revisione CLEAR. Eng Review: NON PULITO (1 ALTO provato: E1) — eng review required dopo le
  correzioni.

NO UNRESOLVED DECISIONS
