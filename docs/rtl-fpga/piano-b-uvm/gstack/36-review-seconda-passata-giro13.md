# Review gstack, seconda passata, giro 13: correzioni del giro 12 (`git diff f58bf28 e32a911` e `git show 35cd43c`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `35cd43c`. Il merge `ce713d0` porta file di un altro lavoro (n5-clock):
non giudicati. `35-review-seconda-passata-giro12.md` è un rapporto: letto per sapere cosa andava corretto, non giudicato.
Skill: gstack `review`, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda. **Skill INCOMPLETE:** in questa istanza non
c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho applicati io uno per uno, non come istanze
separate. Nessun commit, push o PR; nessun file del repo toccato tranne questo. API di ricerca codice di GitHub e
`calcoli/github_codice.py` non usati. Su questa macchina `awk` è mawk 1.3.4 (`readlink -f` → `/usr/bin/mawk`), Python
3.13.18.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi lanciati da `lab/rtl-fpga/mercato`; uscite in cartelle fatte con `mktemp -d` sotto `/tmp`;
  mutanti in copie fuori dal repo):**
  - `python3 -I ricontrollo/prova_confronta_github.py "$(mktemp -d)"`: codice 0, "casi 400, fermati tutti e due (fuori
    formato) 54 , diversi 0", **uguale (`cmp`)** a `ricontrollo/uscita_prova_confronta_github.txt`;
  - `.py` e awk su `dati/github-codice.csv` contro `ricontrollo/github-codice-19-12.csv` e su `dati/github-codice-2.csv`
    contro `ricontrollo/github-codice-2-19-12.csv`: codice 0 tutti e 4, le 4 uscite **uguali (`cmp`)** a
    `uscita_confronta_github.txt`, `uscita_confronta_github_awk.txt`, `uscita_confronta_github_2.txt`,
    `uscita_confronta_github_2_awk.txt`;
  - la prova ora scrive un byte Latin-1 vero: `open(..., 'w', encoding='utf-8', errors='surrogateescape')` con
    `'Caf\udce9;o;v;5;o/p:x'` dà i byte `43 61 66 e9 3b ...` (`od -tx1`): 0xE9 da solo, non UTF-8. Le altre righe
    (`\ufeff`, `\u0665`, `\u00e9`) danno gli stessi byte di prima (UTF-8), e la lista ha sempre 18 righe, quindi la
    sequenza a caso non cambia: 54 fermati come prima;
  - quante volte la riga Latin-1 entra in un file nella prova (copia della prova che segna le scelte, con lo stesso
    ordine delle chiamate a `random`): **2 volte su 400 casi** (caso 108 nel file nuovo, caso 157 nel file vecchio). Nel
    caso 108 il file vecchio ha già un'altra riga fuori formato ("non ha 5 campi"), quindi tutti e due si fermano prima
    di leggere il nuovo: la riga Latin-1 conta **solo nel caso 157**;
  - mutante m3 del 35 (`.py` che legge il file come testo UTF-8, `open(p, encoding='utf-8', newline='')`, e controlla
    l'ASCII sul testo): con la prova di `f58bf28` "fermati 54, diversi 0" (passava); con la prova di oggi "fermati 53,
    **diversi 1**" (caso 157: .py codice 1 `UnicodeDecodeError ... 0xe9`, awk codice 2). La correzione tiene: il mutante
    ora è preso. Ma il numero è 1, non 3: vedi B1;
  - i due mutanti "senza controllo delle virgolette" (.py senza `'"' in x`, awk senza `/["]/`): "diversi 3" tutti e due,
    come scrive il registro del giro 11;
  - `.py` vero su file a mano, come vecchio e come nuovo: byte 0xE9 in azienda, BOM, campo file che comincia con " | ":
    codice 2 dal .py e dall'awk, stesso messaggio;
  - registro, giro 11 (frase cambiata): con i programmi di `aa7f80e`, un file UTF-16 con BOM (`ff fe 61 00 ...`) dà .py
    codice 1 (`UnicodeDecodeError`) e awk codice 2 ("intestazione diversa"); un byte 0xE9 dà .py codice 1 e awk codice 0
    con numeri. La frase "il .py usciva con codice 1 (non 2) su byte non UTF-8 ... mentre l'awk dava numeri (e su file
    UTF-16 con BOM, dove l'awk si fermava con 2)" è vera;
  - registro, giro 10 (commit `35cd43c`): la lista `fuori` della prova di `aa7f80e` (`git show aa7f80e:...`) ha **13**
    righe, e fra queste c'è già una riga con 6 campi (`A;o;v;5;o/p:x;y`): la frase vecchia "gli altri 2 erano il BOM e
    una riga con 6 campi" contava come fuori lista una riga che era nella lista. La frase nuova ("il BOM e un campo file
    che comincia con " | "") non ha questo problema: né il BOM né un campo file con " | " in testa sono nella lista di
    `aa7f80e`, e con i programmi di `aa7f80e` tutti e due si fermano con codice 2 su entrambi (provato);
  - registro, giro 12: "gstack ... (`35-...`): PULITO 0/0/0/1 (INCOMPLETE come prima)" vero (35, "Esito"); "5.120 prove"
    byte per byte vero (35); "3.500 ... casi a caso" vero (35); "Latin-1 scritta in UTF-8" vero (35 B1); nome `fuori` →
    `buone` nel .py vero (diff), ed era la nota 2 del 35; `confronta_github.py` cambia solo quel nome (diff: 3 righe);
  - diff senza chiavi o token (`grep` sulle righe aggiunte: solo la riga del 35 che dice "senza chiavi o token").
- **NON verificato:**
  - "Revisore esterno: PULITO (0/0/0/2)", "4.500 casi a caso" e "56 casi a mano" del giro 12: il 35 ha 3.500 casi e 36
    prove a mano; il resto viene dal revisore esterno del giro 12, che non è nel repo. Non è un errore provato;
  - che i 2 casi fuori lista del giro 10 fossero proprio il BOM e un campo file con " | " in testa: i comandi del giro 10
    non sono salvati (lo dice il registro). Ho provato solo che quei due casi sono fuori dalla lista e che si fermano.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.** Le correzioni sono giuste: la prova ora scrive il byte 0xE9 vero, e il
mutante "torna a leggere in UTF-8" (m3 del 35), che prima passava, ora è preso; il .py cambia solo un nome; uscite vere e
prova rifatte uguali a quelle salvate; le frasi del registro su giro 10 e giro 11 sono vere. Resta un basso nel testo:
il registro dice che quel mutante dà 3 diversi, ma ne dà 1.

## Rilievi (con prova)

### B1 — BASSO — `revisore-esterno.md` r. 349: "quel mutante dà 3 diversi" è falso, ne dà 1

Cosa dice: "un .py che torna a leggere in UTF-8 passava la prova (ora la prova scrive il byte 0xE9 vero: quel mutante dà
3 diversi, i programmi veri 0)". Il 3 è il numero del 35 per **la sua** correzione (aggiungere una riga alla lista, che
cambia la sequenza a caso: "fermati 48"). Il commit `e32a911` ha fatto un'altra cosa (ha **sostituito**
`'Caf\u00e9;...'` con `'Caf\udce9;...'`: la lista resta di 18 righe, la sequenza non cambia, fermati 54), e con questa
prova il numero non è stato rimisurato.

Prova (copia in una cartella `mktemp`, `.py` mutato come m3 del 35):

```
r. 17-18 del .py:  with open(p, encoding='utf-8', newline='') as h:  /  dati = h.read().encode('utf-8')
prova di f58bf28:   casi 400, fermati tutti e due (fuori formato) 54 , diversi 0
prova di e32a911:   casi 400, fermati tutti e due (fuori formato) 53 , diversi 1
   caso 108: 2 2  v.csv riga 2: non ha 5 campi          (la riga Latin-1 è nel nuovo, non viene letta)
   caso 157: 1 2  UnicodeDecodeError: 'utf-8' codec can't decode byte 0xe9 | awk: riga 3: carattere non ASCII stampabile
```

Un 3 si ottiene solo con un mutante diverso (`open(p, encoding='utf-8')` senza `newline=''`): casi 157, 199, 255; ma 199
e 255 vengono dalla riga con `\r` (gli a capo universali la rendono buona) e quel mutante era già preso dalla prova di
`f58bf28` ("diversi 2"), quindi non è "quel mutante" che "passava la prova".

Perché basso: nessun numero dei dati veri cambia e la conclusione (la prova ora prende il mutante) è vera. Ma il
registro dice una misura che non c'è, e fa sembrare la prova 3 volte più forte: il mutante è preso da **un solo caso su
400** (il 157).

Correzione: nel registro r. 349 scrivere "quel mutante dà 1 diverso (caso 157; la riga entra in 2 casi, ma nel 108 il
file vecchio si ferma prima)". Se si vuole una prova meno fragile, aggiungere un controllo fisso (non a caso) con la
riga Latin-1 nel file vecchio e nel nuovo, e rimisurare il mutante; in quel caso salvare la nuova uscita della prova.

### Note senza voto (nessuna cambia un numero)
1. La sostituzione ha tolto dalla lista la riga con "é" in UTF-8 nella chiave (`Caf\u00e9`); la "é" in UTF-8 resta nel
   campo file (`o/p:x\u00e9`, 6 volte nella prova) e il controllo ASCII è lo stesso per tutta la riga in tutti e due i
   programmi (`[^ -~]` su tutta la riga), quindi non si perde copertura del controllo.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `gstack-skill-start --skill review --model claude`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`,
  `SESSION_ID 415-1797700274-cf2bb2ae`, `UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`. Blocchi `upgrade-flow` e
  `telemetry-prompt`: **saltati** per istruzione del chiamante (aggiornamento e telemetria).
- Step 0-1: base fissata dal compito, `DIFF_BASE = f58bf28`, fine `e32a911`, più `35cd43c`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --diff-base f58bf28
  --all-specialists`: "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting" (le righe contate comprendono il merge
  n5-clock, fuori compito). `gstack-gate-diff f58bf28`: `listed=1 eligible=0 inspected=0 unread=0`; l'unico file
  elencato è un `.xz` del merge n5-clock (fuori compito). Nei file del compito: nessun gate allentato (la prova è più
  severa, non meno).
- Step 1.5: nessun piano legato al ramo ("Plan completion audit: not run"); intenzione dai messaggi di `e32a911` e
  `35cd43c` e dal rilievo B1 e nota 2 del 35. Scope Check: **CLEAN** (prova, .py, registro, rapporto 35). B1 e nota 2 del
  35 chiusi; numero del mutante sbagliato nel registro (B1 qui).
- Step 2: checklist letta; `PR type: mixed` (docs + Python). Pass 1: SQL, race, LLM, enum: non applicabili; Shell
  Injection: niente di nuovo (la prova usa `subprocess.run` con lista); Gate Integrity: nessun gate allentato. Pass 2:
  Completeness Gaps e Test (B1), Type Coercion at Boundaries (codifica: byte scritti controllati con `od`).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): 10 specialisti **non lanciati come istanze separate** (manca lo strumento Agent). Applicati da
  me: testing (prova rifatta, mutante m3 e variante senza `newline=''`, mutanti delle virgolette, conteggio delle scelte
  della riga Latin-1: B1), data-migration (byte scritti dalla prova; 4 CSV veri), api-contract (uscite salvate uguali,
  codici 0/2), cross-cutting (registro giri 10-12 contro 33-35 e contro il codice di `aa7f80e`: B1, resto vero o non
  verificabile), maintainability (nome `buone`), security (nessun segreto), performance, simplification, design,
  state-machines: niente da segnalare.
- Step 4.7 (QA esplorativa, superficie "functional"): 4 uscite vere; prova; 3 mutanti; 3 file a mano con il .py e
  l'awk di oggi e di `aa7f80e`; file UTF-16 con i programmi di `aa7f80e`.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; voce esterna non disponibile da qui.
  Rubrica: codifica (byte 0xE9, BOM, UTF-16), a capo (`\r` con e senza `newline=''`), ordine di lettura dei file
  (vecchio prima del nuovo), fragilità della prova (un solo caso). Rilievi: B1, nota 1.
- Step 5: sola lettura per il compito: nessuna correzione applicata al repo.
- Step 5.8: non registrato nel log di gstack (sola lettura); completezza: `completed:false` (specialisti non
  indipendenti).

Pre-Landing Review: 1 issue (0 critical, 1 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 10/10) docs/rtl-fpga/piano-b-uvm/gstack/revisore-esterno.md:349 — "quel mutante dà 3 diversi": con la prova di e32a911 il mutante m3 (UTF-8, newline='') dà 1 diverso (solo caso 157); il 3 era del rimedio proposto dal 35, non di quello applicato
Gate edits: none detected in scope (1 listed, a binary of the n5-clock merge, out of scope; 0 eligible; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16)
