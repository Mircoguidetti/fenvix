# Revisore esterno (seconda opinione), giro 5 sul codice: opzione pacchi (22/12/2026)

Revisore: un'altra istanza di Claude, con solo i file e la domanda. Ramo `claude/agenti`, commit `dab27740`.
Non ho letto niente in `docs/rtl-fpga/fase3a/pacchi/gstack/` (tranne questo file, che ho scritto io).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (comandi eseguiti, temporanei in `/tmp/rev12b.yEVH/`):**
  - letti `compila_pacchi.py`, `prova_pacchi.py`, `mutanti_pacchi.py`, `prova_c64.py`, le parti usate di
    `a2/impacchetta.py`, `a2/misura.py` (`padroni_pacchi`, `fissa_per`), `a2/uguali.py` (`attesi`), e della fase 2
    `compila_fpga.py`, `anticipa.py`, `catene_mux.py`, `dividi_fpga.py`, `fase1/fnxir/fnx.py`;
  - 13 mutanti nuovi di `compila_pacchi.py`, eseguiti con la prova completa (`prova_spenta`, `prova_contatori`,
    `casi_apposta`, N 150), cioè quello che fa `mutanti_pacchi.tutta`;
  - 150 circuiti a caso nuovi (`circuito_con_contatori`, semi 777.000-777.149) con F 2, 3, 5, 6, 7 (la prova usa
    1, 2, 4, 8), k 1-3, L 1-14, KaHyPar / funzione / oggetto, catene e `solo_tagliate` a caso, alfa 0,5-2, con i
    controlli di `prova_pacchi.una` (programma eseguito contro l'interprete, FPGA giuste, `uguali`), più: se
    `pacchi=True` non sta in k core, `pacchi=False` deve non starci neanche lui;
  - la frase del documento sui casi che la prova chiede, con una prova eseguita (sotto, M1);
  - le uscite in `lab/rtl-fpga/fase3a/risultati/pacchi/` contro i numeri del documento; i 2 contatori larghi del
    64 core (`/tmp/a2/c64/rocket.fnx`: 2.242 registri `tl2axi4/count`, 2 da 4 bit, `count_64` e `count_65`;
    0 nomi `anticipa/` e 0 `count_pacco`); che nessun file di `lab/rtl-fpga/fase2` sia cambiato (ultimo commit
    del 18/12, l'opzione parte il 22/12).
- **NON verificato:**
  - `prova_c64.py` non l'ho rifatta (dura circa 50 minuti, come chiesto): i numeri del 64 core li ho solo
    confrontati con i file salvati, non rimisurati. Non so con certezza che `/tmp/a2/c64/rocket.fnx` sia il file
    usato da `prova_c64` (il conto 2.240 + 2 torna con `c64-k96.txt`);
  - non ho rifatto `prova_pacchi.py 1000` né `mutanti_pacchi.py 150` completi: ho rifatto la prova completa a N 150
    solo dentro i mutanti (prima di ogni mutante il codice è quello del commit);
  - il modello C++ e i casi della fase 1 (come il documento).

## Esito: **PULITO** (0 CRITICO, 0 ALTO; 1 MEDIO, 3 BASSI)

Nessun programma sbagliato trovato, nessun errore diverso da `ErrorePacchi` e da quelli di `compila_fpga`, nessun
`ErrorePacchi` fuori dai casi descritti.

## Rilievi aperti (provati)

### M1 — MEDIO: il documento dice che la prova chiede un contatore con next uguale a sé stesso o a un altro contatore; la prova non lo chiede

`RISULTATI-PACCHI.md`, sezione "Cosa ha verificato", elenca fra i casi che la prova "vuole almeno un caso di ognuno":
"un contatore con next uguale a sé stesso o a un altro contatore". Lo dice anche la docstring di `prova_pacchi.py`
("... contatori con next = sé stesso o un altro contatore, e alfa diverso da 1 (con N da 100 in su la prova chiede
che ognuno compaia almeno una volta)"). Il codice controlla solo
`('bus_divisi', 'con_catene', 'interni', 'zeri', 'doppi', 'fuori_regola', 'alfa')` (`prova_pacchi.py`, fine di
`prova_contatori`); nessun conto riguarda il next.

Prova: `/tmp/rev12b.yEVH/doc_next.py` sostituisce il generatore con uno che scarta ogni circuito in cui un
contatore è il next diretto di un contatore, poi esegue `prova_contatori(100)`:

```
contatori con next diretto a un contatore nei circuiti provati: 0
scartati durante la generazione: 714
prova_contatori(100) passa: {'compilati': 100, 'pacchi': 172, 'interni': 21, 'zeri': 6, 'doppi': 2, 'fuori_regola': 12, 'alfa': 3}
```

Se il controllo ci fosse, la prova si fermerebbe. Oggi il caso c'è (il generatore lo fa al 3 % + 3 % per
contatore, e il mutante 21 "next = sé stesso accettato" viene preso), ma la frase dice una garanzia che il codice
non dà. Correzione: aggiungere il conto (contatori con `next` in quelli dei contatori) alla lista dei controlli, o
togliere la frase dal documento e dalla docstring.

### B1 — BASSO: un mutante che toglie alfa dal secondo passo sfugge; `info['km1']` sbagliato non è controllato

Mutante di `compila_pacchi.py`, in `divisione_fissa`:
`return DF.dividi_fpga(g, F, alfa=alfa, fissa=fissa)` → `return DF.dividi_fpga(g, F, fissa=fissa)`.

`/tmp/rev12b.yEVH/mut.py 150 alfa_secondo_passo` → `alfa_secondo_passo: SFUGGE (88s)`.

Cosa cambia (`/tmp/rev12b.yEVH/km1.py`, F 4, k 2, L 3, catene, `solo_tagliate=False`, alfa 3):

```
seme 900: km1 vero 72.0, mutante 44.0, programma uguale True, pacchi 13
seme 901: km1 vero 187.0, mutante 95.0, programma uguale True, pacchi 32
seme 902: km1 vero 217.0, mutante 105.0, programma uguale True, pacchi 62
```

Il programma non cambia (la divisione è fissata), cambia il `km1` dato in `info` quando alfa ≠ 1 e
`solo_tagliate=False` (con `solo_tagliate=True` `compila_fpga` rifà la divisione con il suo alfa). La prova non
guarda mai `info['km1']`. Sul 64 core non conta (alfa 1, e `prova_c64` confronta km1). Correzione possibile: in
`una`, confrontare `info['km1']` con `DF.dividi_fpga(g, F, alfa=alfa, fissa=...)` sul FNX-IR compilato
(`info['fnx']`), o scriverlo come limite.

### B2 — BASSO: `info['pacchi']['fpga_pacco']` non è controllato

Mutanti: con F = 1 `fpga_pacco={}` al posto di `{p: 0 ...}`; con F > 1
`info_p.update(fpga_pacco={p: 0 for p in fpga_pacco}, ...)` (la divisione usa ancora il dict giusto, cambia solo la
copia in `info`).

```
f1_senza_fpga_pacco0: SFUGGE (92s)
fpga_pacco_info_f2: SFUGGE (84s)
```

`fpga_giusta` controlla dove sta davvero ogni registro nuovo (dal `doc`), quindi il programma è controllato. Il
campo di `info` non lo è, ed è da lì che `prova_c64` prende la riga `fpga_pacchi`, quella che il documento riporta
come "128 nella FPGA 3, 12 nella 6". Oggi il numero è giusto, perché il codice passa lo stesso dict alla divisione e
a `info`, ma nessuna prova lo garantisce. Correzione: in `fpga_giusta`, chiedere anche
`p['fpga_pacco'][pacco] == dove(pacco)`.

### B3 — BASSO: "ridà esattamente la compilazione di A2 (a) a0" dice più di quello che si confronta

Il documento, in cima: "Accesa, sul 64 core ridà esattamente la compilazione di A2 (a) a0". `prova_c64.py`
confronta lo sha del FNX-IR impacchettato e poi solo dei numeri: k, VCPL, VCPL per FPGA, km1, parole, matrice 8 × 8,
istruzioni per FPGA e registri nuovi. Non confronta il programma (`doc`/`prog`). `risultati/a2-misura/A2-k96-a-a0.txt`
non ha uno sha del programma, quindi il confronto non si poteva fare con quel file. La tabella della sezione
"64 core" dice bene cosa è uguale; è la frase in cima che va riscritta, per esempio "tutti i numeri misurati sono
uguali, e il FNX-IR impacchettato è lo stesso".

## Confermati (provati)

- **Mutanti nuovi presi dalla prova** (`/tmp/rev12b.yEVH/mut.py 150 ...`):

  | mutante | esito |
  | --- | --- |
  | `anticipa/<n>` di d0 ordinati come stringhe e non come numeri | PRESO (`ErroreDividiFpga`, `anticipa/13`) |
  | `non_accettati` senza il controllo delle uscite | PRESO (`ErrorePacchi`: `count_7` è l'uscita `o0`) |
  | `non_accettati` senza il controllo delle scritture | PRESO (`ErrorePacchi`: scrittura della memoria `m2`) |
  | `bus_ignorati` senza il controllo dei buchi | PRESO (`ErrorePacchi`: indici mancanti `[10]`) |
  | nomi riservati controllati solo sui registri, non sulle memorie | PRESO (`anticipa/22`) |
  | `catene` di difetto `False` invece di `True` | PRESO (senza contatori, seme 14) |
  | cono dell'indirizzo che parte dalla memoria invece che dall'indirizzo | PRESO (`ErroreDividiFpga`, `anticipa/7`) |

- **Mutanti che sfuggono perché sono equivalenti** (ho controllato che non cambino niente, non solo che passino):
  - `bus_ignorati` senza il controllo dei doppi: un indice doppio rende sempre
    `sorted(idx) != list(range(len(idx)))`, quindi il bus è ignorato comunque;
  - `nell_indirizzo(f)` invece di `nell_indirizzo(fc)`: `catene_mux` rifà l'albero con le stesse foglie `c_i`, `d_i`
    e `r`, quindi i registri nel cono dell'indirizzo e le letture anticipabili sono gli stessi;
  - `nell_indirizzo` che entra anche nelle `memr`: una lettura nel cono di una lettura anticipabile è anticipabile
    anche lei (`anticipabili`), quindi il suo indirizzo è già guardato da sé. Il primo argomento della `memr` è una
    memoria, che non è né registro né nodo.
- **Nessun errore su 150 circuiti nuovi** con F 2, 3, 5, 6 e 7 (`/tmp/rev12b.yEVH/fuzz.py 0 150` → `{'ok': 150}`):
  nessun programma sbagliato, nessuna FPGA sbagliata, nessuna eccezione, nessun caso in cui solo `pacchi=True` non
  sta in k core.
- **Perché non ho trovato un programma sbagliato né un fermo fuori dai casi descritti** (lettura del codice,
  confermata dai mutanti che cambiano questi punti e vengono presi):
  - la correttezza del programma dipende da `impacchetta`, che è controllato in `una` contro l'interprete sul
    circuito di partenza, a ogni ciclo;
  - una divisione fissata non contraddittoria: i pozzi del FNX-IR impacchettato sono gli stessi di quello di
    partenza, tranne i pacchi. Un pacco unisce vertici che in d0 stanno nella stessa FPGA, perché i pacchi si fanno
    per FPGA. Il cono di A* di una lettura anticipata passa dal next dei registri del suo indirizzo, e lì i
    contatori sono esclusi;
  - `catene_mux` trova le stesse catene in `f` e nel FNX-IR impacchettato: gli usi dei `mux` non cambiano, perché
    gli `extract` nuovi sostituiscono solo le letture dei contatori. Le letture anticipabili sono le stesse e nello
    stesso ordine, quindi l'abbinamento dei registri `anticipa/<n>` per ordine è giusto;
  - `fissa_per` trova una FPGA per ogni pozzo: i registri non impacchettati per nome, i pacchi da `fpga_pacco`,
    gli `anticipa/<n>` per ordine, le memorie per nome, le uscite per indice.
- **Numeri del documento uguali alle uscite**: 1.000 circuiti; 3.794 registri nuovi, 900 bus divisi, 448 circuiti
  con catene, 285 circuiti "cattivi" (`prova-pacchi.txt`); 22 su 22 mutanti (`mutanti-pacchi.txt`); 64 core
  k 96 / k 80 VCPL 4.605 / 5.266, 140 registri nuovi (128 + 12), 0 esclusi, 2 lasciati (i 2 da 4 bit), 1.447 s,
  8.160 MiB (`c64-k96.txt`, `c64-k80.txt`); prove di A2 OK (`a2-prove.txt`); `lab/rtl-fpga/fase2` non cambiato.

## Corretti

Nessuno: sono il revisore, non modifico il codice.

## Riassunto

Rilievi provati: CRITICO 0, ALTO 0, MEDIO 1 (M1), BASSO 3 (B1, B2, B3). Esito: **PULITO**.
