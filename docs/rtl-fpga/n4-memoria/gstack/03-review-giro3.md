# N4-memoria, giro 3: gstack `review` (full review, `--all-specialists`)

Data: 18/12/2026. Revisore: un'istanza di Claude nuova, con solo i file e la domanda. Non ho letto i rapporti dei giri
1 e 2 in `gstack/` (solo i nomi). Non ho fatto commit né push e non ho cambiato nessun file del repo tranne questo.

- **gstack:** 1.113.0.0 (`~/.claude/skills/gstack/VERSION`), skill `review` (`review/SKILL.md`, contratto v1), con
  `sections/full-workflow.md`, `plan-completion.md`, `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`,
  `checklist.md`, `references/blocker-gate.md`, `secondary-flows.md`, `specialist-dispatch.md`, `qa/sections/scope.md`,
  `exploratory.md`, `system-functional.md` e le liste dei 10 specialisti.
- **Cosa si rivede:** `git diff d0ca4d2 0c91836` (10 file, 712 righe; i due file in `gstack/` del diff non li ho letti).
- **Esito: PULITO** (0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO). Dettagli in fondo.

## Cosa ho fatto in ogni sezione della skill

| Sezione | Cosa ho fatto |
| --- | --- |
| Preambolo (`gstack-skill-start`) | Eseguito: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`. La domanda sulla telemetria e il consiglio "first loop" li ho saltati: la telemetria è vietata dal compito e cambierebbe la configurazione di gstack. |
| Step 0, ramo base | Il compito fissa la base: `d0ca4d2`. Nessuna PR (non si aprono PR). |
| Step 1, controllo del ramo | Diff non vuoto. `gstack-contributor-mode`: off (nessuna PR). Token presi prima di leggere il diff: `--start review` e `--start edge-case-audit`. `gstack-review-precision select --all-specialists`: `PR_TYPE: mixed`, `DIFF_LINES: 712`, modo multi-agente, 10 specialisti, lista di controllo attiva con 9 voci. `gstack-gate-diff d0ca4d2`: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. |
| Step 1.5, deriva dal piano | Nessun piano legato al ramo (`docs/designs/` non esiste, nessun `~/.claude/plans`): "Plan completion audit: not run". Fonte di riserva: il messaggio del commit 0c91836 e la riga del giro 2 nella tabella del §6. Risultato nello Scope Check qui sotto. |
| Step 2, lista di controllo | Letta `checklist.md` e la lista attiva. PR type `mixed`: tutte le categorie girano. SQL, concorrenza, LLM, iniezione nella shell, enum, approval classes, async: non applicabili (script di conti senza rete, senza DB, senza input esterni). |
| Step 2.5, commenti dei bot | Saltato: nessuna PR. |
| Step 3, diff | Letto tutto il diff dei 8 file non-gstack, più tutto `N4-MEMORIA.md`, `conti_n4.py`, `conti_n4.awk`, `esegui.sh`, `quota_w.sh`, `quota_ripetuta.sh`, le parti usate di `memorie_verilog.py`/`.sh`, `quota_ripetuta.py`, e i file in `risultati/`. |
| Step 3.4, coda delle versioni | Saltato: niente `VERSION`. |
| Step 3.5, scansioni | Gate: 0 voci (nessun test, CI o soglia nel diff). Termini vietati: nessuna lista. Slop scan: non c'è (`slop:diff` non esiste, niente `package.json`). |
| Step 3.6, contesto | Learnings: 0 (cross-project non impostato; la domanda sull'attivarlo l'ho saltata: cambierebbe la configurazione, "deciso dal revisore"). Ricerca sul web: non serve (nessuna API o libreria nuova). |
| Step 4, passata critica | Fatta con le due passate della lista e con le prove di QA qui sotto. Sweep laterale per ogni rilievo (stesse frasi cercate in tutto il documento). |
| Step 4.5, Review Army | `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` Non posso lanciare sotto-agenti (questa istanza non ha lo strumento Agent): **specialisti fatti in linea, uno per uno** (tabella sotto). |
| Step 4.7, QA esplorativa | Superficie funzionale (script a riga di comando). Prove rifatte in `/tmp/rev3` (vedi "Prove"). Prove registrate anche con `gstack-qa-evidence` (catture 001 e 002 in `/tmp/rev3/qa`). |
| Step 4.8, edge-case audit | Fatto in linea (non posso lanciare il sotto-agente). Codex: `CODEX_MODE: not_installed`, nessuna copertura esterna. |
| Step 5.0, doppioni | `gstack-review-read`: nessun rilievo "skipped" nei giri prima: niente da sopprimere. Codice condiviso: nessun caso nuovo (i due modi, Python e awk, sono indipendenti per scelta e devono restare separati). |
| Step 5, correzioni | Non fatte: il compito è solo rivedere. Tutti i rilievi restano aperti per l'autore. |
| Step 5.8, registro | `gstack-review-log` chiusi i due token (review: `issues_found`, 0 critici, 5 informativi; edge-case-audit: `clean`, `outside_status: unavailable`). `specialists: {}` perché gli specialisti sono stati fatti in linea, non come sotto-agenti. |
| Capture Learnings | Nessun insegnamento nuovo da salvare. |

### Specialisti, fatti in linea

| Specialista | Esito |
| --- | --- |
| security | Nessun rilievo. Nessun segreto nel diff (cercati chiavi e token: niente). Gli script leggono solo file locali; nessun input esterno. |
| data-migration | Non applicabile: nessuno schema né dati persistenti. |
| api-contract | Le righe di uscita di `conti_n4.py` e `.awk` cambiano forma (nuovi campi "1 su 8", "al posto N core con memoria"); l'unico consumatore è il documento, aggiornato. Nessun rilievo. |
| design | Non applicabile: niente interfaccia. |
| performance | `conti_n4.awk` r. 46 ripassa tutto `uso` per ogni FPGA e per ogni N (8 × 3 × circa 500 chiavi): trascurabile. Nessun rilievo. |
| state-machines | Non applicabile. |
| testing | Non ci sono test automatici: la prova è il secondo modo indipendente (Python contro awk) e il confronto con `risultati/`. Rifatti: uguali. Nessun rilievo bloccante. |
| maintainability | Nessun rilievo (consultivo). |
| simplification | Nessun rilievo (consultivo): i due modi duplicati sono voluti. |
| cross-cutting | I rilievi M1, M2, B1, B2 vengono da qui (coerenza fra sezioni del documento). |

## Prove (comandi eseguiti, uscite in `/tmp/rev3`, mai in `risultati/`)

1. **Passo 6 di `esegui.sh`** (comandi copiati uguali, `P=risultati`, uscita in `/tmp/rev3`):
   `diff <(grep -v '^#' /tmp/rev3/o8-o5-conti.txt) <(grep -v '^#' risultati/o8-o5-conti.txt)` → nessuna differenza
   (`PY-UGUALI`); lo stesso per `o8-o5-conti-awk.txt` (`AWK-UGUALI`, mawk 1.3.4). Python e awk danno gli stessi numeri
   per 4, 3 e 2 BRAM.
2. **Passo 5** (con `--scrivi-w` in `/tmp/rev3`, per non toccare `/tmp/n4`): `o5-quota.txt` uguale (`QUOTA-UGUALI`,
   39 s); i due `w.tsv` uguali byte per byte a quelli in `/tmp/n4` (`cmp`: `W-UGUALI`); `o5-quota-jq.txt` uguale
   (`JQ-UGUALI`, 65 s).
3. **Passo 1** (sul clone in `/tmp/ext/parendi-paperspace-demo`, commit `46cb8a77…` verificato con `git rev-parse`):
   `o7-lr10.txt`, `o7-lr10-awk.txt` uguali senza le righe `#`; la lista uguale a `o7-lr10-lista.tsv.gz` dopo `sort`.
   Con il percorso di `esegui.sh` (`$T/ext/demo`) cambia una riga: vedi B3.
4. **Numeri del documento contro `risultati/o8-o5-conti.txt`:** controllati uno per uno tutti quelli cambiati nel diff
   (r. 53-58, 68-70, 176-193, 216-232, 238-239, 249-251, 271-272): tutti giusti. Conti a mano rifatti:
   785/640 = 1,227 e 840/640 = 1,3125 (+23% / +31%); 80 × (0,524 + 0,476/8) = 46,7; 80 × (0,524 + 0,3851/32 +
   0,0909/8) = 43,8; 5.605 − 1 − 4 − 97 − 1 = 5.502; 5.605/640 = 8,76; 945/518 = 1,82; 518 = 66+60+63+66+66+61+68+68.
5. **Orari del §6:** `git log` dà `d0ca4d2` alle 10:42:13 UTC e `0c91836` alle 10:59:34; i file del giro 2 in `gstack/`
   sono delle 10:50 e 10:52. Gli orari scritti (giro 2 10:42-10:52) tornano.
6. **Riferimenti:** `SimTLRAM.sv` r. 318 è `.SIZE(16384),` (giusto); `isa.csv` r. 27: `LUT` legge `a b c d`, 4
   registri (giusto); `ISA.md` r. 34: 2.048 registri da 16 bit più riporto da 1 bit (17 bit, giusto).
7. **Caso limite** (QA cattura 002): `conti_n4.py … --s 0.5` senza `--G` stampa 0 righe O5 senza avviso (lo `zip` tronca).
   È codice di prima (r. 123 non cambiata) e `esegui.sh` passa sempre le coppie: nessun effetto sui risultati, non lo
   conto come rilievo.

## Scope Check

```
Scope Check: REQUIREMENTS MISSING
Intent: correzioni del giro 2 (commit 0c91836 e riga 2 della tabella del §6)
Plan: nessun piano legato al ramo (fonte di riserva: messaggio del commit)
Delivered: "al posto" sui core con memoria in Python e awk; forma "1 su N"; casi O5 e A5 con "1 su 8"; conti con 3 BRAM;
  orari; comandi esatti in esegui.sh; aperti in A1 e A2
Plan items: 6 DONE, 1 PARTIAL (P3 in A4: vedi M1), 0 NOT DONE
Diff read: full (8 file non-gstack letti per intero; 2 file gstack/ esclusi per richiesta del compito)
Undeclared behavior changes: none
```

## Rilievi

Pre-Landing Review: 5 issues (0 critical, 5 informational). In voti del progetto: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO.

### M1 (MEDIO): la correzione P3 (`WithExtMemSize` è del chip nel nostro flusso) non è arrivata ad A3 e A4

- `N4-MEMORIA.md` r. 123-125: "nel nostro flusso la misura è il parametro `WithExtMemSize(0x10000)` del chip
  (`FnxRocket.scala` r. 42), quindi la corsa A4 deve contare anche le operazioni, oltre ai cicli".
- Ma A4, r. 284-287, è ancora solo: "corsa di Verilator sul Verilog di Parendi con `SIZE(8192)` contro `SIZE(16384)` …
  stesse uscite e stesso numero di cicli". Una corsa di Verilator sul Verilog di Parendi non può contare le operazioni
  del nostro FNX-IR, quindi la prova scritta come "quella che chiude" A4 non chiude il dubbio che il §1 apre.
- A3, r. 282-283: "la memoria più grande non cambia, perché è un parametro del banco di prova (`SIZE 16384`)". Questo
  contraddice r. 121-123 ("quando genereremo il FIRRTL di lr10, la memoria esterna si fissa a 64 KiB") e r. 123-124 (nel
  nostro flusso è un parametro del chip).
- La tabella del §6, r. 309, dice "aperti P1-P3 in A1, A2, A4": P3 non è in A4.
- Prova: `grep -n "A4\|A3" N4-MEMORIA.md` (righe 125, 281-287 citate sopra).
- Correzione: in A4 aggiungere il confronto delle operazioni (FNX-IR di lr10 generato con `WithExtMemSize` 64 KiB e
  128 KiB, oppure dire che si fa dentro A3); in A3 togliere "non cambia" o dire che nel nostro flusso la si fissa a 64
  KiB.

### M2 (MEDIO): "N si sceglie dopo A1" ma A1 prova solo N = 4

- r. 53-54: "con N da scegliere dopo A1 (VCPL) e A2"; r. 191-193: N = 8 è la forma migliore con 3 e 2 BRAM.
- A1, r. 267-270, definisce la prova solo per "1 core su 4": "con la proposta in 64 [core con memoria] … in Gemmini …
  in 20". Con N = 8 le memorie vanno in metà dei core: 256/8 = 32 nel 64 core e 80/8 = 10 in Gemmini
  (`o8-o5-conti.txt`: "1 core su 8 … contro 32", "… contro 10"), cioè il caso che concentra di più le letture, quello
  che A1 deve misurare. Come è scritta, A1 non dà il dato per scegliere N = 8.
- Correzione: in A1 compilare con il vincolo per N = 4 e N = 8 (stessa ora di macchina circa, due corse).

### B1 (BASSO): `FnxRocket.scala` r. 42 non è la configurazione del 64 core

- r. 43 e r. 124 citano `FnxRocket.scala` r. 42 "già a 64 KiB nel 64 core". `grep -n` dà: r. 42
  `class FnxDefaultProvaConfig … WithExtMemSize(0x10000)` (Rocket grande, 1 core); il 64 core usa
  `FnxMultiProvaConfig`, r. 46-47 (`esegui.sh` r. 22: `--config fenvix.FnxMultiProvaConfig`). Il fatto (64 KiB) è giusto
  per tutte e due; la riga citata è sbagliata. Correzione: "r. 46-47".

### B2 (BASSO): gli orari "nella tabella qui sotto" non ci sono

- r. 295-296: "(gli orari dei giri dopo sono nella tabella qui sotto, scritti a giro finito)". La tabella, r. 306, ha
  le colonne "Giro | gstack `review` | Revisore esterno | Correzioni": nessun orario, e la fine delle correzioni del giro
  2 (commit `0c91836`, 10:59:34 UTC da `git log`) non è scritta da nessuna parte. Correzione: una colonna "Orari" o la
  frase tolta.

### B3 (BASSO): il passo 1 di `esegui.sh` non riproduce `o7-lr10-awk.txt` con il confronto che dichiara

- `esegui.sh` r. 16: "si confrontano con risultati/ (diff senza le righe che iniziano con #)". La riga 16 di
  `risultati/o7-lr10-awk.txt` non inizia con `#` e contiene il percorso del file: `6. programma di prova
  (/tmp/ext/parendi-paperspace-demo/…/mt-mm_32.dump)`. Con il percorso di `esegui.sh` (`$T/ext/demo`) il `diff` dà una
  riga diversa (prova: stesso clone raggiunto da `/tmp/rev3/n4/ext/demo`, uscita `14c14` con i due percorsi). I numeri
  sono uguali. In più `esegui.sh` r. 2 dice "come sono stati fatti", ma il clone usato era in `/tmp/ext/`, non in
  `/tmp/n4/ext/demo`. Correzione: stampare solo il nome del file, o dirlo nel commento.

### Cosa ho controllato e risulta giusto (nessun rilievo)

- Tutti i numeri nuovi del documento corrispondono a `risultati/o8-o5-conti.txt` e `o8-o5-conti-awk.txt` (prova 4).
- Il controllo "al posto" ora confronta i core con memoria per FPGA (Python r. 116-118 da `core.tsv`, awk r. 46-47 da
  `memorie.tsv`): indipendenti e uguali (68 contro 64, 62 contro 20, 68 contro 128 con N = 2).
- Etichette: "MISURATO il posto" (r. 189) è sul numero di core con memoria, misurato; i core per FPGA e "insieme" sono
  STIMATO (r. 58, 70, 239); i conti del revisore esterno del giro 2 sono STIMATO (r. 272, 279); la durata è MISURATA da
  orari che tornano con `git log` (prova 5).
- Il G 8 per Gemmini (r. 216-218): conti giusti, 46,7 contro 43,8, circa 3 URAM, nella direzione prudente.

## EDGE-CASE AUDIT (inline)

Fatto in linea come difensore e "chaos engineer" sugli script cambiati: array `v` e `lib` di `conti_n4.awk` riusati fra
FPGA ma limitati da `n` e `nb` azzerati (giusto); `pok` per FPGA, non sul massimo (giusto); `set -euo pipefail` in
`esegui.sh`, `>`/`>>` nel passo 5 in ordine giusto; nessun file in `risultati/` scritto dai passi 5-6. NO FINDINGS oltre
a quelli sopra (il caso `--s` senza `--G` è codice di prima, prova 7).

Codex passes skipped: Codex not installed; outside coverage unavailable (`CODEX_MODE: not_installed`). Il revisore
esterno del progetto è un'altra istanza di Claude, lanciata dal chiamante, non da me.

Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms:
none).

## Esito finale

**PULITO**: 0 CRITICO, 0 ALTO, 2 MEDIO (M1, M2), 3 BASSO (B1, B2, B3). Tutti con prova; nessuno cambia un numero del
documento o una raccomandazione. Medi e bassi vanno corretti o scritti con il motivo, e la correzione ripassa da un
revisore nuovo.

Passi della skill saltati e perché: telemetria e "first loop" (il compito li esclude e cambierebbero la configurazione);
domanda sui learnings fra progetti (cambierebbe la configurazione); commenti dei bot e coda delle versioni (niente PR,
niente `VERSION`); slop scan (non c'è nel repo); sotto-agenti degli specialisti e dell'edge-case audit (questa istanza
non ha lo strumento: fatti in linea); Codex (non installato); `gstack-approval-classes` (vuole `origin/<base>`: dà
`APPROVAL_SOURCE_UNAVAILABLE`; nel repo non c'è `.gstack/approval-classes.json`); correzioni del passo 5 (solo
revisione).
