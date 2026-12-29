# lr10 dal reset alla fine su 8 FPGA simulate, con i programmi nuovi: risultati (26-27/12/2026)

**Sì, funziona.** lr10 intero, 97 core al lavoro, diviso fra 8 FPGA, fa in simulazione le stesse cose del chip vero dall'accensione alla fine: **491.400 cicli su 491.400 con i 40 segnali dei due bus uguali a Verilator**, il test finisce giusto allo stesso ciclo e la memoria finale è uguale. Vale per tutti e due i programmi: **con la corsia** (306 core per FPGA, 2.046 cicli di motore per ciclo del chip) e **senza** (324 core, 2.228 cicli).
E i due programmi, compilati in modi diversi, hanno la stessa impronta di tutti i 172.243 registri dopo ogni ciclo. Costo: 0 €.

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato né di velocità del prodotto.
Etichette: MISURATO, STIMATO. Le scelte sono "decise da Claude, da rivedere". Piano e regole scritte prima: `PIANO.md`. Codice e log: `lab/rtl-fpga/lr10-v4-run/`.

Parole: **corsia** è un'unità in più dentro ogni FPGA che esegue le istruzioni urgenti; **scambio** è il tempo per portare i valori da una FPGA all'altra; **impronta** è un numero calcolato da tanti valori: se uno cambia, cambia lei; **pausa** è un'FPGA che si ferma ad aspettare un valore; **programma host** è quello che dal computer comanda le FPGA.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO il 26 e 27/12, su macchine gratuite di GitHub e in questo container):**
- lr10 dal reset alla fine, con e senza corsia, contro le impronte del chip pubblicato in Verilator (§1);
- il chip piccolo (6 core, stesso Verilog) dal reset alla fine: anche tutti i registri e le memorie alla fine, uno per uno, contro Verilator (§2);
- i ritardi dello scambio, a parte, su pezzi della corsa: valori sempre uguali, e nessuna pausa finché lo scambio non supera quello che il programma sopporta (§3);
- il programma senza corsia passa dal caricatore vero e dal programma host vero con 8 FPGA (§4);
- le prove vedono gli errori: guasti messi apposta (§5).

**NON verificato:**
- **niente FPGA vera:** né clock, né trasporto vero, né velocità. Lo scambio di 1.919 cicli è STIMATO, **e sul circuito in simulazione se ne sono visti 2.240** (`../lane-circuit/RISULTATI.md`, viaggio di 2.032 cicli, che è un'ipotesi). I due programmi di qui ne sopportano 1.992 e 1.965. Con 2.240 i valori resterebbero giusti, ma le FPGA farebbero pause: servirebbero i programmi fatti per 2.700 cicli, che ci sono (2.142 cicli con la corsia, `../more-splits/RISULTATI.md`) ma non hanno fatto la corsa intera;
- **la corsa intera non conta i ritardi.** Con i ritardi il modello farebbe un ciclo di lr10 in 2-4 minuti: per tutta la corsa ci vorrebbero anni. Per questo i ritardi sono provati su pezzi;
- **su lr10 i registri interni non sono confrontati con Verilator uno per uno.** Ci sono i bus a ogni ciclo, la memoria alla fine, e i registri confrontati fra i due programmi e, in due punti, con l'interprete del progetto. I due programmi hanno in comune la prima metà del compilatore: un errore lì si vedrebbe solo sui bus, nella memoria o in quei due punti;
- **solo 19 dei 40 segnali si muovono**, nel chip vero e qui, e per gran parte della corsa stanno fermi (`../lr10-all-cores/RISULTATI.md`): lì parlano solo le impronte dei registri;
- **i pezzi con i ritardi e contro l'interprete sono nel primo 12% della corsa.** Dopo il ciclo 80.000 altri 19.403 registri cambiano per la prima volta: lì ci sono i bus e il confronto fra i due programmi;
- **qui il programma con la corsia non è passato dal programma host.** Un altro lavoro l'ha fatto il 26/12 sera con un programma di lr10 un po' più lungo, da 2.064 cicli: 10.000 cicli dal reset, uguali all'esecutore del compilatore, non a Verilator (`../host-lane/RISULTATI.md`). E il circuito della corsia qui non è provato: c'è, ed è provato con 12 cicli di lr10 in `../lane-circuit/RISULTATI.md`;
- 12.634 registri e memorie che non arrivano a nessuna uscita: il compilatore li toglie, quindi non ci sono da confrontare;
- programmi di clienti: questo è scritto apposta per muovere il chip.

## 1. La corsa intera di lr10
La divisione fra le FPGA è `words-1`: il lavoro 3 ne ha provate altre e ha tenuto questa (`../more-splits/RISULTATI.md`).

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
| Corsa spezzata in 3 pezzi | uguale a quella intera |
| Corsa con un thread solo | uguale nei primi 5.000 cicli, i soli provati |

Il motore nuovo (`run_v4.cpp`) è provato prima su **1.300 chip a caso** da 1 a 8 FPGA, contro l'interprete del chip, 8 cicli ciascuno più 8 da registri a caso: 0 programmi sbagliati. Dei 2.000 programmi degli ultimi 1.000 chip, 176 li ha rifiutati il compilatore e non sono stati eseguiti. Un caso dei primi 300 era un errore della prova, non del motore: corretto, e gli stessi 300 chip rifatti: 0 sbagliati (`results/first-300-random.txt`, `run5-random-1000-1299.txt`).

## 3. I ritardi dello scambio
Modelli di riferimento, che contano cicli veri, ritardi e pause. Si parte da uno stato della corsa, si va avanti e si confrontano uscite a ogni ciclo e tutto lo stato alla fine.

| Chip | Lo scambio dura | Cicli del chip | Valori | Pause |
| --- | --- | --- | --- | --- |
| 6 core, con e senza corsia, da 5 punti | il massimo che il programma sopporta (1.919, quello chiesto) | 500 per programma | uguali | **0** |
| | un ciclo in più | 500 | uguali | sì: 1 per punto con la corsia, 3 senza |
| | a caso, fino a 3 volte tanto | 500 | uguali | tante |
| **lr10 con la corsia**, dai cicli 30.000 e 60.000 | il massimo che il programma sopporta (1.992) | 60 | uguali | **0** |
| | un ciclo in più (1.993) | 60 | uguali | sì, 1 per punto |
| | a caso, fino a 3 volte 1.919 | 60 | uguali | tante |
| **lr10 senza corsia**, dagli stessi punti | il massimo che il programma sopporta (1.965) | 60 | uguali | **0** |
| | un ciclo in più (1.966) | 60 | uguali | sì: da 1 a 14 per FPGA in 30 cicli; su 68.360 cicli di motore, 35 in più |
| | a caso, fino a 3 volte 1.919 | 60 | uguali | tante |

**Che cosa vuol dire:** finché lo scambio sta entro quello che il programma sopporta, le FPGA non aspettano. Se dura di più i risultati restano giusti, il motore va solo più piano. Il numero non è una garanzia: il compilatore stesso, con il suo conto prudente, dice che lo scambio può arrivare a 2.585 cicli con la corsia e 2.588 senza.
Le pause sono contate con gli ingressi fermi e senza il programma host.

**Contro l'interprete del chip**, che non sa niente del compilatore: dagli stessi due punti, 50 cicli ciascuno, con e senza corsia. Uscite e tutti i 172.243 registri uguali a ogni ciclo; tutte le memorie uguali a un ciclo e alla fine. A ogni ciclo si confrontano le impronte, alla fine i valori uno per uno per nome: è meno del piano, che voleva i nomi a ogni ciclo. In quei 50 cicli cambiano 15.005 e 19.741 registri, 546 e 670 memorie.

La prova con i ritardi senza corsia al primo tentativo non è finita nelle 6 ore di GitHub: due modelli insieme vogliono 15,3 GB su una macchina da 16 (da soli 7,6, MISURATO, `results/memory-delays.txt`), e molto probabilmente la macchina passava il tempo a spostare memoria su disco. Rifatta con un caso per macchina: 6 casi finiti, da 2 ore e mezza a poco più di 3 ore ciascuno (`results/run4-*`).

## 4. Il programma host vero, 8 FPGA simulate
Il programma senza corsia, caricato dal caricatore in C e comandato dal programma host, con lotti e crediti che arrivano con ritardi a caso.

| Chip | Cicli dal reset | Esito |
| --- | --- | --- |
| 6 core | tutti: 83.479, con 3 serie di ritardi | uscite uguali a ogni ciclo; alla fine 13.847 registri e 780 memorie uguali |
| **lr10** | 12.000, una serie di ritardi | uscite uguali a ogni ciclo; alla fine 172.243 registri e 9.773 memorie uguali |

Le prove del programma host nel repository arrivavano a 3 FPGA; un revisore ne aveva provate 8 su chip piccoli. Le FPGA qui sono il modello in C++ del core v4, non il circuito.
Le prove della tabella sono del 26/12, prima di sera. La sera sul ramo comune sono cambiati il modello, il caricatore e il programma host. Con il codice del 27/12 ho rifatto due pezzi corti: 6 core per 12.000 cicli e lr10 per 2.000. Tutto uguale (`results/run5-host-today-*.txt`).

## 5. Gli errori si vedono?
| Guasto messo apposta | Quanti | Visti |
| --- | --- | --- |
| Un bit di un registro cambiato, 6 core | 10, in tutti e due i programmi | **tutti**, al ciclo giusto. I soli bus ne vedono 3 |
| Un bit di un registro cambiato, lr10 | 3, in tutti e due i programmi | **tutti**, al ciclo giusto |
| Una istruzione che calcola un'altra cosa, 6 core | 50, 25 per programma | 25 dalle impronte dei registri; i soli bus ne vedono 12. Gli altri 25 in questa corsa non cambiano niente: stesso stato finale, stesse uscite |
| Una riga cambiata nelle impronte di Verilator, lr10 | 1, in tutti e due i programmi | sì |
| Lo script della corsa intera, sul 6 core senza corsia: corsa che non finisce, ultimi cicli, primi cicli o memoria diversi, programma scambiato | 5 | 5; i primi 4 anche rilanciando |

**Nessun guasto ha cambiato le uscite o lo stato finale senza farsi vedere dalle impronte.**

## 6. Che cosa resta di `../compilatore-v4/PASSAGGIO.md` §5
| Punto | Oggi |
| --- | --- |
| Ogni ciclo uguale all'interprete sul modello Python, sul modello C++ e sul circuito, con 2-8 FPGA | **Fatto**, da tre lavori insieme. Python: fino a 8 FPGA (`../multi-fpga/RISULTATI.md` §4). Circuito vero in Verilator, confrontato a ogni ciclo con il modello C++: 200 programmi senza corsia con 2-4 FPGA (là), altri 200 con 1-8 FPGA sul circuito con la corsia, 171 dei quali la usano (`../lane-circuit/RISULTATI.md`, T3). Modello C++ con 8 FPGA e programmi lunghi: qui (§4). I numeri provati sono 1, 2, 3, 4, 6 e 8: con 5 e 7 FPGA nessuno dei tre |
| Il caricatore accetta i programmi compilati, i limiti li dice il compilatore | **Fatto senza corsia** (lr10 e 6 core, caricatore in Python e in C), e **fatto con la corsia** in `../host-lane/RISULTATI.md`: lr10 da 2.064 cicli. Il programma da 2.046 della corsa intera non ci è ancora passato |
| Il periodo non è più lungo di quello calcolato | **Fatto:** 0 pause finché lo scambio sta nel limite, nei modelli (§3) e sul circuito, a ingressi fermi e tolto il primo ciclo di ogni partenza. Con ingressi nuovi a ogni ciclo sul circuito pause ce ne sono (`../multi-fpga/`, `../lane-circuit/`) |
| Senza le opzioni nuove i programmi escono come prima | **Fatto:** `golden.py` rilanciato oggi, 753 casi su 753 uguali (`results/golden.txt`) |
| Prove, guasti, regole e cambiamenti a macchina, con pezzi nuovi per il codice nuovo | **In parte:** 87 guasti su 87 visti per il codice nuovo (`../multi-fpga/RISULTATI.md`). I cambiamenti a macchina di `coverage_check.py` guardano la cartella vecchia: per `multi-fpga/` non ho trovato una prova così |
| Revisioni gstack ed esterno puliti | **In parte.** Per `../multi-fpga/`, il compilatore di questi programmi, i revisori esterni ci sono; la `review` di gstack sul codice non c'è (in `../multi-fpga/gstack/` ci sono solo revisioni di piano). Per questo lavoro: §7 |
| Risultati, `CONSEGNA.md` e il foglio aggiornati | **Manca:** `PASSAGGIO.md` e `CONSEGNA.md` dicono ancora che questo lavoro non è partito. Sono file di un altro lavoro: qui non li ho toccati |

**Quindi restano tre cose:** la `review` di gstack sul codice di `multi-fpga/`, i cambiamenti a macchina sullo stesso codice e i due fogli da aggiornare. Sono di un altro lavoro. I due programmi di qui sono provati per conto loro, dai valori.

## 7. Revisioni
Un giro è gstack più un revisore esterno nuovo. Voti: critici / alti / medi / bassi.

| Giro | gstack | Revisore esterno |
| --- | --- | --- |
| Piano | 0 / 3 / 6 / 2 (`gstack/01`) | 0 / 0 / 5 / 2, pulito (`gstack/01b`) |
| Codice, 1 | 1 / 1 / 5 / 4 (`gstack/02`) | 0 / 1 / 1 / 3 (`gstack/02b`) |
| Codice, 2 | 0 / 1 / 3 / 3 (`gstack/03`) | 0 / 1 / 1 / 0 (`gstack/03b`) |
| Codice, 3 | 0 / 0 / 0 / 4, **pulito** (`gstack/04`) | 0 / 0 / 0 / 0, **pulito** (`gstack/04b`) |
| Risultati, 1, con il codice cambiato dopo | 0 / 0 / 5 / 8, pulito (`gstack/05`) | 0 / 1 / 1 / 4 (`gstack/05b`) |
| Risultati, 2 | 0 / 1 / 0 / 5 (`gstack/06`) | 0 / 1 / 0 / 1 (`gstack/06b`) |
| Risultati, 3 | 0 / 0 / 0 / 2, **pulito** (`gstack/07`) | 0 / 1 / 1 / 1 (`gstack/07b`) |
| Risultati, 4 | 0 / 0 / 0 / 1, **pulito** (`gstack/08`) | 0 / 0 / 0 / 1, **pulito** (`gstack/08b`) |

Dopo l'ultimo giro pulito del codice alcuni script sono cambiati ancora: sono stati riletti nei giri dei risultati.
Il critico: lo script della corsa lunga poteva dire "uguale" anche se il test non finiva mai. Corretto prima di lanciarla, e provato (§5, ultima riga). I tre alti dei risultati sono dello stesso tipo: frasi sbagliate sullo stato di altri lavori (due prove dette mancanti e già fatte, una revisione detta fatta e mancante). Nessuno riguarda la prova di lr10. Per questo ho cambiato metodo: ogni riga del §6 è stata ricontrollata sui file di oggi, non sui riassunti. Nel motore nessun calcolo sbagliato; due difetti bassi, corretti. Il basso del giro 4 era una parola ("mattina"), corretta come chiesto dai due revisori.
