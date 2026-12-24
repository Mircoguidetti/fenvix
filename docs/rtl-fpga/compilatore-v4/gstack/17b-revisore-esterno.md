# 17b — Revisore esterno, giro 7 (23/12/2026)

Oggetto: `git diff 09e0b357 3e218e8e` su `lab/rtl-fpga/compilatore-v4` e `docs/rtl-fpga/compilatore-v4` (senza `gstack/`).

**Esito: NON PULITO. Critici 0, alti 5, medi 5, bassi 2.**

Nessun programma sbagliato trovato e nessun difetto nel compilatore: oggi rispetta tutte le regole qui sotto. I cinque alti sono dello stesso tipo dei giri 5 e 6:
una regola scritta nel §3 si può togliere dal codice e tutte le prove di `prove.py` restano verdi. Anche `coverage_check.py` è verde: il metodo nuovo ne trova molte, non tutte.

## Cosa ha verificato / cosa NON ha verificato
**Verificato** (in una copia in `/tmp/rv-c7es`, al più 2 processi):
- `coverage_check.py rules`: passa. `coverage_check.py errors`: uscita identica al log `coverage-errors.txt`.
- 24 guasti miei, scelti leggendo il §3. Prima contro le prove di `coverage_check._tests`; quelli non visti (tranne tre che non rompono una regola, vedi in fondo) contro `prove.py` vero:
  `mano morti comando divisione uguale caso riparto disco`, con i numeri di serie (2.000 circuiti in `caso`).
- Sui codici guasti dei cinque alti e di M5 ho rifatto anche i 164 guasti di `prove.py guasti`: tutti presi, nessun "SFUGGITO", nessuna riga cercata che manca (come sono messi insieme: in fondo).
- 160 dei mutanti elencati in `mutants.txt` (moduli del compilatore), ognuno su 134 circuiti: programma e rifiuti confrontati con quelli del codice buono. Nessuno perde un chip valido su quei circuiti. Dove il motivo dice
  "stesso risultato" il programma è uguale; cambia solo dove il motivo parla di stima o di scelta fra pari.
- `controlla4.py` contro il modello della ISA su 140 programmi finiti e 27 tipi di danno che `coverage_check.py` non prova.
- Conti: 1.359 mutanti, 230 in elenco (37 di `controlla4`), 1.129 visti; 164 guasti; 64 pezzi, 55 + 9; 19.504 `SEND`; 124 e 121 circuiti. Tornano con log e codice.

**NON verificato:**
- `coverage_check.py mutants` intero (dura un'ora): ne ho rifatto solo un modulo, `tempi`.
- I 164 guasti li ho rifatti con i primi 100 semi per guasto, non 300 (uno, raro, con i semi 100-199).
- La prima metà del confronto dei mutanti si è fermata al mio limite di 480 s, quasi alla fine: qualcuno dei suoi 80 può mancare.
- P3, P7, P8: non rifatte. Il compilatore non è cambiato in questo giro (nel diff cambia solo `controlla4.py`).

## Rilievi

### A1 — ALTO — §3.4: "Senza istruzioni urgenti (F = 1) resta un passo solo, uguale a oggi"
**Dove.** `dividi4.py`, `_pezzi`; `prove.py`, `uguale_uno`; `rules.txt`, guasto "with F 1 two steps differ from today".
**Guasto.** Prima di `if not urg:` ho aggiunto `eps *= 1.2 if passi == 2 and not urg else 1`.
**Prova.** Contro il compilatore della fase 2, F = 1, 120 circuiti, con la divisione in due passi (quella di serie):

| | uguali a oggi | diversi |
| --- | --- | --- |
| codice buono | 120 | 0 |
| codice guasto | 82 | **38** (per esempio VCPL 213 invece di 228) |

Con il guasto: 8 prove su 8 "TUTTO BENE", 164 guasti su 164 presi.
**Perché.** `uguale_uno` confronta solo con `passi = (1,)`, e la frase del piano parla proprio dei due passi con F = 1. Il guasto nominato in `rules.txt` cambia il seme anche con un passo, quindi non prova questo caso.
**Conseguenza.** Per ogni chip con una FPGA e le opzioni di serie, la divisione può smettere di essere quella di oggi senza che nessuno se ne accorga.
**Correzione.** In `uguale_uno`, con F = 1, compilare anche con `passi = (2,)` e pretendere lo stesso programma. Più il guasto.

### A2 — ALTO — §3.4: memoria senza istruzioni "dove c'è posto, **contando le sue parole**"
**Dove.** `dividi4.py`, `_memorie_n`, riga `sole[m] = p`.
**Guasto.** `sole[m] = d['P']`: conta le voci, non le parole (una voce di 48 bit è fatta di 3 parole).
**Prova.** 4 memorie da 48 bit × 5.000 voci, tre senza istruzioni, toro 4 × 1, N 2, stato tenuto:
- codice buono: compila, VCPL 179, uguale all'interprete;
- codice guasto: `NON COMPILATO ... memoria locale oltre 32768 parole`.

Prove tutte verdi, 164 guasti presi.
**Perché.** Tutte le memorie grandi di `limiti` (`chip_memorie`, `idle_memories`) sono da 16 bit: lì voci e parole sono lo stesso numero.
Lo strumento non cambia le moltiplicazioni, quindi non lo vede (`p = d['P'] * d['n']`).
**Conseguenza.** Un chip valido con memorie larghe, come quelle dei chip veri, non si compila più.
**Correzione.** Mettere il caso qui sopra in `limiti`, più il guasto. In `Mutant` aggiungere la moltiplicazione (togliere un fattore).

### A3 — ALTO — §3.1: "I nomi tolti si scrivono in `NOME.tolti.txt`"
**Dove.** `compila4.py`, `_fronte`.
**Guasto.** Dal file si tolgono i nomi delle memorie (`tolti = [n for n in tolti if n not in nomi_mem]` prima di scriverlo).
**Prova.** Riga di comando vera, chip con un registro morto e una memoria morta. Codice buono: `morto_reg morta_mem`. Codice guasto: solo `morto_reg`. Prove tutte verdi, 164 guasti presi.
**Perché.** Il file lo legge solo `opzioni`, e il suo chip ha solo registri morti. `caso` guarda la lista in memoria, `disco` non apre il file.
**Conseguenza.** Il debug direbbe "non esiste" di una memoria tolta: è quello che la frase vuole evitare.
**Correzione.** In `disco_uno` confrontare `NOME.tolti.txt` con `info['tolti']` di `compila`.

### A4 — ALTO — §3.1: "Se nessuna uscita dipende da uno stato il compilatore si ferma **e lo dice**"
**Dove.** `compila4.py`, `main`, l'ultimo `except`.
**Guasto.** `except morti.ErroreMorti: sys.exit(0)`.
**Prova.** Chip con la sola uscita costante (come i nostri Rocket), riga di comando vera, senza `--osserva`:
- codice buono: `NON COMPILATO: nessuna uscita del chip dipende da un registro ... Usare --osserva NOME oppure --tieni-stato-morto`, uscita 1;
- codice guasto: nessun messaggio, **uscita 0**, nessun programma.

Prove tutte verdi, 164 guasti presi.
**Perché.** `prova_morti` prova la funzione `morti.togli`; nessuna prova passa questo chip da `main`. Lo strumento non cambia gli `except`.
**Conseguenza.** È il primo errore che fa chi compila un Rocket senza opzioni; una CI leggerebbe "tutto bene".
**Correzione.** Un caso in `opzioni`: chip con la sola uscita costante, messaggio e uscita diversa da 0. Più il guasto.

### A5 — ALTO — §3.8: "Spostamento di alberi sulla FPGA più lenta, **come oggi**"
**Dove.** `compila4.py`, `sposta_una`, chiamata a `SP.sposta`.
**Guasto.** `SP.sposta(W, r['div'], prova, S=8, V=1, passi=1, errori=NON_STA)`: alberi di 8 istruzioni invece di 128, 1 salto invece di 4, 1 passo invece di 8.
**Prova.** Contro `compila_fpga(..., sposta=True)` della fase 2, 60 circuiti con F 1 e 2:
- codice buono: 60 uguali su 60, istruzione per istruzione;
- codice guasto: 2 diversi (uno: 267 cicli invece di 266).

Prove tutte verdi, 164 guasti presi.
**Perché.** P1 spegne sempre lo spostamento. `caso` guarda quale FPGA si sposta e che il VCPL scenda, non che lo spostamento sia quello di oggi. In `rules.txt` nessun guasto della riga rompe "come oggi".
**Conseguenza.** Piccola su questi circuiti (l'opzione è spenta di serie), ma è una regola scritta, dello stesso tipo dell'alto del giro 6 sulla divisione fra le FPGA.
**Correzione.** In `uguale_uno`, una parte dei semi con `sposta=True` da tutte e due le parti: con il codice buono i programmi sono uguali (visto sopra). Più il guasto.

### M1 — MEDIO — `mutants.txt`: due motivi falsi
1. **`dividi4 | _pezzi | without term 2 | len(vs) <= k or not archi_u`**, motivo: "KaHyPar or `_a_mano` give the same partition". Falso: senza legami KaHyPar cade.
   Chip: 16 registri urgenti indipendenti, 2 FPGA, toro 2 × 2. Codice buono: compila, VCPL 38, uguale all'interprete. Con il mutante: `Segmentation fault`, uscita 139. È la regola "nessun iperarco, dove KaHyPar si ferma" del §3.4.
   `prove.py` però lo vede: `caso` muore (codice -11) nei semi 575-599 e `riparto` nei semi 125-149. Per questo non è un alto.
   `coverage_check.py` non lo vede perché usa solo i semi 0-299 di `caso` e 0-99 di `riparto` (più 105 e 216).
2. **`controlla4 | controlla_fpga | without term 1 | posto[0] != p or fine(...) != v`**, motivo: "this damage always gives another error too". Falso: con una parola di un'uscita messa in una FPGA che non c'è,
   il controllo buono rifiuta 15 volte su 15, il mutante accetta 15 volte su 15.

**Conseguenza.** I motivi si scrivono a mano e nessuno li prova: un motivo sbagliato nasconde una riga che serve.
**Correzione.** Togliere le due righe dall'elenco e aggiungere i due casi (il chip qui sopra in `limiti`, il danno in `DAMAGES`). Provare i mutanti in elenco anche con i 2.000 circuiti di `caso`.

### M2 — MEDIO — `coverage_check.py errors` è verde anche se il controllo accetta programmi rovinati
**Dove.** LEGGIMI: `errors` fallisce con "un programma rovinato che il controllo accetta e il modello della ISA no". Vale solo per i 39 tipi di danno in elenco.
**Prova.** 140 programmi finiti. Accettati da `controlla4` e rifiutati dal modello:

| Danno | accettati |
| --- | --- |
| un'uscita con una parola in più | 140 su 140 |
| un'uscita con una parola in meno | 29 su 140 |
| un ingresso con una parola in più, o un ingresso che il chip non ha | 140 su 140 |
| lo stesso core scritto due volte | 139 su 140 |
| un core, un registro o una memoria in una FPGA che non c'è | 140 su 140 |
| un registro iniziale con numero negativo; una tabella di 31 voci | 140 su 140 |
| lo stesso posto due volte in una casella, o una casella ripetuta | 105 su 105 |

L'uscita con una parola in meno passa perché `zip(doc['uscite'][n]['parole'], attesi)` si ferma alla lista più corta.
**Conseguenza.** Nessun programma sbagliato esce: `scrivi_file` li rifiuta tutti. Ma sono dello stesso tipo dei "tre controlli che mancavano" del RISULTATI, quindi non erano solo tre.
Non ho trovato programmi giusti rifiutati.
**Correzione.** Confrontare la lunghezza delle parole di uscite e ingressi e i nomi degli ingressi. Per il resto scrivere nel LEGGIMI che la forma del documento la guarda il modello.

### M3 — MEDIO — "ogni riga del codice" non è vero
**Dove.** RISULTATI §4: `coverage_check.py` "fallisce se una regola, un errore del controllo o una riga del codice restano senza prova". PIANO P6: "ogni riga del compilatore cambiata a macchina è vista da una prova". RISULTATI, in cima: "un programma prova che le prove bastano".
**Prova.** Contate con `ast` le istruzioni semplici degli otto moduli del compilatore: 588, di cui **319 senza nessun mutante** (`compila4` 88 su 166, `registri4` 89 su 172).
Lo strumento non cambia moltiplicazioni, `except`, assegnazioni, argomenti delle chiamate, `while`, confronti doppi (`1 <= F <= 8`), né prova un `if` sempre vero. A1-A5 stanno tutti lì, con `coverage_check.py` verde.
**Conseguenza.** Chi legge crede che non manchi niente.
**Correzione.** Scrivere quali cambiamenti fa e quante righe non tocca; aggiungere almeno moltiplicazioni, argomenti delle chiamate ed `except`. Togliere "prova che le prove bastano".

### M4 — MEDIO — `mutants` è verde anche se le prove sono rotte
**Dove.** `coverage_check.py`, `mutants`: non prova mai il codice non cambiato.
**Prova.** Nella copia ho reso `a_mano` sempre rossa e ho tolto da `mutants.txt` le 9 righe di `tempi`: quei 9 cambiamenti dovevano uscire "NOT SEEN". Uscita: `mutants: 34, listed 0, to try 34`, `seen by: {'caso': 19, 'mano': 15}`, **`ALL GOOD`**, uscita 0.
**Conseguenza.** Una prova che fallisce per un altro motivo (memoria, tempo, disco) fa sembrare visto ogni mutante che ci arriva. Nel log salvato non è successo: con il codice buono tutte le prove di `_tests` passano (rifatte, 58 s).
**Correzione.** Prima dei mutanti, `try_mutant((modulo, -1))` deve dare "nessuno se ne accorge"; se no, errore.

### M5 — MEDIO — §3, "Il programma (P, 4.096 parole) ... resta una costante": il P scritto nel documento non lo guarda nessuno
**Dove.** `documento.py`, `_documento`, `'P': P_MAX`; `compila4.py`, `ferma_se_sbagliato`.
**Guasto.** `'P': 65535`. **Prova.** Il documento uscito dice P 65535; prove tutte verdi, 164 guasti presi.
**Conseguenza.** Il limite vero resta (lo guarda `documento.parte`), quindi non è un alto. Ma `controlla4` prende P dal documento, e lì il suo controllo sulla lunghezza non vale più niente.
**Correzione.** Aggiungere P ai parametri di `ferma_se_sbagliato`.

### B1 — BASSO — `rules.txt`: un abbinamento che non rompe la frase
La riga "con le regole nuove (memorie ferme, due parti)" del §3.8 nomina tre guasti: il riparto cambia la divisione, il riparto si fa quando non si deve, ci si ferma se non si può partire. Nessuno muove una memoria né toglie una delle due parti.
"Memorie ferme" sta in `fase2/compilatore/sposta.py` (`if vs & con_mem`), fuori da questo codice.
**Correzione.** Scriverlo come motivo, o aggiungere un guasto vero.

### B2 — BASSO — "`prove.py` circa 7 minuti" non torna con i log
LEGGIMI e PIANO §4 dicono circa 7 minuti con 4 processi. I log dello stesso giro: guasti 543 s, più 29 + 8 + 29 + 10 + 13 + 34 s = **666 s, 11 minuti**, senza contare `mano`, `comando` e `morti`.
**Correzione.** "circa 12 minuti".

## Guasti miei che le prove prendono
- Il motivo di un seme tagliato; un seme che non sta e ferma tutto.
- Due passi, seme o tutti i core solo con N 1.
- Un solo ritardo per il rimedio (a); un solo core per riparto.
- Tetto della pipeline o della rete tolto dal riparto.
- Metà del lavoro urgente; memorie fuori dai posti fissi su tori di una riga; una memoria di N 1 con il limite sbagliato; seme cambiato con F = 1.

Non visti ma non contati: il secondo passo della divisione con seme sempre 1; il primo conto di tutte le memorie in voci invece che in parole (nei tre chip che ho provato cambia solo il messaggio); "due passi" senza urgenti per la strada di `ridividi` (stesso programma di oggi in 120 casi su 120). Il piano non li vieta.

## Come rifarlo
Copiare la cartella con i collegamenti alle altre, cambiare la riga indicata, lanciare `prove.py` (`mano morti comando divisione uguale caso riparto disco`, poi `guasti`).
A2, A3, A4, A5 e M5 li ho provati insieme nello stesso codice; A1 da solo.
Con una prima versione di A1 (`eps` doppio) il guasto "posti sul toro scelti senza guardare il traffico" non veniva preso, per caso: per questo ho usato 1,2, che passa tutto.
I 164 guasti per A2-A5 e M5 li ho rifatti con dentro anche quella prima versione di A1: 163 presi; quello sul traffico l'ho rifatto senza A1, ed è preso.
