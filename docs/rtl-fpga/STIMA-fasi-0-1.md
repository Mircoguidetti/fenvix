# Stima lavoro per lavoro delle fasi 0 e 1 (15/12/2026)

Cosa ha verificato / cosa NON ha verificato:
- **Verificato oggi (MISURATO):** questa macchina ha 4 core e 15 GB di RAM; Java c'è, Verilator, sbt, CIRCT,
  KaHyPar non ci sono; i binari precompilati di CIRCT `firtool-1.165.0` si scaricano gratis da GitHub
  (`circt-full-shared-linux-x64.tar.gz`, 145 MB); l'ultimo tag di Verilator 5.0 è `v5.054`; il pacchetto CIRCT contiene `bin/circt-verilog`.
- **NON verificato:** le durate (sono STIMATE); quanto tempo
  chiede l'installazione di Chipyard su questa macchina.

Base delle stime: le durate del piano v3 (`PIANO-v3.md`), in giorni di calendario con il fine settimana, e il ritmo
di Claude nel repo (1-13 ore per esperimento completo, RIPORTATO dal piano). Ogni riga dice perché.

## Fase 0. Crediti gratuiti e quota F2: 1 giorno (piano: 1 giorno)

| Lavoro | Stima | Motivo |
| --- | --- | --- |
| Requisiti di AWS Activate e altri crediti AWS | 3 h | solo pagine ufficiali da leggere e salvare come fonti |
| Offerte gratuite di FPGA (programmi universitari, testbed) | 2 h | elenco breve, già una voce (Open Cloud Testbed) nel piano |
| Testo della domanda di quota F2, non inviato | 1 h | modulo standard; l'invio chiede il sì di Mirco |
| gstack `plan-ceo-review` + revisore esterno (1-2 giri) | 2-3 h | un giro tipico nel repo; un secondo se c'è un rilievo alto |
| **Totale** | **8-9 h, 1 giorno** (STIMATO) | |

## Fase 1. Banco di prova: 12 giorni (piano: 10 giorni)

| Lavoro | Stima | Piano | Motivo |
| --- | --- | --- | --- |
| Strumenti a versione fissa | 1 g | 1 g | CIRCT e catena RISC-V già compilati; Verilator (e flex, che manca) da sorgente, circa 30 min su 4 core (STIMATO); KaHyPar/METIS come pacchetti Python già compilati; la lettura sulla licenza Vivado è già fatta in fase 0, il giorno resta per gli imprevisti di compilazione |
| PicoRV32 di riferimento con Verilator e hash dello stato a ogni ciclo | 1 g | 1 g | banco di prova nostro che legge tutti i registri a ogni ciclo senza modificare Verilator, più un firmware di prova |
| Convertitore CIRCT → FNX-IR | 2 g | 1 g | **non sono d'accordo con il piano:** oltre alle operazioni semplici ci sono memorie, registri con reset e larghezze diverse, che sono le parti che si rompono più spesso |
| Interprete di FNX-IR (nuovo, non nel piano) | 1 g | - | **manca nel piano:** senza un programma che esegue il nostro formato non si può confrontare con Verilator ciclo per ciclo; la fase 2 lo riusa come base del modello C++ |
| Divisore v0 (grafo → KaHyPar → pezzi) e prova che il chip diviso dà lo stesso risultato | 1 g | 1 g | formato file standard di KaHyPar; il lavoro è nel ricomporre i pezzi |
| Chipyard per generare Rocket | 2 g | 2 g | Scala/sbt e installazione lenta; se non va, rocket-chip da solo |
| Rocket piccolo diviso | 1 g | 1 g | stessa catena di PicoRV32, design più grande |
| Rocket grande in 15 GB e numeri per la fase 2 | 1 g | 1 g | limite di memoria da misurare; se manca memoria scatta la voce E (con il sì di Mirko) |
| gstack e revisore esterno su ogni passo | 2 g | 2 g | 6-7 passi da 2-4 h di revisione ciascuno |
| **Totale** | **12 g** (STIMATO) | **10 g** | +2 g: convertitore più realistico e interprete mancante |

**Calendario (STIMATO):** fase 0 fino al 16/12, fase 1 dal 16/12 a circa il 28/12.
Regola: se una fase finisce molto prima o molto dopo questa stima, il lavoro si rivede da capo.
