# Verilator sulle macchine gratuite di GitHub Actions: risultati (17/12/2026)

**Cosa vendiamo e a chi:** simulazione RTL di chip più veloce di Verilator, per startup di chip che usano Verilator.
Qui si misura solo Verilator, il termine di confronto. I nostri numeri sono quelli STIMATI di
`docs/rtl-fpga/fase2/NUMERI.md` §2, non cambiati. Piano e revisione del piano in `PIANO.md`.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** cicli al secondo di Verilator 5.054 (un thread, `-O3`, mediana di 3 corse) sui 4 chip della tabella
  di NUMERI.md §2, su 5 macchine GitHub (`ubuntu-24.04`, run 50103421912 e 50104220426), tutte **AMD EPYC 9V45**
  (4 vCPU, macchina virtuale Microsoft, 16 GB; `lscpu` dentro la macchina virtuale dice 2 core con 2 thread, topologia virtuale). Righe di ogni macchina in `risultati/macchina-1..5.txt`
  (copiate dai log di GitHub Actions), riassunto in `risultati/riassunto.txt` (`riassunto.py`, rifatto in
  `riassunto.awk`: stesse mediane).
- **MISURATO, il chip e il binario sono gli stessi della fase 2:** le istruzioni x86 per ciclo (callgrind) sono
  **identiche all'unità** sulle macchine 3, 4 e 5 (1.712, 15.483, 40.511, 1.541.605, scarto +0,00%); le macchine 1 e 2
  hanno girato la prima versione di `rapporto.py`, che non stampava questa colonna, e il dato è solo negli artefatti
  (non scaricabili da qui). Su tutte e 5 le macchine la riga `ESITO tutti i controlli passati` c'è per tutti e 4 i chip:
  impronta uguale con e senza callgrind, valori dei registri uguali al modello VPI della fase 1 (se il numero di valori è
  diverso l'esito diventa ERRORI, `istruzioni_verilator.py:322`; i 2.560 valori del 64 core sono il conto della
  fase 2, qui non stampato), guasto senza clock preso, fine del programma giusta sui chip a 1 core.
- **NON spiegato:** lo sha256 del `rocket.sv` del 64 core è diverso da quello della fase 2 (`276dcff7...` contro
  `5d28d25a...`). Il `sed` di `misura.sh` che toglie i localizzatori `@[...]` non cambia niente (sha uguale prima e
  dopo in 9 casi su 9: il Verilog non li contiene; in `fase1/risultati/installa-rocket.txt` erano nel FIRRTL), quindi
  da dove venga la differenza non è provato. Il numero di istruzioni per ciclo identico e il confronto con VPI dicono
  che il circuito simulato fa lo stesso lavoro; il testo non si è potuto confrontare (artefatti non scaricabili da
  qui: proxy).
- **NON misurato:** Verilator su una CPU da banco (per esempio Ryzen o Mac con chip M); Verilator multithread.

## Numeri (MISURATO per Verilator, STIMATO per noi)

| Chip | Verilator macchina vecchia (Xeon 2,3 GHz) | Verilator GitHub, mediana di 5 (min-max) | GitHub / vecchia | noi STIMATO a 250 MHz | noi / Verilator vecchia | **noi / Verilator GitHub** |
| --- | --- | --- | --- | --- | --- | --- |
| PicoRV32 | 6.490 kHz | 6.130 kHz (4.940-6.220) | 0,945 | 394 kHz | 0,061 | 0,064 |
| Rocket piccolo | 470 kHz | 784 kHz (593-836) | 1,67 | 203 kHz | 0,43 | 0,26 |
| Rocket grande | 170 kHz | 276 kHz (215-285) | 1,62 | 171 kHz | 1,01 | 0,62 |
| Rocket a 64 core, 8 FPGA | 0,703 kHz | 1,30 kHz (1,09-1,33) | 1,85 | 73,0 kHz (46,1-85,4 con t_x 10-0 µs) | 104 (66-121) | **56 (35-66)** |

- **Sul chip grande il vantaggio resta grande:** 56 volte Verilator con t_x 2 µs, 35-66 con t_x da 10 a 0 µs (prima
  66-121). Sulla macchina GitHub più veloce delle 5: 55 (35-64).
- **Sui chip piccoli Verilator resta più veloce di noi**: sul Rocket piccolo ancora di più (0,43 → 0,26), sul
  PicoRV32 di poco meno (0,061 → 0,064, perché lì la macchina GitHub non è più veloce). Come sapevamo, lì Verilator basta.
- La variabilità fra macchine con la stessa CPU (massimo / minimo) è 1,22 sul 64 core (1,09-1,33 kHz), 1,26 sul
  PicoRV32, 1,33 sul Rocket grande, 1,41 sul Rocket piccolo. Causa STIMATA, non misurata: macchine virtuali condivise.
- Il PicoRV32 non è più veloce sulla macchina GitHub (0,945): è un modello piccolo che sta nella cache, conta il clock
  del singolo core; i modelli grandi guadagnano di più (1,6-1,85) perché aspettano la memoria (STIMATO: causa non
  misurata, coerente con le 0,47 istruzioni per ciclo della CPU vecchia sul 64 core, NUMERI.md §2).

## Cosa resta aperto, con la soluzione
1. **Verilator multithread.** Il confronto onesto con il cliente è contro il miglior Verilator che può usare, cioè con
   più thread (Parendi: 85 volte un core, ma 4,13 volte il miglior Verilator multithread, HANDOFF §3, RIPORTATO).
   Soluzione a 0 €: la stessa pipeline con `--threads 2` e 4 sul 64 core (la macchina GitHub ha 4 vCPU, 2 core fisici;
   per 8-16 thread servirebbe una macchina più grande, quella è una spesa e chiede il sì di Mirco).
2. **CPU da banco.** Una CPU da ufficio veloce (Zen 5 o Apple M a 5 GHz e oltre) può andare più della EPYC di GitHub;
   non misurato. Soluzione a 0 €: la stessa misura sul computer di Mirco, solo con il suo sì.

## Revisioni (17/12/2026)
- **Giro 1** (commit 8ed54ccc): gstack `review` full `--all-specialists` (gli specialisti applicati in linea dall'agente
  della skill, che non poteva lanciare subagenti; Codex non installato): 1 ALTO, 1 MEDIO, 3 BASSO. Revisore esterno
  nuovo: **PULITO** (1 MEDIO, 1 BASSO). Corretti tutti: istruzioni per ciclo documentate solo su 3 macchine su 5 (ALTO
  della skill e MEDIO del revisore, testo corretto); il `sed` sui localizzatori non cambia niente (MEDIO, testo e
  commento di `misura.sh` corretti); 2.560 valori non stampati qui (BASSO); 66-121 (BASSO); variabilità per chip e
  "2 core fisici" con l'etichetta giusta (BASSO); `rapporto.awk` scrive MANCA se manca la riga RISULTATO (nota).
- **Giro 2** (commit 8854756f): revisore esterno nuovo **PULITO** (0 CRITICO, 0 ALTO, 2 BASSO): "Verilator vince ancora
  di più" vero solo per il Rocket piccolo; la riga 322 non ferma il programma, fa fallire l'esito. Corretti tutti e due.
- **Giro 3** (commit 5e5ff45b): revisore esterno nuovo sulle correzioni del giro 2: **PULITO** (0 rilievi).
