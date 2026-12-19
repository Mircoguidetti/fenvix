# Review gstack, seconda passata, giro 11: correzioni del giro 10 (`git diff 8a8095c aa7f80e`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `aa7f80e` (`33-review-seconda-passata-giro10.md` è un rapporto: letto per
sapere cosa andava corretto, non giudicato). Skill: gstack `review`, modalità "full review" con `--all-specialists`
(`/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda.
**Skill INCOMPLETE:** in questa istanza non c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho
applicati io uno per uno, non come istanze separate. Nessun commit, push o PR; nessun file del repo toccato tranne
questo. API di ricerca codice di GitHub e `calcoli/github_codice.py` non usati (il secondo solo letto, r. 26-28).
Su questa macchina `awk` e `nawk` sono mawk (`readlink -f /usr/bin/nawk` → `/usr/bin/mawk`); gawk non c'è: un awk solo.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `aa7f80e` fatta con `git archive` in `/tmp/rev34.5mO7/`, uscite in
  `/tmp/rev34out.iSpq/`, casi a mano in `/tmp/rev34casi.uXtv/`, generatore in `/tmp/rev34s.7aI4/fuzz.py`, mutanti in
  `/tmp/rev34m.*`, correzione provata in `/tmp/rev34fix.*`):**
  - i file della copia (`confronta_github.awk`, `.py`, `prova_confronta_github.py`, 4 CSV) sono uguali (`cmp`) a quelli
    della cartella di lavoro;
  - da `lab/rtl-fpga/mercato`, `python3 -I ricontrollo/confronta_github.py` e `awk -F';' -f
    ricontrollo/confronta_github.awk` su `dati/github-codice.csv` contro `ricontrollo/github-codice-19-12.csv` e su
    `dati/github-codice-2.csv` contro `ricontrollo/github-codice-2-19-12.csv`: codice 0 tutti e 4, e le 4 uscite sono
    **uguali byte per byte** (`cmp`) a `uscita_confronta_github.txt`, `uscita_confronta_github_2.txt`,
    `uscita_confronta_github_awk.txt`, `uscita_confronta_github_2_awk.txt`. Numeri: chiavi 420/420/420 e 174/174/174,
    totale cambiato 5 e 2, repo cambiati 0 e 0, file cambiati 2 e 0, il resto 0;
  - `python3 -I ricontrollo/prova_confronta_github.py "$(mktemp -d)"`: "casi 400, fermati tutti e due (fuori formato) 51
    , diversi 0", uguale (`cmp`) a `uscita_prova_confronta_github.txt`. Con una copia della prova che segna i casi in cui
    mette una riga fuori formato o il BOM (senza cambiare la sequenza a caso): **i casi segnati sono 51 e sono proprio i
    51 fermati**, nessun caso non coerente;
  - 24 file fuori formato provati uno per uno, ognuno come vecchio e come nuovo (48 prove: le 13 righe `fuori` della
    prova, più `A"B;…`, `05 ` con spazio, `o/p:x | ` finale, `o/:x`, `/p:x`, `o/p:`, `o/p/q:x`, BOM, colonna in più,
    `Azienda` maiuscola, file con solo `\n`): **48 su 48 fermati da tutti e due con codice 2**;
  - file di 0 byte (come vecchio, come nuovo, tutti e due) e solo intestazione senza a capo: accettati da tutti e due,
    stessi numeri;
  - un generatore mio (`fuzz.py`): righe giuste mutate inserendo o togliendo a caso `; | " \r : / spazio tab - _ + 0 1 9 é
    BOM ٥ \v \f \x1c U+2028 U+0085 \` e simili, intestazione mutata nel 10% dei casi, file che finiscono senza a capo o con
    una riga vuota. Semi 11 e 12 × 1.500 casi: **0 diversi su 3.000** (1.232 accettati da tutti e due con gli stessi 17
    numeri, 1.768 fermati da tutti e due con codice 2). Anche NUL nei nomi e negli elementi, caratteri di controllo,
    Unicode negli elementi: stessi numeri;
  - 4 CSV veri: UTF-8 valido, **0 byte non ASCII**, campo più lungo 1.271 caratteri (`dati/github-org*.csv`: 0 byte non
    ASCII, campo più lungo 43);
  - testo nuovo di `revisore-esterno.md`: "il 32 ne conta 9.000, ma sono 4.500 casi rifatti due volte" è vero (32 r. 30:
    "Semi 2, 3, 4 × 1500 casi, con mawk e con nawk ... (9.000 casi)"); "il 31 ne conta 10.300" è vero (31 r. 62); "PULITO
    0/0/0/2 (INCOMPLETE)" del 33 è vero (33 r. 47 e 143); "51 casi su 400: si fermano tutti e due" è vero (sopra); "sui 4
    CSV veri nessuno si ferma e le uscite sono uguali" è vero; i bassi del 33 (spiegazione delle virgolette, righe con
    meno di 5 campi, BOM, `1_000`) sono chiusi: le righe di B2 del 33 ora fermano tutti e due (provate sopra);
  - RICONTROLLO §3-ter r. 138-140: "controllato da tutti e due i programmi, che si fermano se un file non lo rispetta (la
    prova mette anche righe fuori formato: in quei casi si fermano tutti e due); i 4 CSV veri lo rispettano": vero per
    il formato scritto (ma vedi B1 per due casi che il formato scritto non nomina);
  - diff senza chiavi o token (`grep` sulle righe aggiunte: solo la riga del 33 che dice "senza chiavi o token").
- **NON verificato:**
  - "sono 5.800 casi diversi, con un awk solo" (registro, giro 8): 4.500 dai semi 2-4 sono certi; gli 800 (mawk) e 500
    (nawk) del 31 vengono da `/tmp/rev31s.9B3d/prova3.py`, che prende il seme dalla riga di comando, e il 31 non scrive
    i semi. Se il seme era lo stesso, i 500 sono i primi 500 degli 800 e i casi diversi sono 5.300. Non si può sapere:
    non è un errore provato;
  - "Revisore esterno: 0/0/1/1", "il revisore ha scritto NON PULITO", "cifre non ASCII" e "15 casi fuori formato provati
    uno per uno" (registro, giro 10): vengono dal revisore esterno del giro 10 e dal lavoro di correzione, che non sono nel
    repo. Al posto dei 15 ho provato 24 casi miei (sopra): tutti fermati.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.** Le correzioni del giro 10 sono giuste sui dati veri e su quello che il 33
chiedeva: le 4 uscite vere e la prova rifatte sono uguali a quelle salvate; i 51 casi fermati della prova sono proprio
quelli con una riga fuori formato o il BOM; 48 prove fuori formato fatte a mano e 3.000 casi a caso danno sempre la
stessa risposta nei due programmi (o tutti e due si fermano con codice 2, o tutti e due danno gli stessi 17 numeri).
Restano due buchi, tutti e due fuori dai dati veri (nessun numero dei documenti cambia):
B1, due tipi di file che il formato scritto ammette e che l'awk accetta mentre il .py si ferma con un errore di Python
(codice 1, non 2); B2, la prova non controlla il divieto di virgolette nei campi 1-4: toglierlo da uno dei due
programmi lascia la prova a 0 diversi, ma cambia i numeri.

## Rilievi (con prova)

### B1 — BASSO — `confronta_github.py` r. 15 e 33 (e awk r. 6-11): file nel formato scritto che l'awk accetta e il .py no

Cosa dice: awk r. 6-7 "controllato da tutti e due i programmi, che si fermano con codice 2 e un messaggio se un file non
lo rispetta", r. 10 "Dentro questo formato i due modi danno gli stessi numeri"; `.py` r. 10-11 "fuori formato il
programma si ferma con codice 2". Il formato scritto non dice niente sulla codifica né sulla lunghezza dei campi.

Prova (file in `/tmp/rev34casi.uXtv/`, lanciati da `lab/rtl-fpga/mercato`):

```
u: vecchio  Caf\xe9;o;v;5;o/p:x   nuovo  Caf\xe9;o;v;6;o/p:x     (é scritta in Latin-1, un byte non UTF-8)
   py: codice 1, UnicodeDecodeError: 'utf-8' codec can't decode byte 0xe9
   awk: codice 0, "totale cambiato 1"
x: vecchio  A;o;v;5;\xff/p:x      nuovo  A;o;v;5;\xfe/p:x
   py: codice 1, UnicodeDecodeError;   awk: codice 0, "repo dei primi 10 cambiati 1"
l: vecchio  (200.000 volte A);o;v;5;o/p:x   nuovo  stessa azienda;o;v;6;o/p:x
   py: codice 1, _csv.Error: field larger than field limit (131072)   (in csv.DictReader, r. 33)
   awk: codice 0, "totale cambiato 1"
```

Tutti e tre rispettano ogni punto del formato scritto (intestazione giusta, 5 campi, niente virgolette e `\r`,
risultati solo cifre, elementi `org/repo:percorso`). Quindi i due controlli **non** accettano e rifiutano esattamente gli
stessi file, e il .py non si ferma con codice 2. Nei 4 CSV veri 0 byte non ASCII e campo più lungo 1.271: nessun numero
cambia.

Correzione provata (in `/tmp/rev34fix.*`, copia): nel .py leggere i byte come fa mawk e togliere il tetto del modulo csv:

```python
import csv, re, sys
csv.field_size_limit(sys.maxsize); sys.stdout.reconfigure(errors="surrogateescape")
...  open(p, newline='', encoding='utf-8', errors='surrogateescape')            # in formato()
...  csv.DictReader(open(p, encoding='utf-8', errors='surrogateescape'), delimiter=';')   # in leggi()
```

Con questa modifica: u, x, l e un campo da 3.000.000 caratteri danno codice 0 e gli stessi numeri dell'awk; le 2 uscite
vere del .py sono uguali (`cmp`) a quelle salvate; la prova dà ancora "51 , diversi 0" (anche con `LC_ALL=C.UTF-8`);
`fuzz.py` seme 13, 300 casi: 0 diversi. In alternativa, scrivere nel formato "testo UTF-8 valido, ogni campo sotto
131.072 caratteri; fuori da questo il .py si ferma con un errore di Python e l'awk no".

### B2 — BASSO — `prova_confronta_github.py` r. 26-27: la prova non controlla il divieto di virgolette (awk r. 27, .py r. 25)

Cosa dice: RICONTROLLO r. 139-140 e registro giro 10 presentano la prova come controllo del formato ("la prova mette
anche righe fuori formato"). L'unica riga con virgolette fra le `fuori` è `A;o;v;5;"o/p:x"`, dove la virgoletta sta nel
campo 5: lì anche il controllo degli elementi (`elemento_ok` / `ELEMENTO`, che escludono `"`) ferma il programma. Il
controllo `["\r]` / `'"' in x` non è mai l'unico a fermare una riga.

Prova (mutanti in `/tmp/rev34m.*`, prova rilanciata ogni volta da `lab/rtl-fpga/mercato`):

```
m3: .py senza  '"' in x                → prova: "fermati 51 , diversi 0"   (non se ne accorge)
m6: awk con /\r/ al posto di /["\r]/   → prova: "fermati 51 , diversi 0"   (non se ne accorge)
ma i due mutanti cambiano i numeri:  vecchio  "A";o;v;5;o/p:x   nuovo  A;o;v;6;o/p:x
   originali: tutti e due codice 2 ("virgolette o \r")
   m3 (.py):  in comune 1, totale cambiato 1   (csv legge "A" come A)
   m6 (awk):  in comune 0, solo vecchie 1, solo nuove 1, totale cambiato 0
```

Per confronto, la prova prende altri mutanti del controllo: awk con `NF < 3` al posto di `NF != 5` → 7 diversi; awk senza
il tetto di 15 cifre → 2; awk che ammette spazi negli elementi → 1; .py che accetta il BOM → 7. Il codice di oggi è
giusto (le 48 prove a mano e i 3.000 casi a caso includono `A"B;…` e virgolette in tutti i campi: fermati tutti e due);
manca solo la prova che lo tiene giusto.

Correzione: aggiungere alle `fuori` almeno `'"A";o;v;5;o/p:x'` e `'A;o;"v";5;o/p:x'` (virgoletta fuori dal campo 5);
rilanciare e salvare l'uscita; controllare che m3 e m6 diano ora diversi > 0.

### Note senza voto (nessuna cambia un numero)
1. Un file che non esiste: awk (mawk) esce con codice 2 ("cannot open"), il .py con 1 (FileNotFoundError). Il codice 2
   dell'awk quindi non vuol dire solo "fuori formato". Riguarda come si lancia il programma, non i dati.
2. RICONTROLLO r. 137-138 "su 400 coppie ... danno gli stessi numeri": i numeri si confrontano su 349 coppie; sulle
   altre 51 tutti e due si fermano, come dice la frase subito dopo. Letto insieme, il testo è giusto.
3. Commento in testa alla prova (r. 1): "+3" è ancora nell'elenco dei valori, ma ora sta solo fra le righe fuori formato.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `gstack-skill-start --skill review`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`,
  `TELEMETRY: off`, `SESSION_ID 415-1797698854-2e18d7f4`. Aggiornamento di gstack e telemetria **saltati** per
  istruzione del chiamante.
- Step 0-1: base fissata dal compito, `DIFF_BASE = 8a8095c`, fine `aa7f80e`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --all-specialists`:
  `REVIEW_MODE: multi-agent`, `totalDiffLines 242`, `edgeCaseAuditMode: subagent`. `gstack-gate-diff 8a8095c`:
  `listed=0 eligible=0 inspected=0 unread=0`.
- Step 1.5: nessun piano legato al ramo ("Plan completion audit: not run"); intenzione dal messaggio di `aa7f80e` ("i due
  confronti GitHub controllano il formato e si fermano fuori formato; registri senza doppioni") e dai rilievi del 33.
  Scope Check: **CLEAN** (awk, .py, prova, uscita della prova, RICONTROLLO, registro, più il rapporto 33). B1 e B2 del
  33 chiusi; la promessa "stessi file accettati e rifiutati" ha i due buchi di B1.
- Step 2: checklist letta; `PR type: mixed` (docs + Python + awk). Pass 1: SQL, race, LLM, enum, approval: non
  applicabili; Shell Injection: niente di nuovo (la prova usa `subprocess.run` con lista). Pass 2: Completeness Gaps
  (B1, B2), Type Coercion at Boundaries (codifica, tetto del modulo csv: B1), Column/Field Name Safety (virgolette: B2).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**
  (manca lo strumento Agent). Applicati da me: testing (prova rifatta e strumentata, 6 mutanti: B2), data-migration
  (formato contro byte non UTF-8 e campi lunghi: B1; 4 CSV veri controllati), api-contract (uscite salvate uguali; codici
  di uscita: B1, nota 1), cross-cutting (registro contro 31, 32, 33: veri o non verificabili, sopra), security (nessun
  segreto), maintainability, simplification, design, performance, state-machines: niente da segnalare.
- Step 4.7 (QA esplorativa, superficie "functional"): 4 uscite vere; prova del repo e copia strumentata; 48 prove fuori
  formato a mano; 3.000 casi a caso; casi u, x, l, n2-n5, c, e, s, file vuoti e mancanti.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; voce esterna non disponibile da qui.
  Rubrica: codifica, NUL, separatori di riga Unicode, campi lunghi, file vuoti, file mancanti, virgolette fuori dal campo
  5. Rilievi: B1, B2, nota 1.
- Step 5: sola lettura per il compito: nessuna correzione applicata al repo (correzione di B1 provata solo in una copia).
- Step 5.8: `completed:false` (specialisti non indipendenti); edge-case `in-host`.

Pre-Landing Review: 2 issues (0 critical, 2 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.py:15 — byte non UTF-8 o campo > 131.072 caratteri: awk codice 0 con numeri, .py codice 1 (UnicodeDecodeError / csv field limit), dentro il formato scritto
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/prova_confronta_github.py:26 — togliere il controllo delle virgolette dal .py o dall'awk lascia la prova a 0 diversi ma cambia i numeri su "A";o;v;5;…
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
