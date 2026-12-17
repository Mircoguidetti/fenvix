# plan-ceo-review su `studi/prezzi/PREZZI.md` (17/12/2026)

- **Skill:** gstack `plan-ceo-review` (SKILL.md `version: 1.0.0`, gstack 1.112.1.0, commit d1f628eba), letta per intero:
  `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (1.933 righe), `sections/checklist.md`,
  `sections/manifest.json`. Skill non modificata.
- **Ora di avvio:** 2026-12-17 15:56:47 UTC (`date -u`), poi `bin/gstack-skill-start --skill plan-ceo-review --model claude`:
  `SKILL_START_PROTO: 1`, `SESSION_ID: 501-1797523007-c5f61434`, `TEL_START: 1797523007`, `TELEMETRY: off`,
  `BRANCH: claude/agenti`, `SESSION_KIND: interactive`.
- **Modo:** HOLD SCOPE (istruzione esplicita della sessione principale: rinforzare il documento, non allargarlo).
- **Oggetto:** `studi/prezzi/PREZZI.md` (293 righe, commit locale 8567e24, albero pulito), `calcoli/` (4 programmi, 4
  uscite), `dati/` (11 CSV, `ingressi.csv`). Contesto letto: `CLAUDE.md`, `docs/rtl-fpga/HANDOFF.md`,
  `docs/rtl-fpga/vendita/COME-VENDERE.md`, `docs/rtl-fpga/fase2/NUMERI.md`.
- **Lanciato da un'altra sessione:** nessuna domanda all'utente. Ogni punto di approvazione è segnato "deciso da
  Claude, da rivedere". La scelta del prezzo resta di Mirko (`CLAUDE.md`, Autorizzazione punto 3): non la decido.
- **Vincolo di scrittura:** l'unico file scritto è questo. Tutte le altre scritture previste dalla skill (file
  marcatori di `~/.gstack`, `gstack-config set`, review log, decision log, learnings, metriche, JSONL dei compiti,
  TODOS.md, cache del brain, telemetria di fine) **non sono state eseguite: not persisted**. I loro campi sono scritti
  qui sotto.
- **Revisore esterno (Codex):** non installato (`CODEX_MODE: not_installed`). Non l'ho sostituito: lo lancia la
  sessione principale (vedi "Outside Voice").

## Rilievi in breve

| # | Voto | Dove (PREZZI.md) | Cosa |
|---|---|---|---|
| R1 | **ALTO** | righe 46-47, 194, 203-207, 223-224, 258-259 | Le soglie di S per chi non aspetta e per le regressioni sono **a prezzo 0**, ma sono presentate come soglie in cui Fenvix "conviene" o "diventa realistico" col prezzo medio. Col prezzo medio servono S ≥ 13,60 (test singolo) e S ≥ 21,13 (regressione), non 5,55 e 8,62. |
| R2 | MEDIO | righe 13, 36, 153, 178, 197, 213 | Etichette: gli stessi incassi sono STIMATO a riga 36 e MISURATO a riga 213; numeri costruiti su w (STIMATO, non misurabile) sono chiamati MISURATO. |
| R3 | MEDIO | righe 20-22 (e 4.1, 5, 2.1) | "Conti rifatti in un secondo modo: risultati uguali" è troppo largo: `per_test.awk` non rifà la soglia S ≥ 2,2, le S da VCPL (1,94-3,54 e 4,34-5,13), Tokyo, Savings Plan, DRAGEN, il lato cliente, il tetto a 8.760 ore. |
| R4 | MEDIO | righe 252-254 | "S oggi = 1,94-3,54" usa VCPL che `NUMERI.md` stesso dichiara superati (64 core 4.193 → 2.927, MISURATO) e tace il prerequisito "al carico di lr10 il compilatore non produce un programma". |
| R5 | BASSO | righe 73-74 | "Istanze riservate: 0 righe, MISURATO dal listino": lo stesso estratto dà 0 righe Reserved anche per c7i.16xlarge, che le riservate le ha. La misura non può vederle; resta solo la fonte Vantage (RIPORTATO). |
| R6 | BASSO | righe 33-34 | "Deciso da Claude, da rivedere" sul prezzo va contro `CLAUDE.md`: scegliere un prezzo è il caso 3, lì si chiede. |
| R7 | BASSO | righe 145-147, 153 | Lo stipendio di 123.000 £ è il minimo di un posto **Senior/Staff** (5+ anni; Fractile cerca 6+ anni): il documento non lo dice, e il prezzo è quasi proporzionale a questo numero. |
| R8 | BASSO | intero file | Il repo è pubblico (`HANDOFF.md` riga 20): il documento, se spinto, rende pubblici il prezzo basso (11 $/h) e il prezzo massimo del cliente. Il commit 8567e24 è solo locale. |

Totale: 0 CRITICO, 1 ALTO, 3 MEDIO, 4 BASSO. Nessun errore di aritmetica: i quattro programmi rieseguiti danno le
uscite salvate byte per byte.

## Rilievi con prova e correzione

### R1 (ALTO): le soglie di S "a prezzo 0" sono presentate come soglie di vendita

**Dove.** Riga 46-47: "si vende per i test lunghi che qualcuno aspetta [...], non per le regressioni notturne,
finché S non supera circa 9". Righe 223-224: tetto a 8.760 ore col prezzo medio, "Diventa realistico solo con S sopra
8,6". Righe 258-259: "S ≥ 5,55 perché Fenvix convenga anche a chi non aspetta; S ≥ 8,62 per le regressioni". Tabella
4.1 (righe 203-207): la colonna w = 0 che il programma calcola non è riportata.

**Prova (comando eseguito).** `valore.py` stesso stampa le soglie a w = 0 con i tre prezzi, che il documento omette
(`uscita_valore.txt`): "basso 9.40 / medio 13.60 / alto 17.80". Conto in regressione (stesso modello del documento,
`S_reg = (F2 + p) / CPU × 14,4 / 9,27`):

```
python3 -I -c '...F2=15.84; CPU=2.856; mt=9.27; farm=32*0.45 ...'
zero  S min w=0 test singolo 5.55  regressione 8.62
basso S min w=0 test singolo 9.40  regressione 14.60
medio S min w=0 test singolo 13.60 regressione 21.13
alto  S min w=0 test singolo 17.80 regressione 27.65
S=8.62 regr: valore CPU 15.85 $/h, cliente paga 38.84, perde 22.99 $/h
perdita annua a 8760h, 1 macchina: 201407
```

Controesempio: a S = 8,62, il valore dichiarato "realistico" per il tetto di 195.436 $ (riga 223), in regressione il
cliente risparmia 15,85 $/h di CPU e ne paga 38,84 (AWS + prezzo medio): perde 22,99 $/h, circa 201.000 $ l'anno per
macchina. A 5,55 e 8,62 il cliente è solo in pareggio con Fenvix **gratis**: Fenvix non incassa nulla. Quindi "conviene"
(riga 258) e "realistico" (riga 224) sono sbagliati; "circa 9" (riga 47) vale solo con prezzo 0.

**Perché ALTO.** È la risposta alla domanda 4 di Mirco ("quale numero cambia tutto") e decide quando si può vendere
alle regressioni notturne (il mercato più grande per ore): la soglia vera col prezzo medio è 2,4 volte quella scritta.

**Correzione proposta.** (a) Aggiungere alla tabella 4.1 la colonna w = 0 (9,40 / 13,60 / 17,80) e una colonna
"regressione, w = 0" (14,60 / 21,13 / 27,65), con i numeri stampati dal programma (aggiungere la stampa in
`valore.py` e il secondo modo in `per_test.awk`). (b) Riga 47: "finché S non supera circa 9 (pareggio a prezzo 0;
col prezzo medio serve S ≥ 21 in regressione)". (c) Riga 224: "Diventa realistico col prezzo medio solo con S sopra
21 (regressione) o 13,6 (test singolo); 8,6 è il pareggio a prezzo 0". (d) Righe 258-259: chiamarle "pareggio a
prezzo 0" e aggiungere le soglie col prezzo medio. Il resto del messaggio (si vende per i test che qualcuno aspetta)
regge e anzi si rafforza.

### R2 (MEDIO): etichette MISURATO su numeri stimati, e la stessa cifra con due etichette

**Dove e prova (testo del documento).**
- Riga 36: incassi "44.620 $ [...] 223.100 $ (STIMATO, sez. 4.2)". Riga 213: stessi incassi "MISURATO dal programma,
  uguale in awk". Stessa cifra, due etichette.
- Riga 178: prezzo massimo "MISURATO dal programma", ma dipende da w, che la riga 23 dice "NON verificato, e non
  verificabile oggi" e la riga 167 etichetta STIMATO; e da S, STIMATO (riga 252).
- Riga 153: costo orario dell'ingegnere "MISURATO", ma viene da uno stipendio DICHIARATO, dalla pensione STIMATA e dalle
  ore STIMATE (righe 145-150).
- Causa: la definizione a riga 13 ("MISURATO = l'ho letto o calcolato io oggi da un file o da un programma") rende
  MISURATO qualsiasi conto. Lo stesso documento non la segue a riga 252 (S calcolato da `valore.py`, etichettato
  STIMATO). `NUMERI.md` righe 13-19 usa MISURATO solo per misure e STIMATO per i conti con ingressi non misurati.

**Correzione proposta.** Definizione: MISURATO = letto da un file o da un listino oggi, o calcolato **solo** da
numeri MISURATI o RIPORTATI; un conto con anche un solo ingresso STIMATO o DICHIARATO prende l'etichetta più debole
("STIMATO, calcolato da `valore.py`"). Righe 153, 178, 197, 213 → STIMATO (calcolato dal programma, rifatto in awk).

### R3 (MEDIO): il "secondo modo" non copre tutti i numeri che il documento usa

**Dove.** Righe 20-22: "conti del valore e dei prezzi fatti con un programma [...] e rifatti in un secondo modo
[...]: risultati uguali". `CLAUDE.md`: "Ogni calcolo: [...] rifatto in un secondo modo indipendente."

**Prova (comando eseguito).**

```
cd studi/prezzi/calcoli; grep -c <chiave> per_test.awk / valore.py
vcpl                   awk:0 py:2      (S oggi 1,94-3,54 e 4,34-5,13, sez. 5)
tokyo                  awk:0 py:1      (41,29 $/h, riga 82)
dragen                 awk:0 py:1      (15,15 e 11,36, riga 132)
sp3                    awk:0 py:1      (pareggio 5,44, riga 195)
ore_macchina_anno_max  awk:0 py:1      (tetto 195.436-977.178 $, riga 223)
F2 + p + w             awk:0 py:3      (S minimo della tabella 4.1, soglia S >= 2,2 di sez. 5 e 6)
```

Anche il lato cliente (77.680 $ e 47.677 $, riga 226) e i prezzi Payscale 3/6/10 (riga 157) sono solo in
`valore.py` (l'awk rifà il netto Payscale 13,90, non i prezzi). La soglia S ≥ 2,2 e "S oggi 1,94-3,54" sono proprio
i numeri della risposta 4.

Ho rifatto io a mano i principali (stesse formule, `python3 -I -c`): S minimo medio a w = 0,25 = 65,895 / 29,911 =
2,203; Tokyo 62,68 − 21,3888 = 41,29; Savings Plan 5,95584 / 1,09439 = 5,44; S da VCPL 1,94 / 3,54 / 4,34 / 5,13.
**Tutti giusti**: il rilievo è sul metodo dichiarato, non sui numeri.

**Correzione proposta.** Aggiungere a `per_test.awk` (per bisezione, come il resto) la tabella S minimo, le S da VCPL,
Tokyo, Savings Plan, il lato cliente e il tetto; oppure restringere la frase di riga 22 a "valore, tre prezzi,
incasso a 2.000 ore e pareggi a prezzo 0" e scrivere quali numeri hanno un solo modo.

### R4 (MEDIO): "S oggi" poggia su numeri che `NUMERI.md` dichiara superati, senza dirlo

**Dove.** Righe 252-254: "Oggi: [...] S = 1,94-3,54 (STIMATO e non approvata, `NUMERI.md` §2: VCPL 13.402 e
7.129 [...])".

**Prova (fonte nel repo).** `docs/rtl-fpga/fase2/NUMERI.md` righe 7-12: "Numeri SUPERATI [...] Rocket a 64 core su 8
FPGA [...] 4.193 -> 3.394; poi 3.394 -> 2.927 [...] (MISURATO, `risultati/sposta-64core-cpp.txt`). I conti qui sotto
sono ancora sui numeri di prima: la stima di lr10 resta ferma [...] e quando ripartirà si rifà con i numeri nuovi."
Controllato: `lab/rtl-fpga/fase2/risultati/sposta-64core-cpp.txt` riga 4: "corri: 300 Vcycle [...] VCPL 2927, 2048
core". Inoltre `NUMERI.md` righe 80-83: "al carico per core di lr10 il compilatore di oggi non produce un programma"
(registri oltre 2.048). PREZZI.md non riporta né l'una né l'altra cosa.

Ordine di grandezza (mio, STIMATO, solo per mostrare che conta): R del 64 core da 5,84 a circa 4,08 (2.927 × 2.048 /
1.470.854); con R 4,08 la riga "266 core, R di oggi" scende da 13.402 a circa 9.360 e S da 1,94 a circa 2,74. Il
limite basso di "oggi" quindi è probabilmente più alto; ma il prerequisito del compilatore può alzare R. Non è un
numero da usare: lo deve rifare `soglia.py`.

**Correzione proposta.** Dopo riga 254 aggiungere: "Questi VCPL sono quelli di `NUMERI.md` §2, che lo stesso file
dichiara superati (64 core 4.193 → 2.927, MISURATO): la stima di lr10 va rifatta con i numeri nuovi; prerequisito:
oggi il compilatore non produce un programma al carico di lr10 (`NUMERI.md` righe 80-83)." Coerente con la regola
"risultato vicino all'obiettivo": il dato nuovo va nella direzione buona e va detto.

### R5 (BASSO): "nessuna istanza riservata, MISURATO" non è una misura valida

**Dove.** Righe 73-74: "Istanze riservate: non esistono per f2.48xlarge (0 righe "Reserved" Linux in tutte e 8 le
regioni, MISURATO dal listino; Vantage scrive "N/A", RIPORTATO)".

**Prova (comando eseguito e fonte).** `awk -F'","' 'NR>1{print $4}' dati/aws-c7i-us-east-1.csv | sort | uniq -c` →
`56 OnDemand`, zero Reserved; idem `aws-f2-48xlarge-us-east-1.csv` → `34 OnDemand`. Ma c7i.16xlarge le riservate le
ha: [Vantage c7i.16xlarge](https://instances.vantage.sh/aws/ec2/c7i.16xlarge): "1-Year Reserved: $1.889", "3-Year
Reserved: $1.257". Quindi l'estratto del listino non contiene righe Reserved per nessuna istanza: lo "0" non distingue
"non esistono" da "non estratte". La conclusione resta probabilmente vera per la seconda fonte
([Vantage f2.48xlarge](https://instances.vantage.sh/aws/ec2/f2.48xlarge): "1-Year Reserved: N/A", "3-Year Reserved:
N/A"). Nessun effetto sui conti (con 2.000 ore conviene l'on-demand comunque, riga 77).

**Correzione proposta.** Etichetta RIPORTATO (Vantage); togliere "MISURATO dal listino" oppure rifare l'estrazione
includendo le righe Reserved e verificarla sul c7i (che deve dare righe > 0).

### R6 (BASSO): "Deciso da Claude" su una decisione che `CLAUDE.md` riserva a Mirko

**Dove.** Righe 33-34: "**Deciso da Claude, da rivedere:** scegliere il prezzo è una decisione grande di Mirko".

**Prova (fonte).** `CLAUDE.md`, sezione gstack: "scelgo la raccomandazione e la segno come "deciso da Claude, da
rivedere", tranne quando la raccomandazione rientra nei casi 1-5 di "Autorizzazione": lì chiedo"; caso 3: "scegliere
un cliente o un prezzo". La frase si contraddice da sola.

**Correzione proposta.** "**Proposta di Claude; decide Mirko** (`CLAUDE.md`, Autorizzazione punto 3)".

### R7 (BASSO): lo stipendio usato è quello di un posto senior/staff, e il documento non lo dice

**Dove.** Riga 145: "Stipendio di un DV engineer di Olix a Bristol: da 123.000 £"; riga 153 costo 108,22 $/h.

**Prova (fonti).** [Annuncio Olix](https://olix.com/careersatolix/digital-design-verification-engineer): "Senior /
Staff Digital Verification Engineers", "5+ years of hands-on experience", "Starting from £123K". [Annuncio
Fractile](https://job-boards.eu.greenhouse.io/fractile/jobs/4874020101): "Senior Verification Engineer", "6+ years’
experience", salario "competitive" senza cifra. Il prezzo è quasi proporzionale al costo dell'ingegnere: con la media
Payscale (tutti i livelli) i prezzi passano da 11/23/35 a 3/6/10 $/h (riga 157, verificato in `uscita_valore.txt`).

**Correzione proposta.** Scrivere "posto senior/staff (5+ anni)" a riga 145 e dire che il prezzo medio vale per i test
aspettati da ingegneri senior; per un ingegnere medio vale la riga Payscale. La scelta dell'annuncio resta difendibile
(entrambi i posti aperti delle due startup sono senior), ma va scritta.

### R8 (BASSO): il documento è pronto per un repo pubblico e contiene la nostra posizione di trattativa

**Dove.** Righe 31-36 e 199-221 (prezzo basso 11 $/h, prezzo massimo del cliente 46,84 $/h).

**Prova.** `HANDOFF.md` riga 20: "Repository `Mircoguidetti/fenvix` (pubblico dal 15/12/2026)". `git branch -r
--contains 8567e24` → vuoto: il commit di PREZZI.md è solo locale (riferimento remoto 26a24ad, senza `git fetch`).
Danno concreto (pubblicazione): Olix o Fractile possono leggere il nostro prezzo minimo prima della trattativa.

**Correzione proposta.** Prima del push, chiedere a Mirko se la pagina dei prezzi deve stare nel repo pubblico
(`CLAUDE.md`, Autorizzazione punto 2: "rendere pubblico qualcosa"); il push normale su `claude/agenti` è autorizzato,
ma la decisione sul prezzo è sua.

## Cosa regge (verificato in questa revisione)

- **Programmi:** `valore.py`, `per_test.awk`, `prezzi_f2.py`, `prezzi_f2.awk` rieseguiti con i comandi di sez. 7:
  uscite identiche ai file salvati (`diff` vuoto su tutte e quattro).
- **Prezzi f2.48xlarge:** 8 regioni dell'[annuncio AWS](https://aws.amazon.com/about-aws/whats-new/2025/11/amazon-ec2-f2-instances-four-additional-aws-regions)
  (12/11/2025, quattro nuove: Francoforte, Tokyo, Seul, Canada); Virginia 15,84 e Francoforte 19,80 uguali a
  `lab/rtl-fpga/dati/prezzi.csv`; Vantage: "On Demand: $15.840", "Spot: $5.909".
- **Savings Plan:** 12,474 e 5,95584 nel CSV; 8.760 × 9,9792 = 87.418 $; pareggio 5,44.
- **Commissioni** ([pagina AWS](https://docs.aws.amazon.com/marketplace/latest/userguide/listing-fees.html)): "Server
  (Amazon Machine Image (AMI), container, and machine learning) – 20%"; privati "Less than $1M – 3%".
- **Ora contro minuto** ([prezzi AMI](https://docs.aws.amazon.com/marketplace/latest/userguide/pricing-ami-products.html)):
  "usage is rounded up to the nearest whole hour" per il prodotto a ore; il modello a consumo
  ([metering AMI](https://docs.aws.amazon.com/marketplace/latest/userguide/custom-metering-pricing-ami-products.html))
  ammette l'unità "Units" con record "once each hour": una quantità in minuti inviata ogni ora è compatibile. La prova
  gratis solo per i prodotti a ore è confermata.
- **DRAGEN** ([scheda](https://aws.amazon.com/marketplace/pp/prodview-ypz2tpzy6f5xq)): "f2.6xlarge $30.00",
  "f2.12xlarge $45.00"; rapporti 15,15 e 11,36 giusti.
- **Costo dell'ingegnere:** annuncio Olix "Starting from £123K" (Bristol) e "$217K" (Austin); BCE 16/12/2026 "USD
  1.0704, GBP 0.83885"; gov.uk 2026-27 "15%" e "£5,000 per year"; Fractile "25 Days holiday plus bank holidays";
  Payscale "£48,508", "39 salary profiles (last updated Jan 28 2024)". 144.390 £ e 108,22 $/h giusti.
- **Debug 44%:** [SemiEngineering](https://semiengineering.com/debug-tops-verification-tasks), 20/12/2018, studio Wilson 2018.
- **Parendi** ([arXiv 2403.04714](https://arxiv.org/pdf/2403.04714)): ix3 = Xeon 6348, 28 core per socket, "a
  significant drop after 28 threads"; lr10 0,45 kHz a 1 thread e 9,27 kHz multithread in `parendi_tab3.csv`; l'articolo
  dice che i test indipendenti in parallelo "scale almost linearly" (sostiene il modello della regressione).
- **Modello:** V = S × CPU + (S − 1) × w × ING e la formula dell'S minimo sono algebricamente giuste; il conto per test
  per bisezione dà la stessa tabella.
- **Posizioni di fondo:** il prezzo medio regge in tutte le 8 regioni (Tokyo 41,29 > 23); "si vende per i test
  lunghi che qualcuno aspetta, non come risparmio di calcolo a S = 3" è giusto, e R1 lo rafforza; il prezzo come quota
  del risparmio misurato nel pilot è coerente con `CLAUDE.md` e con `COME-VENDERE.md` sez. 6.
- **Non controllato da me (resta come scritto nel documento):** Vendr 28.000 $, Metrics 0,04 $/min (2018), bando Sina,
  ACL Digital, Lotus, schede Siemens/Cadence/HyperAccel, frase dell'AWS Builder Center, 312 M$ e 720 M$ (da
  `ANALISI.md`). Nessuno entra nei conti.

---

# Lavoro della skill, passo per passo

## Pre-review system audit

- `git log --oneline -30`: ultimo commit 8567e24 "studi/prezzi: prezzi veri, valore di un'ora risparmiata, tre prezzi
  di Fenvix (bozza prima di gstack)". `git status`: pulito. `git stash list`: vuoto. TODOS.md: non esiste.
- File più toccati in 30 giorni: `docs/rtl-fpga/REGISTRO-GSTACK.md` (64), compilatore di fase 1-2: nessuno tocca
  `studi/prezzi/`.
- Design doc check: `gstack-design-doc-find Mircoguidetti-fenvix claude-agenti` → nessun design doc.
- **Prerequisite Skill Offer (D1):** proposta `/office-hours`. Scelta B "Skip — standard review" (**deciso da Claude, da
  rivedere**: il documento ha già problema, vincoli e alternative, e la sessione principale ha chiesto questa skill).
- Retrospective check: nessun refactor o revert ripetuto su questi file (file nuovi).
- Frontend/UI scope: nessuno. DESIGN_SCOPE = no.
- Taste calibration: solo nei modi di espansione, saltata (HOLD).
- **Landscape check:** Aside non c'è (`NEEDS_ASIDE`), usato WebSearch/WebFetch. Layer 1: nell'EDA si vende a posto o
  con offerte private (VCS, Xcelium, Palladium, ZeBu, nessun listino pubblico, confermato dal documento). Layer 2: sul
  Marketplace il precedente di software su F2 a ore è DRAGEN, molte volte il costo della macchina. Layer 3: il prezzo
  come quota del tempo risparmiato misurato è diverso dal posto annuale dei grandi; il documento lo usa già.
- Prior learnings: `CROSS_PROJECT: unset`, nessun learning. **D3:** domanda sugli learnings fra progetti, raccomandata A
  "Enable cross-project learnings"; scelta A (**deciso da Claude, da rivedere**) ma `gstack-config set` **non eseguito**
  per il vincolo di scrittura: not persisted.
- Brain context: digest product, goals, recent-decisions, user-profile vuoti.
- Istruzioni una tantum dell'avvio (`feature-overlay`, `lake-intro`, `first-loop-tip`, con lo stesso SESSION_ID):
  "Model overlays are active. MODEL_OVERLAY shows the patch." — "gstack follows the Boil the Ocean principle — complete
  coverage, minimal code" — "Tip: plan → review → ship". I `touch` dei marcatori in `~/.gstack` **non eseguiti**
  (vincolo di scrittura): not persisted; le istruzioni torneranno al prossimo avvio.
- Contenuti sospetti rivolti al revisore nei file letti: nessuno.

## Step 0

**Profondità:** strategy-only (documento di prezzo, nessun codice da costruire). Righe a livello di capacità, con
"chi deve verificare".

**Limiti dichiarati (Keep the stated limits):** 0 €, niente AWS, niente contatti (riga 5); prezzo = decisione di Mirko;
regola "pilot a prezzo fisso, poi percentuale del risparmio verificato"; ogni numero con programma e secondo modo.

### Decision ledger

| ID e owner | Contratto ed evidenza | Current | Proposed | Status | Approvazione esatta e portata |
|---|---|---|---|---|---|
| D1 (skill) | offerta `/office-hours`, nessun design doc | — | B skip | approved | deciso da Claude, da rivedere; solo questa offerta |
| D2 (sessione principale) | modo della revisione | — | HOLD SCOPE | approved | istruzione esplicita del lancio ("modo HOLD SCOPE") |
| D3 (skill) | learnings fra progetti | unset | A | approved, not persisted | deciso da Claude, da rivedere; scrittura vietata |
| R1 (Sez. 4/6) | righe 46-47, 203-207, 223-224, 258-259 | soglie a prezzo 0 come soglie di vendita | correzione R1 | approved, non applicata | deciso da Claude, da rivedere; solo testo e stampa delle soglie |
| R2 (Sez. 5) | righe 13, 36, 153, 178, 197, 213 | MISURATO su conti stimati | correzione R2 | approved, non applicata | deciso da Claude, da rivedere; solo etichette |
| R3 (Sez. 6) | righe 20-22 | secondo modo dichiarato su tutto | correzione R3 | approved, non applicata | deciso da Claude, da rivedere; awk o frase ristretta |
| R4 (Sez. 10) | righe 252-254; NUMERI 7-12, 80-83 | S oggi senza nota | correzione R4 | approved, non applicata | deciso da Claude, da rivedere; solo una nota |
| R5 (Sez. 5) | righe 73-74 | MISURATO | RIPORTATO | approved, non applicata | deciso da Claude, da rivedere |
| R6 (Sez. 1) | righe 33-34 | "Deciso da Claude" | "Proposta di Claude; decide Mirko" | approved, non applicata | deciso da Claude, da rivedere; solo parole |
| R7 (Sez. 4) | righe 145, 153 | stipendio senza livello | "senior/staff" scritto | approved, non applicata | deciso da Claude, da rivedere |
| R8 (Sez. 3) | HANDOFF riga 20 | push normale | chiedere a Mirko prima del push | **unresolved** | caso 2 di Autorizzazione: decide Mirko |
| P1 (Mirko) | prezzo 11/23/35 $/h, al minuto | proposta | — | **unresolved** | caso 3 di Autorizzazione: decide Mirko |
| OV (sessione principale) | revisore esterno | non installato | lanciato dalla sessione principale | **unresolved** | istruzione del lancio: non sostituirlo |

Le correzioni approvate non sono applicate: il vincolo del lancio vieta di modificare PREZZI.md. Le applica chi
riprende il documento, e poi ripassano da un revisore nuovo (`CLAUDE.md`).

### 0A. Premise challenge

- **Problema vero:** Mirko deve scegliere prezzo e unità (ora o minuto) prima della fase 6, e capire da quale numero
  dipende. Il documento risolve il problema direttamente, non un sostituto.
- **Costo di non fare niente:** si arriverebbe alla fase 6 senza una regola di prezzo; ma oggi non si vende nulla (S non
  misurato), quindi il costo è basso. Il valore vero del documento è dire **quale S serve per quale mercato**: lì sta
  R1.
- **Premessa debole:** il prezzo è fissato a S = 3 e w = 0,25, nessuno dei due misurato. Il documento lo dichiara e
  propone di misurare w nel pilot: corretto.

### 0B. Existing code leverage e reality rows

| Sotto-problema | Già esistente | Riuso |
|---|---|---|
| prezzi AWS | `lab/rtl-fpga/dati/prezzi.csv` (14/12) | sì, come controllo |
| velocità di Verilator | `lab/rtl-fpga/dati/parendi_tab3.csv` | sì |
| S di oggi | `NUMERI.md` §2, `soglia.py` | sì, ma con numeri superati (R4) |
| forma di vendita, commissioni | `COME-VENDERE.md` sez. 3.3, 6 | sì |
| finanziamenti dei clienti | `aziende-ai/ANALISI.md` | sì |

Premise table (righe principali; ricevuta = riga di PREZZI.md e fonte ricontrollata):

| Premessa | Ricevuta | Esito |
|---|---|---|
| f2.48xlarge 15,84 $/h in Virginia, 8 regioni | r. 58-67; CSV, Vantage, annuncio | verificata |
| niente riservate | r. 73 | finding R5 (misura non valida; Vantage ok) |
| AMI a ore arrotonda all'ora | r. 37 | verificata (pagina AWS) |
| commissione privata 3% | r. 136 | verificata |
| DRAGEN 30/45 $/h | r. 128 | verificata |
| costo ingegnere 108,22 $/h | r. 153 | verificata (fonti); finding R7 sul livello |
| debug 44% | r. 165 | verificata |
| Parendi 9,27 kHz a 28 thread | r. 175 | verificata |
| S oggi 1,94-3,54 | r. 252 | finding R4 |
| soglie 5,55 / 8,62 come soglie di vendita | r. 258 | finding R1 |
| Vendr, Metrics, Sina, ACL, Lotus, Builder Center, schede Siemens/Cadence/HyperAccel, 312 M$, 720 M$ | r. 91-111, 126-129, 227 | non ricontrollate |

unverified=10.

```
REALITY: premise-table finding 12 premesse principali controllate, 2 con rilievo (R1, R4), unverified=10 studi/prezzi/PREZZI.md:252
REALITY: already-done pass nessun commit su studi/prezzi oltre 8567e24 (git log locale; git fetch non eseguito: vincolo di sola lettura) studi/prezzi/PREZZI.md:1
REALITY: surface-check pass i 4 comandi di sez. 7 eseguiti, uscite identiche ai file salvati studi/prezzi/PREZZI.md:280
REALITY: binding-decisions finding gstack-decision-search vuoto; CLAUDE.md caso 3 contraddetto da "Deciso da Claude" (R6) studi/prezzi/PREZZI.md:33
REALITY: numbers finding numeri rifatti dai dati grezzi e giusti; soglie a prezzo 0 presentate come soglie di vendita (R1), etichette (R2), secondo modo parziale (R3) studi/prezzi/PREZZI.md:258
REALITY: deferred-asks pass nessuna issue; le 4 domande di Mirko hanno ciascuna una sezione (2, 3, 4, 5) studi/prezzi/PREZZI.md:3
REALITY: pr-count pass nessuna PR; nessun .gstack/ship-policy.json; revisione senza consegna di codice studi/prezzi/PREZZI.md:291
```

`gstack-plan-reality check --phase ceo studi/prezzi/gstack/01-plan-ceo-review.md` →
`PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=10 verdict=complete`.

### 0C. Dream state

```
  OGGI                              QUESTO DOCUMENTO                     TRA 12 MESI
  nessun prezzo, nessuna   --->     regola: quota del netto a S=3,  ---> prezzo al minuto con S e w misurati
  regola, S stimato                 w=0,25; 11/23/35 $/h; al minuto;      nel pilot; soglie di S per mercato
                                    S e w come numeri chiave              (test aspettati / regressioni) note
```

Il documento va verso l'ideale. Manca solo la tabella corretta "S che serve per ogni mercato al prezzo scelto" (R1).
Nessuna scelta di approccio aperta: 0D non serve per l'approccio.

### 0D. Alternatives

Nessuna scelta di approccio obbligatoria (HOLD, documento coerente). Ogni rilievo è passato dalla procedura 0D come
"Plan decision" con due opzioni (A applica la correzione, B lascia com'è); raccomandata A per tutti tranne R8 (caso 2,
decide Mirko). Le opzioni differiscono per tipo, nessun punteggio di completezza. Scelte: vedi ledger.

### 0E. Mode selection

`gstack-ceo-mode-handoff "HOLD SCOPE" --decisions "..."` → output:

`Mode: HOLD SCOPE; approved decisions: D1-office-hours=B (deciso da Claude, da rivedere); D2-mode=HOLD SCOPE (istruzione esplicita della sessione principale).`

Applicazione: nessuna espansione; si cercano errori, casi limite e verifiche dentro le quattro domande di Mirko.
Provenienza: scelta esplicita della sessione principale, nessuna domanda posta. No new approach decision was needed.

### 0G. HOLD SCOPE

1. Complessità: 1 documento, 4 programmi, 1 file di ingressi: sotto le soglie (8 file, 2 servizi).
2. Minimo per l'obiettivo: le correzioni R1-R7 sono tutte di testo, etichette o due stampe in più; nessuna aggiunta
   di ambito.
3. Invarianti: "ogni numero con programma e secondo modo" (R3), "prezzo = decisione di Mirko" (R6), etichette (R2,
   R5). Le riparazioni per rispettarle sono in ambito.

Nessun rinvio proposto (nessun elemento da spostare in TODOS.md).

### 0I. Temporal interrogation (chi applica le correzioni)

```
  ORA 1:    leggere questo rapporto; aggiungere a valore.py la stampa delle soglie w=0 e regressione per i 3 prezzi
  ORE 2-3:  rifarle in per_test.awk per bisezione; correggere righe 47, 224, 258-259 e la tabella 4.1 (R1)
  ORE 4-5:  etichette (R2, R5), frase del secondo modo (R3), nota su NUMERI (R4), parole R6 e R7
  ORE 6+:   rieseguire i 4 comandi di sez. 7, diff delle uscite, revisore nuovo
```

Sforzo: squadra umana circa mezza giornata; CC + gstack circa 30-45 minuti. Nessun blocco di fattibilità.

## Review Sections

**Current scope:** modo HOLD SCOPE (D2, istruzione esplicita); D1 approvato; nessuna espansione; R1-R7 approvati
(deciso da Claude, da rivedere) e non applicati per vincolo; R8, P1, OV aperti.

### Section 1: Architecture Review (struttura del modello di prezzo)

```
  dati/ingressi.csv ──┬─> valore.py ──> uscita_valore.txt ──> PREZZI.md sez. 1, 3.3, 4, 5
  (listino AWS,       │      (formula chiusa)
   Parendi, Olix,     └─> per_test.awk ──> uscita_per_test.txt ──> confronto "uguale"
   BCE, gov.uk,              (bisezione per test)
   NUMERI.md)
  dati/aws-f2-*.csv ──┬─> prezzi_f2.py ──> uscita_prezzi_f2.txt ──> sez. 2.1
                      └─> prezzi_f2.awk ─> uscita_prezzi_f2_awk.txt
  NUMERI.md (VCPL) ──> ingressi.csv ──> S oggi (solo valore.py)  <── R3, R4
```

Punto singolo di guasto: `ingressi.csv` (un numero sbagliato passa in tutti e due i modi, perché entrambi lo leggono);
il secondo modo controlla l'aritmetica, non gli ingressi. Gli ingressi sono stati ricontrollati sulle fonti (sopra).
Rischio di scala: nessuno. Rollback: le correzioni sono testo, si annullano con git. Valore del documento: lo usa Mirko
per la decisione P1. Rilievo: R6 (decisione). 1 problema.

### Section 2: Error & Rescue Map (capacità)

```
  CAPACITÀ                    | COSA PUÒ ANDARE STORTO                 | EFFETTO
  ----------------------------|----------------------------------------|--------------------------------
  prezzo fisso a S=3          | S misurato < 2,2                       | il medio non regge (riga 272)
  prezzo fisso a w=0,25       | w misurato 0,1                         | a S=3 il cliente perde 8,63 $/h
  vendita alle regressioni    | S tra 8,6 e 21                         | cliente perde col prezzo medio (R1)
  misura a consumo            | Marketplace la rifiuta                 | piano B a ore (riga 276)
  stipendio di riferimento    | ingegneri non senior                   | prezzi 3/6/10 (R7)
  ----------------------------|----------------------------------------|--------------------------------
  GUASTO                      | GESTITO? | RIMEDIO NEL DOCUMENTO        | CHI VERIFICA
  S basso                     | Sì       | prezzo basso, catena fase 2-3| fase 2-4 (S misurato)
  w basso                     | Sì       | quota del netto misurato     | pilot
  regressione a S<21          | No ← GAP | —                            | R1: correggere le soglie
  consumo rifiutato           | Sì       | prodotto a ore               | lettura regole prima fase 6
  stipendio                   | Parziale | riga Payscale                | R7
```

1 GAP (R1).

### Section 3: Security & Threat Model

Nessun codice, nessun endpoint. Danno concreto trovato: pubblicazione della posizione di trattativa in un repo
pubblico (R8): probabilità media (push normale autorizzato), impatto medio, non mitigato nel documento. 1 problema, 0
High.

### Section 4: Data Flow & Interaction Edge Cases

```
  ingressi ──> V(S,w) ──> pmax = V − F2 ──> prezzo = quota × pmax(3; 0,25) ──> incasso = p × 0,97 × ore × macchine
     │             │            │                     │
  w=0 ─────> pmax<0 sotto S 5,55 (gestito, colonna w=0 in 3.3)
  prezzo>0 e w=0 ──> soglie 9,40/13,60/17,80 calcolate ma NON riportate (R1)
  regressione ─────> soglie 14,60/21,13/27,65 mai calcolate (R1)
  S=1,9 ──> pmax 13,94 < 23 (gestito, riga 255)
  regione cara (Tokyo) ──> 41,29 > 23 (gestito)
```

Casi limite mappati: 6; non gestiti: 1 (R1, in due varianti). Nessuna asincronia.

### Section 5: Code (e etichette) Quality Review

Programmi chiari, con "cosa conta" in testa, ingressi con fonte. Problemi: etichette (R2, R5). `valore.py` stampa le
soglie w = 0 ma il documento non le usa (R1). Nessuna funzione oltre 5 rami. 2 problemi.

### Section 6: Test Review (secondo modo)

```
  NUMERO                         | PRIMO MODO   | SECONDO MODO  | ESITO
  tabella prezzo massimo         | valore.py    | per_test.awk  | uguale
  tre prezzi, incasso 2.000 h    | valore.py    | per_test.awk  | uguale
  pareggi 5,55 e 8,62            | valore.py    | per_test.awk  | uguale
  S minimo (tab. 4.1)            | valore.py    | —  ← GAP      | rifatto a mano qui: giusto
  S oggi da VCPL                 | valore.py    | —  ← GAP      | rifatto a mano qui: giusto
  Tokyo, SP, DRAGEN, lato cliente, tetto 8.760 h | valore.py | — ← GAP | rifatti a mano: giusti
  prezzi f2 8 regioni            | prezzi_f2.py | prezzi_f2.awk | uguale
```

Assertion check: "il cliente non perde col prezzo p a S, w" rifiuta S sotto la soglia; no_claim = velocità vera e w
vero (scenari, non misure). Gap: R3.

### Section 7: Performance Review

Non applicabile a un documento; l'unico "carico" è il numero di ore: 2.000 per macchina è STIMATO e dichiarato. No
issues found.

### Section 8: Observability (come si saprà se il prezzo funziona)

Il documento ha la misura giusta: w dai registri della CI del cliente nel pilot (riga 168) e S misurato in fase 4.
Manca nel documento la metrica per il mercato delle regressioni (quota di ore notturne a w = 0): dipende da R1, non è
un gap separato. No issues found oltre R1.

### Section 9: Deployment & Rollout (vendita)

Ordine: pilot a prezzo fisso → misura di S e w → prezzo al minuto con offerta privata; piano B a ore se la misura a
consumo è rifiutata; prova gratis nel nostro conto (sez. 4.3). Rischio: il prodotto a consumo non si può convertire
in prodotto a ore dopo ("Products with the AWS Marketplace Metering Service can't be converted to other pricing
models", [pagina AWS](https://docs.aws.amazon.com/marketplace/latest/userguide/custom-metering-pricing-ami-products.html)):
il piano B di riga 276 deve essere un prodotto nuovo, non un cambio. Il documento non dice il contrario, quindi non è un
errore: 1 rischio annotato.

### Section 10: Long-Term Trajectory

Reversibilità 5/5 (documento e prezzi rifatti con una riga di `ingressi.csv`). Debito: numeri di S superati (R4),
secondo modo parziale (R3). 2 elementi di debito.

### Section 11: Design & UX Review

SKIPPED (no UI scope).

## Outside Voice

Preflight eseguito: `CODEX_MODE: not_installed` (`command -v codex` → non trovato; `codex_reviews` non disattivato).
"Running the outside voice automatically (standard step). Disable: `gstack-config set codex_reviews disabled`."
La skill passerebbe al Native fallback (sottoagente Plan con timer di 5 minuti). **Non l'ho lanciato**: il lancio dice
"il revisore esterno lo lancia la sessione principale", e in questa istanza non c'è lo strumento Agent.
Outside voice unavailable: Codex non installato; Plan agent non offerto in questa istanza. Fix: la sessione principale
lancia un'istanza di Claude nuova con solo i file e la domanda (`CLAUDE.md`). (OUTSIDE_VOICE_UNAVAILABLE)
Record non scritto (vincolo), campi: `{"skill":"codex-plan-review","status":"unavailable","source":"none","host":"claude","outside_provider":"codex","outside_status":"unavailable","unavailable_reason":"codex not installed; external reviewer launched by parent session","phase":"plan-review","commit":"8567e24"}` — not persisted.

## Resolve remaining TODO choices

HOLD SCOPE: nessun TODO proposto (nessun gap da rinviare; tutte le correzioni sono piccole e in ambito). TODOS.md non
esiste e non è stato creato.

## Approval readiness

Righe controllate: D1 (deciso da Claude), D2 (istruzione del lancio), D3 (deciso da Claude, not persisted), R1-R7
(deciso da Claude, da rivedere; non applicate per vincolo). Fuori dal lavoro accettato: R8, P1, OV (aperti).
`Approval readiness: PASS` (D1, D2, D3, R1, R2, R3, R4, R5, R6, R7).

## Required Outputs

### Review facts

Modo HOLD SCOPE; 8 rilievi (0 CRITICO, 1 ALTO, 3 MEDIO, 4 BASSO); 1 critical gap nel registro dei guasti (R1); 3
decisioni aperte (R8, P1, OV); outside voice non disponibile. Stato: `issues_open`.

### NOT in scope

- Rinviati: nessuno.
- Scartati: nessuno. (HOLD SCOPE: nessuna espansione proposta.)

### What already exists

`lab/rtl-fpga/dati/prezzi.csv`, `parendi_tab3.csv`, `NUMERI.md` + `soglia.py`, `COME-VENDERE.md`, `ANALISI.md`: tutti
riusati dal documento.

### Dream state delta

Con R1 corretto il documento dà a Mirko il prezzo e la mappa "S che serve per ogni mercato". Mancano solo S e w
misurati (fase 4 e pilot), fuori da questo documento.

### Error & Rescue Registry (capacità)

| Capacità | Guasto | Effetto sul cliente | Rimedio noto | Chi verifica |
|---|---|---|---|---|
| prezzo a S = 3 | S < 2,2 | perde col prezzo medio | prezzo basso; catena fase 2-3 | fase 2-4 |
| prezzo a w = 0,25 | w più basso | perde se il prezzo non si rifà | quota rifatta dopo il pilot | pilot |
| vendita alle regressioni | S < 21,13 col medio | perde | **nessuno scritto** (R1) | chi corregge PREZZI.md |
| misura a consumo | rifiutata | nessuna vendita al minuto | prodotto a ore nuovo | lettura regole prima fase 6 |
| stipendio | ingegneri non senior | prezzo troppo alto | riga Payscale | R7 |

### Failure Modes Registry

```
  CAPACITÀ            | GUASTO               | RIMEDIO? | VERIFICA? | COSA VEDE IL CLIENTE | SCRITTO?
  --------------------|----------------------|----------|-----------|----------------------|---------
  prezzo a S=3        | S basso              | Sì       | fase 4    | prezzo più basso     | Sì
  prezzo a w=0,25     | w basso              | Sì       | pilot     | prezzo rifatto       | Sì
  regressioni         | S tra 8,6 e 21       | No       | No        | perdita silenziosa   | No  ← CRITICAL GAP (R1)
  misura a consumo    | rifiutata            | Sì       | fase 6    | prezzo a ore         | Sì
  stipendio           | non senior           | Parziale | No        | prezzo alto          | Parziale
```

5 righe, 1 CRITICAL GAP (è il rilievo R1, voto ALTO: tocca la risposta 4 e un mercato futuro, non un conto già usato
per incassare).

### Scope Expansion Decisions

Non applicabile (HOLD SCOPE).

### Diagrams

1. Architettura: Section 1. 2. Flusso dei dati con percorsi d'ombra: Section 4. 3. Stati del prezzo:

```
  PROPOSTA (S=3, w=0,25) --sì di Mirko--> PILOT A PREZZO FISSO --S, w misurati--> PREZZO AL MINUTO (stessa quota)
        |                                        |
        +--no--> RIVISTA                         +--consumo rifiutato--> PRODOTTO A ORE NUOVO (non conversione)
  vietato: PROPOSTA -> PREZZO AL MINUTO senza pilot (S e w non misurati)
```

4. Flusso dei guasti: Section 2. 5. Sequenza di messa in vendita e 6. ritorno indietro:

```
  scheda privata ─> AMI+AFI ─> misura a consumo (record ogni ora, unità "Units" = minuti) ─> offerta privata 3%
       └─ se rifiutata: nuovo prodotto a ore (arrotonda all'ora) ─> offerta privata 3%
```

### Stale Diagram Audit

PREZZI.md non ha diagrammi; `COME-VENDERE.md` sez. 2 (schema del conto del cliente): ancora valido.

## Implementation Tasks

`gstack-tasks prior --phase ceo-review` → `PRIOR_TASKS: none`.

- [ ] **T1 (P1, umano: ~2h / CC: ~15min)** — PREZZI.md, valore.py, per_test.awk — soglie col prezzo per w = 0 e regressione
  - Surfaced by: Section 2/4 — R1
  - Files: `studi/prezzi/PREZZI.md`, `studi/prezzi/calcoli/valore.py`, `studi/prezzi/calcoli/per_test.awk`
  - Verify: le due uscite danno 9,40/13,60/17,80 e 14,60/21,13/27,65; righe 47, 224, 258-259 corrette
- [ ] **T2 (P2, umano: ~30min / CC: ~5min)** — PREZZI.md — etichette MISURATO/STIMATO coerenti (R2, R5)
  - Files: `studi/prezzi/PREZZI.md`
  - Verify: `grep -n MISURATO PREZZI.md` mostra solo letture o conti da soli ingressi MISURATI/RIPORTATI
- [ ] **T3 (P2, umano: ~1h / CC: ~10min)** — per_test.awk — secondo modo per S minimo, S da VCPL, Tokyo, SP, lato cliente, tetto (R3)
  - Files: `studi/prezzi/calcoli/per_test.awk`, `studi/prezzi/calcoli/uscita_per_test.txt`, `studi/prezzi/PREZZI.md`
  - Verify: stessi numeri di `uscita_valore.txt`
- [ ] **T4 (P2, umano: ~15min / CC: ~3min)** — PREZZI.md — nota sui VCPL superati e sul prerequisito del compilatore (R4)
  - Verify: la nota cita `NUMERI.md` righe 7-12 e 80-83
- [ ] **T5 (P3, umano: ~10min / CC: ~2min)** — PREZZI.md — parole di R6 e R7
  - Verify: righe 33 e 145 corrette
- [ ] **T6 (P1, decisione di Mirko)** — chiedere se PREZZI.md va nel repo pubblico prima del push (R8)

JSONL dei compiti: non scritto (vincolo) — not persisted.

### Completion Summary

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | albero pulito, commit 8567e24 solo locale,  |
  |                      | nessun design doc, nessun TODOS.md          |
  | Step 0               | HOLD (esplicito); D1 skip office-hours      |
  | Section 1  (Arch)    | 1 issues found (R6)                         |
  | Section 2  (Errors)  | 5 error paths mapped, 1 GAPS (R1)           |
  | Section 3  (Security)| 1 issues found, 0 High severity (R8)        |
  | Section 4  (Data/UX) | 6 edge cases mapped, 1 unhandled (R1)       |
  | Section 5  (Quality) | 2 issues found (R2, R5)                     |
  | Section 6  (Tests)   | Diagram produced, 1 gaps (R3)               |
  | Section 7  (Perf)    | 0 issues found                              |
  | Section 8  (Observ)  | 0 gaps found (oltre R1)                     |
  | Section 9  (Deploy)  | 1 risks flagged (consumo non convertibile)  |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2 (R3, R4)  |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (0 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 5 rows, 1 CRITICAL GAPS                     |
  | Failure modes        | 5 total, 1 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted                      |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (not installed)          |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 6 (arch, data flow, state, error, deploy,   |
  |                      | rollback)                                   |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 3 (listed below)                            |
  | Reality rows         | 7/7 rows (PLAN_REALITY sotto), 10 unverified|
  +====================================================================+
```

### Unresolved Decisions

- R8: pubblicare o no PREZZI.md nel repo pubblico (decide Mirko).
- P1: il prezzo (decide Mirko).
- OV: revisore esterno (lo lancia la sessione principale).

## Review Log (not persisted)

Scritture vietate dal lancio. Campi che sarebbero stati scritti:
`{"skill":"plan-ceo-review","timestamp":"2026-12-17T16:05:00Z","status":"issues_open","unresolved":3,"critical_gaps":1,"mode":"HOLD_SCOPE","scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"8567e24"}`
e `{"decision":"CEO review (HOLD_SCOPE): held scope","rationale":"1 ALTO, 3 MEDIO, 4 BASSO; soglie a prezzo 0 da correggere","scope":"branch","source":"skill","confidence":8}`.
Learning che sarebbe stato registrato (not persisted): tipo `pitfall`, chiave `soglia-prezzo-zero`, "una soglia di
pareggio a prezzo 0 non è una soglia di vendita: ricalcolare con il prezzo proposto", confidenza 8, fonte observed.

## Review Readiness Dashboard

`gstack-review-read` → `NO_REVIEWS`, `skip_eng_review: false`, HEAD 8567e24, albero pulito.

```
+====================================================================+
|                    REVIEW READINESS DASHBOARD                       |
+====================================================================+
| Review          | Runs | Last Run            | Status    | Required |
|-----------------|------|---------------------|-----------|----------|
| Eng Review      |  0   | —                   | —         | YES      |
| CEO Review      |  1   | 2026-12-17 16:05    | ISSUES OPEN (non registrato) | no |
| Design Review   |  0   | —                   | —         | no       |
| Adversarial     |  0   | —                   | —         | no       |
| Outside Voice   |  0   | —                   | unavailable (non registrato) | no |
+--------------------------------------------------------------------+
| VERDICT: NOT CLEARED — eng review mancante; CEO review con rilievi |
+====================================================================+
```

## Next Steps — Review Chaining

Opzioni installate applicabili: A) `/plan-eng-review` (gate richiesto). Design review: niente UI. Meno di 2 opzioni:
nessuna domanda. Per `CLAUDE.md` questo documento è "calcoli/analisi" e passa anche da `review` sui file prodotti; lo
decide la sessione principale.

## Fine della skill

- EXIT PLAN MODE GATE: rapporto scritto in questo file (destinazione richiesta dal lancio); review log, telemetria,
  learnings e cache del brain non scritti per vincolo: **Pass with log-only gaps** (campi sopra, not persisted).
  Plan mode non attivo (`GSTACK_PLAN_MODE: inactive`): nessun ExitPlanMode.
- Brain cache refresh e `gstack-skill-end` (telemetria `OUTCOME=success`): non eseguiti, scrivono in `~/.gstack`
  (vincolo). Campi: `--skill plan-ceo-review --outcome success --session-id 501-1797523007-c5f61434 --tel-start
  1797523007 --used-browse no` — not persisted.
- Stato: DONE_WITH_CONCERNS (revisore esterno da lanciare; correzioni non applicate per vincolo).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (non registrato) | ISSUES OPEN | mode: HOLD_SCOPE, 1 critical gaps; 8 rilievi (0 CRITICO, 1 ALTO, 3 MEDIO, 4 BASSO) |
| Outside Review | codex (non installato) | Independent 2nd opinion | 0 | unavailable | Codex non installato; nessuna revisione esterna completata |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; native fallback non lanciato per istruzione
  del lancio); no completed external review. La sessione principale lancia il revisore esterno.
- **CROSS-MODEL:** nessuno (nessuna revisione esterna completata).
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- R8: pubblicare o no PREZZI.md nel repo pubblico prima del push (decide Mirko, Autorizzazione punto 2).
- P1: scelta del prezzo 11 / 23 / 35 $/h al minuto (decide Mirko, Autorizzazione punto 3).
- OV: revisore esterno non lanciato (lo lancia la sessione principale).
