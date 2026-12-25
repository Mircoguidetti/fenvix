# Revisore esterno, G3 giro 2: NON PULITO
0 CRITICO, 1 ALTO, 2 MEDIO, 1 BASSO. Casi e registri in `/tmp/rev49/ext`.
Preparazione per tutti i comandi: `. /tmp/rev49/ext/env.sh` (mette `$C` = `run_case.sh` di rev49 e `$R`).

## Cosa ha verificato / cosa NON ha verificato
**Verificato (eseguito, chip e guscio con lo stesso banco): stdout uguale**
- 11 chip comuni, banco a caso di 601 righe (ingressi con `<=` al fronte, a metà ciclo e al fronte di discesa; valori e numero di cambi di ogni uscita): `c1` UART, `c2` FIFO, `c3` arbitro, `c4` registri con primi valori misti (dichiarazione e `initial`), `c5` sottomoduli e uscita signed, `c6` uscite enum, `c8` contatori, `n1` due skid buffer in fila, `n2` banco di registri con bypass e ALU, `n5` APB/GPIO, `n6` riduzioni (una uscita tenuta come filo).
- `c2` e `c4` con il primo fronte al tempo 0 (`initial begin clk=1; ...`), anche con `--public-flat-rw`.
- `n4` (128 bit): stessi valori, cambia di 1 il conto dei cambi di `st` al tempo 0. Il chip da solo con `-fno-gate` dà le righe esatte del guscio: è il limite 3, non un rilievo.
- `genera.py` fa il guscio anche per `n3` (VGA). Nessuna fermata "form not proven" su questi chip (`genera.py` lanciato con `--senza-confronto`).
- `force` su un'uscita a registro dietro un `assign`: il controllo nuovo ferma subito il guscio (`k3`).
- `_released` su circa 40 forme piccole: si ferma bene su localparam, parametro, struct, funzione, `case`, array, `nmos`; lascia passare bene casez, `==?`, `inside`, z su un ingresso di un sottomodulo.
- `rifai_g12.sh` letto: i passi sono 14, come `N`.

**NON verificato:** `fuzz_comb.py`, `prova_cone.py`, `prova_comb_rotto.sh`, `prova_casi.sh`, PicoRV32 (non lanciati); 2 FPGA; cocotb, UVM; altri simulatori; `github/run.sh` solo letto. I banchi degli 11 chip sono uno solo per chip. Le correzioni dei rilievi 2, 3 e 4 non le ho provate.

## 1. ALTO: un'uscita a tre stati passa ancora, senza messaggio, se un ramo prima della z è una costante a 1 bit
Forma comune: MISO con reset o "busy" (`if (rst) miso <= 0; else if (cs) miso <= bit; else miso <= 1'bz;`), sia combinatoria sia con il clock. È lo stesso difetto dell'ALTO del giro 1: `_released` ne copre solo una parte.

**a) Combinatoria.** `z2/spi.v`: `if (busy) miso = 1'b0; else if (!cs_n) miso = sh[7]; else miso = 1'bz;`, banco con `pullup(miso)`.
Comando: `bash $C spi spi z2/spi.v z2/tb_spi.sv` (genera: exit 0, guscio: exit 0)
```
chip:    10 idle miso 1  ...  53 idle miso 1
guscio:  10 idle miso 0  ...  53 idle miso 0
```
Il chip dà le stesse righe con `-fno-dfg`, `--public-flat-rw` e `-fno-gate`.

**b) Con il clock.** `z2/e3.sv`: `if (sel) y<=1'b0; else if (oe) y<=q; else y<=1'bz;`, `output reg y`.
Comando: `bash $C e3 a z2/e3.sv z2/tb_a.sv` (genera: exit 0, guscio: exit 0)
```
chip:    11 sel0 oe1 d0 y 1     81 sel0 oe0 d1 y 1
guscio:  11 sel0 oe1 d0 y 0     81 sel0 oe0 d1 y 0
```
**c) Con un `assign`.** `assign y = sel ? 1'b0 : (oe ? q : 1'bz);` (`z2/a1.sv`) e `sel ? 1'b0 : oe ? 1'b1 : 1'bz` (`z2/a3.sv`), stesso banco: chip `71 ... y 1`, `81 ... y 1`; guscio `y 0`, `y 0`.
Per b) e c) non ho rifatto il chip con le altre opzioni.

**Causa:** `genera.py` 258-261 (`_released`, `parts`). Verilator riscrive `sel ? 1'b0 : X` come `~sel & X` (albero di `z2/d2.sv`: `AND(NOT sel, COND(oe, q, CONST 1'bz))`). Per un `AND`/`OR` il codice guarda solo i figli che sono direttamente una `CONST`, quindi non entra nel `COND`. Con 8 bit (`rst ? 8'h00 : ...`) l'albero tiene il `COND` e la fermata c'è.

**Correzione più piccola** (`fix.patch`, provata su una copia), riga 261:
```python
and (v[0].get('type') == 'CONST' or t in ('AND', 'OR') and v[0].get('type') in ('COND', 'AND', 'OR')) and Z in parts(v)]
```
Con questa si fermano `spi`, `e3`, `a1`-`a5`; passano ancora casez, `==?`, `inside`, `inside.v` dei casi e i 13 chip normali (provato solo `porte_da_verilog`, non i gusci). Si ferma anche `a9` (la stessa forma attraverso un `reg r` e `assign y = r`), dove chip e guscio oggi danno righe uguali: una fermata in più, su un'uscita che nel sorgente è a tre stati. Servono casi fissi per a), b) e c). Visto che è il secondo giro sullo stesso punto, conviene una prova automatica che combini `?:`, `if`, costanti 0/1 e z con un `pullup` nel banco.

## 2. MEDIO: `pullup` dentro il chip su un'uscita: il guscio la pilota forte a 1
Chip `z/h_pullup.v`: `output y; pullup(y);`. Il banco tira giù il filo: `assign y = low ? 1'b0 : 1'bz;`.
Comando: `bash $C h a z/h_pullup.v tb_h.sv` (genera: exit 0, guscio: exit 0)
```
chip:    11 y0     20 d1 low1 y0 r1     31 y0
guscio:  11 y1     20 d1 low1 y1 r1     31 y1
```
Il chip dà le stesse righe con `-fno-dfg`, `--public-flat-rw` e `-fno-gate`. Forma rara (di solito quel filo è un `inout`, che si ferma). L'uscita è una costante, quindi non passa dalla logica nuova di G3.
**Causa:** `_released` cerca solo z e bufif; il nodo `PULL` dell'albero non è guardato. **Correzione più piccola:** trattare come `Z` l'uscita di un nodo `PULL`.

## 3. MEDIO: `force` e `release` nello stesso ciclo su un'uscita costante che la logica legge: valore sbagliato in silenzio
Chip `m/k.v`: `assign one = 1'b1; assign z = one & in[0];`. Il banco fa `force dut.one=0` fra due fronti e `release` 1 unità dopo.
Comando: `bash $C k k m/k.v m/tk1.sv; cp -r r/gen-k r/gen-k2; NOGEN=1 bash $C k2 k m/k.v m/tk2.sv` (guscio di k2: exit 0)
```
chip:    23 q7 q27 y4 z0 one0
guscio:  23 q7 q27 y4 z1 one0
```
Il chip dà le stesse righe con `-fno-dfg`, `--public-flat-rw` e `-fno-gate`. È la stessa forma rara del MEDIO 3 del giro 1, rimasta aperta per le costanti; il limite 4 di `RISULTATI-g3.md` nomina solo le uscite calcolate e quelle a registro.
**Causa:** `genera.py` 1976-1982: il controllo a ogni cambio c'è per le uscite `comb` e per i registri della logica, non per le `const`, controllate solo al fronte (2021). **Correzione più piccola:** lo stesso `always` per le uscite `const` quando ci sono uscite calcolate, da riprovare al tempo 0; oppure scriverlo nel limite 4.

## 4. BASSO: `github/jobs.txt` non lancia più `nomi-rotto`
In `d95fc144` c'era la riga `suite nomi-rotto`; nella lista nuova non c'è in nessuna riga (`grep -rn nomi-rotto lab/rtl-fpga/g1-g2/github` non trova niente). La versione rotta di `prova_nomi.py` resta fuori dalla corsa su GitHub, anche se è uno dei 14 passi di `rifai_g12.sh`. **Correzione:** `suite nomi nomi-rotto`.
