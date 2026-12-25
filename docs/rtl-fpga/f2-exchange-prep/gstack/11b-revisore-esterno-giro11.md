NON PULITO: 0 critici, 2 alti, 0 medi, 4 bassi

# Revisore esterno, giro 11 (25/12/2026, commit d09388dc)

Domanda: il lavoro è giusto e finito, o ha ancora errori seri e provati?

**In breve:** nei comandi AWS e nei freni non ho trovato errori. Nella ripetizione tre difetti del circuito danno valori sbagliati e passano tutti gli 11 programmi, pur restando dentro ogni misura dichiarata. Due non sono dichiarati da nessuna parte. Il terzo è in `not_shown.txt` con un motivo falso.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, eseguendo (su una copia, in `/tmp/f2x/r11-ext`; AWS solo finto):**
- `run_tests.py --quick lint platform peers`: tutto a posto (14 casi della piattaforma, 20 corse a caso e 20 casi di guasti del modulo vero con le finte);
- le 25 prove dei comandi AWS, una alla volta: tutte passano; una si è interrotta una volta per un errore del programma di prova (B4);
- il costo: 45,36 / 48,00 / 50,84 €, uguale nei due modi;
- della ripetizione: `matrix stop 0 2`, `matrix dense 3 3`, `broken early 2 18`: a posto;
- 3 difetti con lo strumento del lavoro (`circuit_faults.py`: 11 programmi, ogni FPGA a turno, poi la macchina intera), più 3 programmi miei, ognuno anche sul circuito giusto;
- quanto riempiono le memorie del circuito gli 11 programmi;
- i conti scritti: 114 difetti, 25 prove, 15 programmi, 18 modi, 219 = 207 + 12.

**Letto, senza eseguire:** contratto, `replay.c`, `peers.c`, `mixed_platform.c`, tutti i comandi di `aws/`, il workflow, `PIANO.md`, `RISULTATI.md`, `not_shown.txt` con i cinque moduli del circuito.

**NON verificato:** le prove lunghe (`--sweep`, i 114 difetti, i 219 difetti) e quelle su GitHub; `far`, fermata dal mio limite di 250 secondi; le pagine grandi vere; AWS vero; se le 4 copie della tabella sono davvero in viaggio insieme (`sizes` scrive il massimo ammesso dal programma, non un conteggio).

## ALTO 1. Le memorie delle righe non sono mai piene oltre 114 e 192 righe su 1.024, e non è scritto
Il core tiene i lotti in arrivo e in partenza in due memorie da 1.024 righe (`NRIGHE`). Il massimo che raggiungono gli 11 programmi, contato dal caricatore, è **114 righe in arrivo** (`many`) e **192 in partenza** (`steps`). La tabella del paragrafo 7 non ha questa misura, e l'elenco "Restano fuori" non la nomina.

**Prova 1, passano.** Ho aggiunto due difetti all'elenco e ho lanciato lo strumento senza cambiare altro:
```
UNDECLARED r11, 7 bits of the line in the arrival memory  | early 0 2: harmless; ... dense 14 8: harmless   (11 su 11)
UNDECLARED r11, 8 bits of the line in the outgoing memory | early 0 2: harmless; ... dense 14 8: harmless   (11 su 11)
```
Il primo è `fnx4_consegna.sv`, memoria `m` indirizzata con 7 bit; il secondo è `fnx4_raccolta.sv`, memoria `m` con 8 bit.

**Prova 2, sono difetti veri, con programmi dentro ogni misura dichiarata.** Due programmi da 2 FPGA, lotti da 33 righe, 2 copie, 12 Vcycle:

| Programma | Righe | Lotti, passi | Circuito giusto | Circuito rotto |
| --- | --- | --- | --- | --- |
| `wide.py` | 268 in arrivo | 5 in arrivo, 305 passi | 24 giri su 24 | giro 0: `state at 0x2: machine 1000, model a3ee` |
| `out.py` | 402 in partenza | 7 in partenza, 1.202 passi | 24 giri su 24 | giro 0: `lot 8 for the host, Vcycle 0, word 0: 0x28d9, the recording has 0x22d9` |

**Perché alto:** i programmi grandi ci arrivano. Con i lotti da 20 righe dichiarati per i circuiti grandi, uno da ognuna delle altre 7 FPGA e 2 copie fanno 280 righe (conto, non misurato). Una FPGA vera così verrebbe data per buona.
**Rimedio:** le righe delle due memorie fra le misure di `WANTED` (almeno 513, meglio vicino a 1.024), con un programma che ci arriva; oppure il limite scritto in chiaro.

## ALTO 2. Un difetto che dà valori sbagliati è dichiarato con un motivo falso
"exchange, `rx_pronto` ignored in the delivery" sta in `[never so full]`: "una coda, un buffer o un conto che i programmi non riempiono". Non c'entra una coda piena. In `fnxs_exchange.sv` `o_ready = rx_free && lw == lr`: va a 0 ogni volta che la FPGA manda un lotto **a sé stessa**, cioè la parola della fermata a ogni Vcycle. Se in quel ciclo stanno arrivando le righe di un lotto lungo, una riga si perde.

**Prova 1, passa.** `circuit_faults.py 'ignored in the delivery'`: `harmless (never so full)`, 11 programmi su 11.

**Prova 2, un programma dentro ogni misura lo fa vedere** (`selfstop.py`: 2 FPGA, un lotto di ingressi da 33 righe, fermata a sé stessa, 100 Vcycle, periodo 200):

| FPGA vera numero 0 | Circuito giusto | Circuito rotto |
| --- | --- | --- |
| passo 1 | 24 su 24 | fermata al giro 3: `state at 0x200034: machine 1717a, model 17c61` |
| passo 200 | 24 su 24 | fermata al giro 0: `state at 0x200033: machine 28ff, model d7c2` |

**Perché alto:** gli 11 programmi non hanno mai insieme lotti lunghi e fermata a sé stessa. Un circuito così sbaglia i conti in silenzio, e chi legge il motivo crede che serva una coda piena.
**Rimedio:** aggiungere quel programma e togliere la riga da `not_shown.txt`.

## BASSO
- **B1. Altri quattro motivi falsi in `not_shown.txt`:**
  - "`rx_pronto` ignored at the output", in `[never so full]`: con il core v4 `rx_pronto` è legato a 1 (`cores_top.sv` r. 38), quindi non può agire mai;
  - "bells repeated also to who is not there", in `[wrong partner]`: agisce sempre, con meno di 8 FPGA, senza che nessun altro sbagli. Scrive all'indirizzo rimasto nei registri di chi non c'è (`scambio-pcim/results/faults.txt`: `write out of place at 0x56bca70575b4b7c7`). Il motivo vero è il limite già scritto al paragrafo 5: nessuno guarda la memoria fuori dalle nostre pagine;
  - "consegna: apre gli ingressi un periodo dopo", in `[a coincidence]`: allunga solo i tempi. La lista del core lo prende contando le pause (`guasti.txt` r. 110), non per un valore;
  - "false error 6: who went ahead stays marked", in `[wrong partner]`, "here they are all right": nei primi 24 giri le finte mandano apposta messaggi sbagliati, e sono proprio quelli che lasciano il segno.
- **B2. `RISULTATI.md` paragrafo 3:** "i 207 delle liste già fatte per il core e per lo scambio". Le due liste ne hanno 179 + 137 = 316, come dice il paragrafo 7. I 109 lasciati fuori (79 del core: istruzioni, core e porta dell'host; 30 della parte host dello scambio) non sono nominati.
- **B3. `host/replay.h`, commento in testa:** "In nine of the first rounds a fake also sends one message that is not right yet". Dal giro 10 sono 12: lo dice la prova stessa (`platform_test.c`, `faults == 12`).
- **B4. `aws/tests/test_aws.py` r. 821 ogni tanto si interrompe da solo:** scorre `globals()` mentre le prove già partite girano in altri thread. `RuntimeError: dictionary changed size during iteration`, 2 volte su 62 con `test_aws.py limits`. Su GitHub farebbe fallire una parte con il codice buono. Rimedio: `list(globals().items())`.

## Come rifare le prove
`. /tmp/f2x/r11-ext/e.sh`, `export F2X_BUILD=<cartella nuova>`, poi in `/tmp/f2x/r11-ext`: `python3 wide.py`, `out.py`, `selfstop.py`; con il nome di un difetto come argomento usano il circuito rotto. I due difetti nuovi sono in `tree/lab/rtl-fpga/f2-exchange-prep/tests/circuit_faults.py`; i risultati lunghi in `mine1.log` e `mine2.log`.
