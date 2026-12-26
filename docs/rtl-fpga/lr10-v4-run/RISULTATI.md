# lr10 dal reset alla fine su 8 FPGA simulate, con i programmi nuovi: risultati (26/12/2026)

**Sì, funziona.** lr10 intero, 97 core al lavoro, diviso fra 8 FPGA, fa in simulazione le stesse cose del chip vero dall'accensione alla fine: **491.400 cicli su 491.400 con i 40 segnali dei due bus uguali a Verilator**, il test finisce giusto allo stesso ciclo e la memoria finale è uguale. Vale per tutti e due i programmi: **con la corsia** (306 core per FPGA, 2.046 cicli di motore per ciclo del chip) e **senza** (324 core, 2.228 cicli).
E i due programmi, compilati in modi diversi, hanno la stessa impronta di tutti i 172.243 registri dopo ogni ciclo. Costo: 0 €.

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato né di velocità del prodotto.
Etichette: MISURATO, STIMATO. Le scelte sono "decise da Claude, da rivedere". Piano e regole scritte prima: `PIANO.md`. Codice e log: `lab/rtl-fpga/lr10-v4-run/`.

Parole: **corsia** è un'unità in più dentro ogni FPGA che esegue le istruzioni urgenti; **scambio** è il tempo per portare i valori da una FPGA all'altra; **impronta** è un numero calcolato da tanti valori: se uno cambia, cambia lei; **pausa** è un'FPGA che si ferma ad aspettare un valore; **programma host** è quello che dal computer comanda le FPGA.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO il 26/12, su macchine gratuite di GitHub e in questo container):**
- lr10 dal reset alla fine, con e senza corsia, contro le impronte del chip pubblicato in Verilator (§1);
- il chip piccolo (6 core, stesso Verilog) dal reset alla fine: anche tutti i registri e le memorie alla fine, uno per uno, contro Verilator (§2);
- i ritardi dello scambio, a parte, su pezzi della corsa: valori sempre uguali, e nessuna pausa quando lo scambio dura quanto promesso (§3);
- il programma senza corsia passa dal caricatore vero e dal programma host vero con 8 FPGA (§4);
- le prove vedono gli errori: guasti messi apposta (§5).

**NON verificato:**
- **niente FPGA vera:** né clock, né trasporto vero, né velocità. Lo scambio di 1.919 cicli è STIMATO;
- **la corsa intera non conta i ritardi.** Con i ritardi il modello farebbe un ciclo di lr10 in 2-3 minuti: per tutta la corsa ci vorrebbero anni. Per questo i ritardi sono provati su pezzi;
- **su lr10 i registri interni non sono confrontati con Verilator uno per uno.** Ci sono i bus a ogni ciclo, la memoria alla fine, e i registri confrontati fra i due programmi e, in due punti, con l'interprete del progetto. I due programmi hanno in comune la prima metà del compilatore: un errore lì si vedrebbe solo sui bus, nella memoria o in quei due punti;
- **per gran parte della corsa i bus stanno fermi** (`../lr10-all-cores/RISULTATI.md`): lì parlano solo le impronte dei registri;
- **il programma con la corsia non passa dal programma host**, che accetta solo il formato 4, e il circuito della corsia per 8 FPGA qui non è provato;
- 12.634 registri e memorie che non arrivano a nessuna uscita: il compilatore li toglie, quindi non ci sono da confrontare;
- programmi di clienti: questo è scritto apposta per muovere il chip.

## 1. La corsa intera di lr10
La divisione fra le FPGA è `words-1`: il lavoro 3 ne ha provate altre e ha tenuto questa.

| | Con la corsia | Senza corsia |
| --- | --- | --- |
| Programma | seme 4, 306 core, 2.046 cicli | seme 2, 324 core, 2.228 cicli |
| Cicli confrontati con Verilator, 40 segnali | 491.400 | 491.400 |
| Differenze | **0** | **0** |
| Fine del test, valore 1 | ciclo 491.634, cioè 491.398 dopo il reset | uguale |
| Memoria da 64 KiB alla fine | uguale (638 voci su 8.192 cambiate dal programma) | uguale |
| Registri e memorie che cambiano | 108.786 di 172.243 e 8.675 di 9.773 | gli stessi numeri |
| Impronte di tutti i registri, a ogni ciclo, e delle memorie ogni 100 | 491.639 cicli | **le stesse** |
| Tempo della corsa | 1 ora e 47 (77 cicli al secondo) | 1 ora e 28 (93 al secondo) |

- Il numero di registri e memorie che cambiano è anche quello trovato ieri con il programma vecchio e un altro motore (`../lr10-all-cores/RISULTATI.md` §2).
- I tempi sono quelli del **modello su un computer normale**, non del prodotto.
- Log: `results/run3-whole-*.txt`. Confronto fra i due: `compare_logs.py`.

## 2. Il chip a 6 core, dal reset alla fine
| Confronto, con e senza corsia | Esito |
| --- | --- |
| 83.331 cicli contro il Verilog pubblicato, 40 segnali | 0 differenze |
| 83.479 cicli contro lo stesso Verilog, 43 uscite | 0 differenze |
| Stato finale contro Verilator, per nome: 13.715 registri e 780 memorie | 0 differenze |
| Impronte dei registri fra i due programmi, 83.479 cicli | uguali |
| Corsa spezzata in 3 e corsa con un thread solo | uguali a quella intera |

Il motore nuovo (`run_v4.cpp`) è provato prima su **1.300 chip a caso** da 1 a 8 FPGA, contro l'interprete del chip: 0 programmi sbagliati. Un caso dei primi 300 era un errore della prova, non del motore: corretto e rifatto.

## 3. I ritardi dello scambio
Modelli di riferimento, che contano cicli veri, ritardi e pause. Si parte da uno stato della corsa, si va avanti e si confrontano uscite a ogni ciclo e tutto lo stato alla fine.

| Chip | Lo scambio dura | Cicli del chip | Valori | Pause |
| --- | --- | --- | --- | --- |
| 6 core, con e senza corsia, da 5 punti | il massimo promesso dal compilatore (1.919) | 500 per programma | uguali | **0** |
| | un ciclo in più | 500 | uguali | sì: 1 per punto con la corsia, 3 senza |
| | a caso, fino a 3 volte tanto | 500 | uguali | tante |
| **lr10 con la corsia**, dai cicli 30.000 e 60.000 | il massimo che il programma sopporta (1.992) | 60 | uguali | **0** |
| | un ciclo in più (1.993) | 60 | uguali | sì, 1 per punto |
| | a caso, fino a 3 volte 1.919 | 60 | uguali | tante |
| **lr10 senza corsia**, dagli stessi punti | 1.965, 1.966, a caso | 60 per caso | **in corso** | **in corso** |

**Che cosa vuol dire:** se lo scambio vero dura quanto previsto le FPGA non aspettano mai. Se dura di più i risultati restano giusti, il motore va solo più piano.

**Contro l'interprete del chip**, che non sa niente del compilatore: dagli stessi due punti, 50 cicli ciascuno, con e senza corsia. Uscite e tutti i 172.243 registri uguali a ogni ciclo; tutte le memorie uguali a un ciclo e alla fine, per nome. In quei 50 cicli cambiano 15.005 e 19.741 registri, 546 e 670 memorie.

La prova con i ritardi senza corsia al primo tentativo non è finita nelle 6 ore di GitHub: due modelli insieme vogliono 15,3 GB su una macchina da 16 (da soli 7,6, MISURATO), e molto probabilmente la macchina passava il tempo a spostare memoria su disco. Rifatta con un caso per macchina.

## 4. Il programma host vero, 8 FPGA simulate
Il programma senza corsia, caricato dal caricatore in C e comandato dal programma host, con lotti e crediti che arrivano con ritardi a caso.

| Chip | Cicli dal reset | Esito |
| --- | --- | --- |
| 6 core | tutti: 83.479, con 3 serie di ritardi | uscite uguali a ogni ciclo; alla fine 13.847 registri e 780 memorie uguali |
| **lr10** | 12.000, una serie di ritardi | uscite uguali a ogni ciclo; alla fine 172.243 registri e 9.773 memorie uguali |

Le prove del programma host finora arrivavano a 3 FPGA. Le FPGA qui sono il modello in C++ del core v4, non il circuito.

## 5. Gli errori si vedono?
| Guasto messo apposta | Quanti | Visti |
| --- | --- | --- |
| Un bit di un registro cambiato, 6 core | 20 | **20**, tutti al ciclo giusto. I soli bus ne vedono 6 |
| Un bit di un registro cambiato, lr10 | 6 | **6**, al ciclo giusto |
| Una istruzione che calcola un'altra cosa, 6 core | 50 | 25 dalle impronte dei registri; i soli bus ne vedono 12. Gli altri 25 in questa corsa non cambiano niente: stesso stato finale, stesse uscite |
| Una riga cambiata nelle impronte di Verilator | 2 | 2 |
| Corsa che non finisce, ultimi cicli, primi cicli o memoria diversi, programma scambiato | 5 | 5, anche rilanciando |

**Nessun guasto ha cambiato le uscite o lo stato finale senza farsi vedere dalle impronte.**

## 6. Che cosa resta di `../compilatore-v4/PASSAGGIO.md` §5
| Punto | Oggi |
| --- | --- |
| Ogni ciclo uguale all'interprete sul modello Python, sul modello C++ e sul circuito, con 2-8 FPGA | **Quasi.** Python: fatto, 1-8 FPGA. C++: fatto, 8 FPGA, qui (§4). Circuito vero in Verilator: 200 programmi con **2-4 FPGA** (`../multi-fpga/RISULTATI.md` §4). Da 5 a 8 sul circuito non è fatto; per 8 il piano accetta il solo modello C++, dichiarandolo: è quello che c'è. Mai fatto sul circuito della corsia |
| Il caricatore accetta i programmi compilati, i limiti li dice il compilatore | **Fatto senza corsia** (lr10 e 6 core, caricatore in Python e in C). Con la corsia no: i limiti sono STIMATI e il programma host rifiuta il formato 5 |
| Il periodo non è più lungo di quello calcolato | **Fatto nei modelli:** 0 pause con lo scambio promesso (§3). Sul circuito vero con 2-4 FPGA, in `../multi-fpga/` |
| Senza le opzioni nuove i programmi escono come prima | **Fatto:** `golden.py` rilanciato oggi, 753 casi su 753 uguali (`results/golden.txt`) |
| Prove, guasti, regole e cambiamenti a macchina, con pezzi nuovi per il codice nuovo | **In parte:** 87 guasti su 87 visti per il codice nuovo (`../multi-fpga/RISULTATI.md`). I cambiamenti a macchina di `coverage_check.py` guardano la cartella vecchia: per `multi-fpga/` non ho trovato una prova così |
| Revisioni gstack ed esterno puliti | **Fatto** per `multi-fpga/` (là) e per questo lavoro (§7) |
| Risultati, `CONSEGNA.md` e il foglio aggiornati | **Manca:** `PASSAGGIO.md` e `CONSEGNA.md` dicono ancora che questo lavoro non è partito. Sono file di un altro lavoro: qui non li ho toccati |

**Quindi restano tre cose:** il circuito con 5-8 FPGA (o la scelta scritta di fermarsi al modello), i cambiamenti a macchina su `multi-fpga/`, e i due fogli da aggiornare.

## 7. Revisioni
Un giro è gstack più un revisore esterno nuovo. Voti: critici / alti / medi / bassi.

| Giro | gstack | Revisore esterno |
| --- | --- | --- |
| Piano | 0 / 3 / 6 / 2 (`gstack/01`) | 0 / 0 / 5 / 2, pulito (`gstack/01b`) |
| Codice, 1 | 1 / 1 / 5 / 4 (`gstack/02`) | 0 / 1 / 1 / 3 (`gstack/02b`) |
| Codice, 2 | 0 / 1 / 3 / 3 (`gstack/03`) | 0 / 1 / 1 / 0 (`gstack/03b`) |
| Codice, 3 | 0 / 0 / 0 / 4, **pulito** (`gstack/04`) | 0 / 0 / 0 / 0, **pulito** (`gstack/04b`) |

Il critico: lo script della corsa lunga poteva dire "uguale" anche se il test non finiva mai. Corretto prima di lanciarla, e provato (§5, ultima riga). Nessun revisore ha trovato un errore nel motore.
