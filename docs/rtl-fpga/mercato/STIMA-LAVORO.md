# Stima del lavoro "mercato di Fenvix" (scritta prima di partire, 18/12/2026 16:10 UTC)

Richiesta di Mirco (18/12, 15:51 UTC, sì alle 15:52). Regola del progetto: stima da senior, lavoro per lavoro, con il
motivo; se una fase finisce molto prima o molto dopo, si rivede da capo.

| # | Lavoro | Ore (STIMATO) | Motivo |
|---|---|---|---|
| 0 | Lettura di quello che esiste (HANDOFF, PIANO-v4, censimento 169, REVISIONE, ANALISI, STIMA, PREZZI) | 0,5 | fatto prima di scrivere questa stima |
| 1 | Censimento allargato: chip non IA (RISC-V, rete, auto, IoT, sicurezza, chiplet, FPGA, memoria/storage) e chip IA mancanti; colonna Cina | 3-4 | 150-250 righe nuove da liste pubbliche (liste fabless, membri RISC-V, mappe di startup), ognuna con una fonte |
| 2 | Strumenti per azienda (Verilator, cocotb, UVM con VCS/Xcelium/Questa, emulatore o FPGA), sì/no con fonte e data | 6-9 | prima le fonti che coprono molte aziende in un colpo (utenti dichiarati di cocotb e Verilator, storie dei venditori di emulatori, GitHub), poi una ricerca di annunci per azienda; limite: circa 200 ricerche web per turno, quindi non tutte le aziende avranno un annuncio letto (vanno in D, detto) |
| 3 | Gruppi A-D: programma Python + secondo modo in awk, dentro e fuori la Cina | 1 | come i conteggi già fatti in `aziende-ai-revisione/calcoli/` |
| 4 | Confronti pubblicati simulatore commerciale contro Verilator, stessi chip | 2 | articoli di simulazione RTL (ESSENT, RepCut, Khronos, GEM, Cuttlesim, ecc.) e presentazioni di Verilator |
| 5 | Prova a 0 €: un banco UVM pubblico (OpenTitan o CORE-V-VERIF) con Verilator così com'è | 4-6 | installazione Verilator 5.054 con `installa.sh` (circa 30 min di macchina), scarico parziale di OpenTitan, UVM 1.2 pubblico, prova di un blocco piccolo (UART o simile), poi registro degli errori |
| 6 | Conto costo all'ora per gruppo (cliente oggi contro noi), programma + secondo modo | 2 | riusa il modello di `studi/prezzi/PREZZI.md` (stessi ingressi) e aggiunge licenza e velocità del simulatore commerciale |
| 7 | Giudizio da CEO e documento finale | 1,5 | |
| 8 | gstack (`plan-ceo-review` sul documento, `review` completa sui programmi) e revisore esterno, 3-5 giri | 3-5 | 30-60 min a giro, come i lavori simili del repo (5 giri per la revisione delle aziende) |
| | **Totale** | **23-31 h** | |

Piano B se il punto 5 non compila nessun banco UVM: registrare il primo errore per ogni passo (lettura, elaborazione,
compilazione C++, corsa), provare il secondo banco (CORE-V-VERIF), e riportare le fonti pubbliche su UVM in Verilator
(Antmicro, CHIPS Alliance) come RIPORTATO.
Piano B se le ricerche web finiscono: tenere le aziende senza dato nel gruppo D e dirne il peso; completare nel giro
successivo.

## Tempo reale (aggiunto alla fine, 18/12/2026)

Dal sì di Mirco (15:52 UTC; le prime fonti sono salvate alle 15:57, questa stima alle 16:10) alla fine dei 5 giri di
revisione e della rilettura delle ultime correzioni, alle 18:19 UTC (MISURATO con `date -u` prima del commit): circa
147 minuti di orologio, contro 23-31 ore stimate. Le ricerche e le revisioni sono girate in parallelo, e il punto 2 si è
fermato a 56 annunci e 594 ricerche su GitHub (le aziende senza fonte restano nel gruppo D). Per la regola del
progetto la stima è trattata come da junior e il lavoro è stato rivisto da capo con 5 giri di gstack e revisore
esterno (`MERCATO.md` §10-§11).
