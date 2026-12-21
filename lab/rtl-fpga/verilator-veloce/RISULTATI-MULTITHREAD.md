# Verilator con 2 e 4 thread sulle macchine GitHub: risultati (21/12/2026)

**Cosa vendiamo e a chi:** simulazione RTL più veloce di Verilator per startup di chip. Qui si misura il Verilator
che il cliente userebbe davvero sui chip grandi, con più thread. I nostri numeri restano gli STIMATI di
`docs/rtl-fpga/fase2/NUMERI.md` §2 (Rocket grande 171 kHz, Rocket a 64 core 73,0 kHz con t_x 2 µs, 46,1-85,4 con
10-0 µs). Piano e 3 giri di revisione del piano in `PIANO-MULTITHREAD.md`.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** Verilator 5.054 a 1, 2 e 4 thread, con il main così com'è e con i thread assegnati ai core
  ("fisso", `ctx->threads(N)`), run 50786558745. Macchina 1 **AMD EPYC 9V45**, macchina 2 **Intel Xeon 6973P-C**,
  macchina 3 **AMD EPYC 7763** (tutte 4 vCPU). Righe in `risultati/mt-macchina-1.txt`, `-2.txt` e `-3.txt`, conti in `risultati/riassunto-mt.txt`
  (`riassunto_mt.py`, rifatto in `riassunto_mt.awk`: stesso migliore, stesso rapporto; rifatto qui sui file salvati,
  con la versione corretta dei due programmi: nei log di GitHub la riga awk scrive "(4: )" perché la corsa ha usato
  la versione di prima della correzione del giro 2 del piano, i numeri sono gli stessi).
- **Il chip:** lo sha del `rocket.sv` del 64 core è diverso da quello della fase 2 come nella misura del 17/12
  (`RISULTATI.md`), ma le istruzioni per ciclo sono 1.541.604 sulla macchina 1 e 1.541.605 sulla 2 contro 1.541.605
  della fase 2 (MISURATO, scarto 0,00%): stesso lavoro.
- **MISURATO, lavoro giusto:** su ogni modello multithread l'impronta (registri dei 64 core e MMIO) è uguale a quella
  a un thread in 3 corse su 3; tutti i controlli della misura a un thread passati su tutte e due le macchine.
- **Macchina 3** (aggiunta dopo; il job è finito alle 13:49:59 UTC, `completed_at` dell API di GitHub): stessi controlli, tutti passati; istruzioni per ciclo
  1.541.604. Non cambia il Verilator migliore.
- **Aperto:** Verilator con più di 4 thread: NON misurato (la macchina gratis ha 4 vCPU).

## Numeri: Rocket a 64 core (il chip che conta)

| Macchina | 1 thread | 2 thread | 4 thread | 4 thread fisso | migliore / 1 thread | **noi (STIMATO) / Verilator migliore** (t_x 2 µs; 10-0 µs) |
| --- | --- | --- | --- | --- | --- | --- |
| AMD EPYC 9V45 | 1.310 | 2.680 | 4.160 | **4.520** | 3,45 | **16,2** (10,2-18,9) |
| Intel Xeon 6973P-C | 879 | 1.490 | 2.180 | 2.190 | 2,49 | 33,3 (21,1-39,0) |
| AMD EPYC 7763 | 1.180 | 2.140 | 2.550 | 2.540 | 2,16 | 28,6 (18,1-33,5) |

Cicli al secondo, mediana di 3 corse da 6.000 cicli (MISURATO). Il Rocket grande (1 core) quasi non guadagna: EPYC
1,35 volte con 4 thread, Xeon più lento con più thread (0,71-0,81), EPYC 7763 1,21 con 2 thread e 0,77-0,78 con 4;
noi/Verilator migliore 0,45, 0,68 e 0,70.

## Cosa vuol dire
- **Sì, contro Verilator con più thread il vantaggio scende, ma resta grande:** contro il Verilator più veloce misurato
  (EPYC, 4 thread fissati, MISURATO) il nostro motore STIMATO è **16 volte** più veloce (10-19), non 56. Il 56 era
  contro un thread solo.
- **Il traguardo del piano era già scritto contro il Verilator multithread**, quindi non cambia: 27,8 kHz su lr10 =
  3 × 9,27 kHz, il miglior Verilator multithread su lr10 (`PIANO-v4.md` riga 41, RIPORTATO da Parendi tab. 3).
- **Con più di 4 thread Verilator probabilmente va ancora più veloce (STIMATO, non misurato).** Da 1 a 4 thread il
  64 core scala 3,45 volte sull'EPYC 9V45, 2,49 sullo Xeon e 2,16 sull'EPYC 7763, su macchine con 2 core fisici e 2 thread per core (`lscpu`);
  sullo Xeon ogni raddoppio rende meno (1,70 da 1 a 2, 1,46 da 2 a 4). Questi dati non bastano per dire quanto va a
  16-32 thread: per questo il traguardo si confronta con il numero di Parendi, misurato su una macchina grande.

## Soluzione per l'aperto
Per misurare Verilator a 8-32 thread serve una macchina più grande. Gratis non c'è su GitHub (le macchine più grandi
sono a pagamento). Strade, in ordine di costo: (1) il computer di Mirco, se ha più di 4 core, con il suo sì, 0 €;
(2) una macchina più grande a ore (spesa, chiede il sì). Finché non c'è, il confronto giusto resta il traguardo del
piano (3 volte il miglior Verilator multithread RIPORTATO da Parendi).

## Revisioni (21/12/2026)
- **Giro 1** (commit def98b2c): gstack `review` full (gli specialisti fatti in linea dall'agente della skill, che non
  poteva lanciare subagenti; Codex non installato): 0 CRITICO, 0 ALTO, 3 MEDIO, 2 BASSO. Revisore esterno nuovo:
  **PULITO** (3 BASSO). Corretti: `riassunto_mt.py` con più file mescolava le macchine (MEDIO, ora una macchina per
  file in tutti e due i programmi, e niente errore se manca la corsa a 1 thread); "più di 4 thread" e "86% del
  massimo" (MEDIO e BASSO, ora STIMATO e con i core fisici); etichetta STIMATO sul rapporto (MEDIO); riga awk dei log
  e sha del 64 core scritti (BASSO). Difeso, con la prova: "la corsa resta verde se un'impronta è diversa" (BASSO della
  skill) non è vero, `misura.sh` riga 87 fa fallire il job se manca un `ESITO multithread impronte uguali`.
- **Giro 2** (commit c17126de): revisore esterno nuovo **PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO). Il BASSO
  (`riassunto_mt.awk` con 0 cicli/s a un thread stampa "inf" invece di MANCA) resta scritto e non corretto: con 0
  cicli/s `multithread.py` non arriva a scrivere la riga (divisione per un tempo misurato, sempre sopra 0), e il
  primo modo, `riassunto_mt.py`, lo segnala comunque.
- **Giro 3** (commit 03d457d3, terza macchina): revisore esterno nuovo **PULITO** (0 rilievi; orario di fine scritto con la fonte).
