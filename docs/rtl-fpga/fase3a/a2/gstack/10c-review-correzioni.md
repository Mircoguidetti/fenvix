# A2, giro 10c: revisione delle correzioni del giro 9 (gstack `review`, full review, `--all-specialists`)

Revisore indipendente (un'altra istanza di Claude). Diff: `git diff 7b3212b5 7d90dfd9 -- lab/rtl-fpga/fase3a/a2/
lab/rtl-fpga/fase3a/conto/ docs/rtl-fpga/fase3a/a2/PIANO-A2.md` (6 file, +52 −13). Rilievi di partenza:
`gstack/09b-revisore-esterno.md` e `gstack/09c-review-correzioni.md`. Non ho letto `gstack/10*.md`. Nel repo ho
cambiato solo questo file. I temporanei sono in `/tmp/a2-rev10c/`: copia del codice in `base/`, `mutanti.py`, prove a
mano in `b2/`, `b3/`, `b5/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti):**
  - `python3 -I a2/prova_misura.py`, 3 volte di fila → `PROVA MISURA: OK`, uscita 0, 5,1-5,4 s ogni volta. Ogni
    `misura.py` è un processo nuovo con un seme di hash diverso, e il riuso di (b) fra k 96 e k 80 è passato tutte e
    3 le volte;
  - `bash conto/prova_otto.sh` → `PROVA OTTO: OK`; `python3 -I a2/prova_impacchetta.py` → `PROVA IMPACCHETTA: OK`;
    `bash a2/prova_righe.sh` → `PROVA RIGHE: OK`;
  - 14 mutanti delle parti corrette, contro `prova_misura.py` e `prova_otto.sh`, su una copia
    (`/tmp/a2-rev10c/mutanti.py`): 11 presi, 3 sfuggono (tabella in sez. 3);
  - lo scenario esatto del 09b BASSO 2, rifatto sul codice nuovo: la stessa divisione (b) riusata su un FNX-IR diviso
    diverso, con i registri in ordine inverso. Esce con 2 e `impronta diversa`. Il riuso giusto dà invece
    `metodo fissa (divisione riusata ...)` e le stesse `coppie_da_` a k 96 e k 80 (`/tmp/a2-rev10c/b2/`);
  - lo scenario del 09b BASSO 1 (b): `mano.fnx A2 96 b s2`, poi `altro.fnx A2 80 b s2`. Esce con 2 e
    `MISURA SI FERMA`, non con 1 e una traccia (`/tmp/a2-rev10c/b3/`);
  - le 7 righe della tabella del 09b BASSO 5, sul codice nuovo (`/tmp/a2-rev10c/b5/`);
  - leggendo il codice: il FNX-IR passato a `divisione(g)` non dipende da k. `compila_fpga.py` r. 208-211 fa
    `catene_mux` e `anticipa` prima di usare k. `catene_mux`, `anticipa` e `impacchetta` scorrono dict e insiemi di
    interi, non insiemi di stringhe, quindi l'impronta è la stessa a ogni processo;
  - in sola lettura, sulla serie in corso:
    - `/tmp/a2/div/` ha solo `div-oggi.pkl`, quindi nessuna divisione (b) vecchia senza `impronta` può fermare la
      serie;
    - `corse.sh` (PID 29482) è partito alle 22:27:37, prima dei due commit.
- **NON verificato:**
  - `misura.py` e `corse.sh` sul 64 core (vietato), quindi nemmeno l'impronta di (b) fra k 96 e k 80 sul 64 core.
    L'ho vista solo sul caso a mano e leggendo il codice;
  - `mutanti_verdetto.py` (vietato): `risultati/a2-mutanti-verdetto.txt` dice ancora `62 su 62` (commit 9572a363);
  - `uguali.py` sul 64 core;
  - niente in `gstack/10*.md`, come chiesto. Il motivo di una correzione non fatta, se è scritto solo lì, non l'ho
    visto.

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 3 (B1, B2 nuovi; B3 = 09b BASSO 5, rimasto aperto in gran parte) |

## 1. I rilievi del giro 9 sono chiusi?

| Rilievo | Chiuso? | Prova |
| --- | --- | --- |
| 09b BASSO 1 / 09c B3: in (b) l'arresto dà traccia e uscita 1, e (b) non è provato | **sì** | `misura.py` r. 211-215: `try/except ErroreMisura` intorno a `compila_fpga`. Prende anche `fissa_per` e `carica` dentro `divisione`. `prova_misura.py` r. 112-122 prova il caso (b). A mano, con `altro.fnx A2 80 b s2`: uscita 2, `MISURA SI FERMA: ... fatta su un altro FNX-IR`. Mutanti M0 (niente controllo d'impronta) e M1 (niente `try`) presi |
| 09b BASSO 2: in (b) l'impronta è del file, non del FNX-IR diviso | **sì** | r. 205-209: si salva `d.impronta` e si confronta con `DF.impronta(g)`. È la stessa funzione: `dividi_fpga.py` r. 181 mette `d.impronta = impronta(g)`. Lo scenario del 09b (stesso file, FNX-IR diviso diverso) ora esce con 2 e `impronta diversa`. Mutante M2 (impronta salvata sbagliata) preso. Il mutante M3 (`pickle.load` al posto di `carica`) sfugge, ma non cambia niente: con l'altro FNX-IR l'impronta ferma lo stesso (uscita 2, provato) |
| 09b BASSO 3 / 09c B1: `anticipa/<n>` per numero; registro nuovo rinominato | **sì** | `prova_misura.py` r. 56 e 66-67: `anticipa/10` e `anticipa/9`. R. 70-76: il caso `count_pacco_0_r1`. Mutante M5 (ordine come testo) preso con `ERRATO: fissa_per`. M4 (`n in pacchi`) preso, ma con una traccia `ErroreMisura` non attesa, non con un `ERRATO` |
| 09b BASSO 4: (4b) guarda solo "con lo spostamento", niente VCPL ≤ 0 | **sì** | `prova_otto.sh` r. 126-128: anche la riga `senza spostamento (VCPL 5100) ... 1.45-1.61`. Conto: 250 × (35,958 − 6,4757) / 5100 = 1,445 e 250 × (35,958 − 3,0342) / 5100 = 1,614. R. 132-134: `vcpl 0` nei due modi. Presi M7 (solo "con lo spostamento" da `--vcpl-da`), M8 (py senza controllo `> 0`) e M12 (awk "basta non vuoto"). Il `diff` completo fra python e awk con `--vcpl-da` non c'è: ci sono due righe controllate nei due modi. Vedi B2 |
| 09b BASSO 5: python e awk diversi su ingressi sbagliati | **in parte** | chiusa solo la riga `vcpl_da` senza matrice (`otto.awk` r. 35, M10 preso). Le altre 6 restano: vedi B3. Nel codice e nel piano non c'è un motivo scritto |
| 09b BASSO 6: il `corse.sh` in corso non si ferma a un fallimento | **resta vero, ma non è un difetto del codice** | PID 29482 partito alle 22:27:37, prima di f79991aa (23:17). Il corpo che gira è ancora quello vecchio. Il codice del repo si ferma (r. 13, `exit 1`). Il piano r. 185-187 descrive il codice. Va ancora guardato `corse.log` per `FALLITA` |
| 09b aperto 1: seme di (b) | **aperto** | il mutante M6 (`seme = 1` fisso) sfugge ancora. Sul caso a mano (b) usa `metodo guardia`, cioè non usa KaHyPar, quindi il seme lì non conta. Lo decide il confronto di `km1` / `coppie_da_` fra `A2-k96-b-s1`, `-s2` e `-s3` |
| 09b aperto 2: `div-oggi.pkl` riscritto alle 23:12 | **aperto** | non toccato dal diff. Le uscite finite (a0, a1, a2) si possono confrontare per `coppie_da_` |
| 09c B2: etichetta "questa compilazione" con `--vcpl-da` | **sì** | `otto.py` r. 235-236 e `otto.awk` r. 84-86: `byte di questa compilazione, VCPL dell'altra`. M9 e M11 (etichetta vecchia) presi. Nessun altro programma legge quella scritta (`grep` nel repo) |
| 09c B4: `otto.awk` ignora `vcpl_da` senza `matrice` | **sì** | `otto.awk` r. 35 → `MANCA` e 2. `prova_otto.sh` r. 135-136 nei due modi. M10 preso |
| 09c aperto 1: `uguali.py` sul 64 core | **aperto** | fuori dal diff. Lo decide `uguali.py --solo-struttura` sul 64 core a serie finita |
| 09c aperto 2: `a2-mutanti-verdetto.txt` con `62 su 62` | **aperto** | il file non è cambiato. Lo decide `mutanti_verdetto.py` intero |
| 09c aperto 3: "si scrive l'errore nel file dei risultati" | **sì** | piano r. 185-187: l'errore resta nel `.log` (`corse.sh` r. 12 scrive `$f.log` in `risultati/a2-misura/`) e si riporta a mano in `RISULTATI-A2.md` (sez. 5, passo 6). Il passo a mano ora è scritto |
| 09c aperto 4: `prova_misura.py` non cancella la cartella temporanea | **sì, sulla strada buona** | r. 141 `shutil.rmtree(t)`. Prova: `/tmp/tmp*` erano 36 prima della corsa e 36 dopo. Se la prova cade con un'eccezione, la cartella resta: vedi B1 |

## 2. Rilievi nuovi

### B1 — BASSO. `prova_misura.py` cade con una traccia se `A2 96 b s2` fallisce, e salta il resto

- Dove: `prova_misura.py` r. 108-110 e 115. Se una `misura.py` fallisce, la prova scrive `ERRATO` e fa `continue`.
  Poi r. 115 apre sempre `div-A2-s2.pkl`.
- Prova. Al primo tentativo la mia copia non aveva la cartella `docs` (le corse di `misura.py` fallivano). Uscita:
  `File ".../prova_misura.py", line 115 ... FileNotFoundError: ... div-A2-s2.pkl`. Quindi:
  - il controllo con `altro.fnx` (r. 133-138) non gira;
  - `PROVA MISURA:` non si stampa;
  - la cartella temporanea resta.
- Effetto: la prova fallisce comunque (uscita 1), quindi nessun errore passa. Si perde solo il resoconto completo. Con
  il mutante M4 succede lo stesso a r. 72: traccia `ErroreMisura` invece di `ERRATO`.
- Correzione: a r. 113 fare la parte (b) solo se `'A2 96 b s2' in out`, e mettere `shutil.rmtree` in un `finally`.

### B2 — BASSO. `prova_otto.sh` non prende un `--vcpl-da` awk che non azzera il VCPL senza spostamento

- Prova: il mutante M13 in `otto.awk` r. 46 (`mv1 = ""; mv2 = ""` → `mv1 = ""`) dà `PROVA OTTO: OK`, uscita 0.
- Con quel mutante, un file `--vcpl-da` senza la riga `vcpl_senza_sposta` prenderebbe in silenzio il VCPL della
  matrice. Il codice vero si ferma: `b5/`, "vcpl-da senza vcpl_senza_sposta" dà 2 nei due modi.
- Effetto: nessuno sui numeri veri, perché `misura.py` scrive sempre tutte e due le righe (`misura.py` r. 231).
  Resta un buco della prova sul ramo nuovo.
- Correzione: un caso `--vcpl-da` con un file senza `vcpl_senza_sposta`, che deve uscire con 2.

### B3 — BASSO (riportato dal 09b BASSO 5). Sei ingressi sbagliati danno ancora risposte diverse in python e awk

Comandi in `/tmp/a2-rev10c/b5/`, sul codice di 7d90dfd9:

| Ingresso sbagliato | python | awk |
| --- | --- | --- |
| `coppie_da_3` due volte | 0 | 2 |
| `vcpl 04000` | 0 | 2 |
| cifra araba `٣` nella matrice | 0 | 2 |
| file di `--matrice` che non c'è | 1 (traccia) | 2 |
| file di `--vcpl-da` che non c'è | 1 (traccia) | 2 |
| `--vcpl-da` con solo le righe `vcpl` | 2 | 0 |

- Effetto: come nel 09b, nessuno sui numeri veri. `misura.py` non scrive mai questi ingressi, e `righe.py` non usa
  `--vcpl-da`.
- Nel codice e nel piano non c'è scritto perché non si è corretto. Il motivo potrebbe stare in
  `gstack/10-correzioni-giro9.md`, che per consegna non ho letto.
- Correzione (quella del 09b): `re.fullmatch('[0-9]+')`, un solo valore per chiave, `except OSError` → 2.

## 3. Confermati (provati giusti)

1. Le quattro prove passano (vedi in cima). `prova_misura.py` passa 3 volte su 3 con semi di hash diversi, quindi
   l'impronta di (b) è la stessa da un processo all'altro, almeno sul caso a mano.
2. **Mutanti** (`/tmp/a2-rev10c/mutanti.py`):

| # | Mutante | Esito |
| --- | --- | --- |
| M0 | (b) senza il controllo d'impronta | preso |
| M1 | (b) senza `try` intorno a `compila_fpga` | preso |
| M2 | (b) salva un'impronta sbagliata | preso (k 80 si ferma) |
| M3 | (b) `pickle.load` al posto di `carica` | sfugge, ma non cambia niente (sez. 1) |
| M4 | `fissa_per`: pacchi per nome nuovo | preso (traccia) |
| M5 | `fissa_per`: `anticipa` come testo | preso |
| M6 | (b) seme fisso 1 | sfugge (09b aperto 1) |
| M7 | `otto.py --vcpl-da` solo con lo spostamento | preso |
| M8 | `otto.py` senza il controllo `> 0` | preso |
| M9 | `otto.py` con l'etichetta vecchia | preso |
| M10 | `otto.awk`: `vcpl_da` senza matrice ignorato | preso |
| M11 | `otto.awk` con l'etichetta vecchia | preso |
| M12 | `otto.awk`: VCPL "basta non vuoto" | preso |
| M13 | `otto.awk`: non azzera `mv2` | sfugge (B2) |

3. L'impronta nuova non ferma la serie in corso. In `/tmp/a2/div/` non c'è nessuna divisione (b). La prima (b)
   (`oggi k96 b s2`) la scriverà il `misura.py` nuovo, che si rilegge a ogni chiamata. Il FNX-IR diviso non dipende
   da k (`compila_fpga.py` r. 208-211), quindi k 80 riuserà la divisione di k 96.
4. Il piano (r. 185-187) dice quello che fa `corse.sh`: si ferma alla prima compilazione fallita (r. 13) e lascia il
   `.log` in `risultati/a2-misura/` (r. 12).
5. Sicurezza: nessun `shell=True`. I `pickle` letti sono file della misura stessa. Nessun segreto nel diff.

## Come ha girato la skill gstack

- Strumento Skill `gstack`: il router porta a `/review`. Ho letto `review/SKILL.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md` (rubrica, preflight, registro), `checklist.md` (passo 1)
  e `specialists/testing.md`.
- `gstack-skill-start` proponeva l'aggiornamento (1.111.7.0 → 1.113.1.0) e la domanda sulla telemetria. Non ho
  aggiornato e ho lasciato la telemetria `off`: sono cambi alla macchina (CLAUDE.md, Autorizzazione punto 4).
  Deciso da Claude, da rivedere.
- `gstack-review-precision select --all-specialists`: `REVIEW_MODE: multi-agent`, `Dispatching 10 specialists:
  security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting`. Il selettore conta 692 righe, perché include i file non tracciati di
  `risultati/a2-misura/` e i `gstack/09*`/`10*`. Il diff da rivedere è di 65 righe.
- **In questa istanza non c'è lo strumento Agent.** Quindi nessuno specialista è partito come agente, e la revisione
  dei casi limite (4.8) l'ho fatta in linea. Ho applicato io le liste:
  - testing → B1, B2, mutanti;
  - api-contract → B3 e la tabella di sez. 1;
  - data-migration (chiave `impronta` nuova nei `.pkl`) → confermato 3;
  - security → confermato 5;
  - casi limite → B1;
  - performance, design, state-machines, maintainability, simplification, cross-cutting → niente.
- Voce esterna: `CODEX_MODE: not_installed`. Per la regola di CLAUDE.md, il revisore esterno lo lancia chi mi ha
  dato il compito.
- Gate scan: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0`. I file `prova_*` non hanno nomi da test per lo
  strumento. Gate edits: none (nessun file riconosciuto come prova; le prove le ho lette io, sez. 1-3).
- Precision gate: non lanciato, perché con le parole di gstack non ci sono CRITICAL. B1 e B2 sono prove
  (INFORMATIONAL). B3 sta in righe che il diff non cambia.
- Registro: `edge-case-audit` in-host e `review` con `completed:false` (specialisti come agenti e voce esterna
  mancanti). Fix-First: nessuna correzione, come chiesto. Ai punti di approvazione ho scelto la raccomandazione:
  deciso da Claude, da rivedere.

`Pre-Landing Review: 3 issues (0 critical, 3 informational)`. Gate edits: none (nessun file riconosciuto). Per le
regole della skill è INCOMPLETE: mancano gli specialisti come agenti e la voce esterna. Con la scala del progetto:
0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO, cioè **PULITO**.
