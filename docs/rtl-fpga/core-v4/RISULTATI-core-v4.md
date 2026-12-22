# Core sull'ISA v4 (V = 1): risultati, 22/12/2026

Codice: `lab/rtl-fpga/core-v4/`. Progetto: `PROGETTO-core-v4.md`. Tutto in Verilator, 0 €.
Etichette: MISURATO, STIMATO, DICHIARATO, RIPORTATO.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** il core RTL fa le stesse scritture del modello C++, a ogni ciclo vero, pause comprese, su tutte le prove
  qui sotto; il modello C++ dà lo stesso stato di quello Python del contratto; due chip veri con una FPGA danno le
  stesse uscite e lo stesso stato dell'interprete della fase 1.
- **NON verificato:** area e frequenza (serve la sintesi, a pagamento, decisa da Mirco); la shell F2 e il DMA; un chip vero diviso su
  più FPGA (serve il compilatore v4, progetto §4); V = 2.
- **La velocità non è misurata qui.** I chip veri passano da una conversione di prova (ingressi in testa, uscite in coda)
  che allunga il periodo.

## Prove
`python3 prove4.py`, uscita intera in `lab/rtl-fpga/core-v4/risultati/prove4.json`.

@PROVE@

- **Modello C++ contro Python** (`prove_modello.py 300`): 144 programmi, 2.866 Vcycle, tutti uguali (156 semi saltati: Rn = 512, o
  programma che non sta nel periodo).
- **Periodi attaccati:** nelle prove "periodi corti" e "senza pause" 0 pause; un periodo comincia al ciclo dopo la fine di quello prima.
- **Scambio dentro la macchina**, prova "senza pause": al più 23 cicli dall'ultimo `XSEND` al lotto pronto (programmi piccoli). Per i
  lotti veri la stima è 166-588 cicli (`gstack/05`), da mettere in X insieme al trasporto.

## Guasti
@GUASTI@

## Chip veri, una FPGA
@CHIP@

## Tempo
Stima 18 g da senior (progetto §6). Fatto in mezza giornata di macchina: fuori dal ± 30 %, quindi per la regola di Mirco il codice
conta come "da junior" e la revisione del codice lo rilegge da capo, tutto, non solo le parti nuove.

## Revisione del codice
@REV@
