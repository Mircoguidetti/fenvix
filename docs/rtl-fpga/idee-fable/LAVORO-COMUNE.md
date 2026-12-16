# Piano del lavoro comune per i test delle idee di Fable (16/12/2026)

Sì di Mirko: "parti" (16/12, 13:59 UTC), sul lavoro comune proposto in `REVISIONE.md` (sezione "Ordine proposto",
riga 0). I test delle idee restano fermi fino al suo sì successivo. Costo: 0 €. Ramo `claude/agenti`.

## Cosa serve e perché

I test 1, 2, 3, 5 e 10 di Fable chiedono a quale istanza di modulo appartiene ogni operazione, e il test 3 il valore
delle porte di uscita di ogni istanza. Tutti chiedono il "costo" di ogni operazione in istruzioni del motore. Il test 3
chiede un carico che usi la FPU. Niente di questo esiste oggi (`REVISIONE.md`, problemi comuni 1, 2, 3).

## Passi

**L1. Strumenti.** `installa.sh` e `installa-rocket.sh` come sono (in corso). Poi `prova_rocket.py` su Rocket grande
deve dare l'hash finale di sempre, `931e949ea7e58ada` (`fase1/risultati/rocket-grande-programma.txt`): prova che
l'ambiente nuovo è uguale al vecchio.

**L2. Costo per operazione** (`fase2/compilatore/costo.py`, nuovo, più una lista in `legalizza.py`).
- `Legalizza` tiene `W.da_dove`, lista parallela a `W.istr`: per ogni istruzione, chi l'ha fatta nascere:
  `('op', fid)` dentro `operazione()`, `('next', reg)` / `('uscita', nome)` / `('memw', mem)` in `esegui()`,
  `('cost', None)` per le `SET` (il compilatore mette le costanti nei registri all'inizio: non contano, come in
  `bilancia.py:65`). Un'istruzione riusata dal CSE conta solo per chi l'ha fatta nascere.
- `togli_inutili()` filtra `da_dove` insieme a `istr` (stesso indice `tieni`).
- `costo.py FILE.fnx` scrive `FILE.costo.json`: costo per operazione FNX-IR, per registro (`next`), per memoria
  (`memw`), per uscita, e i totali.
- Il costo è quello **dopo la legalizzazione**, prima di `bilancia` e `lut`. Con la LUT il totale scende (il
  rapporto si riporta, MISURATO), ma l'attribuzione per operazione dopo la LUT è fuori da questo passo (NOT in scope,
  sotto).
- Spento di default: `da_dove` è una lista in più, nessuna istruzione cambia. Prova: il testo FNX-W (`W.testo()`) è
  uguale byte per byte prima e dopo la modifica sui 34 casi della fase 1 e sui due Rocket.
- Controlli: ogni `('op', fid)` è un nodo che esiste in `f.nodi`, ogni `('next', reg)` un registro, ogni
  `('memw', m)` una memoria; caso scritto a mano con 3 operazioni e il costo atteso di ognuna scritto nel test (la
  somma dei costi è uguale al totale per costruzione, quindi non basta: revisore giro 1).

**L3. Mappa operazione → istanza** (`fase1/fnxir/istanze.py`, nuovo; un'opzione in `converti.py`, spenta di
default; solo strada `firrtl`).
- Prima di `circt-opt --hw-flatten-modules`, sul testo `--ir-hw` di firtool (dopo `togli_simboli_interni`), un passo
  nostro:
  1. **rende unico ogni modulo per istanza**: per ogni `hw.instance "nome" @Mod(...)` raggiungibile dalla cima,
     una copia di `hw.module @Mod` con nome nuovo `@Mod__fnx<k>`, e l'istanza punta alla copia; poi **toglie i moduli
     originali** rimasti senza istanze (l'appiattimento non li cancella e `mlir_da_firrtl` non lancia
     `--symbol-dce`: il convertitore si fermerebbe su "atteso un solo hw.module", `converti.py:819-822`);
  2. **marca ogni operazione della copia** con il percorso dell'istanza, avvolgendo la sua posizione:
     `loc(X)` → `loc("fnxist:<percorso>"(X))` (una NameLoc di MLIR, che le copie dell'appiattimento si portano dietro);
  3. **marca le porte di uscita intere**: prima di `hw.output` della copia, ogni valore intero in uscita passa da
     un'operazione identità marcata `loc("fnxporta:<percorso>|<porta>"(X))` (decisione D1 sotto). Le porte di tipo
     clock (`!seq.clock`, per esempio in `ClockGroup` di Rocket) **non si marcano** e si contano: `comb.or` non le
     accetta e un `hw.wire` sul clock fermerebbe `_usa_clock` (`converti.py:883-891`).
- Il convertitore legge i marchi dalla posizione (`op.loc`, già letta da `leggi_mlir.py:211-215`) e scrive
  `FILE.ist.json`: istanza di ogni operazione FNX-IR, e (istanza, porta) → valore FNX-IR. Il percorso usa le stesse
  barre dei nomi dei registri (`ldut/tile_prci_domain/...`).
- Controlli (una violazione ferma il programma):
  - (a) **FNX-IR uguale**: con e senza l'opzione, il `.fnx` deve essere uguale (i marchi stanno solo nelle
    posizioni). Fatto: uguale byte per byte tranne il numero di riga MLIR nei nomi dei registri interni delle memorie
    (`_r/_w/_rw<riga>_`, `converti.py:1347,1440`), che le righe dei marchi spostano; `idee-fable/uguale_mappa.py`
    rinumera quei nomi e confronta (Rocket grande: 7 numeri rinumerati, poi uguale). Il controllo non è dentro
    `converti.py`: si fa con `uguale_mappa.py` a ogni Rocket nuovo (e nei test).
  - (b) **nomi coerenti**: per ogni registro e memoria, il percorso dell'istanza dell'operazione **che lo dichiara**
    (`seq.firreg`, `seq.firmem`, ...) deve essere un prefisso del suo nome. Non si controlla l'operazione del `next`:
    con `RegNext(ingresso)` il valore lo calcola il padre (`FPU.scala:774`, revisore giro 1).
  - (c) ogni operazione FNX-IR ha un'istanza (la cima vale `""`).
  - (e) **porte senza valore**: una porta d'uscita che nessuno usa non arriva in FNX-IR (il convertitore parte da
    registri, memorie e uscite, `converti.py:1491-1494`). Non si calcola (romperebbe (a)): si elenca nel `.ist.json`
    come "senza valore" e il conteggio va nel rapporto. Il test 3 dovrà trattarla come "non cambia mai" e dirlo.
  - (d) prova piccola scritta a mano in FIRRTL: due istanze dello stesso modulo con dentro un'altra istanza; mappa
    attesa scritta nel test.
- Regole di attribuzione scoperte nella review (da riportare, non da correggere): il convertitore crea un solo
  `extract` per (valore, bit) in tutto il modulo appiattito (`_bit_indice`); se due istanze leggono lo stesso
  indice, l'`extract` va alla prima istanza convertita (audit, caso con due Leaf: 3 istruzioni su 15 solo ad `a`).
  Allo stesso modo il CSE di `legalizza` dà il costo a chi fa nascere l'istruzione: due copie uguali dello stesso
  modulo possono avere costi diversi (audit: 25 contro 17). I test per istanza (1, 2, 5 di Fable) devono confrontare
  i costi tenendone conto.
- Limite noto, da riportare e non da correggere: i moduli che firtool fonde nel padre (`InlineAnnotation`, 74 su
  Rocket grande) non hanno un confine. Il conteggio si scrive nel `.ist.json` (`moduli_fusi_nel_padre_InlineAnnotation`: solo le annotazioni del file `--annotazioni`, dove Rocket le ha tutte; `None` senza file; quelle scritte dentro il `.fir` non si contano, revisore L5 giro 3).

**L4. Programma di prova con la FPU** (`fase1/rocket/prova/main.c`, `start.S`, `compila.sh`; opzione nuova, il
programma di oggi resta uguale).
- Variante a 64 bit con `-march=rv64imafdc -ffp-contract=off -fno-math-errno`: `start.S` accende la FPU (`mstatus.FS`) e azzera `fcsr` (frm e fflags non hanno reset: revisore L5 giro 4), `main.c`
  aggiunge un tratto con somme, prodotti, divisioni e radici in `double` e `float` su valori letti da variabili
  `volatile` **locali** (nella pila: `link.ld` scarta `.data`/`.sdata`, revisore giro 2), così il compilatore non li
  calcola prima (revisore giro 1); la radice con `__builtin_sqrt`/`__builtin_sqrtf` e `-fno-math-errno` (con
  `-fno-builtin` e `-nostdlib` `sqrt()` resta una chiamata senza libreria, revisore giro 2); il controllo si calcola anche in Python
  (IEEE 754, arrotondamento al più vicino, come la FPU con `frm` = 0, un arrotondamento per operazione grazie a
  `-ffp-contract=off`; `float` con `struct` a 32 bit dopo ogni operazione).
- Nuova ROM e nuovo FIRRTL con `idee-fable/genera_fpu.sh` (script nuovo che chiama gli stessi passi: `installa-rocket.sh` resta com'è) e prova contro Verilator con
  `prova_rocket.py` (stato uguale a ogni ciclo, segno di fine e controllo attesi).
- Prova che la FPU **calcola**: (1) nel disassemblato della ROM ci sono `fadd`, `fmul`, `fdiv`, `fsqrt` (contati,
  nessun `fmadd`); (2) con l'interprete cambiano registri dei blocchi di calcolo (FMA e divisione/radice sotto
  `fpuOpt`, nomi letti dal FNX-IR), non solo quelli della scrittura dei caricamenti (`load_wb`, che cambia anche con
  una sola `fld`).

**L5. Revisione.** `review` full con `--all-specialists` sul codice e revisore esterno nuovo a ogni giro.

## Decisioni (deciso da Claude, da rivedere)

- **D1. Come marcare le porte.** Prima scelta: un `comb.or` di un solo operando (identità, valida in `comb`), se il
  convertitore la tratta come alias senza nuove operazioni. Se no: un `hw.wire` con nome. Si sceglie provando sul
  caso (d), prima di Rocket.
- **D2. Unico per istanza invece di leggere i nomi dopo l'appiattimento.** I nomi dopo l'appiattimento li hanno solo
  registri e fili con nome; le operazioni `comb` no (`fnx.py:35`). Rendere unico ogni modulo prima costa testo in più
  (l'appiattimento fa già tutte le copie, quindi il FNX-IR finale ha la stessa grandezza).
- **D3. Solo strada `firrtl`.** PicoRV32 (strada `verilog`) serve solo al test 7, che non chiede moduli.
- **D4. Costo prima della LUT.** Vedi L2.

## NOT in scope

- Costo per operazione dopo `bilancia` e `lut` (si riporta solo il totale).
- Mappa istanze sulla strada `verilog`.
- Rocket a più core con pile diverse (problema comune 5): serve solo ai test 4, 5 e 10, non ancora autorizzati.
- Eseguire qualsiasi test di Fable.

## Stima (da senior, lavoro per lavoro; giornata di circa 8 ore)

| Passo | Tempo | Motivo |
|---|---|---|
| L1 | 1-2 h | quasi tutta attesa di rete e compilazione di Verilator e rocket-chip; più 30 min per l'hash di Rocket grande |
| L2 | 2 h | una lista parallela in 3 punti, un programma piccolo, prove byte per byte |
| L3 | 8-10 h | passo sul testo `--ir-hw` (moduli annidati, nomi), lettura dei marchi, 4 controlli, caso a mano |
| L4 | 2-3 h | programma, ROM, FIRRTL nuovo, confronto con Verilator (circa 30 min di macchina) |
| L5 | 3-4 h | specialisti e revisori, correzioni |
| Totale | 16-21 h, circa 2-2,5 giorni | in `REVISIONE.md` avevo scritto 1,5 g: la revisione del codice non era contata |

Piano B per L3 se il passo sul testo non regge (per esempio firtool scrive forme che il passo non sa rendere uniche):
leggere i marchi solo dove CIRCT li dà già (nomi di registri e fili) e attribuire le altre operazioni al registro o
alla memoria più vicina che le legge. Vale per i test 1, 4, 5, 10; non per 2 e 3.

## Revisione (plan-eng-review, voce esterna)

**Giro 1: NON PULITO** (1 ALTO, 4 MEDI, 1 BASSO), tutti verificati nel codice citato e corretti nel piano:
ALTO prova della FPU ingannata da `fld` e da `fmadd` (L4); MEDI porte clock (D1), controllo (b) sul `next`, porte senza
valore (e), moduli originali da togliere (L3.1); BASSO controllo del costo vero per costruzione (L2). Confermati dal
revisore: NameLoc con alias valida, l'appiattimento non cambia le posizioni (`inlineRegion` senza `inlineLoc`), i nomi
prendono il prefisso dell'istanza, `comb.or` di un operando e `hw.wire` già trattati come alias.

**Giro 2: PULITO** (0 CRITICI, 0 ALTI, 2 MEDI in L4: `volatile` globali scartate da `link.ld`; `sqrt()` non diventa
`fsqrt`). Corretti nel piano; si rileggono con la revisione del codice di L4 (il revisore li ha provati compilando).
