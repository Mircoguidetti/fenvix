# Memorie più grandi di 64 KiB: risultati (25/12/2026)

**In breve.** Sì, funziona, in copia. Una memoria da 131.072 × 76 bit con un'immagine, divisa in 20 pezzi, è uguale a Verilator dal ciclo 0, con 1 e con 2 FPGA. Un secondo file si carica senza ricompilare. Da fuori la memoria resta una, con il suo nome. Su PicoRV32 con la memoria dentro, passare da 64 KiB a 1 MiB allunga il ciclo del chip di circa un quarto con 1 FPGA. **Niente è stato innestato:** le modifiche sono pronte, divise in sei, e vanno dopo quelle delle memorie da file.

La forma scelta e quelle scartate sono in [PIANO.md](PIANO.md). Programmi, circuiti e comandi sono in `lab/rtl-fpga/big-memories/` (`README.md`).

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con una prova che si può rilanciare:** quello che è nella tabella qui sotto, sui file del commit c63cefc3 con le sette modifiche di `memory-images` e il traduttore 30076969. In più, le prove dei valori e quelle dei padroni anche sul ramo comune del mattino del 25/12 (73e28dc2), che ha il compilatore nuovo con i lotti. Nel frattempo il ramo comune è andato avanti: come sta adesso è scritto in fondo, in "La consegna".

**NON verificato:**
- niente è girato su una FPGA vera, né sul core v4 scritto in Verilog. Il core in Verilog della fase 3 è girato su un circuito solo (`no_image`, 40 cicli: uguale); l'host è provato con una macchina finta;
- **la velocità va rimisurata dopo A3** (il formato v4 nel compilatore): qui è contata in cicli della FPGA per ciclo del chip (VCPL), dal compilatore prima dei lotti, su un chip solo (PicoRV32);
- memorie più grandi di quello che sta in **una** FPGA: tutti i pezzi di una memoria stanno insieme, e se i core con memoria non bastano il compilatore si ferma con un messaggio;
- la corsia con più di una FPGA: nessun compilatore la scrive ancora;
- una FPGA sola di un programma con una memoria tagliata (`esegui.py --fpga` del compilatore): si ferma, non è adattata. Il programma intero gira;
- un guasto del compilatore non lo vede nessuna prova, né prima né dopo le mie modifiche: il limite dei decimali di `--row-cost` spostato di poco, da 10⁹ a 11⁹ (se il limite si toglie, `test_batches.py` lo vede). Basterebbe provare un costo di 0,0000000005. Non è una riga mia: è scritto qui per il suo padrone, non l'ho cambiata.

## Le prove
| # | Prova | Risultato |
| --- | --- | --- |
| 1 | 131.072 × 76 bit con un'immagine contro Verilator 5.054, 200 cicli dal ciclo 0, letture e scritture ai due lati di ogni confine; la memoria intera confrontata a metà e alla fine | 0 differenze: compilatore v4 e fase 2 con 1 e 2 FPGA, corsia con 1. Con 2 FPGA c'è una lettura anticipata della memoria divisa |
| 2 | 11 circuiti, uno per forma (fra cui profondità dispari, più porte, scritture a byte, solo lettura, indirizzo stretto, sola larghezza, due memorie grandi, senza immagine) | 55 programmi (compilatore v4 e fase 2 con 1 e 2 FPGA, corsia), 200 o 300 cicli, la memoria intera a metà e alla fine: 0 differenze |
| 2b | circuiti a caso con banchi da 2 a 64 voci, tutte le voci toccate | interprete 5.300 circuiti, compilatore v4 466, fase 2 466, corsia 290, fase 3 6: 0 sbagliati. Altri 150 per compilatore v4, fase 2 e corsia sul ramo comune del mattino: 0 sbagliati |
| 2c | chi non chiede il taglio, e chi lo chiede ma non rimette insieme i pezzi | tutti fermi con un messaggio (29 casi; 22 chiamate di `prepara` trovate nel repository, 28 sul ramo comune di oggi) |
| 2d | con una memoria in ogni core, tante piccole e una grande a pezzi: se le piccole riempiono al massimo metà del posto che resta, il posto si trova (`placement.py`). Con i core quasi pieni il compilatore può fermarsi anche se un incastro c'è: ferma, non sbaglia | 20.000 elenchi a caso, 0 sbagliati; senza memorie tagliate la risposta è quella di prima |
| 3 | da fuori una memoria sola: guscio UVM e nomi, libreria dell'host (lettura, deposito a cavallo dei confini, fotografia, seconda immagine, anche con i controlli di memoria del compilatore C), modello del core v4, `run_model` di lr10 | 0 errori |
| 3b | 18 documenti con i pezzi sbagliati, davanti a 4 lettori | tutti rifiutati |
| 3c | i lettori di ieri davanti a un programma nuovo (fase 2, fase 3, C++, nomi UVM, host, v4, v5) e quelli di oggi che non conoscono i pezzi (`carica4`, `chip4`, `fast_run`) | tutti fermi |
| 4 | un secondo file senza ricompilare | uguale a Verilator rilanciato con quel file, in ogni strada della prova 1 e 2 |
| 5 | velocità | tabella sotto |
| 6 | circuiti senza memorie grandi, prima e dopo, byte per byte, in 9 strade | 1.130 circuiti del traduttore, 1.042 si traducono, 31 con un'immagine: 0 diversi, compresi i rifiuti; l'unico con una memoria grande è contato a parte |
| 6b | le prove che le cartelle toccate, e le principali che le usano, hanno già: quelle veloci dopo ognuna delle sei modifiche (`stages.py`), 71 prima e dopo, e altre 4 che esistono solo sul ramo comune del 25/12 (`every_test.py`; le altre che hanno il nome di una prova sono scritte lì, con il motivo) | nessuna ha smesso di passare: 71 su 71 sui file del commit c63cefc3, 75 su 75 sul ramo comune del mattino del 25/12 (73 su GitHub Actions, run 51768509395; quattro qui, due delle quali rifatte con più circuiti perché con pochi si fermano da sole, prima e dopo). Dentro ci sono i 216 casi del guscio UVM: 216 come attesi. I guasti del compilatore già scritti (`prove.py guasti`) sono tutti visti |
| 6c | un guasto alla volta in ogni riga nuova, visto dalle prove che restano ai padroni (`owners_faults.py`) | sul compilatore di oggi 93 righe rotte: 87 viste, 6 che non cambiano il risultato, scritte in `mutants.txt`; corsia 10 su 10; host 255: 245 visti, 3 che non fanno finire la prova, 1 che non si compila, 6 che non cambiano il risultato, scritti in `known-faults.txt`; nessuno sfuggito |
| 6d | un guasto alla volta in **ogni** riga dei tre file del compilatore che ho toccato (`fronte`, `compila4`, `controlla4`), anche nelle righe vecchie, su GitHub Actions (`coverage_check.py mutants`, run 51768509395) | 2.336 guasti, 2.333 visti; altri 104, che il padrone ha già elencato in `mutants.txt` con il motivo, non sono stati provati. Dei 3 sfuggiti, 2 li vedeva una prova di prima che avevo adattato: due prove nuove nella modifica 2 li vedono di nuovo, provato. Il terzo sfuggiva già prima (scritto sopra) |
| 7 | guasti messi apposta, uno alla volta: pezzo sbagliato, confine spostato di uno, immagine nel pezzo accanto, bit alto perso, fetta scambiata, abilitazione persa | 35 guasti, 35 visti per il motivo giusto |
| 8 | le modifiche una dopo l'altra: a ogni tappa una memoria grande o dà i valori di Verilator o si ferma | 6 tappe, 84 prove, 0 valori sbagliati. **La 2 e la 3 vanno nello stesso commit:** con la 2 da sola due prove del compilatore si fermano, perché girano sui modelli della 3 |

## Quanto rallenta
PicoRV32 con la memoria dentro, griglia di 12 × 8 core, memorie in un core su 4, dieci semi. Il numero è la mediana dei cicli della FPGA per un ciclo del chip: più basso è meglio. Cambiando solo il seme il numero si sposta dalla mediana fino al 5-10% (fra il più basso e il più alto c'è dall'8 al 21%), quindi differenze più piccole non dicono niente.

| Memoria | 1 FPGA | 2 FPGA, taglio dopo (scelto) | 2 FPGA, taglio prima | sola su una FPGA, dopo | sola su una FPGA, prima |
| --- | --- | --- | --- | --- | --- |
| 64 KiB | 533 | 612,5 | – | 578,5 | – |
| 64 KiB tagliata per prova | 533 (+0%) | 606 (-1%) | 564,5 (-8%) | 578,5 (+0%) | 578,5 (+0%) |
| 128 KiB | 566 (+6%) | 616,5 (+1%) | 597 (-3%) | 636 (+10%) | 636 (+10%) |
| 256 KiB | 602 (+13%) | 616,5 (+1%) | 613,5 (+0%) | 636 (+10%) | 657,5 (+14%) |
| 1 MiB | 663 (+24%) | 632 (+3%) | 720 (+18%) | 636 (+10%) | 735 (+27%) |

"Sola su una FPGA": il processore da una parte e la memoria dall'altra, il caso in cui le letture anticipate contano di più. Fra parentesi quanto più della memoria da 64 KiB nella stessa colonna.

- **Tagliare in due la stessa memoria da 64 KiB** non costa niente con 1 FPGA (533 e 533): costa la memoria più grande, che vuole più core e più messaggi.
- **Taglio dopo o prima delle letture anticipate.** Dopo (la scelta fatta) è meglio con 1 MiB e 2 FPGA (632 contro 720) e alla pari nelle altre misure vere: il suo caso peggiore è 616,5 contro 597 a 128 KiB, il 3%, meno della differenza fra due semi. "Prima" vince del 7% solo sulla memoria da 64 KiB tagliata per prova, che nella realtà non si taglia. La scelta resta.

## Trovato strada facendo
- **La libreria dell'host rifiutava un programma buono:** una memoria larga ma con meno di 32.768 voci (sola larghezza), se nessun core del programma usa tutta la sua memoria. Trovato dalla prova 3 e corretto.
- **Con una memoria in ogni core (il modo di serie del compilatore della corsia) le piccole prendevano i core vuoti uno alla volta** e per un pezzo pieno non ne restava nessuno: rifiutato un chip che stava in un quarto dello spazio. Trovato dal revisore e corretto; vale solo quando c'è una memoria tagliata, così gli altri circuiti hanno lo stesso programma di prima.
- **Alcune prove di altri si sarebbero fermate dopo l'innesto:** cercavano una riga cambiata (guasti dell'host, della fase 2, del compilatore con i lotti, 5 righe di `mutants.txt`) o ricordavano il rifiuto di ieri (una riga di `golden.txt` su 553). Trovato dalle revisioni; adattate nelle modifiche, e ora due programmi lo controllano da soli. Restano 5 guasti delle memorie da file (`memory-images/proofs/faults.py`), una cartella che non potevo cambiare: le righe nuove sono pronte in `ported/memory-images-faults.patch`, e con quelle i 5 guasti sono visti.
- **Due prove del compilatore non vedevano più un guasto vecchio:** usavano una memoria troppo grande per far fermare il compilatore, e adesso quella memoria si compila. Le avevo adattate, ma un guasto per una era sfuggito. Trovato mettendo un guasto in ogni riga; corretto con due prove nuove.
- **Il compilatore con i lotti conta le parole di ogni memoria per spargerle fra le FPGA:** una memoria grande va contata pezzo per pezzo, se no non cerca. È nella modifica 2 riscritta per lui.
- Il modello C++ dentro la prova copia tutte le memorie a ogni ciclo: con memorie da 1 MiB è lento quando gli si chiede lo stato intero. Non cambia i valori.

## La consegna
Sei modifiche in `lab/rtl-fpga/big-memories/patches/`, da applicare in ordine **dopo** quelle di `memory-images`. La prova di ognuna è nel `README.md` della cartella.

| # | Che cosa | Di chi |
| --- | --- | --- |
| 1 | regola (`split_memories.py`, nuovo) e contratti | contratti |
| 2 | compilatore | thread del compilatore |
| 3 | modelli Python e C++, **nello stesso commit della 2** | thread del compilatore |
| 4 | nomi e programma per UVM | `g1-g2` |
| 5 | modello v4 e compilatore della corsia | chi fa il formato v4 (A3) |
| 6 | libreria dell'host | programma host |

**Come sta oggi** (`graft_check.sh`, 25/12 pomeriggio, ramo comune 121dcd01: compilatore con i lotti, prime tre modifiche delle memorie da file, innesto dei 324 core):
- **l'ordine:** le mie vanno dopo l'innesto B delle memorie da file (la 4, la 5, la 6 e `host-v4.patch`, tutto insieme: `PASSAGGIO.md`), e B aspetta il programma host. Prima di B non si innesta niente;
- in copia, dopo la 4, la 5 e la 6, le mie entrano tutte e sei. La 1 e la 2 sono riscritte per il ramo di oggi, in `ported/`; le altre quattro sono quelle di `patches/`. Che entrino anche con `host-v4.patch` l'ha provato il revisore dell'ottavo giro. I due rami ancora in corso (traduttore, programma host) non vanno in conflitto per causa loro;
- i valori li ho rifatti sul ramo comune del mattino (73e28dc2): 55 programmi contro Verilator, UVM, host, core v4 e vecchi lettori (50 passi), 200 circuiti a caso della corsia: 0 sbagliati. Su 121dcd01 ho rifatto un campione: il circuito da 131.072 × 76 bit contro Verilator (compilatore v4 con 2 FPGA, corsia con 1), il modello del core v4 su due circuiti, e 14 delle 75 prove dei padroni, prima e dopo: core v4, corsia e il suo compilatore (che usano i file cambiati dai 324 core), i lotti, i guasti del formato v4 e `prova_x.sh`. 0 sbagliati, nessuna ha smesso di passare;
- la 7 delle memorie da file (il traduttore) non entra ancora, per conto suo: è già noto al suo thread. Senza la 7 le memorie grandi **senza** immagine funzionano lo stesso.

## Revisione
Tutto in [gstack/03-review.md](gstack/03-review.md). Skill gstack `review` completa e un revisore esterno nuovo a ogni giro.

| Giro | Critici / alti / medi / bassi | Esito |
| --- | --- | --- |
| 1 | 0 / 0 / 2 / 1, e 4 punti del lettore gstack | pulito |
| 2 | 0 / 2 / 2 / 1 | non pulito |
| 3 | 0 / 0 / 3 / 3 | pulito |
| 4 | 0 / 0 / 1 / 2 | pulito |
| 5 | 0 / 0 / 2 / 3 | pulito |
| 6 | 0 / 0 / 1 / 1 | pulito |
| 7 | 0 / 0 / 0 / 4 | pulito |
| 8 | 0 / 0 / 0 / 4 | pulito |
| 9 | 0 / 0 / 0 / 2 | pulito |
| 10 | 0 / 0 / 0 / 1 | pulito |
| 11 | 0 / 0 / 0 / 0 | pulito, niente da correggere |

Nessun giro ha trovato un valore sbagliato. Deciso da Claude, da rivedere: la forma del taglio (fette da 16 bit, poi banchi) e il taglio **dopo** le letture anticipate.
