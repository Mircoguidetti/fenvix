# gstack `review` completa su P3-P7, giro 5 (correzione del giro 4), 21/12/2026

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, Verilator 5.054, 4 core, 21/12; copie, programmi e log in
  `/tmp/gstack-p8-giro5/`):**
  - lettura riga per riga del commit `906db119` rispetto a `b83e8d1e` sui file del bersaglio (su `lab/rtl-fpga/fase3`
    e `docs/rtl-fpga/fase3` il commit tocca solo `test_n1.py`, `test_guasti_rtl.py`, `CL-bozza.md`,
    `P3-P7-core-rtl.md` e i due rapporti del giro 4; `git diff 906db119 HEAD` su quelle cartelle è vuoto), e lo stato
    finale di `fnx_macchina.sv` e `fnx_core.sv` (porta dell'host per intero), `banco.cpp` (`scrivi`, `leggi`,
    `carica`, `scambi`, `confronta_stato`, `br_comando_in_corsa`), `rtl.py`, `test_n1.py`, `test_guasti_rtl.py`, contro
    il contratto di `CL-bozza.md` e la sua tabella riga per riga;
  - prove su una copia del commit (`git archive 906db119` in `/tmp/gstack-p8-giro5/repo`, librerie costruite lì, non in
    `banco/costruito/`): `test_n1.py` **10 prove passate** (due volte, la seconda come cattura QA 001);
    `test_dirette.py` **25 passate, 19 saltate** (riga finale identica a `/tmp/giro4/n1_dirette.log`);
    `test_caso.py --L 6` (riga del risultato **identica** a `/tmp/giro4/caso_L6.log` tolto il tempo: 177 s);
  - gli 11 guasti nuovi: nei log dell'autore `/tmp/giro5/guasti_*.log` tutti presi, ognuno dall'asserzione della riga
    che nomina; per i 3 col messaggio vuoto ho trovato la riga con `prog/dove_preso.py` (sotto);
  - 11 guasti miei (`prog/guasti_miei.py`, stesso meccanismo di `test_guasti_rtl.py`: copie in una cartella
    temporanea, librerie da capo, `prove()` del commit con 40 programmi 3 × 3, i 4 larghi e le 10 prove di
    `test_n1.py`; prima riga "senza guasti: tutte le prove passano" in tutti e due i processi): 6 presi, 5 non presi;
  - per i 5 non presi, una prova piccola (`prog/prova_buchi.py`) che sul commit dà il valore del contratto (cattura QA
    002) e su ognuno dei 5 guasti no (`buchi_*.log`, `buchi_e_*.log`);
  - i numeri di `P3-P7-core-rtl.md` e `CL-bozza.md` toccati dal commit: 86 voci in `GUASTI` (contate con `ast`;
    75 prima), 29 + 29 + 28 presi e 0 non presi nei log, tempi 1.504 + 1.513 + 1.485 s, 10 funzioni `prova_`.
- **NON verificato:** `test_guasti_rtl.py` intero non l'ho rifatto (un altro revisore lavora sulla macchina; il commit
  aggiunge solo asserzioni a `test_n1.py`, quindi un guasto preso prima resta preso; ho letto i log dell'autore e
  rifatto io i casi nuovi); `test_caso.py --L 8 / 14`, PicoRV32 e Rocket non rifatti (il commit non tocca RTL,
  banco, `rtl.py`, `genera.py`, `test_caso.py`: `git diff --stat b83e8d1e 906db119 -- lab/rtl-fpga/fase3` dà solo
  `test_n1.py` e `test_guasti_rtl.py`, e nessun altro file importa `test_n1`); sintesi e FPGA vera (nessuno può oggi).

## Skill e revisore

- Skill: gstack `review` (`~/.claude/skills/gstack/review/SKILL.md` **v1.0.0**, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`, letta ed eseguita per intero: SKILL.md, preambolo, `plan-completion.md`,
  `full-workflow.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`, le liste degli
  specialisti (`testing`, `testing-reliability`, `cross-cutting`, `security`, `api-contract`, `data-migration`,
  `performance`, `state-machines`, `maintainability`, `simplification`, `reliability`, `targeted`), QA
  `exploratory.md`, `scope.md`, `system-functional.md`, `templates/functional-report-template.md`.
- Chi: un'istanza di Claude (Opus 5.5) che ha ricevuto i file e le domande del compito. Nessun file del repo cambiato
  tranne questo rapporto; niente commit né push.
- **Specialisti non lanciati come agenti separati:** in questa sessione non c'è lo strumento Agent. Lo strumento della
  skill dice "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
  testing, maintainability, simplification, cross-cutting."; li ho eseguiti io, uno per uno, nello stesso filo
  (tabella in fondo). **Non è una copertura indipendente.** Lo stesso per l'edge-case audit (fatto in linea).
  Codex: `CODEX_MODE: not_installed` (copertura esterna della skill mancante; il revisore esterno è l'altra istanza
  che lavora in parallelo).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO** provati.

La correzione chiude i rilievi del giro 4 (gli 11 comportamenti elencati sono provati, gli 11 guasti nuovi sono presi
dalla riga giusta, e anche i guasti dei revisori del giro 4 che non avevano un gemello nella lista ora sono presi) e
non rompe niente. Ma la tabella riga per riga nuova di `CL-bozza.md` (e la riga N1 di `P3-P7-core-rtl.md`) dice
provate ancora alcune cose che nessuna prova guarda: 5 guasti miei non presi (BASSO 1 e 2). Il RTL è giusto in tutti e
5 i casi (prova piccola sul commit).

## Domanda 1: la correzione chiude i rilievi del giro 4? Sì per gli 11 casi elencati; la tabella nuova non è vera in tutte le righe

Gli 11 guasti nuovi, nei log dell'autore, presi dall'asserzione del comportamento che nominano:

| Guasto | Riga di `CL-bozza.md` | Preso da |
| --- | --- | --- |
| avvio scritto in corsa senza errore | regola 1, avvio | `('avvio scritto in corsa', 0)` (`test_n1.py` r. 279) |
| lettura di un core in preparazione senza errore | regola 1, preparazione | `('lettura di un core in preparazione', 0)` (r. 272) |
| VCPL scritto in preparazione | regola 1, preparazione | `('VCPL in preparazione', 49, 49, 1, 40)` (r. 268) |
| errori spenti in preparazione | regola 1, preparazione | `errori spenti in preparazione: 0b00001, attesi 0b00011` (r. 256) |
| errori letti 0 in corsa | letture della macchina | `('errori letti in corsa', 0, 3)` (r. 259) |
| Vcycle fatti letti 0 in corsa | letture della macchina | `('Vcycle fatti in corsa', 0, 6, 0, 5)` (r. 277) |
| scrittura degli errori che spegne tutto | "i bit scritti a 1 si spengono" | r. 262 `assert m.leggi_host(0, A_ERR) == 0b00010` (mio `dove_preso.py`) |
| Vcycle con VCPL 0 non contato | Vcycle fatti, VCPL 0 | r. 287 `assert m.leggi_host(0, A_NVC) == n0 + 3 ...` (mio `dove_preso.py`) |
| buffer XSEND letto in ordine rovescio | buffer in ordine di emissione | `['0x90333', '0x20222', '0x50111']` (r. 296) |
| memoria scritta anche oltre W | memoria ≥ W | `AssertionError: 0` (r. 61, messaggio = core 0) |
| core senza memoria che non legge 0 | regola 5 | r. 318 `assert m.leggi_host(0, ind(1, 1, 3)) == 0` (mio `dove_preso.py`) |

Guasti dei revisori del giro 4 che non avevano un gemello uguale nella lista, rifatti da me (`miei_*.log`):

| Guasto | Esito |
| --- | --- |
| gstack giro 4: `if (MEM)` → `if (1'b1)` (il core senza memoria ha la memoria) | preso, r. 318 |
| gstack giro 4: registro 5 = `nvc + (stato != FERMO)` | preso, `('Vcycle fatti in corsa', 6, 6, 0, 5)` |
| esterno giro 4: errori letti 0 solo con `corre` | preso, `('errori letti in corsa', 0, 3)` |

La tabella riga per riga di `CL-bozza.md` r. 13-26: vera per le righe 15, 17, 18, 19, 20, 21, 23-26 e per la frase
"per ogni riga c'è almeno un guasto che la rompe ed è preso" (ogni riga ha almeno un guasto preso nella lista). **Non
vera in tutto** per la riga 22 (regola 1 in preparazione: BASSO 1) e per la riga 16 (programma, lettura a 64 bit:
BASSO 2).

## Domanda 2: la correzione ha rotto qualcosa? No (provato)

- **Prove nuove giuste per il motivo giusto.** Tempi rifatti dalla porta (`banco.cpp` r. 465-475, `fnx_macchina.sv`
  r. 55-58, 61-87): `scrivi(A_AVVIO)` è il fronte 0 (FERMO → PREP, `pcnt` 0); preparazione ai fronti 1-4 (`pcnt` 0-3,
  `prep_fine` al fronte 4). Con `quando` 1 la richiesta cade al fronte 2 (`stato` = PREP): VCPL ed errori scritti e
  lettura di un core sono davvero in preparazione, e la lettura dopo la scrittura (fronte 3) è ancora in preparazione,
  quindi `x == V` in r. 268 è una lettura di VCPL in preparazione. Con `quando` 8 la richiesta cade al fronte 9, in
  corsa (V = 40). Il conto dei Vcycle: avvio (1), 4 comandi in corsa (2-5) → `n0` = 5 (lo dice il messaggio del
  guasto: `..., 5)`), poi `n0 + 1`, `n0 + 2` dopo l'avvio scritto in corsa, `n0 + 3` dopo il Vcycle con VCPL 0. Lo
  scontro x accende il bit 1 nel primo Vcycle (r. 251), e con `plen` = 0 nei 3 core i Vcycle dopo non ne fanno altri.
- **Il buffer in ordine:** il banco legge le voci in una mappa per casella (`banco.cpp` r. 273-276), quindi il guasto
  "ordine rovescio" lo prende solo r. 296: è la prova che mancava, e la prende.
- **Guasti nuovi che provano quello che dicono:** ognuno cambia solo la riga del comportamento che nomina
  (`prepara` controlla `testo.count(vecchio) == 1`). "errori/Vcycle fatti letti 0 in corsa" usano `occupato`
  (preparazione e corsa): il nome dice "in corsa" ma il guasto è più largo, ed è preso dalla lettura in corsa (r. 259,
  277); non cambia l'esito.
- **Nient'altro cambia:** RTL, banco, `rtl.py`, `genera.py`, `test_caso.py`, `test_dirette.py` uguali a `b83e8d1e`;
  `test_dirette` e `test_caso --L 6` danno le righe del giro 4; `test_n1.py` passa.
- **Cambi dei controlli ("gate"):** `gstack-gate-diff b83e8d1e`: `GATE_SUMMARY: listed=4 eligible=0 inspected=0
  unread=0 tagged={}`; i 4 pezzi sono le aggiunte a `test_guasti_rtl.py` e `test_n1.py`, senza righe tolte e senza
  etichette: nessuno allenta un controllo.

## Domanda 3: i numeri e le frasi dei documenti sono veri? Sì, tranne le frasi dei rilievi BASSO 1 e 2

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_n1` | 10 prove (`P3-P7` r. 60, `CL-bozza` r. 9) | 10 funzioni `prova_`; "test_n1: 10 prove passate" |
| guasti | 86 guasti, 86 presi, 1.504 + 1.513 + 1.485 s | 86 voci (`ast`), log 29 + 29 + 28 presi, 0 non presi, nessuno per `RuntimeError`, tempi uguali; bit 4 acceso (0b10000) in `guasti_0.log` |
| "11 guasti dei revisori non presi" (`P3-P7` r. 137) | 11 | contati per comportamento: 5 (gstack) + 9 (esterno) guasti, 11 comportamenti diversi; l'elenco fra parentesi ne nomina 10 perché mette insieme i due del core senza memoria (legge un valore, scrive): giusto nel conto |
| giro 4 nella tabella | 0/0/0/1 e 0/0/0/1, PULITO | uguale ai due rapporti del giro 4 |
| "rifatti quei due (`/tmp/giro5/`)" | `test_n1.py` e `test_guasti_rtl.py` | in `/tmp/giro5/` ci sono solo i 3 log dei guasti; la loro prima riga "senza guasti: tutte le prove passano" corre anche tutte le 10 prove di `test_n1`; io l'ho rifatto: passa |
| "le prove a caso, dirette e dei chip non usano quei file" | — | vero: `grep test_n1` in `fase3` lo trova solo in `test_guasti_rtl.py`; `test_dirette` e `test_caso --L 6` danno le righe del giro 4 |
| `test_caso --L 6`, `test_dirette` | 209 programmi, 627 Vcycle, ...; 25 + 19 | identici (sopra) |
| riga N1: "registri della macchina in preparazione e in corsa: stato, ciclo, VCPL, errori e Vcycle fatti letti giusti, VCPL, errori e avvio scritti senza effetto e con il bit 0" | | **non vero per preparazione: ciclo, errori e Vcycle fatti mai letti, avvio mai scritto**: BASSO 1 |
| `CL-bozza` r. 16 (programma verificato) | | **lettura a 64 bit non provata**: BASSO 2 |

## Rilievi (provati)

### BASSO 1. Regola 1 in preparazione: `avvio` scritto e letture di errori, Vcycle fatti e ciclo non li guarda nessuna prova; la tabella (r. 22) e la riga N1 dicono di sì

- Dove: `docs/rtl-fpga/fase3/CL-bozza.md` r. 22: "regola 1, in preparazione e in corsa: scritture di core e macchina
  (VCPL, errori, avvio) senza effetto e con il bit 0, lettura di un core con il bit 0, letture della macchina giuste";
  `docs/rtl-fpga/fase3/P3-P7-core-rtl.md` r. 60: "registri della macchina in preparazione e in corsa: stato, ciclo,
  VCPL, errori e Vcycle fatti letti giusti, VCPL, errori e avvio scritti senza effetto e con il bit 0". Il contratto
  (`CL-bozza.md` r. 60-63): "A motore non fermo (preparazione o corsa) ... Lo stesso per una scrittura nei registri
  della macchina (anche `avvio`). Una lettura dei registri della macchina vale sempre".
- Codice delle prove: in preparazione (`quando` 1 o 3) le prove fanno solo: stato letto (r. 208), errori scritti
  (r. 255, si guarda `e`, non `x`), VCPL scritto e riletto (r. 267), lettura di un core (r. 271), registro di un core
  scritto (r. 112). `avvio` si scrive solo con `quando` 8, in corsa (r. 278); errori e Vcycle fatti si leggono solo
  con `quando` 8 (r. 258, 276); il ciclo solo con `quando` 6, 9, 20 (r. 213), tutti in corsa.
- Prova 1 (guasti non presi), `prog/guasti_miei.py`, log `miei_0.log` / `miei_1.log`:

  | Guasto (riga cambiata) | Comportamento scritto | Esito |
  | --- | --- | --- |
  | `fnx_macchina.sv` r. 57: `(!macch \|\| (h_we && !(stato == PREP && h_addr[3:0] == 4'd1)))` | `avvio` scritto in preparazione: bit 0 | NON PRESO |
  | r. 138: `(stato == PREP) ? 64'b0 : {59'b0, err}` | errori letti in preparazione: valgono | NON PRESO |
  | r. 140: `(stato == PREP) ? 64'b0 : {32'b0, nvc}` | Vcycle fatti letti in preparazione: valgono | NON PRESO |
  | r. 57: `(!macch \|\| (h_we && h_addr[3:0] <= 4'd3))` (scritture dei registri 4-15 in corsa senza bit 0) | "lo stesso per una scrittura nei registri della macchina" | NON PRESO |
  | r. 136: `(stato == PREP) ? 64'b0 : {32'b0, vcpl}` (controllo) | VCPL letto in preparazione | preso: `('VCPL in preparazione', 0, 40, 1, 40)` |

  (Il quarto guasto l'avevo chiamato nel programma "registri 2-15": la condizione `<= 3` lascia vietati 0-3, quindi
  in realtà toglie il bit 0 solo ai registri 4-15. La prova sotto usa il registro 5.)
- Prova 2 (i guasti cambiano davvero il comportamento e il RTL del commit è giusto), `prog/prova_buchi.py`: sul commit
  (cattura QA 002):

  ```text
  commit: avvio scritto in preparazione -> errori 0b00011 (atteso 0b00011)
  commit: errori letti in preparazione -> 0b00011 (atteso 0b00011)
  commit: Vcycle fatti letti in preparazione -> 3 (atteso 3)
  commit: scrittura del registro 5 (Vcycle fatti) in corsa -> errori 0b00001 (atteso 0b00001)
  ```

  sui guasti (`buchi_*.log`, `buchi_e_guasto.log`):

  ```text
  avvio scritto in preparazione senza errore: avvio scritto in preparazione -> errori 0b00010 (atteso 0b00011)
  errori letti 0 in preparazione: errori letti in preparazione -> 0b00000 (atteso 0b00011)
  Vcycle fatti letti 0 in preparazione: Vcycle fatti letti in preparazione -> 0 (atteso 3)
  scrittura dei registri 2-15 ...: scrittura del registro 5 (Vcycle fatti) in corsa -> errori 0b00000 (atteso 0b00001)
  ```

- Il ciclo letto in preparazione non ha nemmeno un valore scritto nel contratto (r. 57 dice solo "ciclo nel
  Vcycle"; il RTL tiene il valore del Vcycle prima fino a `prep_fine`, `fnx_macchina.sv` r. 74), quindi "ciclo letto
  giusto in preparazione" (`P3-P7` r. 60) non si può provare come è scritto.
- La scrittura dei registri 4-15 in corsa: la tabella r. 22 elenca solo VCPL, errori e avvio, quindi non la dice
  provata; ma la regola 1 la scrive e la lista "NON provato" (r. 27-30) non la nomina.
- Perché solo BASSO: è lo stesso tipo del BASSO dei giri 3 e 4: il RTL è giusto (prova 2), manca la prova e il testo
  dice che c'è; nessun programma valido dà un risultato diverso (il banco usa `o_stato`/`o_corre`, non questi
  registri). Conta per l'host vero, che leggerà errori e Vcycle fatti mentre aspetta, anche nei primi 4 cicli.
- Come si sistema: in `prova_porta_della_macchina` le 4 righe di `prova_buchi.py` (a, b, c, e: `comando_in_corsa`
  con `quando` 1 per `A_AVVIO`, `A_ERR`, `A_NVC` e con `quando` 8 per una scrittura di `A_NVC`) e i 4 guasti nella
  lista; togliere "ciclo" dalle letture in preparazione di `P3-P7` r. 60 o scrivere nel contratto cosa vale; oppure
  scrivere queste righe nella lista "NON provato".

### BASSO 2. Programma: la lettura con la porta del bit 63 non la guarda nessuna prova; la tabella (r. 16) la dice verificata

- Dove: `CL-bozza.md` r. 48 (contratto: "programma, [11:0] parola | 64 bit | 64 bit") e r. 16 ("memoria ...,
  programma, tabella, lunghezza | `prova_scrivi_e_rileggi`; caricamento e lettura completa a ogni Vcycle").
- Codice: `test_n1.py` r. 62-65 scrive e rilegge parole `x = rnd.randrange(1 << 63)`, quindi il bit 63 è sempre 0;
  la lettura completa a ogni Vcycle (`banco.cpp` r. 300-331, `confronta_stato`) legge solo registri e memoria, non il
  programma; la fotografia (`br_foto`, r. 418-426) nemmeno. La scrittura del bit 63 invece è provata (le `LUT` hanno
  63:60 = 1111 e girano uguali al modello: il mio guasto "programma scritto senza il bit 63" è preso con una traccia
  diversa al ciclo 6).
- Prova 1: guasto `fnx_core.sv` r. 328 `2'd2: h_rd = im_q;` → `2'd2: h_rd = {1'b0, im_q[62:0]};`: **NON PRESO**
  (`miei_0.log`).
- Prova 2 (`prova_buchi.py`, parola 0xF000000000000005 scritta e riletta a motore fermo): commit
  `0xf000000000000005`, guasto `0x7000000000000005`.
- Probabile causa: `br_leggi` dà un `long long` con segno e -1 per un errore (`banco.cpp` r. 499-501), quindi una
  parola col bit 63 torna negativa in Python; la prova l'ha evitata. Si prova con `& ((1 << 64) - 1)` come in
  `prova_buchi.py`.
- Perché solo BASSO: il RTL è giusto, la scrittura e l'esecuzione del bit 63 sono provate; la lettura del programma
  serve solo all'host per controllare il caricamento.
- Come si sistema: in `prova_scrivi_e_rileggi` una parola con il bit 63 a 1 (letta con la maschera) e il guasto nella
  lista; oppure scrivere in `CL-bozza.md` che la lettura del bit 63 non è provata.

## Note (non rilievi: nessun errore provato)

- `br_leggi` (`banco.cpp` r. 499-501) dà -1 sia per un errore della porta sia per una parola di 64 bit tutta a 1, e
  `rtl.Macchina.leggi_host` non distingue. Non è nel diff ed è solo nel banco; nessuna prova di oggi legge una parola
  così.
- [ADVISORY] Il programma dello scontro sul collegamento x è scritto tre volte in `test_n1.py` (r. 145-148,
  226-228, 244-246): una funzione piccola lo terrebbe in un posto solo (circa 6 righe in meno).
- [ADVISORY] Il docstring in cima a `test_n1.py` (r. 8-9) elenca ancora solo le letture (stato, ciclo, VCPL) e le
  scritture (VCPL, errori) in corsa; non dice di `prova_porta_della_macchina`. Non è falso.
- "il core non azzera niente da solo ... non per la memoria" (`CL-bozza.md` r. 27-28) è prudente: la memoria scritta
  dalle `LST` resta fra due Vcycle ed è confrontata col modello a ogni Vcycle (`confronta_stato` r. 320-325;
  `prova_core_senza_memoria` r. 319 la rilegge dopo 2 Vcycle). Dire meno del vero non è un errore.

## Come è girata la skill

| Passo | Cosa è successo |
| --- | --- |
| Preambolo | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, nessun blocco di istruzioni. |
| Step 0-1 | Ramo `claude/agenti`. Base = `b83e8d1e` (dal compito; non su `origin`). `gstack-review-log --start review` e `--start edge-case-audit` fatti. `contributor-mode`: spento (autore non classificabile). `gstack-review-precision select --all-specialists`: confronta con HEAD, che ha anche lavori di altri thread entrati con i merge (6.020 righe, `multi-agent`, 10 specialisti); nel bersaglio i file letti per intero sono quelli in cima. |
| Step 1.5 | Piano = i due rapporti del giro 4 (rilievo e note) e il messaggio del commit: voce per voce nella domanda 1, fatte. Scope Check: CLEAN (`Diff read: full` sui 4 file del bersaglio; gli altri file del range sono di altri thread: fase3a, luce-giro5-ia). Cambi non dichiarati: nessuno. |
| Step 2 / 2.5 | `checklist.md` (PR type: mixed, tutte le categorie), `blocker-gate.md`, `secondary-flows.md`, `specialist-dispatch.md` letti. `REVIEW_BOTS: skip` (gh non autenticato, GraphQL non disponibile). |
| Step 3.5 | `GATE_SUMMARY: listed=4 eligible=0 inspected=0 unread=0 tagged={}`: solo aggiunte, nessun controllo allentato. `banned-terms`: nessuna lista. `approval-classes`: non leggibile (base non su `origin`), nessuna classe dichiarata. |
| Step 3.6 | 2 lezioni (costo di N1 per k; scritture del modo veloce): nessuna tocca il diff. Aside non c'è; ricerche web non servivano (nessuna correzione con librerie da scegliere). |
| Step 4 | Passo critico (Pass 1 e 2): nessun CRITICO. Valori speciali (`-1` di `br_leggi`: nota), effetti globali (`FNX_ISA` messo a 2 da `_test_modello`, come prima), ordine delle chiamate (`br_comando_in_corsa` come prima), condizioni allargate: nessuna. I BASSO 1 e 2 sono "Completeness Gaps" (Pass 2). Sideways sweep: cercate tutte le letture e scritture della porta in `test_n1.py` per ogni registro della macchina e ogni spazio del core (da qui i 2 rilievi). |
| Step 4.5 specialisti (nello stesso filo) | *testing*: prove nuove con la prova del rosso (11 guasti presi dalla riga giusta); buchi: BASSO 1 e 2, con le prove già scritte (`prova_buchi.py`); *api-contract*: nessuna firma cambiata: NO FINDINGS; *security*: nessuna rete, segreto o permesso, `subprocess` con liste: NO FINDINGS; *data-migration*: niente schemi: NO FINDINGS; *design*: `SCOPE_FRONTEND=false`, non si applica; *performance*: la prova nuova aggiunge 7 Vcycle da 40 cicli, uno con VCPL 0 e uno del buffer: NO FINDINGS; *state-machines*: `SCOPE_STATE_MACHINE=false`, FERMO/PREP/CORSA non cambiata: NO FINDINGS; *maintainability*: la nota sul docstring [ADVISORY]; *simplification*: il programma dello scontro ripetuto [ADVISORY]; *cross-cutting*: nessun buco fra le categorie oltre ai BASSO 1 e 2 (nota su `-1`). Punteggio degli specialisti 9,0. |
| Step 4.7 prove | Superficie funzionale (prove a riga di comando). `gstack-qa-evidence` in `/tmp/gstack-p8-giro5/qa/`: cattura 001 `test_n1.py` (`complete`, uscita 0, "test_n1: 10 prove passate"), cattura 002 `prova_buchi.py` sul commit (`complete`, i 5 valori del contratto), `materialize` fatto. I guasti e le prove sui guasti sono nei log fuori dalle catture. |
| Step 4.8 casi limite | In linea (niente strumento Agent). `CODEX_MODE: not_installed`: copertura esterna mancante. EDGE-CASE AUDIT (inline): letture e scritture a ogni fase del Vcycle (fermo, preparazione, corsa), VCPL 0, buffer con caselle non in ordine, memoria a W e oltre, core senza memoria, parola di programma a 64 bit: NO FINDINGS oltre ai BASSO 1 e 2. |
| Step 5 | Nessuna correzione (il compito vieta di cambiare i file): solo rapporto. Nessun salto precedente da riusare (`gstack-review-read`). |
| Step 5.8 | `gstack-review-log --finish` per `review` (`issues_found`, 0 critici, 2 informativi, `completed: true`) e per `edge-case-audit` (`in-host`, `clean`, esterno `unavailable`). |

Pre-Landing Review: 2 issues (0 critical, 2 informational)
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/CL-bozza.md:22 — regola 1 in preparazione (`avvio` scritto, errori e Vcycle fatti letti) e scritture dei registri 4-15 in corsa senza prova; anche `P3-P7-core-rtl.md`:60 (con il ciclo, che in preparazione non ha un valore scritto): 4 guasti non presi.
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/CL-bozza.md:16 — lettura del programma a 64 bit: il bit 63 non lo rilegge nessuna prova (`test_n1.py`:63 `randrange(1 << 63)`): 1 guasto non preso.

Gate edits: none detected (4 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none).

## Divisione dei punti

- **Confermati:** gli 11 comportamenti del rilievo del giro 4 provati e i loro 11 guasti presi dalla riga giusta; i
  guasti dei revisori del giro 4 senza gemello ora presi; le righe 15, 17-21, 23-26 della tabella; i numeri di
  `P3-P7-core-rtl.md` toccati dal commit (10 prove, 86/86, tempi, giro 4 nella tabella); `test_dirette` e
  `test_caso --L 6` uguali al giro 4; nessun controllo allentato.
- **Corretti (con la prova):** la riga 22 della tabella e la riga N1 di `P3-P7` r. 60 per la preparazione e per i
  registri 4-15 (BASSO 1); la riga 16 per la lettura a 64 bit (BASSO 2).
- **Aperti:** i BASSO 1 e 2; quello che è nella sezione "NON verificato" (guasti interi, L 8 / 14, chip, sintesi).

Giro 5: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2. Esito: **PULITO**.
