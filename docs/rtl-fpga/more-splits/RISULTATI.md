# Più divisioni di lr10 fra le 8 FPGA: risultati (26/12/2026)

@@ESITO@@

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €.
Piano e regole, scritti prima: `PIANO.md`. Quali divisioni e perché: `CANDIDATE.md`. Etichette: MISURATO, STIMATO.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** i cicli di ogni programma della tabella, con il compilatore del ramo; ogni programma dà gli stessi valori del chip a ogni ciclo, per 30 cicli, tranne quelli di `even-1-0.03` (sotto). Il compilatore di oggi ridà per `words-1` seme 3 gli stessi numeri di prima (2.064 e 2.234).
- **NON verificato: i valori calcolati da `even-1-0.03`.** Il confronto con il chip si è fermato: quella divisione fa leggere 68 memorie un ciclo prima, e i registri che ne escono nel chip non ci sono. Si contano solo i suoi cicli. È del 18% più lenta e non serve.
- **NON verificato su FPGA:** sono cicli del compilatore. "Volte Verilator" vuol dire a 250 MHz, o a 229,9, contro 19,96 kHz di Verilator (`../multi-fpga/RISULTATI.md`): né la frequenza né lo scambio di 1.919 cicli sono stati misurati su F2.
- **NON verificato:** altri chip. I pesi usati qui sono di lr10.

## Con la corsia, 306 core, scambio 1.919 cicli
@@LANE@@

## Senza corsia, 324 e 330 core, scambio 1.919 cicli
@@NONE@@

## Che cosa si è capito
1. **Il calcolo si riesce a pareggiare.** Con `words-1` la FPGA più lenta fa 2.042-2.080 cicli, con le divisioni migliori 2.014-2.039. Era questo l'obiettivo della prova.
2. **Lo scambio si riprende il guadagno.** Con `words-1` lo scambio aggiunge da 4 a 17 cicli alla FPGA più lenta, con le altre divisioni da 7 a 98. @@SCAMBIO@@
3. **Con lo scambio lento (2.700 cicli) le divisioni pari perdono molto di più:** @@LENTO@@
4. **Che cosa decide quanti cicli aggiunge lo scambio non lo so ancora.** Non è il numero di parole: `time-3-0.01` ne scambia meno di tutte (2.607) e paga fino a 98 cicli, `time2-2-0.005` ne scambia 3.003 e ne paga 7 e 25.

## Come arrivare al 2%
@@ARRIVARE@@

## Come si rifà
`lab/rtl-fpga/more-splits/`: `pool.py` fa le divisioni, `choose.py` le stima, `lr10.sh` ne compila una e la confronta con il chip, `table.py` legge i risultati e applica le regole. `python3 table.py results/runs.txt` ridà le tabelle.
@@REVISIONI@@
