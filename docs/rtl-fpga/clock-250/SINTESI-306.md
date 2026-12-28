# La sintesi di lr10 con la corsia: 306 core a 5 stadi (28/12/2026)

**Pronta, non lanciata.** Si può lanciare dal commit `7519c881df55578687f848a64a2bea074b5b1c49`. Tipico **8,55 €**, massimo **17,65 €**, con IVA. La lancia Mirco, solo dopo il suo sì. Non serve altro lavoro gratis prima.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO oggi, a 0 €, con la forma esatta** (la frequenza su una macchina piccola, perché non dipende dalla taglia)**:** `lancia.sh` preso da GitHub a questo commit scarica i suoi file, accetta forma e frequenza e prepara la macchina (fermato prima di chiamare AWS); la cartella che Vivado leggerebbe ha 18 × 17 core, la corsia, 5 stadi e lo scambio vero (`prova_design.py`); il generatore fa 250 MHz (`prova_clock.py`); tutti i casi della macchina passano con il kit vero di AWS e Vivado finto (`test_macchina.sh`), e quelli dei comandi con AWS finto (`test_aws_finto.sh`).
- **LETTO oggi:** m7i.4xlarge 0,8064 $ l'ora ([Vantage](https://instances.vantage.sh/aws/ec2/m7i.4xlarge)), cambio 1,0704 del 18/12 ([Banca d'Italia](https://www.bancaditalia.it/compiti/operazioni-cambi/cambio/cambi_rif_20261218)). `costo.py` usa ancora 1,0855 e dà 8,43 e 17,40 €.
- **STIMATO:** la durata, lo spazio (Yosys: Block RAM 81%, LUT 82-84%, URAM 58%), le volte Verilator.
- **NON verificabile gratis:** il clock; se Vivado riesce a piazzare e collegare una FPGA così piena; se gli bastano 16 ore e 64 GB. Un revisore del 25/12 ha letto sul sito di AMD 37 GB di picco per questa FPGA con le LUT al 75% circa; oggi quella pagina non si apre da qui, e noi siamo sopra il 75%.
- **NON verificato:** quanto sono costate davvero le due sintesi già fatte.

## Che cosa si lancia
| Che cosa | Valore |
| --- | --- |
| Macchina | m7i.4xlarge, 16 vCPU e 64 GB, us-east-1, Vivado 2025.2. La stessa del 24/12 |
| Circuito | 306 core (18 × 17) a 5 stadi, corsia, scambio fra FPGA, memorie di lr10 (32.768 parole in 1 core su 4) |
| Clock chiesto | 250 MHz. Se non ci arriva il rapporto dice dove si ferma, pezzo per pezzo: il 24/12 è andata così |
| Durata | 5 ore e mezza se va veloce, 9 tipiche, 18 e mezza al massimo. Il 24/12, con 64 core, 56 minuti di Vivado: in proporzione alle LUT fa 6,3 ore |
| Costo con IVA | 5,22 € in 5 ore e mezza, 8,55 € in 9, 17,65 € al massimo. Ogni ora in più 0,95 € |
| Freni | la macchina si spegne da sola a 18 ore e 20 minuti; in più un allarme di AWS la spegne da fuori |

**La macchina si paga finché non si lancia la raccolta, e 17 ore e 35 minuti dopo il lancio c'è l'ora limite per raccogliere:** a 18 ore e 20 la macchina si cancella e i risultati si perdono.

| Lancio | Fine tipica | Ora limite | Costo |
| --- | --- | --- | --- |
| alle 18, raccolta alle 8 (**consigliato** da `LEGGIMI.md`: il limite cade di giorno) | 03:00 | 11:35 | 13,30 € |
| alle 9, raccolta appena finita | 18:00 | **02:35 di notte**, se la corsa è lenta | 8,55 € |

## Che cosa fa Mirco
In AWS CloudShell, regione us-east-1, con nessun'altra macchina grande accesa.

**1. Lancio**
```
export FNX_SHA=7519c881df55578687f848a64a2bea074b5b1c49 FNX_CORE_X=18 FNX_CORE_Y=17 FNX_PAROLE=32768 FNX_MASCHERA="2048'h1111111111111111111111111111111111111111111111111111111111111111111111111111" FNX_MHZ=250 FNX_CODA=256 FNX_CASSETTA=lut FNX_STADI=5 FNX_CORSIA=1; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/core-v4-shell/aws/lancia.sh | bash
```
Alla fine deve dire "CORSA PARTITA", con gli orari. Se dice "ERRORE", si copia quello che ha scritto e non si rilancia; **se è comparsa la riga `macchina: i-…` si lancia subito il comando 2**, perché la macchina può essere ancora accesa; se l'errore dice di terminarla a mano, si fa quello che dice.

**2. Controllo dopo 2 ore, e raccolta all'ora che dice** (sempre lo stesso comando)
```
export FNX_SHA=7519c881df55578687f848a64a2bea074b5b1c49; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/core-v4-shell/aws/raccogli.sh | bash
```
"NON ANCORA FINITA" va bene: non tocca niente e dice quando rifarlo. Quando è finita salva le righe e spegne la macchina. **Il file `righe-i-….txt` va scaricato e mandato intero** (Actions, Download file). Dopo l'ora limite si rilancia subito, finché non finisce: 45 minuti più tardi le righe si perdono. Con il lancio delle 18 le ore di notte che scrive si possono saltare: basta rifarlo alle 8, prima delle 11:35.

## Che cosa sapremo
- se 306 core e la corsia **entrano** nella FPGA e si collegano;
- **il clock vero**, e quale pezzo lo ferma, con il percorso esatto;
- lo spazio vero in tutto, di un core, di raccolta, consegna, passo e scambio, e quanta memoria e quanto tempo vuole Vivado. La corsia da sola non ha la sua riga di spazio (il suo percorso sì). Se il circuito non entra ci sono solo i totali.

## Che cosa non sapremo
- se il motore **funziona su una FPGA vera**: qui non si accende nessuna FPGA e non si fa l'immagine. Per quello c'è il circuito piccolo;
- **quanto va veloce per un cliente:** le volte Verilator qui sotto valgono per un chip che lavora da solo, come lr10. Con un banco di prova che risponde a ogni ciclo sono circa 2 (`../lane-circuit/RISULTATI.md`, §6);
- **quanto dura lo scambio** fra 8 FPGA: resta stimato, e con lui le volte Verilator;
- il clock **con l'idea 4** (istruzioni più ricche), che è in un altro ramo e cambia core, corsia e passo;
- il clock dei 324 core senza corsia.

## Come si legge, deciso prima di pagare
**Prima Claude passa il file a `python3 regola.py --corsa FILE`** (`lab/rtl-fpga/core-v4-shell/`). Con 306 core, quando i numeri ci sono, il programma finisce con "NON SI DECIDE NIENTE CON LA TABELLA", anche se è andato tutto bene: la sua tabella è per 64 core. Al suo posto vale quella qui sotto, che chiede più dei 140 MHz di `CONFRONTO-D4.md`. Vale solo se il circuito è collegato tutto, `errori=0`, `aws=250`, `passaggio=ok` e nessun percorso arriva troppo presto (hold non negativo).

Conta il clock più basso fra i pezzi che girano con i core. Volte Verilator = clock ÷ (cicli × 19,96 kHz), dal programma di lr10 da **2.152 cicli**, che ha girato sul circuito in simulazione e regge uno scambio di 2.600. Conti: `lab/rtl-fpga/clock-250/synthesis_306.py`. Le soglie di 236 e 227 sono quelle della tabella di marcia (tappa 4), quella di 170 è della sintesi proposta il 25/12.

| Clock dei core | Che cosa vuol dire | Che cosa si fa |
| --- | --- | --- |
| 250 MHz | 5,8 volte | si va avanti, le date restano |
| da 236 a 250 | il 5,5× c'è, sulla carta. Il generatore fa 236 o 237,5, non i valori in mezzo: a 236 è 5,49 | si va avanti; il percorso più lento si accorcia a 0 € |
| da 227 a 236 | il 5,5× c'è solo con un programma più corto (2.046-2.064 cicli) e uno scambio più veloce dei 2.240 cicli visti in simulazione | vicino: si accorcia il percorso più lento e si guarda l'idea 4, 0 €. Per la tabella di marcia si fanno solo le prime 10 delle 30 sintesi e si aspetta lo scambio misurato su 8 FPGA: **il prodotto slitta** |
| da 170 a 227 | da 4,0 a 5,3 volte: sopra il 3×, sotto il 5,5× | prima di spendere ancora si accorciano i percorsi che la sintesi ha indicato, 0 €. La tabella di marcia qui non dà una data |
| sotto 170 | manca di più | si guarda il pezzo lento e si decide con gstack |

**Se quelle condizioni non ci sono, la tabella non vale**, e la stessa corsa non si rilancia uguale:
- **non entra, non si collega, o tempo finito:** il programma dice solo "NON RIESCE". Si guarda che cosa è finito (Block RAM, LUT, fili o tempo) e si decide con gstack;
- **memoria finita:** serve una macchina più grande, o un circuito più piccolo;
- **tutti gli altri casi** (hold, clock di AWS, generatore del clock, forma sbagliata, numeri a metà): vale quello che risponde `regola.py`, che li conosce uno per uno.

**Mirco non rilancia niente da solo:** ogni altra sintesi vuole un altro suo sì.

Nessun esito chiude l'idea.

## La scelta di Mirco: adesso, o con l'idea 4 dentro
Il 26/12 Mirco ha scritto "lanciamola anche con l'idea 4 dentro". La sessione gstack del 28/12 consiglia di non aspettarla.

| | Adesso | Aspettare l'idea 4 |
| --- | --- | --- |
| A favore | dice subito se 306 core entrano e quale percorso è lento davvero, e l'idea 4 può usarlo | il suo ramo ha già accorciato il percorso più lento del circuito stimato (da 5,73 a 4,57 ns, 4,83 con la corsia: RIPORTATO dal suo thread il 28/12 alle 13:31 UTC, non ancora salvato nel ramo) |
| Contro | se poi si usa l'idea 4, serve un'altra sintesi: altri 8,55 € tipici | le mancano prove lunghe e revisione. Con lo scambio lungo il guadagno non è ancora provato: 2.201 cicli contro 2.152 (RIPORTATO, come sopra) |

**Consiglio: adesso.** Il percorso che l'idea 4 ha accorciato (`lv`, in `fnx4_passo.sv`) è identico nella sintesi del 24/12, e lì il percorso più lento che arriva ai registri di quel pezzo ha fatto 242,5 MHz, con 64 core (`lab/rtl-fpga/clock-250/results/synthesis-24-12.txt`): la stima da sola non basta a dire che ci fermerà. *Deciso da Claude, da rivedere.*

**Il conto delle sintesi:** ne sono approvate 5, per circa 75 € in tutto; due sono fatte. Questa è la terza, il circuito piccolo la quarta. Se si rifà con l'idea 4 è la quinta, e la riserva finisce. Con la corsia dentro il piano chiede comunque un altro sì di Mirco.

## Revisioni
| Giro | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | gstack `plan-eng-review` completa | 0 | 0 | 3 | 6 | pulito |
| 1 | revisore esterno | 0 | 0 | 5 | 3 | pulito |
| 2 | revisore esterno nuovo, le correzioni | 0 | 0 | 4 | 4 | pulito |
| 3 | revisore esterno nuovo, le correzioni | 0 | 0 | 1 | 2 | pulito |

**Cambio di metodo dopo il giro 2:** due giri hanno trovato lo stesso tipo di difetto, cioè casi strani scritti nel foglio in modo diverso da `regola.py`. La seconda tabella è stata tolta: decide il programma, che ha le sue prove, tranne dove non dice abbastanza (giro 3). Le frasi corrette dopo il giro 3 sono quelle proposte dal revisore, e nessun altro le ha rilette. Tutti i rilievi erano nel foglio, nessuno nei comandi. Corretti tutti tranne uno, con il motivo: far scrivere al rapporto anche lo spazio della corsia vuole un altro commit di lancio e tocca i comandi di `small-cl`, che un altro thread sta provando adesso. Non cambia la decisione, quindi il foglio dice che cosa manca.
