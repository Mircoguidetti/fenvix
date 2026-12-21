# Fase 3a: revisione dei risultati della corsa del 21/12/2026 (giro 1)

- **Skill:** gstack `review` (v1.111.7.0, `~/.claude/skills/gstack/review/SKILL.md`), modalità "full review" con
  `--all-specialists`, applicata a mano da una sola istanza di Claude (vedi "Come è stata seguita la skill").
- **Commit rivisto:** `36aca047` (merge; i file bersaglio sono quelli del commit `75dcc3da`, base `09eae6da`).
  Bersaglio: `lab/rtl-fpga/fase3a/RISULTATI.md` e `lab/rtl-fpga/fase3a/risultati/corsa-21-12.txt`
  (più le 5 righe aggiunte alla sezione 11 di `docs/rtl-fpga/fase3a/PIANO-3a.md`).
- **Conteggio per voto:** CRITICO 0, ALTO 1, MEDIO 1, BASSO 9. **Esito del giro: NON PULITO** (1 ALTO provato).
- Prove fatte solo in `/tmp/ris-review/`. Nessun file del repository cambiato tranne questo rapporto.
  `docs/rtl-fpga/fase3a/gstack/` non letto (c'è un file non tracciato `08b-revisore-esterno-risultati.md` di un'altra
  istanza: non aperto). gstack non ha creato `.gstack/` nel repository (controllato con `ls -la .gstack`: non esiste).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** il file grezzo è identico, riga per riga, alle 49 righe FNX incollate da Mirco (`diff`: nessuna
  differenza); ogni numero di `RISULTATI.md` rifatto in tre modi (`otto.py`, `otto.awk`, e un conto scritto da capo,
  `/tmp/ris-review/rifai.py`); la formula, gli intervalli e i dati di ingresso erano nel repository prima della corsa
  (`PIANO-3a.md` al commit `aa854065` delle 15:04, `otto.py`/`otto.awk`/`taratura.txt`/`dati.txt` al `d5f04c65` delle
  14:41; corsa alle 15:10); il ciclo da 4 ns controllato con l'orologio dell'host; il costo; il codice che produce ogni
  riga (`misura.c`, `sulla_macchina.sh`).
- **NON verificato:** l'ora di terminazione della macchina (non è nelle righe); la barriera ad attesa attiva sulla
  f2.6xlarge (misurata solo su questa macchina, 4 vCPU Xeon); niente sulla F2 si può rifare da qui.

## Rilievi provati

### ALTO

**A1. Riga 74-75: "Il modo con l'host non sta nel ciclo da 35,96 µs ... La barriera dell'host da 22,8 µs (M8) lo
esclude da sola."** La conclusione dice più dei dati.
- Prova 1 (codice): M8 misura solo `pthread_barrier_wait` (`misura/misura.c` r. 354-360), cioè una barriera che
  addormenta i thread (futex). La riga 40 della tabella lo dice, la conclusione no.
- Prova 2 (misura, `/tmp/ris-review/barr/b.c`, 100.000 barriere, 4 thread fissati, questa macchina, 6 corse in due
  serie): `pthread_barrier` 26.435-31.575 ns per barriera, barriera ad attesa attiva 682-1.127 ns: **25-45 volte meno**.
  Evidenza gstack: capture 005 in `/tmp/ris-review/qa/.qa-evidence/005/`.
- Prova 3 (conto, `rifai.py`, stessa formula di `otto.py`): con M8 = 1 µs (STIMATO, ordine di grandezza della prova 2)
  il modo con l'host via BAR4 dà t_x **12,05-34,04 µs** invece di 33,85-55,84; margini k 96 a 250 MHz **0,09-1,16**,
  a 375 MHz 0,14-1,75; k 80 a 250 MHz 0,08-0,98. Nel caso leggero il modo con l'host arriva all'obiettivo. Via XDMA
  resta fuori (35,85-49,86 µs, margine al più 0,01): lì domina la chiamata al driver (26,4 µs), non la barriera.
- Perché ALTO: la frase chiude come "escluso" il piano B del disegno (il modo con l'host) con una misura che vale solo
  per un modo di fare la barriera; la regola del progetto è non dire più dei dati e non chiudere alternative senza
  dati verificati.
- **Correzione:** "Con la barriera `pthread` misurata (22,8 µs) il modo con l'host non sta nel ciclo. Con una barriera
  ad attesa attiva (non misurata sulla F2; su questa macchina 0,7-1,1 µs con 4 thread) il modo via BAR4 starebbe nel
  caso leggero (t_x circa 12 µs, margine fino a 1,16 a 250 MHz con k 96, STIMATO) e non nel pesante (34 µs); via XDMA
  no in ogni caso. Il disegno resta PCIM diretto, come nel piano; per tenere aperto il modo con l'host serve misurare
  sulla F2 una barriera ad attesa attiva (M8 bis, gratis da scrivere, va nella prossima corsa)." Nella riga 40 della
  tabella: "`pthread_barrier` (i thread dormono)".

### MEDIO

**M1. Riga 60-61: "il valore stimato sta fra i due (5,7 nel caso leggero, 13,9 nel pesante)".** 13,9 non sta fra 2 e
10: è sopra il punto pessimista della fase 2 di 3,9 µs. Prova (conto): 13,92 > 10; con 10 µs la fase 2 dava margini
1,07-1,26 a 250 MHz (`PIANO-3a.md` sez. 5; rifatti: 250 × (35,958 − 10) / 6.084 = 1,067 e / 5.135 = 1,264), con
13,92 µs vengono 0,91-1,07. Il caso pesante è quindi peggiore del caso peggiore della fase 2, e la frase lo nasconde.
**Correzione:** "Il caso leggero (5,7 µs) sta fra i due punti della fase 2; il caso pesante (13,9 µs) supera di 3,9 µs
il punto pessimista (10 µs), e infatti a 250 MHz i margini scendono da 1,07-1,26 a 0,91-1,07."

### BASSO

**B1. Riga 9: "tutte e quattro le chiamate di misura con `errori=0`".** Sono tre. Prova: nel file grezzo ci sono tre
`INIZIO_MISURA` (r. 12, 18, 48) e tre `FINE_MISURA|errori=0` (r. 17, 44, 51); `sulla_macchina.sh` fa tre chiamate
(`--solo M8,M6`, `--solo M5,M1,M2,M3,M4`, `--solo M7`) e `misura.c` r. 402 lo scrive ("tre chiamate").
Correzione: "tutte e tre".

**B2. Riga 14-15: "ogni latenza è la mediana di 10.000 campioni (M5, M6: 2.000) e p99 è vicino a p50".** Prova (righe
grezze e codice): M6 a 4 KB ha n=200 (r. 15); M7 ha 200 campioni a 64 B e 4 KB e 20 a 64 KB e 1 MiB (`misura.c`
r. 336); M8 è una media su 100.000 barriere, non una mediana (`misura.c` r. 373). p99/p50: M1 1,01, ma M2 1,18, M5 1,18,
M6 64 B 1,73, M6 4 KB 2,17. Correzione: "M1, M2: mediana di 10.000 campioni; M5 e M6 64 B: 2.000; M6 4 KB e M7 64 B -
4 KB: 200; M7 64 KB - 1 MiB: 20; M8: media su 100.000 barriere. p99 è vicino a p50 per M1 (+1 %); M2 e M5 +18 %; M6
+73 % e +117 %."

**B3. Riga 55: "da 57,7 a 71,7 µs" (XDMA).** Il valore basso è 57,649 µs (`rifai.py`; `otto.py` stampa 57,65): a una
cifra è **57,6**. Doppio arrotondamento. Correzione: "da 57,6 a 71,7 µs".

**B4. Riga 71-73: "Il caso pesante viene da tre ipotesi prudenti tutte insieme".** Sono quattro: nel caso pesante
l'attesa delle bandierine è anche al suo massimo, 2 letture (2 × L_r, `otto.py` r. 131; piano sez. 5, α = 0 e "fra 1 e
2 letture"). Prova (conto): con 1 lettura il caso pesante è 1,5 × (2.712,5 + 1.152 + 3.996,4) + 404 = 12.195 ns =
12,20 µs: quell'ipotesi pesa da sola 1,73 µs dei 2,30 µs che mancano per il margine 1 (k 80, 250 MHz). Correzione:
aggiungere "l'attesa delle bandierine al suo massimo (2 letture da 64 B, 1,73 µs nel caso pesante)".

**B5. Riga 20-21: "tutto il lavoro sulla macchina ... è durato circa 1 min (riga `FNX|FINE|1min`)".** `minuti()` è
la parte intera dei minuti (`sulla_macchina.sh` r. 19: `( (date +%s) - T0 ) / 60`): "1min" vuol dire fra 60 e 119 s.
Correzione: "fra 1 e 2 min".

**B6. Riga 24: "la differenza è l'attesa di `raccogli.sh`, che è stata più corta del previsto".** Prova (conto): il
caso tipico da 60 min di `costo.py` (r. 11-12) è avvio 5 + strumenti e driver 15 + immagine 2 + misure 10 + attesa e
margine 28. Nella corsa: avvio 55 s (15:10:32 → `INIZIO` 15:11:27), lavoro 1-2 min (B5), quindi lavoro finito entro
circa 3 min dall'accensione invece di 32 (−29 min); attesa fino alle 15:35 circa 21-22 min invece di 28 (−6 min). La
differenza di 35 min viene per 29 min dal lavoro più veloce, non dall'attesa. Correzione: "la differenza viene quasi
tutta dal lavoro sulla macchina (1-2 min invece dei 32 previsti); l'attesa di `raccogli.sh` è stata di circa 22 min".

**B7. Riga 79: "(fase 4 del piano v4)".** Nel piano v4 la misura su f2.48xlarge con la quota F a 192 vCPU è nella
fase 3a (`docs/rtl-fpga/PIANO-v4.md` r. 337-347: "Misura sulla f2.48xlarge (4 h) ... serve la quota F a 192 vCPU") e il
passaggio fra i socket "si misura prima della fase 4 con la quota piena" (r. 199-201). `PIANO-3a.md` r. 188 dice invece
"nella fase 4": le due fonti non coincidono. Correzione: "(fase 3a del piano v4, r. 347, prima della fase 4)".

**B8. Riga 62: margini "da `otto.py`" fatti in un modo solo.** La regola del progetto chiede ogni calcolo rifatto in un
secondo modo indipendente; `otto.awk` calcola solo i t_x (nessuna riga con VCPL o margini: `grep -i 'vcpl\|margin'
conto/otto.awk` non trova niente) e `prova_otto.sh` non prova i margini. I numeri sono giusti: rifatti da capo in
`rifai.py` (k 96: 1,0728-1,4727 e 1,6092-2,2091; k 80: 0,9054-1,2430 e 1,3582-1,8645). Correzione: aggiungere i
margini a `otto.awk` (o scrivere nel file dei risultati che il secondo modo dei margini è questa revisione).

**B9. Etichette.** (a) Riga 58: il budget di 14,68 µs è "RIPORTATO", ma nella fonte è STIMATO (`docs/rtl-fpga/
PIANO-v3.md` r. 57: "allo scambio restano 14,68 µs (STIMATO)"): scrivere "STIMATO nel piano v3". (b) Tabella dei
margini (r. 64-67): VCPL 5.135 e 6.084 (MISURATO nella fase 2, `fase2/numeri/dati.txt` r. 10-11), ciclo di 35,96 µs
(dall'obiettivo 27.810 Hz, RIPORTATO, `dati.txt` r. 3) e i clock 250 e 375 MHz (ipotesi della fase 2,
`fase2/numeri/soglia.py` r. 18) sono senza etichetta: aggiungerle sotto la tabella.

## Confermati (numero per numero, contro le righe grezze)

Conti in `/tmp/ris-review/rifai.py` (terzo modo, scritto da capo dal file grezzo) e con `otto.py` e `otto.awk`.

- Righe grezze = incollate da Mirco: 49 su 49, identiche (`diff`). Header: commit `fb19a1f2`, `INIZIO` 15:11:27Z.
- Ciclo da 4 ns: confermato **dall'orologio dell'host**, che è indipendente. Per M3 (7 punti, senza il 32-cresce che ha
  27 µs di rumore dell'host) `ns_host = 5.825 ns + 3,998 ns × cicli`. Con 125 MHz (8 ns) M3 a 1 volo durerebbe
  1,706 ms, più dei 0,858 ms visti dall'host: impossibile.
- M1: 288 cicli = 1,152 µs, p99 291 = 1,164 µs, 4 KB 416 = 1,664 µs. M2: 343 = 1,372 µs, p99 404 = 1,616 µs, 4 KB
  614 = 2,456 µs. L_w = (343 − 288 − 3) × 4 = 208 ns, b(1) = 3 da `taratura.txt` (MISURATO sul modello, scritto). M2 −
  M1 = 55 cicli ≥ 3: nessun avviso, giusto.
- M3: GB/s rifatti dai cicli (512 × 4.096 B / (cicli × 4 ns)): 2,458/2,462, 9,636/9,738, 12,591/12,596,
  12,580/12,596: tornano con le righe; "fisso e cresce uguali (±0,1)" giusto (9,64-9,74 è il caso limite).
- M4: 14,308 GB/s nei due indirizzi. Nota, non errore: è la banda di emissione (`wr_timer`, come dice il piano); con
  l'orologio dell'host e le conferme dentro viene 14,1 GB/s tolti i 5,8 µs fissi; nel caso pesante cambierebbe t_x di
  circa 0,05 µs.
- M5 1,61 µs; M6 1,92 / 3,26 µs, 4.096 / 3.260 = 1,256 GB/s, OCL 0,97 µs, massimo 601.663.707 ns = 0,60 s; M7 26,36 /
  26,09 / 32,88 / 36,06 / 140,7 / 150,6 µs, 65.536 / 32.880 = 1,99 GB/s; M8 22.801 ns, 8 thread fissati sui vCPU 0-7
  (`misura.c` r. 358).
- M9: 2 thread × 12 core × 1 socket = 24 vCPU, `cpu=0-23`, 1 nodo NUMA, AMD EPYC 7R13.
- R6: `misura.c` r. 401 stampa `FNX|AVVISO` se 0x14 alla partenza non è 31; nessun `AVVISO` nelle righe: giusto.
  "Nessun contatore di errore è salito": `misura.c` r. 143-146 dà ERRORE se salgono, e non ce ne sono: giusto.
  `contatore_shell` = `pcim-read-count`/`pcim-write-count` della shell (`piattaforma_vera.c` r. 97-98): 32.768 =
  512 × 64, "conta a 64 B" coerente.
- PCIM diretto: scrittura 35.840 / 14,31 + 208 = 2.712,5 ns; attesa 1.152-2.304 ns; lettura 1.843,8-3.996,4 ns;
  t_x **5,708-13,924 µs** (otto.py, otto.awk e rifai.py uguali). Formula come in `PIANO-3a.md` sez. 5 (B_w il più
  lento dei due M4, B_r M3 32 cresce, L_r = M1, k e Δ_s sugli estremi giusti).
- Con l'host: BAR4 33,853-55,845 µs; XDMA 57,649-71,661 µs (vedi B3).
- Margini (definizione della fase 2 rifatta: 250 × (35,96 − 2) / 5.135 = 1,65 e gli altri punti della fase 2 tornano):
  tutti i numeri della tabella giusti; "margine 1 a t_x 11,62 µs" e "2,3 µs in meno" giusti (35,958 − 24,336 =
  11,622; 13,924 − 11,622 = 2,301). "13,92 < 14,68" giusto.
- Costo: 25 min × (1,98 + 120 × 0,08 / 730 + 0,005) $/h = 0,833 $ = 0,94 € con IVA (`costo.py`), etichetta STIMATO
  giusta.
- Etichette MISURATO (tabella M1-M9), STIMATO (t_x, k, Δ_s, costo), RIPORTATO (byte per ciclo della fase 2): giuste,
  tranne B9.
- Nessun "preregistrazione insieme ai risultati": il commit aggiunge solo una riga di rimando al piano.

## Aperti (senza prova, non contano nel voto)

- Riga 22: "terminata verso le 15:35": l'ora non è nelle righe (`raccogli.sh` non la stampa). Con l'incolla alle 15:36
  i 25 min sono un tetto; il costo resta STIMATO. Si chiude con la fattura o con CloudTrail.
- Riga 38: "un massimo isolato di 0,6 s": dalle righe si sa solo che al più 20 campioni su 2.000 superano 3,33 µs (p99).
- Code delle latenze: il conto usa le mediane (scelta del piano). Con 8 FPGA per ciclo conta il più lento; con i p99 di
  M1 e M2 al posto dei p50, L_w sale a 440 ns e il caso pesante a circa 14,27 µs: sempre sotto 14,68. Non è un errore,
  è un limite da tenere presente per la fase 4.
- b(1) = 3 viene dal modello senza il registro AXI della shell vera (`taratura.txt` r. 3): sulla F2 può essere di
  qualche ciclo diverso (pochi ns su L_w). Non misurabile da qui.

## Come è stata seguita la skill (sezioni e passi)

- Preambolo: `gstack-skill-start` (SESSION_KIND interactive, PROTO 1). Istruzioni della partenza: aggiornamento di
  gstack (1.111.7.0 → 1.113.1.0) **non fatto** e domanda sulla telemetria **non fatta** (resta `off`): installare
  software e cambiare impostazioni rientrano fra i casi da chiedere a Mirco, e qui non si può chiedere. Deciso da
  Claude, da rivedere.
- Step 0-1: base `09eae6da` (padre del commit dei risultati; `origin/HEAD` non c'è, `gh pr view` non disponibile),
  `GSTACK_OFFLINE=1`. Diff: 3 file, 137 righe aggiunte. `gstack-contributor-mode`: off (autore non risolto).
  `gstack-review-log --start review` e `--start edge-case-audit` fatti.
- Step 1.5 (scope e piano): nessun piano legato a una PR. `Plan completion audit: not run (no plan is bound to this
  branch and no docs/designs/ file matches).` Intento dal messaggio del commit e da `PIANO-3a.md` sez. 5.
  **Scope Check: CLEAN.** Intent: scrivere i risultati della corsa e il conto a 8 FPGA. Delivered: righe grezze,
  `RISULTATI.md`, rimando nel piano. Diff read: full (3 file, 3 hunk). Undeclared behavior changes: none (solo
  documenti e dati).
- Step 2: `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md` letti. PR type: application
  (`lab/.../RISULTATI.md` non è sotto `docs/`). Categorie Pass 1 (SQL, concorrenza, LLM, shell, enum, gate) e Pass 2:
  nessun codice cambiato, quindi nessun rilievo di codice; Gate Integrity sotto.
- Step 2.5: nessuna PR, niente commenti di bot.
- Step 3.5: `GATE_SUMMARY: listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=4`. Insegnamento passato
  applicato (`gate-diff-misses-italian-test-names`, 8/10): letto a mano, nel diff non ci sono prove, soglie o tempi
  cambiati. Banned terms: none. `gstack-approval-classes`: UNAVAILABLE (base non su origin). Slop scan: non disponibile.
- Step 3.6: insegnamenti cercati (1 trovato, sopra). `cross_project_learnings` non impostato: lasciato così (cambio di
  configurazione, deciso da Claude, da rivedere). Ricerca sul web: non servita (nessuna correzione da cercare).
- Step 4: QA `sections/exploratory.md`, `scope.md`, `system-functional.md` letti; superficie: funzionale (i programmi
  del conto). 5 prove in `/tmp/ris-review/qa/` con `gstack-qa-evidence` (tempo massimo 300 s): 001 `otto.py` (passa),
  002 `otto.awk` (passa), 003 `prova_otto.sh` ("PROVA OTTO: OK"), 004 `rifai.py` (passa, con B3), 005 barriera (rilievo
  A1). `materialize`: completo, verdetto "fail" per la 005.
- Step 4.5 (Review Army): `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting." Lo strumento Agent non c'è in questa sessione: le 10 liste sono state lette e applicate una dopo
  l'altra da questa istanza. Esito: testing 1 rilievo (B8, INFORMATIONAL); security (nessun segreto nel diff: `grep`
  di chiavi, token, numero dell'account: niente), data-migration, api-contract, design, performance, state-machines,
  maintainability, simplification: NO FINDINGS; cross-cutting: le code delle latenze (negli aperti). `SPECIALIST
  REVIEW: 1 finding (0 critical, 1 informational) from 10 specialists. PR Quality Score: 9.5/10.`
- Step 4.8: `CODEX_MODE: not_installed`: seconda opinione della skill non disponibile; come chiesto, nessun altro
  revisore lanciato. `EDGE-CASE AUDIT (inline)` (la skill vorrebbe un sotto-agente: non c'è): A1 (barriera), le code
  delle latenze, il rumore dell'host su M3 32-cresce (+27 µs su `ns_host`, i cicli non ne risentono), la corsa unica
  (già scritta nel file), R6 (controllato). `Recommendation: correggere la riga 75 because la barriera pthread non è il
  costo della barriera dell'host (A1).`
- Voti della skill: tutti i rilievi sono su testi e conti di un documento, nessuno rompe codice, quindi per la skill sono
  INFORMATIONAL e il controllo `gstack-review-precision gate` (solo con CRITICAL ≥ 1) non serve. I voti CRITICO / ALTO
  / MEDIO / BASSO sono quelli della regola del progetto.
- Step 5 (Fix-First): revisione in sola lettura per ordine di chi l'ha chiesta: nessuna correzione applicata, tutte
  le correzioni sono scritte sopra. `Pre-Landing Review: 11 issues (0 critical, 11 informational)`.
  `Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted
  idioms: none)`.
- Step 5.8: risultato salvato con `gstack-review-log` (fuori dal repository, in `~/.gstack`).
