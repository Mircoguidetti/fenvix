# Ritardi permessi e corsia nel compilatore, per 8 FPGA: risultati (26/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato. Spesa: 0 €.
Etichette: MISURATO, STIMATO, RIPORTATO.

**Risposta: sì, sulla carta il 5,5× è raggiunto, anche senza la corsia.** A 250 MHz lr10 intero su 8 FPGA fa **5,6 volte Verilator senza corsia** e **6,1 con la corsia**. Se lo scambio fra le FPGA fosse più lento del previsto (2.700 cicli invece di 1.919) farebbe 5,6 e 5,85. I cicli sono MISURATI su programmi veri, il clock è STIMATO: nessuna FPGA con tutti questi core è mai stata sintetizzata.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO):**
- il compilatore scrive il programma **intero** di lr10 per 8 FPGA, con e senza corsia, dentro i limiti del caricatore; ogni valore è seguito per nome dal controllo del programma;
- i programmi danno gli stessi valori del chip di partenza, ciclo per ciclo, da stati a caso: 172.243 registri e 9.773 memorie, per 30 cicli su ogni macchina di GitHub e per 100 nei programmi rifatti qui;
- quando lo scambio dura quanto detto al compilatore il motore non fa pause: provato nell'interprete su migliaia di chip piccoli, e senza corsia anche sul circuito vero del core v4 in Verilator (200 casi).

**NON verificato:**
- **il clock.** 250 MHz è un'ipotesi; 229,9 MHz viene da una sintesi di prova con 64 core. Un'FPGA con 306 core e la corsia, o con 324, non è mai stata sintetizzata;
- **il circuito della corsia per 8 FPGA** (lavoro C7): non esiste ancora. I programmi con la corsia girano nell'interprete, non su un circuito;
- **lo scambio vero fra 8 FPGA:** 1.919 cicli è una stima (RIPORTATO, `../../../lab/rtl-fpga/lavori-lanciabili/road/road_numbers.csv`). Per questo c'è anche la prova con 2.700;
- un banco di prova che risponde a ogni ciclo: lì il ciclo è molto più lungo (`cycles_reactive` nel rapporto). lr10 non ne ha bisogno, il suo programma sta nella memoria del chip.

## 1. I numeri
Quante volte Verilator = clock ÷ (cicli × 19,96 kHz). 19,96 kHz è MISURATO (`../verilator-lr10/RISULTATI-MISURA.md`), i cicli sono MISURATI, il clock è STIMATO. Per 5,5 volte a 250 MHz servono 2.277 cicli o meno.

Divisione `words-1`, quella scelta dalla prova del §2. Per ogni riga il programma più corto fra i semi provati: 6 con la corsia, 2 senza (il seme 1 @S1@). Provare più semi costa solo tempo di compilazione.

| Programma | Core per FPGA | Scambio | Cicli | A 250 MHz | A 229,9 MHz | Clock che serve per 5,5× |
| --- | --- | --- | --- | --- | --- | --- |
| senza corsia | 324 | 1.919 (previsto) | **2.228** | **5,62×** | 5,17× | 245 MHz |
| senza corsia | 324 | 2.700 (lento) | 2.236 | 5,60× | 5,15× | 246 MHz |
| con la corsia | 306 | 1.919 (previsto) | **2.046** | **6,12×** | 5,63× | 225 MHz |
| con la corsia | 306 | 2.700 (lento) | 2.142 | 5,85× | 5,38× | 235 MHz |

- Senza corsia, con 2.700, il compilatore dà il numero come **garantito** per il circuito del core v4: il suo limite prudente per lo scambio, 2.637 cicli, sta sotto 2.700. Con 1.919 il limite prudente è più alto dello scambio usato: se lo scambio vero dura di più il motore resta giusto, ma fa pause.
- Con la corsia nessun numero è garantito, perché il suo circuito non c'è ancora.
- Con 330 core invece di 324, senza corsia: 2.217 e 2.242. Nessuna differenza utile.
- **Prima di questo lavoro** la stima migliore senza corsia era di 2.890 cicli, 4,3× (`../speed-ideas/IDEE.md`), e 2.622 cicli, 4,8×, con la divisione nuova. Erano conti; questi sono programmi interi, scritti e controllati.

## 2. La prova con le regole scritte prima
Regole e soglie: `gstack/03-plan-eng-review-prova-lr10.md`. 4 divisioni del chip fra le FPGA, 3 semi, macchine gratuite di GitHub. Conti: `lab/rtl-fpga/multi-fpga/github/table.py`.

24 lavori, @N@ finiti, ogni programma uguale al chip per 30 cicli. Cicli con lo scambio previsto (1.919); senza corsia è scritto il migliore fra 324 e 330 core.

| Divisione | Con la corsia, semi 1 / 2 / 3 | Mediana | Senza corsia, semi 1 / 2 / 3 | Con la corsia, semi 4 / 5 / 6 | Mediana |
| --- | --- | --- | --- | --- | --- |
| `ops-1` (di serie) | 2.169 / @O2@ / 2.195 | @OM@ | 2.478 / 2.318 / 2.525 | 2.200 / @O5@ / 2.191 | @OC@ |
| **`words-1`** | 2.065 / 2.080 / 2.064 | **2.065** | @W1@ / 2.228 / 2.217 | 2.046 / 2.097 / 2.082 | **2.082** |
| `ops-2` | 2.163 / 2.174 / 2.159 | 2.163 | non provata | non provata | |
| `words-2` | 2.165 / 2.153 / 2.169 | 2.165 | non provata | non provata | |

- **Regola 1, la corsia: passa.** Su `ops-1` i guadagni sono 14,2% / @G2@ / 15,0%, mediana @GM@ (soglia 5%, e in tutti e tre).
- **Regola 2, la divisione nuova: passa.** Sui semi 1-3 vince `words-1`; sui semi 4-6, che non sono serviti a sceglierla, batte `ops-1` del @D@ come mediana (soglia 3%).
- **I due guadagni non si sommano per intero.** Sulla divisione nuova la corsia aggiunge meno: @GW@ sui semi 1 / 2 / 3. Senza corsia la divisione nuova è già più corta di quella di serie, quindi resta meno da togliere.
- **Con lo scambio lento (2.700)** la corsia su `words-1` aggiunge solo @GWX@: 306 core con la corsia fanno più fatica a nascondere uno scambio lungo.

**Il primo giro** (compilatore di prima, `bd0f438fd`): 24 lavori su 24, tutti uguali al chip. La corsia passava già (mediana 13,9%), ma la divisione scelta era `words-2` (mediana 2.163; `words-1` 2.199). Il compilatore nuovo toglie a `words-1` il freno dello scambio, e la scelta cambia. I due giri non sono mescolati. Dati: `lab/rtl-fpga/multi-fpga/github/results/`.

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
2. **Il circuito della corsia**, solo se si decide di usarla: 8 giorni, 0 € (STIMATO, `../PIANO-v4.md` C7). Porta da 5,6 a 6,1 volte con lo scambio previsto, da 5,6 a 5,85 con quello lento. Serve soprattutto come riserva: abbassa il clock necessario per il 5,5× da 245 a 225 MHz.
3. **Lo scambio vero fra 8 FPGA:** serve una macchina con 8 FPGA.
