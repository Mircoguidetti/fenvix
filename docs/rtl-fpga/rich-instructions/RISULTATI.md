# Istruzioni più ricche, prova del guadagno: risultati (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €.

**Esito: 10,2%, sopra l'8% della regola. Si propone il lavoro intero.** Con la corsia il ciclo di lr10 su 8 FPGA si accorcia del 12,0 / 10,2 / 10,1% (tre semi, mediana 10,2%), e la stima del clock non perde niente. Per il 5,5× basterebbero circa 204 MHz invece di 227. Il rischio più grosso è lo spazio sulla FPGA (§4). Il 26/12 alle 15:17 Mirco ha detto sì a condizioni: prima si conta se i core nuovi ci stanno nella FPGA (`SPAZIO.md`), poi decide gstack; solo allora modello e compilatore. Il circuito viene dopo.
**Una parte piccola del guadagno non ha bisogno di istruzioni nuove:** con quelle di oggi un compilatore migliore toglie almeno l'1,5-2,6% dei cicli. Contro quel compilatore le istruzioni nuove danno ancora l'8,8% (mediana); contro uno più bravo ancora, che non è stato misurato in cicli, darebbero meno, e possono scendere sotto l'8% (§2). La regola, scritta prima, confronta con il compilatore di oggi: non è cambiata.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (misurato qui):** i cicli di lr10 su 8 FPGA con le istruzioni nuove (compilatore vero, tranne il file finale del programma); lo stesso strumento, con le istruzioni di oggi, rifà esattamente i cicli già misurati (2.064 con la corsia e 2.239 senza); ogni valore del programma nuovo di lr10 è uguale a quello di oggi (`results/same-values.txt`); il core e la corsia modificati calcolano giusto in Verilator (`results/circuit-test.txt`).
- **STIMATO:** il clock. È Yosys, non Vivado: serve a confrontare due circuiti, non a promettere MHz. Anche lo spazio (LUT) è di Yosys.
- **NON verificato:** il clock vero con la FPGA piena; il clock con il circuito vero della corsia, finito dall'altro account mentre si misurava (qui si è usato `corsia-calendario/registri/corsia.v`); il circuito nel motore vero e il caricatore dell'host in C, che non esistono ancora.
- **Fatto dopo, in altri fogli:** lo spazio di 306 e 324 core (`SPAZIO.md`, STIMA: ci stanno); la codifica delle istruzioni, il file del programma e il confronto ciclo per ciclo di lr10 con il chip (`MODELLO-E-COMPILATORE.md`).

## 1. Che cosa cambia nell'istruzione
Oggi spostare o tagliare dei bit è un'istruzione a sé. Con le nuove, un'istruzione può farlo da sola su una delle sue sorgenti, e un MUX può guardare un bit qualsiasi della condizione. Su lr10 le istruzioni da eseguire scendono del 14-15% su ogni FPGA (per esempio FPGA 3: da 454.977 a 388.873, costanti comprese).

## 2. Cicli
`words-1`, scambio di 1.919 cicli, 5 stadi, tre livelli, memoria in 1 core su 4. I numeri di oggi sono quelli già misurati (`lab/rtl-fpga/multi-fpga/github/results/run2-86c3a8fd2.txt`).

| | Seme 1 | Seme 2 | Seme 3 | Mediana | Clock perso: foglio / severa | **Resta** |
| --- | --- | --- | --- | --- | --- | --- |
| **Con la corsia, 306 core (decide)** | 2.065 → 1.817 (−12,0%) | 2.080 → 1.868 (−10,2%) | 2.064 → 1.856 (−10,1%) | −10,2% | 0 / 0 | **10,2%** |
| Con la corsia, istruzioni nuove solo nei core | 2.065 → 1.882 (−8,9%) | 2.080 → 1.906 (−8,4%) | 2.064 → 1.921 (−6,9%) | −8,4% | 0 / 0 | 8,4% |
| Senza corsia, 324 core | 2.414 → 2.202 (−8,8%) | 2.228 → 2.000 (−10,2%) | 2.239 → 1.956 (−12,6%) | −10,2% | 0 / 8,3 | 10,2%, severa 2,0% |

Il conto lo fa `table.py`; `table_again.sh` lo rifà per una strada sua e dà gli stessi numeri.

- **Perché −10% e non −14%:** le istruzioni scendono del 14,5%, ma gli altri lavori dei core scendono meno: invii −8,1% (164.051 → 150.820), copie +5,8% (43.374 → 45.893), scritture dello stato uguali (225.177). In tutto −13,2% (4.107.086 → 3.565.246, seme 3). E i core non si riempiono del tutto: nel ciclo da 1.856 il più pieno ne usa 1.718, in quello di oggi da 2.064 ne usa 1.872.
- **Serve anche nella corsia?** Aiuta: solo nei core normali si guadagna l'8,4%, anche nella corsia il 10,2%. L'8,4% è prudente: la scelta di cosa mettere nella corsia non è stata rifatta per quel caso.
- **Quanto fa il solo compilatore, con le istruzioni di oggi?** Due passi di fila si uniscono in uno quando una SLICE o uno SHL di oggi lo sa fare (`rich.joined`). Con la corsia, semi 1 / 2 / 3: 2.035 / 2.049 / 2.010 cicli, cioè −1,5 / −1,5 / −2,6%. Le istruzioni nuove, contro questi numeri: −10,7 / −8,8 / −7,7%, mediana −8,8%; messe solo nei core normali −7,0%. Questo guadagno è gratis: non tocca il circuito né il formato.
- **Quello è un minimo, non il massimo.** Il revisore esterno ha scritto un compilatore più bravo, sempre con le istruzioni di oggi. Istruzioni di lr10 da eseguire (`stronger.py`): oggi 3.667.026; `joined` −3,2%; più bravo −4,3%; istruzioni nuove −14,5%. I cicli del più bravo non sono misurati. Se facesse guadagnare altri 19 cicli al seme 2, il vantaggio delle istruzioni nuove su di lui scenderebbe al 7,98%.
- **Che cosa vuol dire per il 5,5×** (109,8 kHz: 5,5 volte i 19,96 di Verilator): cicli × 109,8 kHz. Con la corsia: 1.856 cicli → 204 MHz, contro 2.065 → 227 di oggi. CALCOLO sui cicli misurati, con lo scambio previsto di 1.919 cicli.

## 3. Clock (STIMA di Yosys, filo a 0,3 ns)
| Circuito | Oggi | Oggi con l'ALU spostata | Con il passo in più, forma migliore |
| --- | --- | --- | --- |
| Core, 5 stadi | 5,42 ns | 4,11 ns | 4,48 ns |
| Corsia, Lf 4 | 4,48 ns | 4,48 ns | 4,48 ns |

- **Il passo in più, messo prima dell'ALU nello stesso stadio, costa caro:** 7,82 ns nel core, 7,40 nella corsia. Ci sta senza perdere clock solo se l'ALU va in uno stadio che oggi è vuoto. L'attesa resta di 5 e 4 cicli.
- **Quanto si perde:** con la corsia il clock lo fa il più lento dei due circuiti. Nella lettura del foglio (oggi = i circuiti come sono) 0%; in quella severa (oggi con l'ALU già spostata) 0%, perché la corsia si ferma a 4,48 in tutti i casi. Senza corsia: 0% e 8,3%, cioè nella lettura severa resterebbe solo il 2,0%.
- **Attenzione:** l'ALU spostata si può fare anche senza istruzioni nuove. Quel guadagno di clock non è merito loro e qui non è contato.
- **Quanto è fine questa stima:** un livello di logica in più o in meno vale circa 0,4 ns, l'8%. La corsia di oggi in una prima misura, senza registri agli ingressi, dava 4,88 ns; con i registri, com'è nel circuito vero, dà 4,48 (`results/longest-path-lane-no-inputs.txt`). La lettura severa sta tutta dentro questo margine: la decide solo la sintesi vera.
- **I due stadi vuoti li vuole anche un altro lavoro.** La proposta per il core di `../clock-250/RISULTATI.md` §5 (26/12) li usa per dividere i tre percorsi più lenti: legge i registri in un ciclo da soli, calcola in quello dopo. Con quella il core è stimato a 4,48 ns con il filo da 0,3, lo stesso numero del core con il passo in più. Le due modifiche si possono fare insieme, con il passo nel ciclo della lettura, ma **nessuno le ha ancora scritte e misurate insieme**: va fatto quando si scrive il circuito.

## 4. Che cosa costa
- **Spazio (STIMA di Yosys): è il rischio più grosso.** Ogni core passa da 1.376 a 1.550 LUT di logica (+174), la corsia da circa 20.000 a 21.100-22.500. Contati nella macchina intera, a parità di cassetta (nelle LUT) e di coda (256), sono 71.600 LUT in più con 306 core e la corsia e 67.800 con 324 core: 6,9 e 6,6 punti. Dimezzare la coda da 512 a 256 ne restituisce 4,0. Il conto intero, con il circuito vero della corsia, è in `SPAZIO.md`: con le memorie di lr10 si arriva all'84,5-84,8% di LUT con la corsia e all'88,3-89,4% senza, sotto la soglia del 90%; con la corsia le Block RAM sono al 90,0%, senza margine, come oggi. L'ultima parola è della sintesi vera.
- **Programma:** l'istruzione più larga del core chiede 67 bit invece di 64. Sta nei 72 di una riga di URAM, ma cambiano file del programma, caricatore e programma host. Nella corsia il MUX usa tutti i 18 bit liberi; per la LUT ne manca uno, che si recupera scrivendo insieme inizio, larghezza e posizione.
- **Tabella delle LUT:** le 32 voci bastano solo se il compilatore rimette in ordine le sorgenti (`rich.normal`). Senza, su lr10 ne servono 38 (`lut_table.py`, `results/lut-table.txt`).

## 5. Che cosa propongo (*deciso da Claude, da rivedere*)
**Stato la sera del 26/12:** Mirco ha detto sì al lavoro intero, circuito dopo. Il punto 3 è fatto (`SPAZIO.md`: ci stanno), modello e compilatore anche (`MODELLO-E-COMPILATORE.md`).

1. **Fare il lavoro intero.** Modello e compilatore in copie dentro `rich-instructions/`; il circuito dopo che quello della corsia è su `claude/agenti`: tocca `fnx4_core.sv` e `fnx4_alu.sv`, gli stessi file. Il foglio stima 8-12 giorni per modello e compilatore; contratto e circuito non sono mai stati stimati.
2. **Dirlo a chi ha i file della corsia:** l'istruzione nuova ci sta senza perdere clock solo se l'ALU della corsia passa nello stadio che oggi è vuoto (7,40 ns dov'è adesso, 4,48 spostata).
3. **Prima di tutto contare lo spazio** di 306 core con la corsia e il passo nuovo (`SPAZIO.md`): se non ci sta, il guadagno non si può usare.
4. **Unire i passi con le istruzioni di oggi** (`rich.joined`, o meglio `stronger.py`) si può fare subito nel compilatore: è almeno l'1,5-2,6%, senza toccare il circuito.
5. **Spostare l'ALU del core nello stadio vuoto conviene comunque**, anche senza istruzioni nuove (STIMA: 5,42 → 4,11 ns nel core). È da passare a chi lavora sul clock.

## 6. Prove
| Prova | Esito |
| --- | --- |
| `measure.py`, istruzioni di oggi, lr10 | 2.064 con la corsia e 2.239 senza (seme 3): identici a quelli già misurati |
| `same_values.py`: ogni istruzione di lr10 riparte da sorgenti a caso | 8 FPGA su 8, tutti i valori giusti, per `rich` e per "solo nei core" (seme 3). Guasti messi apposta visti: 798 su 800 e 800 su 800. Fra il 5,5 e il 6,8% delle istruzioni nuove legge un passo che c'è ancora: lì la sorgente è quel passo su un valore a caso, e i guasti non ci sono messi perché spesso non cambiano niente. I riporti non passano da qui: si controlla che le istruzioni con riporto siano rimaste uguali |
| `rich.check_schedule`: ogni valore è nel core quando si legge | circa 8 milioni di letture per compilazione, 0 errori |
| `tests.py`: 194 chip piccoli a caso | `plain` uguale al compilatore di `multi-fpga` in tutti; tutti i tipi di guasto visti |
| `circuit_test.py`: core e corsia in Verilator | 26 prove su 26, compresi 16 guasti messi apposta, tutti visti |
| lotti di ricezione | in nessuna compilazione il ciclo si allunga per colpa loro |

Una corsa (seme 3 con la corsia) è morta a metà per memoria finita: un mio controllo ne usava troppa. È ripartita usando i piazzamenti già finiti di 4 FPGA su 8, salvati interi e riconosciuti dall'impronta del programma.
Le compilazioni di lr10 sono fatte con una copia dei programmi presa prima delle correzioni della revisione: cambiano solo i controlli (3 prove di valori invece di 12, e che cosa si stampa se una FPGA non ci sta), non i cicli. I controlli più forti sono stati rifatti dopo, sui programmi usciti da quelle compilazioni.

## 7. Come si rifà
`lab/rtl-fpga/rich-instructions/`: `measure.py` (una compilazione: circa 37 minuti con 2 processi e 8 GB), `longest_path.py`, `table.py results/longest-path.txt results/lr10-*.txt`. Il chip e la divisione sono quelli del foglio (impronte 219896a3 e bfb3fb4a).

## 8. Revisioni
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| piano | due revisori esterni nuovi | §8 di `PIANO.md`: il secondo pulito |
| programmi | gstack `review`, specialisti | 0 critici; rilievi informativi, corretti e riprovati |
| programmi nuovi e questo foglio, caso con la corsia | gstack `review`, tutti gli specialisti | 0 critici, 7 informativi, tutti corretti: il clock di "solo nei core" usava una corsia che quel caso non ha; i riporti non erano controllati; quattro frasi più forti dei dati; `table_again.sh` accettava un seme mancante |
| gli stessi, primo giro del revisore esterno | revisore esterno nuovo | **pulito**: 0 critici, 0 alti, 1 medio, 1 basso. Il medio: una parte del guadagno non viene dalle istruzioni nuove; adesso è misurata (§2). Il basso: il primo ciclo della corsia non era contato; adesso c'è, e non è il limite |
| i fogli corretti e le misure in più (`joined`, `stronger.py`) | secondo revisore esterno nuovo | **pulito**: 0 critici, 0 alti, 2 medi, 1 basso, corretti |
| piano del modello e del compilatore | gstack `plan-eng-review` | 3 critici sul piano, corretti prima di scrivere il codice (`gstack/01-plan-eng-review-lavoro.md`); strada scelta: fare modello e compilatore |
| spazio, piano, correzioni | terzo revisore esterno nuovo | **pulito**: 0 critici, 0 alti, 1 medio, 1 basso, corretti. Il medio: `SPAZIO.md` contava una memoria in ogni core e non lo diceva; con quelle di lr10 lo spazio va meglio. Il basso: il costo in LUT di §4 era più piccolo di quello contato dopo |
