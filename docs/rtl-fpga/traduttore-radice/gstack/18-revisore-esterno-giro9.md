# Revisore esterno, giro 9 (24/12/2026)

**Esito: NON pulito.** CRITICI 5 (3 del traduttore, 2 della prova), ALTI 0, MEDI 3, BASSI 5.

In breve: sulla parte "un clock solo, registri scritti con `<=`, niente anelli di logica" non ho trovato nessun valore sbagliato, e l'ho attaccata molto. I valori sbagliati in silenzio stanno in
tre posti precisi: clock fatti con `=`, memorie scritte da due clock che salgono insieme, anelli di logica su due fili. La prova del piano non poteva vedere il secondo (i suoi due clock
non salgono mai insieme) e, nei circuiti con moduli che Verilator tiene separati, non confronta i registri: con due PicoRV32 ne confronta 0 su 344.

I file dei rilievi sono in `/tmp/rev_g9_b/findings/`, i miei programmi in `/tmp/rev_g9_b/`.

## Cosa ha verificato / cosa NON ha verificato

**Verificato** (Verilator 5.054, questa macchina):

| Prova | Circuiti | Uguali | Fermati | Diversi | Traduttore morto |
| --- | --- | --- | --- | --- | --- |
| Confronto **mio** (`ind.py`), circuiti a caso di 5 generatori miei o cambiati da me | 1.440 | 1.158 | 246 | 3 (K3) + 30 solo per le opzioni (B4) | 3 (M1) |
| Giudice del repo (`check.py`) sui miei circuiti a caso | 687 | 513 | 167 | 5 (K1, K2, M2, B1) | 2 (M1) |
| Generatore dei clock del repo, ma con clock che salgono insieme (`gc.py`) | 270 | 250 | 15 | 4 (K1, K2) | 1 (M1) |
| File scritti a mano: FIFO a uno e due clock, UART, arbitri, macchine a stati, porte di clock, divisori, reset sincronizzati, RAM a due porte, latch, struct, union, interfacce, tre stati, funzioni, CRC | circa 150 | il resto | circa 15 | 20, tutti dentro i rilievi qui sotto | 2 (M1) |
| File di altri già visti con più di un clock (29 sui 1.651 di `prova-piccola-oggi.tsv`), con i clock che salgono insieme | 29 | 25 | 3 | 1 (K2) | 0 |

- Il confronto mio è diverso da quello del repo: C++ scritto da me che tocca solo le porte, Verilator **senza** `--public-flat-rw`, FNX-IR nella forma del prodotto (`watch=False`; il
  banco del repo prova sempre `watch=True`), stati mai rimessi, da 1 a 3 clock con periodi e fasi a caso (anche uguali), `interprete2.py` e anche `abbassa.py`.
- Due avvertenze sui miei numeri. Dopo aver trovato M2, i circuiti a caso della seconda riga li ho provati aggiungendo in memoria `-fno-life-post` al riferimento (i primi 222 senza). Una corsa del
  generatore di anelli è stata tagliata dal limite di tempo e non è nel conto: aveva già altri 6 circuiti diversi, tutti K3.
- Rifatti: 180 dei 3.240 casi noti (`known.py 3/18`): tutti con l'esito scritto. 291 dei 300 file di ChiBench già visti: 270 uguali, 12 fermati, 9 fra saltati e senza riferimento
  (i 9 che mancano li ha tagliati il mio limite di tempo). I motivi dei 12 fermati sono quelli della tabella della sezione 3.
- Conti del piano rifatti e giusti: somme delle righe (1.651, 300, 3.240, 1.400, 400, 188), -26% e -24%, 97% di errori visti, 0 su 3.000 = 0,0999%, secondo esame = 1,23 su 1.000,
  10.000 file x 43% x 85% = 3.655 (circa 3.300 tolti i "poco provati").

**NON verificato:** i 40.000 circuiti a caso, le raccolte intere e l'esame (non aperti, come da regola); i 22 chip della 5.4; i tempi e il conto delle istruzioni FNX-W; il numero 42.866 di
ChiBench (serve la rete); le prove N5; il motore vero. I 1.651 file li ho rifatti solo in parte. Non ho letto gli altri rapporti in `gstack/`.

## Rilievi CRITICI

### K1. Un clock (o un reset) scritto con `=`: valore sbagliato in silenzio
File: `A_blocking_divider.sv` (`always @(posedge clk) div = ~div;`, poi `q <= d` su `clk` e `r <= q` su `div`).

    check.py A_blocking_divider.sv bdiv rst clk=2
    DIFFERENZA tick 0: register bdiv.r: ours 0x8, Verilator 0x0 (109 in all)

Lo stesso con un contatore usato come divisore, un UART con il tick di baud fatto con `=`, un impulso usato come clock, `always @(posedge clk or negedge clk) cd = clk`, un multiplexer di clock
(`A_more_shapes.sv`: c1, c4, c5, c9, c12, c13) e con una lista incompleta `always @(st)` quando `st` è scritto con `=` (`A_list.sv`). Confermato dal confronto mio, senza `--public-flat-rw`.
Il divisore di clock scritto con `=` è codice comune.

**Causa:** in Verilator un processo che scrive con `=` un segnale da cui partono altri processi gira **prima**: i processi che fa partire si aggiungono allo stesso giro e leggono i registri `<=`
**vecchi**. Il traduttore tratta `=` e `<=` allo stesso modo (`moment.py:144`, `step`) e fa partire il secondo processo in un giro dopo (`netlist.py:418`, `settle`), quando i registri sono già
nuovi. `check_race` (`netlist.py:380`) guarda solo chi **legge** il segnale come dato, non chi **parte** da lui.
**Perché la prova non l'ha visto:** in 7.000 circuiti di `fuzz.py` (semi da 1.000.000, gli stessi della 5.1) quelli con un segnale scritto con `=` su un fronte e usato come clock o reset sono **0**
(`count_gen.py`). I 40.000 non lo troverebbero.

### K2. Memoria scritta da due clock che salgono insieme: byte persi, o ordine sbagliato
Due forme, stessa riga.
1. **Byte persi**, sul modello più comune di RAM a due porte con abilitazione a byte (`B1_template_xilinx.sv`; più piccolo: `B1_byte_lost.sv`). La porta A scrive un byte, la porta B un altro
   byte della stessa parola: ne resta uno solo. Lo standard qui non lascia dubbi.

       check.py B1_template_xilinx.sv bytewrite_tdp - clkA=2,clkB=2
       DIFFERENZA tick 124: memory ram_block[6]: ours 0x40200001, Verilator 0xad200001

2. **Ordine**: se le due porte scrivono la stessa parola, vince il clock che viene dopo **in ordine alfabetico**, non quello scritto dopo nel file (`B2_order.sv`, clock `wclk` e `aclk`).

       check.py B2_order.sv tdp_ord - wclk=2,aclk=2
       DIFFERENZA tick 0: memory tdp_ord.mem[2]: ours 0xd6, Verilator 0x8d

**Succede in codice vero già contato come "uguale":** `chimera/database/46896_tsn-soc_riscv_tb_core_icarus_tcm_mem_ram.v`, top `tcm_mem_ram`, con `clk0=2,clk1=2`: 18 differenze (tick 34,
`data0_o`: ours 0x72bff9a90041ac2d, Verilator 0x72bfcb290d41652d). È 1 dei 300 file di codice vero della tabella che dice 0 sbagliati.

**Causa:** `netlist.py:622-630` (`many_clocks`): ogni clock si calcola da solo, in ordine di nome, e le scritture si mettono una dopo l'altra; ognuna scrive la parola intera ricostruita dal valore
vecchio (`moment.py:177`), che non sa delle scritture dell'altro clock. Per i registri c'è il controllo (`len(found) > 1`), per le memorie no. Controprova (`general.py`): con il modo generale gli
stessi circuiti danno 0 differenze (`tdp_ord`, `tcm_mem_ram`) o si fermano (`bytewrite_tdp`).

### K3. Anello di logica che tiene un valore, scritto su due fili: valore sbagliato in silenzio
File: `C3_loop_two_wires.sv`, `assign loop = keep & held; assign held = set | loop;`.

    check.py C3_loop_two_wires.sv C3 - clk=2
    DIFFERENZA tick 13: output o: ours 0x3, Verilator 0x0 / register C3.q: ours 0xc, Verilator 0xb (81 in all)

Con le due righe scambiate (`C3b`) è uguale: il valore dipende dall'ordine in cui Verilator calcola i due fili quando `set` scende e `keep` sale insieme. Il traduttore dà lo stesso risultato nei due
casi, quindi in uno è sbagliato. Nel mio generatore di anelli capita in 3 circuiti su 210. È raro nei chip veri (celle a porte logiche), ma non dice niente.
**Causa:** `netlist.py:756` (`attempt`): il filo che diventa latch è quello su cui è caduto l'anello, e `check_latch` (`netlist.py:322`) controlla solo che quel filo sia stabile, non che scegliendo
l'altro si ottenga lo stesso valore. Per la regola R2 dovrebbe fermarsi.

### K4. La prova non confronta i registri dei moduli che Verilator tiene separati, e dice "0 differenze"
File: `C4_hidden.sv` contro `C4_seen.sv`: lo stesso circuito **sbagliato** (K1) dentro un modulo che Verilator tiene separato oppure no.

    C4  (modulo separato):  same, 0 differenze ... NOT COMPARED: C4.u.C4.u.alarm, C4.u.C4.u.div, C4.u.C4.u.q
    C4b (modulo unito):     DIFFERENZA tick 30: register C4b.u.r: ours 0x1b, Verilator 0xff (123 in all)

Non serve un commento speciale: basta un modulo grande usato due volte. Variabili di stato confrontate (`missing.py`):

| Circuito | Con uno stato | Confrontate |
| --- | --- | --- |
| 1 PicoRV32 | 155 | 155 |
| **2 PicoRV32** | 344 | **0** |
| **16 PicoRV32** | 2.752 | **0** |
| `b17` (ChiBench, contato come uguale) | 116 | 20 |

Restano confrontate solo le uscite, e le corse con "stati a caso" non cambiano niente in quei registri. La riga stampa solo 3 nomi, senza dire quanti sono, e `exam.py` conta questi circuiti fra i
confrontati. Tocca soprattutto la 5.4 (chip interi), dove i moduli separati sono la regola. Il piano dice che i nomi non confrontati sono "registri che Verilator toglie dal suo C++": qui non è vero.
**Causa:** `tree.py:80-81` mette il nome del modulo davanti a un nome che ce l'ha già (`pub3.P1.pub3.P1.q`), e `bench.py` non lo trova (`Members`; un secondo caso è `TOP__pub3__P1`, dove `__`
resta al posto del punto). Vanno in `missing` (`bench.py:139`) e l'esito resta `same` (`check.py:64-65`).
**Buona notizia:** corretti i nomi solo in memoria (`fixed.py`), 2 e 4 PicoRV32 e `b17` si confrontano per intero e danno 0 differenze.

### K5. I due clock della prova non salgono mai insieme
`check.py:43`: il primo clock ha periodo 2 e fase 0 (sale ai tick pari), gli altri periodo 6 e fase 1 (salgono ai tick 1, 7, 13). Nessun tick è in comune, e in `known.tsv` nessuna delle 3.240 righe ha
due clock scritti. `fuzz.py`, `public.py`, `sample.py` e quindi l'esame usano tutti questi due clock.

    public.py su tcm_mem_ram:                "same: 0 differenze ... 100% of the bits moved"
    lo stesso file con clk0=2,clk1=2:        18 differenze

Due clock uguali, o uno multiplo dell'altro, sono il caso normale. Così com'è la prova dichiara uguale un circuito sbagliato, e la frase "meno di 1 modulo su 1.000" della 5.3 non vale per i moduli con
più clock. Cosa serve: provare ogni circuito con più clock anche con clock uguali e con uno doppio dell'altro.

## Rilievi MEDI

**M1. Il traduttore muore se un clock dichiarato non fa partire niente** (`D_broken.sv`: `assign sclk_o = sclk`, clock `clk=2,sclk=4`): `ErroreFnx: operazione in non in ops.py`. Per il piano è un "guasto",
cioè un errore. Causa: `netlist.py:690` non dichiara gli ingressi che sono clock, ma il nodo che li legge resta. Con i clock trovati da soli non l'ho visto capitare; con quelli scritti dall'utente sì.

**M2. Il riferimento del progetto sbaglia dove il Verilator normale è giusto (falso allarme)** (`F_lifepost.sv`: `for (i=0;i<8;i=i+1) q[i] <= a[i] ^ (^q);`, senza reset): "DIFFERENZA, ours 0x8b, Verilator
0x9d". **Il nostro valore è quello giusto.** Con `--public-flat-rw` il passo `V3LifePost` di Verilator toglie la copia dei `<=` anche dentro un ciclo; con le opzioni normali, o con `-fno-life-post`,
Verilator dà il nostro valore (60 righe su 60 uguali). La R4 non lo conosce, quindi all'esame conterebbe come errore nostro. Rimedio: `-fno-life-post` nelle opzioni del riferimento (`tree.py:11`).

**M3. Una RAM a due porte con un clock solo e byte scritti in un `for` si ferma** (`I_tdp_loops.sv`, stesso modello di K2 con un clock): "written by more than one process on the same edge". È codice
normale e la sezione 3 non lo elenca fra le fermate. Causa: `netlist.py:394`, le scritture dentro un ciclo contano come senza ordine.

## Rilievi BASSI

- **B1. Falso allarme** su bit oltre la fine letti dall'argomento di una funzione (`G_oob.sv`): ours 0x1, Verilator 0x3. Per lo standard quel bit è x, quindi 0 va bene; il C++ di Verilator legge il bit
  accanto dell'argomento. La R4 riconosce solo i vettori oltre 64 bit (`execute.py`, `select`).
- **B2. Contatore a catena con più di 8 stadi: si ferma** con un messaggio sbagliato ("start each other without end"), `H_ripple.sv`, 12 stadi. Causa: `MAX_ROUNDS = 8`, `netlist.py:27`. Con 8 stadi passa.
- **B3. `$clog2` di un segnale si ferma** ("CLOG2 with a type that is not a vector", `E_clog2.sv`), anche se `execute.py` ha il codice per farlo.
- **B4. Prima del primo reset il Verilator senza `--public-flat-rw` dà altri valori** (`L_first_eval.sv`, `wire rst = ~rst_n`): ours 9, Verilator 0 al primo tick. 30 dei miei 460 circuiti sui clock; in uno
  la differenza dura per 122 uscite. Era scritto nel piano vecchio (`PIANO-v1`, sezione 4), con l'avviso all'utente: il piano nuovo non lo dice più.
- **B5. Numeri del piano:** nei "uguali" ci sono anche i "poco provati" della sezione 5 (25 dei 270 ChiBench rifatti) e la tabella non lo dice; righe di codice: `netlist.py` 796 e non 782, banco 423 e non
  409, prove 507 e non 640.

## Risposta alla domanda
1. **Sì**, esistono circuiti accettati con un valore diverso da Verilator senza dirlo: K1, K2, K3. K1 e K2 sono codice comune.
2. **No**, la prova del piano non se ne accorge sempre: K1 non è mai generato, K2 è nascosto dai clock scelti (K5), e nei chip con moduli separati i registri non si confrontano (K4). Prima di aprire l'esame,
   che si apre una volta sola, vanno corretti K4, K5 e M2: altrimenti l'esame misura meno di quello che dice, o conta errori che non sono nostri.
