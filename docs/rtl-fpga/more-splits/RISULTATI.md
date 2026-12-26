# Più divisioni di lr10 fra le 8 FPGA: risultati (26/12/2026)

**Resta la divisione di oggi, `words-1`, con e senza corsia.** La migliore delle nuove, `time2-3-0.005`, con la corsia è più veloce in tutte le otto prove fatte, ma di poco: da 0,8% a 3,2%. La soglia del 2%, scritta prima, andava superata due volte, e non succede.
- **Con la corsia:** +2,2% sui semi 1-3, +1,3% sui semi 4-6. Tenendo il seme migliore per ogni FPGA: +0,9% e +3,2%.
- **Il programma più corto mai fatto per lr10** è suo: 1.999 cicli, 6,27 volte Verilator a 250 MHz (STIMATO). Il più corto di `words-1` fa 2.046 cicli, 6,12 volte.
- **Senza corsia** `words-1` è la migliore: `time2-3-0.005` è più lenta dell'1,8% e del 4,5%.

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €.
Piano e regole, scritti prima: `PIANO.md`. Quali divisioni e perché: `CANDIDATE.md`. Etichette: MISURATO, STIMATO.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO):** i cicli di ogni programma della tabella, con il compilatore del ramo; ogni programma dà gli stessi valori del chip a ogni ciclo, per 30 cicli, tranne quelli di `even-1-0.03` (sotto). Il compilatore di oggi ridà per `words-1` seme 3 gli stessi numeri di prima (2.064 e 2.234).
- **NON verificato: i valori calcolati da `even-1-0.03`.** Il confronto con il chip si è fermato: quella divisione fa leggere 68 memorie un ciclo prima, e i registri che ne escono nel chip non ci sono. Si contano solo i suoi cicli, che sono il 18% in più: non serve.
- **NON verificato su FPGA:** sono cicli del compilatore. "Volte Verilator" vuol dire a 250 MHz, o a 229,9, contro 19,96 kHz di Verilator (`../multi-fpga/RISULTATI.md`): né la frequenza né lo scambio di 1.919 cicli sono stati misurati su F2.
- **NON verificato:** altri chip. I pesi usati qui sono di lr10.

## Con la corsia, 306 core, scambio 1.919 cicli
MISURATO. Cicli per simulare un ciclo di lr10, meno è meglio. In ordine dalla migliore.

| Divisione | Semi 1 / 2 / 3 | Mediana | Guadagno su `words-1` | FPGA più lenta | Cicli in più per lo scambio | Con lo scambio 2.700 |
| --- | --- | --- | --- | --- | --- | --- |
| **`time2-3-0.005`** (la settima) | 2.018 / 2.050 / 2.019 | 2.019 | **+2,2%** | 2.010 / 2.044 / 1.998 | 8 / 6 / 21 | 2.114 / 2.140 / 2.133 |
| `time2-2-0.005` | 2.035 / 2.049 / 2.029 | 2.035 | +1,5% | 2.028 / 2.024 / 2.002 | 7 / 25 / 27 | 2.150 / 2.126 / 2.121 |
| *`words-1-0.03`, quella di oggi* | 2.065 / 2.080 / 2.064 | 2.065 | | 2.055 / 2.074 / 2.059 | 10 / 6 / 5 | 2.149 / 2.156 / 2.234 |
| `time-4-0.005` | 2.081 / 2.083 / 2.097 | 2.083 | -0,8% | 2.033 / 2.021 / 2.039 | 48 / 62 / 58 | 2.447 / 2.468 / 2.461 |
| `time-3-0.01` | 2.036 / 2.112 / 2.092 | 2.092 | -1,3% | 2.028 / 2.014 / 2.023 | 8 / 98 / 69 | 2.392 / 2.384 / 2.480 |
| `time-2-0.005` | 2.107 / 2.133 / 2.145 | 2.133 | -2,5% | 2.059 / 2.081 / 2.099 | 48 / 52 / 46 | 2.297 / 2.194 / 2.206 |
| `time-1-0.005` | 2.136 / 2.146 / 2.138 | 2.138 | -3,3% | 2.086 / 2.094 / 2.094 | 50 / 52 / 44 | 2.198 / 2.282 / 2.140 |
| `even-1-0.03` (non confrontata con il chip) | 2.463 / 2.430 / 2.433 | 2.433 | -15% | 2.026 / 2.015 / 2.062 | 437 / 415 / 371 | non misurato |

Il guadagno è la mediana dei tre rapporti seme per seme (regola 4).

**La conferma sui semi 4 / 5 / 6, mai visti:**
| Divisione | Semi 4 / 5 / 6 | Mediana | Guadagno | Con lo scambio 2.700 |
| --- | --- | --- | --- | --- |
| `time2-3-0.005` | 2.029 / 2.070 / 2.047 | 2.047 | **+1,3%** (0,8 / 1,3 / 1,7) | 2.082 / 2.152 / 2.156 |
| `words-1-0.03` | 2.046 / 2.097 / 2.082 | 2.082 | | 2.142 / 2.166 / 2.162 |

Serviva il 2% anche qui: **non passa.** `time2-3-0.005` è però più veloce su tutti e sei i semi, da 0,8% a 2,3%.

## Senza corsia, 324 e 330 core, scambio 1.919 cicli
MISURATO. Per ogni seme il più corto fra 324 core (18x18) e 330 (22x15).

| Divisione | Semi 1 / 2 / 3 | Semi 4 / 5 / 6 | Guadagno su `words-1` |
| --- | --- | --- | --- |
| *`words-1-0.03`* | 2.414 / 2.228 / 2.217 | 2.304 / 2.218 / 2.423 | |
| `time2-3-0.005` | 2.282 / 2.269 / 2.268 | 2.270 / 2.459 / 2.538 | -1,8% e -4,5% |
| `time2-2-0.005` | 2.332 / 2.301 / 2.302 | 2.300 / 2.438 / non fatto | -3,2% sui semi 1-3 |

- **Senza corsia `words-1` resta la migliore.** Il peso `time2` è stato misurato con la corsia: senza, una FPGA resta sempre più lenta delle altre (la 7 di `time2-3-0.005` con 330 core: 2.248-2.531 cicli).
- **Quanto pesa il seme:** `words-1` va da 2.217 a 2.423 cicli, il 9%. Con la corsia, da 2.046 a 2.097: il 2,5%. Il programma più corto senza corsia resta il seme 3 con 330 core, 2.217 cicli (5,65 volte Verilator a 250 MHz).

## Che cosa si è capito
1. **Il calcolo si riesce a pareggiare.** Con `words-1` la FPGA più lenta fa 2.042-2.080 cicli, con `time2-3-0.005` 1.998-2.051.
2. **Con le FPGA pari decide la fortuna del seme.** Una FPGA cambia di decine di cicli da un seme all'altro. Con `words-1` la più lenta è sempre la stessa (la 1); con `time2-3-0.005` cambia da un seme all'altro. Con 8 FPGA pari ne basta una sfortunata, e con un seme solo una sfortunata c'è quasi sempre.
3. **Lo scambio può riprendersi il guadagno.** Con `words-1` aggiunge da 4 a 17 cicli alla FPGA più lenta, con le `time` da 8 a 98: `time-4-0.005` ha la FPGA più lenta migliore di `words-1`, ma alla fine è peggio.
4. **Con lo scambio lento (2.700 cicli)** `time2-3-0.005` guadagna l'1,7% sui semi 1-3 e lo 0,7% sui semi 4-6; `time-3-0.01` e `time-4-0.005` perdono il 10-12%.
5. **Che cosa decide quanti cicli aggiunge lo scambio non lo so ancora.** Non è il numero di parole: `time-3-0.01` ne scambia meno di tutte (2.607) e paga fino a 98 cicli, `time2-2-0.005` ne scambia 3.003 e ne paga 7 e 25.

## Come arrivare al 2%: il seme migliore per ogni FPGA
`PIANO.md` §5, regola scritta prima di lanciare. Il compilatore sa già provare più semi e tenere, per ogni FPGA, quello con il calcolo più corto. A una divisione pari serve molto, a `words-1` poco. Dai semi 1-6 la stima della FPGA più lenta era 1.979 cicli per `time2-3-0.005` e 2.042 per `words-1`.
MISURATO, con la corsia. Ogni programma tiene per ogni FPGA il migliore di sei semi.

| Semi provati per ogni FPGA | `words-1-0.03` | `time2-3-0.005` | Guadagno | FPGA più lenta | Cicli in più per lo scambio | Con lo scambio 2.700 |
| --- | --- | --- | --- | --- | --- | --- |
| 7-12, mai visti | 2.064 | **1.999** | **+3,2%** | 2.055 e 1.985 | 9 e 14 | 2.109 e 2.109 |
| 1-6 | 2.046 | 2.028 | +0,9% | 2.042 e 1.979 | 4 e 49 | 2.148 e 2.148 |

Serviva il 2% in tutte e due: **non passa.** La stima del calcolo era giusta al ciclo (1.979 e 2.042), e il calcolo da solo guadagna il 3,2% e il 3,5%. Sui semi 1-6 se ne riprende una parte lo scambio: 49 cicli.

**Il passo che manca:** il compilatore sceglie il seme di ogni FPGA guardando solo il calcolo, non quanto costerà lo scambio. Con pochi cicli di scambio, come nell'altra sestina, il guadagno è sopra il 3%. Si può provare a far scegliere al compilatore i semi guardando anche lo scambio, o a fargli fare più programmi interi e tenere il più corto. Quanto renda **non l'ho verificato**, e serve toccare `compile_multi.py`. Con lo scambio lento (2.700) il guadagno sparisce: conviene farlo solo se su F2 lo scambio resta vicino a 1.919.

## Come si rifà
`lab/rtl-fpga/more-splits/`: `pool.py` fa le divisioni, `choose.py` le stima, `lr10.sh` ne compila una e la confronta con il chip, `table.py` legge i risultati e applica le regole. `python3 table.py results/runs.txt` ridà tutti i numeri (`results/table.txt`); quelli di `even-1-0.03` sono in `results/not-compared.txt`.

