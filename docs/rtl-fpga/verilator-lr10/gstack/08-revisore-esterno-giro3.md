# Revisore esterno, giro 3 (24/12/2026)

Letti: `bench.sh`, `choose.py`, `choose.awk`, `harness.cpp`, `test_*`, `fake_tools.sh`, `results/`, `aws/*`, `PIANO.md`. Non letti: gli altri file di questa cartella (tranne una riga del 02, uscita per caso in una ricerca di testo dopo le prove).

**In breve:** `bench.sh`, `choose.py` e `choose.awk` applicano i dieci punti come sono scritti. Manca però un caso: il punto 9 vede il disturbo solo quando rallenta le corse finali. Se rallenta le corse di scelta, il 5,5× esce troppo basso e il kit scrive "non manca niente".

## Rilievi
| Voto | Dove | Prova | Correzione |
| --- | --- | --- | --- |
| **ALTO** | `choose.py:58-59,67-72`, `choose.awk:42-44,50-54`, `PIANO.md` §3 punto 9 | Prova 1, sotto | Avviso e "almeno" quando le corse di un gruppo sono troppo lontane fra loro, e quando le finali sono più veloci di oltre il 5% delle corse di scelta. Lo stesso confronto fra giro largo e finale del giro largo |
| BASSO | `choose.py:58-62`, `choose.awk:43-46` | Prova 2, sotto | Usare per il 5,5× anche la riga NO_PROFILES se è più alta, oppure scrivere nel piano che fino al 5% si accetta |
| BASSO | `PIANO.md` §3 punto 10 | Con più macchine vale "il più alto dei loro numeri del punto 4", senza il punto 9. Macchina A: finali 10, scelta 12, quindi da sola vale 12. Macchina B: 11. Con la regola scritta il confronto scende da 12 a 11 perché si è misurato di più | "il più alto dei loro REFERENCE" |
| BASSO | `results/3x3-five-configurations.txt` | Il file salvato dice `REFERENCE 21.5071 ... 118.29` e non ha la riga UNSTEADY. Il kit di adesso, sulle stesse righe RUN, dà `UNSTEADY 30.7249 -> 21.5071` e `REFERENCE 30.7249 ... 168.99` | Rifare il rapporto con `bench.sh report`, o scrivere in cima che è di prima del punto 9 |

### Prova 1 (ALTO)
Tutti i casi danno la stessa risposta in `choose.py` e `choose.awk`, tranne il caso c, chiesto solo a `choose.py`.

- **a) Disturbo durante le opzioni.** guida 12 kHz nella scelta. full-pgo fa 8, 15,6 e 7 (mediana 8). Finali di guida tutte a 12. Esce `NUMBER 12.0000`, `REFERENCE 12.0000 ... 66.00 kHz`, `MISSING|nothing`, nessun UNSTEADY. Se la velocità vera di full-pgo è 15,6, il 5,5× giusto è 85,8: il 23% in meno, a nostro favore.
- **b) Disturbo durante la scelta.** Corse di scelta a 5-6 kHz, finali a 12, cioè il doppio. Esce `MISSING|nothing`, nessun avviso. Thread, modo e configurazione sono stati scelti con la macchina disturbata.
- **c) Righe vere del 3×3.** Nel file salvato guide-gcc fa 8,3 / 3,3 / 7,0 kHz e dentro una sola corsa va da 1,97 a 10,38. Ho cambiato solo le cinque finali, messe a 30,7. Esce `REFERENCE 30.7000`, `MISSING|nothing`, nessun avviso. Quindi sul 3×3 l'avviso c'è solo perché anche le finali erano lente.

**Limiti di questa prova.** È un buco della regola, non un errore di chi l'ha scritta in codice. I numeri di a e b sono inventati da me. Quanto sia probabile un disturbo così sul server non si sa. Le righe RUN escono comunque tutte, quindi chi le legge una per una può accorgersene. Il voto è ALTO perché la domanda chiede che il riferimento non sia mai ingiusto senza dirlo, anche con corse disturbate.

### Prova 2 (BASSO)
full-pgo 12,2 nella scelta e 11,6 nelle finali (-4,9%, sotto la soglia). guida 12,0. Esce `REFERENCE 11.6000` e, due righe sotto, `NO_PROFILES guide 12.0000`: il riferimento è più basso di un Verilator misurato nella stessa corsa. Lo scarto resta entro il 5%.

## Controllato senza rilievi
- **Punti 1-8 del §3** letti riga per riga. Una corsa fuori tempo nelle finali fa subentrare la seguente e il kit scrive "almeno" (provato). Corse finali incomplete: `NUMBER|none` e nessun riferimento.
- **Tempo riservato:** da 250 a 283 minuti sono 1.980 s, contro 5 × 360 = 1.800 s.
- **Le due scritture della regola:** `test_choose.py 60`, casi noti e 60 file a caso, uguali.
- **`test_bench.sh`:** casi `last`, `twice`, `slow` a posto. Gli altri 14 non li ho rifatti.
- **AWS finto:** `test_fake_aws.py`, tutti i casi a posto. `test_machine.sh brakes final` a posto. Gli altri casi non li ho rifatti; `stopped` era escluso.
- **Freni e tetto, letti nel codice:** spegnimento a 330 minuti, secondo spegnimento, allarme da fuori, disco cancellato con la macchina. Nessun percorso trovato che lasci la macchina accesa oltre il tetto o senza dirlo.
- **Costi:** `cost.py` e `cost.awk` uguali fra loro e uguali alla tabella del §4.
- **Verilator 5.054:** `VERILATOR_NUMA_STRATEGY=none` esiste e spegne la scelta automatica (`verilated_threads.cpp:144-145`). Con meno CPU di quelle della macchina la scelta si spegne da sola.
- **Numeri del piano:** 47 e 49 corse, 35-50 minuti a 7-10 kHz, impronte e ciclo di lr10 uguali a `corsa-s8192.txt`, 4.520 e 2.190 uguali a `RISULTATI-MULTITHREAD.md`.

## Non controllato
- L'articolo di Parendi, il listino di AWS e l'immagine Ubuntu: non li ho riaperti.
- La memoria con 64 compilazioni di clang insieme su lr10, i tempi veri sul server, i pacchetti veri.

NON PULITO
