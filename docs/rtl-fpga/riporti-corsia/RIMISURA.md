# I tre Rocket rifatti con le catene di riporto intere (23/12/2026)

**Cosa vendiamo e a chi** (`../PIANO-v4.md` r. 40-42): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.
Piano: `PIANO-RIMISURA.md`. Programma: `lab/rtl-fpga/riporti-corsia/rimisura.py`, uscite in `risultati/rimisura/`. Costo 0 €. Nessun file di altri è cambiato. È il seguito di `RISULTATI.md` §4.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** il VCPL della forma scelta (un gruppo da 8 posti, invio `isa`, banchi a 4 copie, Lf 4) con le catene di riporto intere nella corsia, su Rocket piccolo, Rocket grande e Rocket a 6 core. 0 riporti spezzati in tutti i 9 calendari.
- **NON verificato:** Lf 2 e i due gruppi da 4 con le catene intere: quei numeri restano colpiti o dubbi, e il confronto del §2 li usa così come sono. Una sola ricerca per chip, come nelle corse pubblicate: uno scarto di pochi punti percentuali non si può
  attribuire alla correzione. Il programma vero con la corsia, che non c'è ancora.

## In breve

1. **I numeri tengono.** Rocket piccolo **694** cicli invece di 674 (+3,0%), Rocket grande **783** invece di 789 (−0,8%), Rocket a 6 core **1.851**, uguale in ogni numero: quello era già a posto, B 2 compreso.
2. **Contro il compilatore di oggi** (senza corsia): **2,39×, 2,08× e 2,10×** (prima 2,46×, 2,06× e 2,10×).
3. **La scelta di Lf 4 non cambia.** Tutti e tre stanno sotto la soglia scritta prima della corsa (721, 810 e 1.914). Il motivo della scelta resta il margine di frequenza; nel calendario Lf 4 e i due gruppi da 4 sono alla pari.
4. **Nei file di altri** ci sono 13 righe o gruppi di righe con un numero nuovo e una nota da mettere in testa a due documenti (§3).

## 1. Vecchi e nuovi affiancati (MISURATO)

| Chip | | A lista | Piano B 1 | Piano B 2 | Contro oggi | Istruzioni nella corsia | Banco più pieno (su 256) | Riporti spezzati |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Rocket piccolo k 64 (oggi 1.656) | prima | 948 | 880 | 674 | 2,46× | | | 6 di 108 |
| | **dopo** | 937 | 880 | **694** | **2,39×** | 3.664 | 79 | 0 di 108 |
| Rocket grande k 128 (oggi 1.626) | prima | 1.099 | 1.020 | 789 | 2,06× | | 96 | 13 di 299 a lista e B 1; B 2 non contato |
| | **dopo** | 1.101 | 982 | **783** | **2,08×** | 4.220 | 101 | 0 di 299 |
| Rocket a 6 core k 256 (oggi 3.889) | prima | 2.279 | 1.927 | 1.851 | 2,10× | 5.371 | 109 | 0 di 2.118 |
| | **dopo** | 2.279 | 1.927 | **1.851** | **2,10×** | 5.371 | 109 | 0 di 2.118 |

Del Rocket piccolo "prima" è pubblicato solo il 674; 948 e 880 sono contati in `RISULTATI.md` §1.
Sul Rocket piccolo il calendario a lista è migliore di prima e il B 1 è uguale: i 20 cicli in più nascono nella ricerca del B 2, che parte da una divisione diversa. L'incertezza della ricerca è circa il 4% (`../corsia-calendario/registri/RISULTATI.md` §5),
quindi +3,0% e −0,8% non dicono che la correzione costa o fa guadagnare.

**Controlli su ognuno dei 9 calendari, tutti a 0 errori:** `verifica`, `verifica_banchi`, e `../corsia-lr10` `ricontrolla.py`, che rifà letture, riporti, memorie, rete e banchi partendo dalle istruzioni del chip. Secondo conto dei legami in awk
(`risultati/rimisura/conto-awk.txt`): 0 spezzati su 9. Rocket piccolo anche in Verilator: 10.219 letture e 5.129 uscite, 0 diverse. Lo stesso programma sul PicoRV32 k 16 ridà tutti i numeri pubblicati; senza la correzione, sul PicoRV32 k 4, si ferma.
Un falso allarme nella prima corsa del Rocket grande: il mio controllo contava 128 posti con memoria, il toro è 12 × 11 = 132. Corretto e corsa rifatta da capo.

## 2. Cambia la scelta di Lf 4? No

| Chip | Lf 4 nuovo | Soglia scritta prima | Contro Lf 2 a 8 posti (236,5 MHz; fra parentesi quadre 240,8, la seconda stima) | Contro due gruppi da 4 (250 MHz) |
| --- | --- | --- | --- | --- |
| Rocket piccolo | 694 (2,776 µs) | 721 | 666: alla pari, +1,5% [−0,4%] (era +4,5% [+2,6%]) | 693: alla pari, −0,1% (era +2,8%) |
| Rocket grande | 783 (3,132 µs) | 810 | 747: alla pari, +0,9% [−1,0%] (era +0,1% [−1,7%]) | 779: alla pari, −0,5% (era −1,3%) |
| Rocket a 6 core | 1.851 (7,404 µs) | 1.914 | 1.902 / 1.831: Lf 4 più veloce, +8,6% [+6,7%] / +4,6% | 1.924 / 1.840: +3,9% / −0,6% |

I µs sono STIMATI (VCPL diviso frequenza, con lo stesso programma del documento pubblicato: `frequenza.sh`, `risultati/rimisura/frequenza.txt`). Dove il segno cambia con la stima della frequenza, le due forme sono alla pari: oggi Rocket piccolo e grande. I numeri di Lf 2 e dei due gruppi sono quelli vecchi, colpiti o dubbi: la tabella dice solo che niente spinge a cambiare. La scelta si regge sulla frequenza: Lf 2 a 8 posti non regge i 250 MHz
(−0,229 ns), un gruppo da 4 li regge con 0,087 ns (MISURATO; due insieme STIMATO), Lf 4 con 0,399 ns.
**Quando rifare gli altri:** solo se con incroci e core normali nella stessa FPGA Lf 4 non regge i 250 MHz. Allora serve prima l'assegnazione per catene per i due gruppi.

## 3. Righe da correggere nei file di altri (non toccati)

Righe al commit 22287801.

**Con un numero nuovo:**

| File e riga | Oggi | Da scrivere |
| --- | --- | --- |
| `corsia-calendario/registri/RISULTATI.md` r. 50, 159 | Rocket piccolo Lf 4: 674; 10.427 e 5.212 | 694; 10.219 e 5.129 (0 diverse) |
| r. 59 | da −2,7% a +5,6%; 674, 789 | da −2,7% a +4,8%; 694, 783 |
| r. 60-62 | "migliore sul Rocket piccolo e su quello a 6 core (+4,5% e +8,6%) e alla pari sul Rocket grande (+0,1% ... −1,7%)" | "migliore sul Rocket a 6 core (+8,6%) e alla pari su Rocket piccolo e grande (+1,5% e +0,9%; con la seconda stima −0,4% e −1,0%)" |
| r. 65-66 | "+2,8% e +3,9% sul Rocket piccolo e su quello a 6 core, −1,3% sul Rocket grande" | +3,9% sul Rocket a 6 core; −0,1% e −0,5% sul Rocket piccolo e grande |
| r. 68 | 2,46×, 2,06×, 2,10× | 2,39×, 2,08×, 2,10× |
| r. 238 | 674; 1,012; 2,696; +4,5% | 694; 1,042; 2,776; +1,5% |
| r. 239 | 789; 1,056; 3,156; +0,1% | 783; 1,048; 3,132; +0,9% |
| r. 243-244 | +2,6%, −1,7%, +6,7%; "il Rocket grande è quindi alla pari" | −0,4%, −1,0%, +6,7%; "Rocket piccolo e grande sono quindi alla pari" |
| r. 249-250 | 2,8% più veloce; 1,3% più lento | alla pari (−0,1%); 0,5% più lento |
| r. 254-257 | banco 96 e 109; "al limite (1,056)"; due gruppi più veloci dell'1,3% | 101 e 109; 1,048; 0,5% |
| r. 62, 216-217, 232-233 (da dove vengono i numeri) | `vivado/risultati/frequenza.txt` e corse del 21/12, che hanno 674 e 789 | per 694 e 783: `lab/rtl-fpga/riporti-corsia/risultati/rimisura/`, con `frequenza.txt` |
| `o8-memorie/RISULTATI-O8.md` r. 228 | da 3.889 a 1.831 (Lf 2, colpito) | da 3.889 a **1.851** (Lf 4, forma scelta, 0 riporti spezzati) |
| `lr10-fnxir/RISULTATI-LR10.md` r. 199 | da 3.889 a 1.831, `registri/RISULTATI.md` r. 107 | da 3.889 a **1.851**, §5, tabella Lf 2 / Lf 4 |

**Con una nota sola, perché non rifatti e non servono a nessuna decisione aperta.** In testa ai due documenti: "I numeri con la corsia segnati in `riporti-corsia/RISULTATI.md` §2 vengono da calendari che spezzano riporti o che non sono stati contati; quelli validi della
forma scelta sono in `riporti-corsia/RIMISURA.md`" (percorso: `../riporti-corsia/` da `RISULTATO.md`, `../../riporti-corsia/` da `registri/RISULTATI.md`).

- `corsia-calendario/registri/RISULTATI.md`, numeri di Lf 2 e dei due gruppi: r. 45-50, 59-60, 64-66, 78-81, 84-85, 105-108, 112-113, 158, 238-240, 242-251.
- Stesso file, r. 164 (5.564 letture sbagliate con il riuso anticipato, Lf 4): è una prova del banco di prova sul calendario vecchio da 674, non rifatta. Il risultato, "la prova vede il riuso sbagliato", non dipende dal calendario.
- `corsia-calendario/RISULTATO.md`: r. 77-80, 83-114 (tabella), 127-130, 139-144, 156-175, 177, 180, 187, 197-198, 211-213, 238-241, 246. Qui anche le righe Lf 4 (81-82, 93-96, 103-106, 111-114) sono senza banchi: non sono la forma scelta e non le ho rifatte.
- La nota in testa copre anche i numeri non contati di 16 PicoRV32 e del Rocket a 64 core, che questo elenco non riporta riga per riga.

**Nel programma,** quando si riapre `corsia-calendario`: `con_catene` dentro `divisione_con_corsia`, e la voce "riporto" accanto a ogni `verifica` in `misura_fpga`.

## 4. Revisioni

| Giro | gstack | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1, piano | 0 / 0 / 2 / 4 | 0 / 0 / 1 / 4 | corretti tutti (`gstack/13` e `14`) |
| 2, piano | 0 / 0 / 0 / 2 | 0 / 0 / 0 / 3 | pulito per tutti e due (`gstack/15` e `16`) |
| 3, risultati | 0 / 0 / 1 / 6 | 0 / 0 / 0 / 6 | numeri confermati da tutti e due; corretti tutti i rilievi, sulle righe da correggere (`gstack/17` e `18`) |
| 4, correzioni | 0 / 0 / 0 / 3 | 0 / 0 / 0 / 3 | **pulito per tutti e due** (`gstack/19` e `20`); bassi corretti, prove automatiche rifatte |
