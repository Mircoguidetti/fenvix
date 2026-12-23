# K1, piano: revisore esterno, giro 1 (23/12/2026)

Rivisto: `docs/rtl-fpga/cocotb-k1/PIANO.md`. Senza skill. Prove mie in `/tmp/rev-k1-piano-esterno/`: guscio generato di
`/home/claude/k1/lav/gen1` e `gen2`, cocotb 2.0.1, Verilator 5.054, banco di K0 (`banco.py`) con in più `altre`.

## Esito: NON PULITO. 0 CRITICO, 2 ALTO, 1 MEDIO, 3 BASSO

Il guscio regge cocotb in tutto quello che ho provato. I due ALTI sono prove del piano scritte male: Q9 fallirebbe con un
guscio sano, Q5 passa con un guscio rotto proprio nel punto che dice di controllare.

## Rilievi

### ALTO 1. Q9 non può tornare: il guscio non si ferma, perché la scrittura non arriva al registro
Piano r. 64: scrivendo `dut.mem_valid` "il guscio si ferma con «l'uscita mem_valid e' stata scritta da fuori»".
- **Prova:** test `s2_dep` (chip fuori dal reset, `mem_valid` = 1, `mem_ready` = 0; il test scrive 0 a metà ciclo e rilegge
  per 4 fronti). Chip e guscio: sempre 1. Il guscio finisce senza errori, "24 Vcycle". Uguale scrivendo `Immediate(0)`
  (si legge 0 solo prima della valutazione, poi torna 1), con `Force(0)`, e con `COCOTB_TRUST_INERTIAL_WRITES=0`. Con il
  chip in reset ho scritto anche al tempo 0 e subito dopo il fronte: nessuna fermata.
- **Causa:** con `picorv32` come modulo principale, cocotb scrive la copia della porta (`__VprimaryPorts.mem_valid`), che
  Verilator riscrive dal registro (`coco-gus/Vtop___024root__0.cpp` r. 479). Il controllo del guscio guarda il registro.
- **Effetto:** "Sì se Q1-Q12 tornano tutte" (r. 15) darebbe NO con un guscio che fa come il chip.
- **Rimedio provato:** un modulo sopra (`sopra.sv`, istanza `u`) e il test che scrive `dut.u.mem_valid`. Il chip legge
  `[1, 0, 0, 0, 0]` e va avanti; il guscio si ferma a 205 ns con il messaggio atteso. Q9 va fatta così. Nei risultati va
  scritto che con il chip come modulo principale la scrittura non ha effetto, né sul chip né sul guscio.

### ALTO 2. Q5 passa anche se il guscio perde il fronte al tempo 0, l'errore che vuole prendere
Piano r. 60: "un guscio può sbagliare proprio qui: il suo `initial` e il primo fronte sono allo stesso istante".
- **Controesempio:** guscio generato con una sola riga cambiata, `always @(posedge clk) if ($time != 0) begin` (`perde0.sv`).

| Q5, `Clock(...).start()` | valori del firmware | `tutto` | `altre` | Vcycle |
| --- | --- | --- | --- | --- |
| chip | giusti | 05a0b1b32028b015 | 232cf090af3908ad | - |
| guscio sano | giusti | 05a0b1b32028b015 | 232cf090af3908ad | **621.534** |
| guscio che perde il primo fronte | giusti | 05a0b1b32028b015 | 232cf090af3908ad | **621.533** |

- **Causa:** in quel fronte il chip è in reset e le uscite non cambiano, quindi le impronte non lo vedono. Il numero di
  Vcycle lo vede, ma il piano (r. 69) lo pretende solo per Q2-Q4 e Q6.
- **Rimedio:** in Q5 pretendere 621.534 Vcycle (uno più di Q2) e aggiungere questo guscio rotto come prova che deve fallire.
- Gli altri guasti al tempo 0 (guscio non ancora aperto, valore iniziale diverso) fermano il guscio da soli.

### MEDIO 1. Rilanciando con un altro commit, Q8 può fallire con un guscio sano
Piano r. 36: "i valori attesi sono del chip, quindi non cambiano". Per Q8 non è vero: `5ecfc5aeca77d195` è del guscio rotto,
e il bit rotto sta nell'uscita a registro più larga, che dipende dal convertitore.
- **Prova:** `g1-g2/risultati/risultato-rifai.txt` nella storia. A 2f214d97 il guscio sano è giusto (`05a0…`/`232c…`), ma
  `rotto-porte` dà `tutto 05a0b1b32028b015, altre ee8cbafef9e9b8f5`, perché `trace_data` era un registro da 36 bit. A
  6db27969 dà `tutto 5ecfc5aeca77d195, altre 232cf090af3908ad`. Con `rifai.sh … 2f214d97` Q8 non torna.
- Lo stesso vale per i limiti, dal testo di `PIANO-v4.md`: G5 (r. 781) porta i segnali interni nel guscio, quindi Q10
  smetterebbe di fermarsi (non l'ho provato: G5 non c'è ancora).
- **Rimedio:** Q8 chiede valori del firmware giusti e coppia `tutto`/`altre` diversa da quella del chip, come
  `prova_pico.sh`; il valore esatto si controlla solo al commit 6db27969. Q10 e Q11 si dichiarano legate a quel commit.

### BASSO 1. Q11 sul guscio non ha un atteso, ma conta per il "sì"
R. 15 vuole che Q1-Q12 "tornino tutte"; r. 66 per il guscio dice solo "si registra". Misurato adesso: chip **142.618** cicli
con `mem_la_read` = 1, guscio **0**, in silenzio. Si possono scrivere questi due numeri come attesi, legati al commit.

### BASSO 2. `cocotb-k0/` manca fra i file letti e non esiste al commit fissato
R. 33 elenca i file letti "al commit 6db27969"; il piano riusa `banco.py`, `test_pico.py` e `k0.py`, che non ci sono.
`git cat-file -t 6db27969:lab/rtl-fpga/cocotb-k0` risponde "exists on disk, but not in '6db27969'". Va scritto che K0 si legge
dal ramo e a quale commit; "con il codice di quel commit" (r. 36) vale solo per guscio e motore.

### BASSO 3. Q4: "come cocotb scrive sugli altri simulatori" non vale per tutti
`Makefile.inc` di cocotb 2.0.1, r. 135-136: con `nvc` e `ghdl` il valore di serie è 1, come con Verilator. Meglio "come sui
simulatori diversi da Verilator, GHDL e NVC".

## Controllato e giusto

| Voce | Risultato mio |
| --- | --- |
| Q1 sul chip (corsa `mem_la`, che è `porte` con un contatore in più) | tutti i valori, `tutto` e `altre` giusti |
| Q2 (idem), Q3 su 2 FPGA, Q4 | tutti i valori, 621.533 Vcycle; `gen2` ha 91 scambi |
| Q7 | "nessun trap in 1000000 cicli; accessi 326412", 1.000.001 Vcycle |
| Q8 a questo commit | firmware uguale, `tutto` 5ecfc5aeca77d195 |
| Q10 | chip: si legge; guscio: "contains no child object named reg_pc" |
| Q6 | il Makefile di cocotb costruisce e fa partire il guscio con le opzioni in `COMPILE_ARGS`; provato con `interno`, non con `porte` intera |
| `EXTRA_ARGS` passato anche al simulatore | vero (`Makefile.verilator`, riga della corsa) |
| Il guscio trova da solo il suo `.fnxm` | vero (percorso intero nel `.sv`; tutte le corse senza opzione) |
| Durata delle prove | i miei tempi, a macchina condivisa, danno circa 6 minuti con 4 insieme: la stima 5-7 regge |
| Limiti | solo K1; `g1-g2/` non toccato; un comando per rilanciare; K2 fermo |

Q12 non l'ho rifatta: è la P8 di K0, già passata in `cocotb-k0/risultati/prove.txt`.
