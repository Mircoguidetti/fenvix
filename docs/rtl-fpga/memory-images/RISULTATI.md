# Memorie riempite da file: risultati (25/12/2026)

**In breve.** Sì, funziona da un capo all'altro, in copia. Un circuito con `$readmemh` o `$readmemb` passa dal traduttore, dal compilatore (1 e 2 FPGA) e dai modelli, ed è uguale a Verilator dal ciclo 0. Lo stesso programma compilato gira con un altro file senza ricompilare. Dove cambiare il file darebbe valori sbagliati, il programma lo dice e si ferma. **Aggiornamento del 25/12:** le modifiche da 1 a 6 sono innestate ([INNESTO-A.md](INNESTO-A.md), [INNESTO-B.md](INNESTO-B.md)); resta la 7, il traduttore, che apre per ultimo ([PASSAGGIO.md](PASSAGGIO.md)).

Le modifiche portate sui file di oggi, e che cosa manca per innestarle, sono in [PREPARAZIONE-INNESTO.md](PREPARAZIONE-INNESTO.md); questa pagina resta sui file del commit c63cefc3.

La regola è in [PIANO.md](PIANO.md). I programmi, i circuiti e i comandi sono in `lab/rtl-fpga/memory-images/` (`README.md`).

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con una prova che si può rilanciare:** tutto quello che è nella tabella qui sotto, sui file del commit c63cefc3 e sul traduttore del commit 30076969.

**NON verificato:**
- niente è girato su una FPGA vera, né sul core scritto in Verilog: le prove finiscono nei modelli Python e C++ e nella libreria dell'host con una macchina finta;
- memorie più grandi di 64 KiB per core: fuori dall'incarico, il compilatore si ferma come oggi;
- la corsia con più di una FPGA: nessun compilatore la scrive ancora;
- `quota-scambio/prove.py`: vuole i file di una compilazione grande che non sono nel repository. Usa i lettori chiusi, quindi con un'immagine si ferma;
- i guasti messi nel Verilog del core (`core-v4/guasti4.py`: rifatti 6 su 179, visti; `core-v4-shell/guasti_cl4.py`, `fase3/banco/test_guasti_rtl.py`): quel Verilog non è cambiato;
- i guasti sulle righe che non abbiamo cambiato (`coverage_check.py mutants` e `reasons` del compilatore v4, il resto di `mutations.py` della corsia): li rifà il padrone dopo l'innesto;
- le modifiche sui file di domani: i padroni nel frattempo cambiano i loro file. `build_tree.py --at COMMIT` dice subito se una modifica non ci sta più.

## Le prove
| # | Prova | Risultato |
| --- | --- | --- |
| 1 | lettore dei file contro Verilator 5.054 | 4.000 file a caso e 23 casi strani: 0 diversi; 15 guasti messi apposta, 15 visti |
| 2 | 40 circuiti piccoli, uno per forma, traduttore, interpreti, 1 e 2 FPGA, modelli Python e C++, dal ciclo 0 | 0 sbagliati |
| 3 | PicoRV32 con la memoria dentro, fino alla fine del programma (481.540 cicli) | uguale nell'interprete e nel modello C++ con 1 e 2 FPGA; una lettura anticipata della memoria con l'immagine |
| 4 | la stessa compilazione con un secondo file | PicoRV32 (481.294 cicli) e i circuiti: uguali a Verilator rilanciato con quel file, o fermi dove la memoria è `fixed` |
| 5 | `rom_reg` | 68, 51, 34, 17 con il primo file e 1, 2, 3, 4 con il secondo, con 1 e 2 FPGA |
| 6 | chi non conosce le immagini si ferma: lettori di oggi, caricatori, programmi compilati prima | 156 casi, 0 errori |
| 7 | guasti messi apposta nella catena, uno alla volta | 50 guasti, 50 visti per il motivo giusto |
| 8 | circuiti senza immagini, prima e dopo la modifica, byte per byte | 273 circuiti, 0 diversi: 218 arrivano fino ai programmi del core v4 e della corsia, gli altri si fermano nello stesso punto e con lo stesso messaggio di prima; prima delle ultime correzioni anche tutti i 3.269 nel solo traduttore, 0 diversi |
| 9 | core v4 e corsia (`isa` 104 e 105) | 62 programmi, 0 errori |
| 10 | libreria dell'host | 31 programmi, 0 errori; 104 guasti (`host_faults.py`: 75 sulle righe cambiate e i 29 scritti a mano dal padrone): 101 visti, 3 che non cambiano niente (il motivo è in `known-faults.txt`) |
| 11 | guscio per UVM, 1 e 2 FPGA | 0 errori |
| 12 | le prove che ogni padrone ha già, sui file cambiati | 60 programmi di prova passati, in 69 modi di lanciarli; uno non si può rifare qui (`quota-scambio/prove.py`, vedi sopra) |
| 12b | i programmi di guasti dei padroni, sulle righe cambiate | compilatore v4 90 guasti e compilatore della corsia 17, tutti quelli delle righe cambiate; modello della corsia 362, tutti quelli dei suoi due programmi (2 fermati da tempo o memoria); traduttore 130, un campione di uno su 40. Visti, o con il motivo scritto nell'elenco del padrone. Hanno trovato righe nuove senza una prova loro in quattro cartelle: le prove sono nelle modifiche |
| 13 | prova d'apertura: ogni strada del codice | 292 strade: 187 chiuse, 38 aperte, 67 a parte con il motivo; 0 fuori elenco, tutte le prove passano. Sui file di prima della modifica fallisce, come deve |
| 14 | le tappe dell'innesto: con solo le prime modifiche, chi lavora senza immagini va avanti come prima e chi le riceve si ferma | 6 tappe, 126 prove, 0 sbagliate |

## Che cosa si può fare e che cosa no
- **File scritto nel circuito:** si traduce e basta. Il percorso e l'impronta del file restano nel circuito e nel programma.
- **Un altro file, senza ricompilare:** `load_image(NOME, FILE)` prima del ciclo 0, per nome della memoria.
- **Memoria vuota da riempire da fuori** (come `--meminit` di OpenTitan): la traduzione vuole `--loadable NOME`, se no una memoria che nessuno scrive sparisce come oggi.
- **`fixed`:** il file non si può cambiare quando un valore del circuito è già stato calcolato da quel contenuto e il programma non sa rifarlo: per esempio `first = mem[0]` dopo `$readmemh`, due file nella stessa memoria, un `initial` che cambia il contenuto. Il programma gira giusto con il suo file; con un altro si ferma, e va ricompilato.
- **Ci fermiamo dove Verilator va avanti:** file che manca, cifre `x` o `z`.

## La consegna
Sette modifiche in `lab/rtl-fpga/memory-images/patches/`, da applicare in ordine. Per ognuna la prova da lanciare è nel `README.md` della cartella.

| # | Che cosa | Di chi |
| --- | --- | --- |
| 1 | contratti FNX-IR, lettori, interpreti | thread del traduttore, dentro R2 |
| 2 e 3 | compilatore e modelli, **insieme** | thread del compilatore |
| 4 | guscio e nomi per UVM | `g1-g2` |
| 5 | modello v4, corsia, loro contratti | chi fa il formato v4 (A3) |
| 6 | libreria dell'host, contratti ISA e CL | programma host (H1) |
| **7** | **il traduttore apre** | thread del traduttore, per ultimo, dopo la prova d'apertura |

Una strada in ritardo non blocca le altre: resta chiusa e si ferma con un messaggio.

**Come sta oggi (25/12, ramo `claude/agenti` al commit df7d2181):** le modifiche da 1 a 6 entrano così come sono, anche al commit 460904c7 di poche ore dopo; al primo le fermate (125 casi) e i 49 test del compilatore della corsia passano. La 7 no: è fatta sul traduttore del commit 30076969, che in quel ramo non c'è ancora, e anche sul ramo del traduttore (`claude/project-thread-onealv`, commit 12ba1816) non entra più in `check.py`, `execute.py` e `netlist.py`. Il suo thread la deve riportare a mano. `lavori-lanciabili/memory_check/early_reads.py` è un file nuovo: va aggiunto in `proofs/paths.txt` prima dell'apertura.

## Che cosa è cambiato rispetto al piano
- **`fnxm_scrivi_m` non c'è:** il contenuto entra con il file del programma, quindi il modello C++ non ha bisogno di una funzione per scrivere le memorie. Una porta in meno da sorvegliare.
- **Il lettore C++ di oggi resta chiuso** ai programmi con immagini; ne apre uno chi chiama la funzione nuova `fnxm_carica_images`.
- **L'host riceve i valori, non il file** (`fnxrt_image`): il lettore dei file resta uno solo, quello confrontato con Verilator.
- **UVM:** funziona il file scritto nel circuito. Un'immagine data per nome lì si ferma, perché il guscio controlla l'impronta del suo programma. Il confronto a caso della fase 1 non conosce le immagini: per fare il guscio serve `--senza-confronto`.
- **`compile_lane.py` è aperto** (era facoltativo). `emit_v5.py` non cambia, quindi nei programmi della corsia senza immagini nessuna memoria si può depositare: manca `loadable`, che va aggiunto dal padrone se serve.
- **Due porte in più da chiudere, trovate dalle prove:** `blocco()` e `scritture()` di `core-v4/modello/carica4.py`, che caricano la memoria a 0.
- **Un latch aperto al tempo 0 che legge una memoria** la rende `fixed`.
- **Lo stesso file in due memorie, e una non si può cambiare o diventa registri:** anche l'altra è `fixed`. Cambiarne una sola darebbe valori diversi da Verilator, e l'avviso poteva perdersi (trovato dai revisori, in due giri). Vale anche se il file ha due nomi per un collegamento. Se si possono cambiare tutte e due cambia solo quella nominata, con un avviso, anche nella libreria dell'host.
- **Una memoria piccola con valori iniziali scritti nel codice, senza file,** resta fatta di registri come oggi: così continua a passare anche dove le immagini sono ancora chiuse.
- **Gli avvisi si vedono sempre:** se chi carica un'immagine non li chiede, escono sullo schermo.

## Da sapere, fuori da questo lavoro
- Il guscio di UVM non accetta il nome del clock che scrive il traduttore nuovo (`fnx_clock_base`): nella prova l'ho cambiato in `clk`. Va sistemato quando UVM userà il traduttore nuovo, con o senza immagini.
- Per i depositi in un programma v4 scritto prima di questa modifica manca `loadable`: la memoria si rifiuta. È voluto: prima, 5 programmi di prova su 33 davano valori sbagliati senza avviso (misura del revisore, `CONTROLLO-24-12-memorie.md`).

## Revisione
Skill gstack `review` completa e un revisore esterno nuovo a ogni giro (un'altra istanza di Claude, che riceve solo i file e la domanda; Codex non è installato). Il dettaglio è in [gstack/03-review.md](gstack/03-review.md).

| Giro | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 | 0 | 1 | 2 | 2 | corretti |
| 2 | 0 | 2 | 0 | 1 | corretti |
| 3 | 0 | 1 | 2 | 2 | corretti |
| 4 | 0 | 0 | 1 | 1 | pulito, corretti lo stesso |
| 5 | 0 | 0 | 0 | 1 | pulito |
| 6, su questi risultati | 0 | 1 | 0 | 2 | corretti |
| 7, sulle aggiunte | 0 | 1 | 1 | 3 | corretti |
| 8, sulle correzioni | 0 | 0 | 0 | 2 | pulito, corretti lo stesso |

Il basso del giro 5 resta scritto e non corretto: con molti `pacchi` il caricatore è lento, ma giusto, e oggi nessun compilatore li scrive.
