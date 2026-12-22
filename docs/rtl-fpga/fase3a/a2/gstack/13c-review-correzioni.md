# A2, giro 13c: revisione delle correzioni del giro 12 (gstack `review`, full review, `--all-specialists`)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 7dec7119 5ba95d26 -- lab/rtl-fpga/fase3a/a2/
lab/rtl-fpga/fase3a/conto/` (4 file, +14 −7: `prova_misura.py`, `otto.py`, `otto.awk`, `prova_otto.sh`).
Rilievi di partenza: `gstack/12b-revisore-esterno.md` (1 MEDIO, 4 BASSI, 1 aperto) e `gstack/12c-review-correzioni.md`
(3 BASSI). Di `gstack/13-correzioni-giro12.md` ho letto solo la tabella, per i motivi delle righe "non corretto".
Nel repo ho cambiato solo questo file. I temporanei sono in `/tmp/a2-rev13c/`: copia di `lab/rtl-fpga` e `docs/rtl-fpga`
al commit 5ba95d26 in `base/` (`git archive`), la stessa al commit 7dec7119 in `vecchio/`, mutanti in
`script/mutanti.py`, casi a mano in `casi/`, copia delle 8 uscite già scritte di `risultati/a2-misura/*.txt` in `real/`
(solo copiate e lette).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, sulla copia in `/tmp/a2-rev13c/base/`):**
  - `bash conto/prova_otto.sh` → `PROVA OTTO: OK`, uscita 0, 16 s (nella copia il programma finto si costruisce in
    `/tmp/a2-rev13c/fnx-otto` al posto di `/tmp/fnx-3a-otto`, r. 40, per non scontrarsi con altri lavori);
  - `TMPDIR=/tmp/a2-rev13c/tmp python3 -I a2/prova_misura.py` → `PROVA MISURA: OK`, uscita 0, 5,6 s, 0 cartelle rimaste;
    `bash a2/prova_righe.sh` → `PROVA RIGHE: OK` (chiama `otto.py --matrice`);
  - 19 mutanti di `otto.py`/`otto.awk` contro `prova_otto.sh` (copia nuova per ogni mutante; ogni sostituzione
    controllata: si applica una volta sola) e 1 di `prova_misura.py` (sez. 1 e 3);
  - le 8 uscite vere già scritte (`A2-k96-a-a0/a1/a2`, `A2-k96-b-s1`, `oggi-k96-a-a0/a1/a2`, `oggi-k96-b-s2`), con la
    corsa del 21/12: codice nuovo e codice di 7dec7119 danno uscite **identiche byte per byte** (`cmp`), uscita 0, in 4
    modi (python e awk, con `--matrice` e con `--matrice` + `--vcpl-da oggi-k96-a-a0.txt`); python = awk riga per riga.
    Nelle 8: 0 righe con spazio o tab in testa, 0 `\r`, 0 caratteri non ASCII, 0 chiavi doppie, 0 righe senza valore,
    solo `coppie_da_0`-`coppie_da_7` (8 per file), nessuna riga `ATTENZIONE`;
  - 16 ingressi limite a mano (sez. 2, note): nessun caso con uscita 0 nei due modi e numeri diversi;
  - `misura.py` r. 37 (`F = 8`) e r. 229-245 (ogni chiave una volta, `f'{a} {b}\n'`); tutte le liste `--solo` del repo
    (nessuna misura ripetuta; `aws/sulla_macchina.sh` r. 97-98 fa due chiamate separate); `righe.py` r. 13 e 47 (usa
    solo `otto.py`, si ferma su un'uscita diversa da 0).
- **NON verificato:**
  - `misura.py`, `corse.sh` e `mutanti_verdetto.py` sul 64 core (vietato dal compito); non ho toccato `/tmp/a2/`,
    `/tmp/a2-mut7/`, `/tmp/a2-m11/` né `risultati/a2-misura/` (solo copiato le 8 uscite `.txt` per leggerle);
  - le uscite di `misura.py` non ancora scritte (14 delle 22): il controllo sopra copre solo le 8;
  - `otto.awk` con gawk o un altro awk: c'è solo mawk 1.3.4;
  - gli aperti dei giri 9-11 che il diff non tocca.

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 0 |

Note senza voto (sez. 2): un mutante sopravvive (awk toglie in testa solo gli spazi, non i tab) ma sul caso il codice
vero dà numeri giusti e `misura.py` non scrive tab; `\v` in testa e cifre non ASCII nei VCPL danno solo differenze di
arresto; la tabella del 13 dice "7 uscite vere", oggi sono 8 (ricontrollate tutte).

## 1. I rilievi del giro 12 sono chiusi?

| Rilievo | Chiuso? | Prova |
| --- | --- | --- |
| 12b M1 (MEDIO): la prova non ha righe `vcpl`/`vcpl_senza_sposta` doppie (mutanti O2, O7 sopravvivevano) | **sì** | casi `vdop`, `vsdop` (file vcpl-da, `prova_otto.sh` r. 145, 147) e `mvdop`, `msdop` (matrice, r. 158, 161). Mutanti: D (python solo `coppie_da_`, = O2), P (python senza `vcpl_senza_sposta`), P2 (python senza `vcpl`), E (awk solo `coppie_da_` nei due file, = O7), E1, E2 (uno dei due file), E3, E4, E5, E6 (awk senza una delle due chiavi in uno dei due file): **tutti presi** |
| 12c B1: come M1, più il nome del file non controllato per VCPL 0 (11b O8) e per la matrice doppia | **sì** | `zero` è nel ciclo che controlla il nome (r. 147, 151, 153); il ciclo della matrice controlla il nome per python e awk (r. 163, 165). Mutante F (awk vcpl_da accetta VCPL 0): preso (`ERRATO: il messaggio di awk non nomina zero`); G (messaggio della doppia nella matrice senza nome): preso (`... non nomina mdop`, `mdop2`, `mvdop`); G2 (stesso per vcpl_da): preso |
| 12b B3: nome del file nel messaggio di awk per la matrice doppia non provato (O8 dell'12b) | **sì** | è il mutante G qui sopra: preso |
| 12b B1, 12c B2 (prima riga): awk non vede ` coppie_da_2` o ` vcpl 100` doppie con lo spazio in testa | **sì** | `otto.awk` r. 38 e 48: `sub(/^[ \t]+/, "", r)` prima di `split`. Casi `spazio` (vcpl-da, r. 146) e `mspazio` (matrice, r. 159). Mutanti S1 (senza `sub` nella matrice) e S2 (senza `sub` in vcpl_da): presi. Sulle 8 uscite vere le uscite non cambiano (`cmp` con 7dec7119) |
| 12b B4: cifra Unicode `²` in `coppie_da_`: python esce con 1 e una traccia | **sì** | `otto.py` r. 131 `w.isascii() and w.isdigit()`. Caso `municode` (r. 160, con il controllo che il `²` ci sia davvero): python 2 con `MANCA: coppie_da_1 con un numero non valido (²) in .../municode.txt`, awk 2. Mutante U (`isdigit()` da solo): preso |
| 12c B3: docstring di `prova_misura.py` dice "se c'è"; percorso a mano nel messaggio | **sì** | r. 9 ora "se manca la prova FALLISCE"; r. 159 usa `{py}`. Mutante `py = '/nonce/python'`: `ERRATO: KaHyPar non c'è (/nonce/python): parte 5 non provata`, `PROVA MISURA: FALLITA`, uscita 1, 0 cartelle rimaste |
| 12c B2, il resto: `vcpl_senza_sposta` senza numero (python 0, awk 2); due righe `coppie_da_9` (python 2, awk 0) | **non corretto, il motivo regge** | rifatto sul codice di oggi (`casi/vsolo.txt`, `casi/nove.txt`, su `oggi-k96-a-a0.txt`): `vsolo` py=0 awk=2, `nove` py=2 awk=0, nei due modi; quando uno esce con 0 usa le righe giuste (la riga in più è ignorata). Il motivo: `misura.py` r. 229-245 scrive ogni chiave una volta, sempre con un valore, e `coppie_da_` solo per `o in range(F)` con `F = 8` (r. 37, 241-242). Provato sulle 8 uscite vere: 0 righe senza valore, solo `coppie_da_0`-`7` |
| 12b B2: `--solo M1,M1` (misura ripetuta nella stessa chiamata): python prende la prima, awk l'ultima | **non corretto, il motivo regge** | il diff non tocca `p50` né `conta()`: c'era già. Cercate tutte le liste `--solo` in `lab/rtl-fpga` (script nel comando: `grep -rnoE -- "--solo [A-Z0-9,]+"` e conteggio dei doppioni): **nessuna misura ripetuta**. `aws/sulla_macchina.sh` r. 97-98 fa `--solo M8,M6` e `--solo M5,M1,M2,M3,M4` in due chiamate separate (fra chiamate buone vale l'ultima nei due modi, caso 2c della prova). `righe.py` chiama solo `otto.py` (r. 13), non usa `--solo` |
| 12b aperto: gawk | **resta aperto, il motivo regge** | qui c'è solo mawk 1.3.4; installare gawk è un pacchetto di sistema (CLAUDE.md, Autorizzazione punto 4). I numeri delle 22 compilazioni passano da `otto.py` (`righe.py` r. 13), awk è il secondo modo |

## 2. Rilievi nuovi

Nessuno. Ho cercato errori nelle correzioni così:

- **`sub(/^[ \t]+/, "", r)` (otto.awk r. 38, 48):** cambia solo le righe con spazi o tab in testa. Sulle 8 uscite vere,
  che non ne hanno, uscite identiche al commit di prima. Una riga dati rientrata ora conta in awk come in python:
  `casi/tab.txt` (`coppie_da_2` con un tab davanti) e `casi/rientro.txt` (due spazi davanti): py=0 awk=0, numeri uguali
  fra i due modi e uguali a quelli del file senza rientro. `casi/tabdop.txt` (`vcpl` doppia con tab davanti): 2 nei due
  modi con il nome giusto.
- **`isascii() and isdigit()` (otto.py r. 131):** sulle cifre ASCII non cambia niente (le 8 uscite vere, identiche).
  `casi/fullw.txt` (`０` a tutta larghezza in `coppie_da_3`): python 2 con `MANCA`, awk 2 nella matrice.
- **`prova_otto.sh`:** i casi nuovi sono costruiti dalle righe giuste di `mat.txt`/`altro.txt` e tutti escono con 2 per
  il motivo giusto (lo dicono i mutanti: ognuno fa cadere proprio il caso suo). Il controllo del nome nel ciclo della
  matrice (`grep -q "^MANCA.*$f"`) non può passare per caso: la cartella di `mktemp -d` ha un nome a caso e i nomi dei
  casi non si contengono fra loro.

**Note (non rilievi, per la regola del compito):**

- *N1. Un mutante sopravvive: awk che toglie in testa solo gli spazi e non i tab* (`sub(/^ +/, ...)` nei due file,
  mutante S3, `PROVA OTTO: OK`). Sul caso il codice vero è giusto (`casi/tab.txt`, `casi/tabdop.txt` sopra) e
  `misura.py` non scrive tab (r. 245, uno spazio). Si chiuderebbe con un caso uguale a `mspazio` ma con `\t`.
- *N2. Altre differenze di arresto, senza numeri sbagliati.* `casi/vtdop.txt` (`vcpl` doppia con `\v` davanti): python 2
  (`split()` toglie anche `\v`), awk 0 con il VCPL della riga giusta. `casi/vcplar.txt` (`vcpl` scritto con cifre
  arabo-indiane `٥٦٦٢`): python 0 (`int()` le accetta, stesso valore 5662), awk 2. `casi/fullw.txt` nel file vcpl-da:
  python 2, awk 0 (awk lì non guarda le cifre delle coppie, già scritto nell'12b). Coperte dallo stesso motivo dell'11c B2
  e 12c B2: `misura.py` scrive solo interi ASCII con uno spazio.
- *N3. Testo.* La tabella del 13 (riga "12c B2, il resto") dice "verificato dal revisore sulle 7 uscite vere": oggi le
  uscite scritte sono 8 (è arrivata `A2-k96-b-s1.txt`); le ho ricontrollate tutte e 8, il motivo regge anche sull'ottava.
  Il docstring di `prova_misura.py` r. 9 è lungo 131 caratteri (solo forma).

## 3. Confermati (provati giusti)

1. Le tre prove passano sul codice del commit (vedi in cima).
2. Mutanti (`python3 -I /tmp/a2-rev13c/script/mutanti.py`, copia nuova per ognuno):

| # | Mutante | Esito |
| --- | --- | --- |
| D | python: doppie solo per `coppie_da_` (12b O2, 12c D) | preso (`vdop`, `vsdop`) |
| P | python: `vcpl_senza_sposta` doppia non controllata (12c P) | preso (`vsdop`, `msdop`) |
| P2 | python: `vcpl` doppia non controllata | preso (`vdop`, `mvdop`) |
| E | awk: doppie solo per `coppie_da_` nei due file (12b O7, 12c E) | preso (`vdop`, `vsdop`, `mvdop`) |
| E1 / E2 | awk: come E, solo nella matrice / solo in vcpl_da | presi (`mvdop` / `vdop`, `vsdop`) |
| E3 / E6 | awk matrice: senza `vcpl_senza_sposta` / senza `vcpl` | presi (`msdop` / `mvdop`, `mspazio`) |
| E4 / E5 | awk vcpl_da: senza `vcpl` / senza `vcpl_senza_sposta` | presi (`vdop` / `vsdop`) |
| F | awk: vcpl_da accetta VCPL 0 (11b O8, 12c F) | preso (`non nomina zero`) |
| G | awk: messaggio della doppia nella matrice senza nome (12b O8, 12c G) | preso (`mdop`, `mdop2`, `mvdop`) |
| G2 | awk: messaggio della doppia in vcpl_da senza nome | preso (`doppia`, `dop7`, `vdop`) |
| S1 / S2 | awk: senza `sub` degli spazi in testa, matrice / vcpl_da | presi (`mspazio` / `spazio`) |
| S3 | awk: `sub` solo degli spazi, non dei tab | sfugge (nota N1) |
| U | python: `isdigit()` da solo | preso (`municode`) |
| X | awk: doppia nella matrice esce con 0 | preso |
| Y | python: doppia esce con 1 | preso |
| prova_misura | `py = '/nonce/python'` | preso: FALLITA, uscita 1, messaggio con `/nonce/python` |

3. Nessuna regressione sui numeri: le 8 uscite vere danno, con il codice nuovo e con quello di 7dec7119, le stesse
   uscite byte per byte nei 4 modi; python = awk.
4. Sicurezza: nessun `shell=True`, `eval` o segreto nel diff (letto tutto; `grep -iE 'key|token|secret|passw|AKIA|ghp_|sk-'`
   sul diff: nessuna corrispondenza). Le righe nuove di `prova_otto.sh` scrivono solo nella cartella `mktemp -d`.

## 4. Aperti

- gawk: lo deciderebbe `prova_otto.sh` girata con gawk (pacchetto di sistema, vuole il sì di Mirco).
- Le 14 uscite di `misura.py` ancora da scrivere: lo decide `righe.py` sulle 22 uscite finite (22 righe, uscita 0);
  il controllo delle doppie le fermerebbe solo se una chiave si ripetesse, e `misura.py` r. 229-245 non lo fa.
- N1 (tab in testa): lo chiuderebbe un caso con `\t` accanto a `mspazio`; oggi non cambia nessun numero.

## Come ha girato la skill gstack

- Strumento Skill `gstack`: il router porta a `/review`. Ho letto `review/SKILL.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, l'inizio di `sections/edge-case-audit.md`.
- `gstack-skill-start --skill review`: proponeva l'aggiornamento (1.111.7.0 → 1.113.1.0). Non ho aggiornato e non ho
  toccato la telemetria: sono cambi alla macchina e alle impostazioni (CLAUDE.md, Autorizzazione). Deciso da Claude,
  da rivedere.
- `gstack-review-precision select --diff-base 7dec7119 --all-specialists`: `REVIEW_MODE: multi-agent`, `Dispatching 10
  specialists: security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting`. Il selettore conta 775 righe perché confronta 7dec7119 con l'albero di oggi (con i
  file `docs/` del giro e i file non tracciati di `risultati/a2-misura/`); il diff da rivedere è di 21 righe.
- **In questa istanza non c'è lo strumento Agent**: nessuno specialista è partito come agente, e nemmeno la verifica
  dei casi limite (4.8). Ho applicato io le liste, in linea: testing → 19 mutanti, nota N1; api-contract (codici
  d'uscita, messaggi, contratto fra python e awk) → sez. 1 e 2, N2; security → confermato 4; casi limite (rubrica
  "defensive-security and chaos engineer") → tab, `\v`, cifre a tutta larghezza e arabo-indiane, righe rientrate,
  chiavi senza valore, chiavi fuori da 0-7, le 8 uscite vere; data-migration, performance, design, state-machines,
  maintainability, simplification, cross-cutting → niente da dire su questo diff.
- Voce esterna: `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`; `gstack-outside-voice` lavora solo con
  `codex-cli`, quindi non è partita. Per CLAUDE.md il revisore esterno (altra istanza di Claude) lo lancia chi mi ha
  dato il compito.
- Gate scan: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=24`: lo strumento non
  riconosce i `prova_*` come prove (learning già noto `gate-diff-misses-italian-test-names`). Gate edits: none (nessun
  file riconosciuto; le modifiche a `prova_otto.sh` le ho lette io: aggiungono 8 casi e 2 controlli di nome, non
  tolgono né allentano niente; `prova_misura.py` cambia solo testo).
- Precision gate: non lanciato, non ci sono CRITICAL. Fix-First: nessuna correzione, come chiesto. Ai punti di
  approvazione ho scelto la raccomandazione: deciso da Claude, da rivedere.

`Pre-Landing Review: No issues found.` Gate edits: none (nessun file riconosciuto). Per le regole della skill è
INCOMPLETE: mancano gli specialisti come agenti e la voce esterna. Con la scala del progetto: 0 CRITICO, 0 ALTO,
0 MEDIO, 0 BASSO, cioè **PULITO**.
