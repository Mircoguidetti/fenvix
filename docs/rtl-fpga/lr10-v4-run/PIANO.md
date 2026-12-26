# Piano: lr10 dal reset alla fine con i programmi nuovi (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato né di velocità del prodotto.
**Incarico:** lavoro 2 di `../lavori-lanciabili/CONTROLLO-26-12.md`. 0 €. Etichette: MISURATO, STIMATO. Le scelte sono "decise da Claude, da rivedere".

## 1. La domanda
I programmi nuovi per 8 FPGA (`../multi-fpga/RISULTATI.md`), con e senza corsia, fanno fare a lr10 le stesse cose del chip vero, dal reset alla fine? Finora ogni programma è provato da stati a caso per 30-100 cicli.

## 2. Che cosa c'è già e si usa com'è
- Il programma RISC-V che fa lavorare tutti i 97 core, 491.400 cicli confrontati, e le impronte dei 40 segnali prese dal chip pubblicato in Verilator: `lab/rtl-fpga/lr10-all-cores/results/expected.txt`. **Non si rifà la misura.**
- Il chip convertito (impronta `219896a3`), `bus_fingerprint.py`, `stimulus.h`, `check_memory.py`.
- Il compilatore `multi-fpga/`, il modello veloce `fast_multi.py`, i modelli di riferimento `modello_v4.py` e `modello_v5.py` (con i ritardi), il programma host `host-v4/` con la sua macchina `machines/model.cpp` (ritardi a caso, caricatore vero).
Nessuno di questi file cambia. Si scrive solo in `lab/rtl-fpga/lr10-v4-run/`, `docs/rtl-fpga/lr10-v4-run/` e in un file nuovo in `.github/workflows/`.

## 3. Che cosa si scrive
1. `export.py`: legge un programma con `fast_multi.Machine` (stessa decodifica) e ne scrive uno in binario.
2. `run_v4.cpp`: lo esegue in C++ con più thread, una FPGA per thread. Stesse entrate di `run_model.cpp`, stessa traccia, si salva e riparte. Si ferma se un indirizzo esce dalla memoria o se si legge una parola con una scrittura in volo. **In più scrive a ogni ciclo un'impronta di tutti i registri per nome, e ogni 100 cicli di tutte le memorie:** i due programmi, con e senza corsia, sono compilati in modi diversi e devono dare la stessa serie.
3. Gli script delle prove e il workflow.

## 4. Prove
| # | Prova | Passa se |
| --- | --- | --- |
| P1 | `run_v4` su almeno 300 chip a caso, da 1 a 8 FPGA (almeno 20 con 8), con e senza corsia, contro l'interprete del chip | uscite, registri e memorie uguali dopo ogni ciclo, per 8 cicli; stesse impronte dei registri nel programma con la corsia e in quello senza. Fermate: un indirizzo fuori e una lettura con scrittura in volo, messi apposta, fermano la corsa con il messaggio giusto. Sul chip a 6 core: corsa spezzata in 3 uguale a quella intera, 1 e 4 thread uguali |
| P2 | Chip a 6 core su 8 FPGA, programma corto intero (83.331 cicli), con e senza corsia | 0 differenze a ogni ciclo contro lo stesso Verilog e contro quello pubblicato; alla fine registri e memorie uguali a Verilator, per nome |
| P3 | **lr10 intero, con e senza corsia, sui programmi del §5** | 491.400 cicli con le impronte di `expected.txt`; memoria da 64 KiB uguale; "test finito" con valore 1 allo stesso ciclo; stessa serie di impronte dei registri nei due programmi |
| P3b | Da 2 stati di P3 con i core al lavoro, 50 cicli contro l'interprete del chip | tutti i registri e le memorie uguali, per nome, a ogni ciclo |
| P4 | Senza corsia, caricatore vero e programma host con 8 FPGA e ritardi a caso: chip a 6 core intero con 3 semi dei ritardi; lr10 dal reset per almeno 10.000 cicli, 1 seme | uscite uguali a ogni ciclo a quelle di `run_v4`; alla fine registri e memorie uguali, per nome |
| P5 | Modelli di riferimento con i ritardi, con e senza corsia, da stati della corsa: chip a 6 core almeno 500 cicli per caso, lr10 almeno 30 per caso da 2 punti con i core al lavoro. Ingressi fermi. Trasporto: `exchange_tolerated`, uno in più, uno a caso fino a 3 volte X | valori uguali a `run_v4` sempre; **0 pause** con `exchange_tolerated`, almeno una con uno in più. Sotto il minimo di cicli la prova è "non fatta" |
| P6 | Guasti sul chip a 6 core, scelti dal seme: 50 istruzioni e 20 bit di registri con un nome; su lr10 3 bit, corsa fermata alla prima differenza; una riga di impronte cambiata | ogni bit e la riga cambiata si vedono; ogni istruzione che cambia lo stato finale o le uscite cambia anche la serie di impronte. Le altre si contano e si scrivono, con quante ne vedono i soli bus |

**Regole scritte prima.** Una differenza in P3 non è un "quasi": il programma è sbagliato finché non si trova la causa. Se la corsa non finisce nel tempo di una macchina si fa a pezzi, mai più corta.

## 5. Quanto dura e dove gira
- Prima si misura la velocità su `words-1`, la divisione buona di oggi: 200 cicli con `fast_multi.py`, poi con `run_v4`. Il motore di prima faceva 128,6 cicli al secondo su lr10 (MISURATO, `lr10-all-cores/results/lr10-model.txt`): sotto 35 al secondo la corsa non sta in un lavoro di GitHub e si fa nel container.
- **I programmi di P3**, fissati adesso: la divisione scelta dal lavoro 3, scambio 1.919, 306 core con la corsia e 324 senza, il seme con meno cicli. Prima di partire si scrivono le impronte dei file del programma; P3, P3b, P4 e P5 devono avere le stesse.
- **Misurato il 26/12 su `words-1`, container con 4 CPU:** `run_v4` 51 cicli al secondo con 3 thread, quindi circa 2 ore e 40 per una corsa; `fast_multi.py` 8,0. Nei modelli con i ritardi un ciclo di lr10 costa da 2 a 3 minuti e 7,4 GB: 30 cicli per caso vogliono una macchina per ogni punto.
- **Scelti il 26/12 alle 16:36 UTC, prima della corsa:** il lavoro 3 ha tenuto `words-1` (split `bfb3fb4a…`). Con la corsia seme 4, toro 18x17, 2.046 cicli; senza corsia seme 2, toro 18x18, 2.228 cicli (`fnxp.bin` `2cb2c722…`, `.run` `aeac6b71…`). Con 330 core ci sarebbe un programma da 2.217 cicli, ma il §5 dice 324. Le impronte di quello con la corsia le scrive ogni macchina prima di partire, e devono essere le stesse su tutte.
- P4 e i bit di P6 senza corsia sono già fatti su questo stesso programma nel container (`results/words-1-first-none.txt`).
- GitHub, al massimo 3 macchine finché il lavoro 3 ne usa 9 (accordo fra i due thread). Ogni macchina si scarica il chip, che non ha licenza, e lo ricompila: escono solo numeri e impronte. Lo stato salvato non si pubblica: P3b, P4 e P5 girano dove c'è il programma, e per avere lo stato rifanno con `run_v4` il tratto fino alla finestra, controllando che l'impronta dei registri sia quella di P3 a quel ciclo.
- **La corsa P3 parte solo con la divisione scelta dal lavoro 3.** Prima si fa una corsa di prova con `words-1`.

## 6. Che cosa resta fuori, o provato meno
- FPGA vera, clock, velocità dello scambio vero. Il programma con la corsia non passa dal programma host: accetta solo il formato 4.
- **Su lr10 i registri interni non sono confrontati con Verilator uno per uno:** solo i bus a ogni ciclo e la memoria alla fine. I due programmi hanno in comune la prima metà del compilatore, quindi serie uguali non bastano: per questo c'è P3b. Il confronto per nome con Verilator c'è sul chip a 6 core.
- Che cosa resta di `../compilatore-v4/PASSAGGIO.md` §5 si scrive nei risultati, punto per punto.

## 7. Revisioni
gstack (`plan-eng-review` sul piano, `review` su codice e risultati) e ogni volta un revisore esterno nuovo, finché è pulito.

| Giro | gstack | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1, piano | 0 / 3 / 6 / 2, non pulito (`gstack/01`) | 0 / 0 / 5 / 2, pulito (`gstack/01b`) | corretti tutti: regola delle pause, numeri minimi, numero dei guasti, limite sui registri, misura con `fast_multi`, stati, programma fissato |
| 1, codice | 1 / 1 / 5 / 4, non pulito (`gstack/02`) | 0 / 1 / 1 / 3, non pulito (`gstack/02b`) | corretti: `run_lr10.sh` rifiuta una corsa senza la fine del test e i file di un altro programma, confronta dopo ogni pezzo e ha un limite di tempo; provato con `test_run_lr10.sh`. Le finestre su lr10 hanno il loro script. `run_v4` rifiuta una scrittura fuori da ogni memoria |
| 2, codice | 0 / 1 / 3 / 3, non pulito (`gstack/03`) | 0 / 1 / 1 / 0, non pulito (`gstack/03b`) | l'alto è lo stesso per i due: `check_random.py` falliva su 4 circuiti giusti, perché la prova delle fermate cambiava un registro usato anche da altri. Corretti tutti. Il chip a 6 core si ripete su GitHub con il codice finale |
| 3, codice | 0 / 0 / 0 / 4, pulito (`gstack/04`) | 0 / 0 / 0 / 0, pulito (`gstack/04b`) | corretti i 4 bassi. Finestre su lr10 dai cicli 30.000 e 60.000, una macchina per ciascuna |
