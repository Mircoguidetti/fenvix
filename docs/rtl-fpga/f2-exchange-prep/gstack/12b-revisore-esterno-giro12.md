**Esito: NON PULITO. Critici 0, alti 1, medi 1, bassi 1.**

# Revisore esterno, giro 12 (25/12/2026), commit 9265ca10

## Cosa ha verificato / cosa NON ha verificato
**Verificato eseguendo, su una copia del commit in `/tmp/f2x/r12-ext`:**
- `run_tests.py --quick lint platform peers`: tutto passato in 62 s;
- le 25 prove dei comandi AWS sull'AWS finto: 25 su 25 (in più riprese, perché insieme superavano il mio tempo massimo);
- i conteggi scritti nei documenti: 301 rotture (179 + 107 + 15), 18 nostre, 21 programmi, 25 prove AWS, costo al tetto 50,84 € calcolato in due modi;
- `moved.py` rifatto per intero, 21 programmi, con due correzioni (rilievi 1 e 2);
- due rotture nuove da un bit, ripetute con tutti i 21 programmi, ogni FPGA al posto della vera, come fa `circuit_faults.py`;
- due programmi nuovi, ammessi dal circuito: il circuito giusto non viene mai fermato (0 su 16 e 0 su 4).

**Solo letto:** i comandi AWS, `replay.c`, `peers.c`, il circuito, PIANO, RISULTATI e README. Lì non ho trovato errori provati.

**NON verificato:** la prova `sweep`, i 114 difetti di `run_faults.py`, le 301 rotture già in elenco, il gruppo `replay` di `run_tests.py`, le pagine grandi vere, i prezzi di AWS, le fonti web citate nel PIANO. Niente AWS vero.

## 1. ALTO: `not_moved.txt` non dice tutto quello che non viene mosso, e due rotture semplici passano
**Che cosa è dichiarato.** RISULTATI §7: "Che cosa non viene mosso affatto lo elenca il simulatore, bit per bit"; 71.291 bit mossi su 80.774, 9.483 fermi.

**Perché è falso.** Il circuito simulato si accende con valori a caso (`--x-initial unique`). `moved.py` conta come "mosso" anche il salto da quel valore a caso a quello del reset. Un bit che nessuna corsa usa risulta così mosso.

**Prova A, sui bit di errore.** `errors` di `fnxs_exchange.sv` è il registro 4: se non è 0 la ripetizione si ferma, quindi nel circuito giusto non si accende mai. Eppure non è nell'elenco. Con `moved.py --one early 0 2` com'è: `errors[1]:0->1 = 1`, `1->0 = 1`. Azzerando i contatori 64 cicli dopo il reset: 0 e 0. Lo stesso vale per `e_rresp`, `e_bell`, `e_stuck`, `e_off`, `e_lot`.

**Prova B, il conto rifatto.** Con `VerilatedCov::zero()` dopo l'accensione e ogni FPGA contata (rilievo 2), sui 21 programmi:

| | Bit |
| --- | --- |
| Fermi secondo `not_moved.txt` | 9.483 |
| Non mossi nei due versi, nel conto rifatto | 24.487 |
| Che non salgono mai da 0 a 1 dopo l'accensione, e non sono nell'elenco | 15.815 |

Il 24.487 è una misura per eccesso: comprende registri di configurazione scritti una volta sola per corsa. Il 15.815 comprende anche bit che stanno sempre a 1. Fra i bit non dichiarati ci sono però registri veri: `j` e `k` dal bit 9 in su, `tx_lotto` 9-15, `plen` 11, `used_lines` 8-9, `no_room`, `r1_err`.

**Prova C, due rotture da un bit, su bit che NON sono in `not_moved.txt`:**

| Rottura | 21 programmi | Programma ammesso che la fa vedere |
| --- | --- | --- |
| `fnx4_core.sv`: `plen` (lunghezza del programma), bit 11 fermo a 0 | fermata 0 volte, in tutti e 21 | un core con circa 3.000 parole (il circuito ne tiene 4.096): fermata 2 su 4, "lot 0 for FPGA 1, Vcycle 0, word 0: 0x848b, the recording has 0x0001" |
| `fnx4_raccolta.sv`: `tx_lotto` (numero del lotto), bit 9 fermo a 0 | fermata 0 volte, in tutti e 21 | 8 FPGA con 64 lotti ciascuna per l'host, 520 lotti in tutto: fermata 2 su 16, "the host got lot 0, which is not one of its own" |

Non servono corse lunghe né due cose insieme. Manca una misura: nessun programma ha fra 2.048 e 4.095 parole, e nessuno ha più di 512 lotti. La tabella del §7 non parla di nessuna delle due.

**Come si sistema.** In `replay_bench.cpp`, `VerilatedCov::zero()` dopo il reset di accensione; poi rifare l'elenco e i numeri di RISULTATI. I registri di configurazione vanno contati in base ai valori 0 e 1 presi fra un programma e l'altro. Aggiungere un programma da circa 3.000 parole e uno con più di 512 lotti.

**Per rifarlo:** `/tmp/f2x/r12-ext/w2` (conto corretto), `w3` e `w4` (rotture e programmi), `one.py`, `pass-lot.log`, `pass-plen.log`, `missing.txt`.

## 2. MEDIO: `moved.py` conta solo la prima FPGA di ogni programma
La descrizione di `moved.py` dice "Every program is replayed with every FPGA in the place of the real one". Le corse si fanno, ma i contatori si perdono. La `Replay` nuova nasce prima che la vecchia muoia, e il `VerilatedCov::clear()` della vecchia cancella anche i contatori della nuova.

**Prova.** `--one early 0 2` lascia due file: il primo di 29.172.031 byte e 164.352 contatori, il secondo di 22 byte e 0 contatori. Con `p = None` prima di creare la nuova, tutti e due ne hanno 164.352.

**Effetto.** 1.216 bit dichiarati "mai mossi" si muovono. Esempio: `fnxs_send.sv g_cr[0].m[0]: 0-15` è nell'elenco, ma il bit 0 sale 3.192 volte. È un errore dalla parte prudente, però l'elenco e i numeri sono sbagliati.

## 3. BASSO: le memorie grandi non sono nel conto, e RISULTATI non lo dice
Verilator lascia fuori gli insiemi oltre 4.096 bit (`--coverage-max-width 4096`). Nei file dei contatori non c'è nessun punto per `cosa`, `buf_m`, `summary_m`, `tc`, `tr`, `ag`, `im`, `cas`, `xf`. Lo scrive solo il commento di `moved.py`; RISULTATI §7 dice "bit per bit" su 80.774 bit senza avvisare. Basta una frase.
