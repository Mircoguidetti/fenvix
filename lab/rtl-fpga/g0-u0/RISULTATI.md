# G0 e U0: un banco UVM che tocca il chip a ogni ciclo, con il chip dietro il guscio (21/12/2026)

Compito: `PIANO-v4.md` fase 5, righe G0 e U0, anticipate su richiesta di Mirco del 21/12/2026. Scopo: mettere una
misura al posto della stima "con un banco UVM la velocità su lr10 scende a 1,4-2,1×" (`PIANO-v4.md` r. 391,
`testbench-clienti/velocita.py`). Macchina: questo contenitore (4 core Intel Xeon a 2,30 GHz, 15 GB). Costo: 0 €.
Revisioni: `docs/rtl-fpga/g0-u0/gstack/` (giri e rilievi in fondo a questo file).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** un banco UVM scritto da noi per PicoRV32 (agente con driver reattivo e monitor,
  transazione per ogni accesso, porta di analisi, scoreboard), che legge e scrive le porte del chip a ogni ciclo,
  gira con Verilator 5.054 e UVM 2017-1.0 e con UVM 2020.3.1, con il chip in Verilator e con il chip dietro un guscio
  fatto a mano davanti al modello C++ del motore. In tutte le combinazioni: 621.533 cicli, testo `"ok\n"`, valore di
  fine 3331305460 (uguali alla fase 1), `UVM_ERROR 0`, e la stessa **impronta** dei bit delle uscite che il banco usa per
  rispondere, a ogni ciclo (`68aff4b0567ced7e`, la stessa del chip in Verilator; `mem_instr`, che il monitor copia nella
  transazione senza usarlo, non è nell'impronta: lo copre la traccia completa, più sotto). Dal giro 2 l'impronta la controllano i
  banchi stessi (errore se diversa) e `analisi.py`/`analisi.awk` su ogni corsa: 35 corse su 35 uguali
  (`risultati/misure.csv`).
- **Verificato (MISURATO):** il costo del banco UVM per ciclo su questa macchina: **9,0-10,4 µs** con UVM 2017 e
  **11,3-12,6 µs** con UVM 2020 (due modi, 5 ripetizioni; cinque corse complete in cinque cartelle danno 8,78-12,91 µs di media).
- **Verificato (MISURATO):** sei gusci rotti apposta vengono presi tutti, anche quello con un solo bit sbagliato in
  alcuni cicli e il firmware che finisce uguale (`risultati/prove_rotte.txt`); se uno passasse, `rifai.sh` si ferma.
- **Verificato (MISURATO), U0:** l'esempio Antmicro gira con UVM 2017 e 2020; con un registro (`reg_dut.v`) fra driver
  e monitor, il registro in Verilator e il registro dietro il guscio danno gli stessi confronti, uguali uno per uno.
- **STIMATO, non misurato:** la velocità su lr10. Il costo del banco è misurato su questa macchina e su un banco
  piccolo (un agente, una porta di memoria); T_VER (Verilator multithread su lr10) è RIPORTATO da Parendi, su un'altra
  macchina; T_NOI (motore su FPGA) è il traguardo STIMATO del piano; il viaggio host-FPGA RT è STIMATO. Il banco UVM di
  un SoC grande ha più agenti: quanto costa per ciclo **non l'ho misurato**.
- **NON verificato:** banchi UVM pubblici di altri (U5); uscite combinatorie dietro il guscio (G3); valori X (il guscio
  passa al motore solo 0 e 1); chip con più clock; Verilator multithread per il banco; FPGA vera.

## Risposta in breve

**Sì, la strada regge con UVM.** Un banco UVM vero nella forma (agente, transazioni, scoreboard) gira in Verilator con
il chip dietro il guscio e dà esattamente lo stesso comportamento del chip in Verilator, bit per bit e ciclo per ciclo,
sulle 6 uscite che il banco legge (traccia completa, `traccia.sh`; le altre uscite il guscio a mano non le riproduce:
vedi "Come è fatto").

**Il costo misurato del banco è basso, ma è il costo di un banco piccolo.** Questo banco tocca il chip a ogni ciclo
(il caso peggiore del piano) e costa 9-12,6 µs per ciclo nella corsa delle tabelle (8,8-12,9 µs in cinque corse). Messo nella formula di `velocita.py` per lr10 vale il
**7,7-10,4%** del tempo di Verilator e dà **2,0-2,6×** contro il miglior Verilator multithread (STIMATO col costo del
banco MISURATO; i conti di questo file escono da `analisi.py` e, rifatti con le mediane, da `analisi.awk`). La
stima di prima (1,4-2,1×) supponeva un banco che costa il 20% o il 50% del tempo di Verilator (il 20% da un esempio
DVCon, il 50% senza fonte: `testbench-clienti/STIMA.md` §2): **non è lo stesso banco** di questa misura, quindi
questa misura non dice che la stima di prima era sbagliata. Dice che il 20% corrisponde a un banco 2,1-3 volte
più costoso di questo e il 50% a uno 8,6-12 volte più costoso.

**Come si chiude il dubbio:** misura a 0 €, 1-2 h (STIMATO): lo stesso banco con 1, 2, 4 e 8 agenti uguali, per vedere
come cresce il costo per ciclo e a quanti agenti si arriva al 20%. Poi U5 (banchi UVM pubblici di altri) dà il numero
su banchi veri.

## Versioni usate (tutte prese così come sono)

| Cosa | Da dove | Commit o versione |
|---|---|---|
| Verilator 5.054 | `lab/rtl-fpga/installa.sh` (da sorgente, hash controllato) | `bbb60a40` |
| UVM 2017-1.0 | copia nel sorgente di Verilator 5.054, `test_regress/t/uvm/uvm_pkg_all_v2017_1_0_nodpi.svh` | quella di `bbb60a40` |
| UVM 2020.3.1 | github.com/accellera-official/uvm-core | `78c06547` |
| Esempio Antmicro | github.com/antmicro/verilator-uvm-example | `e2c9b49a` |
| PicoRV32 | `installa.sh` | `ef203c2b` |
| Motore | `fase2/modello/motore.cpp`, compilato con lo stesso comando di `veloce.py` (`-O2`), usato da fuori | ramo `claude/agenti` al 21/12 |
| slang (P0) | `pyslang==9.1.0`, `--only-binary :all:`, in `/home/claude/venv-slang` | 9.1.0 |

Nessun file del motore, del compilatore o dell'interprete è stato cambiato: il guscio chiama l'interfaccia C del
modello (`fnxm_carica`, `fnxm_scrivi_v`, `fnxm_scrivi_c`, `fnxm_vcycle`, `fnxm_leggi_v`), la stessa di `veloce.py`.

## Come è fatto

- `guscio/prepara_pico.py`: firmware della fase 1, `picorv32.v` → FNX-IR → programma del motore (8 core, VCPL 587) →
  `pico.fnxm`, e la mappa porte → posti del motore (`mappa_pico.h`).
- `guscio/guscio_pico.sv` e `guscio_pico.cpp`: modulo con **lo stesso nome e le stesse porte di `picorv32`**. A ogni
  fronte di salita passa gli ingressi al motore, fa un Vcycle e mette sulle porte il valore dei registri dopo il fronte.
  Il banco non sa se c'è il chip o il guscio: cambia solo la lista dei file (`costruisci.sh`).
  Scorciatoia di G0, scritta nel file: il guscio riproduce solo le 6 uscite che il banco legge (`mem_valid`,
  `mem_instr`, `mem_addr`, `mem_wdata`, `mem_wstrb`, `trap`), che in PicoRV32 sono registri; tutte le altre uscite
  restano a 0, anche quelle che nel chip sono registri (`pcpi_*`, `eoi`, `trace_*`). Le uscite combinatorie in generale
  sono G3. Gli ingressi `pcpi_*` e `irq` il guscio li passa al motore, ma i banchi li tengono a 0 (come la fase 1):
  la loro strada nel guscio è provata solo con il valore 0.
- `uvm-pico/`: il banco UVM (`pico_pkg.sv`, `pico_if.sv`, `tb.sv`), con lo stesso comportamento di
  `fase1/banco/banco_pico.py`, e un banco semplice senza UVM (`tb_base.sv`) con la stessa memoria e la stessa impronta.
  L'impronta (FNV-1a a 64 bit) mescola a ogni ciclo dopo il reset `trap` e `mem_valid`, e a ogni accesso nuovo
  indirizzo, `mem_wstrb` e i byte scritti di `mem_wdata`: gli stessi bit di `banco_pico.usate()`. Valore atteso: quello
  del chip in Verilator.
- **Differenza dal piano, voluta:** il piano dice che il banco di G0 è quello di U0 (Antmicro). L'esempio Antmicro però
  non ha un chip e tocca un filo solo (vedi U0): non può dire quanto costa un banco che serve un chip. Per G0 ho scritto
  un banco nella stessa forma UVM (agente, driver, monitor, transazioni, scoreboard) per PicoRV32.
- `guscio/solo_motore.cpp`: il motore con il guscio C ma senza Verilator, per sapere quanto costa il motore da solo.
- `misura.sh`: tempo di orologio di ogni variante, una alla volta, con l'impronta; `analisi.py` e, in un secondo modo,
  `analisi.awk` (mediane invece delle medie, frequenze in kHz). Tutte e due si fermano se una corsa non è OK o ha
  un'altra impronta.
- `prove_rotte.sh`: i gusci rotti, che devono fallire.
- `rifai.sh CARTELLA_NUOVA`: tutto da zero (scarica, prepara, costruisce, prove rotte, misure, analisi, U0, P0, P1); si
  ferma con un errore se una prova rotta passa o se P1 non distingue i due casi. Ultima corsa: `risultati/rifai.txt`.

## G0: risultati (MISURATO, `risultati/misure.csv`, `risultati/analisi.txt`, `risultati/analisi_awk.txt`)

Tempo per ciclo di PicoRV32, media di 5 corse (35 corse, tutte OK, 621.533 cicli e impronta `68aff4b0567ced7e`
ciascuna), un thread:

| Variante | Chip | Banco | µs/ciclo | min-max |
|---|---|---|---|---|
| `rtl-base` | Verilator | semplice, senza UVM | 0,620 | 0,595-0,631 |
| `rtl-uvm17` | Verilator | UVM 2017 | 9,635 | 9,568-9,716 |
| `rtl-uvm20` | Verilator | UVM 2020 | 11,932 | 11,739-12,051 |
| `solo` | modello C++ del motore | in C, senza Verilator | 36,726 | 36,252-36,978 |
| `gus-base` | guscio + modello C++ | semplice | 37,561 | 36,963-38,537 |
| `gus-uvm17` | guscio + modello C++ | UVM 2017 | 48,002 | 47,151-48,979 |
| `gus-uvm20` | guscio + modello C++ | UVM 2020 | 50,138 | 49,861-50,461 |

Lo scarto fra la corsa più lenta e la più veloce della stessa variante va dall'1,2% al 5,7% (il più alto è
`rtl-base`, che dura 0,4 s).

Conti (Python con le medie, `risultati/analisi.txt`; awk con le mediane, `risultati/analisi_awk.txt`: i due danno
gli stessi numeri a meno di qualche decimo di µs):

| Cosa | Come | UVM 2017 | UVM 2020 |
|---|---|---|---|
| costo del banco UVM per ciclo, modo 1 | `rtl-uvm` − `rtl-base` | 9,02 µs | 11,31 µs |
| costo del banco UVM per ciclo, modo 2 | `gus-uvm` − `gus-base` | 10,44 µs | 12,58 µs |
| costo del guscio in Verilator (tetto alto) | `gus-base` − `solo` | 0,84 µs | 0,84 µs |

I due modi sono due misure diverse (chip diverso, corse diverse) della stessa cosa: quanto costa UVM in più rispetto
al banco semplice. Il modo 2 dà 1,3-1,4 µs in più (`analisi.py`, "modo 2 meno modo 1"): il banco UVM costa un po' di più quando il chip è dietro il guscio
(non ho cercato il motivo). Se si conta il modo 1 sul lato di Verilator e il modo 2 sul lato nostro (il caso meno
favorevole), la forchetta di velocità qui sotto diventa 2,01-2,52 invece di 2,03-2,60. Il costo del banco semplice (meno di 0,62 µs, perché `rtl-base` comprende anche il chip) non
è dentro B: contandolo, la velocità a RT 0 scende da 2,60 a 2,58 (UVM 2017) e da 2,52 a 2,50 (UVM 2020).

Cinque corse complete, in cinque cartelle, con lo stesso codice di misura: B = 8,99-12,40 µs (prima corsa),
9,07-12,63 µs (`rifai.sh` del commit `ae5fe100`), 9,02-12,58 µs (le tabelle di questo file, codice `6724e0e4`), 8,78-12,91
µs (`rifai.sh` con le correzioni del giro 2: velocità 2,03-2,61×, 2,00-2,53× con i modi mischiati), 9,18-12,61 µs
(`rifai.sh` con le correzioni del giro 3, `risultati/rifai.txt`: velocità 2,02-2,59×, 2,01-2,52× con i modi mischiati).
Le prime quattro sono in `risultati/storico/`.

Cosa vuol dire la riga `solo` (36,7 µs per ciclo): è il **modello software** del motore, che simula il motore ciclo
per ciclo sulla CPU; è circa 59 volte più lento di Verilator su PicoRV32 ed è atteso, perché il prodotto è il motore su
FPGA, non il modello. Qui serve solo a provare il guscio e a togliere il costo del motore per differenza.

### La velocità su lr10, rifatta col costo del banco misurato (STIMATO)

Stessa formula di `testbench-clienti/velocita.py`: velocità = (T_VER + B) / (T_NOI + B + RT), con il banco a ogni
ciclo; T_VER = 107,87 µs (RIPORTATO, Parendi), T_NOI = 35,97 µs (STIMATO, traguardo 3×), RT = viaggio host-FPGA
(STIMATO). "Con G": aggiunto anche il costo del guscio in Verilator sul lato nostro. La quota è B / (T_VER + B):
B è MISURATO qui, T_VER su un'altra macchina, quindi la quota è STIMATA.

| Banco | Quota (STIMATO) | RT 0 | RT 2 µs | RT 10 µs | Con G, RT 0 / 2 / 10 |
|---|---|---|---|---|---|
| UVM 2017, modo 1 (9,02 µs) | 7,7% | 2,60 | 2,49 | 2,13 | 2,55 / 2,44 / 2,09 |
| UVM 2017, modo 2 (10,44 µs) | 8,8% | 2,55 | 2,44 | 2,10 | 2,50 / 2,40 / 2,07 |
| UVM 2020, modo 1 (11,31 µs) | 9,5% | 2,52 | 2,42 | 2,08 | 2,48 / 2,38 / 2,05 |
| UVM 2020, modo 2 (12,58 µs) | 10,4% | 2,48 | 2,38 | 2,06 | 2,44 / 2,34 / 2,03 |
| stima di prima, quota 20% (26,97 µs) | 20% | 2,14 | 2,08 | 1,85 | - |
| stima di prima, quota 50% (107,87 µs) | 50% | 1,50 | 1,48 | 1,40 | - |

**Con questo banco: 2,03-2,60× (STIMATO).** Con RT fino a 2 µs: 2,34-2,60×. Se su un'altra CPU il banco costasse il
30% in più (16,4 µs), a RT 0 si avrebbe 2,37×. Il 3× senza banco resta il traguardo; con questo banco a ogni ciclo si
perde il 13-32%.

**Come si arriva più vicino al 3× con UVM** (già nel piano, non nuovo): il giro "corri da solo per N cicli o finché un
segnale cambia" (fase 3 e 4, C6). Questo banco guarda il chip a ogni ciclo, ma fa un accesso alla memoria ogni 4 cicli
(153.693 accessi in 621.533 cicli, MISURATO, `risultati/riassunti.txt`): un banco che aspetta fra due accessi lascia correre il motore.

### Prove che il confronto prende un errore (MISURATO, `risultati/prove_rotte.txt`)

| Guscio rotto | Banco | Esito |
|---|---|---|
| `rotto`: uscite in ritardo di un ciclo | semplice | uscita 1: nessun trap in 1.000.000 cicli |
| `rotto` | UVM 2017 e UVM 2020 | 5 `UVM_ERROR` ciascuno: nessun trap, testo, fine, cicli, impronta `7b7be821e2cf026e` |
| `sottile`: `mem_valid` = 0 nei cicli in cui il banco risponde (idea della revisione gstack, giro 1) | semplice | uscita 1: firmware finito uguale (621.533 cicli, `"ok\n"`, 3331305460), ma impronta `cc24953d101cd4ef` |
| `sottile` | UVM 2017 e UVM 2020 | 1 `UVM_ERROR` ciascuno: solo l'impronta è diversa |

Il guscio `sottile` mostra perché serve l'impronta: con il solo controllo di testo, fine e cicli passerebbe.

**Traccia completa (MISURATO, `risultati/traccia.txt`, `traccia.sh`, `uvm-pico/tb_traccia.sv`):** l'impronta di sopra
copre i bit che il banco usa per rispondere (`banco_pico.usate`, non `mem_instr`). Un banco a parte mescola TUTTI i bit delle 6 uscite riprodotte a ogni ciclo, reset
compreso: chip in Verilator e chip dietro il guscio danno `05a0b1b32028b015` tutti e due, e il guscio `sottile` si
ferma. Il guscio `istr` (`mem_instr` sbagliato nei cicli senza richiesta, un bit che il banco non legge: idea della
revisione gstack del giro 4) passa il controllo del banco ma cambia `tutto` (`b642092267ecad95`): `traccia.sh` esce
con 0 perché lo prende, e si fermerebbe se `tutto` restasse uguale a quello del chip. La traccia prende anche quello
che l'impronta del banco non vede. `rifai.sh` lo controlla.

## U0: esempio Antmicro (MISURATO, `risultati/u0.txt`)

**Cosa non si sapeva:** l'esempio Antmicro **non ha un chip**: il driver scrive un filo e i due monitor rileggono lo
stesso filo. Per metterlo "dietro il guscio" ho messo un registro (`u0/reg_dut.v`) fra driver e monitor
(`u0/tb_reg.sv`: unica differenza con `tb.sv` dell'esempio, due istanze dell'interfaccia e il monitor di ogni agente
sulla sua). Driver, monitor, sequenza e scoreboard dell'esempio sono presi così come sono.

| Variante | UVM | Esito | Confronti dello scoreboard |
|---|---|---|---|
| `orig-17`: esempio originale | 2017 | `UVM_ERROR 0`, `UVM_FATAL 0` | 9 uguali, 0 diversi |
| `orig-20`: esempio originale | 2020 | `UVM_ERROR 0`, `UVM_FATAL 0` | 10 uguali, 0 diversi (come il 18-19/12, `mercato/uvm/RISULTATI-UVM.md`) |
| `rtl-17` / `gus-17`: registro in Verilator / dietro il guscio | 2017 | `UVM_ERROR 0` | 9 e 9, stessa lista di lunghezze di `orig-17` |
| `rtl-20` / `gus-20` | 2020 | `UVM_ERROR 0` | 10 e 10, stessa lista fra loro (`diff` vuoto) |
| `rotto-17`, `rotto-20`: guscio con l'uscita sempre a 0 | 2017, 2020 | uscita 1 | la corsa si ferma: `Null pointer dereferenced` in `sig_scoreboard.svh:24` (`risultati/u0_rotti.txt`) |

Due cose trovate nell'esempio, non nostre:
- **Con UVM 2017 l'esempio fa 9 confronti, non 10**, anche tutto in Verilator senza il nostro chip: l'ultima
  transazione non arriva allo scoreboard prima della fine della fase. Uguale con e senza guscio. Non ho cercato la
  causa dentro UVM.
- **Lo scoreboard dell'esempio non conta le transazioni:** confronta `size()`, che in UVM è la capienza della coda (0
  per una coda senza limite, `uvm-core/src/tlm1/uvm_tlm_fifos.svh` r. 93-95), non `used()` (r. 102-104). Per questo
  il guscio rotto non dà un `UVM_ERROR` ma un puntatore nullo: la prova fallisce lo stesso (uscita 1), ma in modo brutto.
  Lo scoreboard confronta solo le lunghezze degli impulsi: un errore di tempi non lo vedrebbe, e una transazione persa
  da tutti e due i monitor nemmeno (è quello che succede con UVM 2017). Per questo `rifai.sh` confronta anche le liste
  dei confronti, una per una, fra esempio originale, registro in Verilator e registro dietro il guscio
  (`risultati/u0_liste.txt`: 9 con UVM 2017, 10 con UVM 2020, uguali nelle tre varianti). La prova seria del guscio
  resta quella di G0 (impronta dei bit che il banco usa per rispondere, a ogni ciclo, più la traccia completa delle 6 uscite).

## P0, P1 e U5c parte 1 (accanto a G0, come dice l'ordine del piano)

- **P0 (MISURATO, `risultati/p0_slang.txt`):** slang su `guscio_pico.sv` e `guscio_reg.sv`: 0 errori, 0 funzioni di
  sistema sconosciute; solo avvisi di conversione di segno (`logic[31:0]` → `int` nelle chiamate DPI).
- **P1 (MISURATO, `risultati/p1_nm.txt`, `risultati/p1_nm_negativo.txt`):** `nm -D --undefined-only` sulla libreria del
  guscio di PicoRV32: 0 simboli di Verilator (restano la libreria C++ e le 7 funzioni `fnxm_*` del motore). Controllo
  negativo (`guscio/p1_negativo.cpp`, una libreria che chiama `Verilated::threadContextp()->time()`): 5 simboli di
  Verilator. Il controllo distingue i due casi; `rifai.sh` li controlla tutti e due.
- **U5c parte 1:** l'ultimo tag di Verilator oggi è ancora v5.054 (`git ls-remote --tags`, 21/12, `risultati/verilator_tag.txt`): per la regola del
  piano non si rifà.

## Stima contro tempo vero (regola "molto prima = codice da rivedere")

Stima: 11-15 h di lavoro (STIMATO, primo messaggio del thread). Tempo vero dal sì di Mirco (11:55 UTC) al codice e
alle prime misure finite (12:48:13 UTC, `date -u` di quel comando): circa 53 minuti (MISURATO dagli orari del
thread e dei comandi; nessuno dei due orari è in un file del repo). È **molto prima** della
stima, come per la fase 1 (`REGISTRO-GSTACK.md`, voce 21, r. 34). Per regola il codice si è rivisto da capo con la domanda "cosa
manca?": la revisione gstack del giro 1 ha trovato proprio un pezzo mancante (nessun programma controllava l'impronta,
ALTO), aggiunto nel giro 2 insieme alla prova `sottile`.

## Cosa cambia nel piano (proposta, non applicata: `PIANO-v4.md` non è un file di questo lavoro)

- r. 391 e la tabella di `testbench-clienti/STIMA.md` §2: accanto a "1,4-2,1× (UVM)" va la misura "con un banco UVM
  a un agente che tocca il chip a ogni ciclo, costo del banco MISURATO 8,8-12,9 µs per ciclo (cinque corse), 2,0-2,6× STIMATO (G0); il
  banco di un SoC non è ancora misurato".
- G0 e U0 della fase 5: fatte, con questi file; il banco di G0 è un banco UVM nostro per PicoRV32, non quello di
  Antmicro (motivo sopra). G1-G4 restano: G0 è a mano e vale per uscite che sono registri.

## Revisioni

| Giro | Bersaglio | gstack `review` completa (`--all-specialists`) | Revisore esterno |
|---|---|---|---|
| 1 | commit `ae5fe100` | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSO (`gstack/01-review-giro1.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSO (`gstack/02-revisore-esterno-giro1.md`) |
| 2 | commit `6724e0e4` (correzioni del giro 1) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 4 BASSO (`gstack/03-review-giro2.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO (`gstack/04-revisore-esterno-giro2.md`) |
| 3 | commit `7358a16a` (correzioni del giro 2) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO (`gstack/05-review-giro3.md`) | PULITO: 0 CRITICO, 0 ALTO, 2 MEDIO, 3 BASSO (`gstack/06-revisore-esterno-giro3.md`) |
| 4 | commit `6fbc8165` (correzioni del giro 3) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO (`gstack/07-review-giro4.md`) | PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 0 BASSO (`gstack/08-revisore-esterno-giro4.md`) |
| 5 | commit `3da2abec` (correzioni del giro 4) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (`gstack/09-review-giro5.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`gstack/10-revisore-esterno-giro5.md`) |
| 6 | commit `a1216b89` (correzioni del giro 5) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`gstack/11-review-giro6.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`gstack/12-revisore-esterno-giro6.md`) |
| 7 | commit `c94316a7` (correzioni del giro 6) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`gstack/13-review-giro7.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`gstack/14-revisore-esterno-giro7.md`) |
| 8 | commit `3e46d049` (correzioni del giro 7) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO (`gstack/15-review-giro8.md`) | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO (`gstack/16-revisore-esterno-giro8.md`) |

Correzioni del giro 1 (tutte fatte in questo commit):
- ALTO (gstack 1) e MEDIO (esterno M1): l'impronta non era controllata da nessun programma e le prove rotte non
  fermavano niente. Ora i banchi confrontano l'impronta con quella del chip in Verilator (`pico_pkg.sv`,
  `tb_base.sv`, `solo_motore.cpp`), `tb_base.sv` esce con 1 su un errore, `misura.sh` salva l'impronta, `analisi.py` e
  `analisi.awk` controllano ogni corsa, `prove_rotte.sh` deve vedere fallire 6 gusci rotti (anche `sottile`, il
  controesempio della revisione) e `rifai.sh` si ferma se uno passa.
- MEDIO (gstack 2): la risposta in breve confrontava un banco piccolo con una stima per il banco di un SoC. Riscritta.
  Quota etichettata STIMATO, con le due macchine (anche BASSO B4 dell'esterno).
- BASSO: "scarto sotto il 2,5%" era falso (ora 1,2-5,7%, scritto); "differenze sotto 0,05 µs" fra Python e awk era
  falso (ora 0,17 µs, scritto); "uscite combinatorie" anche per uscite che sono registri (corretto qui e in
  `guscio_pico.sv`); controllo negativo di P1 non nel repo (ora `guscio/p1_negativo.cpp`, in `rifai.sh`); banco
  semplice non dentro B (effetto scritto: −0,02); prova rotta con UVM 2020 mancante (aggiunta); differenza dal piano sul
  banco di G0 non scritta (scritta).

Correzioni del giro 2 (solo bassi; tutti e due i revisori hanno anche rifatto le prove con gusci sbagliati in un solo
bit e in un solo ciclo, presi, e una traccia completa delle 6 uscite a ogni ciclo, uguale fra chip e guscio):
- `prove_rotte.sh` contava come "presa" anche una corsa mai partita (binario mancante, uscita 127). Ora una prova rotta
  vale solo se il banco ha dato il suo errore; altrimenti è "NON VALIDA" e lo script esce con 1 (provato con una
  variante che non esiste: uscita 1).
- `analisi.awk` non si fermava se mancava una variante. Ora sì (provato togliendo `gus-base`: uscita 1).
- U0: "uguali uno per uno" non lo controllava nessun programma. Ora `rifai.sh` confronta le liste
  (`risultati/u0_liste.txt`).
- Conti della relazione che non uscivano da un programma (scarti, 59 volte, forchette, 2,1-3 e 8,6-12 volte, 30% in
  più, banco semplice dentro B, modi mischiati): ora li stampa `analisi.py` ("altri conti della relazione").
- Frasi: "bit per bit" limitato alle 6 uscite lette dal banco; `pcpi_*` e `irq` provati solo a 0; modi mischiati
  (2,01-2,52); citazione di `REGISTRO-GSTACK.md` corretta (voce 21 alla r. 34).
- Non corretto, con il motivo: il conteggio "uguali" di `esegui_u0.sh` conta anche confronti dopo un errore; l'esito
  resta giusto perché si controlla `UVM_ERROR 0` e ora anche le liste.

Correzioni del giro 3:
- MEDIO (tutti e due): in `rifai.sh` `cmp orig rtl && cmp rtl gus` non fermava lo script se falliva il primo `cmp`
  (con `set -e` bash non si ferma su un comando prima di `&&`). Ora due righe separate.
- MEDIO (esterno): la forchetta "9-12,6 µs" veniva da una sola corsa e "8,78-13,10" mescolava una media e una mediana.
  Ora: 9-12,6 µs per la corsa delle tabelle, 8,8-12,9 µs (medie) per le cinque corse.
- BASSO: i conti nuovi erano solo in Python. Ora `analisi.awk` li rifà con le mediane (forchette, modi mischiati,
  volte, 30% in più, banco semplice dentro B, modo 2 meno modo 1, 59 volte); i numeri a mano (0,17 µs, 1,3-1,4 µs)
  ora escono dai programmi o sono tolti; `risultati/riassunti.txt` ha i riassunti delle corse buone (accessi), e
  `rifai.sh` li stampa.
- Prima corsa di `rifai.sh` con queste correzioni fermata dal disco pieno (ogni cartella occupa 8-11 GB): tolte le
  mie cartelle vecchie e rifatta da zero, uscita 0 (`risultati/rifai.txt`). Lo spazio ora è scritto in `rifai.sh`.
- BASSO: "bit per bit sulle 6 uscite" non lo controllava nessun programma. Ora `traccia.sh` (sopra).
- BASSO: "20-50%, cioè un banco di un SoC": i file del repo non dicono SoC. Corretto con le fonti vere.

Correzioni del giro 4 (giro 4: gstack PULITO, 1 MEDIO e 1 BASSO, `gstack/07-review-giro4.md`; esterno PULITO, 1 MEDIO,
`gstack/08-revisore-esterno-giro4.md`):
- MEDIO (tutti e due): la forchetta della quinta corsa (9,00-12,45 µs, 2,03-2,60×) non veniva da `risultati/rifai.txt`;
  molto probabilmente veniva dalla corsa fermata dal disco pieno, ma non è verificabile: quella cartella è stata
  cancellata per fare spazio. Corretta con i numeri del file: 9,18-12,61 µs, 2,02-2,59×, 2,01-2,52×. Corretto
  anche "quattro corse" in "cinque".
- BASSO (gstack): la prova negativa della traccia si fermava sull'impronta del banco, quindi nessun file mostrava che
  la traccia vede di più. Aggiunto il guscio `istr` a `traccia.sh` (`risultati/traccia.txt`).
- `risultati/traccia.txt` viene da `traccia.sh` lanciato nella cartella della quinta corsa dopo aver costruito
  `istr-traccia` (le altre varianti sono quelle della quinta corsa); `rifai.sh` intero con `istr-traccia` non è stato
  rilanciato (30 minuti e 8-11 GB per una variante di 4 secondi), quindi `risultati/rifai.txt` non ha ancora la riga
  `istr-traccia`.

Correzioni del giro 5 (solo testi, commenti e due file di prova in `risultati/`; nessun codice che misura cambiato):
- BASSO (esterno): "l'impronta copre tutti i bit che il banco legge" era falso per `mem_instr`, che il monitor UVM copia
  nella transazione ma nessuno usa. Frase corretta in cima e nel commento di `pico_pkg.sv` r. 5-7 (al giro 6 restavano altri tre punti, vedi sotto) (solo il commento: l'impronta
  attesa non cambia); `mem_instr` lo copre la traccia completa.
- BASSO (gstack 1): "con `istr` `traccia.sh` si ferma" era falso: esce con 0 perché lo prende. Corretto.
- BASSO (gstack 2): l'origine di 9,00-12,45 era scritta come certa. Ora scritta come non verificabile.
- BASSO (gstack 3): `Null pointer dereferenced` e l'ultimo tag di Verilator ora hanno un file
  (`risultati/u0_rotti.txt`, dalla quinta corsa; `risultati/verilator_tag.txt`, rifatto il 21/12 alle 17:19 UTC). Gli
  orari dei 53 minuti restano senza file: scritto.
- Note: commenti di `costruisci.sh` e `traccia.sh` aggiornati con le varianti `-traccia` e `istr`.

Correzioni del giro 6 (solo testi e un commento; nessun codice che misura cambiato):
- BASSO (gstack e esterno, lo stesso): la frase "l'impronta copre i bit che il banco legge" restava in tre punti
  (sezione della traccia completa, sezione U0, commento di `atteso_impronta` in `pico_pkg.sv`). Ora i tre punti
  parlano dei bit che il banco usa per rispondere (`banco_pico.usate`, non `mem_instr`). Prova: un guscio che sbaglia
  `mem_instr` in ogni ciclo con richiesta passa il banco UVM con l'impronta del chip e la traccia completa lo prende
  (`520f5ae30a1ee389` contro `05a0b1b32028b015`, MISURATO dal revisore gstack del giro 6 e rifatto dall'esterno del
  giro 7, cartelle cancellate; l'esterno del giro 6 cita la corsa del giro 5).
- Note dei revisori, non rilievi, lasciate così: `risultati/u0_rotti.txt` è copiato a mano dai log della quinta corsa
  (`rifai.sh` non lo rifà); `risultati/verilator_tag.txt` ha solo gli ultimi tre tag.

Correzioni del giro 7 (solo testo):
- BASSO (gstack e esterno, lo stesso): la riga "Note: commenti di `costruisci.sh` e `traccia.sh`..." era finita sotto
  il giro 6; è del giro 5 ed è tornata lì. Nota dell'esterno: la prova del giro 6 l'aveva misurata solo il revisore
  gstack; scritto.
