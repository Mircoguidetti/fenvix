# Opzione pacchi: revisione del codice e dei risultati (revisore indipendente, 22/12/2026)

Diff rivisto: `git diff 67a10ff8 68811497 -- lab/rtl-fpga/fase3a/pacchi lab/rtl-fpga/fase3a/a2/impacchetta.py
lab/rtl-fpga/fase3a/a2/uguali.py lab/rtl-fpga/fase3a/risultati/pacchi docs/rtl-fpga/fase3a/pacchi/RISULTATI-PACCHI.md`
(11 file, +950 −19). Piano: `PIANO-PACCHI.md`; rilievi del piano: `gstack/01b`, `01c`, `02`, `03b`, `03c`. Fra
68811497 e HEAD (c728aebd) questi file e `lab/rtl-fpga/fase2/` non cambiano (`git diff --stat`: vuoto). Non ho letto
`gstack/04b-*` (non tracciato, di un altro revisore), per restare indipendente.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (eseguito qui; programmi in `/tmp/rev04c.zRz4/`, fuori dal repo):**
  - `prova_pacchi.py 1000`: `PROVA PACCHI: OK`, esito 0, 6 min 51 s. Uscita identica, riga per riga, a
    `risultati/pacchi/prova-pacchi.txt`.
  - `mutanti_pacchi.py 150`: 12 su 12 presi, esito 0, 8 min 51 s. Uscita identica a `mutanti-pacchi.txt`.
  - `a2/prova_impacchetta.py`, `a2/prova_misura.py` e `a2/prova_controllo.sh`: tutte e tre OK.
  - `impacchetta.py` e `uguali.py` nuovi, con i valori di difetto, contro le versioni di 67a10ff8
    (`git show`) su 1.500 circuiti a caso (`q4.py`). Risultati uguali per `impacchetta` (testo e mappa), `gruppi`,
    `attesi`, `struttura` e `simula`, e anche per le fermate (204 impacchettati, 1.296 fermati con lo stesso errore).
    Sul 64 core vero (`/tmp/a2/c64/rocket.fnx`) lo sha è `a451a2f9bd10dbab`, con 2.240 contatori in 140 registri.
  - Fuzz oltre le prove (`q2b.py`, 600 circuiti): F 2, 3, 5, 6, 7, 8; alfa 0,25, 1 e 4; `lut`, `bil`, `sposta`,
    `catene` e `solo_tagliate` accesi o spenti; divisione con KaHyPar, come funzione o come oggetto. Risultato:
    600 su 600 giusti contro l'interprete, ognuno nella FPGA giusta, nessuna fermata, 812 bus divisi.
  - `q3b.py` (40 circuiti): con `alfa` dato, d0 è `dividi_fpga(g0, F, alfa)` (alfa cambia d0 in 23 casi); con
    `k=None` (20 circuiti) e `k=2` (20) i programmi sono giusti.
  - Mutanti in più (`mut2.py` e `q3b.py`, vedi sotto): presi "esclude tutti con `nell_indirizzo`", "LARGO = 8" e
    "FPGA dei registri `anticipa/<n>` al contrario". **Sfugge** "esclude tutti con `non_accettati`".
  - Controesempi (`q2.py`): vedi B1, B2 e la nota N1.
  - Numeri di `RISULTATI-PACCHI.md` contro le uscite salvate, e `c64-k{96,80}.txt` contro
    `a2-misura/A2-k{96,80}-a-a0.txt` con un confronto mio, chiave per chiave: 0 differenze. Ho controllato anche che
    i 2 contatori lasciati del 64 core siano da 4 bit (`count_64` e `count_65`).
- **NON verificato:**
  - `prova_c64.py` non l'ho rifatto, come chiesto: ho confrontato solo le sue uscite salvate.
  - Specialisti di gstack e audit dei casi limite: li ho fatti inline nella mia istanza, perché qui non ho lo
    strumento per lanciare sotto-agenti. Codex non è installato (`command -v codex`: assente). La revisione esterna
    di gstack quindi non c'è: **questo rapporto è la seconda opinione chiesta dal chiamante**.
  - Chip veri diversi dal 64 core.

## Skill gstack

`review` in modalità full review, con `--all-specialists`.

- `gstack-review-precision select`: 10 specialisti (security, data-migration, api-contract, design, performance,
  state-machines, testing, maintainability, simplification, cross-cutting). Non lanciati come sotto-agenti (nessuno
  strumento Agent): applicati inline. Hanno trovato qualcosa testing (M1), api-contract (N1) e maintainability (N2).
  Gli altri non hanno trovato niente: niente rete, segreti, SQL, interfaccia o stati; i tempi sono già scritti nel
  documento.
- Gate scan (`gstack-gate-diff 67a10ff8`): sui file di questo diff ci sono solo `noqa: E402` (ordine degli import) e
  `noqa: BLE001` in `mutanti_pacchi.py`. Questo `except Exception` conta come "preso" qualunque errore. Ho
  controllato i 12 motivi stampati: sono tutti fermate o differenze vere (`ErrorePacchi`, `Sbagliato`,
  `ErroreDividiFpga`), nessun crash a caso. Quindi non è un rilievo. `Gate edits: 4 listed, 4 read, 0 findings`.
- Precision gate (`gstack-review-precision gate`) su B1 e B2: il marchio di gstack è CRITICAL (9/10). gstack chiama
  così ogni difetto di comportamento verificato. Il voto di gravità del progetto è sotto.
- Record in `~/.gstack`: `review` con `completed:false` (specialisti senza sotto-agenti) ed `edge-case-audit` inline.

## Risposte alle domande

1. **Sì.** Con `pacchi=False` il programma è identico a quello di `compila_fpga`. `compila_pacchi.py` r. 99-100 fa
   solo `return CF.compila_fpga(f, F, **kw)`. Lo sha256 è uguale su 1.000 circuiti su 1.000 (rifatto) e il mutante
   "spenta con catene spente" è preso.
2. **Sì per i programmi giusti e la FPGA giusta, con due fermate su nomi particolari.** 1.000 + 600 + 40 circuiti
   giusti contro l'interprete, ogni pacco nella FPGA di tutti i suoi contatori; sul 64 core c'è l'uguaglianza con A2.
   Nessun programma sbagliato. Controesempi di fermata su circuiti validi: B1 e B2, cioè nomi che nei chip veri non
   ci sono (sul 64 core 0 nomi `anticipa/` e 0 nomi `count_pacco`, `grep -c`).
3. **In gran parte sì.** I 12 mutanti sono presi, e anche i 3 in più che ho aggiunto io. Un mutante però sfugge:
   l'opzione che non impacchetta niente passa `prova_pacchi` (M1). Lo prende solo `prova_c64`.
4. **Sì.** I risultati sono uguali alle versioni di 67a10ff8 su 1.500 circuiti, anche le fermate. Sul 64 core lo
   sha256 è lo stesso.
5. **Sì, tranne un numero:** "picco 8,2 GB" (B3). Gli altri numeri corrispondono.

## Rilievi

### Confermati

**M1 — MEDIO. `prova_pacchi` non controlla che l'opzione impacchetti qualcosa.** Mutante: `CP.non_accettati`
restituisce tutti i contatori. Così l'opzione accesa non impacchetta niente e dà il programma di `pacchi=False`.

```
$ python -I /tmp/rev04c.zRz4/mut2.py 100
PRESO  esclude sempre tutti (non impacchetta niente), via nell_indirizzo Sbagliato caso R1: esclusi [...]
SFUGGE esclude sempre tutti, via non_accettati
PRESO  LARGO=8 Sbagliato contatori, seme 2 (...): uguali: registro nuovo b0/tl2axi4/count_pacco_0: larg
```

- Perché sfugge: `fpga_giusta`, `esegui` e `uguali` passano anche con la mappa vuota.
  - La prova 3 conta i pacchi (`prova_pacchi.py` r. 342) ma non chiede che siano più di 0.
  - Il caso R1 controlla solo `nell_indirizzo` (r. 268), non che `x/tl2axi4/count_1` sia impacchettato.
- Perché solo MEDIO: lo prende `prova_c64`, che confronta `registri_nuovi` e lo sha con A2. Però dura 50 minuti e
  non è dentro i mutanti.
- Correzione:
  - in `casi_apposta`, chiedere `'x/tl2axi4/count_1' in info['pacchi']['mappa']`;
  - in `prova_contatori`, chiedere `conti['pacchi'] > 0` e `conti['bus_divisi'] > 0`;
  - aggiungere questo mutante a `mutanti_pacchi.py`.

**B1 — BASSO (marchio gstack CRITICAL, 9/10). Un nome che si scontra con quello di un pacco ferma l'opzione su un
circuito valido.**

- Il caso: un registro (o una memoria) che si chiama `b0/tl2axi4/count_pacco_0`, accanto al bus `b0`.
- Cosa succede:
  - `bus_ignorati` mette solo quel nome fuori regola fra gli ignorati, ma il bus `b0` resta;
  - `impacchetta.py` r. 102-104 trova già il nome nuovo e dà `ErroreA2`;
  - `compila_pacchi.py` r. 127 lo trasforma in `ErrorePacchi`.

```
$ python -I /tmp/rev04c.zRz4/q2.py
'b0/tl2axi4/count_pacco_0' F=1: pacchi=False compila; pacchi=True SI FERMA: ErrorePacchi: impacchettamento:
  b0/tl2axi4/count_pacco_0: il nome esiste già
'b0/tl2axi4/count_pacco_0' F=2: (lo stesso)
```

- Cosa contraddice: `RISULTATI-PACCHI.md` r. 45 ("Così l'opzione non si ferma su circuiti validi") e
  `compila_pacchi.py` r. 15.
- Perché BASSO:
  - il programma non è mai sbagliato: è una fermata chiara, che il piano (passo 5) prevede;
  - il nome non c'è nel 64 core;
  - anche ricompilare con l'opzione un FNX-IR già impacchettato da A2 non lo fa succedere: dopo A2 i contatori da
    1 bit rimasti stanno solo in bus con un buco, che restano ignorati.
- Correzione: mettere fra gli ignorati i bus il cui nome di pacco esiste già, oppure scrivere l'eccezione nel
  documento.

**B2 — BASSO (marchio gstack CRITICAL, 9/10). Con F > 1, un registro del chip che si chiama `anticipa/<non numero>`
fa `ValueError`, che non è un `ErrorePacchi`.**

- Dove: `compila_pacchi.py` r. 137, `int(n[1].split('/')[1])` sulle chiavi `('r', 'anticipa/...')` di
  `d0.blocco_pozzo`. La stessa forma c'è in `misura.py` r. 80, dentro `fissa_per`, con un nome come `anticipa/7_`.

```
'anticipa/x' F=1: pacchi=False compila; pacchi=True compila ed e giusto
'anticipa/x' F=2: pacchi=False compila; pacchi=True SI FERMA: ValueError: invalid literal for int() with base 10: 'x'
```

- Cosa contraddice: la docstring ("Errori: ErrorePacchi ... o quelli di compila_fpga") e "non si ferma su circuiti
  validi".
- Perché BASSO: `anticipa.py` r. 89 dice che un nome così "non succede nei chip veri"; nel 64 core i nomi
  `anticipa/` sono 0; il programma non è mai sbagliato.
- Correzione:
  - prendere i registri D dal dizionario `letture` di `anticipa` (i nomi veri), non dal prefisso;
  - oppure trasformare il `ValueError` in `ErrorePacchi` e scriverlo nel documento.

**B3 — BASSO. `RISULTATI-PACCHI.md` r. 61, "picco 8,2 GB su 15": l'uscita dice `picco_mib 8160`.** 8.160 MiB sono
8,56 GB (oppure 7,97 GiB), non 8,2. La memoria della macchina è 15 GiB (`free -g`). Correzione: "picco 8.160 MiB
(8,0 GiB) su 15 GiB".

### Corretti (punti controllati che reggono)

- `pacchi=False` è uguale a `compila_fpga`: per costruzione e provato (domanda 1).
- La regola di esclusione (cono dell'indirizzo delle letture anticipabili, che si ferma ai registri e alle letture)
  basta. L'ho riletta contro `anticipa.py` r. 109-131 e `dividi_fpga.py` r. 96-117:
  - impacchettare cambia, nel calcolo in anticipo, solo il `next` dei contatori dentro l'indirizzo;
  - le letture non anticipate legano un pacco solo a memorie che d0 mette già nella sua FPGA.
  Nessuna fermata in 1.640 circuiti.
- Sono rimasti uguali, perché qui nessun mutante l'ha cambiato:
  - l'ordine dei registri `anticipa/<n>` fra g0 e il FNX-IR impacchettato. Il mutante "al contrario" è preso
    (`ErroreDividiFpga`), quindi se l'ordine cambiasse la prova lo vedrebbe;
  - `alfa` e `k=None`: passano bene.
- Il controllo dell'impronta c'è con la divisione data come funzione e come oggetto: il mutante è preso.
- I 64 core: tutti i 15 valori confrontati di `c64-k96.txt` e `c64-k80.txt` sono uguali ad A2 (a) a0 (confronto mio,
  indipendente dall'"uguale" scritto da `prova_c64`).
- I numeri di `RISULTATI-PACCHI.md` (1.000, 4.503, 994, 265, 4 divisioni, 12 su 12, 140 = 128 + 12, 2 lasciati, 0
  esclusi, 603 s, 1.447 s) corrispondono alle uscite.

### Aperti / note senza voto (non provati come errori)

- **N1 (api-contract).** "Gli stessi argomenti di `compila_fpga`" vale solo per nome. `compila_fpga_pacchi(f, 2, 1)`
  accende l'opzione (pacchi=1), mentre `compila_fpga(f, 2, 1)` vuol dire k=1 (provato: sha diverso, `info['pacchi']`
  presente). Nel repo nessuno chiama `compila_fpga` con k per posizione (grep), quindi nessun chiamante ne soffre.
  Basterebbe `def compila_fpga_pacchi(f, F, *, pacchi=False, **kw)`.
- **N2 (maintainability, consiglio).** `compila_pacchi.py` r. 112-122 copia la divisione e il controllo
  dell'impronta di `compila_fpga.py` r. 212-219. Se il compilatore cambia, le due copie possono divergere. Le prove 1
  e 4 lo vedrebbero.
- **N3.** Con F = 1 l'esclusione `nell_indirizzo` non serve (non c'è divisione) e lascia da 1 bit contatori che si
  potrebbero impacchettare. Non è un errore, è solo un guadagno perso.

## Pre-Landing Review (gstack)

`Pre-Landing Review: 4 issues (2 critical, 2 informational)`, cioè B1 e B2 con il marchio gstack CRITICAL, M1 e B3
INFORMATIONAL. INCOMPLETE per gstack: gli specialisti sono fatti inline e il revisore esterno manca.
`Gate edits: 4 listed, 4 read, 0 findings`.

## Esito

Un giro: CRITICO 0, ALTO 0, MEDIO 1 (M1), BASSO 3 (B1, B2, B3). **PULITO** (zero CRITICO e zero ALTO provati). M1,
B1, B2 e B3 vanno corretti o scritti con il motivo, e le correzioni ripassano da un revisore nuovo.
