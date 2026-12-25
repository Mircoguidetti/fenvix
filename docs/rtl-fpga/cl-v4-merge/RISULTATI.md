# Riporto di E2 nel circuito vero, e K1: risultati (24/12/2026)

**Riporto: CHIUSO (25/12/2026). K1: IN CORSO.** Il lavoro sull'orologio (E3) aspetta che qui ci sia scritto "chiusi" per tutti e due.

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-e2.md`, testo 1. Piano: `PIANO.md`. Costo: 0 €. Nessuna macchina accesa, nessuna sintesi lanciata.
Le scelte sono "decise da Claude, da rivedere".

Parole: **CL** è la parte nostra dentro la FPGA di AWS; **top** il file più esterno; **riporto** è mettere nei file veri le modifiche provate da E2 in una cartella a parte; **URAM** e **Block RAM** sono le memorie della FPGA, grandi e piccole; **guasto** è un errore messo apposta per vedere se le prove lo trovano.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione (Verilator 5.054) e con Yosys 0.72:** le prove della tabella qui sotto. Ogni prova ha anche un errore messo apposta, che deve vedere.
- **MISURATO con programmi finti:** i comandi AWS. `aws` e Vivado sono finti, il kit di AWS e il Tcl sono veri, i nomi dei registri vengono dal circuito vero letto da Yosys.
- **NON verificabile gratis:** il clock vero con le URAM, che cosa fa Vivado con queste memorie, e se i nomi delle celle nella rete finale sono quelli attesi. Se un nome nostro non si riconosce, il rapporto lo stampa e lo conta contro la v4, quindi non passa in silenzio.

## 1. Il riporto
Le modifiche di E2 sono nelle cartelle vere: il core con programma e dati nelle URAM, il ponte con il reset dei soli core (registro 0x30), il top con lo scambio vero al posto dell'anello di prova. I comandi AWS spediscono questo circuito e non quello vecchio. Manca solo la mappa per il programma host (`fnx_cl_mappa.h`), che è del lavoro H1.

| # | Prova dell'incarico | Esito |
| --- | --- | --- |
| 1 | i quattro file veri sono quelli di E2 (commit b1b6b9a1), commenti a parte | **uguali** (`same_as_e2.py`, che si prova anche da solo su testi cambiati); `fai_ponte.py --controlla` passa |
| 2 | i 271 programmi dalla CL intera | **271 giusti, 0 sbagliati**; altri 29 non si compilano per queste misure, come in E2 |
| 2 | `prove4.py`: contro il modello, affiancato al core di prima, con la memoria a caso | 2.022 programmi più 20 fatti apposta, tre volte, **0 sbagliati** |
| 2 | ponte, registro 0x30, `rst` dei core, scambio pieno | tutte passate |
| 2 | guasti della CL (`run_faults.py`) | **183 su 183 come devono essere: 179 presi, e 4 che non cambiano niente e infatti non si vedono** (il perché di ognuno è in `run_faults.py`, `SAME`), in 8 parti su GitHub (corsa 51682277577, circuito del commit 5d21c288, che dopo non è cambiato); le stesse prove senza guasto passano. Registri in `lab/rtl-fpga/cl-v4-exchange/results/` |
| 2 | guasti del core, lista intera (`core-v4/guasti4.py`) | **179 presi su 179** |
| 2 | un guasto messo nel **file vero**, una prova alla volta | **5 guasti nei quattro file, ognuno visto da solo da ogni prova che legge quel file** (12 prove); senza guasto le 11 prove passano (`fault_in_real_file.py`, esito in `lab/rtl-fpga/cl-v4-merge/results/faults.txt`) |
| 3 | comandi AWS: `fai_aws.py --controlla`, `prova_rapporti.py`, `test_aws_finto.sh`, `test_macchina.sh`, `test_collect.py` | passano tutti. Nei file che la macchina scarica c'è lo scambio e non l'anello. Con il top, il ponte, l'involucro o il core di prima, o con un file vuoto, `lancia.sh` **si ferma prima di chiamare AWS** |
| 3 | la cartella che leggerebbe Vivado, aperta con Yosys (`prova_design.py`) | lo scambio c'è, l'anello no; 4 errori messi apposta, visti |
| 4 | `regola.py` legge le righe vecchie della sintesi pagata del 24/12 | sì; `--prova` passa e le frasi nei quattro documenti non sono cambiate |
| 5 | le prove di chi usa questi file da fuori | passano, lanciate da una copia fuori dal repository e senza cambiare i loro file: `exchange-shell/run_tests.py` (tutti i gruppi; i 271 programmi 2 volte, 0 sbagliati), i 271 programmi più 8 con l'errore apposta sui core veri di `scambio-pcim/all_tests.py real`, le prove brevi di `f2-exchange-prep/run_tests.py`, `prova_mappa` di `fase3/banco/test_cl.py` |

**Due scelte da rivedere, prese qui o nell'incarico.** La memoria nelle URAM ha nei rapporti un numero suo, fuori dal confronto con la strada B; se è lei la più lenta, `regola.py` lo scrive. Per il conto della strada B quel caso non è nella tabella: si decide con gstack prima di cambiare strada o di pagare.

### Il percorso che sembrava più lento
La prima stima dei tempi (`stima_yosys.py`) era rossa: un percorso del pezzo `passo` a 1,0529 volte quello di oggi, con il limite a 1,0526. Quel pezzo non è cambiato. MISURATO, sulla CL 2 × 2 con il filo più lento (0,4 ns):

| Circuito | Percorso di `passo` |
| --- | --- |
| nuovo | 6,97 ns, 11 livelli |
| di prima | 6,47 ns, 10 livelli |
| nuovo, con il core di prima | 6,47 ns |
| di prima, con il core nuovo | 6,97 ns |
| **nuovo, cambiando solo il numero di versione** | **6,47 ns**, 10 livelli |

Un numero in un registro che non c'entra toglie il livello in più: lo sceglie Yosys, che divide in LUT tutta la CL insieme, e non il codice. Il limite non è stato alzato. La stima adesso fa la CL quattro volte, con quattro numeri di versione diversi, e chiama lenta una classe solo se lo è in tutte:

| Numero di versione | solo v4 (limite 1,05) | scambio (limite 1,10) |
| --- | --- | --- |
| 1, quello vero | **1,0529, oltre di pochissimo** | 1,06 |
| 3 | 0,98 | **1,13, oltre** |
| 0 | 0,98 | 1,05 |
| 5 | **1,0529** | 1,06 |

Quindi nessuna classe è lenta per colpa del codice, ma il margine è poco: con questi numeri `passo` e scambio stanno sul limite, e con Vivado il percorso vero lo dice solo la sintesi. Una catena lunga scritta apposta si vede in tutte e quattro (`--prova-lenti`).

### Quanto costa (Yosys: MISURATO, per Vivado STIMATO)
Con 8 × 8 core: 164.267 LUT (12,6 % del chip), 422 Block RAM (25,1 % di quelle libere), 128 URAM (16 %). Per core: 5 Block RAM e 2 URAM, come in E2; prima erano 21 e 0.

## 2. K1
In corso: circuito e comandi sono scritti, mancano le prove lunghe e la revisione.

## 3. Revisioni
Skill gstack `review` completa, e un revisore esterno nuovo ogni volta, con solo i file e la domanda (altra istanza di Claude: Codex non è installato). Rapporti in `gstack/`. Quelle del piano sono in `PIANO.md`.

| Lavoro | Giro | Skill gstack (critici / alti / medi / bassi) | Revisore esterno | Esito |
| --- | --- | --- | --- | --- |
| Riporto | 1, `5d21c288` | 0 / 1 / 1 / 3 | 0 / 0 / 2 / 3 | non pulito per la skill, corretti tutti. L'alto: la stima dei tempi era rossa e non lo si diceva |
| Riporto | 2, `4ae1ba34` | 0 / 0 / 0 / 3 | 0 / 0 / 1 / 3 | **pulito per tutti e due**; corretti anche il medio e i bassi. Il medio: la stima dei tempi usava una CL gemella sola, e il risultato dipendeva dal numero scelto |
| Riporto | 3, `c093175a`, solo le correzioni | 0 / 0 / 0 / 1 | 0 / 0 / 0 / 1 | **pulito per tutti e due**, corretti i due bassi (una frase, e `XCL_RTL` su una cartella vuota). Due giri di fila senza niente di grave: chiuso. Le due correzioni le rilegge la revisione di K1 |
