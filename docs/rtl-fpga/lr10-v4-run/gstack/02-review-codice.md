# gstack `review` sul codice di `lr10-v4-run` (26/12/2026)

**Esito: non pulito. 1 critico, 1 alto, 5 medi, 4 bassi.** Il motore `run_v4.cpp` calcola come l'ISA: nessuna differenza trovata. I due rilievi gravi sono in `run_lr10.sh`, lo script di P3: può dire EQUAL e uscire con 0 quando il chip non finisce mai, o senza far girare niente.

**Come:** gstack 1.115.0.0, commit `759ed424`, `review/SKILL.md`, `preamble.md`, `review-army.md` e `specialists/cross-cutting.md`, applicati a mano su `git diff origin/claude/agenti...HEAD` (commit `1155e951`, 24 file, 1.725 righe, tutte nuove).
**"Full review" e `--all-specialists`:** in questa versione di gstack non esistono più. C'è un solo specialista, `cross-cutting`, e l'ho applicato io.
**Saltato:** avvio, telemetria, rete (`git fetch`: la base è quella locale), domande, altri agenti, seconda voce (Codex), registro delle revisioni, `gstack-review-precision` e `gstack-gate-diff`, correzioni al codice.
**Prove:** tutte in `/tmp/rev2`, con copie degli script. lr10 non è stato compilato né fatto girare.

## CRITICO
**C1. `run_lr10.sh:21-23`: una corsa che non finisce mai passa per buona.** Dopo tutti i cicli del limite `run_v4` esce con 3 ("test non finito"). Lo script lo tratta come una corsa corta voluta: confronta solo i blocchi interi da 10.000 cicli ed esce con 0. Su lr10 restano fuori i cicli da 490.000 a 491.399, "test finito", il valore 1 e la memoria da 64 KiB.
- Prova, con lo script vero, la traccia del chip a 6 core e un `expected.txt` fatto per lei. Al posto di `run_v4` c'è uno script che dal ciclo 80.200 tiene il chip bloccato:
  `EQUAL at every cycle: the first 80000 of 88190 cycles after the reset`, **uscita 0**.
  `bus_fingerprint.py --expect` sulla stessa traccia: `DIFFERENT: test_done never comes`, uscita 1.
- Correzione: riga 21, `if [ $code = 3 ] && [ -n "${LIMIT_CYCLES:-}" ]; then`. Provata su una copia: la corsa giusta esce con 0, rilanciata ancora 0, con `LIMIT_CYCLES` 0, quella bloccata con 1.

## ALTO
**A1. `run_lr10.sh:11-14`: con i file di una corsa già finita non gira niente, e dice EQUAL.** `KIND.all.at` non dice di quale programma è. Se vale già il limite, il ciclo non parte, e il controllo del programma dentro `run_v4` non viene mai fatto. È proprio l'ordine del piano (§5): prima la corsa di prova con `words-1`, poi la divisione scelta, negli stessi file `W/lr10/KIND.*`.
- Prova: finita la prima corsa, ho messo un testo qualunque in `none.run` e un `run_v4` che esce subito con 1. Risultato: `goes on from cycle 88334`, `EQUAL at every cycle: the first 80000 of 83335 cycles`, **uscita 0**.
- Vale nel container; su GitHub ogni macchina è nuova. **La correzione di C1 non basta:** il confronto intero si farebbe sulla traccia vecchia.
- Correzione: scrivere in `KIND.all.at` anche l'impronta di `KIND.run` e di `KIND.all.hex`; se non sono quelle di adesso, fermarsi con un errore.

## MEDIO
**M1. `run_lr10.sh:14-20`, `github/job.sh:12`: un errore si vede solo dopo ore, e un lavoro troppo lento finisce senza nessun confronto.** Fra un pezzo e l'altro non si confronta niente: nella prova di C1 sono girati tutti e 5 i pezzi. Il lavoro `whole` non passa né `LIMIT_CYCLES` né un limite di tempo: a 355 minuti GitHub lo chiude, e il confronto sta dopo l'ultimo pezzo.
- Conto: conversione 516 s, divisione circa 875 s (nel container), compilazione fino a 2.961 s (MISURATI): 73 minuti. Ne restano 282, cioè almeno 29 cicli al secondo, senza contare l'installazione. La velocità di `run_v4` su lr10 non è ancora misurata.
- Correzione: `first_blocks.py` dopo ogni pezzo, e fermarsi alla prima differenza. Un limite di tempo che prima della chiusura stampi blocchi e impronte fatti fin lì.

**M2. Prove del piano che nessun comando lancia.** `github/job.sh:3` promette, dopo la corsa di lr10, "then windows of it with delays and against the interpreter of the chip". La riga 12 fa solo `build_lr10.sh` e `run_lr10.sh`.
- Con `grep`: `windows.sh` è chiamato solo per il chip a 6 core, e `CHIP=` (P3b) mai. Senza comando: P3b, P4 e P5 su lr10; i 3 bit su lr10 e la riga di impronte cambiata di P6; il confronto fra le impronte di lr10 con e senza corsia (P3), che escono da due macchine diverse e nessuno script confronta.
- Correzione: correggere il commento e scrivere i comandi. Fino ad allora un `whole` verde vuol dire solo bus e memoria.

**M3. `build_3x3.sh:10`: il programma già compilato non si rifà, anche se il compilatore è cambiato.** P2 può dire EQUAL su un programma vecchio, e `check_3x3.sh:30` non stampa l'impronta del programma.
- Prova: con `compile_multi.py` sostituito da una riga che dà solo errore, lo script scrive `none.run` e `lane.run` ed esce con 0.
- Correzione: compilare sempre (`--work` tiene già le parti lunghe e guarda le impronte dei sorgenti), e stampare le impronte di `.fnxp.*`, `.fnxc.bin` e `.run`. Su GitHub non succede.

**M4. `github/job.sh:20-21`: P4 si ferma prima della fine del test.** Il piano dice "chip a 6 core intero". Il lavoro usa `--cycles 83400`, ma `test_done` arriva al ciclo 83.474 e la corsa ne ha 83.479.
- Correzione: prendere il numero dalla traccia, `$(($(wc -l < "$d/short.none.txt") - 1))`, nei due posti. Il tempo basta: circa 90 cicli al secondo qui (MISURATO su 3.000 cicli, uguali).

**M5. `chip_window.py:38`: la prova P3b non può girare sul chip a 6 core, quindi non è mai stata provata.** Rifiuta i programmi con letture anticipate, e quello ne ha 132.
- Prova: `the program has state that the chip does not have: ['anticipa/15227', ...]`, uscita 1.
- Nei 96 programmi di lr10 già fatti le letture anticipate sono 0, quindi lì dovrebbe andare. Ma lo strumento si scoprirebbe rotto solo dopo la corsa lunga, e una divisione nuova può averne.
- Correzione: calcolare quei registri dalla memoria del chip, o confrontare per nome i soli registri del chip. Poi provarla sul 6 core, anche con uno stato rovinato.

## BASSO
- **B1. `faults.py:57`: falso allarme.** Un guasto che cambia solo una memoria è visto dalle impronte delle memorie, ma lo script scrive `AGAINST THE RULES` ed esce con 1. Provato con un `run_v4` finto: `registers None, memories 50100; final state different; AGAINST THE RULES`. Il piano parla della serie di impronte, che comprende le memorie. Correzione: contare anche `seen['memories']`.
- **B2. `check_random.py:239`: i minimi del piano non sono controllati.** Il piano vuole almeno 300 chip e 20 con 8 FPGA; `NEEDS` chiede solo "almeno uno". Prova: `--count 25 --from 2000`, 8 programmi con la corsia su 8 FPGA, uscita 0. Correzione: mettere i minimi nel codice. Il lavoro `random` ne fa 1.000 e li supera di molto.
- **B3. `run_v4.cpp:288-298`: accetta una scrittura in una parola che non è di nessuna memoria.** Il modello di riferimento la rifiuta (`modello_v4.py`, "scrive la parola ..., che non è di nessuna memoria (§2.5)"). Prova: memoria nelle parole 0-3, scrittura nella 10: codice 0, impronta delle memorie uguale. Correzione: rifiutarla, o scriverlo in testa al file.
- **B4. I risultati di P2 nel container sono più vecchi del codice.** `short.none.txt` è delle 08:01 e `short.lane.txt` delle 08:13; `run_v4.cpp` è cambiato alle 08:16, `export.py` alle 08:21. Correzione: rifare `check_3x3.sh` con il codice finale prima di citarli.

## Controllato e giusto
- **Le 21 operazioni di calcolo**, sul core normale e sulla corsia, contro `alu()` di `modello_v4.py`: 156.000 operazioni con valori al limite, almeno 7.243 per tipo, **0 differenze**.
- Circuiti 2000-2040 del lavoro `random`: 41 su 41 giusti. Il 1233, che in una corsa di stamattina era sbagliato, adesso passa.
- `delays.py`: con `over` 3 e 1 pause nei due programmi, valori uguali; con un bit dello stato finale cambiato dice DIFFERENT ed esce con 1.
- Letti, senza trovare errori: codici di uscita in `check_3x3.sh`, `windows.sh` e nei `xargs`; ordine delle operazioni in un ciclo; thread; salvataggio e ripresa; impronte (una sola parola sbagliata le cambia sempre).
- Tempi dei lavori sul 6 core (STIMATO dalle velocità di qui): guasti circa un'ora, host mezz'ora, ritardi 2-3 ore, più la preparazione. Stanno nelle 6 ore.
- Prove esistenti tolte o allentate: nessuna, i file sono tutti nuovi.
