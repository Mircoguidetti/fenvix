# Legalizzazione: da FNX-IR a operazioni su parole di 16 bit (PROGETTO-fase2 T3 passo 1, 16/12/2026)

Questo è il piano del passo 1 del compilatore. Va alla `plan-eng-review` prima del codice (regola del progetto:
ogni scelta tecnica passa da gstack prima di essere applicata).

## Cosa ha verificato / cosa NON ha verificato
- MISURATO (16/12, conteggio con `fnx.leggi_testo` sui file `.fnx` della fase 1 rifatti in `/tmp`): operazioni dei
  due Rocket per tipo e larghezza (tabella in §1). Nessuna divisione; tutti gli spostamenti hanno la quantità
  variabile (nessuno con quantità costante: CIRCT le scrive già come `extract`/`concat`); 2 `mul` con un argomento
  costante su 5 (Rocket grande).
- MISURATO dopo il codice (`lab/rtl-fpga/fase2/risultati/legalizzazione.txt`, codice in `lab/rtl-fpga/fase2/compilatore/`):
  - `test_legalizza.py`, 8 prove: ogni operazione × 16 larghezze, spostamenti con 5 larghezze di s, registri, memorie,
    costanti, 1.500 circuiti a caso (tutte le operazioni, molte costanti), eseguiti nel modello di riferimento e uguali
    all'interprete a ogni ciclo (2.117 programmi, più uno che deve fallire: il guasto "next prima della lettura");
    in più i controlli di misura delle memorie (32.768 parole: legalizzazione e ordinatore in fila);
  - `test_guasti_legalizza.py`: 62 guasti messi apposta, tutti presi; `piegature_raggiunte.py`: le 3 piegature senza
    guasto non sono mai raggiunte;
  - `test_casi_fase1.py`: i 27 progetti di `test_memorie.py` e i 7 di `test_operazioni.py` (senza divisione) uguali
    all'interprete per 300 cicli, tranne `F_LARGO` (registro da 20.000 bit: 1.250 parole di stato più 1.250 del
    `next` non stanno nei 2.048 registri di un core solo; si prova con più core in M-GEN);
  - istruzioni FNX-W: Rocket piccolo 14.252 operazioni → 20.938 istruzioni (1,47 per operazione), Rocket grande
    35.293 → 52.230 (1,48), sotto la stima di §4 (1,5-2,5).
- RIPORTATO dai revisori della review (programmi loro in `/tmp`, non salvati): 4.300 + 5.200 + 6.300 circuiti FNX-IR
  casuali, 0 differenze; un valutatore FNX-W indipendente ha eseguito Rocket piccolo e grande interi e `F_LARGO`
  per 200-300 cicli, uguali all'interprete; legalizzazione lineare fino a 1,52 milioni di operazioni (14 s, circa
  1,4 GB in più di memoria). La prova nostra sui Rocket interi è M-GEN.
- NON verificato: i legami di L14 (riporto fra core, ordine `LLD → LST`, vita dei registri) con più core: si provano
  nei passi della divisione e dell'ordine, l'ordinatore in fila li rispetta per costruzione.
- Semantica delle istruzioni: `contratti/ISA.md` v1 e `isa.csv` (provati dal modello di riferimento, 7 + 27 prove,
  67 guasti presi). Semantica di FNX-IR: `contratti/FNX-IR.md` e `fase1/fnxir/ops.py`.

## 1. Cosa entra, cosa esce
- **Entra:** un `Fnx` della fase 1 (`fnx.leggi_testo`), già controllato dal lettore stretto.
- **Esce:** un programma **FNX-W** (in memoria, con una forma di testo per le prove): una lista in ordine topologico
  di operazioni su valori di 16 bit. Ogni operazione ha il nome di un'istruzione dell'ISA (`ADD`, `ADDC`, ... `LLD`,
  `LST`) con argomenti che sono **valori** FNX-W (non ancora registri) e costanti. Più la mappa: ogni valore FNX-IR
  (ingresso, registro, memoria, uscita) → lista delle sue parole FNX-W, dalla più bassa.
- I passi dopo (funzioni a 4 ingressi, divisione, ordine, registri, invii) lavorano su FNX-W; nessuno di loro torna
  a FNX-IR.

Operazioni nei chip (MISURATO, Rocket piccolo / grande): 14.252 / 35.296 in tutto (il 35.296 viene da una
conversione più vecchia del Rocket grande, con la memoria esterna da 256 MB; quella finale della fase 1 ne ha 35.293:
vedi i conteggi dopo il codice in cima); le più comuni sono `mux`, `const`,
`and`, `extract`, `eq`, `or`, `concat`, `xor` (95,5% / 94,9%); larghe al più 16 bit: 83,8% / 86,7%; larghe più di
64 bit: 68 / 336 (`concat`, `mux`, `memr`, `shl`/`shrs`, 3 `add`, 2 `mul`).

## 2. Regole

**Rappresentazione (L1).** Un valore FNX-IR largo w bit è una lista di n = ⌈w/16⌉ valori FNX-W, dal bit più basso.
I bit sopra w nella parola alta sono sempre 0 (la stessa regola D3 del contratto ISA, che il modello controlla sui
nomi): ogni regola che può accendere quei bit (somma, sottrazione, moltiplicazione, `shl`, `shrs` anche nel ramo s ≥ w,
`extract`) finisce con una maschera (`SLICE parola, #0, #w mod 16`; nessuna maschera se w mod 16 = 0). `repl`, `concat` e `xor` con
costante non ne hanno bisogno: i pezzi e le costanti (L2) hanno già 0 sopra la loro larghezza. Un valore di 1 bit è
una parola con il solo bit 0.

**Costanti (L2).** `const` → il valore v mod 2^w (contratto FNX-IR §3; la maschera la fa questo passo, non il
lettore), una `SET` per parola, con le costanti uguali riusate in tutto il programma (una sola
`SET` per valore di 16 bit e per core: la ripetizione per core la fa il passo della divisione).

**Logica bit per bit (L3).** `and`/`or`/`xor` → un'istruzione per parola.

**Somma e sottrazione (L4).** `add` → `ADD` sulla parola 0, `ADDC` sulle altre (il riporto è il `C` della parola
prima: in FNX-W l'argomento `c` è il valore che lo porta), poi maschera sulla parola alta. `sub` → `SUB`, `SUBB`.

**Moltiplicazione (L5).** w ≤ 16: `MUL` e maschera. Oltre: prodotto a scuola solo per i prodotti parziali che
cadono sotto w (`MUL` per la parte bassa, `MULH` per la parte alta di ogni coppia), sommati colonna per colonna con
`ADD`/`ADDC` (il riporto di ogni prodotto parziale corre fino alla parola alta). Argomento costante: si saltano le parole costanti 0.

**Divisione e resto (L6).** `divu`/`divs`/`modu`/`mods`: **non supportati in v1**, la compilazione si ferma con un
errore che nomina l'operazione (mai un risultato sbagliato in silenzio). Motivo: 0 nei chip delle prove (MISURATO in
fase 1, ISA.md). Piano B quando un chip ne ha: divisione a passi (w passi di sottrazione e `MUX`, circa 6 n
istruzioni a passo, STIMATO), stessa prova a valori casuali.

**Spostamenti (L7).** La quantità s è sempre variabile (MISURATO). Spostatore a stadi: per ogni bit j di s con
2^j < w, un `MUX` per parola fra il valore e il valore spostato di 2^j; lo spostamento di 2^j è una scelta di parole
(nessuna istruzione) per la parte multipla di 16 e un `FSHR` per parola per il resto (`SHL`/`SHR`/`SRA` sulla parola
di bordo). Se un bit di s dalla posizione J = ⌈log2 w⌉ in su è acceso (in qualsiasi parola di s), s ≥ 2^J ≥ w: risultato 0 (`shl`,
`shru`) o la parola di segno (`shrs`, da `SRA #15` della parola alta allineata), scelto con un `MUX` finale per parola. Con w ≤ s < 2^J
gli stadi bastano già: spostano fuori tutti i bit.
Per `shrs` lo spostamento si fa sul valore con il segno esteso fino alla parola intera.

**Confronti (L8).** `eq`/`ne`: `SEQ` per parola e `AND` dei risultati (`ne`: `XOR` con 1). `ult`/`ugt`/`ule`/`uge`:
una parola → `SLTU`: `ult` = a < b, `ugt` = b < a, `uge` = NOT(a < b), `ule` = NOT(b < a) (NOT = `XOR` con 1); più parole → catena
`SUB`/`SUBB` e `GETC` del prestito finale. Con segno: si rovescia il bit di segno di tutti e due (`XOR` con
2^((w−1) mod 16) sulla parola alta) e si confronta senza segno; con una parola e w = 16, `SLTS`.

**Scelta (L9).** `mux c a b` → un `MUX` per parola con la stessa `c` (bit 0).

**Estrazione, concatenazione, ripetizione (L10).** Tutte e tre costruiscono parole d'uscita da pezzi di bit delle
parole d'ingresso. Regola unica: per ogni parola d'uscita, i pezzi che ci cadono dentro; un pezzo allineato e intero
è la stessa parola (nessuna istruzione, è un nome in più); altrimenti `FSHR` (pezzo a cavallo di due parole) o
`SLICE`, poi `SHL` al suo posto e `OR` dei pezzi. Per `extract` la parola d'uscita è un `FSHR` della coppia di parole
che la contiene (se la parola sopra non esiste, `SHR`) e una maschera sulla parola alta.

**Memorie (L11).** Una memoria larga w bit e profonda P occupa P × n parole consecutive della memoria locale di un
core (ISA.md §6: `parole_per_voce` = n). `memr M A` → indirizzo di parola = A × n (`MUL` con la costante n, o `SHL`
se n è una potenza di 2) e un `LLD` per parola con `#base` = base della memoria + i. Indirizzo fuori misura (A ≥ P,
parole alte di A non 0 comprese; il confronto si fa con P scritto su abbastanza parole da contenerlo, mai
ridotto alla larghezza di A): risultato 0 (contratto FNX-IR §1), con un confronto e un `MUX` per parola; il `LLD`
legge comunque un indirizzo dentro la memoria (l'indirizzo si sceglie 0 con un `MUX` prima del `LLD`, così il modello
non si ferma per un indirizzo fuori dalla memoria locale). `memw M en A D` → un `LST` per parola con predicato
`en AND (A < P)` e con l'indirizzo portato a 0 dallo stesso `MUX` quando A ≥ P (anche con predicato 0 il
modello controlla l'indirizzo e apre la finestra in volo, ISA.md §2: un indirizzo fuori misura lo fermerebbe o
cadrebbe in un'altra memoria), indirizzo come sopra, nell'ordine del testo (l'ultima vince, contratto FNX-IR §1; il passo
dell'ordine delle istruzioni lo deve conservare).

**Misura delle memorie (L11-bis).** Ogni memoria deve stare in un core: P × n ≤ W (32.768 parole al più) e la
base di ogni parola sta in 15 bit; altrimenti la compilazione si ferma con un errore (il gruppo di memorie del
Rocket grande più pesante è 64 KiB più 74 bit, MISURATO in PROGETTO-fase2: una memoria da 64 KiB è 32.768 parole, al
limite). La scelta di quali memorie vanno nello stesso core è della divisione.

**Registri, ingressi, uscite (L12).** Un registro FNX-IR largo w è n valori FNX-W "di stato" (letti a inizio ciclo);
il suo `next` è un'operazione di scrittura alla fine del ciclo. Ingressi: n valori scritti dall'host. Uscite: le
parole del valore. La regola "le letture del valore vecchio prima della scrittura del nuovo" è un vincolo per il
passo dell'ordine (T3 passo 4), non per questo passo: qui si scrive solo nella forma FNX-W (lettura `R`, scrittura
`next R`). Due regole qui, perché una parola FNX-W può essere "un nome in più" di un'altra (L10, L13):
- **uscita = stato:** un'uscita che è una parola di stato (o un suo nome) prende una copia (`OR x x`) letta prima
  della scrittura del `next`, perché le uscite si leggono a fine Vcycle (ISA.md §6) e FNX-IR vuole il valore di
  inizio ciclo;
- **`next` = stato:** se la sorgente di un `next` è una parola di stato (catene `next r2 = r1`, scambi
  `next A = B`, `next B = A`), si scrive da una copia fatta prima delle scritture; così i legami lettura → `next`
  non formano mai un ciclo.

**Vincoli che la legalizzazione consegna ai passi dopo (L14)** (dalla plan-eng-review, rilievi 3-5):
- *riporto:* `ADDC`/`SUBB` leggono `C` del registro di un'altra istruzione, e `SEND` porta solo `V` (C = 0 all'arrivo,
  ISA.md §4). Ogni coppia (istruzione che fa il riporto, istruzione che lo legge) è un **legame di riporto** scritto in
  FNX-W: la divisione la tiene nello stesso core, l'allocazione dei registri non riusa quel registro prima della
  lettura (una scrittura qualsiasi mette C = 0);
- *memorie:* `memr` legge lo stato di inizio ciclo, quindi ogni `LLD` di una memoria va emesso **prima** di ogni `LST`
  della stessa memoria (indirizzo qualsiasi: non è noto al compilatore): legame di ordine `LLD → LST`; le `LST` della
  stessa memoria restano nell'ordine del testo; tutte nel core della memoria;
- *vita dei registri:* le parole delle uscite (e le loro copie, L12) restano vive fino alla fine del Vcycle; le
  parole di stato (registri FNX-IR, ingressi) hanno un registro fisso che non si riusa per altri valori;
- *registri:* ogni lettura del valore vecchio di un registro va prima della scrittura del nuovo (legame di ordine
  lettura → `next`), e la scrittura è visibile entro VCPL (ISA.md §2).

**Ottimizzazioni locali (L13), solo quelle esatte:** costanti piegate (operazioni con tutti gli argomenti costanti si
calcolano con `ops.py` della fase 1 e diventano `const`), `and` con 0 o con tutti 1, `or` con 0, `xor` con 0,
`mux` con condizione costante, valori uguali riusati (stessa operazione con stessi argomenti); in più, a livello di
parola: `or` con tutti 1 → tutti 1; `x and x`, `x or x` → x; `x xor x` → 0; `SEQ x x` → 1; `MUX` con i due rami
uguali → il ramo; `FSHR` con una parola 0 → `SHR`/`SHL`; `AND`/`OR`/`XOR`/`SEQ`/`SLTU`/`SHL`/`SHR`/`SRA`/`SLICE`/
`FSHR` di costanti calcolati (una riga di Python ciascuno); `memw` con abilitazione costante 0 tolta; `SHR` di 0
posizioni → x. Ognuna ha un guasto in `test_guasti_legalizza.py` preso dalle prove (soprattutto dai 1.500 circuiti
a caso). Tre casi in `legalizza.py` restano senza guasto perché nessuna chiamata li raggiunge oggi: `SHL` e `SRA` di 0
posizioni e `SLICE` da 0 a 16 bit (MISURATO con `test/piegature_raggiunte.py`: 0 chiamate in tutte le prove; i chiamanti passano sempre 1-15 posizioni e
`maschera` salta w = 16). Restano come difesa: un guasto lì non cambia niente. Lo stesso vale per i controlli `nome != 'memr'` e `args` davanti alla
piegatura delle costanti: una memoria non è mai fra le costanti (solo i risultati delle operazioni lo sono), e
l'unica operazione senza argomenti è `const`, piegata comunque. La
piegatura di un'operazione con tutti gli argomenti costanti è controllata anche contando le istruzioni (`prova_costanti`:
restano solo `SET` e la copia dell'uscita, cioè un `OR` di un valore con sé stesso). Nient'altro in v1 (il resto è la voce
C della catena).

## 3. Prove (regola: nessuna prova senza un errore che prenderebbe)
- **Esecuzione vera, non un secondo interprete:** un piccolo "ordinatore in fila" solo per le prove mette tutte le
  operazioni FNX-W in un solo core, una dopo l'altra con le attese giuste (`NOP` fino alla latenza), registri 1 a 1,
  e il programma gira nel modello di riferimento (`modello_rif.py`). Così la semantica delle istruzioni è quella già
  provata (7 + 27 prove, 67 guasti) e non se ne scrive una seconda.
- **Ogni operazione e ogni larghezza** w ∈ {1, 2, 7, 15, 16, 17, 31, 32, 33, 48, 63, 64, 65, 100, 128, 200} contro
  `ops.py` della fase 1 su valori casuali e di bordo (0, 1, tutti 1, solo il bit alto, 2^(w−1) ± 1); spostamenti con
  s = 0, 1, w−1, w, w+1, 2^16−1 e casuali, anche con s più largo di 16 bit. Come `test_operazioni.py` della fase 1.
- **Registri e uscite:** catena di registri, scambio A ↔ B, uscita uguale a un registro, `next` uguale al registro
  stesso; l'ordinatore in fila mette tutte le scritture dei `next` dopo tutte le letture (rispetta L14) e la prova
  con il guasto "`next` scritto prima della lettura" deve fallire.
- **Memorie e registri:** i casi di `fase1/test/test_memorie.py` che non chiedono Verilator, scritti in FNX-IR,
  eseguiti per più cicli e confrontati con l'interprete della fase 1 a ogni ciclo (stato intero).
- **Guasti messi apposta** (come `test_guasti.py`): riporto perso, maschera dimenticata, `FSHR` con le parole
  scambiate, stadio di spostamento saltato, s ≥ w non controllato, segno non rovesciato, indirizzo fuori misura non
  controllato (anche `memw` con A ≥ P e A × n che ricade su un indirizzo valido, per esempio 0x4000 × 4 = 0),
  uscita senza copia, `next` senza copia, ordine delle `memw` rovesciato, costante piegata male: ognuno deve far fallire una prova.
- **Conteggio** delle operazioni FNX-W per Rocket piccolo e grande (MISURATO, scritto in `fase2/risultati/`).

## 4. Costo stimato (STIMATO, conto a mano, da misurare)
Sui Rocket quasi tutto è largo ≤ 16 bit (83,8% e 86,7% delle operazioni, MISURATO, §1): circa 1 istruzione per operazione;
`extract`/`concat` larghi da 2 a 6 parole; gli spostamenti variabili a 64 bit circa 6 stadi × 4 parole × 2 = 48
istruzioni l'uno. Totale atteso circa 1,5-2,5 × le operazioni FNX-IR: 20.000-35.000 per il Rocket piccolo, prima delle
funzioni a 4 ingressi (che ne tolgono una parte).

## 5. Decisioni (da rivedere nella plan-eng-review)
- **DL1:** FNX-W come forma intermedia con i nomi delle istruzioni (non un'altra IR astratta): un passo in meno,
  e la forma che arriva al binario è già quella provata dal modello.
- **DL2:** divisione non supportata in v1 (errore), piano B scritto (L6).
- **DL3:** la prova esegue nel modello di riferimento tramite un ordinatore in fila solo per le prove, invece di un
  valutatore FNX-W a parte.
- **DL4:** indirizzi fuori misura portati a 0 prima del `LLD` (L11) invece di allargare la memoria.
- **DL5:** riporti come legami scritti in FNX-W (L14), invece di `GETC` e una somma in più per ogni parola (che
  lascerebbe libera la divisione ma costerebbe circa 2 istruzioni in più per parola di ogni somma larga).

## 6. Stima del lavoro (STIMATO)
PROGETTO-fase2: 6 h per legalizzazione e prove. Codice circa 600 righe, prove circa 400; il tempo più lungo è sulle
regole di L7, L10 e L11 (le parti che in fase 1 si sono rotte di più nel convertitore).
