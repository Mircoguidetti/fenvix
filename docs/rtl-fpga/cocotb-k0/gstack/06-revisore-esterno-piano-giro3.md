# Revisione esterna del piano K0, giro 3 (23/12/2026)

Revisore indipendente, senza skill. Letti: `PIANO.md`, `CONTROLLO-COCOTB.md`, il codice al commit 7e39d9e0, cocotb 2.0.1
installato, i rapporti e i log dei giri 1 e 2. Una corsa breve mia (3 test, circa 3 secondi).

**Esito: PULITO** (zero critici, zero alti). **Conteggio: 0 critici, 0 alti, 1 medio, 3 bassi.**

## Risposta alle domande
- **Domanda 1 (cocotb regge il guscio?): sì, avrà una risposta vera.** I valori attesi di P1-P6 sono quelli di `tb_base.sv`,
  `traccia.txt` e `prove_rotte.txt`; con quelli di P7 tornano nelle corse intere dei giri 1 e 2.
- **Domanda 2 (quanto costa?): sì.** Il modo 1 toglie una volta l'avvio e il banco semplice con le stesse opzioni. Anche
  le formule del modo 2 e di `gus-solo_clock` tornano: caricamento e avvio si tolgono.
- **Una prova può passare quando non dovrebbe?** Sì: `solo_clock` (rilievo 1) e lo scambio chip/guscio (rilievo 2).
  Il rilievo 1 non tocca il numero di K0.
- **Frasi su cocotb: vere nel codice.** `runner.py` r. 561-580 (fuori da pytest non si ferma) e r. 1460 (variabile a 1);
  Questa, VCS e Xcelium non la mettono, e senza vale 0 (`handle.py` r. 762); `clock.py` r. 196 (clock in C++ o in Python);
  `check_results.py` r. 34-38 (conta anche gli esclusi); `verilator.cpp` (`ReadOnly` arriva dopo l'ultimo calcolo del passo).

## Rilievi
**1. MEDIO: `solo_clock` passa anche se il clock è fermo o fa metà dei cicli, e il suo numero si pubblica.** Il test aspetta
un `Timer` unico e nessuna prova conta i cicli. `Clock.impl` non basta: ha già il suo valore prima di `start()`.
- Prova (MISURATO, chip in Verilator, `/tmp/rev-piano3-esterno/test_p3.py`, una corsa ciascuno):

  | Clock | Esito del test | `Clock.impl` | Tempo per "ciclo" |
  | --- | --- | --- | --- |
  | giusto, periodo 10 ns | passa | `gpi` | 3,19 µs |
  | periodo 20 ns, `Timer` uguale: metà dei cicli | **passa** | `gpi` | **1,56 µs** |
  | mai avviato: zero cicli | **passa** | `gpi` | **0,00 µs** |
- Con metà dei cicli non lo vedono nemmeno il secondo orologio e la regola del 15%: l'errore entra nel numero messo accanto ai 4,7 µs.
- Correzione: una sola costante per il periodo di `Clock` e `Timer`, e una corsa di controllo **non cronometrata**, con gli
  stessi due, che conta i `RisingEdge`: devono essere 621.533.

**2. BASSO: P9 prova che "guscio" non è il chip, ma niente prova che "chip" non sia il guscio.** Se per uno sbaglio di
cartella l'eseguibile del chip è quello del guscio, P1, P5 e P7 passano: attesi e log del giro 1 sono uguali per i due.
- Effetto sul numero, con i tempi della prima ripetizione di `tempi.txt`: (93,459 − 0,261 − 0,852) / 621.533 = **148,6 µs**
  al posto di (36,040 − 0,261 − 0,852) / 621.533 = **56,2 µs**. Nessuna regola del piano lo ferma, perché non c'è una soglia.
- Correzione: in P9 lanciare anche il **chip** senza `+FNXM`: deve passare.

**3. BASSO: non è scritto che una corsa cronometrata vale solo se il test è passato.** La regola su `results.xml` sta sotto
"Prove"; in "Misura del costo" non c'è. `rtl-banco_ts0` non è in nessuna prova P1-P9: gira solo nelle misure.
- Prova: `runner.py` r. 561-580, fuori da pytest un test fallito esce senza errore. Una corsa interrotta a metà
  darebbe un costo più basso. In G0 il controllo c'era (`g0-u0/analisi.py`, "corse non valide").
- Correzione: una riga: `misura.py` applica la stessa regola a ogni corsa, e per `-base` e `-senza` guarda "G0 base: OK".

**4. BASSO: `gus-solo_clock` è una differenza piccola fra tempi grandi, e il piano pubblica lo scarto delle corse, non
quello della differenza.**
- Prova: formula del piano sulle 5 coppie di `corto2.txt` (corse da 100.000 cicli, macchina occupata): 15,3 / 4,2 / 10,6 /
  **−6,3** / 14,7 µs, media 7,7. Prendendone 3, come fa il piano, la media va da 2,8 a 13,5 µs secondo quali si prendono.
- A macchina libera andrà meglio, ma il 15% ammesso su `gus-base` (circa 43 µs) sono 6,5 µs, quasi quanto il risultato.
- Correzione: minimo e massimo della differenza per ripetizione; se il segno cambia, "non si distingue dal rumore".

## Note, non sono rilievi
- `sonda_tardi` manca nella tabella dei test. `STIMA.md` sta in `docs/rtl-fpga/testbench-clienti/`, non in `lab/`.
- "La parte cocotb è un tetto" è vero solo se il Python in più (1-2 µs) supera il banco SystemVerilog tolto con `rtl-base`.
  Quel banco non è misurato da solo (tutto `rtl-base` vale 1,4-2,0 µs): **non dimostrato**, non falso.

## Cosa NON ho verificato
- P1-P9 non rilanciati: ho riletto i log dei giri 1 e 2. Nessuna misura intera a macchina libera.
- Il codice di K0, che non c'è ancora; altri simulatori; le stime in ore.
