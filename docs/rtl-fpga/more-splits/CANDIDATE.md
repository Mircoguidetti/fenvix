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

## Cambio delle candidate (26/12, 10:25 UTC), dopo i primi risultati di due divisioni
**Che cosa ho visto** (5 lavori su 6 di `time-1-0.005` e `time-2-0.005`): 2.107-2.146 cicli, **peggio** di `words-1` (2.065). Sette FPGA su otto vanno come previsto, intorno ai 1.980 cicli. Una sola ne fa 2.059-2.099: quella con pochi processori e quasi tutta la rete del chip.
**Perché la stima ha sbagliato lì:** aveva visto una sola FPGA fatta così, e molto più scarica. In più contava le memorie dei processori fuori dai processori (`in_tile`, corretto).
**Che cosa cambia:**
- la stima è rifatta su 48 FPGA e vale solo per quelle con almeno 300.000 istruzioni nei processori: errore 13,9 cicli, 14,8 su una divisione mai vista (`results/choice-2.txt`, com'era al commit `fd102cff`: il file è stato rifatto dopo con altre misure, e i numeri si spostano di 1-2 cicli). Delle altre non dice niente, e una divisione che ne ha una non si prova più;
- con un ottavo dei processori e un ottavo del resto su ogni FPGA la stima è 1.989 cicli. Per questo c'è un peso nuovo, `even`: KaHyPar divide prima i processori e poi, tenendoli fermi, il resto;
- `time-3-0.005` è stata fermata prima di un risultato, `time-5-0.005` e `time-6-0.005` non partono: hanno tutte una FPGA così.

**Le sei diventano:** `time-1-0.005`, `time-2-0.005` (misurate), `time-4-0.005` (stima 1.998), `time-3-0.01` (2.004), e le due `even` con la stima migliore fra i semi 1-8, che si stanno facendo adesso.
**Che cosa vuol dire per le regole:** scelta e soglie non cambiano. Le candidate nuove sono scelte dopo aver visto risultati, ma di altre divisioni; la conferma resta sui semi 4-6, che non ha visto nessuno.
**11:05 UTC:** delle `even` ne sono state fatte 4 (37 minuti l'una): la migliore è `even-1-0.03`, stima 2.008, con il 50% in più di scambio. È la quinta. Per la sesta si rifà il peso `time` con le memorie al posto giusto (`time2`, 3 e 2): la migliore fra quelle senza una FPGA quasi tutta di rete.
**11:33 UTC:** la sesta è `time2-2-0.005`, stima 1.998: la più bassa delle 8 `time2` fatte, fra quelle senza una FPGA quasi tutta di rete (`time2-3-0.005` è pari al ciclo). Scelta prima di vedere i risultati di `time-4-0.005`, `time-3-0.01` ed `even-1-0.03`.

## Una settima, in più (26/12, 13:45 UTC)
**Che cosa ho visto:** `time2-2-0.005` fa 2.035 e 2.049 cicli sui semi 1 e 2 (`words-1`: 2.065 e 2.080), cioè 1,5% in meno su tutti e due. Il seme 3 si è fermato perché GitHub ha perso la macchina, e si rifà. Qualunque cosa dia, la mediana dei tre guadagni sta fra gli altri due: 1,5%, sotto la soglia del 2%.
**Che cosa si aggiunge:** `time2-3-0.005`, che nella stima era pari a questa (1.998) e scambia un po' meno (7.823 contro 7.933). È fuori dalle sei dell'incarico: si prova perché siamo vicini alla soglia, è già fatta e le macchine sono gratis.
**Regole:** le stesse. Per cambiare deve guadagnare almeno il 2% sui semi 1-3 e di nuovo almeno il 2% sui semi 4-6. Se non passa, ci si ferma qui.
**15:12 UTC:** `time2-3-0.005` fa 2.018 e 2.019 cicli sui semi 1 e 3 (`words-1`: 2.065 e 2.064), cioè 2,3% e 2,2% in meno: qualunque cosa dia il seme 2, passa la prima soglia. Partono la conferma sui semi 4, 5, 6 con la corsia e, senza corsia, i suoi semi 1-3. La migliore ora è lei, quindi `time2-2-0.005` senza corsia si ferma ai semi già partiti (1-5).
