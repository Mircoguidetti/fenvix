# Verilator con 2 e 4 thread sulle macchine GitHub: risultati (21/12/2026)

**Cosa vendiamo e a chi:** simulazione RTL più veloce di Verilator per startup di chip. Qui si misura il Verilator
che il cliente userebbe davvero sui chip grandi, con più thread. I nostri numeri restano gli STIMATI di
`docs/rtl-fpga/fase2/NUMERI.md` §2 (Rocket grande 171 kHz, Rocket a 64 core 73,0 kHz con t_x 2 µs, 46,1-85,4 con
10-0 µs). Piano e 3 giri di revisione del piano in `PIANO-MULTITHREAD.md`.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** Verilator 5.054 a 1, 2 e 4 thread, con il main così com'è e con i thread assegnati ai core
  ("fisso", `ctx->threads(N)`), run 50786558745. Macchina 1 **AMD EPYC 9V45**, macchina 2 **Intel Xeon 6973P-C**
  (tutte e due 4 vCPU). Righe in `risultati/mt-macchina-1.txt` e `-2.txt`, conti in `risultati/riassunto-mt.txt`
  (`riassunto_mt.py`, rifatto in `riassunto_mt.awk`: stesso migliore, stesso rapporto).
- **MISURATO, lavoro giusto:** su ogni modello multithread l'impronta (registri dei 64 core e MMIO) è uguale a quella
  a un thread in 3 corse su 3; tutti i controlli della misura a un thread passati su tutte e due le macchine.
- **Aperto:** la macchina 3 della stessa corsa non aveva ancora finito quando è stato scritto questo file; si aggiunge
  quando finisce. Verilator con più di 4 thread: NON misurato (la macchina gratis ha 4 vCPU).

## Numeri: Rocket a 64 core (il chip che conta)

| Macchina | 1 thread | 2 thread | 4 thread | 4 thread fisso | migliore / 1 thread | **noi / Verilator migliore** (t_x 2 µs; 10-0 µs) |
| --- | --- | --- | --- | --- | --- | --- |
| AMD EPYC 9V45 | 1.310 | 2.680 | 4.160 | **4.520** | 3,45 | **16,2** (10,2-18,9) |
| Intel Xeon 6973P-C | 879 | 1.490 | 2.180 | 2.190 | 2,49 | 33,3 (21,1-39,0) |

Cicli al secondo, mediana di 3 corse da 6.000 cicli (MISURATO). Il Rocket grande (1 core) quasi non guadagna: EPYC
1,35 volte con 4 thread, Xeon più lento con più thread (0,71-0,81); noi/Verilator migliore 0,45 e 0,68.

## Cosa vuol dire
- **Sì, contro Verilator con più thread il vantaggio scende, ma resta grande:** contro il Verilator più veloce misurato
  (EPYC, 4 thread fissati) siamo **16 volte** (10-19), non 56. Il 56 era contro un thread solo.
- **Il traguardo del piano era già scritto contro il Verilator multithread**, quindi non cambia: 27,8 kHz su lr10 =
  3 × 9,27 kHz, il miglior Verilator multithread su lr10 (`PIANO-v4.md` riga 41, RIPORTATO da Parendi tab. 3).
- **Con più di 4 thread Verilator va ancora più veloce.** Da 1 a 4 thread il 64 core scala 3,45 volte sull'EPYC
  (circa l'86% del massimo teorico di 4). Su una workstation da 16-32 core il rapporto scenderà ancora (STIMATO,
  non misurato): è proprio per questo che il traguardo si confronta con il numero di Parendi su una macchina grande e
  non con questi.

## Soluzione per l'aperto
Per misurare Verilator a 8-32 thread serve una macchina più grande. Gratis non c'è su GitHub (le macchine più grandi
sono a pagamento). Strade, in ordine di costo: (1) il computer di Mirco, se ha più di 4 core, con il suo sì, 0 €;
(2) una macchina più grande a ore (spesa, chiede il sì). Finché non c'è, il confronto giusto resta il traguardo del
piano (3 volte il miglior Verilator multithread RIPORTATO da Parendi).
