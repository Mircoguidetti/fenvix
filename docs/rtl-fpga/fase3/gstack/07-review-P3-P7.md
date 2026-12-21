# gstack `review` completa su P3-P7 (core RTL ISA v2, banco, prove), giro 1

- **Chi:** un'istanza di Claude (Opus 5.5) che esegue la skill gstack `review` (`~/.claude/skills/gstack/review/SKILL.md`
  v1.0.0, preambolo `45dd687aefbf`), modalità "full review" con `--all-specialists`. Ho ricevuto solo i file e la
  domanda. Nessun file del repo cambiato tranne questo rapporto; niente commit né push. Il file non tracciato
  `gstack/revisore-esterno-P3-P7-giro1.md` è comparso durante il lavoro (lo scrive un'altra istanza): non l'ho letto né toccato.
- **Bersaglio:** commit `dd33b9a7` sul ramo `claude/agenti` (genitore `2f3325e2`): `lab/rtl-fpga/fase3/rtl/`
  (fnx_core.sv, fnx_nodo.sv, fnx_macchina.sv, fnx.vlt) con il banco N4 `rf_diviso_rete256_lutram.v`;
  `lab/rtl-fpga/fase3/banco/` (banco.cpp, rtl.py, genera.py, test_caso.py, test_dirette.py, test_n1.py,
  test_guasti_rtl.py); cambi a `modello/veloce.py`, `programmi/prova_v2.py`, `modello/test/test_v2.py`,
  `test_guasti_cpp.py`; documenti `P3-P7-core-rtl.md`, `CL-bozza.md`. Su questi file `git diff dd33b9a7 HEAD` è vuoto.
- **Domanda:** il core esegue l'ISA v2 come il contratto? Il banco confronta davvero ciclo per ciclo e tutto lo stato?
  Il generatore fa programmi validi e la copertura dichiarata è vera? I risultati del documento sono veri? Le
  correzioni del giro 3 di P1-P2 sono giuste?

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 2 BASSO** (tutti provati con comandi, sotto).

In breve:
- Il core esegue l'ISA v2 come il contratto su tutto quello che le prove toccano: rifatte da me sul codice finale le
  prove a caso L 6, 8, 14 (stessi numeri del documento), L 3 (60 programmi, 180 Vcycle, tutti uguali), le prove
  dirette (25 passate, 19 saltate come dichiarato), N1 (5 prove), e una corsa con i registri del RTL a valori iniziali
  a caso (due semi, tutto uguale). Lettura del codice: tempi t+L e t+L+h+1, rete prima x poi y, LLD/LST, XSEND,
  `NOP #n`, porta dell'host: nessun errore trovato.
- Il banco confronta davvero ogni ciclo (insieme degli effetti con il ciclo da cui sono visibili, con il riporto) e
  tutto lo stato a fine Vcycle (V e C dei 2.048 registri nelle 4 copie, W parole di memoria, più N1).
- **Ma ci sono buchi** (M2): due campi del contratto non sono mai provati sopra i valori bassi; un core con quei campi
  troncati passa **tutte** le prove (provato con guasti miei).
- **La copertura dichiarata non è vera per una voce** (M1): "LLD a t+L dopo LST stesso indirizzo" 1.001 conta anche le
  LST con predicato 0, che non scrivono; quelle con la scrittura vera sono 205-241 programmi per L, sotto la soglia 1.000
  del piano.
- Le correzioni del giro 3 di P1-P2 sono giuste (prove e guasti rifatti).

## Rilievi

### M1 — MEDIO: la voce di copertura "LLD a t+L dopo LST stesso indirizzo" conta anche le LST che non scrivono

- **Dove:** `lab/rtl-fpga/fase3/banco/genera.py` r. 282 (`cop['LLD a t+L dopo LST stesso indirizzo'] += 1`) e
  r. 291 (`mem_lst[...] = t` per ogni LST); il predicato `c` della LST è un registro a caso (r. 33, `'LST': 'bc'`), quindi
  circa la metà o più delle LST ha bit 0 = 0 e non scrive. Documento: `P3-P7-core-rtl.md` r. 46 ("ogni voce di
  copertura ≥ 1.000 (la più bassa: ... 1.001)") e r. 67-68 ("ogni cosa contata è successa").
- **Prova** (`/tmp/rev-f3-p3/conta_lld.py`: stessi semi e stesso ordine di `test_caso.py`; corre il modello C++ v2 con
  la traccia e cerca, per ogni LLD a t con una LST dello stesso indirizzo a t − L, l'effetto `m` di quell'indirizzo
  visibile proprio a t; registrato anche con `gstack-qa-evidence` in `/tmp/rev-f3-p3/qa/.qa-evidence/005`):

  | L | contati dal generatore | LLD dopo LST nel programma | con la scrittura vera in almeno un Vcycle | Vcycle con la scrittura vera |
  |---|---|---|---|---|
  | 6 | 1.001 | 1.026 | **205** | 477 su 3.078 |
  | 8 | 1.001 | 1.035 | **220** | 508 su 3.105 |
  | 14 | 1.000 | 1.027 | **241** | 527 su 3.081 |

- **Perché conta:** il piano (PROGETTO-fase3.md §3, P4) chiede questa voce almeno 1.000 volte per ogni L; il caso
  vero (la memoria cambia proprio prima della lettura) succede 205-241 volte per programma, 477-527 per Vcycle. Il
  core non è sbagliato (il caso vero c'è e passa), ma il numero scritto non dice quello che dichiara. Non ho misurato
  quante di queste scritture cambiano davvero il valore della memoria.
- **Correzione proposta:** contare solo le LST con predicato 1 (il generatore può scegliere `c` fra i registri
  costanti con valore dispari, o contare dalla traccia del modello) e alzare i programmi finché la voce vera passa 1.000.

### M2 — MEDIO: campo `#slot` di XSEND sopra 63 e registro d'arrivo di SEND sopra 1.855 mai provati: un core con questi campi troncati passa tutte le prove

- **Dove:** `genera.py` r. 264 (`libere = [s for s in range(64) ...]`: caselle 0-63) e r. 41 (`LAVORO_N` = 1.792-1.831:
  scarto dal primo registro della rete ≤ 39). Le prove dirette usano `slot` 0 e 1 e `rd` = N + 1 ... N + 9
  (`test_modello.py`, `test_v2.py`). I chip veri non hanno XSEND (F = 1) e mandano al più a r1835 (PicoRV32) e r1815
  (Rocket) (log `/tmp/p5_pico.log`, `/tmp/p5_rocket.log`). L'ISA dà 16 bit a `#slot` (§7) e 256 registri alla rete;
  l'ISA stessa (§1) dice che Gemmini usa fino a 133 registri della rete.
- **Prova** (`/tmp/rev-f3-p3/miei_guasti.py`, stesso meccanismo di `test_guasti_rtl.py`, copie in una cartella
  temporanea; per ogni guasto: le prove di `test_guasti_rtl` (40 programmi + test_n1), poi 60 programmi a caso su tutti
  i tori, poi `test_dirette`):
  - `fnx_core.sv` r. 161 `s1_slot <= testa[36:21];` → `{8'b0, testa[28:21]}`: **NON PRESO** (guasti, caso, dirette).
  - `fnx_core.sv` r. 301 `inj_rd <= st_rd[U];` → `{2'b0, st_rd[U][5:0]}`: **NON PRESO** (guasti, caso, dirette); i chip
    non vanno oltre lo scarto 43, quindi non lo prendono nemmeno loro (per lettura dei log, non per corsa).
- **Correzione proposta:** nel generatore caselle a caso su tutti i 16 bit (anche 255, 256, 65.535) e destinazioni dei
  SEND su tutta la parte della rete (1.792-2.039, fuori da HOST_N); due guasti come quelli sopra nella lista di P7.

### B1 — BASSO: i bit 1-4 degli errori della macchina (scontri, due arrivi, coda vuota) non hanno prova, ma la bozza del CL li dà per verificati

- **Dove:** `fnx_nodo.sv` r. 52-54 (`e_x`, `e_y`, `e_arr`), `fnx_core.sv` r. 121 (`e_vuota`); `CL-bozza.md` r. 9
  ("Verificato: tutto quello che è scritto qui sotto come comportamento della porta") e r. 33 (bit 1-4).
- **Prova:** guasti miei `assign e_x = 1'b0;`, `assign e_arr = 1'b0;`, `assign e_vuota = 1'b0;`: **NON PRESI** da
  guasti, caso e dirette. È atteso: il banco fa girare il modello per primo e non dà mai al RTL un programma non valido,
  quindi questi bit non si accendono mai nelle prove; il controllo "errori = 0" del banco (banco.cpp, passo 7) non può
  fallire per questi bit.
- **Correzione proposta:** una prova del solo RTL (come `br_comando_in_corsa`) con un programma scritto apposta con due
  messaggi sullo stesso collegamento e due arrivi nello stesso ciclo; o scrivere nella bozza che i bit 1-4 non sono provati.

### B2 — BASSO: `NOP #n` con n > 255 e `#base` di LLD/LST sopra 63 li prova solo la corsa di Rocket (8 min), non le prove veloci né la lista dei guasti

- **Dove:** `genera.py` r. 158 (`n` al più 9) e r. 290 (`base` al più 7, con W = 64); test_guasti_rtl usa solo le prove
  veloci.
- **Prova:** guasti miei `resto` con i soli 8 bit bassi di `#n` e `s1_base` con i soli 6 bit bassi: **NON PRESI** da
  guasti, caso e dirette. PicoRV32 non li prende (scansione del programma v2, `/tmp/rev-f3-p3/scan_pico.py`: `NOP #n` al
  più 116, `#base` al più 1). Rocket piccolo li prende: il programma ha 25 `NOP` con n > 255 (fino a 739) e 44 LLD/LST
  con base > 63 (fino a 4.097), e una corsa di 30 Vcycle col guasto (`/tmp/rev-f3-p3/rocket_guasto.py`) si ferma con
  "traccia diversa" (ciclo visibile 60 per `NOP`, 629 per la base). Quindi non è un buco della serie intera, ma la
  lista dei 55 guasti non lo dice.
- **Correzione proposta:** `NOP #n` fino a 65.535 e basi alte (W più grande in qualche programma) nel generatore.

## Cosa ho controllato e cosa è risultato giusto

**Semantica e tempi (lettura del codice, `fnx_core.sv`):** lettura dei registri al ciclo t (banco sincrono), ALU a
t+1, scrittura alla fine di t+L−1 con lettura del valore vecchio nello stesso ciclo (banco N4: `if (we) m[wa] <= wd;
rd <= m[ra];`), quindi visibile da t+L. SEND registrato alla fine di t+L−1, nella rete a t+L, un salto per ciclo,
arrivo scritto alla fine di t+L+h, visibile da t+L+h+1; C = 0 all'arrivo. LLD legge la memoria alla fine di t+1: per
i programmi validi è lo stesso valore (una LST che la cambiasse sarebbe nella finestra vietata). Le 26 istruzioni
contro `isa.csv` (riporti di ADD/ADDC/SUB/SUBB, SRA con segno, FSHR, SLICE con w = 16, LUT con indice
a + 2b + 4c + 8d e `f` a 5 bit con il bit 59, MUX sul bit 0 di c, GETC dal riporto di a): giuste. `NOP #n` dura n
cicli (`resto`); dopo la fine del programma il core aspetta. Coda del programma: non trabocca (credito < 4, al più 4
voci). Porta dell'host: indirizzi come in `CL-bozza.md`; comandi in corsa fermati e segnalati.

**Prove rifatte sul codice finale (questa macchina, 4 core):**

| Prova | Esito mio | Documento |
|---|---|---|
| `test_caso.py --L 6` | 258 programmi, 774 Vcycle, tutto uguale, 109 s | uguale (99 s) |
| `test_caso.py --L 8` | 263 programmi, 789 Vcycle, tutto uguale | uguale |
| `test_caso.py --L 14` | 212 programmi, 636 Vcycle, tutto uguale | uguale |
| `test_caso.py --L 3 --massimo 60` | 180 Vcycle tutti uguali (sotto soglia solo per il tetto di 60 programmi) | il core vuole L ≥ 3: confermato |
| `test_dirette.py` | 25 passate, 19 saltate (15 con L 1-2, 4 con isa 1 o R ≠ 2.048) | uguale |
| `test_n1.py` | 5 prove passate | uguale |
| `test_guasti_rtl.py --solo "XSEND non azzerato"` e `--solo "giro del toro"` | presi | presi |
| valori iniziali a caso nel RTL (`--x-initial unique`, `randReset 2`, semi 7 e 11; `/tmp/rev-f3-p3/init_caso.py`) | 20 programmi + test_n1 + 30 programmi a caso: tutto uguale | non dichiarato |
| guasti miei che il trace deve prendere (LST un ciclo fuori posto) | preso | — |
| PicoRV32 e Rocket | non rifatti (regola del compito); letti i log: 621.533 Vcycle, 400.827.186 cicli, 126 letture N1, 13 min 25 s; 24.000 Vcycle, 35.436.627 cicli, 3 letture N1 da 7,4 s, 8 min 7 s; percentuali 1,6% e 4,6% rifatte dai numeri | uguale |
| copertura "L−1 in volo" | conta anche i SEND in arrivo; solo la pipeline del core: 20.004 (L 6), 10.489 (L 8), 1.333 (L 14), sempre ≥ 1.000 (`/tmp/rev-f3-p3/gen/conta_volo.py`) | voce vera |

**Correzioni del giro 3 di P1-P2:** H1 e N1 (`test_v2.py` r. 247-254): `python test/test_guasti_cpp.py "v2: Rn = R/2
rifiutato nel lettore"` → preso; `"v2: tetto R/2 arrotondato in su nel lettore"` → preso; `test_v2.py` → 26 prove
passate. La lista ha 103 guasti (contati). H2: il commento dice "ciclo 4" come la prova. H3 = N2: il testo nuovo
("0 volte nel giro 1, a ogni corsa nel giro 2, 0 nel giro 3") è quello dei rapporti. Giuste.

**Non verificato:** l'ora d'inizio "13:50 UTC" del documento (i file hanno solo l'ora dell'ultimo cambio, 14:23-14:58);
la lista intera dei 55 guasti (ne ho rifatti 2; ognuno costa 1-3 minuti); le corse intere dei chip.

**Note (non sono rilievi):** il controllo di banco.cpp r. 316 (voci 1.792-2.047 delle copie della pipeline a 0)
vale solo con memorie che partono da 0 (vero con `--x-initial 0` e nelle BRAM vere; con valori a caso dà un falso
allarme, per questo l'ho tolto nella prova a valori iniziali a caso). In banco.cpp i campi `plen`, `xn`, `tab`, `im`,
`xb` di `Viste` si leggono ma non si usano (pulizia, *advisory*).

## Come è girata la skill, e cosa non è indipendente

| Passo della skill | Cosa è successo |
|---|---|
| Preambolo (`gstack-skill-start`) | fatto (`SKILL_START_PROTO: 1`, `TELEMETRY: off`, `SESSION_KIND: interactive`). Nessun blocco di istruzioni. Telemetria: no (regola del compito). |
| Step 1 | base = `2f3325e2` (genitore del bersaglio); `gstack-review-log --start review` e `--start edge-case-audit` fatti. Lo strumento confronta con HEAD, che contiene altri lavori (idee-fable, ko-fine): `DIFF_LINES` 17.846, 10 specialisti scelti, `multi-agent`. Ho guardato solo i file del bersaglio (2.501 righe). Codex: `not_installed`. |
| Step 1.5 (piano) | piano = `PROGETTO-fase3.md` §2-§4 (dato dal compito); confronto voce per voce sopra (M1 viene da qui). Scarti dichiarati dal piano (copertura contata dal generatore, L ≥ 3 invece di 6, traccia ordinata per Vcycle invece della coda di L + h_max + 1): dichiarati nel documento. |
| Step 2 / 2.5 | `checklist.md`, `blocker-gate.md`, `secondary-flows.md` letti; nessuna PR, nessun commento di bot. `PR type: mixed`. |
| Step 3.5 | `gstack-gate-diff`: `listed=14 eligible=13 inspected=13 unread=0 tagged={RH-13:10,RH-14:2}`. Nei file del bersaglio: RH-13 sono solo `# noqa: E402` (import dopo `sys.path`) e i `lint_off` di Verilator per bit non usati; `test_v2.py` aggiunge prove e cambia un commento. RH-14 e gli altri RH-13 sono di commit fuori dal bersaglio. **Gate edits: none detected nel bersaglio** (13 letti). `banned-terms`: nessuna lista. |
| Step 3.6 | 2 lezioni (costo di N1 per k; scritture del modo veloce): la prima conferma i conti di N1 rifatti sopra. Ricerche web: nessuna (non servivano). |
| Step 4 (passo critico) | fatto: lettura riga per riga di RTL e banco, confronto con ISA §1-§8 e `isa.csv`; giro di lato sui campi (M2, B2). |
| Step 4.5 specialisti (10: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting) | **non lanciati come agenti separati:** nella sessione non c'è lo strumento Agent e `claude -p` risponde "Claude Code isn't signed in inside this container" (provato oggi). Le liste le ho applicate io nello stesso filo: *testing* → M1, M2, B1, B2; *state-machines* → macchina FERMO/PREP/CORSA (avvio solo da fermo, VCPL = 0 torna a fermo, comandi in corsa: provati da `prova_comando_in_corsa` in preparazione e in corsa; il ramo VCPL = 0 non ha prova, nessun programma lo usa); *api-contract* → `CL-bozza.md` contro `fnx_macchina.sv`/`fnx_core.sv` (uguali, tranne B1); *maintainability/simplification* → solo note advisory; *security, data-migration, design, performance* → niente (nessuna rete, segreto, schema o interfaccia; `subprocess` con liste, senza shell). **Non è una copertura indipendente.** |
| Step 4.7 (prove) | letti `qa/sections/exploratory.md`, `scope.md`, `system-functional.md`; superficie funzionale (prove a riga di comando). Prove sopra; tre registrate con `gstack-qa-evidence` in `/tmp/rev-f3-p3/qa/.qa-evidence/001, 003, 005`. Guasti e prove mie in `/tmp/rev-f3-p3/` (copie, file veri non toccati). |
| Step 4.8 audit dei casi limite | in linea (stesso motivo degli specialisti). Codex `not_installed`, quindi `gstack-outside-voice` non disponibile: copertura esterna mancante. Casi provati: valori iniziali a caso nel RTL (passa); L = 3 (passa); programmi più lunghi di 255 istruzioni e `NOP` lunghi (solo da Rocket, B2). Nessun rilievo nuovo oltre a quelli sopra. |
| Step 5 (correzioni) | non fatte: il compito vieta di cambiare i file. Solo rapporto. Ai punti di scelta della skill: nessuna domanda è servita. |
| Step 5.8 | `gstack-review-log --finish` fatto: `issues_found`, 0 critici, 4 informativi (scala gstack: CRITICAL = errore che rompe; i miei MEDIO e BASSO sono INFORMATIONAL), `completed: true`. |

Pre-Landing Review: 4 issues (0 critical, 4 informational).
Gate edits: none detected (13 listed nel bersaglio, 13 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c, cpp).

Giro 1: CRITICO 0, ALTO 0, MEDIO 2 (M1, M2), BASSO 2 (B1, B2). Esito: **PULITO**. Le correzioni di M1 e M2, se
fatte, vanno rilette da un revisore nuovo.
