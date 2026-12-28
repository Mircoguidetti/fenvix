# La sintesi di lr10 con la corsia: 306 core a 5 stadi (28/12/2026)

**Pronta, non lanciata.** Si può lanciare dal commit `7519c881df55578687f848a64a2bea074b5b1c49`. Tipico **8,55 €**, massimo **17,65 €**, con IVA. La lancia Mirco, solo dopo il suo sì. Non serve altro lavoro gratis prima.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO oggi, con la forma esatta e a 0 €:** `lancia.sh` preso da GitHub a questo commit scarica i suoi file, accetta forma e frequenza e prepara la macchina (fermato prima di chiamare AWS); la cartella che Vivado leggerebbe ha 18 × 17 core, la corsia, 5 stadi e lo scambio vero (`prova_design.py`); il generatore fa 250 MHz (`prova_clock.py`); tutti i casi della macchina passano con il kit vero di AWS e Vivado finto (`test_macchina.sh`), e quelli dei comandi con AWS finto (`test_aws_finto.sh`).
- **LETTO oggi:** m7i.4xlarge 0,8064 $ l'ora ([Vantage](https://instances.vantage.sh/aws/ec2/m7i.4xlarge)), cambio 1,0704 del 18/12 ([Banca d'Italia](https://www.bancaditalia.it/compiti/operazioni-cambi/cambio/cambi_rif_20261218)). `costo.py` usa ancora 1,0855 e dà 8,43 e 17,40 €.
- **STIMATO:** la durata, lo spazio (Yosys: Block RAM 81%, LUT 82-84%, URAM 58%), le volte Verilator.
- **NON verificabile gratis:** il clock; se Vivado riesce a piazzare e collegare una FPGA così piena; se gli bastano 16 ore e 64 GB. AMD scrive 37 GB di picco per questa FPGA con le LUT al 75% circa, e noi siamo sopra.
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

**La macchina si paga finché non si lancia la raccolta.** Lanciata la mattina si raccoglie la sera. Lanciata alle 18 e raccolta alle 8 costa 13,30 €.

## Che cosa fa Mirco
In AWS CloudShell, regione us-east-1, con nessun'altra macchina grande accesa.

**1. Lancio**
```
export FNX_SHA=7519c881df55578687f848a64a2bea074b5b1c49 FNX_CORE_X=18 FNX_CORE_Y=17 FNX_PAROLE=32768 FNX_MASCHERA="2048'h1111111111111111111111111111111111111111111111111111111111111111111111111111" FNX_MHZ=250 FNX_CODA=256 FNX_CASSETTA=lut FNX_STADI=5 FNX_CORSIA=1; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/core-v4-shell/aws/lancia.sh | bash
```
Alla fine deve dire "CORSA PARTITA", con gli orari. Se dice "ERRORE", si copia quello che ha scritto e non si rilancia.

**2. Controllo dopo 2 ore, e raccolta all'ora che dice** (sempre lo stesso comando)
```
export FNX_SHA=7519c881df55578687f848a64a2bea074b5b1c49; curl -fsSL https://raw.githubusercontent.com/Mircoguidetti/fenvix/$FNX_SHA/lab/rtl-fpga/core-v4-shell/aws/raccogli.sh | bash
```
"NON ANCORA FINITA" va bene: non tocca niente e dice quando rifarlo. Quando è finita salva le righe e spegne la macchina. **Il file `righe-i-….txt` va scaricato e mandato intero** (Actions, Download file). Oltre l'ora limite le righe si perdono.

## Che cosa sapremo
- se 306 core e la corsia **entrano** nella FPGA e si collegano;
- **il clock vero**, e quale pezzo lo ferma, con il percorso esatto;
- lo spazio vero di ogni pezzo, e quanta memoria e quanto tempo vuole Vivado.

## Che cosa non sapremo
- se il motore **funziona su una FPGA vera**: qui non si accende nessuna FPGA e non si fa l'immagine. Per quello c'è il circuito piccolo;
- **quanto dura lo scambio** fra 8 FPGA: resta stimato, e con lui le volte Verilator;
- il clock **con l'idea 4** (istruzioni più ricche), che è in un altro ramo e cambia core, corsia e passo;
- il clock dei 324 core senza corsia.

## Come si legge, deciso prima di pagare
Conta il clock più basso fra i pezzi che girano con i core. Volte Verilator = clock ÷ (cicli × 19,96 kHz), dal programma di lr10 da **2.152 cicli**, che ha girato sul circuito e regge uno scambio di 2.600. Conti: `lab/rtl-fpga/clock-250/synthesis_306.py`.

| Clock dei core | Che cosa vuol dire | Che cosa si fa |
| --- | --- | --- |
| 250 MHz | 5,8 volte | si va avanti |
| da 236,2 a 250 | il 5,5× c'è, sulla carta | si va avanti; il percorso più lento si accorcia a 0 € |
| da 224,6 a 236,2 | il 5,5× c'è solo se lo scambio sta entro 1.992 cicli (in simulazione se ne sono visti 2.240) | vicino: si accorcia il percorso più lento e si guarda l'idea 4, 0 € |
| da 170 a 224,6 | da 4,0 a 5,2 volte: sopra il 3×, sotto il 5,5× | si accorciano i percorsi che la sintesi ha indicato, 0 € |
| sotto 170 | manca di più | si guarda il pezzo lento e si decide con gstack |
| `aws=` sotto 250, o `passaggio=lento` | così il circuito non si può usare, ma il clock dei core si legge lo stesso | si corregge lì, 0 € |
| non entra o non si collega | la FPGA è troppo piena | si guarda che cosa è finito. Con gstack |
| tempo o memoria finiti, numeri mancanti | non dice niente sul circuito | si guarda perché. Si rilancia solo con un altro sì |

Nessuna riga chiude l'idea.

## La scelta di Mirco: adesso, o con l'idea 4 dentro
Il 26/12 Mirco ha scritto "lanciamola anche con l'idea 4 dentro". La sessione gstack del 28/12 consiglia di non aspettarla.

| | Adesso | Aspettare l'idea 4 |
| --- | --- | --- |
| A favore | dice subito se 306 core entrano e quale percorso è lento davvero, e l'idea 4 può usarlo | il suo ramo ha già accorciato il percorso più lento del circuito stimato (da 5,73 a 4,57 ns, 4,83 con la corsia: RIPORTATO) |
| Contro | se poi si usa l'idea 4, serve un'altra sintesi: altri 8,55 € tipici | le mancano prove lunghe e revisione. Con lo scambio lungo il guadagno non è ancora provato: 2.201 cicli contro 2.152 (RIPORTATO) |

**Consiglio: adesso.** Il percorso che l'idea 4 ha accorciato (`lv`, in `fnx4_passo.sv`) è identico nella sintesi del 24/12, e lì il percorso più lento che arriva ai registri di quel pezzo ha fatto 242,5 MHz, con 64 core (`lab/rtl-fpga/clock-250/results/synthesis-24-12.txt`): la stima da sola non basta a dire che ci fermerà. *Deciso da Claude, da rivedere.*

**Il conto delle sintesi:** ne sono approvate 5, per circa 75 € in tutto; due sono fatte. Questa è la terza, il circuito piccolo la quarta. Se si rifà con l'idea 4 è la quinta, e la riserva finisce. Con la corsia dentro il piano chiede comunque un altro sì di Mirco.
