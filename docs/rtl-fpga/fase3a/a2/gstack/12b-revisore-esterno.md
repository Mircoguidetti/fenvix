# A2, giro 12b: revisore esterno (seconda opinione indipendente)

Oggetto: `git diff 52290c56 f0a78900 -- lab/rtl-fpga/fase3a/a2/ lab/rtl-fpga/fase3a/conto/`
(`a2/prova_misura.py`, `conto/otto.py`, `conto/otto.awk`, `conto/prova_otto.sh`).
Il revisore ha ricevuto solo i file e le domande. Non ha letto niente in `docs/rtl-fpga/fase3a/a2/gstack/`, a parte
questo rapporto.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (con comandi eseguiti su una copia in `/tmp/a2-est12/`, cioè `lab/rtl-fpga` + `docs/rtl-fpga`):**
- `prova_otto.sh` sulla copia: `PROVA OTTO: OK` (12 s). `prova_misura.py` sulla copia: `PROVA MISURA: OK` (5 s, KaHyPar
  c'è in `/home/claude/strumenti/venv/bin/python`).
- Un caso a mano mio, con una matrice e VCPL diversi da quelli di `prova_otto.sh`: numeri giusti in `otto.py` e
  `otto.awk`, con `--matrice` e con `--vcpl-da`; le uscite dei due modi sono uguali riga per riga (diff vuoto).
- Righe doppie mie (`vcpl`, `vcpl_senza_sposta`, `coppie_da_5`, `coppie_da_6` al posto di `coppie_da_4`, `vcpl` in
  cima): tutte e due si fermano con 2, sia in `--matrice` sia in `--vcpl-da`.
- Una prova a caso (fuzz) con 800 file di matrice e di vcpl-da cambiati (righe doppie, spazi in più all'inizio e in
  fondo, `\r`, tab, righe tolte, numeri in più, zeri davanti, `+`, righe senza numeri, chiavi cambiate, righe vuote):
  0 casi con uscita 0 in tutti e due e numeri diversi; 0 casi con uscite diverse da 0 e 2.
- 11 mutanti di `otto.py`/`otto.awk` contro `prova_otto.sh`; 1 mutante di `prova_misura.py`, più il comportamento di
  prima; 3 mutanti di `misura.py` contro `prova_misura.py`.

**NON verificato:**
- `misura.py` e `corse.sh` sul 64 core (proibito dalla consegna: lavori lunghi in corso); i file in `/tmp/a2/`,
  `/tmp/a2-mut7/`, `/tmp/a2-m11/` e `lab/rtl-fpga/fase3a/risultati/a2-misura/` non sono stati toccati.
- `gawk` o altri awk: c'è solo `mawk 1.3.4`.
- Le parti di `otto.py`/`otto.awk` fuori dal diff le ho guardate solo per la domanda 2 (vedi B2).

## Domanda 1: righe doppie, e stessi numeri sugli ingressi buoni

**Caso a mano mio** (parole da 16 bit, quindi B = 2 x parole, e ogni coppia arrotondata a blocchi da 64 B):
`coppie_da_0`: 0->1 10 parole = 20 B -> 64; `coppie_da_1`: 1->2 40 = 80 B -> 128; `coppie_da_2`: 2->0 100 = 200 B -> 256;
`coppie_da_5`: 5->7 32 = 64 B -> 64; `coppie_da_7`: 7->2 32 = 64 B -> 64; le altre righe sono a zero.
Righe: 64, 128, 256, 0, 0, 64, 0, 64 -> scrittore più carico W = 256 B. Colonne: 256, 64, 192, 0, 0, 0, 0, 64 ->
lettore più carico 256 B; totale 576 -> lettore medio 72 B. Con i numeri tondi di `mano.txt` (L_r = L_w = 1000 ns,
B_w = 8,96, B_r = 10):
- lo = 1000 + 256/8,96 + 1000 + 1000 + 72/10 = 3035,77 ns -> **3,04 µs**
- hi = 1,5 x (1000 + 28,57 + 2000 + 1000 + 25,6) + 404 = 6485,26 ns -> **6,49 µs**
- margine, VCPL 3000 a 250 MHz: 250 x (35,958 - 6,485) / 3000 = 2,456 e 250 x (35,958 - 3,036) / 3000 = 2,744 -> **2,46-2,74**;
  VCPL 3333 -> **2,21-2,47**; con `--vcpl-da` (VCPL 6000 e 6100) -> **1,23-1,37** e **1,21-1,35**.

Uscita dei due programmi (tutte le righe uguali):
```
python: PCIM diretto: t_x(8) fra 3.04 e 6.49 µs ...   TX_NS 3035.7714285714283 6485.257142857143
awk:    PCIM diretto: t_x(8) fra 3.04 e 6.49 µs
tutti e due: questa compilazione, con lo spostamento (VCPL 3000), PCIM diretto: 250 MHz 2.46-2.74, 375 MHz 3.68-4.12
tutti e due: questa compilazione, senza spostamento (VCPL 3333), PCIM diretto: 250 MHz 2.21-2.47, 375 MHz 3.32-3.70
tutti e due: byte di questa compilazione, VCPL di alt.txt, con lo spostamento (VCPL 6000), PCIM diretto: 250 MHz 1.23-1.37, ...
diff python/awk con --matrice: vuoto; con --vcpl-da: vuoto
```
Anche la riga BAR4 torna a mano: su = 500 + 256/8,96 = 528,6; lo = 528,6 + 72/4 + 1000 = 1546,6; hi = 528,6 + 64 + 1000 + 404
= 1996,6 -> 250 x (35,958 - 1,997) / 3000 = 2,83 e 2,87 (stampato `2.83-2.87`).

**Righe doppie mie** (py = otto.py, awk = otto.awk):
```
d_vcpl      (vcpl 3000 due volte, stesso valore)  matrice: py=2 awk=2 | vcpl_da: py=2 awk=2
d_vss       (vcpl_senza_sposta in più)           matrice: py=2 awk=2 | vcpl_da: py=2 awk=2
d_c5        (coppie_da_5 uguale, due volte)      matrice: py=2 awk=2 | vcpl_da: py=2 awk=2
d_c4        (coppie_da_6 al posto di _4)         matrice: py=2 awk=2 | vcpl_da: py=2 awk=2
d_vcplprima (vcpl 1 in cima, poi vcpl 3000)      matrice: py=2 awk=2 | vcpl_da: py=2 awk=2
```
I messaggi sono `MANCA: la riga <chiave> c'è due volte in <file>`, in tutti e due.

**Risposta: Sì**, con l'eccezione di B1 qui sotto (righe con uno spazio all'inizio).

## Domanda 2: numeri sbagliati con uscita 0

Cercato con il fuzz (800 casi, script in `/tmp/a2-est12/fuzz/fuzz.py`): conteggi (uscita py, uscita awk, numeri uguali)
`{(2,2): 483, (0,0, uguali): 169, (0,2): 132, (2,0): 16}`; **nessun caso (0,0) con numeri diversi**. Le differenze
(0,2) e (2,0) sono solo differenze di arresto, già note dal codice: awk non vuole spazi all'inizio o in fondo, né `\r`;
python non accetta `+0` nelle coppie del file vcpl-da (awk lì non guarda le cifre); con `vcpl_da` awk non chiede i VCPL
nella matrice. In tutti i casi (2,0) che ho guardato, awk usa i VCPL del file vcpl-da e i byte giusti della matrice.

Con l'ingresso scritto da `misura.py` (riga 245: `f'{a} {b}\n'`, chiavi fisse, uno spazio) non ho trovato numeri
sbagliati con uscita 0. I due casi trovati sono qui sotto, tutti e due con ingressi che `misura.py` non scrive.

## Domanda 3: le prove prendono gli errori che dicono?

Mutanti di `otto.py`/`otto.awk` contro `prova_otto.sh` (script in `/tmp/a2-est12/script/mut.py`; dopo ogni mutante
il file è stato rimesso com'era, `diff` con il repo vuoto):
```
O1  py senza controllo delle doppie               PRESO
O2  py doppie solo per coppie_da_ (non vcpl)      SOPRAVVIVE
O3  py doppie solo per vcpl (non coppie_da_)      PRESO
O4  py doppie con uscita 1                        PRESO
O11 py doppie con uscita 0                        PRESO
O5  awk matrice senza controllo                   PRESO (mdop)
O6  awk vcpl_da senza controllo                   PRESO (dop7)
O7  awk doppie solo per coppie_da_ (tutti e due i file)  SOPRAVVIVE
O8  awk messaggio della matrice senza nome del file      SOPRAVVIVE
O9  awk matrice si ferma solo alla terza riga uguale     PRESO
O10 awk matrice doppie solo per vcpl              PRESO
```
`prova_misura.py`: con il python di KaHyPar che non c'è (`py` cambiato in un percorso inesistente) -> `ERRATO: KaHyPar
non c'è ... parte 5 non provata`, `PROVA MISURA: FALLITA`, uscita 1 (preso). Con il comportamento di prima (stampa e
salta) la prova passava con uscita 0: la modifica chiude proprio quel buco. Mutanti di `misura.py`: impronta non
controllata -> PRESO; `fnx_sha` non controllato -> PRESO; nessun riuso della divisione fra i k -> PRESO.

## Punti confermati
1. `otto.py` e `otto.awk` si fermano con 2 su `coppie_da_<o>`, `vcpl` e `vcpl_senza_sposta` doppie, in `--matrice` e in
   `--vcpl-da` (5 casi miei, più fuzz).
2. Sugli ingressi buoni i numeri non cambiano: caso a mano mio rifatto a mano e uguale nei due modi; `prova_otto.sh`
   OK (che confronta anche la finta e la corsa vera del 21/12).
3. Nessun caso trovato con uscita 0 in tutti e due e numeri diversi (800 casi a caso).
4. `prova_misura.py` ora fallisce se KaHyPar non c'è (provato); le parti 4-5 prendono i 3 mutanti di `misura.py`.
5. `prova_otto.sh` prende la rimozione del controllo delle doppie di `coppie_da_` in tutti e due i programmi e in tutti
   e due i file.

## Rilievi

**M1 - MEDIO. `prova_otto.sh` non prova le righe `vcpl`/`vcpl_senza_sposta` doppie.** Tutti i casi di doppie della prova
(`doppia`, `dop7`, `mdop`, `mdop2`) sono su `coppie_da_`. I mutanti O2 (python) e O7 (awk) tolgono `vcpl` e
`vcpl_senza_sposta` dal controllo e la prova dice `PROVA OTTO: OK`. Conseguenza provata del mutante O7 su una matrice con
`vcpl 3000` e poi `vcpl 100`: uscita 0 e margine con **VCPL 100** (`250 MHz 73.68-82.31`); il codice vero dà
`MANCA: la riga vcpl c'è due volte in dv.txt`, uscita 2. Con O2 e O7 insieme, python e awk prenderebbero tutti e due
l'ultima riga, quindi neanche il confronto fra i due modi se ne accorgerebbe. Oggi il codice è giusto (domanda 1): manca
solo la prova. Si sistema con un caso `{ cat mat.txt; echo "vcpl 100"; }` (e uno per `vcpl_senza_sposta`) nei due
cicli, con `--matrice` e con `--vcpl-da`.

**B1 - BASSO. awk non vede una riga doppia scritta con uno spazio all'inizio.** `split(r, d, /[ \t]+/)` con uno spazio
all'inizio dà `d[1] = ""`, quindi la riga non conta né come doppia né come dato; python (`r.split()`) la vede:
```
matrice + " coppie_da_2 9000 0 0 0 0 0 0 0": py=2 (MANCA: la riga coppie_da_2 c'è due volte) awk=0 (PCIM diretto 3.04 e 6.49)
matrice + " vcpl 100":                       py=2 (MANCA: la riga vcpl c'è due volte)        awk=0 (VCPL 3000)
```
awk tiene la riga senza spazio e butta quella con lo spazio, senza dirlo. `misura.py` non scrive righe così (riga 245),
quindi è solo una differenza di arresto su un file fatto a mano; lo segno perché è una riga doppia che awk lascia
passare.

**B2 - BASSO, fuori dal diff (c'era già).** Se dentro la stessa chiamata buona la stessa misura compare due volte (per
esempio `--solo M1,M1`, che `misura.c` riga 426 accetta), python prende la prima riga (`p50` si ferma alla prima) e awk
l'ultima: tutti e due escono con 0 e danno numeri diversi:
```
due righe M1 beat=1 (p50 250, poi 500) nella stessa chiamata:
python: PCIM diretto: t_x(8) fra 7.87 e 17.78 µs   (uscita 0)
awk:    PCIM diretto: t_x(8) fra 8.87 e 20.78 µs
```
Nessuno script del repo passa una lista con una misura ripetuta (`aws/sulla_macchina.sh`, `banco/prove.sh`), quindi con le
corse vere non succede.

**B3 - BASSO. Il nome del file nel messaggio di awk per la matrice doppia non è provato** (mutante O8 sopravvive; per il
file vcpl-da sì). Solo il messaggio, l'uscita 2 resta.

**B4 - BASSO, fuori dal diff (c'era già).** Una cifra Unicode come `²` in una riga `coppie_da_` fa passare
`w.isdigit()` e rompe `int()`: python esce con **1** e una traccia (`ValueError: invalid literal for int() ... '²'`),
non con 2; awk esce con 2. Non sono numeri sbagliati, solo un'uscita diversa da quella promessa.

## Aperti
- Il comportamento con `gawk` (solo `mawk` qui): lo deciderebbe `prova_otto.sh` con `gawk` installato, che non ho
  installato perché è un pacchetto di sistema.

## Esito

**PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO (M1), 4 BASSI (B1-B4).
