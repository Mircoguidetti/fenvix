# gstack plan-eng-review: valori X e confronto (decisione P1)

- Skill: gstack `plan-eng-review`, bersaglio: S6 (confronto) dopo il primo confronto su PicoRV32. Decisione "deciso da
  Claude, da rivedere".

## Fatto misurato

PicoRV32 con il firmware di prova: stato e uscite uguali per 14 cicli, poi `alu_out_0_q` diverso (interprete 1,
Verilator 0). Causa (letta nell'IR, `circt-verilog --ir-llhd`): in `picorv32.v` righe 1249-1265 il `case` ha
`(* parallel_case, full_case *)` e il valore di partenza `alu_out_0 = 'bx`. CIRCT (slang) rispetta `full_case`: l'ultimo
ramo diventa il ramo di default, senza controllare la sua condizione (blocco `^bb11` dell'IR). Verilator ignora
l'attributo e con `--x-assign 0` mette 0. Il valore differisce solo quando nessun ramo è vero, cioè quando nel Verilog
il valore è X ("non importa"). Tutte e due le scelte sono permesse dal linguaggio; nessuno strumento sbaglia.

## Premessa da correggere

S6 chiedeva "stessi valori su tutti i bit a ogni ciclo". Con valori X nel design non è un requisito giusto: due
simulatori corretti possono scegliere valori diversi per X. Il requisito giusto è: uguali su tutti i bit che in
Verilator **non dipendono da X**.

## Forme considerate

- A: confrontare Verilator con il Verilog riscritto da CIRCT (stesse scelte su X). Scartata: non controllerebbe più
  la lettura di circt-verilog, che è una parte del rischio.
- B: togliere i confronti sui registri "sospetti" scelti a mano. Scartata: lista scritta a mano, fragile.
- C (scelta): due modelli Verilator dello stesso Verilog, uno con `--x-assign 0` e uno con `--x-assign 1` (stesso
  `--x-initial 0`), guidati dallo stesso banco insieme all'interprete. A ogni ciclo, per ogni bit di stato e di uscita:
  se i due Verilator sono uguali, l'interprete deve essere uguale (confronto stretto); se sono diversi, il bit dipende
  da X e l'interprete è libero. Il rapporto conta i bit-ciclo dipendenti da X. Il banco legge le uscite dal Verilator
  con `--x-assign 0`; se le uscite usate dal banco dipendono da X, la prova si ferma con errore (il banco non può
  scegliere).
- Limite dichiarato di C: un bit che dipende da X solo con valori diversi da tutti-0 e tutti-1 sfuggirebbe; per i
  rami di `case` con default X (il caso visto) 0 e 1 bastano. L'hash dello stato si calcola sui soli bit stretti.

## Sezioni 1-4

- Architettura: la libreria `vlib.cpp` usa variabili globali: i due modelli stanno in due librerie `.so` separate
  (compilate in due cartelle), caricate insieme con `RTLD_LOCAL`.
- Qualità: la regola dei bit sta in un solo posto (`confronto.py`).
- Test: contatore minimo con un `case` `full_case` e default X: i due Verilator differiscono, l'interprete passa; un
  errore vero messo apposta (bit cambiato nell'FNX-IR) deve essere trovato.
- Prestazioni: un modello Verilator in più per ciclo; il costo resta dominato dall'interprete Python.

## Completion summary

1 decisione (P1, forma C). Unresolved: 0. Il revisore esterno la controlla con la revisione del codice del banco.
