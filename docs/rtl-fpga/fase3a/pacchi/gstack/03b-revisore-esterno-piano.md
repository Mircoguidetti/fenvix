# Revisore esterno indipendente, giro 3: `PIANO-PACCHI.md` (commit 67a10ff8, 22/12/2026)

Domanda ricevuta: seguendo il piano, `pacchi=False` non cambia niente e `pacchi=True` compila senza fermarsi su
circuiti validi, con programmi giusti e ogni pacco nella FPGA di tutti i suoi contatori? Le prove scritte lo
dimostrerebbero? Ho ricevuto solo i file e la domanda; non ho letto niente in `docs/rtl-fpga/fase3a/pacchi/gstack/`
(ho visto solo i nomi dei file con un `ls`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (codice letto):** `compila_fpga.py` (tutto), `dividi_fpga.py` (tutto), `anticipa.py` (tutto),
  `catene_mux.py` (tutto), `test/test_compila_fpga.py` (tutto), `a2/impacchetta.py` (tutto), `a2/misura.py` (tutto),
  `a2/uguali.py` (r. 1-80).
- **Verificato (prototipo mio, eseguito):** ho scritto i passi 1-3 del piano come li leggo (`compila_fpga_pacchi`:
  divisione `d0` su `anticipa(catene_mux(f))`, `impacchetta` con i contatori divisi per FPGA di `d0` e gli esclusi
  del passo 2, poi `compila_fpga` con `fissa_per`/`padroni_pacchi` di `misura.py` importati com'è). Nessun file del
  repo modificato: `impacchetta.gruppi` sostituita solo in memoria. Generatore mio di circuiti a caso con 1-3 bus di
  1-20 contatori (15% da 2 bit), contatori preferiti negli indirizzi delle letture, letture in catena, letture non
  anticipabili, F 2/4/8, k 2/4, L 1/3/14, `catene` vero 80%, `solo_tagliate` vero 70%, divisione KaHyPar, a caso
  (funzione) o oggetto `DivisioneFpga`. Confronto a ogni ciclo con l'interprete della fase 1 sul FNX-IR di partenza
  (contatori letti dal loro bit) e controllo "FPGA giusta" nel `doc` (padrone di ogni pacco = FPGA di `d0` di tutti i
  suoi contatori; ogni altro registro non `anticipa/` nella sua FPGA di `d0`).
- **NON verificato:** il 64 core (prova 5: non l'ho rifatta, 15-20 min per k; non ho caricato i `.pkl` della
  divisione di oggi trovati in `/tmp`, fatti da altri processi); i casi della fase 1 (`--fase1`, servono CIRCT e
  Verilator); il modello C++ (`DOPPIO`); `uguali.py` esteso, che non esiste ancora.

## Risultati delle prove eseguite

Script in una cartella temporanea (`mktemp -d`, `/tmp/rev03b.ZM9G`), python `/home/claude/strumenti/venv/bin/python -I`.

| Prova | Risultato |
| --- | --- |
| `prova.py 3000 1000` (passi 1-3 con esclusione) | **3.000 su 3.000 giusti** e nella FPGA giusta; 16.295 pacchi; 4.715 bus divisi fra più FPGA; 13.669 contatori esclusi; 0 fermate (4 min 29 s) |
| `prova.py 300 100` | 300 su 300 |
| `prova.py 40 0 --senza-esclusione` (controllo che il generatore trovi R1) | 38 giusti, **2 fermate** `ErroreDividiFpga: pozzi dello stesso vertice in due FPGA: ('r', 'anticipa/53')` (semi 9 e 35) |
| esclusione **senza** seguire le catene di letture, 600 semi | 600 su 600: seguire le catene non serve (ogni lettura nella catena è a sua volta anticipabile e il suo indirizzo è già guardato), ma non fa danni |
| senza contatori (`test_anticipa.circuito`, 60 semi, KaHyPar e a caso): sha256 di `doc`+`prog` con `pacchi=True` e `pacchi=False` | **60 su 60 uguali** (`info['divisione']` diventa `fissa` invece di `kahypar`/`a caso`/`guardia`: non è nel `doc`) |
| F = 1, 40 semi con contatori | 40 su 40 giusti |

Quindi il cuore del piano regge: la regola di esclusione del passo 2 basta (con catene, `solo_tagliate` vero e falso,
`catene=False`), nessun pacco a cavallo di due FPGA, programmi uguali all'interprete. Restano i rilievi sotto.

## Rilievi

### Confermati (provati)

**M1 — MEDIO. `pacchi=True` si ferma su circuiti validi in quattro casi che le prove del piano non contengono.**
`impacchetta.py` si ferma (`ErroreA2`) se un contatore è il `next` diretto di un registro (r. 82-84), è un'uscita
(r. 85-87), entra direttamente in una scrittura di memoria (r. 88-91), o se un bus ha buchi negli indici (r. 63-65).
Il piano (passo 5) accetta la fermata; il generatore della prova 3 ("più bus, indici 0..N-1, alcuni da 2 bit, alcuni
nell'indirizzo di una lettura") non contiene questi casi, quindi le prove non lo mostrerebbero. Prova (`fermate.py`,
circuito di 2 contatori, F = 2, k 1):
```
next       pacchi=False: compila e giusto | pacchi=True: SI FERMA ErroreA2: b/tl2axi4/count_0: è il next diretto di r
uscita     pacchi=False: compila e giusto | pacchi=True: SI FERMA ErroreA2: b/tl2axi4/count_1: è l'uscita o
scrittura  pacchi=False: compila e giusto | pacchi=True: SI FERMA ErroreA2: un contatore entra in una scrittura della memoria m
buco       pacchi=False: compila e giusto | pacchi=True: SI FERMA ErroreA2: bus b: indici mancanti [0]
nessuno    pacchi=False: compila e giusto | pacchi=True: compila, giusto, pacchi ['b/tl2axi4/count_pacco_0']
```
Non dà programmi sbagliati e sul 64 core non succede (A2 l'ha impacchettato), per questo MEDIO e non ALTO. Ma alla
domanda "compila senza fermarsi su circuiti validi?" la risposta è **No** in questi casi (un `RegNext` di un
contatore, o un contatore tolto da firtool, bastano). Correzione semplice: trattare quei contatori come gli esclusi
del passo 2 (restano registri da 1 bit; per un bus con buchi si impacchettano gli indici che ci sono, o si lascia il
bus com'è), e aggiungere i quattro casi alla prova 3.

**M2 — MEDIO. Con la divisione data come funzione il piano perde il controllo dell'impronta.** `compila_fpga`
controlla l'impronta sia per la funzione sia per l'oggetto (`compila_fpga.py` r. 218: `if divisione is not None and
d.impronta != DF.impronta(g)`). Il piano lo rimette solo per l'oggetto (passo 3, "R6"); con la funzione, `d0 =
divisione(g0)` (passo 1) non è controllata, e la `compila_fpga` finale riceve la funzione `fissa_per`, che fa la
divisione sul FNX-IR giusto e passa sempre il controllo. Prova (`impronta.py`, il caso di
`test_compila_fpga.divisione_sbagliata`, divisione fatta su `anticipa(f)` di un circuito con catene, data come
funzione):
```
pacchi=False: ErroreCompilaFpga: la divisione data è fatta su un altro FNX-IR (impronta diversa) ...
pacchi=True: ACCETTATA
programma giusto contro l'interprete; impronta d0 c369ce245cba impronta g0 beed9a54b0b7
```
Il programma resta giusto, ma `pacchi=True` accetta quello che `pacchi=False` ferma, e `dove` si calcola da
`d0.fpga_reg` con id di un altro FNX-IR. Correzione: controllare `d0.impronta == DF.impronta(g0)` in tutti e due i
casi, e aggiungere "funzione con impronta sbagliata" ai mutanti/prove.

**M3 — MEDIO. Il mutante "`dove` ignorato" non può essere preso dalla prova della FPGA giusta, come chiede la prova
6.** Il passo 3 usa `padroni_pacchi` di `misura.py`, che si ferma (`ErroreMisura`) appena i contatori di un pacco
stanno in FPGA diverse (`misura.py` r. 70-72). Quindi con `dove` ignorato il programma non arriva mai al controllo
della FPGA giusta. Prova (`mutante_dove.py`, 200 semi, mutante = impacchettamento per bus come oggi, esclusione
tenuta): `{'fermato da padroni_pacchi': 152, 'passa': 48}` (i 48 sono equivalenti: ogni bus in una FPGA). La frase
della prova 6 "deve essere preso dalla prova della FPGA giusta, non per caso da una fermata" non si può soddisfare
con questo passo 3. Correzione: scrivere che "`dove` ignorato" è preso dalla fermata di `padroni_pacchi`, e per la
prova della FPGA giusta usare un mutante che ci arriva (per esempio padrone del pacco = FPGA del suo primo contatore,
senza fermata).

**B1 — BASSO. Il piano non dice che `compila_fpga_pacchi` restituisce la mappa contatore -> (pacco, bit).** Con
`pacchi=True` il `doc` non ha più i nomi dei contatori impacchettati (ha `count_pacco_<n>`); chi legge i registri per
nome (per esempio `fase3/programmi/prova_v2.py`, `fase3/modello/modello_rif.py`, grep `['registri']`) e la stessa
prova 3 ("ogni contatore letto dal suo bit") ne hanno bisogno. Va scritto nella firma (o in `info`).

**B2 — BASSO. Contraddizione interna su `fissa_per`.** La stima dice "modulo comune per `fissa_per`"; il passo 3
dice "importati da lì com'è" da `misura.py`. Va scelta una delle due.

### Corretti (punti del piano che ho controllato e che reggono)

- `pacchi=False` = `compila_fpga(f, F, **kw)`: per costruzione; la prova 1 basta.
- Regola di esclusione del passo 2: basta (3.000 su 3.000 con catene di letture, `solo_tagliate` vero/falso,
  `catene=False`); senza esclusione il mio generatore ritrova R1. Con `solo_tagliate` la seconda divisione
  (`compila_fpga.py` r. 228-229) resta coerente: una lettura non tagliata ha il suo D letto solo nella FPGA della
  memoria, quindi il `memr` che torna nel `next` di un pacco è già nella FPGA del pacco.
- "Seguendo anche le catene di letture" non è necessario (provato: 600 su 600 senza), ma è innocuo.
- `catene_mux` trova le stesse catene prima e dopo l'impacchettamento (i conteggi delle letture non cambiano), e
  l'ordine dei `memr` resta lo stesso, quindi `fissa_per` abbina bene i registri `anticipa/<n>` (provato
  indirettamente: 3.000 compilazioni con catene).
- Pacco a cavallo di due FPGA: mai (controllo FPGA giusta su 4.715 bus divisi).
- Divisione come oggetto, con il controllo dell'impronta su `g0`: funziona (un terzo dei 3.000 casi).
- Senza contatori `pacchi=True` = `pacchi=False` (60 su 60, sha256).

### Aperti

- Prova 5 (64 core): non rifatta. Dà gli stessi VCPL di A2 (4.605 e 5.266, che ho riletto in
  `risultati/a2-misura/A2-k{96,80}-a-a0.txt`) solo se ogni bus del 64 core sta in una FPGA in `d0`, così
  l'impacchettamento per FPGA dà gli stessi gruppi e gli stessi nomi `count_pacco_<n>`. Se un bus avesse più pacchi in
  FPGA diverse, l'ordine dei numeri `<n>` fra FPGA (il piano non lo fissa) potrebbe cambiare i nomi e quindi il
  programma. Non l'ho verificato sul 64 core.
- Nella prova 4, se si usa la stessa funzione a caso con un `random.Random` condiviso per le due chiamate (come fa
  `test_compila_fpga.confronta`), le due divisioni sono diverse: serve una funzione nuova per chiamata (io ho fatto
  così).

## Esito

**PULITO**: zero CRITICO, zero ALTO provati. Tre MEDIO (M1 fermate su circuiti validi non coperte dalle prove, M2
impronta non controllata con la divisione come funzione, M3 mutante "`dove` ignorato" che non arriva alla prova della
FPGA giusta) e due BASSO (B1 mappa non restituita, B2 contraddizione su `fissa_per`), da correggere o da scrivere con
il motivo.
