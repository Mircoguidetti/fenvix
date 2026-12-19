# Review gstack, seconda passata, giro 12: correzioni del giro 11 (`git diff aa7f80e f58bf28`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `f58bf28` (`34-review-seconda-passata-giro11.md` è un rapporto: letto per
sapere cosa andava corretto, non giudicato). Skill: gstack `review`, modalità "full review" con `--all-specialists`
(`/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda.
**Skill INCOMPLETE:** in questa istanza non c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho
applicati io uno per uno, non come istanze separate. Nessun commit, push o PR; nessun file del repo toccato tranne
questo. API di ricerca codice di GitHub e `calcoli/github_codice.py` non usati. Su questa macchina `awk` e `nawk` sono
mawk (`readlink -f` → `/usr/bin/mawk`); gawk non c'è: un awk solo.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `f58bf28` fatta con `git archive` in `/tmp/rev35.58hT/`, uscite in
  `/tmp/rev35out.1MNv/`, casi a mano in `/tmp/rev35casi.H0xQ/`, programmi miei in `/tmp/rev35s.T4ey/` (`cmp2.py`,
  `byte.py`, `fuzz.py`, `fuori.py`), mutanti in `/tmp/rev35m.Zxcd/`, correzione provata in `/tmp/rev35fix.*`):**
  - i file della copia (awk, .py, prova, 4 CSV) sono uguali (`cmp`) a quelli della cartella di lavoro, che non ha
    modifiche (`git status` vuoto);
  - da `lab/rtl-fpga/mercato`, `.py` e awk su `dati/github-codice.csv` contro `ricontrollo/github-codice-19-12.csv` e su
    `dati/github-codice-2.csv` contro `ricontrollo/github-codice-2-19-12.csv`: codice 0 tutti e 4, stderr vuoto, le 4
    uscite **uguali byte per byte** (`cmp`) a `uscita_confronta_github.txt`, `uscita_confronta_github_2.txt`,
    `uscita_confronta_github_awk.txt`, `uscita_confronta_github_2_awk.txt` (chiavi 420/420/420 e 174/174/174, totale
    cambiato 5 e 2, file cambiati 2 e 0, il resto 0). I 4 CSV hanno 0 righe con caratteri fuori da spazio-`~`;
  - `python3 -I ricontrollo/prova_confronta_github.py "$(mktemp -d)"`: "casi 400, fermati tutti e due (fuori formato) 54
    , diversi 0", uguale (`cmp`) a `uscita_prova_confronta_github.txt`;
  - **ogni byte da 0 a 255**, messo in 10 punti diversi (azienda, parola, risultati, org, repo, percorso, fra due
    elementi, intestazione, riga in più a fine file, campo file di una riga con risultati vuoto), con il file mutato
    come vecchio e come nuovo: 5.120 prove, **0 diverse** (4.006 fermate da tutti e due con codice 2, 1.114 accettate
    da tutti e due con gli stessi 17 numeri). Fra queste: NUL, DEL, `\r`, tab, `\x1c` (il SUBSEP dell'awk), 0x80-0xff:
    fermati tutti e due; `\` in org, repo e percorso: accettato da tutti e due, stessi numeri;
  - un generatore mio (`fuzz.py`: chiavi e elementi fatti con tutti i caratteri ASCII stampabili ammessi, totali con 15
    cifre e zeri davanti, -1, vuoti, file di 0 byte, senza a capo finale, stesso file due volte, una riga mutata nel 25%
    dei file con `; " \r \t spazio | : / NUL DEL é \x1c - + x` o un carattere tolto). Semi 21-25 × 700 casi: **0 diversi
    su 3.500** (2.374 accettati da tutti e due con gli stessi numeri, 1.126 fermati da tutti e due);
  - le 18 righe `fuori` della prova, una per una, in un file come vecchio e come nuovo: 36 su 36 fermate da tutti e due;
  - file di 0 byte e solo intestazione senza a capo, in tutte le coppie: stessi numeri; campo da 200.000 caratteri:
    stessi numeri (il tetto di 131.072 del giro 11 non c'è più); 300.000 righe: stessi numeri, 6,5 s;
  - codici di uscita: su tutti i file provati sopra (contenuto) i due danno solo 0 o 2. Diversi solo per come si lancia
    il programma (nota 1);
  - i due mutanti "senza controllo delle virgolette" (.py senza `'"' in x`, awk senza `/["]/`): la prova dà "diversi 3"
    con tutti e due, come scrive il registro r. 338-339; il mutante "awk senza controllo ASCII": "diversi 7";
  - registro r. 330-339: "PULITO 0/0/0/2 (INCOMPLETE)" del 34 vero (34 r. 60); "48 casi fuori formato a mano" vero
    (34 r. 28-30); "codice 1 (non 2) su byte non UTF-8 ... campi oltre 131.072" vero (34 B1); "ora 54 casi su 400 ...
    0 diversi" vero (sopra); "il .py legge le righe da sé" vero (`.py` r. 17-20); "5.800" → "fra 5.300 e 5.800" fatto
    (r. 299); "Latin-1": **non vero**, vedi B1;
  - diff senza chiavi o token (`grep` sulle righe aggiunte: solo la riga del 34 che dice "senza chiavi o token").
- **NON verificato:**
  - "Revisore esterno: PULITO (0/0/0/1)", "3.000 casi a caso in più **a testa**" e "file UTF-16" (registro r. 332-335):
    il 34 ha 3.000 casi e non parla di UTF-16; il resto viene dal revisore esterno del giro 11, che non è nel repo. Non è
    un errore provato.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.** Le correzioni del giro 11 sono giuste: dentro il formato scritto i due
programmi accettano e rifiutano gli stessi file e danno gli stessi numeri (5.120 prove byte per byte, 3.500 casi a
caso, 36 righe fuori formato a mano: 0 diversi), e su un file escono solo con 0 o 2. Uscite vere e prova rifatte uguali
a quelle salvate. Resta un basso, fuori dai dati veri: la prova e il registro dicono "Latin-1", ma la prova scrive la
"é" in UTF-8, quindi non tiene la correzione di B1 del 34.

## Rilievi (con prova)

### B1 — BASSO — `prova_confronta_github.py` r. 28 e 38, `revisore-esterno.md` r. 338 (e messaggio di `f58bf28`): "Latin-1" non c'è

Cosa dice: registro r. 338 "la prova ha 5 righe fuori formato in più (virgolette nella chiave, Latin-1, é, tab)";
messaggio del commit "prova con virgolette e Latin-1". La riga è `'Caf\u00e9;o;v;5;o/p:x'` e la prova scrive i file con
`open(f'{T}/{nome}.csv', 'w')` (r. 38), cioè in UTF-8 (`python3 -I`: `utf8_mode 1`, codifica `utf-8`).

Prova:

```
python3 -I -c "open('x.csv','w').write('Caf\u00e9;o;v;5;o/p:x\n')"; od -c x.csv
   C   a   f 303 251   ;   o ...      (é = 0xC3 0xA9, UTF-8 valido; nessun byte Latin-1 0xE9 da solo)
```

Quindi la prova non mette mai un byte non UTF-8, che era proprio il caso di B1 del 34. Mutante m3 (`/tmp/rev35m.Zxcd/m3`):
.py che torna a leggere il file come testo UTF-8 (`open(p, encoding='utf-8', newline='')`) e controlla l'ASCII sul
testo invece che sui byte:

```
prova (da m3):                       casi 400, fermati tutti e due (fuori formato) 54 , diversi 0   (non se ne accorge)
vecchio A;o;v;5;o/p:x  nuovo Caf\xe9;o;v;5;o/p:x  (byte 0xE9 da solo)
   m3 .py:        codice 1, UnicodeDecodeError: 'utf-8' codec can't decode byte 0xe9
   .py di oggi:   codice 2, "riga 2: carattere non ASCII stampabile"
   awk:           codice 2, "riga 2: carattere non ASCII stampabile"
```

Il codice di oggi è giusto (anche le 5.120 prove byte per byte lo dicono); manca solo la prova che lo tiene giusto, e il
registro descrive una prova che non c'è.

Correzione provata (copia in `/tmp/rev35fix.*`): aggiungere alle `fuori` una riga con un byte Latin-1 vero,
`'Caf\udce9;o;v;5;o/p:x'`, e scrivere i file con `open(f'{T}/{nome}.csv', 'w', encoding='utf-8',
errors='surrogateescape')` (il `\udce9` diventa il byte 0xE9). Risultato: prova "fermati 48 , diversi 0" (la sequenza a
caso cambia perché la lista è più lunga), mutante m3 "diversi 3". Poi salvare la nuova uscita della prova, scrivere 48
dove serve e nel registro "é in UTF-8 e un byte Latin-1" al posto di "Latin-1, é".

### Note senza voto (nessuna cambia un numero)
1. Come si lancia il programma (non il contenuto del file), oltre al file che non esiste già notato nel 34: una
   cartella al posto di un file dà .py codice 1 (`IsADirectoryError`) e awk codice 2 ("read error"); con un solo
   argomento il .py esce con 1 (`IndexError`) e l'awk legge lo standard input ed esce con 0.
2. `confronta_github.py` r. 21-37: in `formato()` la lista delle righe **buone** si chiama `fuori`, mentre nella prova
   `fuori` sono le righe fuori formato. Solo un nome che confonde.
3. Mutante "awk che controlla l'ASCII solo dopo l'intestazione": la prova non se ne accorge, ma è equivalente (una
   intestazione con un carattere non ASCII è comunque diversa da quella richiesta e si ferma): non è un buco.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `gstack-skill-start --skill review`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`,
  `SESSION_ID 415-1797699419-a4089640`, `UPGRADE_AVAILABLE 1.111.7.0 1.113.1.0`. Aggiornamento di gstack e telemetria
  **saltati** per istruzione del chiamante.
- Step 0-1: base fissata dal compito, `DIFF_BASE = aa7f80e`, fine `f58bf28`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --all-specialists`:
  `REVIEW_MODE: multi-agent`, `totalDiffLines 233`, `edgeCaseAuditMode: subagent`. `gstack-gate-diff aa7f80e`:
  `listed=0 eligible=0 inspected=0 unread=0`.
- Step 1.5: nessun piano legato al ramo ("Plan completion audit: not run"); intenzione dal messaggio di `f58bf28` e dai
  rilievi B1-B2 del 34. Scope Check: **CLEAN** (awk, .py, prova, uscita della prova, registro, più il rapporto 34). B1
  e B2 del 34 chiusi nel codice; la prova di B1 manca (B1 qui).
- Step 2: checklist letta; `PR type: mixed` (docs + Python + awk). Pass 1: SQL, race, LLM, enum, approval: non
  applicabili; Shell Injection: niente di nuovo (la prova usa `subprocess.run` con lista); Gate Integrity: nessun gate
  allentato (0 hunk). Pass 2: Completeness Gaps e Test (B1), Type Coercion at Boundaries (codifica: provata byte per
  byte, nessun rilievo), Column/Field Name Safety (nota 2).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**
  (manca lo strumento Agent). Applicati da me: testing (prova rifatta, 5 mutanti: B1, nota 3), data-migration (formato
  contro i 256 byte e i 4 CSV veri), api-contract (uscite salvate uguali; codici di uscita: nota 1), cross-cutting
  (registro contro il 34: vero, tranne "Latin-1"; parti non verificabili sopra), maintainability (nota 2), performance
  (300.000 righe in 6,5 s), security (nessun segreto), simplification, design, state-machines: niente da segnalare.
- Step 4.7 (QA esplorativa, superficie "functional"): 4 uscite vere; prova; 5.120 prove byte per byte; 3.500 casi a
  caso; 36 prove fuori formato a mano; file vuoti, lunghi, cartella, un solo argomento.
- Step 4.8 (edge-case audit, in questa istanza): `CODEX_MODE: not_installed`; voce esterna non disponibile da qui.
  Rubrica: codifica (byte non UTF-8, NUL, DEL, separatore dell'awk), campi lunghi, file vuoti, argomenti sbagliati,
  mutanti della prova. Rilievi: B1, note 1 e 3.
- Step 5: sola lettura per il compito: nessuna correzione applicata al repo (correzione di B1 provata solo in una copia).
- Step 5.8: `gstack-review-log` chiuso con `completed:false` (specialisti non indipendenti); edge-case `in-host`.

Pre-Landing Review: 1 issue (0 critical, 1 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/prova_confronta_github.py:28 — la riga "Latin-1" è scritta in UTF-8: un .py che torna a leggere in UTF-8 (codice 1 su un byte 0xE9) passa la prova con 0 diversi; registro r. 338 dice "Latin-1"
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
