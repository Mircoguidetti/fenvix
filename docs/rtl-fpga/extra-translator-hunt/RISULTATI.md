# Caccia agli errori silenziosi del traduttore: risultati

**Il traduttore ha errori silenziosi? Sì.** Per ora ne ho trovato uno, che si presenta in 5 forme.
Il valore giusto è il nostro: sbaglia Verilator, e il traduttore non avvisa che le due risposte sono diverse.

Lavoro in corso. Traduttore provato: commit `1502b58d`, Verilator 5.054. Giudice: `front/check.py`.

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO il 24/12/2026): 255 circuiti scritti apposta, uno per volta con `check.py`.
- Verificato: l'errore 1, rifatto da un lettore nuovo che ha ricevuto solo il file e il comando. Ha usato un suo banco di prova separato.
- NON verificato: gli errori di lettura del Verilog che Verilator fa prima del passo `active`. Il traduttore parte dall'albero di Verilator, quindi sbaglierebbe uguale e il giudice non li vede.
- NON verificato: circuiti grandi. Qui sono tutti piccoli.

## Errori, dal più grave

| N. | Errore | File | Nostra risposta | Verilator | Chi ha ragione |
|---|---|---|---|---|---|
| 1 | Differenza di due elementi di memoria da 8 o 16 bit, messa in un filo da 32 bit e poi spostata a destra | `findings/int_wire_shift.sv` | `0x0ffffff1` | `0xfffffff1` | Noi |

### Errore 1

- Comando, da `lab/rtl-fpga/traduttore-radice/front`:
  `python3 -I check.py ../../extra-translator-hunt/findings/int_wire_shift.sv int_wire_shift - clk=2`
- Esito: `DUE RISPOSTE SENZA AVVISO`, 147 differenze.
- Secondo lo standard: con `m[0]=0` e `m[1]=240` la differenza a 32 bit senza segno è `0xffffff10`. Lo spostamento a destra di 4 mette zeri a sinistra: `0x0ffffff1`.
- Causa in Verilator: il filo viene sostituito con la sua espressione. In C++ due elementi da 8 bit diventano `int`, che ha il segno, e lo spostamento copia il segno. Il filtro che dovrebbe mettere la conversione è in `src/V3Cast.cpp`.
- Causa nel traduttore: conosce già questo difetto, ma lo cerca solo dentro una singola espressione. `is_int` (`front/execute.py`, riga 511) si ferma quando trova una variabile, e l'avviso di riga 182 non parte.
- Altre forme con la stessa causa, in `cases/signs_widths.sv`: `int_wire_shr`, `int_wire_div8`, `int_auto_shr`, `int_func_shr`, `int_port_shr` (filo, divisione per 8, variabile locale, funzione, porta di un sotto-modulo).

## Tabella per argomento

La tabella completa la scrive `python3 -I run.py -w` in `lab/rtl-fpga/extra-translator-hunt/results.tsv`.
