# Meno Block RAM per core: risultati (25/12/2026)

**Stato: @STATO@**

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-k1-sintesi.md` §2. Piano: [PIANO.md](PIANO.md). Costo: 0 €. Nessuna macchina accesa, nessuna sintesi lanciata. Le scelte sono "decise da Claude, da rivedere".

Parole: **Block RAM** e **URAM** sono le memorie piccole e grandi della FPGA, le **LUT** la sua logica, che può fare anche da memoria piccola; la **cassetta** è la memoria dove un core riceve i dati dalle altre FPGA; la **coda** è quella dei dati che manda; un **guasto** è un errore messo apposta per vedere se le prove lo trovano; **CL** è la parte nostra dentro la FPGA.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione (Verilator) e con Yosys 0.72:** le prove della tabella. Ogni prova ha anche un guasto, che deve vedere.
- **MISURATO con programmi finti:** i comandi AWS. `aws` e Vivado sono finti; il kit di AWS, il Tcl e i nomi dei registri sono veri.
- **STIMATO per Vivado:** lo spazio. Lo conta Yosys, in due modi. Per il core del 24/12 Yosys contava 1.763 LUT e Vivado 1.560.
- **NON verificabile gratis:** se Vivado mette davvero la cassetta nelle LUT (per lui è un consiglio: i rapporti la contano, e se fa altro lo dicono), il clock a 324 core, e se bastano i 64 GB del server.

## Che cosa cambia
Due scelte nuove, nel solo file delle misure (`fnx4_sizes.vh`):
| | Come prima (valori di serie) | Forma nuova |
| --- | --- | --- |
| cassetta | mezza Block RAM per core | nelle LUT |
| posti nella coda | 512 | 256 |
| Block RAM per core | 4,5 | **4** |

Il core si comporta uguale a ogni ciclo: cambia dove stanno i dati, non quando si leggono. Chi carica il programma adesso conta i posti che il programma usa e li confronta con quelli del circuito: se non bastano lo rifiuta con un messaggio.

## Spazio a 324 core (18 × 18, 32.768 parole, memoria in 1 core su 4)
| | Block RAM | LUT, primo modo | LUT, secondo modo |
| --- | --- | --- | --- |
| come prima | 94,9 % | @PRIMA@ |
| **cassetta nelle LUT, coda da 256** | **85,0 %** | **83,5 %** | **81,0 %** |
| cassetta nelle LUT, coda da 512 | 85,0 % | @LUNGA@ |

Percentuali di quello che la shell di AWS lascia libero, contato da Vivado il 24/12. Con la memoria in tutti i core la forma nuova arriva all'85,9 %. C'è dentro il passaggio fra i clock: 3.083 LUT, cioè le 2.950 di `cl-v4-clock/RISULTATI.md` più 133 usate come registri a scorrimento, che quel conto non guarda. Le LUT usate come memoria sono il 54-56 % delle 474.024 che possono farlo. URAM: 486 su 800.

## Le prove dell'incarico
| # | Prova | Esito |
| --- | --- | --- |
| 1 | core nuovo e core di K1 fianco a fianco, tutti i registri e le memorie a ogni ciclo | coda da 512: **2.042 programmi, 0 diversi**. Coda da 256: 2.042 programmi, **0 diversi, 1 rifiutato**: vuole 316 posti, contati anche da un programma a parte. Guasto, caricatore fermo a 64: visto |
| 2 | posti della coda usati dai programmi veri | @POSTI@ |
| 3 | 256 valori passano, 257 no | sì, nel caricatore e nel circuito (`places.py`). Guasto, caricatore lasciato a 512: visto |
| 4 | cassetta letta e scritta sullo stesso posto nello stesso ciclo | vale il dato vecchio: 7.947 volte su 200.000 cicli, sulla rete che esce da Yosys, più 22.215 con l'host. Guasto, vale il nuovo: visto |
| 5 | tutti i guasti del core e della CL | @GUASTI@ |
| 6 | spazio, in due modi, e percorso più lungo | spazio: qui sopra, i due modi concordano. Percorsi: @PERCORSI@ |
| 7 | comandi AWS: forma chiesta, contata e controllata | `lancia.sh` vuole `FNX_CODA` e `FNX_CASSETTA`, senza valori di riserva, e conta Block RAM e LUT secondo la forma. I rapporti contano la forma nel circuito costruito: se è diversa da quella chiesta è un errore, e `regola.py` non decide niente. 36 guasti nei rapporti e 15 nella cartella per Vivado, visti tutti |
| 8 | memoria di Vivado | i rapporti scrivono il picco che Vivado dichiara e la memoria rimasta libera. Se il sistema lo ferma perché è finita, la corsa finisce `memoria_finita`, diverso da "tempo finito" e da "non ci sta" |
| 9 | le prove 1, 3, 5, 7 con l'orologio dentro | @NOVE@ |
| 10 | comandi della prossima sintesi | @DIECI@ |
| 11 | gstack e revisore esterno | @UNDICI@ |

## Quanti posti usa davvero la coda
@CODA@

## Revisioni
| Giro | Che cosa | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | piano | gstack `plan-eng-review` ([01](gstack/01-plan-eng-review.md)) | 0 | 1 | 3 | 0 | da correggere, corretto |
| 1 | piano | revisore esterno ([01b](gstack/01b-revisore-esterno.md)) | 0 | 0 | 3 | 3 | pulito, corretti |
| 2 | piano | revisore esterno nuovo ([02](gstack/02-revisore-esterno.md)) | 0 | 0 | 1 | 3 | pulito, corretti |
| 1 | circuito e comandi | gstack `review` completo ([03](gstack/03-review-circuito-comandi.md)) | 0 | 0 | 0 | 1 | pulito, corretto |
| 1 | circuito e comandi | revisore esterno nuovo ([03b](gstack/03b-revisore-esterno.md)) | 0 | 0 | 0 | 3 | pulito, corretti |
