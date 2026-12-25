# Revisione tecnica di PIANO-g3.md (skill gstack `plan-eng-review`, tutte le sezioni, senza domande)

## Verdetto: NON PULITO — 0 CRITICO, 2 ALTO, 3 MEDIO, 4 BASSO
Il disegno regge: copia dello stato, ciclo di prova, `always_comb` per gruppo e numero del fronte. I due ALTO si chiudono con una fermata e con una scelta scritta sul riferimento; non serve cambiare strada.

## Verificato / NON verificato
**Verificato** con Verilator 5.054: un chip piccolo (`p/chip.v`: 2 registri, 4 uscite combinatorie con insiemi {a}, {b}, {}, {a,b}) contro un guscio scritto a mano come dice il piano (`p/shell.sv` + `p/stub.cpp`), stesso banco, 92 corse (banchi e opzioni diverse). Il motore qui è finto (stub), tranne dove è scritto "motore vero".
- Uguali al chip: ingresso cambiato fra i fronti e con `<=` al fronte; valore vecchio letto al fronte; clock ricavato da un'uscita combinatoria con registri `<=` (`t4`); un processo svegliato da un'uscita che legge le altre (`pair`); catena banco-chip senza anello vero (`loop`) e anello vero (`loop2`); tempo 0.
- Motore vero, PicoRV32 (1 e 2 FPGA): salva, 40 cicli, rimetti, stessi 40 cicli = stesso stato, partendo da 0, 1 e 50 Vcycle. `V, C, M, k, caselle, foto` bastano: `pend`, `pend_m`, `lst` si svuotano a ogni Vcycle (letto in `motore.cpp`).
- Includere `motore.cpp` e anche collegarlo a parte non passa in silenzio: "multiple definition".

**NON verificato:** il guscio vero (non esiste ancora); Rocket; `enum`, `signed`, porte larghe, due istanze, due gusci uno dentro l'altro; cocotb/VPI; `--threads`; simulatori diversi da Verilator. Ricerca sul web non fatta: ho usato i sorgenti e il manuale di Verilator installati.

## Rilievi

### A1. ALTO — con il solo `--fnx`, G3 toglie l'unica fermata sul reset asincrono: valori sbagliati in silenzio
- Il FNX-IR v0 accetta il reset asincrono attivo alto e scrive ogni lettura come `mux(rst, v, reg)` (FNX-IR.md §4, S8c-bis). Il registro però prende `v` solo al fronte del clock.
- Oggi con il solo `--fnx` lo ferma `classifica`, proprio perché l'uscita "è G3". Provato: `genera.py --top ar --fnx ar.fnx --nessun-segno` → `1 uscite non sono registri né costanti (G3 ...): q`. Lo dice anche il commento in `genera.py`, riga 843 circa ("lo ferma già il FNX-IR (G3)"). La seconda fermata (`uscite_bloccanti`, riga 846) c'è solo con `--verilog`.
- Dopo G3 quell'uscita è combinatoria e passa. Un impulso di reset fra due fronti (`p/ar.v`, `p/ar_tb.sv`), letture ai tempi 13, 23, 28, 38:
  - chip: `06 07 05 06`
  - guscio secondo il piano: `01 02 03 04`, e non si riallinea.
- Il piano mette il reset asincrono "fuori" ma non dice chi lo ferma; il confronto a ingressi a caso va per cicli interi e con il solo `--fnx` non si fa.
- **Correzione minima:** nel testo `.fnx` il reset asincrono non si distingue da un `mux` normale, quindi con il solo `--fnx` e almeno un'uscita combinatoria `genera.py` si ferma, salvo un'opzione esplicita del tipo `--nessun-reset-asincrono` scritta nel resoconto. Prova: `ar.fnx` deve fermarsi.

### A2. ALTO — "le stesse righe del chip" è falso con `$monitor`, `$strobe` e lettura dopo scrittura: il chip in Verilator 5.054 dà valori vecchi o anticipati
Sono i valori del chip a non seguire lo standard, non quelli del guscio. Ma il contratto è "stesse righe", e qui le righe cambiano in silenzio con banchi comuni.
- `$monitor` su un'uscita combinatoria (`p/s4.sv`): il chip stampa 9 righe, con la prima `0 m x=00` e valori in ritardo di mezzo periodo; il guscio 5 righe, giuste (`0 m x=04`, poi una per fronte).
- `$strobe` (`p/s1.sv`): con `a` 1→7 al tempo 1 il chip stampa `st 04`, il guscio `st 02` (giusto: 5^7). Nel chip anche tutti gli `@(x)` slittano di un passo.
- `always @(posedge clk) begin b = b+1; $display(..., y); end` (`p/t3d.sv`): il chip mostra già `y` con il `b` nuovo (`08 0a 0c 0e`), il guscio quello di prima (`07 09 0b 0d`).
- Causa isolata: il passo DFG di Verilator. Con `-fno-dfg` i tre casi diventano **uguali** (`s4nd`, `s1nd`, `t3bn`, quest'ultimo sulla variante `t3b`). Con uscite solo a registro `$monitor` è già uguale (`s6`): la differenza nasce con G3.
- Inoltre due processi diversi svegliati nello stesso istante (`always @(x)` e `always @(z)`) stampano in ordine diverso, anche con `-fno-dfg` (`d1nd`). Quell'ordine lo standard non lo fissa.
- Senza una regola, `fuzz_comb.py` trova queste differenze e può far scattare il piano B per un difetto che non è del guscio.
- **Correzione minima:** scrivere nel contratto che il riferimento è il chip compilato con `-fno-dfg`; il fuzz stampa da un solo processo, o confronta le righe dello stesso istante senza ordine; tenere i tre casi come prove fisse e scrivere il limite in testa al guscio e nel resoconto.

### M1. MEDIO — il punto 4 ferma banchi normalissimi (rumoroso, ma toglie una prova promessa)
- Banco `p/stop.sv`: `#1 a=7; ... repeat(3) begin @(posedge clk); a = a+5; b = b+1; end`. Il guscio si ferma al primo fronte: `STOP edge number: group 0 n=0 engine=1`. Il chip va fino in fondo.
- Perché: Verilator mette il blocco del fronte e l'`always_comb` nello stesso passo "act"; l'`always_comb` gira dopo che il motore è avanzato e prima che `fnx_edges_done` prenda il valore nuovo (si legge in `o-u10-gus/Vtb___024root__0.cpp`, `_act_sequent__TOP__8` e poi `_act_comb__TOP__0`).
- La prova 1 del piano ("al fronte con `=`") quindi fallisce.
- **Correzione minima, provata:** se il numero ricevuto è quello di un fronte prima, la funzione calcola con lo stato **prima** del fronte (la copia salvata c'è già) e gli ingressi di adesso, poi rimette lo stato nuovo. Ci si ferma solo se la distanza è maggiore di 1. Con questa regola (`p/stubp.cpp`): `stop.sv` uguale, `u10.sv` uguale (322 righe), `t1.sv` con `-fno-dfg` uguale (323 righe).
- La versione rotta della prova 4 diventa "usa lo stato nuovo invece di quello di prima".

### M2. MEDIO — la verifica di `force` fra due fronti sparisce con `--no-assert`
- Il piano usa "un'asserzione differita". Chip con `x = r^a`, `y = x+1` e `force d.x = 8'haa` (`p/f/`):
  - chip: `x=aa y=ab`;
  - guscio: si ferma (bene);
  - guscio compilato con `--no-assert`: `x=aa y=08`, e si ferma solo al fronte dopo.
- **Correzione minima, provata:** un processo normale, `always @(x or fx) if (x !== fx) $fatal(...)`, come i controlli di G1. Si ferma anche con `--no-assert`, senza falsi allarmi su 4 banchi (in due cambia solo l'ordine delle righe dello stesso istante, vedi A2).

### M3. MEDIO — la prova 7 e la versione rotta "memoria non rimessa" possono passare a vuoto
- Motore vero, PicoRV32, ingressi a caso: senza rimettere la memoria lo stato finale è **ancora uguale** (`memory not restored: same 1`, da 0, 1 e 50 Vcycle, 1 e 2 FPGA), perché in quei cicli la memoria non cambia in modo che conti.
- **Correzione minima:** la prova controlla prima che ognuno dei sei campi sia davvero cambiato fra salva e rimetti, e fallisce se uno è rimasto uguale; per `M` serve un chip che scrive in memoria a ogni ciclo. Una versione rotta per ogni campo.

### B1. BASSO — "cambia con `<=`, quindi insieme ai registri" è vero solo grazie a Q5
- Se un registro cambia con `=` e un'uscita combinatoria ne deriva, chi usa l'uscita come clock vede dati diversi (`p/t4.sv` con `BLK`: chip `00 02 04`, guscio `01 03 05`).
- Oggi non ci si arriva: il convertitore ferma tutte e 4 le forme provate (`div.v`, `div2.v`, `div3.v`, `e3.v`, errore Q5).
- **Correzione minima:** scrivere la dipendenza nel piano e aggiungere `div2.v` alle prove, con la fermata attesa.

### B2. BASSO — costo: molte chiamate per ciclo se non si tiene l'ultimo ciclo di prova
- `u10.sv`: 1.003 chiamate per 39 fronti (circa 26 per ciclo con 4 gruppi), 386 distinte. Su PicoRV32 un Vcycle costa 48 µs e rimettere lo stato 3,8 µs (MISURATO, macchina scarica, una corsa).
- Il piano riusa il ciclo di prova solo al fronte. **Correzione minima:** se il vettore di **tutti** gli ingressi e il numero del fronte sono quelli dell'ultimo ciclo di prova, rispondere dalla fotografia già fatta. Nella prova 6 contare anche le chiamate.

### B3. BASSO — ciclo di prova riusato al fronte e ingressi X
- Quando il Vcycle si riusa, `fnxg_ciclo` deve comunque contare gli X e rispettare `+FNXG_X_FERMA` (oggi stanno nello stesso ciclo che scrive gli ingressi, `guscio_comune.cpp`). Il piano non lo dice. Letto nel codice, non provato. **Correzione:** una riga nel piano e `prova_x.sh` su un chip con un'uscita combinatoria.

### B4. BASSO — `--threads-dpi all`
- Il manuale di Verilator dice che con quell'opzione le librerie DPI devono avere i loro blocchi (mutex). Con G1 c'è una sola chiamata per fronte; con G3 più gruppi usano lo stesso guscio. Con il valore normale (`pure`) non c'è problema, purché le funzioni **non** siano dichiarate `pure`. Letto nel manuale, non provato. **Correzione:** un mutex per guscio, o il limite scritto.

## Sezioni della skill
- **Scope:** accettato così com'è. File nuovi o cambiati stimati: 5-6 (`engine_snapshot.cpp`, `genera.py`, `guscio_comune.cpp/.h`, `fuzz_comb.py`, una prova): sotto la soglia di 8. Nessun taglio.
- **Architettura, due forme:** (a) stato rimesso e Vcycle intero (il piano); (b) tradurre in SystemVerilog solo la logica delle uscite. Raccomandata (a): la (b) crea un secondo traduttore, cioè due posti con la stessa semantica.

```
ingresso cambia -> always_comb del gruppo -> C: numero del fronte?
                                              uguale -> rimetti S(k), scrivi, Vcycle, leggi foto
                                              -1     -> S(k-1), leggi, torna a S(k)   [M1]
                                              altro  -> stop
fronte -> controlli (force, X) -> stessi ingressi? si: tieni | no: rimetti e rifai -> fnx_edges_done <=
```
- **Qualità:** nessun altro rilievo. Un solo padrone dello stato (il lato C).
- **Prove:** l'elenco del piano è buono. Da aggiungere: `ar.fnx` (A1), i tre casi A2, `stop.sv` (M1), `force` con `--no-assert` (M2), campi davvero cambiati (M3), `div2.v` (B1), X al fronte riusato (B3).
- **Prestazioni:** B2.
- **Decisioni:** raccomando di accettare tutte le correzioni sopra. Nessuna è stata applicata al piano.

REALITY: premise-table finding unverified=1 ("in Rocket quasi tutte" non ha una fonte nel piano; le 5 `mem_la_*` sì) lab/rtl-fpga/g1-g2/RISULTATI.md:92
REALITY: already-done pass G3 non è ancora fatto, classifica si ferma lab/rtl-fpga/g1-g2/genera.py:1009
REALITY: surface-check finding l'asserzione differita dipende da --assert (M2) docs/rtl-fpga/g3-g4/PIANO-g3.md:35
REALITY: binding-decisions pass motore.cpp non si tocca, piano B come nel piano generale docs/rtl-fpga/PIANO-v4.md:635
REALITY: numbers pass 10-15 h dichiarate STIMATE, velocità da misurare docs/rtl-fpga/g3-g4/PIANO-g3.md:3
REALITY: deferred-asks pass FPGA, più clock e reset asincrono scritti fuori; per il reset manca la fermata (A1) docs/rtl-fpga/g3-g4/PIANO-g3.md:41
REALITY: pr-count pass non si apre nessuna PR docs/rtl-fpga/g3-g4/PIANO-g3.md:1

Per rifare: `bash /tmp/g3rev/eng/p/run.sh NOME BANCO.sv [opzioni Verilator]` (chip e stub del piano); `STUB=stubp.cpp bash .../run2.sh ...` per la regola di M1; `p/snap FILE.fnxm` per il motore vero.
