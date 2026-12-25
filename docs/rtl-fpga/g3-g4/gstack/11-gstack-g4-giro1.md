# Revisione gstack `review` (full review, tutti gli specialisti) di G4

**Verdetto: NON PULITO** (0 CRITICO, 1 ALTO, 4 MEDIO, 4 BASSO).
I numeri principali di G4 sono veri: li ho rifatti e tornano. L'ALTO sta nello script: può scrivere "exit 0" usando i file di una corsa vecchia. Le corse consegnate non ne sono toccate.

PR type: mixed (script, banco, Python, Scala, documento). Ho applicato da solo checklist e specialisti, senza altri agenti. Non ho eseguito i passi della skill che chiamano programmi esterni: gate-diff, precision gate, Codex, log, telemetria, aggiornamento. Gate edits: non misurato con lo strumento; dalla lettura a mano nessun controllo tolto, tranne `FNX_OTHER_SIMULATOR` (M3 e B1).

## Cosa ha verificato / cosa NON ha verificato
**Verificato (comandi eseguiti, file in `/tmp/rev52/gstack`):**
- **Rocket piccolo rifatto da una cartella pulita** (`gen`, `src`, `p1` copiati): exit 0; 21.527 cicli, 0 diversi; ritardo 21.336 diversi; bit rotto solo nelle righe 3000 e 3001 (`clean.out`).
- **Porte:** nomi, versi e larghezze uguali fra chip, `chip_sync` e guscio (77 porte nel piccolo, 114 nel grande). Tutte le uscite sono nel vettore: 37 uscite e 288 bit su 640; 63 uscite e 488 bit su 1024. Niente è tagliato (`ports.py`).
- **Impronta:** ogni riga riparte da START, e ogni passo (xor, per un numero dispari, xor) è invertibile. Una differenza in una sola parola da 64 bit si vede sempre.
- **Corse salvate dei due Rocket:** cicli, righe diverse, operazioni (111 su 10.346; 1.139 su 28.422), 2 blocchi con `posedge reset`, tempi di `genera.py` (6m31 e 14m57; PicoRV32 3m22) e del convertitore (15 e 22 s) tornano con i file.
- **PicoRV32, guscio di adesso** (`/tmp/g3/g4/pico`) sul banco `tb_pico_porte.sv`: stesse 4 impronte del chip, 621.533 cicli (vedi M1). P1 su questo guscio: ok.
- **Rocket grande con un banco più severo del loro:** il guscio vero è uguale al chip (vedi M2).
- **P0 vede `$c`:** messo nel modulo del chip o in un segnaposto di PicoRV32, viene fermato ("unknown system functions 1 -> NOT STANDARD").

**NON verificato:** `genera.py` sui Rocket e `prova_pico.sh` (vietati dal brief); la corsa intera del grande con lo script (letti i file, rifatto solo il guscio con il banco modificato); il passaggio Scala/FIRRTL; un simulatore diverso da Verilator; il superamento dei 14 GB (vedi B3).

## Risposte alle 3 domande
1. **La prova è abbastanza forte?** Per i risultati consegnati sì. Lo script però può dire "uguale" senza aver provato il guscio (A1), e il banco non vede un percorso ingresso-uscita del Rocket grande (M2).
2. **P0 e P1 sono quelli del piano?** Sì, P1 e la prova sulle due librerie sono come chiesti. `FNX_OTHER_SIMULATOR` è scritto nei risultati, con il suo costo. La scelta del solo chip come top invece non è scritta (M3).
3. **I numeri sono veri?** Sì. Quattro frasi vanno corrette o completate (M1, M2, B1, B2) e mancano due limiti (M3, M4).

## Rilievi

### A1. ALTO: un guscio che non si costruisce passa con "exit 0", con i file della corsa di prima
**Causa:** `lab/rtl-fpga/g4/prova_g4.sh`, righe 43-56 e 65.
- `run` ritorna 1 se la costruzione fallisce, ma è lanciato con `&` e `wait` (righe 54-55) o senza controllo (riga 56): il codice si perde.
- `$n.cycles` e `$n.log` vecchi non vengono cancellati, e il confronto li legge.
- Si perde anche il codice d'uscita di `Vtb` (riga 48).

**Prova:** cartella con i file della corsa buona. Nel guscio ho messo una riga che non si costruisce, dentro `` `ifndef FNX_OTHER_SIMULATOR `` (la parte che P0 non legge). Uscita di `prova_g4.sh s small` (`stale.out`):
```
P0 FnxRocketPorte: errors 0, unknown system functions 0 -> ok
P1 exit 0
late: does not build ... / wrapper: does not build ... / broken: does not build ...
wrapper: 21527 cycles, 0 with another hash than the chip, 15.727 s, runs of the program with the right value 2
exit 0
```
`wrapper.cycles` era ancora quello copiato prima della prova. Il caso è normale: lo script è fatto per essere rilanciato nella stessa cartella (salta `src` e `gen` se ci sono).

**Le corse consegnate sono a posto:** costruzioni e cicli hanno gli stessi orari (02:32-02:33 il piccolo, 02:33-02:37 il grande), e la mia corsa pulita dà gli stessi numeri.

**Correzione minima:** all'inizio di `run`: `rm -f "$W/$n.cycles" "$W/$n.log" "$W/$n.seconds"`. Poi salvare il codice di `Vtb` in un file e pretendere 0 per chip, chip_sync, wrapper e broken.

### M1. MEDIO: su PicoRV32 il guscio confrontato con il chip non è quello che passa P0
**Causa:** `RISULTATI-g4.md`, righe 12 e 20, che mettono insieme due gusci diversi senza dirlo.

**Prova:**
- `/tmp/g3/pico/prova_pico.txt` è delle 23:47 del 24/12, con il guscio delle 23:35, prima di altri 4 commit su `g1-g2`.
- P0 su quel guscio: `picorv32: errors 44 ... -> NOT STANDARD`.
- Il guscio che dà 0 / 0 è un altro (`/tmp/g3/g4/pico`, ore 02:06, fatto con `--senza-confronto`). Fra i file salvati ha solo le corse di velocità con `tb_base.sv`, non il confronto di tutte le uscite.

**Il risultato resta vero:** ho messo il guscio delle 02:06 su `tb_pico_porte.sv` e dà `tutto 05a0b1b32028b015, altre 232cf090af3908ad, logic f2789e4b7088e326, changes 5bb86`, uguale al chip. Non ho rifatto UVM né la versione a 2 FPGA con il codice nuovo.

**Correzione:** rilanciare `prova_pico.sh` in una cartella nuova con il codice di adesso, poi P0 e P1 su quel guscio.

### M2. MEDIO: il banco non prova gli unici percorsi ingresso-uscita nello stesso ciclo che ci sono, nel Rocket grande
**Causa:** `tb_rocket.sv`, righe 26, 91 e 123: a metà ciclo si capovolgono solo i `ready`. La riga 6 dice che le uscite che dipendono dagli ingressi dello stesso ciclo "must follow them", ma nessuna uscita dipende dai `ready` (0 cicli): questa parte non prova niente. `RISULTATI-g4.md`, righe 27-28, non dice che nel grande un'altra dipendenza c'è.

**Prova:**
- `big/gen/guscio_FnxRocketPorte.txt`: `inputs ['mem_b_bits_id', 'mem_b_valid', 'mem_r_bits_id', 'mem_r_valid']`.
- Capovolgendo anche `valid` e `id` delle risposte (`tb_valid.sv`), nel chip grande un'uscita cambia in **23.526 cicli su 24.300**; nel piccolo in 0.
- Guscio sbagliato apposta (`mut.sv`: quei 4 ingressi letti una volta sola, 1 ns dopo il fronte): con il banco di G4 dà 24.300 righe **uguali** al chip.
- Il guscio **vero** con `tb_valid.sv` è uguale al chip in tutte le righe: quindi è giusto.

Non è ALTO perché un guscio che legge quegli ingressi al fronte, l'errore più naturale e già provato in G3, prenderebbe il valore vecchio, e il banco campiona le uscite dopo il cambio.

**Correzione:** capovolgere anche `b_valid`, `r_valid`, `b_id`, `r_id` (è `tb_valid.sv`, circa 6 righe) e scrivere nei risultati i 4 ingressi.

### M3. MEDIO: P0 guarda solo il chip come top, e nei risultati non c'è scritto
**Causa:** `prova_slang.py`, riga 15; `RISULTATI-g4.md`, riga 20 e limite 4. È spiegato solo nel commento dello script.

**Prova:** stesso guscio di PicoRV32, stessa macro, senza `topModules`: **7 errori** (`unknown module 'FNX_GUSCIO_FERMO_module_picorv32_regs_of_the_chip_used_outside_the_wrapper'` e simili). I due Rocket danno 0 anche così. Gli errori sono voluti (segnaposto), ma un simulatore che prende come top ogni modulo non usato li vedrebbe. Non ho provato quali lo fanno.

**Correzione:** una riga nel limite 4: "P0 è fatto con il solo chip come top; senza, PicoRV32 dà 7 errori voluti dei segnaposto. In P2 il top va indicato".

### M4. MEDIO: manca un limite: sui Rocket il confronto a ingressi a caso non è stato fatto
**Causa:** `prova_g4.sh`, riga 35 (`--senza-confronto`); in `RISULTATI-g4.md` non compare.

**Prova:** i due resoconti del guscio dicono "confronto con Verilator a ingressi a caso: NON FATTO, --senza-confronto: il guscio può dare valori diversi dal chip senza saperlo". Su PicoRV32 invece quel confronto c'è (142 registri a ogni fronte, 5 corse da 8.000 cicli). Per i Rocket la prova è quindi un solo programma, corso due volte, e solo sulle uscite.

**Correzione:** scriverlo in "NON verificato".

### B1. BASSO: la causa dei 22 errori di P0 è scritta a metà
**Causa:** `RISULTATI-g4.md`, limite 4.
**Prova (`errs.py`):** il guscio delle 23:35 dà 44 errori: 22 per le tre virgolette, 21 "used before its declaration", 1 modulo sconosciuto. Il guscio di adesso senza la macro ne dà ancora 22, e **nessuno** è per le tre virgolette: 21 "used before its declaration" e 1 modulo sconosciuto. Quindi un simulatore che accetta IEEE 1800-2023 può fermarsi lo stesso. Il commento di `genera.py` lo dice, il documento no.
**Correzione:** aggiungere "e leggono un nome prima della sua dichiarazione". In `prova_slang.py`, riga 5, "as with any simulator that is not Verilator" va cambiato: la macro non si definisce da sola, la deve mettere l'utente.

### B2. BASSO: PicoRV32, momenti di lettura scritti per tutte le uscite
**Causa:** `RISULTATI-g4.md`, riga 12: "tutte ... a ogni fronte, 2 unità dopo e a metà ciclo".
**Prova:** in `tb_pico_porte.sv` solo `mix_la()` è chiamata dopo `#2` e a `negedge`, e legge le 5 uscite `mem_la_*`. Le altre (`tutto`, `altre`) sono lette solo al fronte. `RISULTATI-g3.md` lo dice giusto.
**Correzione:** "tutte a ogni fronte; le 5 `mem_la_*` anche 2 unità dopo e a metà ciclo".

### B3. BASSO: "supera i 14 GB" non ha un file di prova
**Causa:** `RISULTATI-g4.md`, limite 1.
**Prova:** la ricerca di `14 GB`, `MemoryError` e `Killed` nei `.log` di `/tmp/g3` non trova niente. Il comando che faceva la prova (`/tmp/g3/g4/gen.sh`) scriveva in `small/gen.log` e `big/gen.log`, riscritti da `gen2.sh`.
**Correzione:** salvare la misura (`/usr/bin/time -v`) o scrivere "visto, misura non salvata".

### B4. BASSO: le uscite delle corse non sono nel repo, e quella salvata del piccolo dice "exit 1"
**Prova:** `/tmp/g3/g4/small/g4.out` (02:22) finisce con `broken: not found` e `exit 1`: è di una versione precedente dello script. I file `.cycles` delle 02:32 sono buoni. Nel commit c'è solo `velocita-pico.csv`.
**Correzione:** mettere nel repo l'uscita finale dei due `prova_g4.sh` e di `prova_pico.sh`.

## Specialisti
- **Testing, reliability, cross-cutting:** A1, M1, M2.
- **Maintainability:** B1 (commento di `prova_slang.py`).
- **Security, performance, API, simplification:** nessun rilievo provato.
- **Data migration, state machines:** non applicabili.
