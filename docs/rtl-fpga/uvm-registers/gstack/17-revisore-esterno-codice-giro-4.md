# Revisore esterno sul codice, giro 4 (commit 3b0698b1)

## Cosa ha verificato / cosa NON ha verificato

**Verificato, con prove fatte da me in `/tmp/rev-ext-c4`** (riferimento: lo stesso banco con il chip originale in Verilator 5.054):
- **Confronto a caso chip contro guscio** (`random_backdoor.py`, 2.000 cicli ciascuno, 1 FPGA), tutto uguale:

| Chip (`chips/`) | Che cosa ha | Registri + memorie | Scritture |
| --- | --- | --- | --- |
| `uart.sv` | UART con FIFO, parametri, package, enum, bit di stato | 19 + 1 | 1.823 |
| `irq.sv` | registri di una periferica, 4 moduli in un `generate`, registro da 71 bit, intervallo `[11:4]` | 23 + 0 | 1.971 |
| `intc.v` | controllore di interruzioni, timer, 8 moduli da un bit, nomi doppi dello stesso filo, `parallel_case` | 19 + 0 | 1.951 |
| `rf.sv` | banco di registri, pila con puntatore, memorie `[0:7]` e `[15:8]` | 7 + 2 | 1.554 |
| `odd.sv` | scelta a un bit acceso, spostamenti, valori iniziali | 9 + 0 | 1.973 |
| `uniq.sv` | `unique case`, `unique if`, `priority case` senza un ramo, dietro una chiave di 32 bit | 7 + 0 | 2.036 |
| `c2.sv` (del repo) | logica G3 | 5 + 1 | 1.703 |

- **Nomi:** letta la tabella di `intc`, `odd` e `c2`: ogni registro ha il suo nome e il suo intervallo, nessun filo con un altro nome è preso per il registro.
- **Momenti** (`tb_time.sv`, `tb_arr.sv`): due istanze in un `generate` e in un array; tempo 0, prima della fine del reset, clock che parte da 1, quattro processi nello stesso istante, pezzi dello stesso registro scritti da due processi, lettura al fronte, scrittura subito dopo l'aggiornamento, clocking block. Uguali, tranne il rilievo 2 e il limite già scritto nel piano (uscita nuova subito sul guscio, all'evento dopo sul chip).
- **Asserzioni** (`tb_sva.sv`, 3.000 cicli con scritture a caso): `|->`, `|=>`, `[*N]`, `$rose`, `$fell`, `$past`, `$stable`, `$changed`, `disable iff`, fronte in discesa, `cover`, immediate, `#0`, `final`. Con un'unità di tempo dopo ogni scrittura le asserzioni concorrenti e le immediate al fronte danno le stesse righe. Cambia solo **quante volte** Verilator ripete il messaggio di una `assert final` dentro `always_comb` (gli istanti in cui esce sono gli stessi, 71 righe diverse su 71) e l'ordine di righe nello stesso istante: non lo conto come rilievo. Una stampa nello stesso istante di una scrittura mostra `z` nuovo sul guscio e vecchio sul chip: è il limite già scritto nel piano.

**NON verificato:** PicoRV32 e Rocket piccolo; la classe UVM intera e il modello dei registri (ho usato `mini_uvm.sv`); 2 FPGA; `--senza`; `--fnx`; UVM 2017. Non ho rifatto le prove del repository. Sei forme dei miei primi chip sono state rifiutate da `genera.py` con un messaggio (per esempio struct e bit dello stesso registro scritti in blocchi diversi): sono limiti del convertitore, non un valore sbagliato.

## Rilievi

### 1. MEDIO — `list_binds.py` toglie un `bind` giusto se il modulo legato ha un parametro e si usa `.*`
**Dove:** `lab/rtl-fpga/g1-g2/list_binds.py`, `constants_read`: con `.*` aggiunge ai nomi da controllare anche i parametri (`GPARAM`) del modulo legato. In SystemVerilog `.*` collega solo le porte, non i parametri. Il parametro non è una porta del chip, quindi il `bind` va via.

**Prova** (`bs1.sv` ... `bs4.sv`; `chk` ha solo le porte `clk` e `cnt`, tutte e due porte del chip):

| `bind` | Parametro in `chk` | Esito |
| --- | --- | --- |
| `bind c2 chk k(.*)` | `MAX = 200` | **REMOVED**: `it names MAX, which is not a port of c2` |
| `bind c2 chk k(.*)` | nessuno | KEPT |
| `bind c2 chk #(.MAX(100)) k(.clk(clk), .cnt(cnt))` | `MAX = 200` | KEPT |
| `bind c2 chk #(.MAX(100)) k(.*)` | `MAX = 200` | **REMOVED**, stesso motivo |

Comando: `list_binds.py --top c2 --chip chips/c2.sv --bench bs4.sv --wrapper guscio_c2.sv -o ...`, uscita 0. Senza toglierlo, il banco `bs4.sv` si costruisce e gira anche sul guscio. L'asserzione, che fallisce quando `cnt` arriva a 100, dà le stesse 4 righe su chip e guscio (`work/bs4/c.txt`, `w.txt`).

**Effetto:** è una forma comune. L'asserzione sulle porte sparisce dalla copia del banco: un errore che il chip mostra, con la copia non si vede più. È nell'elenco, ma con un motivo falso e uscita 0; per questo MEDIO e non ALTO. L'incarico (prova 4) chiede che le asserzioni sulle porte restino.

**Correzione:** con `.*` aggiungere solo le porte (`PORT`). Prova da aggiungere: le quattro righe della tabella.

### 2. BASSO — in un blocco `final` la lettura può fallire con un motivo sbagliato
**Dove:** `genera.py`, riga `final fnxg_TOP_chiudi(fnx_g);`, e `guscio_comune.cpp`, distruttore di `Guscio`: il guscio si toglie dall'elenco. Un `final` del banco che gira dopo non lo trova più.

**Prova** (`tb_time.sv`, modulo `scb`):
- chip: `final scb ret 1 26`
- guscio: `REPORT 2 FNX/HDL uvm_hdl_read: tb.g[1].dut.r: not inside a chip that the engine runs (made with genera.py --backdoor)`, poi `final scb ret 0 94`

Nello stesso banco il `final` di `tb` gira prima e funziona: dipende dall'ordine. C'è un messaggio e il ritorno è 0, quindi non è un valore sbagliato in silenzio. Il messaggio però dice una cosa falsa, e nel piano questo caso non c'è. Lo stesso messaggio esce per una lettura al tempo 0 in un `initial` che gira prima di quello del guscio (chip `t0 rd 0`, guscio `t0 rd -1`).

**Correzione:** chiudere il motore senza togliere i valori dell'ultimo stato, oppure un messaggio che dica «troppo presto» o «già chiuso», e una riga nei limiti.

## Conto
CRITICI 0, ALTI 0, MEDI 1, BASSI 1.

**PULITO** (0 critici e 0 alti).
