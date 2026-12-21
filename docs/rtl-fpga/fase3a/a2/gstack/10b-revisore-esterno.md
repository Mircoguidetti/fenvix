# Giro 10, revisore esterno (seconda opinione indipendente)

Oggetto: `git diff 7b3212b5 7d90dfd9` su `lab/rtl-fpga/fase3a/a2/misura.py`, `prova_misura.py`,
`lab/rtl-fpga/fase3a/conto/otto.py`, `otto.awk`, `prova_otto.sh` e `docs/rtl-fpga/fase3a/a2/PIANO-A2.md`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, su una copia in `/tmp/a2-est10/r/`, con `lab/rtl-fpga` e `docs/rtl-fpga/contratti`):**
  - `prova_misura.py` → `PROVA MISURA: OK` (5 s); `prova_otto.sh` → `PROVA OTTO: OK` (9 s);
  - 8 mutanti di `misura.py`: tutti presi da `prova_misura.py`;
  - 8 mutanti di `otto.py`/`otto.awk`: 7 presi da `prova_otto.sh`, 1 no (rilievo B4);
  - `misura.py` sul caso a mano (`caso()` di `prova_impacchetta.py`): (b) riusata fra k 96 e k 80 per `A2 s3` e
    `oggi s2`, stesse `coppie_da_*`; (b) con un altro file FNX-IR → `MISURA SI FERMA ... altro FNX-IR`, codice 2;
    `A2 a a0/a1/a2` sul caso a mano → `MISURA SI FERMA: x/tl2axi4/count_pacco_0: i suoi contatori stanno in FPGA
    diverse [4, 6, 7]`, codice 2 (giusto: è il caso che il piano vuole fermo);
  - l'impronta del FNX-IR diviso (`DF.impronta` dopo `catene_mux` e `anticipa`) è la stessa con
    `PYTHONHASHSEED` 1, 2, 3, 77, per oggi e per A2: il controllo nuovo non ferma a caso fra due processi;
  - un caso a mano mio per `otto.py --matrice --vcpl-da` e `otto.awk -v matrice= -v vcpl_da=`, rifatto a mano qui sotto:
    i due danno le stesse righe (diff vuoto) e i numeri giusti;
  - ingressi sbagliati di `otto`: 8 casi (tabella sotto).
- **NON verificato:**
  - `misura.py` sul 64 core vero (vietato dal compito); ho solo letto che `A2-k96-a-a0.txt` e `A2-k96-a-a1.txt` in
    `fase3a/risultati/a2-misura/` sono finiti, e che in `/tmp/a2/div/` c'è solo `div-oggi.pkl` (nessuna divisione (b)
    vecchia senza `impronta` che la nuova regola fermerebbe);
  - il percorso A2 (a) con i registri rinominati (a1/a2) dall'inizio alla fine: sul caso a mano A2 (a) si ferma prima
    (contatori in FPGA diverse), quindi è provato solo `fissa_per` da solo;
  - niente letto in `docs/rtl-fpga/fase3a/a2/gstack/` né nelle `/tmp` di altri.

## 1. `misura.py`: riuso in (b) solo sullo stesso FNX-IR diviso; `fissa_per`

**Confermato.**
- r. 204-207: la divisione salvata si usa solo se `fnx_sha` è quello del file (`carica`) **e** `impronta` è
  `DF.impronta(g)` del FNX-IR diviso; altrimenti `ErroreMisura`. r. 211-215: ogni `ErroreMisura` dentro
  `compila_fpga` dà `MISURA SI FERMA: ...` e `sys.exit(2)`. Prima del diff un errore di `fissa_per` in (a) usciva
  con 1 e una traccia; ora con 2.
- Prove: mutante M1 (controllo dell'impronta tolto) → la prova fallisce; M4 (`except KeyError` al posto di
  `ErroreMisura`) → `(b): divisione salvata con un'altra impronta non ferma: 1`; M5/M8 (impronta non salvata o
  sbagliata) → il riuso a k 80 si ferma, la prova fallisce. (b) con `altro.fnx` → codice 2.
- `fissa_per` r. 80-84: gli `anticipa/<n>` si ordinano per `int(n)`; `divisione_oggi` r. 134 li ordina allo stesso
  modo. `n` è l'id della `memr` (`anticipa.py` r. 88: `nome = f'{PREFISSO}{i}'`), quindi l'ordine è quello delle
  `memr`, come dice il piano (sez. 4, passo 4 (a)). Mutanti M2 (ordine per testo) e M6 (ordine rovesciato) → presi.
- Registri nuovi rinominati r. 90-92: `base = rinomina.get(n, n)`, poi `pacchi[base]`. Mutanti M3 (senza
  `rinomina`) e M7 → la prova fallisce (con una traccia, codice 1).

## 2. `otto.py --matrice/--vcpl-da` e `otto.awk -v matrice=/-v vcpl_da=`

**Confermato: stessi numeri, e dicono che il VCPL è "dell'altra".** Caso a mano mio (righe `mano.txt` di
`prova_otto.sh`: L_r = L_w = 1000 ns, B_w = 8,96 B/ns, B_r = 10 B/ns; ciclo 1e6 / 27810 = 35,958 µs).
Matrice: 2→5 100 parole, 4→5 31, 7→0 200, 5→6 32; VCPL della matrice 7000/7300, dell'altra 3000/3500.

- blocchi da 64 B: 200 B → 256, 62 → 64, 400 → 448, 64 → 64. Righe: 256, 64, 448, 64 → scrittore 448 B. Colonne:
  0 = 448, 5 = 320, 6 = 64 → lettore più carico 448 B; media 832 / 8 = 104 B. Uscita: `scrittore più carico 448 B;
  lettore fra 104 ... e 448 B` ✓.
- lo = 1000 + 448 / 8,96 + 1000 + 1000 + 104 / 10 = 3060,4 ns; hi = 1,5 × (1000 + 50 + 2000 + 1000 + 44,8) + 404 =
  6546,2 ns. Uscita `t_x(8) fra 3.06 e 6.55 µs` ✓.
- VCPL 3000 (dell'altra), 250 MHz: 250 × (35,958 − 6,546) / 3000 = 2,45 e 250 × (35,958 − 3,060) / 3000 = 2,74;
  375 MHz 3,68-4,11. VCPL 3500: 2,10-2,35. Uscita:
  `byte di questa compilazione, VCPL dell'altra, con lo spostamento (VCPL 3000), PCIM diretto: 250 MHz 2.45-2.74, 375 MHz 3.68-4.11`
  e `... senza spostamento (VCPL 3500) ... 250 MHz 2.10-2.35` ✓. Il 7000 della matrice non compare.
- `diff` fra le righe di python (senza le note) e di awk: vuoto.

**Ingressi sbagliati (comando eseguito, codice d'uscita):**

| caso | otto.py | otto.awk |
| --- | --- | --- |
| `--vcpl-da` senza `--matrice` | 2 | 2 |
| `--vcpl-da` senza file dopo | 2 | — |
| `--vcpl-da` prima di `--matrice` | 0, numeri giusti (12 righe "VCPL dell'altra") | — |
| VCPL 0 nell'altro (`vcpl_senza_sposta 0`) | 2 | 2 |
| VCPL −3 nell'altro | 2 | 2 |
| file `--vcpl-da` che non c'è | **1**, traccia `FileNotFoundError` | 2, ma il messaggio nomina il file della matrice |
| file `--matrice` che non c'è | **1**, traccia | — |
| altro file con i VCPL ma senza righe `coppie_da_` | 2 | **0**, va avanti |

## 3. Le prove prendono gli errori che dicono? (mutanti miei)

`prova_misura.py`: M1-M8 tutti presi (sopra). `prova_otto.sh`:

| mutante | preso |
| --- | --- |
| O1 python: `da_altro` mai vero | sì |
| O2 awk: tolto "vcpl_da vuole matrice" | sì |
| O3 awk: etichetta sempre "questa compilazione" | sì |
| O4 awk: VCPL dell'altra scambiati (con/senza) | sì (la riga nuova "senza spostamento" serve) |
| O5 python: `--vcpl-da` letto ma ignorato | sì |
| O6 python: tolto il controllo VCPL > 0 | sì (codice 1 invece di 2) |
| O7 awk: non azzera `mv1`/`mv2` prima di leggere `vcpl_da` | **no** (rilievo B4) |
| O8 python: `--vcpl-da` senza `--matrice` accettato | sì |

## 4. Piano e codice

**Confermato.** Piano sez. 3 (r. 147): i due capi `--matrice <A2>` e `--matrice <oggi> --vcpl-da <A2>` ci sono;
sez. 4 passo 4 (a): abbinamento per l'ordine delle `memr` = ordine per `int(n)` di `anticipa/<n>`; (b) divisione
fatta una volta e riusata per i due k: sì, e ora anche con l'impronta; "Se una compilazione fallisce": `corse.sh`
r. 12-13 esce con 1 alla prima che fallisce e il `.log` resta in `risultati/a2-misura/`, come dice il piano v10.
Il piano non dice del controllo dell'impronta in (b), ma non lo contraddice.

## Rilievi

- **B1 BASSO** — `otto.py` con un file `--matrice` o `--vcpl-da` che non c'è esce con 1 e una traccia
  (`FileNotFoundError`), non con 2 e `MANCA:` come dice la sua docstring ("Esce con 2 se manca una misura"); awk esce
  con 2. Si ferma comunque e non dà numeri sbagliati.
- **B2 BASSO** — `otto.awk` r. 49: se il VCPL di `vcpl_da` è sbagliato o manca, il messaggio dice
  `MANCA: 8 righe coppie_da_ e i due VCPL in <file della matrice>`, cioè nomina il file sbagliato (provato con VCPL 0,
  −3 e file mancante).
- **B3 BASSO** — python e awk non fermano gli stessi ingressi: un file `--vcpl-da` con i VCPL ma senza righe
  `coppie_da_` ferma python (2) e non awk (0). Le uscite vere di `misura.py` hanno sempre tutte e due le parti, quindi
  sui dati veri i numeri non cambiano.
- **B4 BASSO** — buco nella prova: il mutante O7 (awk che non azzera `mv1`/`mv2` prima di leggere `vcpl_da`) passa
  `prova_otto.sh`. Con quel mutante, un `vcpl_da` senza righe `vcpl` farebbe usare in silenzio il VCPL della matrice
  sotto l'etichetta "VCPL dell'altra". Il codice di oggi è giusto (azzera); manca un caso con un file `vcpl_da` senza
  VCPL.
- **B5 BASSO** — le uscite dicono "VCPL dell'altra" ma non quale file: `grep -c 'altro.txt\|mat.txt'` sull'uscita
  di python e di awk dà 0. Chi legge l'uscita salvata non vede da quale compilazione viene il VCPL.
- **B6 BASSO** — `prova_misura.py`: se una delle 4 misure fallisce, la prova si rompe a r. 115
  (`pickle.load` di `div-A2-s2.pkl` che non c'è, `FileNotFoundError`) invece di finire con `PROVA MISURA: FALLITA`, e
  la cartella temporanea resta (successo alla mia prima corsa, senza `docs/rtl-fpga/contratti/isa.csv`). Il codice
  d'uscita è comunque 1.

## Aperti

- A2 (a) con i registri nuovi rinominati (a1/a2), dall'inizio alla fine: lo decide un caso a mano in cui i contatori
  di ogni registro nuovo stanno in una FPGA sola (così (a) non si ferma), con `coppie_da_*` di `A2 a a1` uguali a
  quelle di `A2 a a0`; oppure il confronto di `A2-k96-a-a0.txt` con `A2-k96-a-a1.txt` sul 64 core (finiti), che però
  misura anche il rumore del compilatore, non solo l'abbinamento.
- `anticipa.py` r. 89-90 può dare un nome `anticipa/<n>_`, e allora `int(...)` in `fissa_per` e `divisione_oggi`
  si romperebbe con `ValueError` (codice 1, non 2). Non è nel diff e "non succede nei chip veri" (le corse (a) del
  64 core sono finite); lo deciderebbe un caso a mano con un registro del chip che si chiama `anticipa/<id>`.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 6 BASSO (B1-B6).
