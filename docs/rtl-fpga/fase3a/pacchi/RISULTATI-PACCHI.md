# "Si divide prima di impacchettare": l'opzione pacchi, risultati (22/12/2026)

**Sì, è fatta e funziona.** `lab/rtl-fpga/fase3a/pacchi/compila_pacchi.py`, funzione
`compila_fpga_pacchi(f, F, *, pacchi=False, **kw)`, con gli stessi argomenti di `compila_fpga` (dati per nome). È spenta per difetto:
così dà il programma di oggi, bit per bit. Accesa, sul 64 core ridà la compilazione di A2 (a) a0: lo stesso FNX-IR impacchettato (sha256) e gli stessi numeri (VCPL della macchina e per FPGA, km1, parole, matrice 8 × 8, istruzioni per FPGA); il programma stesso non è confrontato byte per byte. Nessun
file del compilatore della fase 2 è cambiato. Piano: `PIANO-PACCHI.md`.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO (prove eseguite su questa macchina, uscite salvate):**
  - `prova_pacchi.py 1000` → `risultati/pacchi/prova-pacchi.txt`, `PROVA PACCHI: OK`:
    - **spenta:** stesso sha256 di `compila_fpga` su 1.000 circuiti a caso, un terzo con catene lunghe (prove 1 e 4);
    - **senza contatori:** con `pacchi=True` lo stesso programma, sugli stessi 1.000 circuiti;
    - **con contatori:** 1.000 circuiti a caso compilati con `pacchi=True` (prova 3). Ogni programma, eseguito,
      dà a ogni ciclo le stesse uscite e lo stesso stato dell'interprete sul circuito di partenza. Ogni registro
      nuovo sta nella FPGA di tutti i suoi contatori e il resto sta dove lo mette la divisione. `a2/uguali.py`
      (struttura e simulazione) passa. In tutto ci sono 3.794 registri nuovi, 900 bus divisi fra più FPGA e 448 circuiti con catene trasformate;
    - **casi fatti apposta:** il controesempio dei revisori (contatore nell'indirizzo di una lettura) compila ed è
      giusto in tutte e 4 le combinazioni di catene e `solo_tagliate`. 285 circuiti con contatori che
      `impacchetta` non accetta, o con bus fuori regola, compilano e sono giusti. Una divisione fatta su un altro
      circuito viene fermata, sia data come funzione sia come oggetto. I due nomi riservati (sotto) fermano l'opzione
    con `ErrorePacchi`, e lo stesso circuito compila con `pacchi=False`. La prova chiede anche che l'opzione
    impacchetti davvero. Per ogni F (1, 2, 4, 8) vuole almeno un registro nuovo ogni 2 circuiti compilati: è un
    conto sul totale di ogni F, perché un circuito da solo può non avere registri nuovi quando tutti i suoi contatori
    sono esclusi. Sul totale di tutti i circuiti vuole almeno un caso di ognuno di questi (i controlli sui conti
    valgono da N 100 in su; con meno circuiti non dicono niente):
    - un bus diviso fra FPGA;
    - un circuito con catene di mux trasformate (le catene usano anche i contatori e a volte fanno da indirizzo a
      una lettura);
    - un contatore interno;
    - un indice con zeri davanti;
    - un indice doppio;
    - un nome fuori regola;
    - un contatore con next uguale a sé stesso o a un altro contatore;
    - un alfa diverso da 1.
  - `mutanti_pacchi.py 150` → `risultati/pacchi/mutanti-pacchi.txt`: **23 mutanti su 23 presi**, e la prova passa
    prima senza mutanti. Tra i mutanti: pacchi a cavallo di due FPGA, esclusione tolta, divisione non fissata,
    controllo dell'impronta tolto, opzione spenta che cambia il programma, niente impacchettato (anche solo con F 4 o 8), registri `anticipa/<n>` abbinati per nome invece che per ordine, controlli dei nomi strani, dei contatori interni e del next uguale a sé stesso tolti, alfa ignorato, `anticipa/` riservato anche con F 1, FPGA dei pacchi in `info` sbagliata.
  - **64 core** (`prova_c64.py`, `risultati/pacchi/c64-k96.txt` e `c64-k80.txt`): vedi la sezione "64 core".
  - Le prove di A2 passano ancora con i cambi a `impacchetta.py` e `uguali.py`: `a2/prova_impacchetta.py` (OK),
    `a2/prova_misura.py` (OK), `a2/prova_controllo.sh` (OK); uscite intere in `risultati/pacchi/a2-prove.txt`.
- **NON verificato:**
  - chip veri diversi dal 64 core. Le prove con i bus divisi fra FPGA e con i contatori esclusi sono su circuiti
    a caso;
  - il modello C++ e i casi della fase 1: il programma eseguito è quello di `modello_rif`, come in
    `test_compila_fpga.confronta` senza `DOPPIO`.

## Cosa fa

- **`pacchi=False`:** chiama `compila_fpga(f, F, **kw)` e basta. Chi usa il compilatore oggi (guscio UVM, shell F2,
  fase 3) non cambia niente.
- **`pacchi=True`:**
  1. divide il circuito com'è, come lo dividerebbe `compila_fpga` (o con la divisione data);
  2. impacchetta i contatori da 1 bit `tl2axi4/count*`, 16 per registro, dentro ogni FPGA. Restano da 1 bit, come
     oggi:
     - i contatori nell'indirizzo di una lettura anticipabile;
     - quelli che `impacchetta` non accetta;
     - i bus fuori regola.
     Così l'opzione non si ferma su circuiti validi, con due eccezioni di nomi riservati, che nel 64 core non ci
     sono (`grep`: 0). Sono un registro o una memoria del chip che comincia con `anticipa/` (il prefisso dei registri creati da
     `anticipa.py`) con F > 1, e un registro o una memoria che ha già il nome di un registro nuovo
     (`<bus>/tl2axi4/count_pacco_<n>`). Lì si ferma con `ErrorePacchi` e si usa `pacchi=False`;
  3. compila con quella divisione fissata.

  `info['pacchi']` dà la mappa contatore → (registro nuovo, bit), gli esclusi e le FPGA.

## 64 core (MISURATO)

| | A2 (a) a0 misurato (`risultati/a2-misura/`) | Opzione pacchi |
| --- | --- | --- |
| k 96: VCPL | 4.605 | 4.605 |
| k 96: VCPL per FPGA, km1, parole 20.165, matrice 8 × 8, istruzioni per FPGA | — | tutti uguali |
| k 80: VCPL | 5.266 | 5.266 |
| k 80: VCPL per FPGA, km1, parole 20.165, matrice 8 × 8, istruzioni per FPGA | — | tutti uguali |
| FNX-IR impacchettato (sha256) | `a451a2f9bd10dbab...` | uguale |
| registri nuovi | 140 | 140 (128 nella FPGA 3, 12 nella 6) |
| contatori esclusi | — | 0 (restano solo i 2 contatori da 4 bit, come in A2) |
| tempo, memoria (k 96) | 603 s con la divisione già salvata | 1.447 s con la divisione, picco 8.160 MiB (8,0 GiB) su 15 GiB |

## Revisioni

Piano: 2 giri. Il giro 1 non era pulito (1 ALTO, R1: la compilazione si fermava). Il giro 2 era pulito, con 3 MEDI
e 5 BASSI corretti nel codice; il dettaglio è in `gstack/02-correzioni-piano-giro1.md` e nei rapporti `gstack/0*`.

Codice e risultati: il giro 1 è pulito per tutti e due i revisori. Ci sono 2 MEDI e 3 BASSI, contando una volta
sola quelli trovati da tutti e due; sono corretti in `gstack/05-correzioni-codice-giro1.md`. Anche il giro 2 è
pulito per tutti e due. Ci sono 3 MEDI e 1 BASSO, e nessun programma sbagliato: 3 sono sulle prove, 1 sulle
memorie `anticipa/` nel codice dell'opzione. Sono corretti in `gstack/07-correzioni-codice-giro2.md`. Anche il
giro 3 è pulito per tutti e due. Ci sono 1 MEDIO e 4 BASSI, tutti sulle prove o sul documento; sono corretti in
`gstack/09-correzioni-codice-giro3.md`. Il giro 4 è pulito per tutti e due. Ci sono 1 MEDIO e 4 BASSI, tutti sulle prove o
sul documento; sono corretti in `gstack/11-correzioni-codice-giro4.md`. Anche il giro 5 è pulito per tutti e due.
Ci sono 1 MEDIO e 4 BASSI, sulle prove e sulle frasi; sono corretti o scritti con il motivo in
`gstack/13-correzioni-codice-giro5.md`. Le correzioni passano da un giro nuovo.

## Cosa resta

- **Metterla dentro `compila_fpga`:** è uno spostamento piccolo (una chiamata all'inizio), ma cambia un file del
  compilatore, e quello lo decide Mirco.
- **La regola di esclusione si può affinare:** escludere un contatore solo se la sua FPGA è diversa da quella della
  lettura. Secondo il revisore 03c scambia l'1,9 % di parole in meno sui circuiti a caso. Sul 64 core non cambia
  niente, quindi non serve adesso.
