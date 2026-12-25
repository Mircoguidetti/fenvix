# Giro 7, revisore esterno (24/12/2026, commit cec2de21)

**NON PULITO: 0 critici, 1 alto, 1 medio, 0 bassi.** Ho letto solo i file indicati, il contratto e l'incarico, non gli altri rapporti. Prove in `/tmp/f2x/r7-ext`, su copie; AWS solo finto.

## Cosa ho verificato / cosa NON ho verificato
- **Verificato leggendo:** tutti i comandi di `aws/`, `host/`, il banco e le prove della ripetizione, il workflow, `PIANO.md`, `RISULTATI.md`. Le etichette degli altri comandi AWS del progetto hanno valori diversi: non toccano questa macchina.
- **Verificato contando:** 207 rotture (100 + 107), 101 difetti, 25 prove AWS, 14 casi della piattaforma. I numeri dei difetti `aws` nel workflow (37-82, 93-97) sono quelli giusti.
- **Verificato eseguendo:** il circuito giusto non viene fermato. Su 5 programmi (`circuit 1 2`, `circuit 5 3`, `dense 11 3`, `dense 12 2`, `dense 13 4`), ogni FPGA a turno la vera, 2 ritmi del computer: 26 prove da 20 giri, tutte 20 su 20, passando dal giro dei 16 bit della corsa.
- **NON verificato:** le 207 rotture tutte insieme, le prove lunghe di AWS, le pagine grandi vere, niente su AWS vero o su una FPGA vera.

## 1. ALTO: la ripetizione dà per buona una FPGA che copre i campanelli delle altre
**Che cosa succede.** Un campanello è una scrittura di 8 byte in una riga da 64 che è di tutti. Se la FPGA vera (o la shell di AWS) scrive tutti i 64 byte, copre i campanelli delle altre FPGA. Con 8 FPGA vere lo scambio si rompe. Con una vera e le finte non se ne accorge nessuno: ogni finta guarda solo il posto della vera (`host/peers.c`, `look`, r. 109, legge `bell_in`), e il computer legge solo gli anelli della vera. Nessuno controlla gli altri posti.

**Perché la prova delle 207 rotture non lo dice.** Questa rottura è nella lista ("the bell covers those of the others") e risulta "vista". Ma la vede l'arbitro del bus dentro la memoria simulata (`scambio-pcim/bench/memory.h`, chiamato da `bench/replay_bench.cpp` r. 52), non la ripetizione. Su una FPGA vera l'arbitro non c'è.

**Prova A, com'è adesso:** `circuit_faults.py --replayed 'exchange, the bell covers those of the others'`. Fermata sempre, in tutti e 4 i programmi, con questo motivo:
```
round 0 (run 1), replay: the board has failed | cycle 4165: bus | FPGA 0: AWADDR 0x4000300000 is not the first byte written (WSTRB ffffffffffffffff)
```
**Prova B, come su una FPGA vera:** copia di `f2-exchange-prep`, `scambio-pcim` ed `exchange-shell`; unica modifica, `Memory::bad` non fa niente (l'arbitro tace). Poi lo strumento dell'autore, `circuit_faults.py 'the bell covers'`:
```
HOLE  exchange, the bell covers those of the others
  early 0 2:  HOLE, wrong 6/6 with all the FPGAs (error of the host 1)
  dense 32 3: HOLE, wrong 6/6 with all the FPGAs (errors of the exchange 32)
  dense 22 2: HOLE, wrong 6/6 with all the FPGAs (error of the host 1)
  dense 2 3:  HOLE, wrong 6/6 with all the FPGAs (error of the host 1)
```
La ripetizione la passa in 20 prove su 20 da 18 giri (4 + 6 + 4 + 6). La macchina intera sbaglia in 24 corse su 24.

**Perché conta.** Il modulo simulato è giusto, ma la prova sulla FPGA vera serve proprio per quello che la simulazione non sa. Come la shell tratta una scrittura parziale è una di queste cose: il contratto (§7) scrive che i campanelli "devono arrivare interi" e che è un'ipotesi. Si spenderebbero circa 45 €, la prova direbbe "giusto", e il difetto uscirebbe con 8 FPGA.

**Frasi non vere nei documenti:**
- `RISULTATI.md` §5: "La prova dice se la FPGA vera [...] rispetta crediti, campanelli e testate". I campanelli no.
- `RISULTATI.md` §3 e §7, `PIANO.md` prova 7: che cosa è "visto" comprende quello che vede solo l'arbitro. Non è scritto.

**Come si sistema:**
1. In `replay_step` si controllano, nelle righe dei campanelli, i posti che la vera non deve toccare. Il valore atteso si sa: 0, oppure quello che la finta ci ripete (posizioni di partenza e sessione). Lo stesso per gli anelli che non sono della vera.
2. `circuit_faults.py` fa anche un giro con l'arbitro che tace, oppure segna a parte le rotture viste solo da lui, e il documento le elenca.

Con l'arbitro che tace ho rifatto altre 3 rotture: "bell with one line too many" è vista in tutti e 4 i programmi; "message without room in the ring" e "bells repeated also to who is not there" non sono viste, ma con quei programmi non sbaglia nemmeno la macchina intera. Le altre rotture con l'arbitro che tace non le ho provate.

## 2. MEDIO: `collect.sh` segna "scaricati" anche risultati messi in una cartella che sparisce
**Che cosa succede.** Se i risultati non stanno nella cartella personale di CloudShell (1 GB), il comando dice "scegli un'altra cartella (export FNX_FOLDER=<cartella>)" (r. 18). Poi scrive `COLLECTED` sul deposito (r. 49). Ma in CloudShell resta solo la cartella personale: il resto è "recycled after each shell session ends", e la sessione finisce dopo 20-30 minuti senza usarla ([limiti di CloudShell](https://docs.aws.amazon.com/cloudshell/latest/userguide/limits.html)). Risultati di 1-5 GB sono previsti, quindi quella è la strada che il comando stesso indica.

**Prova** (AWS finto, funzioni di `test_aws.py`): corsa finita, `collect.sh` con `FNX_FOLDER` in una cartella provvisoria, cartella cancellata come a fine sessione, poi gli stessi comandi:
```
collect.sh          == risultati 20261224-201645-5d6a: già scaricati
storage.sh delete   deposito cancellato: fnx-afi-zuqor6br2u61
                    == CANCELLATO TUTTO
```
`storage.sh delete` non avvisa e cancella l'unica copia di una corsa da 45 €. `collect.sh` non la riscarica più e non dice come fare. **Non è alto** perché serve una serie di passi: risultati grandi, sessione chiusa prima di "Download file", e poi la cancellazione. Fino a lì il file è ancora nel deposito.

**Come si sistema:** fuori dalla cartella personale non scrivere `COLLECTED` da solo, ma dire di portare il file sul proprio computer e chiedere una conferma. Aggiungere un modo per riscaricare una corsa già segnata.

## Esito
**NON PULITO.** Non ho trovato modi provati di spendere oltre il tetto o di lasciare cose accese. Il punto 1 va corretto prima di fidarsi della prova su una FPGA vera.
