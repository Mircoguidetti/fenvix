# Review gstack, seconda passata, giro 15: correzioni del giro 14 (`git diff 354efff a28fbcb`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `a28fbcb`. Diff da giudicare: solo
`docs/rtl-fpga/piano-b-uvm/gstack/revisore-esterno.md` (due frasi cambiate, r. 349-350 e r. 358-359, e la sezione
nuova "giro 14", r. 363-369). `37-review-seconda-passata-giro14.md` è un rapporto: letto come fonte, con 35 e 36, non
giudicato.
Skill: gstack `review`, modalità "full review" con `--all-specialists` (`/root/.claude/skills/gstack/review/SKILL.md`
e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda. **Skill INCOMPLETE:** in questa istanza non
c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho applicati io uno per uno, non come istanze
separate. Nessun commit, push o PR; nessun file del repo toccato tranne questo. API di ricerca codice di GitHub e
`calcoli/github_codice.py` non usati. Python 3.13.18, `awk` = mawk (`readlink -f` → `/usr/bin/mawk`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (tutto in copie di `lab/rtl-fpga/mercato` fatte con `git archive` in una cartella `mktemp -d` sotto
  `/tmp`; prove lanciate da dentro la copia; mutanti solo nelle copie):**
  - **origine del vecchio "3 diversi" (la domanda).** Ho rifatto la correzione proposta dal 35: prova di `f58bf28` con
    `'Caf\udce9;o;v;5;o/p:x'` **aggiunta in fondo** alla lista `fuori` (19 righe) e file scritti con
    `open(f'{T}/{nome}.csv', 'w', encoding='utf-8', errors='surrogateescape')`. Mutante = `confronta_github.py` con le
    r. 17-18 cambiate in `with open(p, encoding='utf-8', newline='') as h:` / `dati = h.read().encode('utf-8')`. Fatto
    con il `.py` di `f58bf28` e con quello di `a28fbcb` (differiscono solo per il nome `fuori`/`buone`; l'awk è uguale,
    `cmp`): risultati identici.

    ```
    correzione proposta dal 35 (prova f58bf28 + riga in fondo + surrogateescape):
      .py vero:            casi 400, fermati tutti e due (fuori formato) 48 , diversi 0
      mutante newline='':  DIVERSO caso 10 / 220 / 374  (.py codice 1, UnicodeDecodeError ... byte 0xe9; awk codice 2
                           "carattere non ASCII stampabile")
                           casi 400, fermati tutti e due (fuori formato) 45 , diversi 3
      mutante senza newline='':  casi 10, 185, 220, 276, 332, 374 → diversi 6 (fermati 42)
    ```

    Quindi il "3" è **dello stesso mutante** (`newline=''`), **sulla correzione proposta dal 35**, con **48 fermati** e
    casi **10, 220, 374**: le frasi nuove di r. 349-350 e r. 358-359 sono vere. Il 35 (r. 91-92) scrive "fermati 48",
    "mutante m3 diversi 3", senza i casi; i casi vengono dal 37 e li ho rimisurati;
  - che il "3 diversi" corretto è quello scritto prima: `git show e32a911:.../revisore-esterno.md` r. 349 "quel mutante
    dà 3 diversi"; la frase si riferisce a "un .py che torna a leggere in UTF-8", cioè il mutante con `newline=''`;
  - prova applicata (`a28fbcb`, uguale a `354efff`: il diff tocca solo `docs/`): "casi 400, fermati ... 55 , diversi
    0", **uguale (`cmp`)** a `ricontrollo/uscita_prova_confronta_github.txt`; mutante con `newline=''` 2 diversi (casi
    1, 157); senza `newline=''` 4 diversi (1, 157, 199, 255). Come scritto a r. 360-361 e nella sezione giro 14;
  - sezione giro 14, "la sequenza a caso è la stessa di prima in 399 casi su 400 (confronto dei 790 file generati)":
    rifatto con `subprocess.run` intercettato sulla prova di `35cd43c` e su quella di `a28fbcb`. Unico caso diverso: il
    caso 1, dove `n.csv` di oggi comincia con tutti i byte di quello di prima e aggiunge solo `Caf\xe9;o;v;5;o/p:x\n`
    (prima .py 0 e awk 0, ora 2 e 2, "n.csv riga 3: carattere non ASCII stampabile"). Fermati 54 → 55. File generati:
    400 × 2 meno i 10 casi "stesso file" (`caso % 41 == 0`: 0, 41, …, 369) = **790**: giusto;
  - sezione giro 14, "gstack ... (`37-...`): PULITO 0/0/0/1 (INCOMPLETE come prima)", "il caso 1 ha il byte 0xE9
    vero", "55 fermati e 0 diversi", "i mutanti danno 2 e 4": tutto scritto nel 37 e rimisurato qui;
  - "Corretta con le parole provate dai due revisori": le frasi nuove sono quelle proposte dal 37 (B1, "Correzione"),
    tranne l'ultima parte della seconda, non riportata (vedi nota 1);
  - diff senza chiavi o token (`grep -iE 'key|token|secret|password|ghp_|sk-'` sulle righe del diff: solo la riga del
    37 che dice "senza chiavi o token").
- **NON verificato:**
  - "Revisore esterno: PULITO (0/0/0/1)" del giro 14, "Tutti e due" e "uguale nei due": il rapporto del revisore
    esterno del giro 14 non è nel repo. Non è un errore provato.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO.** Le due frasi corrette e la sezione nuova sono vere: il vecchio
"3 diversi" era dello stesso mutante (legge in UTF-8 con `newline=''`) misurato sulla correzione proposta dal 35, con 48
fermati e casi 10, 220, 374 (rifatto: identico con il `.py` di `f58bf28` e di `a28fbcb`); i numeri della sezione giro 14
(399 casi su 400, 790 file, 55/0, 2 e 4) sono giusti.

## Rilievi (con prova)

Nessuno.

### Note senza voto (nessuna cambia un numero)
1. Il 37 proponeva per r. 358-359 anche "sulla prova applicata un 3 lo dà solo il mutante senza `newline=''` (157, 199,
   255, gli ultimi due per il `\r`)". Non è stato scritto. Non manca niente di vero: la riga 360-361 dà già i numeri
   misurati sulla prova di oggi.
2. Le righe cambiate r. 350 (227 caratteri) e r. 359 (200) sono molto più lunghe delle altre del registro (a capo a
   circa 120). Solo forma.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `gstack-skill-start --skill review --model claude`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`,
  `SESSION_ID 415-1797700910-da414824`, `UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`, `TELEMETRY: off`. Aggiornamento e
  domanda sulla telemetria: **saltati** per istruzione del chiamante.
- Step 0-1: base fissata dal compito, `DIFF_BASE = 354efff`, fine `a28fbcb`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --diff-base 354efff
  --all-specialists --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 158`, "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting", `edgeCaseAuditMode: subagent`. `gstack-diff-scope 354efff`: solo `SCOPE_DOCS=true`.
  `gstack-gate-diff 354efff`: `listed=0 eligible=0 inspected=0 unread=0`. `gstack-specialist-stats`: nessuno
  specialista escluso.
- Step 1.5: nessun piano legato al ramo; intenzione dal messaggio di `a28fbcb` e dal B1 del 37. Scope Check: **CLEAN**
  (registro e rapporto 37). B1 del 37 chiuso.
- Step 2: checklist letta; `PR type: docs`. Pass 1 (SQL, race, LLM, shell, enum, gate, approval): non applicabili,
  nessun codice cambiato. Pass 2: Completeness Gaps (nota 1), Repo Conventions (nota 2).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): 10 specialisti **non lanciati come istanze separate** (manca lo strumento Agent). Applicati da
  me: testing (correzione proposta dal 35 rifatta con 3 varianti del `.py` × 2 versioni; prova applicata con 3
  varianti; sequenza a caso confrontata caso per caso con `35cd43c`), cross-cutting (frasi del registro contro 35, 36,
  37 e `e32a911`: vere), data-migration (byte 0xE9 nei file: preso dall'`UnicodeDecodeError ... 0xe9` e dal confronto
  dei byte), api-contract (uscita salvata uguale), maintainability (nota 2), security (nessun segreto), performance,
  simplification, design, state-machines: niente da segnalare.
- Step 4.7 (QA, superficie "functional"): le misure sopra.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed` (`codex` assente); voce esterna non
  disponibile da qui. Rubrica: quale `.py` di base per il mutante (`f58bf28` o `a28fbcb`: stesso risultato), quale
  mutante (con o senza `newline=''`: 3 contro 6), conteggio dei file (790 contro 800 chiamate). Rilievi: nessuno.
- Step 5: sola lettura per il compito: nessuna correzione applicata al repo.
- Step 5.8: `completed:false` (specialisti e edge-case audit non indipendenti).

Pre-Landing Review: No issues found. — INCOMPLETE (specialisti e edge-case audit non indipendenti)
Gate edits: none detected (listed=0, eligible=0; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16)
