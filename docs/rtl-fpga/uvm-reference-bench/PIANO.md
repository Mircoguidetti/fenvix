# Banco UVM di riferimento: piano corto (24/12/2026)

Base: `CRITERI.md` e `SCELTA.md`. Si ferma prima del guscio e dei pacchetti. Costo 0 €.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** porte dei chip, numero dei core, che il programma di Parendi fa lavorare solo il core 0 (`N4-MEMORIA.md`), che
  Verilator 5.054 porta con sé UVM 2017-1.0 senza DPI.
- **Superato il 24/12:** lr10 con il banco non è entrato nei 15 GB del container mentre si compilava anche il 5×5. Si costruisce e si
  lancia su GitHub Actions (regola 4 di Mirco); l'esito è in `RISULTATI.md`.

## 1. Il chip sotto prova
`prepare.sh CONFIG CARTELLA [guasto]` copia il Verilog di Parendi al commit fissato e lo cambia in modo dichiarato:
1. reset asincrono reso sincrono, come nella conversione di lr10 (`lr10-fnxir/prepara.sh`): così è lo stesso chip che va nel motore;
2. `expose_tiles.py` aggiunge a `DigitalTop` le uscite `tileK_*`, una copia dei fili della porta TileLink di ogni core; solo
   dichiarazioni e `assign`, controllato togliendole e confrontando con l'originale byte per byte;
3. `involucro.py` di `luce-giro4` (usato, non cambiato) dà `FnxTop`, con un clock e un reset, come nel motore.

Il chip ha sempre le uscite di tutti i core; quanti agenti guardano lo decide il banco. Così il chip è uguale per ogni numero di agenti.

## 2. Il programma
Con il programma di Parendi gli altri core stanno fermi e gli agenti non vedrebbero niente. Ne scriviamo uno, `traffic.S`:
- **zona privata:** ogni core scrive e rilegge blocchi suoi che cadono tutti negli stessi gruppi della sua cache dati (64 gruppi da 4
  blocchi), così la cache deve restituirli. I 128 KiB sono 2.048 blocchi, 32 per gruppo; i primi 2 di ogni gruppo (8 KiB) sono per
  codice e dati comuni, gli altri 30 per i core. Fino a 64 core ognuno ha ⌊64 / core⌋ gruppi interi; oltre 64, i core h e h + 64
  si dividono un gruppo, 15 blocchi a testa. Quindi ogni core ha almeno 15 blocchi dove ce ne stanno 4, anche su lr10;
- **rilettura:** a ogni giro il core rilegge quello che ha scritto nel giro prima, quindi servono almeno 2 giri; le prove ne usano 3;
- **zona comune:** contatori aggiornati da tutti con istruzioni atomiche, e un blocco conteso fra i core;
- **passo comune:** a ogni giro i core si aspettano, così lavorano tutti fin quasi alla fine;
- **fine:** ogni core manda il suo risultato su mmio, il core 0 aspetta tutti e scrive "test finito".

**Memoria: 128 KiB, tutta quella del chip**, non 64. La L2 è di 64 KiB, 128 gruppi da 8 blocchi: con 64 KiB di programma dopo poco
tutto resta nella L2 e il bus di memoria tace (MISURATO dai due revisori sul 3×3: con 64 KiB da 361 a 0 accessi ogni 10.000 cicli, con
128 KiB sempre 518-569). La memoria la fa il banco UVM, quindi i 64 KiB del motore qui non sono un limite. Il numero di giri è un
parametro scritto nel file `.hex`: lo stesso programma va bene per un test corto e per uno di 8 ore.

I risultati dei core stanno nel primo KiB dopo `0x60000000`. Il banco di Parendi (`TestHarness`) dà un controllo in più solo
sull'esito, non sui cicli: la sua memoria ha tempi diversi.

## 3. Il banco UVM
| Pezzo | Cosa fa |
| --- | --- |
| agente memoria (`mem_tl_0`) | monitor, driver, sequencer e una sequenza che risponde; ritardi a caso ma ripetibili con il seme |
| agente mmio (`mmio_tl_0`) | uguale; raccoglie i risultati dei core e "test finito" |
| agente di core (passivo) | un monitor che ricostruisce le transazioni dei 5 canali e controlla il protocollo |
| scoreboard | i controlli qui sotto |

`+AGENTS=n`, scelto al lancio senza ricompilare: 1 = memoria; 2 = anche mmio; da 3 = anche i primi n−2 core. Con 1 il bus mmio lo
serve un modulo semplice.

**Controlli:**
1. **Protocollo.** Codici ammessi, numero di pezzi giusto, ogni richiesta ha la sua risposta. Quattro tabelle per porta: richieste
   sul canale A; restituzioni sul canale C, che usano gli stessi numeri del canale A nello stesso momento; `Probe`, chiuso da un
   `ProbeAck` allo stesso indirizzo; `Grant`, chiuso da un `GrantAck` con lo stesso `sink`. Chi chiede di scrivere
   (`NtoT`, `BtoT`) deve ricevere il permesso di scrivere.
2. **Coerenza.** Mai un core con il permesso di scrivere un blocco mentre un altro core guardato ne ha una copia. Il permesso che il
   banco conosce è un massimo: il core butta i blocchi puliti senza dirlo (`DCache.sv` r. 2210-2213). Quindi `ProbeAck NtoN`
   è sempre giusto; sul canale C è un errore dichiarare un permesso più alto di quello noto. Sul canale A no: un `Probe` può togliere la copia
   mentre la richiesta `BtoT` aspetta in coda, ed è lecito (revisione del codice, giro 1).
3. **Dati.** Quello che un core riceve è l'ultimo valore scritto. Vale per i blocchi che solo i core guardati possono scrivere: la zona
   di ogni core guardato, e quella comune se si guardano tutti.
4. **Risultati.** Quelli mandati su mmio uguali a quelli calcolati dal banco senza il chip.
5. **Traffico.** Ogni agente deve vedere richieste in ogni finestra intera di cicli, non solo in totale.
   - Agente di core: dalla prima richiesta fino a quando quel core manda il suo risultato, perché dopo sta fermo. Se la prima richiesta
     non arriva entro un limite, è un errore. Alla fine ogni agente di core deve aver visto anche delle restituzioni sul canale C.
   - La finestra è un parametro (`+WINDOW`), almeno il doppio del silenzio più lungo misurato sul chip buono con quel numero di core e quei
     ritardi. Ogni corsa stampa il silenzio più lungo e avvisa se il margine manca (deciso da Claude, da rivedere).
   - Agente memoria: fino al primo risultato di un core (con 1 agente lo segnala il modulo semplice su mmio).
   - Agente mmio: tutti i risultati e "test finito".

**Fine del test.**
- Dopo "test finito" il banco aspetta che le richieste aperte si chiudano, al massimo N cicli, poi fa i controlli finali.
- Una richiesta aperta da troppi cicli, o un test troppo lungo, dà `UVM_ERROR` con core, canale e indirizzo e chiude la corsa con il
  riassunto UVM. Vale anche con 1 agente. Senza questo un chip che perde una risposta gira per sempre (MISURATO dai revisori).
- Ogni corsa stampa quali controlli erano accesi.

## 4. Prove che chiudono il lavoro
1. 3×3 con 1, 2, 4 e 8 agenti, 3 semi: `UVM_ERROR 0`, `UVM_FATAL 0`, test finito.
2. 5×5 con 14, 22 e 24 agenti: uguale. Con 24 si guardano tutti i core, quindi si accende anche il controllo dei dati comuni.
3. Chip o banco rotto apposta. Ogni guasto deve dare errori UVM; si scrive con quanti agenti si vede e con quanti no.

| Guasto | Controllo che lo deve vedere |
| --- | --- |
| una risposta persa (`ReleaseAck` o `GrantData`) | 1 e i limiti di tempo |
| la L2 dà il permesso di scrivere a chi vuole leggere mentre un altro core ha una copia | 2, da 4 agenti in su |
| un bit cambiato nei dati della L2 | 3 |
| la L2 si dimentica che un blocco è stato scritto, e lo perde (aggiunto dopo la revisione del codice) | 3 |
| un risultato di un core sbagliato | 4 |
| un core che non parte | 5 |
| una risposta con la misura sbagliata, innocua per il programma (aggiunto il 24/12 scrivendo il banco) | 1, da 4 agenti in su |

4. Banco che non dà falsi errori: il chip giusto passa con ritardi della memoria a 0 e a caso.
5. lr10: tabella porta per porta fatta da un programma, 3×3 contro lr10; poi lo stesso banco elaborato da Verilator su lr10 con le
   porte di tutti i 97 core collegate. Se memoria e tempo bastano si costruisce e si lancia anche lì con 1, 8 e 22 agenti.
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
| tante uscite in più: circa 440 bit per core | quanto rallentano Verilator non è misurato; nel guscio pesano sullo scambio: si scrive nella consegna |

## 7. Revisioni
| Giro | gstack `plan-eng-review` | Revisore esterno | Cosa è cambiato |
| --- | --- | --- | --- |
| 1 | NON PULITO: 0 CRITICO, 2 ALTO, 2 MEDIO, 2 BASSO (`gstack/01-plan-eng-review.md`) | NON PULITO: 0 CRITICO, 3 ALTO, 2 MEDIO, 3 BASSO (`gstack/02-revisore-esterno.md`) | memoria a 128 KiB; fine del test e limiti di tempo; due tabelle per porta; permessi come massimo; guasti ridefiniti, uno per controllo; 24 agenti sul 5×5; licenza di lr10 dichiarata; righe NVDLA, Caliptra e ucie corrette |
| 2 | NON PULITO: 0 CRITICO, 1 ALTO, 0 MEDIO, 2 BASSO (`gstack/03-plan-eng-review-giro2.md`) | NON PULITO: 0 CRITICO, 1 ALTO, 1 MEDIO, 0 BASSO (`gstack/04-revisore-esterno-giro2.md`) | controllo 5: solo mentre il core lavora (era lo stesso ALTO per tutti e due); blocchi disposti perché anche i 97 core di lr10 restituiscano dati; passo comune; tabelle per `Probe` e `Grant`; lr10 elaborato una volta |
| 3 | PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (`gstack/05-plan-eng-review-giro3.md`) | PULITO: 0 rilievi (`gstack/06-revisore-esterno-giro3.md`) | finestra del traffico come parametro, almeno il doppio del silenzio misurato |
