# Stima del lavoro "Piano B UVM nel piano" (scritta prima di partire, 19/12/2026 07:55 UTC)

Richiesta: domanda 2 del coordinatore (19/12, 07:47 UTC), "Si entrambi" di Mirco alle 07:49 UTC. Due passi:
(1) ricontrollo da capo dello studio di mercato (`docs/rtl-fpga/mercato/MERCATO.md`, finito in circa 2,5 h contro
23-31 h stimate); (2) aggiornamento di `PIANO-v4.md` (fase 5, Piano B, U5, calendario). Regola del progetto: stima da
senior, lavoro per lavoro, con il motivo. Tutte le ore sono STIMATE.

| # | Lavoro | Ore | Motivo |
|---|---|---|---|
| 0 | Lettura (HANDOFF, CLAUDE.md, PIANO-v4 fase 5 e §4, §11, MERCATO.md, revisioni del mercato) | 0,5 | fatta prima di questa stima |
| 1a | Rifare tutti i conti di MERCATO.md §9 e confrontarli con i file del repo | 0,3 | 11 comandi già scritti |
| 1b | Terzo modo, mio, per i gruppi: dai file grezzi delle fonti (annunci, GitHub, lavoro del 17/12, altre fonti) ai gruppi, senza usare `prove.py` né `gruppi.py` | 1,5-2 | il secondo modo esistente (awk) parte dallo stesso `prove.csv` di `prove.py`: un errore in `prove.py` passerebbe in tutti e due |
| 1c | Fonti a campione: tutte le prove "Verilator sì" dei gruppi A e B (19 aziende) e un campione casuale con seme fisso di C1 e delle prove "no" | 2-3 | la conclusione dipende dal numero di A+B (piccolo) e di C1 (grande): le prove che li fanno vanno lette |
| 1d | Il gruppo D: campione casuale di aziende D1 fuori dalla Cina cercate di nuovo (annunci, GitHub) per Verilator e UVM | 2-3 | il lavoro "veloce" ha saltato il punto 2 per 156 aziende; se in D1 ci sono molte aziende con Verilator, "mercato troppo piccolo" cambia |
| 1e | Prova UVM rifatta da zero (Verilator 5.054 da `installa.sh`, `uvm/prepara.sh`, `uvm/esegui.sh`) | 1,5-2,5 | è la misura che giustifica il Piano B; la macchina compila Verilator in circa 30 min |
| 1f | Conto del costo (§6): formule rilette contro `PREZZI.md` e `testbench-clienti/STIMA.md`, 3-4 numeri chiave rifatti a mano in un terzo modo | 1-1,5 | |
| 1g | Rapporto del ricontrollo (`mercato/ricontrollo/RICONTROLLO.md`) | 1 | |
| 1h | gstack (`plan-ceo-review` sul rapporto, `review` sul programma nuovo) e revisore esterno nuovo a ogni giro, 2-4 giri | 2-4 | 30-60 min a giro, come i lavori simili |
| 2a | Lettura per il piano: `testbench-clienti/STIMA.md` (U8), `ordine-uvm/margine.py`, `piano-v4/` (calendario, lavori) | 0,5-1 | |
| 2b | Testo nuovo di PIANO-v4: fase 5 (Piano B anticipato, U5 con il collaudo OpenTitan UART, controllo slang del guscio), §4 calendario, §3, §9, §11 | 2-3 | |
| 2c | Ore e margine della fase 5 con le voci nuove: programma salvato e secondo modo (`lab/rtl-fpga/piano-b-uvm/`) | 1-1,5 | |
| 2d | gstack (`plan-eng-review`, `plan-ceo-review`) e revisore esterno nuovo a ogni giro, 2-4 giri | 2-4 | |
| 2e | Commit e push (dopo `git pull`) | 0,2 | |
| | **Totale** | **17,5-27,5 h** | lettura 0,5 h; passo 1: 11,3-17,3 h; passo 2: 5,7-9,7 h (revisione del giro 6: prima era scritto 16-27) |

Piano B se la prova UVM non si rifà (Verilator non compila o la rete blocca un sorgente): rileggere i log del repo
(`uvm/log/`) e dirlo nel rapporto come "non rifatto". Piano B se le ricerche web del punto 1d finiscono: campione più
piccolo, dichiarato, con l'intervallo di confidenza del campione.
Se il ricontrollo ribalta la conclusione che giustifica il Piano B (mercato con i soli test Verilator troppo piccolo;
banco UVM che non gira su Verilator), mi fermo prima del passo 2 e porto a Mirco i numeri.

## Tempo reale

- Passo 1 (ricontrollo, fino al giro 5 di revisione): dalle 07:49 alle 08:37 UTC del 19/12 (MISURATO con `date -u`),
  contro 11,3-17,3 h stimate. La stima contava il lavoro in fila; le ricerche e i revisori sono girati in parallelo
  (6-11 minuti per giro fra un commit e l'altro nei giri 1-5; 6-12 su tutti i 10). La regola "molto prima della stima" scatta: cosa si è fatto in
  `mercato/ricontrollo/RICONTROLLO.md` §8.
- Passo 1, giri 6-10 del ricontrollo: fino alle 09:26 UTC (commit `3667e6f`).
- Passo 2 (piano e script del collaudo): dalle 09:26 alle 12:49 UTC (commit `2dbad82` ... `e4016c2`; risposta a Mirco alle circa 12:55; MISURATO
  dagli orari dei commit in UTC), circa 3,5 h contro 5,7-9,7 h stimate. Giri: 7 sul piano e sugli script, poi 6
  riletture (8-13) solo sugli script `prepara.sh` ed `esegui.sh`, che a ogni giro hanno trovato casi limite sempre più
  stretti (un MEDIO vero al giro 8: l'esempio di Antmicro girava senza z3 e non confrontava nulla). La stima contava i
  giri a 30-60 min; sono stati 6-43 min l'uno (mediana 14), con i due revisori in parallelo. Parte per parte: `TEMPO.md`.
- Tutto il lavoro: 07:49-12:55 UTC, circa 5,1 h contro 17,5-27,5 h stimate (MISURATO). Stessa ragione: lavoro in
  parallelo e giri brevi; la stima da senior contava il lavoro in fila.
