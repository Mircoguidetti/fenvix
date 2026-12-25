> **Nona lettura del giro 12 (25/12/2026): NON pulita.** Rapporto salvato così come l'ha scritto il revisore, sul codice `73232a88`. Ogni rilievo alto è stato rifatto da chi scrive il codice, ed era vero. 1 come sopra. 2 corretto: il valore è quello dello standard, con l'avviso. 3 corretto in gran parte: `axis_baser_rx_64` da 121 a 20 s di traduzione, `crc64` da più di 100 a 20 s; quello che resta è scritto fra i limiti. 4 corretto, anche con la colonna contata dalla fine. In più è corretta l'osservazione ritirata sui decodificatori: `m/c1`, `s/r2` e `s/r7` ora si traducono.

NON PULITO: 0 CRITICO, 3 ALTO, 1 MEDIO, 0 BASSO

# Revisore B ("avversario"): il traduttore Verilog -> FNX-IR v2

| N. | Voto | Cosa | Circuito più piccolo | Dove nel codice |
| --- | --- | --- | --- | --- |
| 1 | ALTO | Il bit più alto (riporto o prestito) di una somma o sottrazione di più di 64 bit, unito a un altro bit: il Verilator di un cliente dà un valore diverso dal nostro e **non c'è avviso**. Il nostro è giusto. | `findings/v/g3_comb.sv`, `findings/v/g1_branch.sv` | `front/cxx.py:71-72` (`WORDSEL`) |
| 2 | ALTO | Numero più piccolo diviso -1 (32 o 64 bit con segno), con numeri che diventano costanti solo dentro il processo: **il nostro valore è sbagliato** (0), il Verilator di un cliente è giusto, e **non c'è avviso**. | `findings/v/d4_divfn.sv` | `front/execute.py:190` |
| 3 | ALTO | Minuti di tempo sul modulo `lfsr.v` di verilog-ethernet (CRC e scrambler), usato da molti moduli della stessa raccolta: `axis_baser_rx_64.v` esce "lento" (300 s), cioè prova non superata. | `findings/slow/crc64.v` (185 s) | `front/execute.py:666` (`after`), `front/netlist.py` (`notes`) |
| 4 | MEDIO | Fermata falsa: tabella in un vettore solo, un processo per colonna, posto scritto `[ultimo -: larghezza]`. Con `+:` lo stesso circuito passa. | `findings/s/a1_minus.sv`, `findings/s/a4_comb.sv` | `front/execute.py:582` (`steady`) |

Non ho trovato nessun valore sbagliato in silenzio che sia diverso da tutte le versioni di Verilator (vedi però la nota nel rilievo 2).

## 1. ALTO: bit di riporto di una somma sopra i 64 bit, senza avviso

    module t(... input [63:0] a, b, input inv, ...);          // forma di g3_comb.sv
      wire [64:0] d = {1'b0,a} - {1'b0,b};
      assign y = (d[64] ^ inv) ? a[7:0] : b[7:0];

`g1_branch.sv` è l'unità dei salti di un processore a 64 bit: `diff[64] ^ inv` sceglie il prossimo `pc`.

Comando (per tutti): `bash tools/b.sh findings/v/g1_branch.sv findings/v/g3_comb.sv`

    g1_branch.sv DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 8: output pc: ours 0x4, Verilator 0x0 (9 in all)
    g3_comb.sv   DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 19: output y: ours 0xea, Verilator 0x31 (49 in all)

Stesso esito: `f1_msw`, `f2_tag` (qui sbaglia anche il riferimento con le variabili pubbliche), `h1_flag`, `h2`, e 4 circuiti del mio generatore `gn` (semi 26, 114, 125, 126, su circa 45).

- **Perché il nostro è giusto:** `d[64]` è un bit solo, quindi `d[64] ^ inv` vale 0 o 1. Con `-O0` Verilator dà il nostro valore. Con le ottimizzazioni (normale, `-O3`, `-fno-dfg`) toglie `& 1` e il C++ resta `(inv ^ temp[2U])`, ma `VL_SUB_W` lascia dei bit sporchi nell'ultima parola. È un errore di Verilator, corretto dopo la 5.054 (commit `023bafe`, #9354).
- **Causa da noi:** `cxx.py` considera sempre pulita ogni parola letta da un vettore (`return "u", *FULL["u"], ALL`).
- **Correzione provata nella mia copia (`fix/`):** l'ultima parola di un vettore locale scritto da `ADD`, `SUB`, `MUL`, `NEGATE`, `NOT` ha 0 bit sicuri. Con questa, i 6 circuiti scritti a mano hanno tutti l'avviso. Così com'è ne dà di troppo: 6 circuiti giusti su 6 riprovati lo ricevono. La larghezza vera (65) nel JSON dopo `cast` è già arrotondata a 96, ma nel file `.tree` c'è ancora (`wu96/65`): da lì si può essere precisi. Non ho rifatto i 4 circuiti a caso con la correzione.

## 2. ALTO: numero più piccolo diviso -1, il nostro valore è sbagliato e non c'è avviso

    always_ff @(posedge clk) begin int s; s = i;
      for (int k = 1; k > -2; k -= 2) s = s ^ (32'sh80000000 / k); q <= s; end

    d4_divfn.sv DUE RISPOSTE SENZA AVVISO: DIFFERENZA tick 1: output q: ours 0xfd0dd5da, Verilator 0x7d0dd5da (298 in all)

Con `i = 1` (`tools/ev.py findings/v/d4_divfn.sv t 3 i=1,1,1`): nostro `0x80000001`; normale, `-O3`, `-O0`, `-fno-dfg` e `-fno-expand` tutti `0x1`. Solo il modello con le variabili pubbliche è uguale al nostro.

- **Perché il giusto è l'altro:** -2^31 / -1 = 2^31, che in 32 bit è `0x80000000`. Quindi 1 ^ 0x80000000 ^ 0x80000000 = 1. Noi diamo 0 alla divisione, come fa la libreria di Verilator quando il conto si fa mentre il circuito gira.
- **Causa:** se i due numeri sono già noti, `g.op` fa il conto subito. `Netlist.division` (`netlist.py:476`), che ha proprio l'avviso "or of the smallest number by -1", non viene mai chiamata.
- **Correzione provata:** a riga 190 usare `g.make` anche per questo caso. `d4` riceve l'avviso. Il valore resta 0: meglio dare anche quello giusto quando i due numeri sono costanti.
- **Perché non CRITICO:** ogni valore sbagliato che ho visto è uguale a quello di almeno una versione di Verilator. In `d5_both.sv` ho messo due di questi conti nella stessa uscita a 64 bit: lì il numero intero non è uguale a nessuna delle versioni che ho confrontato, ma ogni metà sì. Chi legge la regola alla lettera può votarlo CRITICO.
- Altri: `d1_divlife.sv`; `c1b_divc.sv` (costanti su fili: lì il nostro è giusto e sbaglia `-O0`, sempre senza avviso). Nel codice vero è una forma rara. Con numeri che cambiano mentre il circuito gira (`d2_div.sv`) tutti danno 0: non è un rilievo.

## 3. ALTO: minuti di tempo su `lfsr.v`

`lfsr.v` calcola ogni bit con una funzione costante che ha cicli e array dentro (`wire [..] mask = lfsr_mask(n);` in un `generate for`).

| File | Giudice | Traduttore (CPU) | Avvisi (`notes`) | Operazioni, registri |
| --- | --- | --- | --- | --- |
| `crc8.v` (un registro CRC-32, 8 bit per volta) | 45 s | 5,6 s | 32,5 s | 241, 1 |
| `crc32.v` | 62 s | 32,0 s | 21,5 s | 907, 1 |
| `crc64.v` | **185 s** | non misurato | non misurato | 1.453, 1 |
| `arp_cache.v` | **163 s** | 19,2 s | 42 s | 349, 13 |
| `arp.v` | **167 s** | 18,9 s | 48 s | 857, 78 |
| `axis_baser_rx_64.v` | **300 s, "slow"** | **121,5 s** | 32,6 s | 1.791, 23 |

Il Verilator normale fa `crc32.v` in 1,9 s. La macchina era divisa con altri lavori (carico 4-6 su 4 processori): i tempi del giudice sono gonfiati, quelli di CPU molto meno. I 121,5 s di CPU per 1.791 operazioni bastano da soli. Il piano (riga "Grandezza") riporta 13 s per 90.608 operazioni e non dichiara questo caso.

- **Causa a:** ogni filo `mask` rifà tutta la funzione in simboli. `after()` riguarda da capo tutte le scritture dell'array a ogni lettura (nella misura con il profilo: 95.622 chiamate, 121 s su 173).
- **Causa b:** gli avvisi nuovi rilanciano Verilator altre due volte e scrivono alberi grandi (per `arp`: 115 MB di JSON e 121 MB di testo).
- **Correzione provata:** in `after()` saltare le scritture con un indirizzo costante diverso da quello letto (due righe). `crc32.v` scende da 32,0 a 13,5 s di CPU, con 0 differenze. Non basta da sola: serve anche fare i conti con numeri normali quando tutto è costante. Non l'ho provata su `axis_baser_rx_64.v`.

## 4. MEDIO: fermata falsa con `-:`

    for (genvar b = 0; b < 3; b++) always_ff @(posedge clk)
      if (be[b]) mem[(row*3 + b + 1)*8 - 1 -: 8] <= d[8*b +: 8];      // 4 righe da 3 byte, row di 2 bit

    a1_minus.sv FERMATO: t.mem: written by more than one process on the same edge (the order is not defined)
    a4_comb.sv  FERMATO: t.q: bits 0 to 7 are driven by 3 processes
    a2_plus.sv  | 0 differenze        (lo stesso circuito, scritto con +:)

- **Perché è falsa:** ogni processo scrive solo la sua colonna, e l'indice non può andare oltre la fine (4 righe, 2 bit). La sezione 3 elenca solo il caso in cui può.
- **Causa:** `steady()` non conosce `sub`, né una costante negativa sommata: quello che gira oltre 2^32 lascia solo un divisore potenza di 2, e con righe da 24 bit la colonna si perde.
- **Correzione (non provata):** aggiungere `sub` a `steady()` e trattare l'aggiunta di 2^32 - c come "meno c" quando il risultato non può scendere sotto 0.

## Osservazioni che non conto

- **Rilievo ritirato.** "A latch that is read and then written again" su logica senza latch (`findings/m/c1.sv`, decodificatore di indirizzi; `s/r7.sv`; `s/r2.sv`, arbitro). Il messaggio è falso, ma la forma è già nella sezione 3 ("un blocco di logica che scrive una riga di una tabella fatta di un vettore solo e la rilegge"). È codice comune: conviene metterla fra le prime da sistemare.
- Un avviso trovato solo con `-O0`, o a una riga che non si ritrova, può scusare una differenza vera nello stesso processo. L'ho letto nel codice, **non ho un circuito che lo prova**.
- `posedge clk iff e0 or posedge clk iff e1`: Verilator perde una condizione in tutte le versioni e noi con lui. Limite già dichiarato.

## Cosa ho verificato / cosa NON ho verificato

Verificato, sempre con il giudice del progetto se non scritto diverso:

- Circa 75 circuiti scritti a mano (`findings/v`, `s`, `m`, `big`): FIFO, arbitri, banchi di registri, macchine a stati, pipeline, passaggi fra clock, porte di clock, interfacce, struct, funzioni, task, e le forme di una decina di errori di Verilator corretti dopo la 5.054.
- Circuiti a caso di miei generatori, circa 700 con il giudice: `gl` ~100, `gm` ~85, `gk` ~100, `gn` ~45, `gb` ~80, `gr` ~300. Differenze: solo i rilievi 1 e 2 (5 circuiti). Fermate: il rilievo 4 e la forma già elencata dell'indice oltre la fine. Alcuni "senza riferimento".
- Confronto veloce fra il Verilator normale e quello con `-O0`, senza traduttore: più di 12.500 uscite (`gx1` 720, `gx2` 11.840), 0 diverse. Il metodo ritrova un errore noto messo apposta.
- Codice di altri: wb2axip 63 file (60 uguali, 2 senza riferimento, 1 fermato); serv 18 (17 uguali, 1 senza riferimento); biriscv 20 (17 uguali, 3 senza riferimento); verilog-ethernet solo i primi 5 (4 uguali, 1 lento: `axis_baser_rx_64.v`).
- Documenti: letti il blocco in cima e la sezione 3 del piano; i conteggi di righe dei file di `front/` tornano. Non ho trovato una frase falsa che cambi quello che farebbe chi legge, a parte il caso del tempo che manca.

NON verificato: ibex e il resto di verilog-ethernet; chip interi; le corse lunghe e la lista dei casi noti (vietate); i numeri delle corse su GitHub scritti nel piano; l'effetto delle mie correzioni sui casi noti del progetto. Le correzioni in `fix/` sono prove, non codice pronto.
