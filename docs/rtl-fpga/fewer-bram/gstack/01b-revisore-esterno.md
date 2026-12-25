Rapporto del revisore così com'è arrivato (un'altra istanza di Claude, giro 1: ha ricevuto solo i file e la domanda). Che cosa si è corretto è in fondo a `../PIANO.md`.

**PULITO**: 0 critici, 0 alti, 3 medi, 3 bassi.

Il piano arriva all'obiettivo. Non ho trovato un modo in cui un circuito sbagliato arrivi alla sintesi pagata: la forma si guarda nella rete prima di pagare e di nuovo dopo. I medi vanno corretti prima di scrivere le prove.

## Medi

**M1. Il caricatore non fa quello che dice il piano (§2, ultimo punto).**
- **Il piano dice:** legge la coda dal registro 19 e rifiuta un programma "che ne vuole di più".
- **Prova:** in `carica4.py` il confronto è con il limite scritto dentro (`LIMITI`, `XF=512`), non con il picco del programma. Un programma con picco **5**, su un circuito che dichiara 256, dà: `RIFIUTATO: il core costruito ha XF = 256, il programma è fatto per 512`. Con `XF=256` passato a mano è accettato.
- **Effetto:** chi carica senza limiti (`core-v4/chip/chip4.py`, `lane-compiler/compile_lane.py`) vedrebbe rifiutato ogni programma. È la trappola scritta nell'incarico. La prova con 256 passato a mano non se ne accorge. Anche `check_batches.py` ha 512 scritto dentro (`QUEUE`).
- **Correzione:** leggere prima il registro 19 e usarlo come limite, oppure confrontarlo con il picco. Provarlo con il caricatore senza limiti passati a mano. `carica4.py` non è fra i file che l'incarico permette di cambiare: va chiesto al coordinatore.

**M2. `space.py` con la forma nuova ha il limite sbagliato (prova 6).**
- **Prova:** il limite è 4,5 Block RAM per core (`MOST`), ma la forma nuova ne usa 4. Con la cassetta nelle LUT e la coda senza `ram_style`, Yosys conta **4,5** (con 512 e con 256 posti).
- **Effetto:** il guasto già presente "no ram_style on the queue" risulta dentro i limiti, e la prova direbbe NOT PASSED su un circuito giusto. Al contrario, una cassetta tornata in Block RAM (4,5) passerebbe.
- **Correzione:** limite 4 con `CAS_LUT=1`, 4,5 con 0.

**M3. Il limite del 2 % non vede la cassetta (tabella dei rischi e prova 6).**
- **Prova (Yosys, fili da 0,2 ns):** il percorso verso la cassetta passa da 0,63 a 1,53 ns. Con una moltiplicazione messa apposta dopo la cassetta arriva a 3,48 ns. Il peggiore del core resta **5,02 / 5,82 / 6,62 ns**, identico a oggi, quindi la prova passa.
- **Effetto:** il rischio "la cassetta allunga il percorso" non ha una prova che lo veda. Il valore vero di oggi (1,53 ns) non preoccupa.
- **Correzione:** misurare a parte i percorsi della cassetta, come K1 ha fatto per la coda (`QUEUE`), con quella moltiplicazione come guasto.

## Bassi

**B1. Prova 1 con la coda da 256: così com'è scritta fallisce anche su un circuito giusto.**
- **Prova:** il piano fa eccezione solo per i puntatori e i posti. Ma `x_testa` a coda vuota legge un posto vecchio, diverso nelle due code. In simulazione, solo la logica della coda con 3.000 cicli: **180 cicli diversi a coda vuota, 0 con un valore valido**; il primo è dopo 256 invii.
- **Correzione:** confrontare `x_testa` solo quando porta un valore valido, e scriverlo nel piano. Non toglierla dal confronto.

**B2. "`CAS_LUT` perso per strada a ogni livello" (prova 5): manca chi lo vede.**
- **Prova:** `run_faults.py` lancia solo `run_tests.py`, cioè simulazioni, e il piano stesso dice che l'attributo non cambia la simulazione.
- **Correzione:** cercare questi guasti nella rete di Yosys partendo dal top (`prova_design.py`), già nella prima parte.

**B3. "AMD usa lo stesso modo" non è esatto.**
- **Prova:** in FINN (`memstream.sv`, righe 39 e 196) l'attributo è direttamente un parametro di testo. Il core in lavorazione usa un `localparam` calcolato: `CAS_LUT ? "distributed" : "block"`. Non ho prove che Vivado lo rifiuti.
- **Correzione a 0 €:** due rami `generate`, ognuno con l'attributo scritto per esteso. Così il dubbio sparisce prima di pagare.

## Controllato e giusto
- **Numeri di Yosys sul core da solo:** oggi 4,5 Block RAM; cassetta nelle LUT 4, con +258 LUT (coda 512) o +138 (coda 256). Rifatti, uguali.
- **Memoria di Vivado:** la pagina AMD dà per XCVU47P 25 GB tipici e 37 di picco, con LUT a circa il 75 %.
- **Limite di 385 core:** 4 × 385 + 102 = 1.642 su 1.644. Con +206 LUT per core (conto nella CL) le LUT sono al 101,9 %: contarle è giusto.
- **2.042 programmi:** 2.022 + 20, come in `core_alone.py`.
- **Orologio (ramo `0ezi5c`):** non cambia il core e il passaggio non usa Block RAM, quindi il "+102" resta valido. Cambia gli stessi comandi AWS: farli dopo è giusto.
- **Errori nei rapporti:** con `errori=` diverso da 0, `regola.py` di quel ramo si ferma e non decide. La forma sbagliata segue questa strada.
- **Posti usati:** i due contatori esistono e sono separati. Il ramo del compilatore riporta al più 60 posti per lr10 e 48 per Rocket nelle sue misure, sotto 200.
- **Undici prove di chiusura:** ci sono tutte, nel piano o per rimando all'incarico. L'ordine rispetta le condizioni dell'innesto.

**Non verificato:** che cosa fa Vivado davvero, le prove lunghe, la compilazione di lr10.

Fonti: [AMD, Buy Vivado](https://www.amd.com/en/products/software/adaptive-socs-and-fpgas/vivado/vivado-buy.html); FINN letto dalla copia in `/tmp/dl-finn/m.sv`.
