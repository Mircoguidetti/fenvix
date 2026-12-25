NON PULITO: 0 critici, 3 alti, 0 medi, 1 basso

# Revisore esterno, giro 10 (25/12/2026, commit df7d2181)

Domanda: ci sono errori seri e provati? I comandi AWS possono perdere soldi o dati? La ripetizione può dare per buona una FPGA vera sbagliata, o fermarne una giusta?

**In breve:** nei comandi AWS non ho trovato errori. Nella ripetizione tre guasti realistici del circuito passano tutti e 8 i programmi, con ogni FPGA a turno al posto della vera, e non sono in `not_shown.txt`. Li ho messi con lo strumento del lavoro stesso (`tests/circuit_faults.py`, in una copia): il suo verdetto è **UNDECLARED** per tutti e tre, cioè la prova larga fallirebbe se fossero nella lista.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo:**
- 6 guasti nuovi nel circuito: 3 visti (crediti 9-16 di una testata persi in arrivo, credito 16 perso in arrivo, crediti 9-16 persi in partenza: 16 prove su 16 con `many 0 8`), 3 non visti (sotto);
- `run_tests.py --quick lint platform`: tutto a posto, 14 casi della piattaforma, costo 50,84 € in due modi;
- 8 prove di `aws/tests/test_aws.py` (accensione e raccolta, risultati non persi, cose di altri, AFI rifatta, tetto, ruolo stretto, corsa viva, freni): 0 fallite.

**Verificato, leggendo:** tutti i file di `aws/`, `replay.c`, `peers.c`, `mixed_platform.c`, `fnxs_host.h`, i tre moduli dello scambio, passo, raccolta e consegna del core, `not_shown.txt`, contratto, incarico, piano e risultati.

**NON verificato:** AWS vero e FPGA vera; le prove lunghe (`--sweep`, i 216 guasti, le 112 rotture nel nostro codice), che girano su GitHub; i gruppi `peers` e `replay` interi; le pagine grandi vere. Non ho letto gli altri rapporti in `gstack/`.

## ALTO 1. La posizione nell'anello non va mai oltre circa 7.400 su 16.777.216: un contatore corto passa
**Cosa succede.** `pos` ha 24 bit (contratto §2) e non riparte fra un giro e l'altro. La prova delle misure (`WANTED`) non la guarda, e i documenti chiedono di fare il giro solo al numero di corsa. Righe dell'anello più usato, contate dalle registrazioni (senza i messaggi di soli crediti):

| Programma | in un giro | in 18 giri |
| --- | --- | --- |
| long 0 2 | 408 | 7.344 (il massimo) |
| many 0 8 | 320 | 5.760 |
| gli altri sei | 16-180 | 288-3.240 |

**Prova.** In `fnxs_send.sv`, `tail[t_p] <= tail[t_p] + 24'(t_lines);` diventa `tail[t_p] <= {8'd0, 16'(tail[t_p] + 24'(t_lines))};` (posizione a 16 bit):
```
UNDECLARED x16 send pos | early 0 2: harmless; dense 22 2: harmless; dense 32 3: harmless; dense 2 3: harmless;
  dense 4 8: harmless; long 0 2: harmless; many 0 8: harmless; dense 14 8: harmless
```
Lo stesso guasto con `long 0 2` e 200 giri di fila invece di 18:
```
x16 send pos   (156, 'round 156 (run 147), replay: nothing moves: FPGA 1 waits for 1 of 1 lots of Vcycle 1; ...')
right circuit  (200, '')
```
Quindi 156 giri giusti e poi lo scambio è fermo per sempre. Ho provato solo i 16 bit; dai conti qui sopra vale per ogni errore che nasce oltre quelle posizioni, compreso il giro dei 24 bit.

**Quanto pesa.** Una corsa di 20 ore con una sola registrazione probabilmente ci arriva. La procedura scritta in `RISULTATI.md` §5 ("almeno 18 giri ogni volta") no, e non lo dice. È lo stesso tipo di buco già chiuso per il numero di corsa. Il giro di `pos` è provato solo nel banco 1, sul circuito simulato giusto.

**Correzione proposta.** Partire vicino al giro: `POS0` è già un parametro del modulo, e `pos0` c'è in `peers` e in `fnxs_host` (il banco 1 fa già così). Sulla FPGA vera non si può scegliere la posizione di partenza: scrivere quante righe servono (16,8 milioni per verso) e far dire a `replay_many`, o al programma della corsa, se ci è arrivato. Aggiungere `pos` a `WANTED` e il guasto alla lista `OURS`.

## ALTO 2. Il numero del Vcycle (`k`, 32 bit) non supera mai 69, nemmeno in 20 ore: un `k` a 8 bit è dato per buono
**Cosa succede.** Ogni giro ricarica i core e riparte da k = 0. Il k più alto delle 8 registrazioni è 69 (`early`). Ripetere di più non aiuta: a differenza dell'ALTO 1, nessuna durata lo fa vedere.

**Prova.** In `fnx4_raccolta.sv`, `tx_k <= ft[LB+HB +: 32]` diventa `tx_k <= {24'd0, ft[LB+HB +: 8]}`:
```
UNDECLARED x8 k sent | early 0 2: harmless; dense 22 2: harmless; ... (tutti e 8) ... dense 14 8: harmless
```
Lo stesso guasto con `early` da 300 Vcycle invece di 70:
```
ripetizione, FPGA 0 vera:        (0, 'round 0 (run 1), replay: lot 0 for FPGA 1, Vcycle 0: arrived twice')
circuito giusto, 300 Vcycle:     (2, '')
tutte le FPGA simulate, 300:     WRONG cycle 12104074: machine stuck
```
Quindi la macchina intera si blocca dopo 256 Vcycle, e la ripetizione certifica quella FPGA.

**Che cosa è dichiarato.** `RISULTATI.md` §5 dice che non si vede "un errore che nasce solo dopo milioni di cicli diversi": qui bastano 256 Vcycle. La tabella delle misure dice 70 Vcycle, "più di un contatore a 6 bit", ma non che da 7 bit in su niente è provato. In `not_shown.txt` il gruppo [too big] parla di corse oltre 65.536 Vcycle.

**Correzione proposta.** Basta poco: `VCYCLES['early'] = 300` funziona già (prova qui sopra) e copre 8 bit. Per coprire tutti i 32 bit, far partire la registrazione da un j vicino a un giro (il registro di j si scrive da fermi) e togliere la base dai numeri di `replay.c`, che oggi vuole k da 0. Quello che resta fuori va scritto con il numero vero.

## ALTO 3. Nessuna finta manda mai un messaggio di soli crediti sbagliato: una FPGA che non ne controlla il CRC passa
**Cosa succede.** Il contratto (§4, regola 3) vuole il CRC controllato su ogni messaggio. In `replay.c` il messaggio sbagliato dei giri di prova parte solo da `send_some`, cioè è sempre un lotto. Nel ricevitore i messaggi di soli crediti hanno un ramo loro (`verify <= k_n == 0`), quindi il guasto è naturale; la lista ha già il gemello dalla parte di chi manda ("CRC of the messages of credits alone").

**Prova.** In `fnxs_receive.sv`, `crc_advance(m_s) == m_u;` diventa `(m_n == 0 || crc_advance(m_s) == m_u);`:
```
UNDECLARED xcrc credits only | early 0 2: harmless; dense 22 2: harmless; ... (tutti e 8) ... dense 14 8: harmless
```
Che fa danni lo dice il banco dello scambio (`scambio-pcim/bench`, famiglia `reorder`, `t.pieces=1`: una riga si vede a pezzi di 8 byte, cosa che il contratto §7 dice di non poter escludere):
```
circuito giusto:  reorder 1-40: 40 runs, 0 wrong
con il guasto:    reorder 1-40: 40 runs, 33 wrong      (per esempio "cycle 8691: unknown credit at 1")
```
Un credito inventato fa partire una copia di troppo, o si perde e la macchina si blocca.

**Correzione proposta.** In alcuni dei giri di prova rovinare un messaggio di soli crediti: la finta che racconta il messaggio sbagliato arma `fault` quando `peers_flush` manda i crediti rimasti, non quando manda il lotto numero `wrong_at`. `spoil` accetta già messaggi di una riga sola. Poi aggiungere il guasto a `OURS`.

## BASSO 1. Due motivi in `not_shown.txt` sono sbagliati
Sotto [halfway] ("agisce solo se si ferma con qualcosa in viaggio") ci sono:
- `core, ingressi fermi aspettati`: tocca solo `(e_ingresso && fermi)`, cioè il modo "ingressi fermi". `replay_bench.cpp` r. 92 scrive sempre 0 in quel registro (`G_STILL`) e il registratore scrive `still_inputs` = 0. Il motivo vero: **quel modo non è mai provato dalla ripetizione**;
- `core, parola della fermata non tenuta`: cambia solo il registro 11, che l'host legge. Il motivo vero: **la ripetizione non legge mai quel registro**.

**Correzione proposta.** Un gruppo a parte, "la ripetizione non usa o non guarda", e il modo "ingressi fermi" fra i limiti di `RISULTATI.md` §5.

## Che cosa ho cercato e non è un errore
- **Comandi AWS:** doppia accensione dopo una risposta persa (stesso gettone, stessa macchina), macchina senza allarme (la rimette `collect.sh`), corsa viva terminata per sbaglio, risultati o sintesi cancellati prima di essere presi, deposito o ruolo di altri. Il codice regge a tutti e le 8 prove eseguite lo confermano.
- **FPGA giusta fermata:** nelle mie prove non è successo (200 giri di fila con `long`, 2 giri con 300 Vcycle).
- **Memoria lasciata mentre la vera è accesa:** `mx_close` spegne prima la vera, e i file delle pagine restano.
