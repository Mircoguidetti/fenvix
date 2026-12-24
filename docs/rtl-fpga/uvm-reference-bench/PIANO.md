# Banco UVM di riferimento: piano corto (24/12/2026)

Base: `CRITERI.md` e `SCELTA.md`. Si ferma prima del guscio e dei pacchetti. Costo 0 €.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** porte dei chip, numero dei core, che il programma di Parendi fa lavorare solo il core 0 (`N4-MEMORIA.md`), che
  Verilator 5.054 porta con sé UVM 2017-1.0 senza DPI.
- **NON verificato:** che lr10 con il banco stia in 15 GB e in un tempo utile. Se non sta, su lr10 si fa solo il controllo delle
  porte e l'elaborazione di Verilator, e si dichiara.

## 1. Il chip sotto prova
`prepare.sh CONFIG CARTELLA [guasto]` copia il Verilog di Parendi al commit fissato e lo cambia in modo dichiarato:
1. reset asincrono reso sincrono, come nella conversione di lr10 (`lr10-fnxir/prepara.sh`): così è lo stesso chip che va nel motore;
2. `expose_tiles.py` aggiunge a `DigitalTop` le uscite `tileK_*`, una copia dei fili della porta TileLink di ogni core; solo
   dichiarazioni e `assign`, controllato togliendole e confrontando con l'originale byte per byte;
3. `involucro.py` di `luce-giro4` (usato, non cambiato) dà `FnxTop`, con un clock e un reset, come nel motore.

Il chip ha sempre le uscite di tutti i core; quanti agenti guardano lo decide il banco. Così il chip è uguale per ogni numero di agenti.

## 2. Il programma
Con il programma di Parendi gli altri core stanno fermi e gli agenti non vedrebbero niente. Ne scriviamo uno, `traffic.S`:
- ogni core scrive e rilegge una zona sua, con salti che riempiono la cache e la costringono a restituire i blocchi;
- contatori comuni aggiornati da tutti con istruzioni atomiche, e un blocco conteso fra core;
- alla fine ogni core manda il suo risultato sul bus mmio, il core 0 aspetta tutti e scrive "test finito".

Sta in 64 KiB. Dove lo fa anche il banco di Parendi (`TestHarness`), il ciclo e l'esito sono un controllo in più del chip e del programma.

## 3. Il banco UVM
| Pezzo | Cosa fa |
| --- | --- |
| agente memoria (`mem_tl_0`) | monitor, driver, sequencer e una sequenza che risponde; ritardi a caso ma ripetibili con il seme |
| agente mmio (`mmio_tl_0`) | uguale; raccoglie i risultati dei core e "test finito" |
| agente di core (passivo) | un monitor che ricostruisce le transazioni dei 5 canali e controlla il protocollo |
| scoreboard | i controlli qui sotto |

`+AGENTS=n`, scelto al lancio senza ricompilare: 1 = memoria; 2 = anche mmio; da 3 = anche i primi n−2 core. Con 1 il bus mmio lo
serve un modulo semplice.

**Controlli dello scoreboard:**
1. protocollo: codici ammessi, numero di pezzi giusto, ogni richiesta ha la sua risposta, niente resta aperto alla fine;
2. coerenza: mai un core con il permesso di scrivere un blocco mentre un altro core guardato ne ha una copia;
3. dati: quello che un core riceve è l'ultimo valore scritto. Vale per i blocchi che solo i core guardati possono scrivere: la zona di
   ogni core guardato, e quella comune se si guardano tutti;
4. risultati: quelli mandati su mmio uguali a quelli calcolati dal banco senza il chip;
5. un minimo di traffico visto da ogni agente, altrimenti errore: un banco che non guarda niente non deve passare.

## 4. Prove che chiudono il lavoro
1. 3×3 con 1, 2, 4 e 8 agenti, 3 semi: `UVM_ERROR 0`, `UVM_FATAL 0`, test finito.
2. 5×5 con 14 e 22 agenti: uguale. È il numero chiesto dal piano, e il 3×3 si ferma a 8.
3. Chip rotto apposta, almeno 4 guasti, uno per controllo: un bit nei dati della L2; un permesso sbagliato; una risposta persa; un
   risultato sbagliato. Ognuno deve dare errori UVM. Si scrive anche con quanti agenti si vede e con quanti no.
4. Banco che non dà falsi errori: il chip giusto passa con ritardi della memoria a 0 e a caso.
5. lr10: tabella porta per porta fatta da un programma, 3×3 contro lr10; poi lo stesso banco elaborato da Verilator su lr10 con 1,
   8 e 22 agenti. Se memoria e tempo bastano si costruisce e si lancia anche lì.
6. gstack e revisore esterno puliti.

Non si misura quanto costa un agente: è già misurato su PicoRV32, e la misura su questo chip è il lavoro dei pacchetti.

## 5. File
`lab/rtl-fpga/uvm-reference-bench/`: `prepare.sh`, `expose_tiles.py`, `compare_ports.py`, `sw/`, `uvm/`, `build.sh`, `run.sh`, `run_all.sh`
(tutto da zero), `results/`. Verilog scaricato, programmi compilati ed eseguibili restano fuori, in `$BENCH_WORK`.

## 6. Rischi
| Rischio | Cosa si fa |
| --- | --- |
| UVM con il chip non si compila in Verilator | si prova prima con il solo agente memoria |
| il 5×5 o lr10 è troppo grande per 15 GB | C++ con `-O0` o `-O1`, meno processi insieme |
| tante uscite in più: circa 440 bit per core | nel Verilator non contano; nel guscio pesano sullo scambio: si scrive nella consegna |
