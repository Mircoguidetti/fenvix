# Ritardi permessi e corsia nel compilatore, per 8 FPGA: risultati (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €.
Etichette: MISURATO, STIMATO, RIPORTATO.

**Risposta: @RISPOSTA@**

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO):**
- il compilatore scrive il programma **intero** di lr10 per 8 FPGA, con e senza corsia, dentro i limiti del caricatore; ogni valore è seguito per nome dal controllo del programma;
- i programmi danno gli stessi valori del chip di partenza, ciclo per ciclo, da stati a caso: 172.243 registri e 9.773 memorie, per 100 cicli qui e 30 su ogni macchina di GitHub;
- quando lo scambio dura quanto detto al compilatore il motore non fa pause: provato nell'interprete su migliaia di chip piccoli, e senza corsia anche sul circuito vero del core v4 in Verilator (200 casi).

**NON verificato:**
- **il clock.** 250 MHz è un'ipotesi; 229,9 MHz viene da una sintesi di prova con 64 core. Un'FPGA con 306 core e la corsia, o con 324, non è mai stata sintetizzata;
- **il circuito della corsia per 8 FPGA** (lavoro C7): non esiste ancora. I programmi con la corsia girano nell'interprete, non su un circuito;
- **lo scambio vero fra 8 FPGA:** 1.919 cicli è una stima (RIPORTATO, `../../../lab/rtl-fpga/lavori-lanciabili/road/road_numbers.csv`). Per questo c'è anche la prova con 2.700;
- un banco di prova che risponde a ogni ciclo: lì il ciclo è molto più lungo (`cycles_reactive` nel rapporto). lr10 non ne ha bisogno, il suo programma sta nella memoria del chip.

## 1. I numeri
Quante volte Verilator = clock ÷ (cicli × 19,96 kHz). 19,96 kHz è MISURATO (`../verilator-lr10/RISULTATI-MISURA.md`), i cicli sono MISURATI, il clock è STIMATO. Per 5,5 volte a 250 MHz servono 2.277 cicli o meno.

@TABELLA@

## 2. La prova con le regole scritte prima
Regole e soglie: `gstack/03-plan-eng-review-prova-lr10.md`. 4 divisioni del chip fra le FPGA, 3 semi, macchine gratuite di GitHub. Conti: `lab/rtl-fpga/multi-fpga/github/table.py`.

@PROVA@

## 3. Che cosa è cambiato nel compilatore
- **Prima:** le parole fra le FPGA dovevano arrivare all'inizio del ciclo, quindi ogni ciclo pagava lo scambio per intero. Lo stesso programma, senza ritardi permessi: 3.055 cicli (MISURATO, `words-1` seme 3 con la corsia).
- **Adesso** ogni parola ha una scadenza sua, fra il primo momento in cui può arrivare e l'ultimo utile (`PIANO.md` §3.4): 2.069 cicli, contro 2.059 di solo calcolo. Lo scambio è quasi tutto nascosto.
- **La corsia** (idea B) è scritta nel programma per 8 FPGA, parole che arrivano e partono comprese.

## 4. Prove
| Prova | Esito |
| --- | --- |
| M1, M2: circuiti a caso su 1-8 FPGA contro l'interprete del chip, e zero pause | 2.000, 0 sbagliati |
| M3: programmi rovinati apposta | 400, 0 sfuggiti |
| M4: sul circuito vero del core v4, senza corsia | 200, 0 sbagliati |
| Regole (scadenze contro tutte le risposte possibili, lunghezze note, tabella) | 3.000, 0 sbagliati |
| Stesso programma del compilatore a una FPGA; cartella di lavoro | 300 e 2, 0 sbagliati |
| M5: lr10 intero contro il chip | uguale, per ogni programma del §1 e del §2 |
| M6: guasti messi apposta nel codice | 87 su 87 visti |

Cinque revisori esterni sul codice, ognuno nuovo: 1 critico e 11 alti in tutto, corretti (`gstack/02b`-`02f`). Dopo il secondo giro nessuno ha trovato un programma sbagliato.

## 5. Quanto manca davvero
1. **Il clock con tutti i core.** È il dubbio più grande: tutti i numeri "volte Verilator" sono in proporzione diretta al clock. Lo toglie una sintesi, che costa e che non ho avviato.
2. **Il circuito della corsia**, solo se si decide di usarla: @CORSIA@
3. **Lo scambio vero fra 8 FPGA:** serve una macchina con 8 FPGA.
