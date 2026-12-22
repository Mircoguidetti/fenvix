# G1-G2: generatore del guscio dal FNX-IR e ricerca dei nomi in C++ (22/12/2026)

Piano: `docs/rtl-fpga/PIANO-v4.md` fase 5, r. 474 ("G1-G2: generatore del guscio dal FNX-IR, DPI-C sopra
`libmotore.so`, ricerca dei nomi in C++", 11-17 h) e `docs/rtl-fpga/testbench-clienti/STIMA.md` §3 (G1 8-12 h, G2
3-5 h). Tutto in questa cartella; motore, compilatore, convertitore, G0 e N5 usati da fuori, nessun loro file cambiato.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):** la ricerca dei nomi in C++ contro Python (elenco, letture, scritture di ingressi e
  registri) su 5 programmi, con una versione rotta apposta che la prova prende; il guscio generato contro il chip
  simulato da Verilator, ciclo per ciclo, sul chip di prova con porte fino a 200 bit (anche 2 istanze e il programma
  diviso su 2 FPGA) e su PicoRV32 fino alla fine del firmware con i banchi di G0 (anche quello UVM); tre gusci rotti
  apposta (bit sbagliato, uscite in ritardo, file `.fnxm` sbagliato) che le prove prendono. Tutto rifatto da zero da
  `rifai_g12.sh` (sezione "Rifatto da zero").
- **NON verificato:** il guscio in un simulatore a 4 stati (VCS, Xcelium, Questa, xsim): Verilator è a 2 stati, quindi
  il ramo dei valori X e Z (`fnxg_ciclo`) non è mai stato eseguito; la scrittura delle memorie (non si può fare da
  fuori, sotto); i nomi ambigui (`a.b` e `a/b` tutti e due nel programma: nessun chip di prova li ha); un registro con il
  padrone su un posto di arrivo dello scambio (PicoRV32 su 2 FPGA ha 89 scambi, ma nessun padrone di registro è un
  posto di arrivo: il ramo "registro letto dalla fotografia" di `nomi.cpp` non è mai stato eseguito con un caso vero;
  le uscite si leggono sempre dalla fotografia, e quel ramo è provato); chip con più clock o reset asincrono (fuori da
  G1, sotto).
- **Dove ho cercato prima di scrivere:** il guscio a mano di G0 (`g0-u0/guscio/`), il guscio di prova di N5
  (`n5-clock/guscio/guscio.py`: campiona e rigioca in Python, non chiama il motore, quindi non è un guscio da
  generare ma la regola dei tempi per G3/U6), l'interfaccia C del motore (`fase2/modello/motore.cpp`, `extern "C"`),
  il formato `.fnxm` (`fase2/modello/esporta.py`), FNX-IR v0 e v2 (`docs/rtl-fpga/contratti/`). Nessun generatore del
  guscio dal FNX-IR esisteva nel repository: `grep -rl DPI-C` in `lab/rtl-fpga` trova i gusci a mano di G0 e U0, la
  prova di slang di `mercato/guscio-slang/` (un modulo di 4 righe) e `g0-u0/agenti/genera.py`, che scrive il guscio
  a mano di PicoRV32 ripetuto N volte (porte fisse, sopra `guscio_multi.cpp`), non un guscio generato da un FNX-IR.

## Risultato in breve

Sì, G1 e G2 funzionano sui chip con un clock: il guscio generato dà le stesse uscite del chip simulato da Verilator a
ogni ciclo, anche con porte oltre 64 bit, e PicoRV32 dietro il guscio generato finisce il firmware con il banco UVM di
G0 (UVM_ERROR 0, stessa impronta del chip). Il guscio generato riproduce 11 uscite su 18 di PicoRV32 (quello a mano di
G0: 6). Le altre 7 non sono registri (logica fra registri e porta), sono G3 e restano a X.

Una dipendenza vera trovata: **scrivere una memoria da fuori non si può** senza una funzione in più nel motore
(sotto). Serve per `uvm_hdl_deposit` su una memoria e per caricare una memoria del chip dal banco (U3).

## Cosa c'è

| File | Cosa fa |
| --- | --- |
| `nomi.cpp`, `nomi.h` | G2: legge le sezioni dei nomi del `.fnxm` (IN, REG, OUT, MEM, SCAMBI) e dà per ogni nome i posti (core, registro); legge e scrive lo stato con le funzioni C del motore. Regole in testa al file |
| `guscio_comune.cpp`, `.h` | G1, parte comune: apre un'istanza (motore + nomi), controlla lo sha256 del `.fnxm`, a ogni fronte scrive gli ingressi, fa un Vcycle, legge le uscite; X e Z contati (o fermata con `+FNXG_X_FERMA`) |
| `genera.py` | G1: chip (Verilog o `.fnx`) -> `.fnxm`, `guscio_TOP.sv` (stesso nome e porte del chip), `guscio_TOP.cpp` (DPI-C del chip), resoconto |
| `programma.py` | dal FNX-IR al `.fnxm` con compilatore e motore della fase 2 (stessa strada di `prepara_pico.py` di G0) |
| `chip/largo.v`, `chip/gerarchia.v` | chip di prova nostri: porte di 1-200 bit e memoria da 130 bit; nomi con il percorso |
| `prova_nomi.py` | prova di G2 (sotto) |
| `prova_largo.sh`, `prova_largo_piu.sh`, `banco/tb_largo.sv`, `banco/tb_largo2.sv` | prove di G1 sul chip di prova |
| `prova_pico.sh`, `banco/tb_pico_porte.sv`, `esadecimale.py` | prova di G1 su PicoRV32 con i banchi di G0 |
| `rifai_g12.sh` | tutte le prove da una cartella nuova |

## Come funziona il guscio generato

- Il modulo SV ha lo stesso nome del chip, le stesse porte con le stesse larghezze; ogni istanza apre il suo modello del
  motore (`chandle`), quindi due istanze dello stesso chip hanno due stati (provato).
- A ogni fronte di salita del clock: valori delle porte di ingresso (presi prima delle `<=` dello stesso istante, come
  G0) -> parole da 16 bit -> motore (in tutti i posti di ogni parola) -> Vcycle -> uscite `<=`. Prima del primo fronte le
  uscite hanno il valore iniziale dei registri.
- Un'uscita è riprodotta solo se nel FNX-IR è un registro (`out NOME %r`): dopo il Vcycle il registro ha il valore dopo
  il fronte, che è quello della porta del chip. Ogni altra uscita è G3: `genera.py` si ferma e le elenca, oppure con
  `--senza` le lascia a X. PicoRV32: `mem_la_read`, `mem_la_write`, `mem_la_addr`, `mem_la_wdata`, `mem_la_wstrb`,
  `pcpi_insn`, `eoi`.
- Il `.fnxm` ha lo sha256 scritto nel modulo generato: un file di un'altra compilazione si ferma con un messaggio
  (provato con il file del programma su 2 FPGA dato al guscio di quello su 1).
- Limiti scritti nel modulo e in `genera.py`: un clock; connessione per nome (l'ordine delle porte non è quello del
  sorgente); nessun parametro (il guscio è per i valori con cui il chip è stato convertito).

## Prove (MISURATO, Xeon 2,8 GHz, 4 core)

Numeri della corsa di `rifai_g12.sh` (sezione sotto); le prime corse a mano hanno dato gli stessi.

**G2, `prova_nomi.py` (200 cicli a caso per chip):**

| Programma | Nomi | Registri (con copie) | Scambi | Letture uguali a veloce | Scritture di registri, stato uguale all'interprete |
| --- | --- | --- | --- | --- | --- |
| `largo`, F = 1 | 29 | 8 (1 copia) | 0 | 6.600 | 105 |
| `largo`, F = 2 | 29 | 8 (1 copia) | 0 | 6.600 | 123 |
| `gerarchia`, F = 1 | 10 | 2 (0 copie) | 0 | 2.400 | 60 |
| `picorv32`, F = 1 | 175 | 148 (67 copie) | 0 | 39.600 | 84 |
| `picorv32`, F = 2 | 175 | 148 (147 copie) | 89 | 39.600 | 105 |

In ogni programma anche gli ingressi scritti da C++ danno lo stesso stato degli ingressi scritti da Python, e i 4
errori (nome sconosciuto, bit sopra la larghezza, scrittura di un'uscita, scrittura di una memoria) si fermano con il
loro messaggio. In `gerarchia` i nomi con il percorso (`u0/q`, `u0/m`, ...) si trovano anche con i punti (`u0.q`).
Versione rotta (`--rotto`, le copie non si scrivono): presa su ogni programma con copie, ai cicli 7-49 ("dopo le
scritture dei registri lo stato è diverso dall'interprete"); `gerarchia`, senza copie, saltato.

**G1 sul chip di prova (`prova_largo.sh`, 5.000 cicli; `prova_largo_piu.sh`, 3.000 cicli):** porte di 1, 4, 7, 33,
64, 65, 128, 130 e 200 bit. Il guscio generato dà la stessa traccia del chip simulato da Verilator (tutte le uscite a
registro a ogni ciclo, 5.000 righe); anche con due istanze con ingressi diversi e con il programma diviso su 2 FPGA. Il
guscio con un bit sbagliato al Vcycle 5 dà una traccia diversa alla riga 5; quello con le uscite in ritardo alla riga 1;
il guscio con il file `.fnxm` di un'altra compilazione si ferma ("non è il file .fnxm da cui è stato generato").

**G1 su PicoRV32 (`prova_pico.sh`, firmware della fase 1, 621.533 cicli):**

| Variante | Esito | `tutto` (6 uscite di G0) | `altre` (5 uscite nuove) |
| --- | --- | --- | --- |
| chip simulato da Verilator | OK | 05a0b1b32028b015 | d8761d28b06f77ad |
| guscio generato | OK | 05a0b1b32028b015 | d8761d28b06f77ad |
| guscio con le uscite in ritardo | ERRORE (nessun trap) | - | - |
| guscio con un bit sbagliato al Vcycle 5 (in `trace_data`) | OK | 05a0b1b32028b015 | f2db44c126436675 (diversa) |
| guscio generato, `tb_base.sv` di G0 | OK | | |
| guscio generato, banco UVM di G0 (UVM 2017) | UVM_ERROR 0, UVM_FATAL 0, impronta 68aff4b0567ced7e | | |

`tutto` è lo stesso valore del chip in Verilator di G0 (`g0-u0/risultati/rifai.txt` r. 11). Il bit sbagliato sta in
un'uscita che i banchi di G0 non leggono: la vede solo `altre`, ed è per questo che c'è `banco/tb_pico_porte.sv`.

**Velocità (`misura_velocita.sh`, 10 ripetizioni alternate, `tb_base.sv` di G0):** guscio a mano di G0 66,86 µs per
ciclo, guscio generato 67,67 µs; differenza per ripetizione +0,81 µs di media (+1,2%), −0,14 µs di mediana, da −6,17 a
+9,76 (`analisi_velocita.py`, `risultati/`). Quindi nessuna differenza misurabile: il rumore della macchina (deriva da
59,6 a 76,1 µs nella stessa serie) è più grande. Tutti e due sono più lenti dei 37,56 µs misurati da G0 il 21/12 con
lo stesso guscio a mano (`g0-u0/RISULTATI.md` r. 106): la macchina oggi è più lenta, non il guscio (stessa variante; `motore.cpp` e
`g0-u0/guscio/` senza commit dopo il 21/12, `git log`). I numeri assoluti di oggi non vanno usati per la velocità del prodotto.

## Dipendenze e cose fuori da G1-G2 (con la soluzione)

1. **Scrittura delle memorie (dipendenza vera, motore).** Il motore non ha una funzione C che scriva una memoria
   (`motore.cpp`, `extern "C"`: solo `fnxm_scrivi_v` e `fnxm_scrivi_c`, sui registri dei core; le memorie sono in un
   vettore suo, `M`). `fnxn_scrivi` su una memoria si ferma con "serve fnxm_scrivi_m". Soluzione: una funzione di 3
   righe nel motore, `fnxm_scrivi_m(m, core, indirizzo, parola)` (stessa forma di `fnxm_scrivi_v`), con la sua prova;
   il file è del motore (fase 2), quindi la aggiunge il suo padrone. Serve per U3 (`uvm_hdl_deposit` su una memoria e
   memorie del chip caricate dal banco, per esempio con `$readmemh` dentro il chip). La lettura delle memorie va già
   (dalla fotografia, `fnxm_stato`).
2. **Uscite che non sono registri: G3** (piano r. 475), come dice il piano. Il guscio di G1 le ferma o le lascia a X:
   non le dà mai sbagliate in silenzio.
3. **Più clock e reset asincrono:** il guscio di G1 campiona solo il fronte di salita del suo clock. I chip di FNX-IR
   v2 (N5) vogliono le regole di campionamento di FNX-IR v2 §5 (misurate da N5 con `guscio.py`): è U6 più G3. Il chip
   dell'adder (l'unico banco UVM pubblico che passa oggi il convertitore di N5, `g0-u0/u5/banchi/RISULTATI.md`) ha il
   reset asincrono: le sue uscite passano da un `mux` sul reset, quindi `genera.py` le dichiara G3.

4. **ISA v4** (`lab/rtl-fpga/isa-v4/`, proposta del 22/12: due Vcycle in volo e stato in doppia copia): se entra nel
   motore, `nomi.cpp` va rifatto sulla forma nuova dello stato (quale copia si legge e si scrive fra due Vcycle). Oggi
   il motore è quello della fase 2, e `nomi.cpp` ne segue le regole.

## Rifatto da zero

`bash rifai_g12.sh CARTELLA_NUOVA` rifà tutte le prove (nomi, nomi con la versione rotta, chip di prova, altre prove
sul chip di prova, PicoRV32). Corsa del 22/12 in `/home/claude/agw/g12r2`: 5 passi su 5 come attesi, in 26 minuti
(410 + 414 + 70 + 134 + 601 s); riassunto in `risultati/risultato-rifai.txt`. Una prima corsa (`/home/claude/agw/g12r`,
senza `prova_largo_piu.sh` e senza `gerarchia`) aveva dato gli stessi numeri sulle prove comuni. La misura di
velocità è a parte (`misura_velocita.sh`, a macchina ferma): `risultati/velocita.csv`, `velocita.txt`,
`analisi_velocita.txt`.

## Tempo

Stima del piano: 11-17 h per G1-G2 (STIMATO, fatta prima di G0). Tempo reale (MISURATO con l'orologio, 22/12, dalle
6:30 alle 8:20 UTC, in parte insieme al lavoro sui banchi di U5): circa 1 h 45 min di lavoro mio più circa 1 h di
macchina. È un decimo della stima: per la regola del progetto il codice va riletto da capo, e la revisione gstack e
quella esterna sono chieste come rilettura da capo di ogni file. Perché così corto, per quanto lo vedo: la stima è
stata fatta prima di G0, che ha dato il guscio a mano, i banchi e le prove rotte da copiare; l'interfaccia C del
motore è piccola (leggi e scrivi un registro di un core, Vcycle, fotografia); e due pezzi della stima non ci sono
perché non si possono fare qui: la scrittura delle memorie (dipendenza dal motore, sopra) e il ramo X/Z provato in un
simulatore a 4 stati (serve un simulatore commerciale o xsim). Le uscite che non sono registri erano già fuori (G3).
