# Fase 3a, giro 7: gstack `review` (solo le correzioni del giro 6)

- **Skill:** gstack `review` (v1.111.7.0), modalità "full review" con `--all-specialists`, tutta. Preambolo
  `e9d45b034bd7`, sezioni lette: preamble, plan-completion, checklist, blocker-gate, secondary-flows, greptile-triage,
  full-workflow, review-army, i 9 file degli specialisti, edge-case-audit, shared-code-reuse, QA scope, exploratory e
  system-functional.
- **Commit rivisto:** `3d4521be`. Bersaglio: `git diff d5f04c65 3d4521be -- lab/rtl-fpga/fase3a docs/rtl-fpga/fase3a/PIANO-3a.md`
  (le due frasi del piano alle righe 171-172 e 363-365, la sezione nuova "Giro 6" alle righe 368-379, la riga 52 di
  `conto/prova_otto.sh`).
- **Conteggio:** CRITICO 0, ALTO 0, MEDIO 0, **BASSO 1**.
- **Esito:** pulito (zero critici e alti provati). Il basso è scritto sotto con prova e correzione.

## Cosa ho provato

Le prove sono girate su una copia in `/tmp/giro7-review/repo` (`git archive 3d4521be`). Nella copia ho cambiato solo due
percorsi: la cartella di costruzione di `prova_otto.sh` (`/tmp/fnx-3a-otto` → `/tmp/giro7-review/fnx-3a-otto`) e la
cartella aws-fpga passata a `prendi_aws.sh` (una copia di `/home/claude/ext/aws-fpga` in `/tmp/giro7-review/aws-fpga`,
così l'originale non viene toccato). `TMPDIR=/tmp/giro7-review/tmp`. Le prove sono registrate con lo strumento di
gstack (`gstack-qa-evidence`) in `/tmp/giro7-review/qa/` (esito dello strumento: `pass`, niente aperto).

| Prova | Comando | Esito |
| --- | --- | --- |
| 001 | `bash conto/prova_otto.sh` sul commit | `PROVA OTTO: OK`, codice 0 |
| 002 | lo stesso con l'`otto.awk` di `9c9541d3` (prendeva il minimo di tutte le chiamate) | `ERRATO (awk): M4 non dell'ultima chiamata` (e `DIVERSI ... L_w sotto zero`), codice 1 |
| 003 | lo stesso con un `otto.py` che somma le chiamate buone invece di tenere l'ultima | `ERRATO (python): M4 non dell'ultima chiamata`, codice 1 |
| 004 | `sonde/noncono.sh`: la riga di `sulla_macchina.sh` r. 40-42 contro un repository locale | vedi il basso B1 |
| a parte | il `sed` vecchio e quello nuovo della r. 52 su `buona.txt` | `cmp`: file identici; il nuovo cambia solo `GB/s=8.96` → `GB/s=1.00` sulla riga M4 cresce |

## Confermati (vero, con la prova)

1. **Caso 2c di `prova_otto.sh` (r. 51-55): prova ancora quello che dice.** `prima.txt` è la chiamata buona con M4
   cresce = 1,00 GB/s (più lenta); poi viene la chiamata buona normale (M4 fisso 10, cresce 8,96). Il conto giusto usa
   l'ultima: B_w = 8,96, `fra 7.87 e 17.78`. Con l'awk vecchio (minimo di tutte, B_w = 1,00) la prova fallisce (002);
   con un python che non usa l'ultima chiamata fallisce lo stesso (003). Il `sed` tolto non faceva niente (file
   identici), quindi togliere la seconda sostituzione non cambia la prova.
2. **Piano r. 171-172, "L_w ... e 0 se viene sotto zero".** Vero nei due modi: `otto.py` r. 110-113
   (`if l_w < 0: ... l_w = 0.0`), `otto.awk` r. 32 (`if (lw < 0) lw = 0`). Il caso 2d di `prova_otto.sh` lo prova
   (passa in 001; con l'awk vecchio, che non aveva il limite, fallisce in 002).
3. **Piano r. 363, "`otto.py` lo scrive con un avviso, `otto.awk` stampa solo i t_x".** Vero: l'avviso è solo in
   `otto.py` r. 112; `otto.awk` stampa solo le righe `PCIM diretto` e `con l'host` (r. 35, 38, 40), più `MANCA` se manca
   una misura (r. 30).
4. **Piano r. 365, "serve git 2.35 o più nuovo".** Vero per il modo cono con `set --cone`: la pagina di git 2.34.0
   documenta per `set` solo `--stdin` (https://git-scm.com/docs/git-sparse-checkout/2.34.0.html); quella di 2.35.0 dice
   "When `--cone` is passed ..." (https://git-scm.com/docs/git-sparse-checkout/2.35.0); le note di 2.35.0: "The "init"
   and "set" subcommands in "git sparse-checkout" have been unified"
   (https://code.googlesource.com/git/+/HEAD/Documentation/RelNotes/2.35.0.txt).
5. **Piano r. 365, "Rocky 8.10 ha git 2.43".** Confermato da una seconda fonte: l'avviso Red Hat RHSA-2024:4084 per
   RHEL 8 elenca `git-2.43.5-1.el8_10` (https://access.redhat.com/errata/RHSA-2024:4084); Rocky 8.10 ricompila RHEL 8.10.
   Il piano scrive giusto che quello dell'immagine si vede solo accendendola.
6. **Piano r. 365, "se il clone fallisce la macchina lo dice con `FNX|ERRORE|aws-fpga non scaricato` e si spegne".**
   Vero: `sulla_macchina.sh` r. 40-43 scrive `dice "ERRORE|aws-fpga non scaricato: ..."` (`dice` mette davanti `FNX|`,
   r. 18) e chiama `fine rete`, che scrive `FNX|FINE|...` e programma lo spegnimento (`shutdown -h +$DOPO_FINE_MIN`, r. 23).
7. **Sezione "Giro 6" (r. 368-379).** I conteggi corrispondono ai rapporti: `06-review-giro6.md` "CRITICO 0, ALTO 0,
   MEDIO 0, BASSO 4"; `06b-revisore-esterno-giro6.md` "0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI", "PULITO". Le tre correzioni
   elencate sono nel diff. Le due prove che mancano (ricarica NUMA, console "None") sono scritte con il motivo, e
   "un nodo solo" è coerente con le righe 110 e 338 del piano ("atteso").

## Errori provati

| # | Voto | File e riga | Prova | Correzione |
| --- | --- | --- | --- | --- |
| B1 | BASSO | `docs/rtl-fpga/fase3a/PIANO-3a.md` r. 365 | Con git 2.26-2.34 la riga `git sparse-checkout set --cone sdk shared developer_resources/runtime_ami_builder` **non fallisce**. In quelle versioni `set` legge le opzioni con `PARSE_OPT_KEEP_UNKNOWN` (sorgente v2.34.0, `builtin/sparse-checkout.c`, https://code.googlesource.com/git/+/refs/tags/v2.34.0/builtin/sparse-checkout.c), quindi `--cone` diventa un modello e il checkout va in modo non-cono. Prova 004 (git 2.43 qui, con la stessa regola sulle opzioni che non conosce: `set --pippo sdk` dà rc=0 e `--pippo` fra i modelli; lo stesso elenco in modo non-cono dà rc=0 ma **senza i file in cima**). aws-fpga a `c0671419` ha `release_version.txt` in cima, e `sdk/userspace/mkall_fpga_mgmt_tools.sh` (con `set -euo pipefail`) fa `source "$TOP/../../release_version.txt"`; un `source` di un file che manca con `set -e` esce con 1 (provato qui). Quindi con git 2.26-2.34 la macchina si ferma lo stesso, ma con `FNX|ERRORE|strumenti SDK non compilati: ...` (`sulla_macchina.sh` r. 47-48), non con `aws-fpga non scaricato`. Sulla corsa non cambia niente (Rocky 8.10 ha git 2.43). | Aggiungere alla frase: "con git 2.26-2.34 `--cone` non dà errore ma diventa un modello: mancano i file in cima e la macchina si ferma più avanti con `FNX|ERRORE|strumenti SDK non compilati`". |

## Corretti

Nessuno: la regola di questo giro è di non toccare i file del repository, tranne questo rapporto.

## Aperti (senza prova di errore, o fuori dal bersaglio)

- `06-review-giro6.md` r. 116 scrive "con un git più vecchio la riga fallisce e la corsa finisce con `fine rete`": per
  git 2.26-2.34 non è così (vedi B1). È un rapporto del giro 6, fuori dal bersaglio; la correzione vale per il piano.
- Git 2.34 vero non l'ho provato (niente pacchetti): il suo comportamento viene dal sorgente di v2.34.0 e dalla prova
  con git 2.43 in modo non-cono.
- `prova_otto.sh` r. 52: se un giorno la riga M4 del caso a mano non avesse più `GB/s=8.96`, il `sed` non cambierebbe
  niente e il caso 2c passerebbe senza provare nulla. Oggi la riga c'è (r. 28) e le prove 002-003 mostrano che il caso
  distingue. È un rinforzo possibile (`grep -q 'GB/s=1.00' $T/prima.txt`), non un errore: senza voto.

## Passi della skill (cosa è successo)

- **Preambolo:** `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`. Due istruzioni una tantum della skill **non
  eseguite** (deciso da Claude, da rivedere): l'aggiornamento di gstack 1.111.7.0 → 1.113.1.0 (installare è vietato in
  questo giro) e la domanda sulla telemetria (manda dati fuori e cambia un'impostazione: chiede il sì di Mirco; resta
  `off`). Non ho scritto il file `.telemetry-prompted`.
- **Passo 1 (ramo e base):** base fissa `d5f04c65` (bersaglio dato), non il merge-base. Contributor mode: off (`gh` non
  autenticato). `gstack-review-precision select --all-specialists`: 10 specialisti, `REVIEW_MODE: multi-agent`,
  `DIFF_LINES: 275` (conta anche i due rapporti del giro 6, fuori dal bersaglio).
- **Passo 1.5 (piano):** nessun piano legato al ramo (niente PR, niente `docs/designs/`). Intenzione presa dai rapporti
  del giro 6 (i bassi da correggere) e dal messaggio del commit. Scope Check: CLEAN; intenzione: correggere i bassi
  del giro 6; consegnato: le due frasi del piano, la riga di `prova_otto.sh`, la sezione "Giro 6"; Diff read: full
  (2 file del bersaglio, 3 pezzi); cambi di comportamento non dichiarati: none.
- **Passo 2.5 (commenti dei bot):** `REVIEW_BOTS: skip (gh not logged in)`.
- **Passo 3.5:** `GATE_SUMMARY: listed=0 eligible=0 ... unmatched=4`. Prior learning applied:
  `gate-diff-misses-italian-test-names` (8/10, 21/12): lo strumento non riconosce `prova_otto.sh` come prova, quindi ho
  letto a mano il pezzo della r. 52. Non è un allentamento: il `sed` tolto era una sostituzione identica (file uguali) e
  il caso 2c prende ancora i due codici sbagliati (002, 003). `Gate edits: none detected (0 listed, 0 read; patterns:
  RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)`, più la lettura a mano scritta qui.
  Banned terms: none. `slop:diff`: non c'è (niente `package.json`). Approval classes: non controllate
  (`APPROVAL_SOURCE_UNAVAILABLE`, non c'è `origin/d5f04c65`).
- **Passo 3.6:** learnings solo del progetto (1 trovato, sopra). `cross_project_learnings` è `unset`: la skill chiede;
  ho lasciato com'è (deciso da Claude, da rivedere). Ricerca: Aside non c'è; ho usato la ricerca web (domande generiche
  su git e Rocky, senza nomi del progetto).
- **Passo 4 (checklist):** PR type: mixed (docs + scripts/tooling). Pass 1: SQL, race, LLM, Enum: non applicabili (non
  ci sono nel diff); Shell Injection: niente di nuovo; Gate Integrity: sopra. Pass 2: Completeness Gaps → il rinforzo
  senza voto negli aperti; Distribution & CI/CD e Repo Conventions: niente (nessun file nuovo, nessun CI). Not applicable
  (PR type: mixed): Async/Sync, Column/Field, LLM Prompt, Time Window, Timing-Dependent Tests, Keyboard loops, Type
  Coercion, View/Frontend. I quattro controlli prima di "pulito" (sentinelle, effetti collaterali, ordine delle
  chiamate, guardie allargate): niente, il codice di `otto.py` e `otto.awk` non cambia in questo diff.
- **Passo 4.5 (specialisti):** `Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting.` In questa sessione non c'è lo strumento per
  lanciare altri agenti, e la richiesta dice di non lanciare un altro revisore: ho applicato le 10 liste io, una per
  una, nel filo principale. Esito: testing → il rinforzo senza voto (aperti); state-machines → NO FINDINGS (nessuna
  macchina a stati di proposte o approvazioni); cross-cutting → B1 (il percorso di errore con git vecchio); gli altri 7
  → NO FINDINGS. Nel registro `specialists: {}` perché non sono stati lanciati come agenti separati.
- **Shared-code:** zero proposte. `otto.py` e `otto.awk` sono due conti scritti apposta in modo indipendente (regola del
  progetto "rifatto in un secondo modo indipendente"): unirli toglierebbe il controllo.
- **Passo 4.7 (QA):** superficie funzionale (CLI); prove 001-004 sopra, tutte con l'esito atteso; `materialize`:
  `verdict pass`. Link: [checkpoint 002](/tmp/giro7-review/qa/exploration-002.json),
  [checkpoint 003](/tmp/giro7-review/qa/exploration-003.json), [checkpoint 004](/tmp/giro7-review/qa/exploration-004.json).
- **Passo 4.8 (edge-case audit):** fatto da me nel filo principale (defensive-security and chaos engineer): B1 e il
  rinforzo senza voto. `CODEX_MODE: not_installed`: la seconda voce di Codex non c'è (missing coverage, scritto qui).
  Come da richiesta non ho lanciato un'altra istanza di Claude: il revisore esterno lo fa un'altra sessione (nella
  cartella c'è già `07b-revisore-esterno-giro7.md`, non tracciato, che non ho aperto né toccato).
- **Passo 5 (Fix-First):** B1 sarebbe AUTO-FIX (frase del piano), ma il giro vieta di toccare i file: resta da
  correggere. Nessun CRITICO, quindi `gstack-review-precision gate` non serve.
- **Passo 5.8:** registro scritto con `gstack-review-log` (`review`: `issues_found`, 1 informativo, `completed:true`,
  `converged:true`, `cycles:0`; `edge-case-audit`: `in-host`, `outside_status: unavailable`). Fine skill registrata
  (`outcome=success`).
- **File creati da gstack nel repository:** nessuno (niente `.gstack/`); lo stato di gstack è in `/root/.gstack`.
- Durante un comando è comparso un rifiuto del proxy verso `dl.rockylinux.org` che non ho lanciato io (forse da
  un'altra sessione); per le fonti su Rocky ho usato solo le pagine sopra.

Pre-Landing Review: 1 issues (0 critical, 1 informational)
