# Review gstack, seconda passata, giro 9: correzioni del giro 8 (`git diff 404ab2a e62fd4b`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `e62fd4b` (`31-review-seconda-passata-giro8.md` è un rapporto: letto per
sapere cosa andava corretto, non giudicato). Skill: gstack `review`, modalità "full review" con `--all-specialists`
(`/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda.
**Skill INCOMPLETE:** in questa istanza non c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho
applicati io uno per uno, non come istanze separate. Nessun commit, push o PR; nessun file del repo toccato tranne
questo. API di ricerca codice di GitHub e `calcoli/github_codice.py` non usati (il secondo solo letto).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `e62fd4b` fatta con `git archive` in `/tmp/rev32.BOKk/`, uscite in
  `/tmp/rev32out.AcuC/`, generatore e mutanti in `/tmp/rev32s.DWIf/` e `/tmp/rev32m.*`, file del rilievo B1 in
  `/tmp/rev32e.y66z/`):**
  - da `lab/rtl-fpga/mercato`, `python3 -I ricontrollo/confronta_github.py` e `awk -F';' -f
    ricontrollo/confronta_github.awk` (mawk 1.3.4 e nawk) su `dati/github-codice.csv` contro
    `ricontrollo/github-codice-19-12.csv` e su `dati/github-codice-2.csv` contro `ricontrollo/github-codice-2-19-12.csv`:
    uscita 0, le 6 uscite (py ×2, mawk ×2, nawk ×2) sono **uguali byte per byte** (`cmp`) a quelle salvate; i file della
    copia sono uguali a quelli della cartella di lavoro. Numeri: totale cambiato 5 e 2, repo cambiati 0 e 0, file
    cambiati 2 e 0, chiavi 420/420/420 e 174/174/174, tutto il resto 0;
  - `prova_confronta_github.py` rilanciata: "casi 400, diversi 0", uguale (`cmp`) a `uscita_prova_confronta_github.txt`
    (il file non è cambiato nel commit, ma il contenuto è lo stesso);
  - la prova ora confronta 17 voci (aggiunte chiavi vecchie / nuove / in comune); prende il mutante "chiave = solo
    azienda" (`k = $1`): **320 diversi su 400**, come scritto nel registro; prende l'awk di `404ab2a` (con la riga delle
    chiavi aggiunta): **9 diversi su 400**, tutti casi "stesso file due volte" (il caso 0 è un file vuoto, uguale);
  - un generatore mio, dentro i limiti scritti (`/tmp/rev32s.DWIf/fuzz.py`: aziende con spazi e parentesi, 5 org, 3
    parole, chiavi doppie, totali 0, -1, vuoto, 1-8 e interi fra 2^52 e 2^53−1, fino a 10 file `org/repo:percorso` presi
    da 48, anche `10`, `1e1`, `a:b`, `é.v`; file di 0 byte, solo intestazione, stesso file due volte, nuovo = vecchio con
    un totale cambiato, file rimescolati o un file in più). Confronta le 17 voci **e quali ricerche** compaiono in ogni
    riga di dettaglio. Semi 2, 3, 4 × 1500 casi, con mawk e con nawk: **0 diversi in tutti e 6 i giri** (9.000 casi).
    Lo stesso generatore prende un mutante dell'awk senza ordinamento (12 diversi su 300);
  - 4 CSV veri: intestazione `azienda;org;parola;risultati;file`, sempre 5 campi, 0 `\r`, 0 virgolette, 0 spazi nei nomi
    dei file, 0 nomi che non siano `org/repo:...`, totali sempre `0`, `-1` o interi senza zeri davanti, massimo 6.672
    (sotto 2^53): quello che dice r. 8 dell'awk e r. 304 del registro è vero;
  - "il mutante `x != y` non è un errore": con mawk e nawk, `05` contro `5`, `+3` contro `3` letti da file e copiati in
    una variabile danno "uguali"; solo il confronto con una costante di testo è testuale. Vero;
  - testo: RICONTROLLO §3-ter r. 137-139 vero (uscita della prova esiste ed è uguale; limiti in testa all'awk, vedi B1);
    §8 r. 302 "ognuno dei giri 1-5 ha preso 6-11 minuti": orari dei commit `6835746` 08:00:05, `8304d44` 08:10:43,
    `54a2e4d` 08:17:38, `ffc61c0` 08:24:25, `bcdaa54` 08:30:33, `483ed91` 08:37:14 → 10,6 / 6,9 / 6,8 / 6,1 / 6,7
    minuti, come in `11-plan-ceo-review-giro6.md` r. 134; §8 r. 305-307 sulla prova UVM: rifatta dai revisori esterni
    dei giri 1-3 (`revisore-esterno.md` r. 6, 18, 30) e 8 (r. 83); confrontata da gstack giro 1 (`01` r. 20 e 33, `02`
    r. 62-63), giro 2 (`03` r. 41, `04` r. 67-68) e dai revisori esterni 4 (r. 42) e 7 (r. 69); "ne parlano solo per
    correggere §8" = revisori esterni 6 (r. 63-64) e 10 (r. 104), `14` r. 53; "per dire che era esclusa" = `15` r. 40 e
    `16` r. 70; in `09` "prova UVM del 17/12" è una fonte di Velaura, non la prova. Vero;
  - ultime due sezioni di `piano-b-uvm/gstack/revisore-esterno.md`: "PULITO 0/0/0/5" del 31, "320 diversi su 400",
    stesso file due volte corretto, chiavi stampate e confrontate, totali `00 03 +3`, org e parola a caso, limiti
    elencati, "5 campi, 0 virgolette, 0 \r": veri;
  - diff senza chiavi o token (`grep` sulle righe aggiunte: solo la riga del 31 che dice "senza chiavi o token").
- **NON verificato:** il rapporto del revisore esterno del giro 8 ("PULITO 0/0/0/3", "2.000" casi, "lo hanno provato i
  due revisori del giro 8"): non è nel repo. Per la parte del 31 è vero (B5 del 31).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.** Le correzioni del giro 8 sono giuste e provate: le 6 uscite rifatte
sono uguali a quelle salvate, la prova dà 0 diversi su 400 casi e ora prende i due difetti che il 31 aveva trovato
(chiave = solo azienda, stesso file due volte), e un generatore indipendente più largo, che confronta anche quali
ricerche, dà 0 diversi su 9.000 casi dentro i limiti con mawk e nawk. I testi di §3-ter, §8 e del registro sono veri.
Resta un punto di testo: il riassunto dei limiti come "file come li scrive `calcoli/github_codice.py`" non è vero (B1).
Nessun numero dei documenti cambia.

## Rilievi (con prova)

### B1 — BASSO — `confronta_github.awk` r. 6-7, `confronta_github.py` r. 10, RICONTROLLO.md r. 138: "file come li scrive `calcoli/github_codice.py`" non è dentro i limiti

Cosa dice: awk r. 6-7 "file scritti da calcoli/github_codice.py, cioè colonne ... in quest'ordine, senza virgolette e
senza \r"; il .py r. 10 e RICONTROLLO r. 138 riassumono i limiti come "file come li scrive `calcoli/github_codice.py`".

Prova: `github_codice.py` r. 26 scrive con `csv.writer(sys.stdout, delimiter=';', lineterminator='\n')`, che mette fra
virgolette un campo con `;` dentro (un percorso GitHub può averlo), e r. 35 aggiunge ` (fork)` al nome dei repo fork
(uno spazio nel nome). Scritti con la stessa configurazione due file con il file
`o/p:a;b.v | o/q:c.v` (vecchio) e `o/p:a;b.v | o/r:c.v` (nuovo), totale 5 in tutti e due:

```
A;o;verilator;5;"o/p:a;b.v | o/q:c.v"        (vecchio)
A;o;verilator;5;"o/p:a;b.v | o/r:c.v"        (nuovo)
confronta_github.py:  repo dei primi 10 cambiati: 1  (entrati: o/r usciti: o/q)
confronta_github.awk: repo dei primi 10 cambiati 0   (mawk e nawk)
```

L'awk legge `"o/p:a` come campo 5 e perde il resto: un repo cambiato davvero non viene segnalato. Quindi un file scritto
da `github_codice.py` può stare fuori dai limiti; il "cioè" dell'awk e i due riassunti dicono il contrario. I limiti
elencati (senza virgolette, nomi senza spazi) sono giusti, e nei 4 CSV veri non ci sono né virgolette né fork: nessun
numero cambia.

Correzione: nell'awk "file con colonne azienda;org;parola;risultati;file in quest'ordine, senza virgolette e senza \r
(`github_codice.py` le scriverebbe solo con un `;` in un percorso), ..."; nel .py e in RICONTROLLO "I limiti (scritti in
testa all'awk; nei 4 CSV veri sono rispettati)" invece di "file come li scrive `calcoli/github_codice.py`".

### Note senza voto (nessuna cambia un numero)
1. Registro r. 298 "altri 2.000-4.500 casi": il 31 dice di più (r. 20 e 30: 3 × 1500 casi con mawk e nawk più 800 e 500
   col generatore largo; r. 62 "altri 10.300"). Il numero scritto è più basso, non più alto: non è un errore di
   sostanza.
2. Rimasta dal 31 (nota 2): un totale negativo diverso da `-1` non viene segnalato da nessuno dei due; `github_codice.py`
   scrive solo `total_count`, `-1` (r. 24) o vuoto, quindi è fuori dai dati che il programma può produrre.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `gstack-skill-start --skill review`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`,
  `SESSION_ID 415-1797697769-8e3e93ed`. Blocchi `upgrade-flow` e `telemetry-prompt` **saltati** per istruzione del
  chiamante (aggiornamento di gstack e telemetria).
- Step 0-1: base fissata dal compito, `DIFF_BASE = 404ab2a`, fine `e62fd4b`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --all-specialists`:
  `REVIEW_MODE: multi-agent`, `totalDiffLines 234`, `edgeCaseAuditMode: subagent`. `gstack-gate-diff 404ab2a`:
  `listed=0 eligible=0 inspected=0 unread=0`.
- Step 1.5: nessun piano legato al ramo; intenzione dal messaggio di `e62fd4b` ("stesso file due volte, chiavi nella
  prova, generatore più largo, limiti scritti, testi") e da B1-B5 del 31. Scope Check: **CLEAN**. B1 del 31 chiuso
  (§8 r. 305-307), B2 chiuso (chiavi stampate e confrontate), B3 chiuso (org, parola, totali; `x != y` spiegato e
  verificato), B4 chiuso tranne il riassunto (B1 qui), B5 chiuso (registro r. 290-291); nota 3 del 31 chiusa (§8 r. 302).
- Step 2: checklist letta; `PR type: mixed` (docs + Python + awk + uscite). Pass 1: SQL, race, LLM, enum, approval: non
  applicabili; Shell Injection: `subprocess.run` con lista, senza shell. Pass 2: Completeness Gaps (B1), Type Coercion at
  Boundaries (strnum di awk, provato), Column/Field Name Safety (B1).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**
  (manca lo strumento Agent). Applicati da me: testing (prova rifatta, 2 mutanti, awk vecchio, generatore indipendente
  da 9.000 casi), data-migration (formato scritto da `github_codice.py` contro i limiti: B1; 4 CSV veri controllati),
  cross-cutting (§3-ter, §8, registro contro rapporti e orari dei commit: veri; nota 1), api-contract (17 voci uguali
  nei due modi; nessun altro lettore delle uscite: `grep -rl confronta_github`), security (nessun segreto;
  `subprocess` senza shell), maintainability, simplification, design, performance, state-machines: niente da segnalare.
- Step 4.7 (QA esplorativa, superficie "functional"): 6 uscite vere con python, mawk e nawk; prova del repo; generatore
  indipendente; caso a mano con le virgolette di `csv.writer`.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; voce esterna non disponibile da qui.
  Rubrica: stesso file due volte, file di 0 byte, solo intestazione, chiavi doppie, totali vicini a 2^53, nomi che
  sembrano numeri dentro `org/repo:`, `:` nel percorso, Unicode, aziende con spazi, campi fra virgolette come li scrive
  `csv.writer`, fork. Rilievi: B1, nota 2.
- Step 5: sola lettura per il compito: nessuna correzione applicata.
- Step 5.8: `completed:false` (specialisti non indipendenti); edge-case `in-host`.

Pre-Landing Review: 1 issue (0 critical, 1 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk:6 — "file scritti da github_codice.py, cioè ... senza virgolette": csv.writer mette virgolette con `;` in un percorso e l'awk perde un repo cambiato (stesso riassunto in confronta_github.py:10 e RICONTROLLO.md:138)
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
