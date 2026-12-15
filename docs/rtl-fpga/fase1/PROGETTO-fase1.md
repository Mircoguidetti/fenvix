# Progetto tecnico della fase 1: banco di prova (15/12/2026)

Documento di progetto da far passare da gstack `plan-eng-review` prima di scrivere il codice. Ogni scelta è numerata
(S1, S2, ...): l'esito della revisione è nel registro `docs/rtl-fpga/REGISTRO-GSTACK.md`.

Cosa ho verificato oggi su questa macchina (MISURATO, comandi in `lab/rtl-fpga/installa.sh`, nome e posto fissati da `PIANO-v4.md` sez. 5):
- CIRCT `firtool-1.165.0` precompilato (sha256 `9ffa53e8...ca6`) parte solo con `libz3.so.4` presente: la libreria
  viene dal pacchetto Python `z3-solver==4.13.4.0`, copiata in una cartella nostra. CIRCT non è modificato.
- `circt-verilog --ir-hw --top=picorv32` legge PicoRV32 (commit `ef203c2`) in 0,4 s, ma lascia 2 `llhd.process`
  non convertiti: dentro ci sono 13 chiamate al task vuoto `empty_statement` (la macro `assert` di PicoRV32 fuori da
  FORMAL). Togliendo solo quelle chiamate e passando `circt-opt` con i passi llhd standard, resta solo hw/comb/seq
  più un `arith.select`: 143 registri `seq.firreg`, di cui uno è l'array 32×32 dei registri della CPU (142 semplici
  + `cpuregs`).
- Verilator `v5.054` si compila da sorgente con flex 2.6.4 (anche lui da sorgente) e un `help2man` finto nostro che
  scrive pagine man vuote (le pagine man non servono; Verilator non è modificato).
- KaHyPar 1.3.7 si installa con pip in un ambiente Python nostro.
- clang 18 della macchina ha il bersaglio `riscv32`: il firmware di prova si compila senza la catena GNU RISC-V.

## Cosa si costruisce (fase 1)

```
 Verilog del chip ──► circt-verilog ──► pulizia nostra ──► circt-opt (passi fissi) ──► MLIR hw/comb/seq (forma generica)
   (non modificato)     (non modificato)   (S2)               (non modificato)                 │
                                                                                               ▼
                                                                  convertitore nostro ──► FNX-IR (testo, S3)
                                                                                               │
                         ┌──────────────────────────────┬──────────────────────────────────────┤
                         ▼                              ▼                                      ▼
                interprete FNX-IR (S5)       divisore v0 (S7): FNX-IR ──► KaHyPar ──► pezzi ──► interprete a pezzi
                         │                                                                     │
                         ▼                                                                     ▼
            hash dello stato a ogni ciclo  ◄─── confronto (S6) ───►  Verilator (stesso Verilog, non modificato)
```

## Le scelte

**S1. Strumenti a versione fissa, fuori dal repo.** CIRCT `firtool-1.165.0` precompilato; Verilator `v5.054` da
sorgente; flex 2.6.4 da sorgente; KaHyPar 1.3.7 e z3-solver 4.13.4.0 con pip in `venv`; clang 18 di sistema. Tutto in
`/home/claude/strumenti` (fuori dal repo: 145 MB solo CIRCT). Nel repo: lo script `lab/rtl-fpga/installa.sh` che rifà tutto con
versioni e sha256 fissati. Alternativa scartata: pacchetti apt (chiedono permessi di sistema e versioni non fissate).

**S2. Pulizia nostra tra circt-verilog e circt-opt.** Togliamo dal testo MLIR solo le chiamate
`llhd.call_coroutine @X()` quando la coroutine `@X` ha il corpo vuoto (solo `llhd.return`), controllato dal programma,
non a mano. Poi `circt-opt` con questa lista fissa: `--canonicalize --llhd-hoist-signals --llhd-deseq
--llhd-lower-processes --cse --canonicalize --llhd-sig2reg --canonicalize --llhd-remove-control-flow --canonicalize
--cse --symbol-dce --hw-flatten-modules` e stampa in forma generica (`--mlir-print-op-generic`). Se dopo la
pulizia resta un `llhd.*`, il convertitore si ferma con errore (niente risultati silenziosamente sbagliati).
Alternativa scartata: definire macro del design (`-DFORMAL` rompe la lettura: verificato, 3 errori di slang).

**S3. Formato FNX-IR v0.** Testo, una riga per elemento, ordine topologico obbligatorio nel file FNX-IR. L'MLIR in
ingresso invece non è in ordine (in un `hw.module` un valore si può usare prima della riga che lo definisce: verificato,
`%117 = "comb.and"(%285, ...)`): il convertitore ordina (ingressi, registri e letture di memoria sono sorgenti) e si
ferma con errore, con i nomi, se trova un anello combinatorio (F1). Esempio:
```
fnxir 0
modulo picorv32
in clk 1 clock
in resetn 1
reg r12 32 init 0 clk  # nome: mem_rdata_q
mem m0 32 32 clk       # cpuregs: 32 parole da 32 bit
%5 = and 1 %3 %4
%6 = mux 32 %5 %in7 %r12
next r12 %6
memw m0 %en %addr %data
out mem_addr %9
```
Operazioni v0 (tutte con larghezza esplicita del risultato): `const, and, or, xor, add, sub, mul, divu, divs, modu,
mods, shl, shru, shrs, eq, ne, ult, ule, ugt, uge, slt, sle, sgt, sge, mux, extract (lo, larghezza), concat, repl,
memr`. Le operazioni a più argomenti di CIRCT (`and` a 3) diventano catene di operazioni a 2. I registri leggono il
valore all'inizio del ciclo; `next` scrive alla fine del ciclo. Un solo dominio di clock in v0 (PicoRV32 ne ha uno; Rocket ne ha uno solo se il clock del debug è collegato a
quello principale nel banco di prova: da decidere in S8, G5); più clock fanno fermare il convertitore con errore. `arith.select` diventa `mux`. Gli array (`hw.array`) diventano memorie (G1, dopo il revisore giro 1): la memoria
come stato è una sorgente; la lettura `memr m indirizzo` è un'operazione normale che dipende dal suo indirizzo (G2). Il
valore futuro di un registro-array deve essere un albero di `mux` e `array_inject` che parte dal registro stesso; il
convertitore lo traduce in una lista ordinata di scritture `memw m abilitazione indirizzo dato` (l'ultima vince):
`inject(e, i, v)` aggiunge la scrittura (i, v) a quelle di `e`; `mux(c, a, b)` mette `c` nelle abilitazioni di `a` e
`not c` in quelle di `b`. Una lettura su un array intermedio (`array_get(inject(e, i, v), a)`) diventa
`mux(a == i, v, lettura di e)`, e `array_get(mux(c, A, B), a)` diventa `mux(c, lettura di A, lettura di B)`,
ricorsivamente (N2). Così si rappresentano anche le scritture con maschera di firtool
(byte scritti uno alla volta, verificato dal revisore: catene di `inject` annidati) senza un campo maschera. Ogni altra
forma di array ferma il convertitore con errore. I nomi delle porte vengono da `module_type` (in forma generica le porte sono `%argN`); i predicati di
`comb.icmp` sono numeri, verificati: 0 eq, 1 ne, 2 slt, 3 sle, 4 sgt, 5 sge, 6 ult, 7 ule, 8 ugt, 9 uge, 10 ceq, 11 cne
(F4). Valore iniziale dei registri: l'attributo `preset` di `seq.firreg` se c'è (`reg [7:0] r = 5` e `initial r = 7`
danno `preset`, verificato dal revisore, K2), altrimenti 0 (in Verilog è X; Verilator si lancia con `--x-initial 0 --x-assign 0`, opzioni
verificate nella v5.054) (F2). Reset: `seq.firreg` con reset sincrono diventa `mux(reset, valore, dato)`;
con reset asincrono (`isAsync`) il convertitore v0 si fermava con errore (G4); superato da S8c-bis
(`gstack/17-plan-eng-review-S8-rocket.md`, contratto FNX-IR §4-5): accettato solo se il reset è direttamente una porta
di ingresso di 1 bit attiva alta e il valore è costante, ogni altra forma si ferma. Casi limite: spostamento ≥ larghezza dà 0 (`shrs`: tutti uguali al bit di segno);
divisione per zero dà il valore che dà Verilator, fissato dal test di S9 (non ferma l'interprete: CIRCT
calcola la divisione anche quando il risultato è scartato da un `mux`, verificato dal revisore; K4) (F7). Una sola tabella delle
operazioni (`ops.py`) usata da convertitore, interprete e divisore (F6).

**S3b. Correzioni dopo il revisore, giro 2 (H1-H6, revisione gstack in `gstack/03-plan-eng-review-giro2.md`).**
- H1. Memorie `seq.firmem` (circt-verilog le produce in alcuni casi, per esempio `if (we) m[wa] <= wd`, mentre altri
  casi con condizione restano registri-array come `cpuregs` di PicoRV32: tutte e due le forme sono gestite;
  firtool le produce per ogni `mem`):
  `seq.firmem` → `mem`; `read_port` con latenza 0 → `mux(abilitazione, memr(indirizzo), 0)` se la porta ha l'abilitazione (strada firtool:
  il Verilog fa `R0_en ? Memory[R0_addr] : 'bx`, verificato dal revisore giro 8, N1), `memr` se non ce l'ha (strada
  circt-verilog); con latenza L ≥ 1 si copia quello che fa il Verilog scritto da firtool
  (corretto al giro 3, I1, verificato dal revisore con Verilator): L registri interni per l'indirizzo e L per
  l'abilitazione, aggiornati a ogni ciclo; il dato è `mux(abilitazione ritardata, memr(indirizzo ritardato), 0)`
  letto sulla memoria del ciclo corrente (quindi una scrittura al ciclo t si vede in una lettura chiesta al ciclo t);
  `write_port` con latenza 1 → `memw`, con maschera → per ogni corsia `mux(bit di maschera, dato nuovo, valore letto
  a inizio ciclo)`; latenza di scrittura > 1 → errore. `read_write_port` (firtool la crea da sola quando lettura e
  scrittura hanno abilitazioni che si escludono, come nelle cache di Rocket; corretto al giro 4, J1) segue il Verilog
  di firtool, verificato: registri interni per indirizzo, abilitazione e modo aggiornati a ogni ciclo; dato =
  `mux(abil_rit and not modo_rit, memr(ind_rit), 0)`; scrittura: una `memw` abilitata da `en and modo`, con la parola rimessa insieme come per
  `write_port` (corsia k = `mux(maschera[k], dato nuovo, valore letto a inizio ciclo)`; coincide con il Verilog di
  firtool, che scrive ogni corsia quando `en & wmask[k] & wmode`).
  Più porte che scrivono sulla stessa memoria (corretto al giro 6, L1): in v0 il convertitore si ferma con errore se
  una memoria ha più di una porta che scrive (`write_port` o `read_write_port`). Motivo, verificato da due revisori
  con Verilator: l'ordine in cui firtool mette le scritture nel Verilog non segue il FIRRTL né il testo MLIR (porte in
  ordine alfabetico, e la porta lettura-scrittura in un blocco separato che perde sempre): una regola dedotta da
  pochi casi sbaglierebbe in silenzio. Le memorie di Rocket viste dai revisori (cache dati e istruzioni) hanno una sola
  porta che scrive; se in S8 compare una memoria con più scrittori, la regola si ricava leggendo il Verilog scritto da
  firtool per quella memoria (numerazione W0, W1, ... e blocchi `always`) e si prova con Verilator. Con un solo scrittore la porta
  con maschera è una sola `memw` abilitata da `en` (o `en and modo`), con la parola rimessa insieme corsia per corsia
  come scritto sopra (corretto al giro 7, M1: la vecchia regola K1 "una scrittura per corsia" contraddiceva `memw`
  a parola intera e sbagliava in silenzio, provato dal revisore). Regola generale per tutte le porte: per ogni forma di porta esiste un test che confronta con Verilator il Verilog
  scritto da firtool per quella forma.
- H2. Chip in Chisel (Rocket): si legge il FIRRTL con `firtool --ir-hw --lowering-options=disallowPackedArrays`
  (niente circt-verilog, niente processi llhd; verificato sui file di prova del revisore). Verilator riceve il Verilog
  scritto dallo stesso firtool con le stesse opzioni. Dopo firtool si aggiunge `circt-opt --hw-flatten-modules`
  (firtool lascia `hw.instance`; i nomi diventano `istanza/registro`). `hw.array_create` + `hw.array_get` diventano una catena di
  `mux` (attenzione: in `hw.array_create` l'ultimo operando è l'elemento 0); `hw.bitcast` → errore.
- J2 (giro 4). Regola generale: un'operazione che il convertitore non conosce lo ferma con errore (nome
  dell'operazione e posizione nel sorgente). Operazioni di servizio: `hw.wire` passa il valore così com'è;
  `seq.from_clock`/`seq.to_clock` sono collegamenti del clock e non entrano in FNX-IR; un modulo esterno
  (`hw.module.extern`, per esempio `plusarg_reader` di Rocket) si scarta solo se tutte le sue uscite arrivano soltanto
  a operazioni scartate (H3), altrimenti errore.
- H3. Operazioni senza risultati dei dialetti `sv`, `verif`, `sim`, `emit`, `om` (assert, printf, macro, dentro
  `sv.always`/`sv.ifdef`) si scartano: non cambiano lo stato. Il convertitore le conta e le stampa in un rapporto; se un
  loro risultato arriva a un registro, a una memoria o a un'uscita → errore. Sulla strada Verilog resta: `llhd`
  rimasto → errore.
- H4. Lista delle scritture: se un ramo di un `mux` è il sotto-albero dell'altro (`mux(c, inject(e, i, v), e)`), si
  condivide il prefisso `e` e si aggiunge solo la scrittura nuova con abilitazione `c`: una scrittura in più per
  corsia, crescita lineare (il revisore ha mostrato 2^k − 1 con la regola vecchia).
- H5. Copertura del confronto (corretta al giro 3, I2): il denominatore sono i registri e le memorie di FNX-IR, esclusi
  i registri interni aggiunti dal convertitore (segnati `interno`). Registri: stesso nome in Verilator, 100% su tutti i
  chip (la soglia del 95% di F9 è tolta). Memorie: mappa esplicita scritta dal convertitore. Strada Verilog: il nome
  Verilog si legge dalla posizione nel sorgente (`--mlir-print-debuginfo`: la memoria di `t.v` riga 2 colonna 13 è
  `m`, verificato; CIRCT la chiama `mem`). Strada firtool: il nome della memoria è quello del FIRRTL e il percorso
  Verilator è quello del modulo di memoria scritto da firtool (`<istanza>.<nome>_ext.Memory`), cercato per nome; se
  non si trova o è ambiguo → errore con l'elenco. I nomi che esistono solo in Verilator (logica tolta da CIRCT, per esempio `timer` in
  PicoRV32) si elencano a parte e non contano.
- H6 (corretta al giro 4, J3). Indici che possono uscire dalla memoria sono fuori dal supporto v0: circt-verilog li
  riporta già dentro la memoria in un modo (indice fuori → elemento CIRCT N-1) e Verilator in un altro (tiene i bit
  bassi), verificato dal revisore. Il convertitore controlla ogni memoria: se la larghezza dell'indice permette valori
  ≥ profondità, scrive un avviso con il nome della memoria nel rapporto. PicoRV32 non ne ha (32 elementi, indice a 5
  bit, verificato). Se il confronto trova una differenza su una memoria segnalata, si guarda prima l'avviso.

**S4. Linguaggio del convertitore e dell'interprete: Python 3 senza librerie esterne.** Il convertitore legge la forma
generica di MLIR (sintassi uniforme `%x = "comb.and"(%a, %b) : (i1, i1) -> i1`), più semplice da leggere senza
errori della forma "bella". Alternativa scartata: binding Python di CIRCT (non nel pacchetto precompilato) o C++ con
le librerie MLIR (più lento da scrivere; il modello C++ veloce è il lavoro della fase 2).

**S5. Interprete FNX-IR v0 (riferimento, non veloce).** Python con interi di larghezza qualsiasi, maschera dopo ogni
operazione. Ogni ciclo: valuta tutte le operazioni in ordine, poi aggiorna registri e memorie. Velocità attesa
(STIMATO): 1.000-5.000 cicli/s su PicoRV32, abbastanza per 10.000-100.000 cicli di confronto. Sui Rocket grandi
pochi cicli al secondo: si confrontano 100-1.000 cicli. Per questo l'interprete traduce FNX-IR una volta in una
funzione Python generata e poi la esegue a ogni ciclo; la versione semplice a tabella resta come controllo sui chip
piccoli (F10). È il "giudice" semplice che il modello C++ della fase 2 dovrà
uguagliare.

**S6. Confronto con Verilator ciclo per ciclo.** Banco di prova C++ nostro attorno al modello Verilator (Verilator
non modificato, opzioni `--vpi --public-flat-rw --x-initial 0 --x-assign 0`): a ogni ciclo legge con VPI tutti i registri e le memorie del design e le
uscite, e scrive `ciclo, nome, valore` in un file. L'interprete scrive lo stesso file. Un programma confronta: stessi
nomi (mappa dei nomi dal convertitore: ogni `reg` porta il nome Verilog; per le memorie il verso dell'indice,
corretto al giro 5, K3: solo sulla strada circt-verilog, con l'intervallo `[sinistra:destra]` letto da VPI: se
crescente, elemento CIRCT = destra − i; se decrescente, elemento CIRCT = i − destra (verificato: `[0:3]` → `sub`,
`[3:0]` diretto, `[1:4]` → `sub`, `[4:1]` → `add`); sulla strada firtool l'indice è sempre diretto, perché firtool
indicizza `Memory[addr]` senza conversione, G3), stessi valori, ciclo per ciclo, e calcola
l'hash dello stato per ciclo. Copertura: si conta quanti registri hanno il nome in comune; il confronto fallisce sotto il 100% (regola completa in H5) e stampa
l'elenco dei mancanti (F9).
La memoria esterna di PicoRV32 (programma e dati) è nel banco di prova, con la stessa regola nei due lati (risposta
`mem_ready` al ciclo dopo `mem_valid`), scritta una volta in un file di specifica comune; il firmware è compilato con
clang `--target=riscv32 -march=rv32i`.

**S7. Divisore v0.** Grafo: ogni operazione, registro e memoria è un nodo; ogni valore usato da più nodi è un
iperarco. KaHyPar (obiettivo km1, k = 2, 4, 8, squilibrio 3%, configurazione ufficiale `km1_kKaHyPar_sea20.ini`,
scaricata dal repo KaHyPar al tag `v1.3.7` con sha256 `fcac49bf...6466` perché il pacchetto pip non la contiene, F5),
input e output in file. Esecuzione a pezzi: ogni pezzo valuta solo le sue operazioni; i valori che attraversano i
pezzi passano da una coda esplicita, a giri (in ogni giro ogni pezzo calcola quello che può, poi gli scambi). Prova:
stesso hash dello stato dell'interprete intero a ogni ciclo. Numeri per la fase 2: giri di scambio per ciclo, valori
scambiati per ciclo, squilibrio.

**S8. Rocket: decisione rimandata a una revisione gstack separata** (Chipyard completo o rocket-chip da solo con
firtool), dopo PicoRV32, con le misure di questa macchina.

**S9. Dove sta il codice.** `lab/rtl-fpga/installa.sh` (per tutti i thread, PIANO-v4 sez. 5); `lab/rtl-fpga/fase1/`: `fnxir/` (convertitore, interprete, divisore),
`banco/` (banco di prova C++ Verilator, firmware), `test/` (test automatici). Test: per ogni operazione FNX-IR un
piccolo Verilog che la usa, confrontato con Verilator su valori casuali (larghezze 1, 7, 32, 33, 64, 65, 128).
Test negativi (F8): resta `llhd` → errore; anello combinatorio → errore; due clock → errore; array con forma non
riconosciuta → errore.

Test negativi aggiunti dopo il revisore: reset asincrono → errore; array con forma non riconosciuta → errore.

Il documento del formato per le altre fasi è `docs/rtl-fpga/contratti/FNX-IR.md` (padrone: fase 1, PIANO-v4 sez. 5).

Revisione: gstack `plan-eng-review` in `gstack/01-plan-eng-review-progetto.md` (rilievi F1-F10) e
`gstack/02-plan-eng-review-correzioni.md` (correzioni G1-G5 dopo il revisore esterno, giro 1).

## Stima (lavoro per lavoro, già in `STIMA-fasi-0-1.md`)
Strumenti 1 g; PicoRV32 di riferimento 1 g; convertitore 2 g; interprete 1 g; divisore 1 g; Chipyard 2 g; Rocket
piccolo 1 g; Rocket grande 1 g; revisioni 2 g. Totale 12 g (STIMATO).
