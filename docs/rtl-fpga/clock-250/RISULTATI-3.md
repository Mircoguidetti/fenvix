# Istruzioni più ricche nel circuito vero, e il percorso `lv`: risultati (28/12/2026)

Piano e regole scritte prima: `PIANO-3.md`. Costo: 0 €. Nessuna sintesi è partita.
**Cosa vendiamo e a chi:** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

**In breve.** Le istruzioni più ricche sono nel core e nella corsia veri, e lr10 intero gira sul circuito in Verilator con gli stessi valori del chip.
- **Cicli: 2.010 per ogni ciclo di lr10, contro i 2.152 di oggi (−6,6%), senza pause dopo il primo** (MISURATO in simulazione). Su tre semi il guadagno è del 7,0% (mediana). Le istruzioni nuove da sole non bastano: serve anche una ricerca migliore nel compilatore, scritta in questo lavoro (§5).
- **Contro la regola dell'8% siamo sotto, vicino.** La prova del 26/12 chiedeva almeno l'8% e dava il 10,2%, con uno scambio di 1.919 cicli. Con lo scambio di 2.600 il guadagno delle istruzioni è il 6,3%: per quella regola è la fascia "riserva" (4-8%). Il lavoro è già fatto, e con la corsia non costa clock (STIMATO, §4); con uno scambio di 2.300 torna al 9,1%, su un seme solo (§5).
- **Vale per un chip che lavora da solo, come lr10.** Con un banco che risponde a ogni ciclo il compilatore conta 6.142 cicli, cioè circa 1,8 volte Verilator a 220,7 MHz (STIMATO).
- **Spazio:** 306 core con la corsia stanno nella FPGA: 81,6% di LUT, 89,9% di Block RAM, 58,2% di URAM (STIMATO). La Block RAM è appena sotto il limite del 90%.
- **Percorso più lungo:** il più lento era `lv`, 5,73 ns. Adesso il circuito intero è a 4,57 ns senza corsia e 4,88 con la corsia (STIMATO, filo da 0,3 ns).
- **Per il 5,5× servono 220,7 MHz invece di 236,2** (CALCOLO). Il clock vero lo dice solo la sintesi, che si paga e vuole un sì di Mirco.
- **C'è ancora spazio:** lo stesso chip, compilato per uno scambio di 2.300 cicli invece di 2.600, sul circuito fa **1.892 cicli (−12,1%)**, sempre senza pause. Il margine sullo scambio però è piccolo, e non tutto quel 12,1% è merito delle istruzioni: a pari scambio e ricerca danno il 9,1% (§5).

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione:** le prove di §2; lr10 intero sul circuito, 12 cicli, contro il chip e contro il modello a ogni ciclo della scheda; i cicli dei programmi di §5.
- **STIMATO con Yosys:** spazio (§3) e nanosecondi (§4). Servono a confrontare, non a promettere MHz.
- **CALCOLO:** i MHz che servono e le volte Verilator, sui cicli misurati e i 19,96 kHz di Verilator su lr10.
- **NON verificato:** il clock e lo spazio veri; il viaggio vero fra 8 FPGA (nel banco è un ritardo fisso di 2.032 cicli, con un clock solo); lr10 con ingressi nuovi a ogni ciclo, con le istruzioni nuove; il caricatore dell'host in C, che le istruzioni nuove non le conosce.
- **NON verificato nel container:** la parte Tcl della prova dei rapporti (`prova_rapporti.py`), perché `tclsh` qui non c'è. Su GitHub non è mai stata lanciata: è nella lista di quello che manca (§7). Conta, perché `rapporti.tcl` in questo lavoro è cambiato.

## 1. Che cosa è cambiato nel circuito
| Dove | Che cosa |
| --- | --- |
| Core, da 5 stadi in su | la parola di programma passa da 64 a 72 bit, sempre una riga di URAM; un'istruzione può spostare e tagliare i bit di una sua sorgente mentre legge i registri |
| Corsia | lo stesso passo; il calcolo è nello stadio che prima era vuoto, quindi l'attesa resta di 4 cicli |
| Scelta del prossimo lotto (`fnx4_passo.sv`) | la voce dopo è già pronta, e per ogni lotto c'è un registro con la risposta "si può / non si può" |

- **I programmi di oggi non cambiano** di un ciclo né di un valore. Con 3 e 4 stadi il core è quello di prima, cella per cella.
- **L'host carica i bit in più con una scrittura in più**, alla stessa parola. Il programma host in C non è stato toccato: un programma con le istruzioni nuove lì è rifiutato, finché qualcuno non lo scrive.

## 2. Prove del circuito
| # | Prova | Esito (MISURATO) |
| --- | --- | --- |
| 1 | core nuovo e di prima fianco a fianco, programmi di oggi, 5, 6, 7 e 14 stadi, 40 semi | 0 differenze, guasti visti |
| 2 | 3 e 4 stadi | stesse reti in Yosys |
| 3 | programmi con le istruzioni nuove, core e corsia, contro il modello a ogni ciclo: 136 del compilatore, gli altri istruzioni a caso | 383 programmi, 0 sbagliati; altri 25 lasciati fuori, perché il programma a caso rompe una regola del contratto e il modello lo rifiuta prima |
| 4 | un guasto alla volta nel passo, nel core, nella corsia, nella porta dell'host | 19 su 19 visti |
| 4b | bit alti scritti, riletti, lasciati a metà e poi reset | passa, guasti visti |
| 7 | scelta del lotto nuova e di prima fianco a fianco, 4 forme, 8 semi | 0 differenze, 13 guasti su 13 visti |
| 8 | tutte le altre prove del circuito, corte e lunghe | in corso su GitHub: §7 |

Un guasto del piano non c'è più: era in una riga che non cambiava niente (un bit che nessun campo usa), e la riga è stata tolta.

## 3. Spazio (STIMATO con Yosys, `lab/rtl-fpga/clock-250/results/space_step_lr10.txt`)
306 core con la corsia e le memorie di lr10, contati in due modi. Limite: 90%.

| Forma | LUT | Block RAM | URAM | |
| --- | --- | --- | --- | --- |
| **cassetta in Block RAM, coda da 256** | 81,6 / 80,5% | 89,9% | 58,2% | ci sta |
| cassetta in Block RAM, coda da 512 | 85,2 / 84,1% | 89,9% | 58,2% | ci sta |
| cassetta nelle LUT, coda da 256 | 88,6 / 86,6% | 80,7% | 58,2% | ci sta |
| cassetta nelle LUT, coda da 512 | 92,6 / 90,6% | 80,7% | 58,2% | no |

- **Quando le memorie locali sono in tutti i core** (`lane-circuit/results/space.txt`) la cassetta nelle LUT con la coda da 256 arriva al 90,9 / 88,9% di LUT: sopra il limite in uno dei due conti. Il 26/12, prima del passo e dei pezzi nuovi del clock, era all'87,0 / 88,2%.
- **324 core senza corsia** ci stanno solo con la cassetta nelle LUT (85,0 / 82,7% di LUT, coda da 256): in Block RAM sono al 94,9%.
- I conti che i comandi di lancio fanno prima della sintesi (`fai_aws.py`) sono rifatti con questi numeri.

## 4. Percorso più lungo (STIMATO con Yosys, `results/paths_step.txt`)
Filo da 0,2 / 0,3 / 0,4 ns per salto. Dice quale percorso è più lungo, non il clock.

| Circuito | Prima | Adesso | Limite di `PIANO-2.md` |
| --- | --- | --- | --- |
| CL intera, 2 × 2 | 4,53 / 5,73 / 6,93 (`lv`) | 3,78 / 4,57 / 5,53 | |
| CL intera, 2 × 2, con la corsia | 4,53 / 5,73 / 6,93 (`lv`) | 4,08 / 4,88 / 5,68 | |
| Core da solo | 3,48 / 4,08 / 4,68 | 3,48 / 4,08 / 4,99 | 3,80 / 4,50 / 5,20 |
| Corsia da sola | 3,78 / 4,48 / 5,18 | 3,78 / 4,48 / 5,18 | 3,80 / 4,50 / 5,55 |

`lv` non è più il primo. Il core da solo peggiora solo con il filo più lento, da 4,68 a 4,99 ns; resta dentro il limite. Adesso il più lungo è dentro il core: dai registri alla ALU senza corsia, dalla ALU al valore da scrivere con la corsia. Con la corsia l'ordine dei primi percorsi è incerto: la stessa misura, prima di tre ritocchi che non cambiano il calcolo, dava 3,78 / 4,83 / 6,03 con il più lungo nella consegna dei lotti.

## 5. lr10 intero: il guadagno vero
lr10 su 8 FPGA da 306 core con la corsia, 5 stadi, divisione `words-1`, programma fatto per uno scambio di 2.600 cicli come quello di oggi. Cicli della scheda per ogni ciclo di lr10.

**Sul circuito in Verilator** (`rich_lr10.py`, `lab/rtl-fpga/rich-instructions/results/lr10-circuit.txt`), seme 3, 12 cicli di lr10, gli ultimi 11 a ingressi fermi, viaggio fra le FPGA di 2.032 cicli:

| Programma | Cicli (MISURATO) | Pause dopo il primo ciclo | Valori |
| --- | --- | --- | --- |
| di oggi (`../lane-circuit/RISULTATI.md`) | 2.152 | 0 | uguali al chip |
| istruzioni nuove, compilatore com'era | 2.201 | 0 | uguali al chip |
| **istruzioni nuove, ricerca nuova dei tempi di arrivo** | **2.010** | 0 | uguali al chip |
| lo stesso, ma fatto per uno scambio di 2.300 | **1.892** | 0 | uguali al chip |

**Perché il primo tentativo era più lento di oggi.** Le istruzioni nuove accorciano i conti di ogni FPGA (da 2.059 a 1.817 cicli la più piena), ma il compilatore sceglieva quando far arrivare le parole delle altre FPGA partendo dal ciclo più corto immaginabile, 1.817. Con lo scambio lungo quel ciclo non si raggiunge, i tempi erano troppo stretti, e una sola FPGA su 8 arrivava a 2.201 mentre le altre stavano sotto 2.050. Ora `rich_compile.py --more-aims` prova anche cicli più lunghi, e si avvicina per passi a quello che riesce.

**Quanto è merito delle istruzioni e quanto della ricerca** (compilatore, macchine GitHub, `results/lr10-exchange-2600.txt`, conto in `exchange_table.py`; ogni programma della ricerca nuova ha gli stessi valori del chip per 30 cicli nel modello):

| Seme | Oggi, ricerca di prima | Oggi, ricerca nuova | Istruzioni nuove, ricerca di prima | Istruzioni nuove, ricerca nuova | Solo istruzioni, a pari ricerca |
| --- | --- | --- | --- | --- | --- |
| 1 | 2.139 | 2.122 | 2.134 | **1.989** | −6,3% |
| 2 | 2.157 | 2.157 | 2.151 | **1.984** | −8,0% |
| 3 | 2.152 | 2.129 | 2.201 | **2.010** | −5,6% |

- **Il guadagno vero è il 6,3%** (mediana dei tre semi, a pari ricerca), non il 10,2% misurato con lo scambio di 1.919 cicli. Tutto insieme, istruzioni e ricerca, è il 7,0%.
- **Le istruzioni nuove senza la ricerca nuova non danno niente** con questo scambio (mediana −0,2%). La ricerca da sola, con le istruzioni di oggi, dà lo 0,8%. Servono tutte e due.
- **Il 6,3% è contro un compilatore che si può ancora migliorare.** Unire due passi di fila con le istruzioni di oggi (`rich.joined`) dava l'1,5-2,6% con lo scambio di 1.919 cicli (`../rich-instructions/RISULTATI.md` §2). Qui non c'è, e con 2.600 non è misurato: contro quello il vantaggio delle istruzioni nuove sarebbe più piccolo.
- **Che cosa vuol dire per il 5,5×** (109,8 kHz per i cicli, CALCOLO): con 2.010 cicli servono 220,7 MHz, con 1.984 217,8. Oggi, con 2.152, ne servono 236,2. A 229,9 MHz, il clock visto con Vivado su 64 core a 14 stadi, sarebbero 5,73 volte Verilator invece di 5,35. Il clock dei 306 core a 5 stadi non è mai stato misurato.
- **Come si va oltre: un programma fatto per uno scambio più corto.** Lo scambio più lungo visto sul circuito è fra 2.221 e 2.250 cicli. Il programma fatto per 2.300 ci sta, e fa **1.892 cicli, il 12,1% meno di oggi**, senza pause dopo il primo ciclo (MISURATO). Per il 5,5× servirebbero 207,7 MHz (CALCOLO).
  - **Che cosa si rischia:** il margine è di 50 cicli, e il caso peggiore calcolato (2.619) lo supera. Lo supera anche il programma da 2.600 (2.632 contro 2.606), come quello di oggi (2.636 contro 2.600), ma lì il margine su quello che si è visto è di 350 cicli. Se una volta lo scambio dura di più, la macchina fa una pausa e i valori restano giusti: si perde tempo, non si sbaglia. Il viaggio vero fra 8 FPGA non è mai stato misurato, quindi quale programma usare si decide lì.
  - **Quanto è merito delle istruzioni:** con quelle di oggi il programma per 2.300, stesso seme e stessa ricerca, fa 2.081 cicli (solo compilato, non provato sul circuito; `results/lr10-exchange-2300.txt`). Quindi le istruzioni nuove danno il **9,1%** (2.081 → 1.892), e il resto, da 2.152 a 2.081, viene dallo scambio più corto e dalla ricerca. È un seme solo.


## 6. Scelte *decise da Claude, da rivedere*
- La ricerca nuova dei tempi di arrivo si accende con `--more-aims`; spenta, il compilatore dà i programmi di prima. È in `rich-instructions/`, non ancora nel compilatore di tutti (`multi-fpga/`).
- Due regole di prove sullo spazio allargate, con il motivo, in `gstack/08-revisioni-piano-3.md`.
- Dalle 16 del 28/12 le macchine GitHub sono state 8 invece delle 4 del piano, perché erano libere, fino a quando il lavoro è stato fermato, verso le 19:50.

## 7. Prove ferme, e revisioni
**Il lavoro è fermo dal 28/12/2026 per decisione di Mirco.** Che cosa manca e come si riprende: `RIPRESA-3.md`.
- **Prove corte (91 righe di `after-graft.txt` e di questo lavoro):** 56 passate, dopo aver corretto le quattro che la prima volta non erano passate (tre conti di spazio e il circuito lento apposta: testi e soglie delle prove, non il circuito); le altre 35 non sono state fatte.
- **32 prove lunghe** (`circuit_faults.py` e `stuck.py`): 3 passate, le altre 29 non sono state fatte. `stuck.py` a circuito cambiato dà sempre errore: la lista dei bit che le prove non vedono va riscritta alla fine. La parte 0/12 di `stuck.py` va divisa in due: da sola supera il tempo massimo di una macchina.
- **Mai messa in coda:** `prova_rapporti.py`, con la sua parte Tcl.
- **Revisioni:** `gstack/08-revisioni-piano-3.md`.
