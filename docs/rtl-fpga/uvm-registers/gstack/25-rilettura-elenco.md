# Rilettura esterna di `list_binds.py` (commit `a307c26a`)

## Cosa ha verificato / cosa NON ha verificato

**Verificato**, leggendo tutto il programma e il cambiamento, e con 32 banchi scritti apposta (in `/tmp/rev-ext-c10`, Verilator 5.054):
- UVM 2020.3.2 vero, senza DPI: 10 banchi piccoli, con i `bind` nel file del test o in un file loro, con `uvm_info`, `uvm_error`, `uvm_config_db`. Una prova anche con UVM 2017-1.0;
- forme di `bind`: tabulazioni, file con a capo di Windows, lettere accentate in un commento prima, `checker`, file preso con `include`, macro negli argomenti, `.*` con una porta cambiata, `bind` in un modulo che nessuno usa, lista di istanze (`bind chip : dut`, che Verilator non legge: messaggio);
- asserzioni in classi, `generate`, `property` con nome, `assume`, `cover`: tutte nell'elenco;
- costanti e tipi del chip letti dal modulo legato (`chip.TOP`, `$bits(chip.a)`): messaggio con `--wrapper`;
- misure diverse dello stesso modulo, tolte e lasciate nel banco: elenco e copia giusti.

**NON verificato:**
- la serie completa `prova_binds.py` e le altre prove: non rifatte, ne stava girando una;
- banchi UVM grandi e la simulazione di un banco UVM con la copia (solo la lettura);
- altri simulatori;
- il confronto fra banco e copia non guarda le larghezze e i tipi (si vede dal codice di `own`), ma non ho trovato un banco in cui conti: non è un rilievo.

## Rilievi

### 1. MEDIO: molti banchi UVM normali si fermano, anche se la copia è giusta
`list_binds.py`, `own()` (righe 212-243) e il confronto alla riga 388.

Il confronto usa nomi che cambiano anche quando il banco è lo stesso:
- **il nome del file.** `uvm_info`, `uvm_error` e `__FILE__` mettono nel testo il nome del file. La copia sta in un'altra cartella, quindi il testo è diverso;
- **i nomi `__VCase_h…` che Verilator inventa** per i `case`. In `y2` cambiano dentro le classi di UVM quando il `bind` tolto usava un `uvm_config_db#(tipo)` suo.

Tutti questi finiscono con `the copy of the bench is not the same bench without those binds: take them away by hand`, uscita 1, senza `binds.txt`:

| Banco | Forma |
|---|---|
| `x2.sv` | test UVM con un `uvm_info` nello stesso file del `bind` |
| `x_binds.sv` + `x_tb.sv` | `bind` in un file suo, ma file dati con il percorso relativo: basta l'opzione `-I` aggiunta dal programma per cambiare `x_tb.sv` in `/tmp/…/x_tb.sv` |
| `y2_b.sv` + `x_tb.sv` | modulo legato con `uvm_config_db#(shortint)::set(...)`, percorsi assoluti |
| `x4.sv` | senza UVM: un `$display` con `__FILE__` |

Prova che la copia è giusta: `diff` fra banco e copia mostra solo il `bind` tolto. Mettendo da parte i due tipi di nome (`same.py`):
```
y2 instances the same: True | only in the copy: 2
x2 instances the same: True | only in the copy: 0
x4 instances the same: True | only in the copy: 0
```
Per `x2` e `x4` non resta nessuna differenza. Per `y2` ne restano 2; una è in `uvm_void.new`, che nella copia ha un'istruzione in meno. Non ho cercato da dove viene.

Funziona invece (`x1d`, `y1`, `y3`): `bind` in un file suo, percorsi assoluti, nessun `uvm_config_db` di un tipo nuovo nel modulo tolto.

Il voto è MEDIO perché si ferma con un messaggio e non perde niente in silenzio. È però il rilievo più importante: il programma serve per banchi UVM, e le prove in `binds/` non ne hanno nessuno. Il messaggio non dice la causa.

### 2. MEDIO: un `bind` lasciato può cambiare comportamento senza messaggio, se legge un parametro di un `bind` tolto
`list_binds.py`, `reads_added` (righe 137-147): guarda solo `VARXREF`, `FUNCREF`, `TASKREF`. Un parametro letto con il nome (`k.LIMIT`) nell'albero è già un numero, quindi non si vede. È lo stesso caso di `watch reads k.n`, corretto prima per le variabili.

Controesempio `/tmp/rev-ext-c10/k1.sv`: il `bind` `k` (`LIMIT` 200) va via; il `bind` `w`, che ha l'asserzione `x < k.LIMIT`, resta. Nella copia `k.LIMIT` arriva a un altro `k`, quello di `tb` (`LIMIT` 20).
```
REMOVED k1.sv:3 bind chip mirror k: it is connected to chip.a, inside the chip
KEPT k1.sv:4 bind chip uses w
exit 0
```
Le due simulazioni, tutte e due con il chip:
```
k1.sv:         end 33
out_k1/k1.sv:  35 pp fails, limit 20
               45 pp fails, limit 20
               end 33
```
È raro: serve un'altra istanza con lo stesso nome più in alto.

### 3. BASSO: se il banco usa l'interfaccia di un `bind` tolto, si ferma senza dare l'elenco
`list_binds.py`, righe 381 e 402. Controesempio `/tmp/rev-ext-c10/t6.sv`: `bind chip inner_if j(.clk(clk), .x(a));` e nel banco `g.v = dut.j;` (in UVM è il solito `uvm_config_db#(virtual inner_if)::set(..., dut.j)`).
```
list_binds.py: Verilator does not read the chip with its bench: %Error: .../out_t6/t6.sv:4:176: Can't find definition of 'j' in dotted variable/method: 'dut.j'
```
Fermarsi è giusto, perché quel banco va cambiato a mano. Ma il messaggio parla del banco e non della copia, e `binds.txt` non viene scritto: nella cartella resta solo `t6.sv`.

### 4. BASSO: `.*` con una porta cambiata toglie un `bind` buono, con il motivo sbagliato
`list_binds.py`, `constants_read` (righe 192-201, il caso `.*` alla 192). Controesempio `/tmp/rev-ext-c10/w4.sv`: `bind chip looks c(.*, .x(q));` usa solo le porte `clk` e `q`.
```
REMOVED w4.sv:2 bind chip looks c: it names x, which is not a port of chip
```
`x` è la porta del modulo legato, già collegata a `q`. È una forma comune e non è fra quelle scritte in `PIANO.md`. Si vede nell'elenco, quindi non è in silenzio.

## Il cambiamento
Le correzioni dell'ultimo commit che ho provato fanno quello che dicono: il nome del modulo senza la misura (`h`, non `h__W8`) e le lettere accentate. Il chip con più misure non l'ho riprovato: lo copre `tb_added.sv`, letto ma non rifatto. Il rilievo 1 non è nato con questo commit: con la versione precedente (`HEAD~1`) `x4.sv` si ferma allo stesso modo.

## Conto
0 CRITICI, 0 ALTI, 2 MEDI, 2 BASSI.

**PULITO**
