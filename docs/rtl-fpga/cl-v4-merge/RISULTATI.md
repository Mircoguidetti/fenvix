# Riporto di E2 nel circuito vero, e K1: risultati (24/12/2026)

**Riporto e K1: CHIUSI tutti e due (25/12/2026).** Il lavoro sull'orologio (E3) può partire da questi file.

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
| 2 | guasti della CL (`run_faults.py`) | **183 su 183 come devono essere: 179 presi, e 4 che non cambiano niente e infatti non si vedono** (il perché di ognuno è in `run_faults.py`, `SAME`), in 8 parti su GitHub (corsa 51682277577, circuito del commit 5d21c288, che non è cambiato fino a K1); le stesse prove senza guasto passano. Registri in `lab/rtl-fpga/cl-v4-exchange/results/` al commit 653ecef1 |
| 2 | guasti del core, lista intera (`core-v4/guasti4.py`) | **179 presi su 179** |
| 2 | un guasto messo nel **file vero**, una prova alla volta | **5 guasti nei quattro file, ognuno visto da solo da ogni prova che la lista di `fault_in_real_file.py` gli dà** (12 prove); senza guasto le 11 prove passano (`fault_in_real_file.py`, esito in `lab/rtl-fpga/cl-v4-merge/results/faults.txt` al commit 653ecef1) |
| 3 | comandi AWS: `fai_aws.py --controlla`, `prova_rapporti.py`, `test_aws_finto.sh`, `test_macchina.sh`, `test_collect.py` | passano tutti. Nei file che la macchina scarica c'è lo scambio e non l'anello. Con il top, il ponte, l'involucro o il core di prima, o con un file vuoto, `lancia.sh` **si ferma prima di chiamare AWS** |
| 3 | la cartella che leggerebbe Vivado, aperta con Yosys (`prova_design.py`) | lo scambio c'è, l'anello no; 4 errori messi apposta, visti |
| 4 | `regola.py` legge le righe nel formato vecchio, quello della sintesi pagata del 24/12 | sì, con righe scritte per la prova: il file vero non è nel repository; `--prova` passa e le frasi nei quattro documenti non sono cambiate |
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
Con 8 × 8 core: 164.267 LUT (12,6 % del chip), 422 Block RAM (25,7 % di quelle libere), 128 URAM (16 %). Per core: 5 Block RAM e 2 URAM, come in E2; prima erano 21 e 0.

## 2. K1
**La coda.** La coda degli invii (`XSEND`) di ogni core stava in una Block RAM quasi vuota: 512 posti da 16 bit. Adesso sta nelle LUT. È cambiata una riga del core: la lettura ha ancora il suo registro, quindi i tempi in cicli sono gli stessi.
**La taglia.** Core in x, core in y, parole di memoria per core e maschera delle memorie si scrivono nel comando di lancio. `lancia.sh` non ha valori di riserva: se un numero manca, è scritto male o la maschera nomina un core che non c'è, si ferma prima di chiamare AWS. La macchina li scrive in `fnx4_sizes.vh`, da cui il top prende le sue misure, e i rapporti li contano nel circuito costruito: se sono diversi da quelli chiesti è un errore, e la regola non decide. `lancia.sh` si ferma anche se i core chiesti non ci stanno: al massimo 342 core per le Block RAM, e 800 URAM.
Due cose i rapporti non le vedono, i lati (4 × 2 e 2 × 4 sono uguali) e le parole fino a 16.384: le guarda `prova_design.py --taglia`, da lanciare prima di pagare. Con 19 × 14 = 266 core è stata provata.
**La regola** (`regola.py`) vale per 64 core. Con un altro numero di core dà i clock e dice che con la tabella non si decide: vale `CONFRONTO-D4.md` §5 punto 4.

| # | Prova dell'incarico | Esito |
| --- | --- | --- |
| 3 | la cartella che leggerebbe Vivado, aperta con Yosys senza dargli parametri (`prova_design.py`) | due taglie, 4 × 2 core con 32.768 parole e 2 × 5 con 8.192: core in x e in y, parole, ed elenco dei core con memoria **sono quelli chiesti**; 12 errori messi apposta, visti. Fra questi il valore giusto nel file ma non usato dal top |
| 3 | rapporti (`prova_rapporti.py`) | core, URAM e core con memoria contati nella rete; 16 errori messi apposta, visti, compreso il numero copiato dal comando |
| 3 | comandi (`test_aws_finto.sh`, `test_macchina.sh`, `test_collect.py`) | passano tutti. 51 taglie mancanti, scritte male, impossibili o troppo grandi: si ferma ogni volta prima di chiamare AWS; 3 al limite partono (18 × 19 = 342 core parte, 7 × 49 = 343 no) |
| 4 | `regola.py --prova` | passa; le righe nel formato della sintesi del 24/12 danno le stesse frasi di prima |
| 6 | i 2.022 programmi, contro il modello | 2.022 programmi più 20 fatti apposta, **0 sbagliati**; lo stesso affiancato al core di prima di E2 e con le memorie che partono a caso: 0 sbagliati |
| 6 | il core affiancato a quello di E2, a ogni ciclo | gli stessi 2.042 programmi, 13,8 milioni di cicli, **nessuna differenza**; una coda sbagliata apposta si vede |
| 6 | guasti del core, lista intera (`guasti4.py`) | **179 presi su 179** |
| 6 | guasti della CL, 9 in più sulla coda, sulla taglia e su 32.768 parole | **192 su 192 come devono essere: 188 presi, e gli stessi 4 di prima che non cambiano niente** (8 parti su GitHub, corsa 51701565621, circuito del commit 9dc83739, che dopo non è cambiato); senza guasto le stesse prove passano |
| 6 | un guasto messo nel **file vero**, una prova alla volta | 8 guasti nei cinque file, ognuno visto da solo da ogni prova che la lista di `fault_in_real_file.py` gli dà. I nuovi: la coda sbagliata (vista da `model` e `pair-e2`), 32.768 parole che diventano 16.384 (`wide-memory`), un altro numero di core in `fnx4_sizes.vh` (`large`). Senza guasto le 14 prove passano. Esito in `cl-v4-merge/results/faults.txt` |
| 6 | Yosys, per core | **4,5 Block RAM** (erano 5) e 2 URAM; 1.380 LUT di logica invece di 1.324, e 640 LUT usate come memoria invece di 448: 248 LUT in più in tutto |
| 7 | la maschera | uguale a quella di `memory_mask.py` in 3.523 casi, rifatta da capo dalla sua regola (`memory_mask_check.py`) |
| 7 | URAM con 8 × 8 core, memoria in 1 su 4 | **80** con 16.384 parole e **96** con 32.768, come nel conto a mano (64 + 16, 64 + 32), e nei core giusti. Due errori apposta, visti |
| 7 | 32.768 parole, memoria in 2 core su 8 | 6 programmi giusti; il caricatore rifiuta quello che usa la memoria di un core che non ce l'ha |
| 8 | 256, 266 e 324 core | tabella qui sotto |

### Il percorso più lungo
MISURATO con Yosys, STIMATO per Vivado, in ns con fili da 0,2 / 0,3 / 0,4 ns (`space.py`):

| | K1 | E2 | prima di E2 |
| --- | --- | --- | --- |
| core da solo | 5,02 / 5,82 / 6,62 | 4,72 / 5,42 / 6,12 | 5,02 / 5,82 / 6,62 |
| CL 2 × 2, il migliore di quattro gemelli | 5,02 / 5,82 / 6,93 | 5,02 / 5,82 / 6,97 | 5,02 / 5,82 / 6,97 |
| CL 2 × 2, quella vera | 5,32 / 6,22 / 7,12 | 5,02 / 5,82 / 7,05 | 5,02 / 5,82 / 7,01 |

**La CL vera con K1 è 1,06 / 1,07 / 1,02 volte quella di prima, da sola oltre il 2 %.** I gemelli sono la stessa CL con un altro numero di versione: tre su quattro stanno dentro il limite, uno no. Con il core di E2 succede lo stesso, a un altro gemello (5,32 / 6,22 / 7,12), e anche con il core di prima. Quindi il livello in più non viene dalla coda. La prova giudica il migliore dei quattro: un percorso allungato dal codice sarebbe lungo in tutti.

Il core da solo è il 6-8 % più lento di quello di E2, e uguale a quello di prima di E2. Il percorso va dai registri al risultato dell'ALU (`u_rf` → `st_val`) e **non passa dalla coda**. Il livello di logica in più lo sceglie Yosys: nello stesso core di K1, con la coda nelle LUT, basta un cambio che con quel percorso non c'entra (una moltiplicazione dopo la coda, o le memorie dei dati senza `ram_style`) e il percorso torna a 4,72 / 5,42 / 6,12, come in E2.
I percorsi della coda arrivano a 1,81 / 2,41 / 3,01 ns, meno della metà del più lungo. `space.py` li controlla da soli: se crescono più del 2 % la prova fallisce. Due percorsi allungati apposta li vede. Il limite, 2 % più del circuito di prima, non è stato alzato.

### Quanto costa adesso, con 8 × 8 core
MISURATO con Yosys, STIMATO per Vivado (`stima_yosys.py`): 180.127 LUT (17,4 % di quelle libere; con il core di E2 erano 164.267), **390 Block RAM (23,7 % di quelle libere; erano 422)** e 128 URAM (16 %). Nessuna classe di percorsi è oltre il suo limite in tutte e quattro le CL gemelle.

### 256, 266 e 324 core
MISURATO con Yosys sui pezzi, STIMATO per Vivado (`cl-v4-merge/space_large.py`, esito in `cl-v4-merge/results/space_large.txt`). Le percentuali sono di quello che la shell di AWS lascia a noi: 1.034.432 LUT, 1.644 Block RAM e 800 URAM, contate da Vivado nella sintesi del 24/12 (`lavori-lanciabili/SINTESI-V4-24-12.md`, RIPORTATO).

| Core | LUT, due modi | Block RAM | URAM, memoria ovunque | URAM, memoria in 1 su 4 (16.384 / 32.768 parole) |
| --- | --- | --- | --- | --- |
| 16 × 16 = 256 | 61,6 % / 63,6 % | 1.254 = 76,3 % | 512 = 64,0 % | 320 = 40,0 % / 384 = 48,0 % |
| 19 × 14 = 266 | 67,8 % / 66,0 % | 1.299 = 79,0 % | 532 = 66,5 % | 332 = 41,5 % / 398 = 49,8 % |
| 18 × 18 = 324 | 81,3 % / 79,7 % | **1.560 = 94,9 %** | 648 = 81,0 % | 405 = 50,6 % / 486 = 60,8 % |

- **A 324 core le Block RAM sono al 94,9 %, contro il 92 % dell'incarico.** La differenza sta nella raccolta e nella consegna: Yosys ne conta 85, Vivado il 24/12 ne ha usate 32. Con quel numero si ritrova il 92 % (91,7 %). In tutti e due i casi ci stanno, ma sopra la soglia del 90 % che usiamo nelle nostre stime: che Vivado ci riesca lo dice solo la sintesi. Il limite sono le Block RAM, non le URAM né le LUT.
- **Le LUT a 324 core sono all'80-81 %, contro il 64 % della stima di prima** (`synthesis_speed.txt`). Quella non contava le LUT della coda, 248 in più per core, circa 8 punti. Altri 6 vengono da Yosys, che conta più di Vivado: per il core della sintesi del 24/12 sono 1.763 LUT contro 1.560. Il resto (1-3 punti) viene dal core con le memorie di E2, 53 LUT in più per core, e da come Yosys conta i nodi.
- **I due modi.** Il primo somma i pezzi. Il secondo prolunga la retta fra due CL intere, 3 × 3 e 5 × 5. Danno le stesse memorie, e LUT entro il 3,2 %.
- **Sono conti prolungati, non sintesi intere.** Yosys ha 4 GB e una CL di 6 × 6 non ci passa. Le rette ridanno i pezzi e le CL misurati a parte entro il 3,3 % sulle LUT, e uguali sulle memorie.
- Il conto con cui `lancia.sh` si ferma (4,5 Block RAM per core più 102) è lo stesso di questa tabella. A 342 core, il massimo che lascia partire, le Block RAM sono al 99,8 %: per il conto ci stanno, che Vivado ci riesca non è detto.

**Una possibilità, non fatta:** Rocket e lr10 hanno usato al più 85 e 60 posti dei 512 della coda (RIPORTATO). Una coda più corta costerebbe meno LUT, ma varrebbe solo per i chip provati. Il valore resta 512.

## 3. Revisioni
Skill gstack `review` completa, e un revisore esterno nuovo ogni volta, con solo i file e la domanda (altra istanza di Claude: Codex non è installato). Rapporti in `gstack/`. Quelle del piano sono in `PIANO.md`.

| Lavoro | Giro | Skill gstack (critici / alti / medi / bassi) | Revisore esterno | Esito |
| --- | --- | --- | --- | --- |
| Riporto | 1, `5d21c288` | 0 / 1 / 1 / 3 | 0 / 0 / 2 / 3 | non pulito per la skill, corretti tutti. L'alto: la stima dei tempi era rossa e non lo si diceva |
| Riporto | 2, `4ae1ba34` | 0 / 0 / 0 / 3 | 0 / 0 / 1 / 3 | **pulito per tutti e due**; corretti anche il medio e i bassi. Il medio: la stima dei tempi usava una CL gemella sola, e il risultato dipendeva dal numero scelto |
| Riporto | 3, `c093175a`, solo le correzioni | 0 / 0 / 0 / 1 | 0 / 0 / 0 / 1 | **pulito per tutti e due**, corretti i due bassi (una frase, e `XCL_RTL` su una cartella vuota). Due giri di fila senza niente di grave: chiuso. Le due correzioni le rilegge la revisione di K1 |
| K1 | 1, `3f236309` | 0 / 0 / 3 / 2 | 0 / 1 / 0 / 1 | non pulito per il revisore esterno, corretti tutti. L'alto: `lancia.sh` guardava solo le URAM, e lasciava partire una macchina a pagamento con più core di quanti ne tengono le Block RAM |
| K1 | 2, `187ee8ad` | 0 / 0 / 1 / 3 | 0 / 1 / 0 / 0 | non pulito per il revisore esterno, corretti tutti. L'alto, visto da tutti e due: con 324 core, se Vivado si ferma prima di piazzare, `regola.py` usava ancora la tabella dei 64 e poteva dire "strada B" |
| K1 | 3, `1a405848`, solo le correzioni | 0 / 0 / 0 / 2 | 0 / 0 / 1 / 3 | **pulito per tutti e due**, corretti anche il medio e i bassi. Il medio: con uno spazio in più nella riga della taglia, `regola.py` tornava alla tabella dei 64 core |
| K1 | 4, `5d2945c3`, solo le correzioni | 0 / 0 / 0 / 1 | 0 / 0 / 2 / 0 | **pulito per tutti e due**, corretti i medi e il basso. I medi: `regola.py` leggeva male anche le altre righe se una copia ne cambiava gli spazi; e nel conto delle taglie grandi una parte entrava uguale nei due modi, adesso la controllano due CL intere con la memoria in un core solo |
| K1 | 5, `9ec866d0`, correzioni e numeri | 0 / 0 / 0 / 2 | 0 / 0 / 1 / 2 | **pulito per tutti e due**, corretti il medio e i bassi. Il medio: le percentuali usavano le Block RAM libere di una stima vecchia (1.680) e non quelle contate da Vivado il 24/12 (1.644); il massimo di `lancia.sh` scende da 350 a 342 core |
| K1 | 6, `f021a7af`, solo le correzioni | 0 / 0 / 0 / 1 | 0 / 0 / 0 / 1 | **pulito per tutti e due**, corretti i due bassi (due frasi). Quattro giri di fila senza niente di grave: chiuso |
