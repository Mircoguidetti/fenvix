# Le sei divisioni scelte (26/12/2026, 09:17 UTC, prima di vedere un solo risultato)

Regola: `PIANO.md` §2.1. Fra 18 divisioni di lr10 (14 nuove, 4 già misurate), le sei con la FPGA più lenta più veloce secondo la stima di `choose.py`. STIMATO; tutto in `lab/rtl-fpga/more-splits/results/choice.txt`, impronte in `partitions.sha256`.
Peso `time`: 8 per le istruzioni dei processori, 5 per le altre. Tolleranza di KaHyPar 0,5%.

| Divisione | FPGA più lenta, stimata | Media | Peso di ciò che si scambia | Impronta |
| --- | --- | --- | --- | --- |
| `time-2-0.005` | 2.000 | 1.995 | 7.968 | `f6349b61` |
| `time-1-0.005` | 2.001 | 1.995 | 7.650 | `b31061fd` |
| `time-3-0.005` | 2.003 | 1.995 | 8.179 | `f629e474` |
| `time-4-0.005` | 2.003 | 1.995 | 7.977 | `cee1b0bb` |
| `time-6-0.005` | 2.004 | 1.995 | 7.916 | `d6383855` |
| `time-5-0.005` | 2.006 | 1.995 | 7.794 | `79a018df` |
| *`words-1-0.03`, quella di oggi* | 2.058 (misurati 2.066) | 1.995 | 7.815 | `bfb3fb4a` |

Le stesse divisioni con tolleranza 1% stanno fra 2.007 e 2.012. Fra le sei le differenze stimate non contano: decide la misura.
**Attesa:** 2.010-2.030 cicli con la corsia, cioè circa il 2-3% in meno. La soglia è il 2%: può passare o no.
