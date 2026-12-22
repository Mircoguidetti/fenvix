# gstack `review` completa su P3-P7, giro 3 (correzioni del giro 2), 21/12/2026

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, Verilator 5.054, 4 core, 21/12, log in `/tmp/gstack-p8-giro3/`):**
  - lettura riga per riga del commit `278adc52` rispetto a `89006eda` sui file del bersaglio (il commit tocca solo
    8 file, tutti di P3-P7; su `lab/rtl-fpga/fase3` e sui due documenti `git diff 278adc52 HEAD` è vuoto), e lo stato
    finale di `fnx_core.sv`, `fnx_nodo.sv`, `fnx_macchina.sv`, `fnx.vlt`, `banco.cpp`, `rtl.py`, `test_n1.py`,
    `test_guasti_rtl.py`, contro ISA.md §2, §3, §5, §7 e `isa.csv`;
  - tutte le prove rifatte su una copia del commit (`git archive 278adc52` in `/tmp/gstack-p8-giro3/wt`, librerie
    costruite lì, non in `banco/costruito/`): `test_n1.py` (**8 prove passate**, due volte), `test_dirette.py`
    (**25 passate, 19 saltate**), `test_caso.py --L 6`, `--L 8`, `--L 14` (riga del risultato **identica** al log
    dell'autore `/tmp/giro3/caso_L*.log`, tolto il tempo), `test_guasti_rtl.py` intero in 3 parti (**69/69 presi**,
    più `bit_coda_vuota` 0b10000), Rocket piccolo (`prova_v2.py --rtl --cicli-rif 24000 --ogni-n1 12000`: tutto
    uguale, **36.972.627** cicli RTL) e PicoRV32 intero (`--pico ... --rtl`: tutto uguale, **406.420.983** cicli RTL,
    firmware "ok" come la fase 1);
  - 7 guasti miei nuovi (sotto) e una prova della durata del Vcycle con VCPL 0, 1, L e 65.542.
- **NON verificato:** la sintesi e la FPGA vera (nessuno può, oggi); l'orario d'inizio del primo giro del codice
  (già aperto al giro 2, non cambiato); il testo del messaggio d'errore del banco prima del cambio dichiarato in fondo a
  `P3-P7-core-rtl.md` (il commit ha solo la versione finale: ho controllato che la condizione finale sia giusta e che i
  log dell'autore siano coerenti con un cambio del solo testo, sotto).

## Skill e revisore

- Skill: gstack `review` (`~/.claude/skills/gstack/review/SKILL.md` **v1.0.0**, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`, letta ed eseguita per intero: SKILL.md, preambolo, `plan-completion.md`,
  `full-workflow.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`,
  `greptile-triage.md` (inizio, poi `REVIEW_BOTS: skip`), le liste dei 10 specialisti (`design-checklist.md`:
  intestazione, `SCOPE_FRONTEND=false`), `qa/sections/exploratory.md`, `scope.md`, `system-functional.md`.
- Chi: un'istanza di Claude (Opus 5.5) che ha ricevuto solo i file e le domande. Nessun file del repo cambiato tranne
  questo rapporto; niente commit né push.
- **Specialisti non lanciati come agenti separati:** in questa sessione non c'è lo strumento Agent. La skill dice
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting."; li ho eseguiti io, uno per uno, nello stesso filo (tabella in
  fondo). **Non è una copertura indipendente.** Lo stesso per l'edge-case audit (fatto in linea). Codex:
  `CODEX_MODE: not_installed` (copertura esterna della skill mancante).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO** provati.

Le correzioni chiudono tutti i rilievi del giro 2, non ho trovato niente che si sia rotto, e i numeri e le frasi dei
due documenti che ho rifatto sono veri. Restano solo note (sotto), nessuna con un errore provato.

## Domanda 1: le correzioni chiudono i rilievi del giro 2? Sì, tutti (confermati)

| Rilievo del giro 2 | Prova mia | Esito |
| --- | --- | --- |
| `NOP #n` provato solo fino a 497 (BASSO 1 esterno) | `prova_nop_lunghi` mette n = 300, 511, 512, 4.095, 4.096, 32.768, 65.535 (ogni bit dei 16 è a 1 almeno una volta) con un SET dopo; il banco confronta il ciclo di ogni SET col modello. Guasti dell'autore presi **per il motivo giusto** (rifatti): 9 bit "traccia diversa al ciclo visibile 820 ... RTL p 3 = 512" (il SET dopo `NOP #512`, che a 9 bit dura 1 ciclo: 813 + 1 + 6 = 820), 15 bit "ciclo visibile 9526 ... p 6 = 32768". Guasti miei: **NOP a 10 bit preso** ("ciclo visibile 2355 ... p 4 = 4095"), **bit 13 del campo a 0 preso** ("ciclo visibile 99637 ... p 7 = 65535"). | chiuso |
| buffer degli XSEND usato al più per 133 voci (BASSO 2 esterno) | `prova_buffer_xsend_pieno`: 4.096 XSEND in un core, caselle 0-4.095, tre consegnate (r1716, r1717, r2040), e il banco legge e consegna tutte le 4.096 voci (`banco.cpp` r. 272-283: una casella che manca ferma la prova). Guasto dell'autore `XD = 256`: preso ("il buffer ... ha 0 voci, il programma ne emette 4096": `xn` a 9 bit torna a 0). Il guasto **del revisore esterno del giro 2** (indice a 8 bit, conto giusto: `xb[{4'b0, xn[7:0]}]`), che `XD = 256` non rifà: **preso** ("RTL: casella non scritta (1)"). Guasto mio "valore sbagliato nelle voci ≥ 2.048" (lettura dell'host): **preso** ("r2040: RTL V 4661, modello V 4660"). | chiuso |
| frase sui tori (BASSO 1 gstack, BASSO 3 esterno) | `P3-P7-core-rtl.md` r. 17-18 ora: "NON provati: tori più grandi di 8 × 8 (nessuna prova, nemmeno Rocket, che è 8 × 8) e più di 2 FPGA". Vero: `test_caso` arriva a 8 × 8 e F = 2 (riga dei tori nel log), Rocket è 8 × 8 con F = 1 (log mio). | chiuso |
| durata del Vcycle non controllata (nota esterna) | `banco.cpp` r. 213-216: `corsa != VCPL` o `guardia + 1 != VCPL + 4` ferma la prova. Contato a mano: `scrivi(A_AVVIO)` porta a PREP con `pcnt = 0`; il ciclo del banco fa 4 giri di preparazione (`pcnt` 0-3) e VCPL giri di corsa, l'ultimo esce senza `++guardia`, quindi `guardia + 1` = VCPL + 4 e `corsa` = VCPL. Provato: VCPL 0, 1, 6 (= L) e 65.542 (dopo `NOP #65535`) passano, e i cicli RTL del Vcycle crescono esattamente di VCPL (2.119, 2.120, 2.125, 67.661). Guasti: "un ciclo più lungo" e "più corto" presi dal controllo; miei "un ciclo più lungo solo con VCPL > 1.000" (**preso**, "4001 cicli di corsa ... attesi VCPL = 4000") e "solo con VCPL > 50.000" (**preso**, "107837 ... attesi 107836"); "preparazione lunga NPREP 5" **preso** ("31 in tutto"). | chiuso |
| commento del predicato (nota gstack) | `genera.py` r. 330: "predicato: bit 0 di V[c] (ISA §3, isa.csv)"; `isa.csv`: "se il bit 0 di c e 1"; ISA r. 112 "(valore b, predicato c)". Il codice non è cambiato (solo commento). | chiuso |
| "senza scontro" provato solo in x (nota gstack) | `test_n1.py` r. 156-160: dentro il ciclo dei 3 casi, lo stesso programma con `NOP #2` al posto di `NOP #1` (il secondo SEND un ciclo dopo) corre su modello e RTL (`m.vcycle()`: confronto ciclo per ciclo, ed errori 0 controllati dal banco). Contato sui tre tori: x (3 × 1) e y (1 × 3), il SEND di 1 entra al ciclo L + 2 sul collegamento 1→2 quando quello di 0 è già nel nodo 2; due arrivi (2 × 1): arrivi nel core 1 a L + 1 e L + 2. Passa (8 prove). | chiuso |

## Domanda 2: le correzioni hanno rotto qualcosa? No (provato)

- **Prove nuove che passano per il motivo sbagliato:** no. Ognuna fallisce con il guasto che deve prendere e con il
  messaggio giusto (tabella sopra). `prova_nop_lunghi` controlla alla fine solo `V[7] = 65.535`, ma la parte vera la
  fa il confronto della traccia (prova: i 4 guasti NOP presi tutti con "traccia diversa" al ciclo del SET giusto).
- **Controllo della durata sbagliato per qualche VCPL:** no. Vale anche ai bordi (VCPL 0: la macchina passa da PREP
  a FERMO, `corsa` = 0, 4 giri) e con VCPL grandi (107.836 nella prova dei NOP, 4.108 in quella del buffer, 4.000 nei
  programmi larghi, 587 PicoRV32, 1.232 Rocket); il banco legge `vcpl` dal programma, la macchina lo prende in 32 bit.
  Rocket rifatto con il banco finale: tutto uguale, stessi cicli RTL (36.972.627).
- **Guasti nuovi che non provano quello che dicono:** no. "NOP 9 e 15 bit" li prende la prova dei NOP (sopra);
  "buffer di 256 voci" la prova del buffer pieno (per il conto: con `XD = 256` il contatore ha 9 bit); "Vcycle un
  ciclo più lungo" il controllo della durata. Il guasto del buffer dell'autore è più debole di quello del revisore del
  giro 2 (si vede dal conto, non dalle voci), ma anche quello del revisore è preso (sopra).
- **Programmi validi accettati come prima:** `test_caso` a L 6, 8, 14 dà le stesse righe dell'autore (209, 180, 167
  programmi; ogni voce di copertura uguale), `test_dirette` lo stesso (25 + 19).
- **Nessun cambio dei controlli ("gate"):** nel bersaglio `gstack-gate-diff` elenca 2 pezzi di `test_n1.py` senza
  etichetta; letti: aggiungono prove e allargano "senza scontro" a 3 casi, nessuno allenta un controllo. Il banco
  aggiunge un controllo (durata), non ne toglie.

## Domanda 3: i numeri e le frasi dei documenti sono veri? Sì (rifatti dove si può)

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_caso --L 6 / 8 / 14` | 209 / 180 / 167 programmi, 627 / 540 / 501 Vcycle, LLD dopo LST 1.004 / 1.002 / 1.005, "NOP n ≥ 256" 24, "programma > 2.048" 17; 220 / 254 / 254 s | righe identiche tolto il tempo; tempi miei 464 / 494 / 496 s con 3 corse insieme e i guasti in parallelo (i tempi dell'autore coincidono con i suoi log `/tmp/giro3/`) |
| `test_dirette` | 25 passate, 19 saltate (15 con L 1-2, 4 con isa 1 o R ≠ 2.048) | uguale (L 1: 2, L 2: 13; isa 1: 3, R 8: 1) |
| `test_n1` | 8 prove | 8 prove passate (8 funzioni `prova_`) |
| guasti | 69, 69 presi, 813 + 916 + 1.018 s | 69 voci in `GUASTI` (contate), 23 + 23 + 23 presi, 0 non presi; 1.263 + 1.375 + 1.508 s con la macchina carica; i tempi dell'autore sono quelli dei suoi log |
| 9 guasti dei campi tagliati | 11 bit, base 6, casella 6 e 8, core 4, NOP 8/9/15, registro 6 | 9 voci `campo:` nella lista; tutte prese |
| campi in cima (r. 12-18) | NOP fino a 65.535 e buffer pieno nelle prove dirette, "di più non si può" | `NOP #n` ha 16 bit (`isa.csv` 47:32); un programma ha al più P = 4.096 parole e non ha salti, quindi al più 4.096 XSEND per Vcycle: vero |
| PicoRV32 | 406.420.983 cicli RTL, 814 Vcycle/s (circa 13 min), 126 letture N1, circa 2% | dal log dell'autore: 621.533 / 814 = 764 s (12,7 min); 126 × 0,1 / 764 = 1,6% ("circa il 2%"); corsa mia: 406.420.983 cicli, tutto uguale, firmware "ok" (sezione "Chip") |
| Rocket | 36.972.627 cicli RTL, 73 Vcycle/s (circa 5 min 30 s), 3 letture, l'ultima 7,0 s, circa 6,3% | corsa mia: 36.972.627 cicli, tutto uguale (74 Vcycle/s, ultima lettura 7,2 s); 24.000 / 73 = 329 s; vedi nota sul 6,3% |
| giri della revisione | giro 2: 0/0/0/1 e 0/0/0/3, PULITO | uguale ai due rapporti del giro 2 |
| `CL-bozza.md` | "8 prove" | uguale; le altre righe non sono cambiate e corrispondono al RTL (`fnx_macchina.sv` r. 56-58, 85-87; `fnx_core.sv` r. 306-322) |

### Chip

- Rocket piccolo, codice del commit: `FNX-IR ... sha256 4041872d83d8be5f`, "core RTL: effetti uguali al modello a ogni
  ciclo e stato intero uguale a ogni Vcycle (24000 Vcycle, 36972627 cicli RTL); letture complete ...: 3 ..., l'ultima
  in 7.2 s" (`/tmp/gstack-p8-giro3/rocket.log`, 8 min 7 s).
- PicoRV32 intero, codice del commit: "core RTL: effetti uguali al modello a ogni ciclo e stato intero uguale a ogni
  Vcycle (621533 Vcycle, 406420983 cicli RTL); letture complete ...: 126 ..., l'ultima in 0.1 s"; firmware "ok", fine
  3331305460, uguale alla fase 1; 1.055 Vcycle/s con la macchina quasi libera (`/tmp/gstack-p8-giro3/pico.log`).

## Note (non rilievi: nessun errore provato)

- **Rocket, "circa il 6,3%":** con i numeri della riga (73 Vcycle/s, 7,0 s) viene 3 × 7,0 / 329 = 6,4%; 6,3% esce
  solo agli estremi degli arrotondamenti (7,0 → 6,95 s e 73 → 72,5 Vcycle/s danno 6,30%), ed è scritto "circa" e
  STIMATO. Nella mia corsa 74 Vcycle/s e 7,2 s danno 6,7%: il numero cambia di corsa in corsa. Non è un errore
  provato; se si vuole, "circa il 6-7%".
- **Ordine delle corse dell'autore:** test_caso, dirette, chip e 68 guasti sono girati con il banco prima del cambio
  del testo del messaggio (dichiarato in fondo a `P3-P7-core-rtl.md`). I log sono coerenti con un cambio del solo
  testo: il vecchio messaggio scriveva `guardia` (30 per "Vcycle più lungo", VCPL 26 → 4 + 27 − 1), il nuovo
  `guardia + 1` (31, `/tmp/giro3/messaggio.log`). Le mie corse sono tutte sul banco finale: stessi risultati.
- **`banco.cpp` r. 214** scrive il 4 della preparazione a mano, mentre `fnx_macchina.sv` ha il parametro `NPREP`.
  `rtl.py` non lo cambia mai (r. 90-92: niente `-GNPREP`), quindi oggi è giusto; se un giorno cambia, il controllo
  ferma la prova (lo prova il guasto "preparazione lunga"). Solo manutenzione ([ADVISORY]).
- **`test_n1.py`:** `_test_modello()` esiste, ma `prova_errori_della_rete` e `prova_core_senza_memoria` ripetono le
  stesse tre righe ([ADVISORY], semplificazione, circa 6 righe).
- **"senza scontro"** e gli errori a 0: il banco li controlla già a ogni Vcycle (`banco.cpp` r. 364-368), quindi
  l'`assert` di `test_n1.py` r. 160 non aggiunge controllo; non fa danno.
- Già detto al giro 2 e non cambiato (non è un errore di numeri): due dei guasti di larghezza (casella a 6 e 8 bit) li
  prendono già i programmi 3 × 3 normali, il documento li attribuisce ai "programmi larghi e prove dirette aggiunte".

## Guasti miei (giro 3)

Programma `/tmp/gstack-p8-giro3/guasti_miei.py` (stesso meccanismo di `test_guasti_rtl.py`, copie in cartelle
temporanee; prima riga senza guasti: passa). Log `miei_0.log`, `miei_1.log`: **7 guasti, 7 presi**.

| Guasto | Riga cambiata | Esito |
| --- | --- | --- |
| indice del buffer XSEND a 8 bit, conto giusto (quello del revisore esterno del giro 2) | `xb[{4'b0, xn[7:0]}] <= ...` | preso: "casella non scritta (1)" |
| voci del buffer ≥ 2.048 lette con il bit 0 sbagliato | `q_ctl <= {32'b0, xb[...] ^ {31'b0, h_off[11]}}` | preso: "r2040: RTL V 4661, modello V 4660" |
| `NOP #n` a 10 bit | `{6'b0, coda[c_testa][41:32]}` | preso: traccia, ciclo 2355 |
| bit 13 di `NOP #n` a 0 | `coda[c_testa][47:32] & 16'hDFFF` | preso: traccia, ciclo 99637 |
| Vcycle un ciclo più lungo solo con VCPL > 1.000 | `ciclo == vcpl - 1 + 32'(vcpl > 1000)` | preso: "4001 cicli di corsa" |
| Vcycle un ciclo più lungo solo con VCPL > 50.000 | `... + 32'(vcpl > 50000)` | preso: "107837 cicli di corsa" |
| preparazione di 5 cicli | `NPREP = 5` | preso: "31 in tutto" |

## Come è girata la skill

| Passo | Cosa è successo |
| --- | --- |
| Preambolo | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, nessun blocco di istruzioni. |
| Step 0-1 | Ramo `claude/agenti`. Base = `89006eda` (dal compito). `gstack-review-log --start review` e `--start edge-case-audit` fatti. `gstack-review-precision select --all-specialists`: lo strumento confronta con HEAD, che contiene anche i lavori di altri thread entrati con i merge (8.133 righe, `multi-agent`, 10 specialisti); il commit `278adc52` tocca solo gli 8 file del bersaglio (`git show --stat`), e ho guardato quelli. `contributor-mode`: spento (autore non classificabile). |
| Step 1.5 | Piano = i due rapporti del giro 2 (rilievi da chiudere) e il messaggio del commit. Voce per voce nella tabella della domanda 1: tutte fatte. Scope Check: CLEAN (8 file, tutti di P3-P7, letti per intero; `Diff read: full`). Cambi non dichiarati: nessuno (il controllo della durata è dichiarato). |
| Step 2 / 2.5 | `checklist.md` (PR type: mixed, tutte le categorie), `blocker-gate.md`, `secondary-flows.md` letti. `REVIEW_BOTS: skip (gh not logged in)`: nessuna PR. |
| Step 3.5 | `gstack-gate-diff 89006eda`: `GATE_SUMMARY: listed=11 eligible=10 inspected=10 unread=0 tagged={RH-13:7}`; i 7 RH-13 sono fuori dal bersaglio (fase3a, luce-giro5-ia, n5-clock); nel bersaglio 2 pezzi senza etichetta (`test_n1.py`), letti: nessuno allenta un controllo. `banned-terms`: nessuna lista. `approval-classes`: non leggibile (base non su `origin`), nessuna classe dichiarata. |
| Step 3.6 | 2 lezioni (costo di N1 per k; scritture del modo veloce): nessuna contraddice il documento (il 6,3% è tempo di simulazione, scritto STIMATO). Aside non c'è; ricerche web non servivano (nessuna correzione proposta). |
| Step 4 | Passo critico (Pass 1 e 2): nessun CRITICO. Controlli prima di "pulito": valori speciali (VCPL 0, `NOP #n` 0 vietato dall'ISA), effetti globali (`FNX_ISA` messo a 2 da `test_n1`: lo leggono solo i moduli di prova del modello, non `genera.py`), ordine delle chiamate (il controllo della durata è dopo il ciclo, prima di qualsiasi lettura), condizioni allargate: nessuna. |
| Step 4.5 specialisti (nello stesso filo) | *testing*: ogni prova nuova ha la sua prova del rosso (guasti presi, tabella), nessun test che non può fallire: NO FINDINGS; *api-contract*: `CL-bozza.md` contro `fnx_macchina.sv`/`fnx_core.sv`: NO FINDINGS; *state-machines*: nessuna macchina di proposte o approvazioni (FERMO/PREP/CORSA non cambiata): NO FINDINGS; *security*: nessuna rete, segreto o permesso nel bersaglio, `subprocess` con liste: NO FINDINGS; *data-migration*: niente schemi: NO FINDINGS; *design*: `SCOPE_FRONTEND=false`, non si applica; *performance*: le prove nuove costano poco (Vcycle da 107.836 cicli, 4.096 letture dell'host): NO FINDINGS; *maintainability*, *simplification*: solo le due note [ADVISORY]; *cross-cutting*: nessun buco fra le categorie. |
| Step 4.7 prove | Superficie funzionale (prove a riga di comando). Corse sopra; `test_n1.py` registrata con `gstack-qa-evidence` (`/tmp/gstack-p8-giro3/qa/.qa-evidence/001`, `status: complete`, uscita 0, "test_n1: 8 prove passate"). |
| Step 4.8 casi limite | In linea (niente strumento Agent). `CODEX_MODE: not_installed`: copertura esterna mancante. EDGE-CASE AUDIT (inline): NO FINDINGS (provati: VCPL ai bordi, campi al massimo e un bit alla volta, buffer pieno letto dall'host, preparazione più lunga). |
| Step 5 | Nessuna correzione (il compito vieta di cambiare i file): solo rapporto. |
| Step 5.8 | `gstack-review-log --finish` per `review` (`clean`, 0 critici, 0 informativi, `completed: true`) e per `edge-case-audit` (`in-host`, `clean`). |

Pre-Landing Review: No issues found.
Gate edits: none detected (11 listed, 10 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c, cpp; nel bersaglio 2 pezzi, letti).

Giro 3: CRITICO 0, ALTO 0, MEDIO 0, BASSO 0. Esito: **PULITO**.
