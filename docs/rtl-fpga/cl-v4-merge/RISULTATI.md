# Riporto di E2 nel circuito vero, e K1: risultati (24/12/2026)

**Riporto: IN CORSO. K1: NON INIZIATO.** Il lavoro sull'orologio (E3) aspetta che qui ci sia scritto "chiusi" per tutti e due.

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-e2.md`, testo 1. Piano: `PIANO.md`. Costo: 0 €. Nessuna macchina accesa, nessuna sintesi lanciata.
Le scelte sono "decise da Claude, da rivedere".

Parole: **CL** è la parte nostra dentro la FPGA di AWS; **top** il file più esterno; **riporto** è mettere nei file veri le modifiche provate da E2 in una cartella a parte; **URAM** e **Block RAM** sono le memorie della FPGA, grandi e piccole; **guasto** è un errore messo apposta per vedere se le prove lo trovano.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione (Verilator 5.054) e con Yosys 0.72:** le prove della tabella qui sotto. Ogni prova ha anche un errore messo apposta, che deve vedere.
- **MISURATO con programmi finti:** i comandi AWS. `aws` e Vivado sono finti, il kit di AWS e il Tcl sono veri, i nomi dei registri vengono dal circuito vero letto da Yosys.
- **NON verificabile gratis:** il clock vero con le URAM, che cosa fa Vivado con queste memorie, e se i nomi delle celle nella rete finale sono quelli attesi. Se un nome nostro non si riconosce, il rapporto lo stampa e lo conta contro la v4, quindi non passa in silenzio.

## 1. Il riporto
