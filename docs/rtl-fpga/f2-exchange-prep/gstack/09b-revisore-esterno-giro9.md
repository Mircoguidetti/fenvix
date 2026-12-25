NON PULITO: 0 critici, 2 alti, 1 medio, 0 bassi

# Revisore esterno, giro 9 (commit 4bdcb24b, 25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
**Verificato, leggendo tutto e lanciando i programmi su una copia in `/tmp/f2x/r9-ext`:**
- i comandi di `aws/`, letti riga per riga con l'AWS finto accanto, più 5 prove lanciate (`test_whole_life`, `test_results_are_not_lost`, `test_launch_goes_wrong`, `test_collect_does_not_know`, `test_delete_names_everything`): 5 su 5 passano. Non ho trovato un modo provato di perdere soldi o dati, o di lasciare qualcosa acceso;
- `run_tests.py --quick lint platform peers`: tutto passa (14 casi della piattaforma, 0 falliti con 1-7 finte). I numeri "25 prove" e "111 difetti" sono quelli dei file;
- la ripetizione con il circuito giusto su tre programmi nuovi (`dense 14 8`, `dense 2 8`, tutti e due 8 FPGA e 30 Vcycle, e uno con lotti da 17 righe), ogni FPGA a turno, 18 giri: **mai fermato**. Non ho trovato una FPGA giusta fermata per sbaglio;
- 4 rotture nuove del circuito, con `circuit_faults.py` così com'è (stessi 6 programmi, 18 giri, ogni FPGA a turno, arbitro zitto).

**NON verificato:** le prove lunghe di `aws/` (`--sweep`) e le 207 rotture (girano su GitHub, regola di `review-env.md`); il gruppo `replay` intero; le pagine grandi vere; AWS e la shell veri. I rapporti in `gstack/` non li ho letti.

## ALTO 1. Il programma da 8 FPGA dura UN solo Vcycle: aspettare i lotti di 8 FPGA non è mai provato
**Dove:** `tests/circuit_faults.py`, `PROGRAMS`, `('dense', 4, 8)`. Lo stesso elenco è quello che `README.md` e `RISULTATI.md` §5 dicono di usare con la FPGA vera ("almeno le 6 registrazioni della prova larga").

**Prova 1, quanto durano le registrazioni** (`Recorded(...).done`, chiesti 30):

| Programma | Vcycle fatti | Lotti che arrivano a una FPGA (al più) | Lotti che ne partono (al più) |
| --- | --- | --- | --- |
| early 0 2 | 70 | 2 | 2 |
| dense 32 3 | 2 | 5 | 8 |
| dense 22 2 | 30 | 5 | 6 |
| dense 2 3 | 30 | 5 | 7 |
| **dense 4 8** | **1** | 13 | 17 |
| long 0 2 | 12 | 2 | 2 |

`dense 4 8` ha la maschera 0xFFFF e si ferma subito. Nel primo periodo lo stato è già nella cassetta (ISA v4 §5.2): i lotti di stato partono, ma nessuno li aspetta e nessuno li usa. I programmi che durano di più hanno 2 o 3 FPGA: al più 5 lotti in arrivo, e la FPGA vera ha solo i numeri 0, 1 e 2.

**Prova 2, una FPGA che non aspetta i lotti di stato dal numero 8 in su.** `fnx4_passo.sv`: `|| (pronti[lv] != 0)` diventa `|| (pronti[lv] != 0) || (!e_ingresso && lv >= LB'(8))`.
```
harmless r9 state lots from 8 not waited | early 0 2: harmless; dense 32 3: harmless; dense 22 2: harmless; dense 2 3: harmless; dense 4 8: harmless; long 0 2: harmless
```
La stessa rottura con un programma da 8 FPGA che dura 30 Vcycle (`dense 14 8`), macchina intera simulata:
```
R|6|6|Difference: Vcycle 2, output ('u7', 0): machine 0, model 8192
```
Quindi sbaglia i conti 6 volte su 6 e la prova larga la chiama "innocua". Con quel programma la ripetizione la vede: `dense 14 8: seen 2/16 | lot 15 for FPGA 0, Vcycle 1, word 1: 0x0000, the recording has 0x2000`.

**Prova 3, una FPGA che ignora i crediti dei lotti dal numero 8 in su** (`occupati[lv] < q_max || lv >= LB'(8)`): "harmless" con tutti e 6 i programmi. Con `dense 2 8` e `dense 22 8` la ripetizione la ferma (10/16 e 12/16: `3 copies without a credit, 2 allowed`). Qui la macchina intera non ha sbagliato in 12 corse (`dense 2 8` e `dense 14 8`, 6 ciascuno): è una violazione dei crediti, non un valore sbagliato visto.

**Perché è alto:** la prova con una FPGA serve a dire che va bene in una macchina da 8. Una rottura che fa danni proprio lì passa con tutte le registrazioni, anche per 20 ore, e nei documenti non è scritto che la registrazione da 8 FPGA dura un Vcycle.

**Correzione proposta:** al posto di `dense 4 8`, o in più, un programma da 8 FPGA che duri (`dense 14 8`: 30 Vcycle, Q = 4, fino a 13 lotti in arrivo e 18 in partenza; `dense 2 8`: 30 Vcycle, Q = 2, 14 e 18). In `replayed()` fallire se `rec.done` è sotto un minimo, come già si fa per le righe. Aggiungere le due rotture all'elenco. Scrivere nei risultati quanti Vcycle dura ogni registrazione.

## ALTO 2. Nessuna registrazione ha lotti da più di 10 righe: un numero di riga a 4 bit passa
**Dove:** `tests/record_replay.py`, `long_lots` (N = 300, quindi 10 righe).

**Rottura:** `fnx4_consegna.sv`, `HB'(i_riga)] <=` diventa `HB'(i_riga[3:0])] <=`. La riga 16 copre la riga 0. È la sorella, a 4 bit, di "riga in arrivo a 3 bit", che nell'elenco c'è già.
```
harmless r9 line on 4 bits | early 0 2: harmless; dense 32 3: harmless; dense 22 2: harmless; dense 2 3: harmless; dense 4 8: harmless; long 0 2: harmless
```
Macchina intera con lo stesso programma a 520 registri (17 righe), e sotto con quello di oggi (10 righe):
```
R|6|6|Difference: Vcycle 1, output ('o', 0): machine 12995, model 9923
R|0|6|
```
Con le 17 righe la ripetizione la vede 4 volte su 4: `lot 0 for FPGA 1, Vcycle 1, word 0: 0x13d4, the recording has 0x07d4`.

**Perché è alto:** `RISULTATI.md` stesso dice che "i circuiti grandi ne hanno da 8-20". Fra 17 e 20 righe la FPGA certificata sbaglia i conti sempre. Il limite di 10 righe non è scritto da nessuna parte nei limiti (§5).

**Correzione proposta:** `long_lots` con almeno 21 righe, meglio 33 (così si vedono anche i 5 bit). Attenzione: con i 4 core di `CONF[0]` i posti della cassetta finiscono a 128 per core, cioè 16 righe al più ("valore iniziale fuori misura" con N = 520). Io ho usato `CONF[1]` (6 core), con i registri da 110 e i cicli delle somme e degli invii spostati (500 e 700). In alternativa la stessa parola si manda in più posti. Aggiungere la rottura all'elenco, e scrivere nei limiti il numero massimo di righe provato.

## MEDIO 1. Il messaggio con CRC sbagliato cambia sempre lo stesso bit: un controllo su 8 bit passa
**Dove:** `host/peers.c`, `spoil`: `message[20] ^= 1`, cioè sempre il bit 0 del CRC; le righe del lotto non si toccano mai.

**Prova:** `fnxs_receive.sv`, il confronto `crc_advance(m_s) == m_u` ridotto agli 8 bit bassi (`((crc_advance(m_s) ^ m_u) & 32'hFF) == 0`):
```
harmless r9 crc on 8 bits | early 0 2: harmless; dense 32 3: harmless; dense 22 2: harmless; dense 2 3: harmless; dense 4 8: harmless; long 0 2: harmless
```
Quella FPGA prende per buona 1 riga vecchia su 256, non 1 su 2^32 (contratto §7: "Una riga vecchia dietro una testata nuova la ferma solo il CRC"). Non ho una corsa in cui sbaglia un valore: serve una scrittura vista a metà, che il computer simulato qui non fa. Per questo è medio.

**Correzione proposta:** cambiare a ogni giro un bit diverso, fra tutti i 32 del CRC, e in qualche giro un bit dentro le righe. Fra i 9 giri con il messaggio sbagliato solo 3 sono di CRC: far girare il bit fra byte diversi basta a vedere questa rottura.

## Come rifare le prove
- `. /tmp/f2x/r9-ext/env`; le rotture nuove sono nella copia di `tests/circuit_faults.py` in `/tmp/f2x/r9-ext/w/lab/rtl-fpga/f2-exchange-prep/`, con i nomi che cominciano per `r9`; `R9_PROGS` cambia l'elenco dei programmi.
- Le righe citate sono in `/tmp/f2x/r9-ext/run1.log` (riga a 4 bit, crediti), `run2.log`, `run3.log` (stati), `run4.log`, `run5.log`, `run6.log` (CRC), `run7.log` (circuito giusto). Le righe `R|` della macchina intera sono uscite a schermo da `circuit_faults.py --whole`.
