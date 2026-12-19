# Review gstack, seconda passata, giro 10: correzioni del giro 9 (`git diff e62fd4b 8a8095c`)

Data: 19/12/2026. Ramo `claude/agenti`, HEAD `8a8095c` (`32-review-seconda-passata-giro9.md` è un rapporto: letto per
sapere cosa andava corretto, non giudicato). Skill: gstack `review`, modalità "full review" con `--all-specialists`
(`/root/.claude/skills/gstack/review/SKILL.md` e sezioni). Revisore: istanza di Claude lanciata con i file e la domanda.
**Skill INCOMPLETE:** in questa istanza non c'è lo strumento Agent, quindi i 10 specialisti e l'edge-case audit li ho
applicati io uno per uno, non come istanze separate. Nessun commit, push o PR; nessun file del repo toccato tranne
questo. API di ricerca codice di GitHub e `calcoli/github_codice.py` non usati (il secondo solo letto; il suo
`csv.writer` è stato provato a parte con la stessa configurazione, senza rete).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi; copia di `8a8095c` fatta con `git archive` in `/tmp/rev33.8ZXb/`, uscite in
  `/tmp/rev33out.D54P/`, casi a mano in `/tmp/rev33casi.nvwe/`, generatore in `/tmp/rev33s.Wshv/`, mutanti in
  `/tmp/rev33m.*`):**
  - i file della copia (`confronta_github.awk`, `.py`, 4 CSV) sono uguali (`cmp`) a quelli della cartella di lavoro;
  - da `lab/rtl-fpga/mercato`, `python3 -I ricontrollo/confronta_github.py` e `awk -F';' -f
    ricontrollo/confronta_github.awk` (mawk e nawk) su `dati/github-codice.csv` contro
    `ricontrollo/github-codice-19-12.csv` e su `dati/github-codice-2.csv` contro `ricontrollo/github-codice-2-19-12.csv`:
    uscita 0, le 6 uscite (py ×2, mawk ×2, nawk ×2) sono **uguali byte per byte** (`cmp`) a
    `uscita_confronta_github.txt`, `uscita_confronta_github_2.txt`, `uscita_confronta_github_awk.txt`,
    `uscita_confronta_github_2_awk.txt`. Numeri: totale cambiato 5 e 2, repo cambiati 0 e 0, file cambiati 2 e 0, chiavi
    420/420/420 e 174/174/174, il resto 0;
  - `python3 -I ricontrollo/prova_confronta_github.py "$(mktemp -d)"`: "casi 400, diversi 0", uguale (`cmp`) a
    `uscita_prova_confronta_github.txt`;
  - 4 CSV veri (`dati/github-codice*.csv`, `ricontrollo/github-codice*-19-12.csv`): intestazione
    `azienda;org;parola;risultati;file`, nessun BOM, sempre 5 campi, 0 righe vuote o di soli spazi, 0 `"`, 0 `\r`, 0 tab;
    266/135/267/135 nomi di file, tutti `org/repo:percorso`, 0 spazi, 0 "(fork)", 0 `|` dentro un nome; totali sempre
    `-1`, `0` o cifre senza zeri davanti, massimo 6.672. **"Nei 4 CSV veri tutti rispettati" (awk r. 9-10, .py r. 10,
    RICONTROLLO r. 139) è vero**, anche per i limiti che mancano (B2);
  - un generatore mio dentro i limiti scritti (5 campi o più, colonna in più nell'intestazione, aziende con spazi e
    Unicode, org `o` e `o `, totali `0 -1 vuoto 5 05 +5 " 5" "5 " -0 +0 -2 00` e 2^53−1, 2^53−2, nomi con `:` nel
    percorso, `|` senza spazi, Unicode, `1/2:3`, maiuscole): **0 diversi su 600 (mawk) e 600 (nawk)** sulle 17 voci;
    prende il mutante "senza ordinamento" (1 su 200); il mutante `x != y` dà 0 diversi, come già spiegato nel registro;
  - testo nuovo di `revisore-esterno.md`: "il 31 ne conta 10.300" è vero (31 r. 62: "altri 10.300"; 6 × 1.500 + 800 +
    500); "PULITO 0/0/0/1" del 32, "9.000 casi", "INCOMPLETE": veri (32 r. 30, 54 e 57); ".py e RICONTROLLO lo
    richiamano senza dire «file come li scrive github_codice.py»": vero (`grep "come li scrive"`: 0 righe);
  - RICONTROLLO §3-ter r. 138-139: "I limiti (per esempio niente virgolette e niente repo fork) sono scritti in testa
    all'awk": vero;
  - diff senza chiavi o token (`grep` sulle righe aggiunte: solo la riga del 32 che dice "senza chiavi o token").
- **NON verificato:** il rapporto del revisore esterno del giro 9 non è nel repo: "PULITO (0/0/0/1)", "1.500 + 1.500"
  casi e la parte dell'elenco "righe vuote, nomi che non sono org/repo:percorso" (il 32 non le nomina: il 32 nomina
  solo virgolette e " (fork)") vengono da lì e non si possono controllare.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO.** La correzione del giro 9 fa quello che il 32 chiedeva: il "cioè file
scritti da `github_codice.py`" è tolto da awk, .py e RICONTROLLO; le 6 uscite e la prova rifatte sono uguali a quelle
salvate; le affermazioni sui 4 CSV veri e il "10.300" sono veri. Dentro i limiti scritti un generatore indipendente dà
0 diversi su 1.200 casi. Però l'elenco **non copre ancora tutti i casi** in cui i due programmi danno numeri diversi
(B2), e la frase fra parentesi sulle virgolette di `github_codice.py` è falsa (B1). Nessuno dei due tocca i dati veri:
nessun numero dei documenti cambia.

## Rilievi (con prova)

### B1 — BASSO — `confronta_github.awk` r. 7-8: "`github_codice.py` metterebbe virgolette solo con un `;` in un percorso" non è vero

Cosa dice: r. 7-8 "nessuna virgoletta e nessun \r (calcoli/github_codice.py metterebbe virgolette solo con un ";" in un
percorso)". La frase viene dalla correzione proposta dal 32.

Prova: `github_codice.py` r. 26 scrive con `csv.writer(sys.stdout, delimiter=';', lineterminator='\n')`. Con la stessa
configurazione (Python 3.13): `a;b` → `"a;b"`, ma anche `a"b` → `"a""b"`, `a\nb` → `"a\nb"`, `a\rb` → tra virgolette.
E il campo azienda viene da `dati/github-org.csv` (r. 37): un'azienda con `;` esce `"A;B"`. Due coppie scritte così,
totale 5 in tutti e due:

```
g: A;o;verilator;5;"o/p:a""b.v"   →  A;o;verilator;5;o/p:x.v
   py: repo cambiati 0, stessi repo ma file cambiati 1;  mawk e nawk: repo cambiati 1, file cambiati 0
h: "A;B";o;verilator;5;o/p:x.v    →  "A;B";o;verilator;5;o/q:x.v
   py: repo cambiati 1;                                    mawk e nawk: repo cambiati 0
```

Il limite "nessuna virgoletta" resta giusto e copre questi casi; è sbagliata solo la spiegazione "solo con un `;` in un
percorso". Nei 4 CSV veri 0 virgolette (e 0 in `dati/github-org*.csv`): nessun numero cambia.

Correzione: "(`calcoli/github_codice.py` le metterebbe con un `;`, una `"` o un a capo in un campo, per esempio in un
percorso o nel nome dell'azienda)".

### B2 — BASSO — `confronta_github.awk` r. 6-10: l'elenco dei limiti non copre righe con meno di 5 campi, BOM e totali come `1_000`

Cosa dice: r. 6 "Limiti (fuori da questi i due modi possono dare numeri diversi)", cioè dentro i limiti danno gli stessi
numeri. L'elenco dice "colonne ... in quest'ordine" e "nessuna riga vuota", ma non "ogni riga con 5 campi".

Prova (mawk = nawk in tutti i casi; file in `/tmp/rev33casi.nvwe/`):

```
A: vecchio  A;o;v;5;o/p:x  +  B;o;v      nuovo  A;o;v;5;o/p:x
   py: fallite nella vecchia 0           awk: fallite nella vecchia 1      (numero diverso, nessun errore)
D: come A ma con una riga di un solo spazio al posto di "B;o;v":   py 0, awk 1
B: A;o;v;5  →  A;o;v;6  (4 campi)        py: AttributeError ('NoneType' ... 'split'); awk: totale cambiato 1
C: vecchio con BOM (EF BB BF) in testa   py: KeyError 'azienda';           awk: repo cambiati 1
E: 1_000 → 1000                          py: totale cambiato 0 (int('1_000') = 1000); awk: totale cambiato 1
```

Il caso A è dentro l'elenco così com'è scritto (colonne nell'ordine giusto nell'intestazione, nessuna riga vuota,
niente virgolette, niente `\r`, nomi giusti, totali interi) e dà un numero diverso senza errori. "1_000" è un intero per
Python ma non per awk. Nei 4 CSV veri nessuno di questi casi c'è (sempre 5 campi, nessun BOM, totali solo cifre):
nessun numero cambia.

Correzione: aggiungere all'elenco "ogni riga con almeno 5 campi (nessuna riga corta o di soli spazi); nessun BOM in
testa; totali scritti solo con cifre, con al più un segno davanti". La riga "Nei 4 CSV veri tutti rispettati" resta vera.

### Note senza voto (nessuna cambia un numero)
1. Fuori dal contenuto dei file: un nome di file con `=` (per esempio `x=1.csv`) awk lo prende come assegnazione e non
   lo legge; `-` per awk è lo standard input. Il .py li apre come file. Riguarda come si lancia il programma, non i dati.
2. Registro giro 9 (`revisore-esterno.md` r. 311-312): "Unico basso, uguale nei due: l'elenco dei limiti ... non bastava
   (righe vuote, nomi che non sono org/repo:percorso, ...)". Il 32 dice "I limiti elencati (senza virgolette, nomi senza
   spazi) sono giusti" e nomina solo virgolette e " (fork)"; righe vuote e nomi non `org/repo:` vengono quindi dal
   revisore esterno, il cui rapporto non è nel repo. Non provato come errore.

## Registro della skill gstack (cosa è successo, passo per passo)

- Preambolo: `gstack-skill-start --skill review`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`,
  `TELEMETRY: off`, `SESSION_ID 415-1797698561-46e7bc30`. Aggiornamento di gstack e telemetria **saltati** per
  istruzione del chiamante.
- Step 0-1: base fissata dal compito, `DIFF_BASE = e62fd4b`, fine `8a8095c`. `CONTRIBUTOR_MODE: off`
  (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR). `gstack-review-precision select --all-specialists`:
  `REVIEW_MODE: multi-agent`, `totalDiffLines 157`, `edgeCaseAuditMode: subagent`. `gstack-gate-diff e62fd4b`:
  `listed=0 eligible=0 inspected=0 unread=0`.
- Step 1.5: nessun piano legato al ramo ("Plan completion audit: not run"); intenzione dal messaggio di `8a8095c`
  ("elenco dei limiti del confronto GitHub completo") e da B1 del 32. Scope Check: **CLEAN** (solo i 4 file del
  compito più il rapporto 32). B1 del 32 chiuso nei tre punti; ma "completo" non è vero (B2) e la frase suggerita dal
  32 è falsa (B1).
- Step 2: checklist letta; `PR type: mixed` (docs + Python + awk). Pass 1: SQL, race, LLM, enum, approval: non
  applicabili; Shell Injection: niente di nuovo (la prova usa `subprocess.run` con lista). Pass 2: Completeness Gaps
  (B2), Type Coercion at Boundaries (`1_000`, strnum di awk), Column/Field Name Safety (B1, B2).
- Step 2.5: nessun bot di revisione (nessuna PR). Nessuna ricerca web (non serviva).
- Step 4.5 (Review Army): "Dispatching 10 specialists: security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting." **Non lanciati come istanze separate**
  (manca lo strumento Agent). Applicati da me: testing (prova rifatta, generatore indipendente da 1.200 casi, 3
  mutanti), data-migration (formato di `csv.writer` contro i limiti: B1; righe corte, BOM: B2; 4 CSV veri controllati),
  cross-cutting (registro contro 31 e 32: "10.300", "9.000", "0/0/0/1" veri; nota 2), api-contract (uscite salvate
  uguali), security (nessun segreto), maintainability, simplification, design, performance, state-machines: niente da
  segnalare.
- Step 4.7 (QA esplorativa, superficie "functional"): 6 uscite vere con python, mawk e nawk; prova del repo; generatore
  indipendente; 7 casi a mano (A-E, g, h).
- Step 4.8 (edge-case audit, in questa istanza): `codex` non installato; voce esterna non disponibile da qui. Rubrica:
  righe corte, righe di soli spazi, BOM, totali `1_000`, campi fra virgolette di `csv.writer` (`"`, a capo, `;`
  nell'azienda), nomi di file con `=`. Rilievi: B1, B2, nota 1.
- Step 5: sola lettura per il compito: nessuna correzione applicata.
- Step 5.8: `completed:false` (specialisti non indipendenti); edge-case `in-host`.

Pre-Landing Review: 2 issues (0 critical, 2 informational) — INCOMPLETE (specialisti e edge-case audit non indipendenti)
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk:7 — "virgolette solo con un ; in un percorso": csv.writer le mette anche con " o a capo nel percorso e con ; nell'azienda
[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/mercato/ricontrollo/confronta_github.awk:6 — elenco dei limiti senza "5 campi per riga", BOM, totali solo cifre: riga "B;o;v" dà fallite 0 (py) contro 1 (awk)
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
