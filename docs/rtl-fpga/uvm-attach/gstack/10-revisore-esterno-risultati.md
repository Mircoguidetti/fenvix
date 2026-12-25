# Revisore esterno, giro 4: uvm-attach (RISULTATI.md)

**Esito: PULITO.** CRITICI 0, ALTI 0, MEDI 4, BASSI 5.

## Rifatto da solo
- **Sezioni 5 e 6** (`/tmp/rev4b/mine.py`, scritto da me, 13 corse): tutti i numeri delle tre tabelle tornano. Orologio 0,828 / 0,458 = 1,807. Senza correzione, 22 agenti: 4,30.
- **Sezione 2:** 4 + 7 + 1 corse, cicli, registri, memorie e volte: giusti.
- **Sezione 3:** 12, 28, 3 e 1 corse: giusti. Le 32 righe dei guasti di oggi sono 32 su 32 uguali a `uvm-reference-bench`.
- **Sezione 4:** fermate giuste; 124 righe, 100 SEEN, 24 UNCOVERED. Ma vedi il rilievo 1.

## MEDI
**1. §4: almeno 6 dei 18 casi "dati, scoperti tutti" non hanno messo nessun guasto.** Scambiano o copiano parole già uguali.
- `link-faults.txt` è delle 14:42, fatto con il motore compilato alle 12:35. La correzione che salta le parole uguali è delle 15:12: la prova non è stata rifatta, e il documento non lo dice.
- Prova: ho rilanciato 7 casi corti con lo stesso programma. Impronta delle operazioni senza guasto `e89e9d57c675`; identica con `swapped:25`, `double:25` e `shifted:25` su `t0/d_data`, e con `swapped:4` e `double:4` su `b0/words`. Controllo: `shifted:25` e `swapped:25` su `b0/words` la cambiano. Il sesto (`swapped:60 t0/d_data`) è già in `gstack/08`.
- Manca anche il dato più utile: in 11 dei 24 casi UVM non dà nessun errore, tranne il TIMEOUT del limite di cicli. Almeno 3 sono guasti veri che non vede nessuno (`swapped:4` e `double:4` su `t0/d_data`: operazioni diverse, provato qui; `crossed:4 d_head`: `gstack/08`).
- Correzione: rifare `link_faults.sh` con il motore nuovo, rifare la tabella, scrivere quanti guasti veri non vede nessuno.

**2. §6: la strada a 5,5× è riportata solo nel caso buono, e "il motore di oggi" usa solo la stima vecchia.** `STRADA-5.5x-25-12.md`, citato qui, dice:
- 4,7-5,6× a 250 MHz, "**mai ottenuto**". Al clock più alto ottenuto (229,9) è 4,3-5,4× (restando in ciò che il circuito ha già provato): sempre sotto il 5,45 che serve con 22 agenti. Con 5,4× il mio conto dà 3,97 nel numero basso.
- oggi, con la stima nuova: 4,1-4,8× a 250 MHz. Con 4,8× il conto dà 3,92-4,58 (1 agente) e 3,61-5,21 (22): per la regola della tabella è "aperto", non "no".
- Correzione: scrivere i due clock e le due stime; in cima "no con la stima vecchia, non deciso con la nuova".

**3. Prova 5 del piano fatta a metà e non dichiarata.** Il piano chiede 3× e 5,5×, a 2,45× **e** a 4×. Nel documento 2,45× (il pareggio) e 3× non ci sono (`grep` su `2,45`: zero). Conta: con il motore a 2,8× e 22 agenti esce 2,26-3,30, quindi il pareggio non è sicuro; a 3× esce 2,40-3,51. Correzione: aggiungere la colonna o dichiararla mancante, e dirlo accanto a "2,7-3,4 volte".

**4. §6: il conto somma tempi di macchine diverse, e non è scritto fra i limiti.** I 50,1 µs di Verilator sono del server AWS; il banco e UVM corretto sono riportati alla macchina di ieri. L'orologio di paragone c'è solo per ieri e oggi (`measure_uvm.csv`, `clock.csv`), non per il server. Con 22 agenti il "sì" ha il 6% di margine (2,54 / 2,40). Correzione: scriverlo in "NON verificato" e chiamare il caso a 22 agenti "sì, appena, se la CPU è come quella di ieri o più veloce".

## BASSI
**5. §5: "costa solo il 5-15% più del lavoro alle fermate" non torna con 8 agenti.** Mediane +1,9%; una corsa −6,8% (`cpu_ns` 118,5 M contro `work_ns` 127,1 M). È una frase a mano: va rifatta con i numeri finali.

**6. "Le righe complete sono in `results/`": non tutte.** Mancano l'uscita di `taps_test` (321.331 pacchetti, 52 tipi) e quella della tabella della sezione 1 (`grep`: quei numeri sono solo in RISULTATI.md). Correzione: salvarle.

**7. Prova 4 del piano: "ognuno in più momenti".** UVM ucciso e UVM congelato sono provati in un momento solo (12 s). Va dichiarato.

**8. §7: "UVM può costare 2,54 µs, il motore almeno 5,45×" sta fra le cose che valgono con qualunque motore.** 2,54 vale solo a 5,5×; 5,45 contiene il 15% in più, ipotesi sul motore di oggi: senza, viene 4,73×. Va spostato a destra.

**9. §8: "Sotto 2,54 µs per ciclo il conto regge solo per il nostro banco" non si capisce.** Proposta: "Il conto regge finché UVM costa meno di 2,54 µs per ciclo; l'abbiamo misurato solo con il nostro banco."

## Prove di chiusura del piano
1, 2, 3, 6: fatte. 4: fatta, con i rilievi 1 e 7. 5: misura in corso, rilievo 3. 7: in corso.
