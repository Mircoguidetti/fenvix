# Memorie più grandi di 64 KiB: l'innesto nei file veri (25/12/2026)

**In breve.** Le sei modifiche sono nei file veri. Una memoria più grande di 64 KiB ora si compila: è divisa fra più core, e da fuori resta una sola. Un chip senza memorie grandi ha lo stesso programma di prima, byte per byte. **Un circuito Verilog con `$readmemh` si ferma ancora** nel traduttore: manca l'innesto C delle memorie da file. Una memoria grande senza contenuto iniziale funziona già adesso.

Parole usate: **innesto** è portare nei file veri una modifica già provata in copia; **ramo comune** è `claude/agenti`; **immagine** è il contenuto iniziale di una memoria; **pezzo** è la parte di memoria che sta in un core; **impronta** è un codice che cambia se il file cambia; **scambio** è quello che fa passare i dati fra le FPGA.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:** quello che è nella tabella, sul ramo comune al commit bb6db3f5 (innesto B delle memorie da file, 324 core, programma host v4, attacco a UVM) con le modifiche sopra. Le prove che partono dal Verilog con un'immagine usano una copia con in più il traduttore dell'innesto C, come ha fatto l'innesto B. Dopo l'ultima unione (`df25dcc4`, registri scritti per nome) è stato verificato quello che è nella sezione che ne parla.

**NON verificato:**
- dopo l'ultima unione: `uvm-registers` sul Rocket piccolo e su PicoRV32 con 2 FPGA, e le sue parti `firtool`, `p0p1` e `g3`;
- niente su una FPGA vera, né una memoria a pezzi sul core v4 scritto in Verilog: `carica4.py` e `host-v4` la rifiutano e dicono perché;
- una memoria a pezzi nell'attacco a UVM (`uvm-attach`) dentro una simulazione intera: il chip di prova non ne ha. Il revisore ha provato lettura e scrittura da sole (409 scritture ai due lati dei confini, 0 sbagliate);
- la velocità, da rimisurare quando il compilatore darà il formato v4;
- quello che era già scritto in [RISULTATI.md](RISULTATI.md): più di una FPGA per memoria, corsia con più FPGA, `esegui.py --fpga`.

## Le prove
| Prova | Risultato |
| --- | --- |
| `verilog.py`: dal Verilog, contro Verilator, tutta la memoria a metà e alla fine | 11 circuiti, 66 passi, 0 sbagliati |
| `small.py`: circuiti a caso con banchi piccoli, semi nuovi | compilatore v4, fase 2 e corsia, 100 ciascuno: 0 sbagliati |
| `outside.py`: UVM, host, modello v4, documenti sbagliati, lettori di prima | 50 passi, 0 sbagliati |
| `callers.py`, `readers.py`, `runner.py`, `placement.py` | 29 arresti giusti; 3 lettori di `.fnxm` si fermano e 8 programmi C++ si compilano; 0 errori; 20.000 elenchi, 0 sbagliati |
| `same.py`: circuiti senza memorie grandi, contro il ramo comune di un attimo prima | 0 diversi, in tutte le strade |
| `faults.py`: errori messi apposta | 35, 35 visti |
| memorie da file (`memory-images/proofs`): circuiti, valori con 1 e 2 FPGA, UVM, corsia, host, uguali a prima; arresti (`--graft 6`) | 0 errori; 125 arresti, 0 errori; 68 errori messi apposta, 68 visti |
| chip vero 3×3 (6 core RISC-V), `hard_states.sh`: motore contro interprete da stati difficili | 20.000 stati, 0 differenze; `test_hard_states.sh` passa |
| lo stesso chip con l'attacco a UVM (`uvm-attach/check.sh`), con Verilator accanto a ogni ciclo nelle corse buone | uguale al banco di oggi: 3 corse buone su 3, 7 con un guasto su 7; tutte e 10 con le stesse impronte salvate prima dell'innesto |
| prove dei padroni prima e dopo (`every_test.py`, 75) | nessuna ha smesso di passare. Tre su GitHub si fermavano prima e dopo perché lì manca la storia di git: rifatte qui, passano |
| guasti in ogni riga nuova: compilatore, corsia, libreria dell'host | 93, 10 e 255: nessuno sfuggito. 6 del compilatore e 6 dell'host non si possono vedere, e sono già negli elenchi dei padroni con il motivo |
| guasti in **ogni** riga di `fronte`, `compila4`, `controlla4`; guasti già scritti (`prove.py guasti`) | 2.336 provati, tutti visti; altri 104 sono già dichiarati in `mutants.txt` con il motivo; tutto bene |
| corsia (`lane-compiler/README.md`): `tests.py`, P1, P2, P3, P5, P6, P9 | tutte passate (`tests.py` 49 su 49) |
| corsia, PicoRV32 intero (P1, P5, P6, P7, P8) | uguale a Verilator per 621.533 cicli, fino a "ok" |
| corsia, Rocket piccolo intero (P1, P5, P7, P8) | uguale a Verilator per 24.000 cicli, e le altre passano |
| `g4/prova_g4.sh`, Rocket piccolo nel guscio UVM | 21.540 cicli, 0 diversi dal chip; i tre errori messi apposta si vedono |
| corsia, P4: guasti in ogni riga del suo compilatore | 1.299: 1.201 visti, 7 non finiscono mai, 17 non si compilano, 74 già dichiarati uguali con il motivo; 0 sfuggiti |
| `host-v4`: caricatore, 3.000 sequenze sul modello, mappa, 24 reset, PicoRV32 intero, circuito intero (100 sequenze, 100 con accessi persi, PicoRV32 per 3.000 cicli) | tutte giuste |
| `host-v4`, guasti messi apposta | 133, 133 visti |
| scambio (`run_tests.py`), tutti i gruppi | tutti passati, 0 programmi sbagliati |
| impronte rifatte dopo le prove: `cl-v4-exchange/sources.txt` (4 file cambiati, 2 aggiunti), `lane-compiler/sources.txt` (12 cambiati, 1 aggiunto) | con un file cambiato dopo, i due controlli si fermano |

Corse su GitHub: 51826867341 (fermata da me quando restavano solo prove già fatte qui o da rimettere in fila) e 51850598687.

## Che cosa ha trovato questo innesto
Le sei modifiche sono entrate come erano, tranne una frase di `ISA.md` rimessa al suo posto a mano. Ma dopo le prove in copia erano arrivati programmi nuovi, che non conoscevano le memorie a pezzi:
- **`uvm-attach/attach_engine.cpp` e `unseen-faults/hard_states.cpp` non si sarebbero più compilati.** Il primo ora sa leggere e scrivere i pezzi; il secondo si ferma e lo dice.
- **`unseen-faults/fault_effect_2.py` apriva una memoria a pezzi senza accorgersene** (medio, trovato dal revisore): su un caso costruito apposta diceva "ha effetto" di un guasto che non ne ha. Ora si ferma e lo dice, come `fault_effect.py` e `faults_probe.py`, che prima davano un errore senza spiegazione. Per non cercarli a mano ogni volta c'è `readers.py`: cerca chi nomina la sezione delle memorie di quel file (`MEM`), e fallisce se ne spunta uno nuovo; e compila i programmi C++ che usano `motore.cpp`, tranne i due banchi di `fase3/banco`, dove controlla che non guardino le memorie. È un aiuto, non una garanzia: chi legge quella sezione senza scriverne il nome non lo trova.
- **`host-v4`** ora dice perché rifiuta una memoria a pezzi, con la sua prova e il suo guasto.

## L'ultima unione: i registri scritti per nome (UVM)
Finite le prove qui sopra, nel ramo comune è entrato il lavoro sui registri scritti per nome (`uvm-registers`, unione `df25dcc4`). Due file cambiati da tutti e due, `g1-g2/nomi.cpp` e `g1-g2/programma.py`, si sono uniti senza conflitti. Prove rifatte sui file uniti:

| Prova | Esito |
|---|---|
| `readers.py` | si è fermato su due programmi nuovi, `g1-g2/deposit_check.py` e `.cpp`: lì `MEM` è una riga di un loro elenco, la memoria la leggono con `nomi.cpp`, che i pezzi li conosce. Messi nell'elenco con il motivo |
| `by_name.sh`, nuovo: registri letti e scritti per nome su un circuito con una memoria in due pezzi | 1 e 2 FPGA: 200 cicli, 130 e 95 scritture, circa 410.000 bit uguali a Verilator (con 2 FPGA il registro `pc`, che dà l'indirizzo a una lettura anticipata, si può solo leggere). Con un motore che scambia i due pezzi, `genera.py` si ferma |
| `outside.py`, tutti i passi | 50, 0 sbagliati |
| `callers.py`; le due impronte | 29 arresti giusti, 0 errori; tutte e due passano |
| prove dei padroni: `g1-g2` (nomi, largo, x, segno, largo_piu) e `uvm-registers` (regole, messaggi, collegamenti, accessi a caso, modello dei registri, fronte di discesa, guasti messi apposta) | tutte passate: 23 corse, e 76 guasti messi apposta su 76 come attesi. PicoRV32 con accessi a caso: 3.000 cicli. I circuiti `c1` e `c2` li ha rifatti il revisore G: 2.000 cicli ciascuno, uguali |
| programmi e gusci di `genera.py` senza memorie grandi, contro `df25dcc4`: `dev` e PicoRV32 con 1 e 2 FPGA, `early` con 2 | uguali: cambia solo il nome della cartella scritto nel guscio |
| `faults.py` | 35 errori messi apposta, 35 visti |
| memorie da file: `uvm.py`, arresti e guasti (`--graft 6`) | 1 e 2 FPGA, 0 errori; 125 arresti giusti; 68 errori messi apposta, 68 visti |
| Rocket piccolo nel guscio UVM (`g4/prova_g4.sh small`), su GitHub, corsa 51860979478 | 21.540 cicli, 0 diversi dal chip; i tre errori messi apposta si vedono |
| `prova_semi` e `prova_comb_rotto` di `g1-g2`, prima e dopo, stessa corsa | passano tutte e due prima e dopo |
| `prova_casi` di `g1-g2` | 216 casi, 216 come attesi |
| `same.py` contro `df25dcc4`, un circuito su 24 di quelli di prova | 0 diversi in tutte le strade |

Non rifatte: quelle scritte in cima. Le altre prove della prima tabella non usano `g1-g2`, l'unica cartella in cui i file arrivati cambiano qualcosa che c'era già.

## Che cosa cambia per chi lavora nel ramo comune
- In un programma compilato una memoria può avere `banco` e `pezzi` al posto di `fpga`, `core` e `base` (`ISA.md` §6). In Python si passa da `split_memories.py`; in C++ `Memoria` non ha più `core` e `base`: si usa `dove(W, voce, parola)`.
- Chi legge `memorie` senza conoscere i pezzi si deve fermare.
- `prepara` rifiuta ancora una memoria grande, se non si chiede `split=True` e poi `split_memories.join`.

## Limiti che restano, non corretti
- Un campo in più, sconosciuto, in una memoria a pezzi: i modelli Python rifiutano il programma, la libreria in C lo ignora, come fa già con le memorie intere. Nessun valore sbagliato (trovato dal lettore gstack).
- `genera.py` confronta da solo 8.000 cicli con Verilator e a ogni ciclo guarda tutta la memoria: con 65.536 voci non aveva finito dopo 8 minuti, e l'ho fermato. Con una memoria intera di 32.768 voci succede lo stesso, quindi non viene dai pezzi. Per una memoria grande si usa `--cicli-confronto` con un numero piccolo, come in `by_name.sh`, o `--senza-confronto`.
- `memory-images/proofs/opening.py`, la prova da passare prima dell'innesto C, chiede ancora 11 righe di elenco per file di `host-v4`, `unseen-faults` e `lavori-lanciabili`, arrivati dopo. Mancavano già prima di questo innesto.
- `../opentitan/PIANO.md` e la tabella di marcia dicono ancora che il compilatore rifiuta una memoria grande: sono documenti di altri, lo segnalo a chi li tiene.

## Revisione
In [gstack/04-review-innesto.md](gstack/04-review-innesto.md).
