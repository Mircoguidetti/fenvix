# A2, giro 12c: revisione delle correzioni del giro 11 (gstack `review`, full review, `--all-specialists`)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 52290c56 f0a78900 -- lab/rtl-fpga/fase3a/a2/
lab/rtl-fpga/fase3a/conto/` (4 file, +25 −4: `prova_misura.py`, `otto.py`, `otto.awk`, `prova_otto.sh`).
Rilievi di partenza: `gstack/11b-revisore-esterno.md` (1 MEDIO, 5 BASSI, 1 aperto) e `gstack/11c-review-correzioni.md`
(B1, B2). Di `gstack/12-correzioni-giro11.md` ho letto solo la tabella, per i motivi delle righe "non corretto".
Nel repo ho cambiato solo questo file. I temporanei sono in `/tmp/a2-rev12c/`: copia di `lab/rtl-fpga` e
`docs/rtl-fpga` al commit f0a78900 in `base/` (`git archive`), mutanti in `script/mutanti.py`, casi a mano in `casi/`,
copia delle 7 uscite già scritte di `risultati/a2-misura/` in `real/` (solo lette, per il controllo sotto).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, sulla copia in `/tmp/a2-rev12c/base/`):**
  - `bash conto/prova_otto.sh` → `PROVA OTTO: OK`, 16 s (nella copia il programma finto si costruisce in
    `/tmp/a2-rev12c/fnx-otto` al posto di `/tmp/fnx-3a-otto`, per non scontrarsi con altri lavori);
  - `TMPDIR=/tmp/a2-rev12c/tmp python3 -I a2/prova_misura.py` → `PROVA MISURA: OK`, uscita 0, 7,6 s, nessuna cartella
    rimasta; `bash a2/prova_righe.sh` → `PROVA RIGHE: OK` (chiama anche lui `otto.py --matrice`);
  - 14 mutanti di `otto.py`/`otto.awk` contro `prova_otto.sh` e 1 di `prova_misura.py` (tabella in sez. 3);
  - i due casi esatti del MEDIO dell'11b e 11 ingressi sbagliati nuovi (sez. 1 e 2);
  - il controllo nuovo delle righe doppie non ferma le uscite vere: `otto.py --matrice` e `otto.awk -v matrice=` sulle
    7 uscite già scritte (`A2-k96-a-a0/a1/a2`, `oggi-k96-a-a0/a1/a2`, `oggi-k96-b-s2`) → uscita 0 in tutti e due i modi,
    nessuna chiave doppia (`sort | uniq -d` vuoto), 0 righe con `\r`, nessun numero con zeri davanti o non ASCII;
  - `misura.py` r. 229-245 (ogni chiave una volta, `f'{a} {b}\n'`) e `righe.py` r. 42-43 (riga `ATTENZIONE` → si ferma).
- **NON verificato:**
  - `misura.py`, `corse.sh` e `mutanti_verdetto.py` sul 64 core (vietato dal compito); non ho toccato `/tmp/a2/`,
    `/tmp/a2-mut7/`, `/tmp/a2-m11/` né `risultati/a2-misura/` (solo copiato le 7 uscite `.txt` per leggerle);
  - le uscite di `misura.py` non ancora scritte (le 22 compilazioni sono in corso): il controllo sopra copre solo le 7;
  - `otto.awk` con gawk o un altro awk: c'è solo mawk 1.3.4;
  - gli aperti dei giri 9-11 che il diff non tocca (sez. 4).

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 3 (B1: prova senza righe `vcpl` doppie e senza il nome nel caso VCPL 0; B2: divergenze nuove di python e awk, senza numeri sbagliati; B3: docstring di `prova_misura.py` non aggiornato) |

## 1. I rilievi del giro 11 sono chiusi?

| Rilievo | Chiuso? | Prova |
| --- | --- | --- |
| 11b MEDIO: righe `coppie_da_` doppie nella matrice, numeri sbagliati con uscita 0 | **sì** | `otto.py` r. 122-124 e `otto.awk` r. 39 e 49. I due casi dell'11b rifatti a mano (`casi/m11b-awk.txt`: `coppie_da_0` doppia e niente `coppie_da_7`; `casi/m11b-py.txt`: le 8 righe più `coppie_da_7` tutta a zero in fondo): python 2, awk 2, messaggio `MANCA: la riga ... c'è due volte in <file>`. Anche `vcpl 9000` aggiunta in fondo: 2 nei due modi, nella matrice e nel file vcpl-da. Mutanti A, B, C (controllo tolto in awk matrice, awk vcpl_da, python) presi. Sulle 7 uscite vere nessun falso allarme |
| 11c B1: mutanti A6 (`na < 1`), A8 (senza `nc == 9`), P5 (`FileNotFoundError`) | **sì** | mutanti J, K, I presi dai casi `sette`, `corta`, `cartella` |
| 11b B4: tre mutanti non presi (O2 `na < 1`, O6 messaggio python senza nome, O8 VCPL 0 con il nome della matrice) | **2 su 3** | O2 = J preso; O6 preso (`ERRATO: il messaggio di python non nomina nonce` e `... cartella`). **O8 sfugge ancora** (mutante F, `PROVA OTTO: OK`): il caso `zero.txt` di `prova_otto.sh` (r. 132-134) guarda solo l'uscita, non il nome. La tabella del 12 lo mette fra i corretti ("VCPL 0") ma la correzione non lo copre. Vedi B1 |
| 11b BASSO: cartella come vcpl-da, awk esce con il messaggio di mawk | **non corretto, il motivo regge** | provato: `awk: read error (Is a directory)`, uscita 2; mawk si ferma dentro `getline`, il programma non arriva alla riga sua. L'uscita è giusta e nessun numero esce. Il programma potrebbe controllare prima con `system("test -f ...")`, ma il difetto è solo il testo del messaggio |
| 11b BASSO: `prova_misura.py` dice OK senza il python di KaHyPar | **sì** | `prova_misura.py` r. 159. Mutante F dell'11b (`py = '/nonce/python'`): `ERRATO: KaHyPar non c'è ...: parte 5 non provata`, `PROVA MISURA: FALLITA`, uscita 1, 0 cartelle rimaste. Resta il docstring vecchio (B3) |
| 11c B2 e 11b BASSO: con `--vcpl-da` python ferma file che awk accetta; CRLF, `6_000`, `06000` | **non corretto, il motivo regge** | il motivo: awk prende dal file vcpl-da solo i due VCPL e li controlla (`otto.awk` r. 53, `/^[1-9][0-9]*$/`); `misura.py` scrive interi con `f'{a} {b}\n'` (r. 245); `righe.py` si ferma su ogni uscita diversa da 0 (r. 46-47). Provato sulle 7 uscite vere: 0 `\r`, nessuno zero davanti, nessun carattere non ASCII. Nessun caso in cui i due modi escono con 0 e numeri diversi |
| 11b aperto: `otto.py` ignora la riga `ATTENZIONE` | **chiuso** | `righe.py` r. 42-43 si ferma con 2; `prova_righe.sh` r. 25-26 lo prova (OK). `righe.py` è l'unico che chiama `otto.py --matrice` sulle uscite vere (grep: gli altri sono `prova_righe.sh`, su uscite finte, e `aws/test_macchina.sh`, senza `--matrice`) |

## 2. Rilievi nuovi

### B1 — BASSO. La prova non guarda le righe `vcpl` doppie né il nome nel caso VCPL 0

Comando: `python3 -I /tmp/a2-rev12c/script/mutanti.py` (copia nuova per ogni mutante, poi `prova_otto.sh`).

| Mutante | Esito |
| --- | --- |
| D python: righe doppie controllate solo per `coppie_da_` | sfugge (`PROVA OTTO: OK`) |
| P python: `vcpl_senza_sposta` doppia non controllata | sfugge |
| E awk: righe doppie controllate solo per `coppie_da_` (matrice e vcpl_da) | sfugge |
| F awk (= 11b O8): vcpl_da accetta VCPL 0 (`/^[0-9]+$/`) | sfugge; si ferma lo stesso con 2 ma il messaggio nomina la matrice |
| G awk: messaggio della riga doppia nella matrice senza il nome del file | sfugge |

- Effetto: nessuno sui numeri di oggi. Il codice di f0a78900 su quei casi è giusto (provato: `vcpl` doppia → 2 nei due
  modi con il nome giusto; `vcpl 0` nel file vcpl-da → 2 nei due modi con `zero.txt` nel messaggio). Con D/E/P una
  `vcpl` doppia prenderebbe l'ultima in tutti e due i modi, quindi nemmeno lì i modi direbbero numeri diversi.
- Correzione possibile: in `prova_otto.sh` un file con `vcpl` (e uno con `vcpl_senza_sposta`) ripetuta, nella matrice e
  nel vcpl-da; mettere `zero` nel ciclo che controlla il nome; controllare il nome anche per `mdop`.

### B2 — BASSO (parente del 11c B2). Il controllo nuovo crea tre divergenze nuove fra python e awk

Comandi in `/tmp/a2-rev12c/casi/`, codice di f0a78900, ognuno come matrice e come vcpl-da (stesse uscite):

| File | python | awk | Perché |
| --- | --- | --- | --- |
| `vsolo`: le righe giuste più `vcpl_senza_sposta` senza numero | 0 | 2 (`... c'è due volte`) | python tiene solo righe con 2 campi (`otto.py` r. 121), awk conta ogni riga (r. 39) |
| `spazio`: più ` coppie_da_0 ...` con uno spazio davanti | 2 | 0 | `r.split()` toglie lo spazio, `split(r, d, /[ \t]+/)` dà `d[1] = ""` |
| `nove`: più due righe `coppie_da_9` | 2 | 0 | python `startswith('coppie_da_')`, awk `coppie_da_[0-7]` |

- Prima di questo giro i tre file davano 0 in tutti e due i modi; ora uno dei due si ferma.
- Effetto: nessun numero sbagliato. Quando un modo esce con 0, usa le righe giuste (la riga in più è ignorata).
- Il motivo scritto per l'11c B2 copre anche questi: `misura.py` scrive ogni chiave una volta, sempre con un valore,
  senza spazi davanti, solo `coppie_da_0`-`coppie_da_7` (r. 241-242, con `F = 8` a r. 37). **Regge** (provato sulle 7 uscite vere).

### B3 — BASSO. Il docstring di `prova_misura.py` dice ancora "se c'è"

- `prova_misura.py` r. 9: `5. con KaHyPar (python di /home/claude/strumenti/venv, se c'è), ...`. Da questo giro, senza
  quel python la prova esce con FALLITA (r. 159), quindi la parte 5 non è più facoltativa.
- Anche il messaggio di r. 159 scrive il percorso a mano invece della variabile `py` (r. 116): nel mutante con
  `py = '/nonce/python'` stampa `/home/claude/strumenti/venv/bin/python`. Solo testo.
- Correzione possibile: togliere "se c'è" e usare `{py}` nel messaggio.

## 3. Confermati (provati giusti)

1. Le tre prove passano sul codice del commit (vedi in cima).
2. Mutanti (`/tmp/a2-rev12c/script/mutanti.py` e a mano):

| # | Mutante | Esito |
| --- | --- | --- |
| A | awk: tolto il controllo delle doppie nella matrice | preso (`mdop`) |
| B | awk: tolto il controllo delle doppie in vcpl_da | preso (`dop7`) |
| C | python: tolto il controllo delle doppie | preso (`mdop2`, `doppia`) |
| D, E, P | doppie di `vcpl`/`vcpl_senza_sposta` non controllate | sfuggono (B1) |
| F | awk: vcpl_da accetta VCPL 0 (11b O8) | sfugge (B1) |
| G | awk: messaggio della doppia nella matrice senza nome | sfugge (B1) |
| I | python: solo `FileNotFoundError` (11c P5) | preso (`cartella`) |
| J | awk: `na < 1` (11c A6, 11b O2) | preso (`sette`, `corta`) |
| K | awk: vcpl_da senza `nc == 9` (11c A8) | preso (`corta`) |
| L | python: messaggio della doppia senza nome | preso (`doppia`, `dop7`) |
| N | awk: `++vm` (si ferma sempre) | preso |
| O6 | python: `non si legge il file` senza nome (11b) | preso (`nonce`, `cartella`) |
| 11b F | `prova_misura.py` con `py = '/nonce/python'` | preso: FALLITA, uscita 1 |

3. `corta.txt` ha davvero `coppie_da_7` con 7 numeri: la prova lo controlla da sé (`prova_otto.sh` r. 144), così il sed
   non può diventare un caso vuoto senza che si veda.
4. Stesso file come matrice e come vcpl-da: uscita 0 nei due modi, `diff` delle righe vuoto, 18 righe `VCPL di mat.txt`
   in ciascuno (gli array `vm` e `va` di awk sono separati).
5. Sicurezza: nessun `shell=True`, `eval` o segreto nel diff (letto tutto; `grep` per chiavi e token vuoto).

## 4. Aperti (non toccati dal diff)

- Le uscite di `misura.py` ancora da scrivere: il controllo delle righe doppie le fermerebbe solo se una chiave si
  ripete, e `misura.py` r. 229-245 non lo fa. Lo decide `righe.py` sulle 22 uscite finite (deve dare 22 righe, uscita 0).
- Gli aperti del 10b e del 10c/09b (registri nuovi rinominati in A2 (a), `anticipa/<n>_`, seme di (b), `uguali.py`,
  `a2-mutanti-verdetto.txt`): fuori dal diff, restano come scritti in `11c-review-correzioni.md` sez. 4.

## Come ha girato la skill gstack

- Strumento Skill `gstack`: il router porta a `/review`. Ho letto `review/SKILL.md`, `sections/preamble.md`,
  `sections/full-workflow.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/plan-completion.md`,
  `checklist.md` (inizio) e le liste degli specialisti testing, api-contract, security, cross-cutting.
- `gstack-skill-start` proponeva l'aggiornamento (1.111.7.0 → 1.113.1.0) e la domanda sulla telemetria. Non ho
  aggiornato e la telemetria resta `off`: sono cambi alla macchina e alle impostazioni (CLAUDE.md, Autorizzazione).
  Deciso da Claude, da rivedere.
- `gstack-review-precision select --all-specialists`: `REVIEW_MODE: multi-agent`, `Dispatching 10 specialists:
  security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting`. Il selettore conta 1646 righe perché confronta 52290c56 con l'albero di oggi (con
  altri lavori e i file non tracciati di `risultati/a2-misura/`); il diff da rivedere è di 29 righe.
- **In questa istanza non c'è lo strumento Agent**: nessuno specialista è partito come agente, e nemmeno la verifica
  dei casi limite (4.8) come agente. Ho applicato io le liste, in linea: testing → B1 e mutanti; api-contract (codici
  d'uscita, messaggi, contratto fra python e awk) → sez. 1, B2, B3; security → confermato 5; casi limite (rubrica
  "defensive-security and chaos engineer") → cartella, stesso file due volte, spazio davanti, riga senza valore,
  chiave fuori da 0-7, uscite vere; data-migration, performance, design, state-machines, maintainability,
  simplification, cross-cutting → niente da dire su questo diff.
- Voce esterna: `codex` non installato (`CODEX_MODE: not_installed`). Per CLAUDE.md il revisore esterno lo lancia chi
  mi ha dato il compito.
- Gate scan: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 unmatched=50`: lo strumento non riconosce i
  `prova_*` come prove. Gate edits: none (nessun file riconosciuto; le modifiche a `prova_otto.sh` e `prova_misura.py`
  le ho lette io: aggiungono casi e trasformano un salto in errore, non allentano niente; l'unico controllo tolto è il
  nome nel messaggio di awk per `cartella`, con il motivo scritto alla r. 148).
- Precision gate: non lanciato, non ci sono CRITICAL. Fix-First: nessuna correzione, come chiesto. Ai punti di
  approvazione ho scelto la raccomandazione: deciso da Claude, da rivedere.

`Pre-Landing Review: 3 issues (0 critical, 3 informational)`. Gate edits: none (nessun file riconosciuto). Per le
regole della skill è INCOMPLETE: mancano gli specialisti come agenti e la voce esterna. Con la scala del progetto:
0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO, cioè **PULITO**.
