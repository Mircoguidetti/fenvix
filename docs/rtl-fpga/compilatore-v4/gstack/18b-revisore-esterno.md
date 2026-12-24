# Giro 8, revisore esterno: compilatore v4, prima parte (24/12/2026)

**Esito: PULITO. Critici 0, alti 0, medi 3, bassi 2.**

Nessun programma sbagliato uscito, nessuna caduta su un chip valido, nessuna regola del §3 che si possa togliere con tutte le prove verdi.
I tre medi sono frasi e prove, non difetti del compilatore.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (comandi eseguiti in una copia, `/tmp/rv-c8es`):**
  - letto tutto il codice (`compila4`, `morti`, `fronte`, `dividi4`, `tempi`, `registri4`, `documento`, `processi`, `controlla4`, `golden`, `coverage_check`) e `prove.py`, tranne parte dell'elenco dei guasti;
  - 8.359 circuiti a caso miei (generatore scritto da me, diverso da quello delle prove: tutte le operazioni tranne le divisioni, larghezze 1-100, memorie profonde 1-300, F 1-8, N 1-8, L 1-14);
  - `golden.py`, `coverage_check.py errors` e `rules`; `prove.py` a parti (`riparto`, `caso`, `disco`, `comando`, `uguale`, `golden`, `mano`) sul codice cambiato;
  - 19 cambiamenti miei del codice, provati con la sequenza di prove di `coverage_check.py mutants` (due anche con le prove intere); 15 voci di `mutants.txt` rifatte con la prova intera che le riguarda (`riparto` o `disco`);
  - Rocket piccolo ricompilato con F 1, 4 e 8, e quello con F 8 eseguito 12.000 cicli;
  - i numeri del RISULTATI contro i log, rifacendo i conti di P3, P4, P7 e P8 con un programma mio.
- **NON verificato:**
  - `prove.py` intero in una volta e `guasti` (636 s con 4 processi): letti i log, 173 presi su 173 in tutti e due;
  - `coverage_check.py mutants` intero (3 ore, escluso dal compito);
  - P7, P8, 3x3 e PicoRV32: non rieseguiti, solo log e rapporti;
  - la frase "PicoRV32 ricompilato oggi ... uguali byte per byte" (RISULTATI §4): in `risultati/` non ho trovato un log che la mostri, e il chip sta in una cartella che non dovevo toccare.

## Rilievi

### MEDIO 1. Il limite sulle memorie è più largo di quello scritto
`lab/rtl-fpga/compilatore-v4/LEGGIMI.md:36-37`; codice `dividi4.py`, `_memorie_n`, e `o8.assegna`.

Il LEGGIMI dice che il compilatore può rifiutare memorie che ci starebbero solo se sono **senza istruzioni** e se riempiono **quasi tutto** ("nel caso trovato, il 98 %").
Succede invece anche con memorie lette e scritte (visto al 90 %), e con quelle senza istruzioni già all'85 %. Due core con memoria, `ci stanno` contato provando tutte le sistemazioni:
```
con istruzioni [14833, 13288, 9182, 11031, 10551] 89.9% toro 4x1 N 2 ci stanno: True -> FPGA 0: nessun candidato sta nei limiti: [(1, 2, 'ErroreDividi: le memorie (58885 parole) non stanno in 2 core da 32768 parole'), (2, 2, 'ErroreDividi
con istruzioni [14833, 13288, 9182, 11031, 10551] 89.9% toro 8x1 N 4 ci stanno: True -> compila
senza istruzioni [11960, 11960, 10977, 10977, 10158] 85.5% toro 4x1 N 2 ci stanno: True -> FPGA 0: nessun candidato sta nei limiti: [(1, 2, 'ErroreDividi: le memorie non stanno in 2 core da 32768 parole'), (2, 2, 'ErroreDividi: le memorie no
senza istruzioni [11960, 11960, 10977, 10977, 10158] 85.5% toro 8x1 N 4 ci stanno: True -> FPGA 0: nessun candidato sta nei limiti: [(1, 2, 'ErroreDividi: le memorie non stanno in 2 core da 32768 parole'), (2, 2, 'ErroreDividi: le memorie no
senza istruzioni [10489, 11071, 11705, 12476, 10969] 86.5% toro 4x1 N 2 ci stanno: True -> FPGA 0: nessun candidato sta nei limiti: [(1, 2, 'ErroreDividi: le memorie non stanno in 2 core da 32768 parole'), (2, 2, 'ErroreDividi: le memorie no
senza istruzioni [10489, 11071, 11705, 12476, 10969] 86.5% toro 8x1 N 4 ci stanno: True -> FPGA 0: nessun candidato sta nei limiti: [(1, 2, 'ErroreDividi: le memorie non stanno in 2 core da 32768 parole'), (2, 2, 'ErroreDividi: le memorie no
```
Correzione: scrivere che vale per tutte le memorie, e che si è visto già all'85 %. Oppure, prima di rifiutare, provare una seconda sistemazione (con poche memorie, tutte).

Perché non è alto: la sistemazione è un'euristica dichiarata, come i rimedi dei registri. Il rifiuto ha il suo motivo, non esce niente di sbagliato, e con più core si compila.
Presa alla lettera, la regola "un chip valido che non si compila" lo farebbe alto: chi decide deve saperlo.

### MEDIO 2. Nessuna prova guarda che una compilazione tenga occupato il suo nome
`compila4.py:269`; `prove.py:1131` e `1369`; `LEGGIMI.md` ("Due compilazioni insieme con lo stesso `--uscita` non si possono fare").

Le due prove del nome occupato lo tengono occupato **loro** (`with C.togli_vecchi(u)`). Se il compilatore lascia il nome subito, restano verdi:
```
-    with togli_vecchi(uscita):
+    togli_vecchi(uscita).close()
+    if True:
comando: TUTTO BENE   disco: TUTTO BENE   golden: TUTTO BENE   caso (1.000): TUTTO BENE   rules: ALL GOOD
sequenza di `mutants` per compila4: nessuna prova se ne accorge
```
Con quel cambiamento la seconda compilazione parte e cancella i file della prima, che si ferma con codice 1. Con il codice vero:
`NON COMPILATO: o/k: un'altra compilazione sta scrivendo con questo nome`, e la prima finisce.

Il codice di oggi è giusto. Non è una regola del §3, quindi non è alto.
Correzione: una prova che lancia una compilazione vera e, mentre corre, ne lancia un'altra con lo stesso nome.

### MEDIO 3. La prima voce di `mutants.txt` è un errore vero, e una prova lo vede
`mutants.txt:1-2` (`a + k + Rn <= R` che diventa `<`, in `registri4.sistema`); `LEGGIMI.md` (riga di `mutants.txt`).

Il LEGGIMI dice che l'elenco contiene i cambiamenti "che nessuna prova vede, ognuno con il motivo per cui non è un errore". Qui sono false tutte e due le cose:
- è un errore: un chip valido viene rifiutato. `circuito_largo`, seme 4403, toro 4 × 3, R 16, Rn 4, L 14: `original ok 299; mutant refused: dopo 8 giri`. Il motivo scritto lo ammette ("or refuses it");
- una prova lo vede: `prove.py riparto` dà `seme 238: al rimedio b vanno [0], attesi []`, `NON PASSA: ['riparto']`.

Lo stesso per `togli_vecchi | without the last | ('.fnxp.json', ...)`: `prove.py disco` lo vede (`seme 12: dopo un rifiuto resta il programma di prima: ['.tolti.txt']`).
La causa: `coverage_check.py` (`_tests`, riga 821) prova meno semi di `prove.py` (riparto 40 invece di 500, disco 10 invece di 200), e i documenti non lo dicono.

La regola del §3.6 è protetta, quindi non è alto. Correzione: aggiungere i semi 238 (riparto) e 12 (disco) a `_tests`, togliere le due voci, scrivere che `mutants` usa meno semi.

### BASSO 1. Due motivi falsi in `mutants.txt`
- `fronte | _una | if never | nome is None`: "the piece comes back from the process instead of from the file". Non torna niente dal processo: il pezzo si scrive su file come prima. Il motivo vero è che `_una` ha un solo chiamante (`fronte.py:117`), che dà sempre un nome.
- `controlla4 | controlla_scambi | without the last argument | porta.get(o, {})`: "this damage always gives another error too". Con una casella di una FPGA che non esiste e con una destinazione, l'originale dà due errori; quello cambiato cade: `AttributeError 'NoneType' object has no attribute 'get'`. Si ferma lo stesso, ma non per il motivo scritto.

### BASSO 2. "3.162 istruzioni cambiate a macchina"
RISULTATI §1, riga di `coverage_check.py`. Sono 3.162 **cambiamenti**, spesso più di uno per istruzione, come dicono il §4 e il log (`mutants: 3162`).

## Punti confermati
- **Domanda 1.** Circuiti miei: 7.543 compilati ed eseguiti uguali all'interprete, 448 senza stato vivo, 368 rifiutati perché i registri non bastavano (R piccolo), **0 sbagliati, 0 caduti**. Le divisioni (`divu`, `divs`, `modu`, `mods`) si rifiutano: limite della legalizzazione della fase 2, con il suo messaggio.
- **Domanda 2.** Cambiamenti miei visti: `--osserva` che non segue il `next` o le scritture; una scrittura di memoria persa; fermata solo sui registri; divisione fra le FPGA rifatta; tolleranza del lavoro urgente; posti con memoria in meno; rimedio (a) con le copie; ritardo dei `SEND` senza la durata; tetto sulla somma tolto.
  Non visti da quella sequenza (non li ho rifatti con `prove.py` intero), e non contati come rilievi: l'ordine dei numeri delle caselle (il piano non lo scrive) e soglie inventate che valgono solo in casi scelti da me (una rete con 40 o più vertici, memorie da più di 48 bit, `R` uguale a 2.048, VCPL oltre 1.000, limite del programma solo con F > 1). La regola intera, tolta, viene presa. Riprovare gli alberi di una FPGA già spostata sfugge a `golden`, ma lo prende `caso`.
- **Domanda 3.** `golden.py`: 542 casi uguali, 27 s con 2 processi. `errors`: 20.130 programmi rovinati, 1.278 accettati, 48 tipi su 48. `rules`: 64 pezzi, 55 + 9. Come nei documenti. Le istruzioni che `mutants` non tocca sono testi, messaggi, costanti dei moduli, `return` vuoti e aperture di file.
- **Domanda 4.** Tornano con i log: P1, P2, P3, P4, P6, P7 (3.603 e 3.594; 935/193 e 937/194; 3.190 e 3.195), P8 (2.582, 2.614, 2.556; 488/174; 1.939; 198 su 256; 48 divisioni senza rimedi; da 2.614 a 2.961 con un seme), 3x3 (2.094, 2.086, 1.996, 3.399), 3.601 di confronto. Rocket piccolo rifatto: 1.517, 1.220 e 1.731, come scritto; con F 8 uguale all'interprete per 12.000 cicli.
- Il motivo "same result on all tori up to 24 x 24 and N up to 12" l'ho ricontato: 0 differenze per tutte e 6 le voci.
- Fra i due commit, dentro il compilatore è cambiato solo `controlla4.py`, come dice il RISULTATI.
