# Memorie più grandi di 64 KiB: la forma e il piano (25/12/2026)

**In breve.** Una memoria che non sta in un core si taglia in pezzi, ognuno in un core: prima per larghezza, in fette da 16 bit, poi per profondità, in banchi da 32.768 voci. Il taglio si fa dentro il circuito, all'ingresso della traduzione in istruzioni, dopo le letture anticipate. Il programma compilato la elenca ancora come **una** memoria, con il suo nome e la lista dei pezzi: chi conosce la lista la legge e la scrive intera, chi non la conosce si ferma.

Parole usate: **voce** è una riga della memoria; **fetta** sono 16 bit di ogni voce; **banco** è un gruppo di 32.768 voci di fila; **pezzo** è una fetta di un banco; **immagine** è il contenuto iniziale; **lettura anticipata** è una lettura che, con più FPGA, il compilatore fa un ciclo prima (`anticipa.py`); **VCPL** è quanti cicli della FPGA dura un ciclo del chip: più è basso, più il chip va veloce.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo il codice** (ramo comune 57d59a27; albero di `lab/rtl-fpga/memory-images/build_tree.py`, cioè c63cefc3 con le sette modifiche e il traduttore 30076969): dove il compilatore rifiuta le memorie grandi; tutti i passi fra il circuito e il programma; chi legge `memorie` nel programma compilato (`git grep`); come le letture anticipate e l'immagine arrivano al programma.
- **Calcolato** (`lab/rtl-fpga/big-memories/shapes.py`, in due modi): la tabella del paragrafo 2. Conta pezzi e messaggi, **non** la velocità.
- **NON verificato, lo dicono le prove di questo piano:** che i valori siano giusti, e quanto rallenta il chip.
- **Fuori:** memorie più grandi di quello che sta in **una** FPGA (con un core su 4 con memoria e 324 core sono 81 core, circa 5 MiB: STIMATO); la corsia con più FPGA; il core scritto in Verilog; il formato v4 del compilatore (A3).

## 1. Com'è oggi
Un core tiene 32.768 parole da 16 bit, e l'indirizzo nelle istruzioni ha 15 bit. `legalizza.py` rifiuta una memoria più grande (profondità × parole per voce). `in_fila.py` rifiuta quando **tutte** le memorie insieme superano un core: compila su un core solo, quindi **resta così**, non c'è dove mettere il resto.

## 2. La forma scelta e quelle scartate
**Scelta: fette da 16 bit, poi banchi da 32.768 voci.** Per 131.072 × 76 bit: 5 fette × 4 banchi = 20 pezzi, tutti pieni.

| Memoria | Forma | Core | Letture (LLD) | Scelte (MUX) | Messaggi per lettura |
| --- | --- | --- | --- | --- | --- |
| 131.072 × 76 | voci intere (4.096 per core) | 32 | 160 | 155 | 192 |
| 131.072 × 76 | **fette da 16 bit** | **20** | **20** | **15** | **40** |
| 32.768 × 32 | voci intere | 2 | 4 | 2 | 6 |
| 32.768 × 32 | **fette** | 2 | 2 | **0** | 4 |
| 262.144 × 32 (1 MiB) | voci intere | 16 | 32 | 30 | 48 |
| 262.144 × 32 | **fette** | 16 | 16 | 14 | 32 |

Perché vince: il banco è sempre una potenza di 2, quindi il numero del banco sono i bit alti dell'indirizzo, senza divisioni; una memoria larga e poco profonda si taglia solo in fette, e lì non c'è niente da scegliere; i core si riempiono. Costa un pezzo in più in un caso: 16.384 × 39 bit va in 3 core mezzi pieni e non in 2, ma due pezzi piccoli possono stare insieme nello stesso core.

**Scartate:**
| Forma | Perché no |
| --- | --- |
| alzare il limite di `legalizza.py` | l'indirizzo perde i bit alti senza avviso |
| voci intere, un banco per core | più core, 8 volte le letture e 10 volte le scelte sul caso da 76 bit |
| banchi riempiti fino all'orlo (6.553 voci da 5 parole) | 21 core invece di 32, ma il banco viene da una divisione |
| memoria fuori dai core (HBM della FPGA) | cambia il motore, non il compilatore; centinaia di cicli per lettura (STIMATO, non misurato) |
| tagliare quando si distribuiscono le istruzioni fra i core | gli stessi controlli da rifare in ogni passo dopo; nel circuito i passi dopo non cambiano |

**Dopo o prima delle letture anticipate.** Le due strade si possono fare tutte e due:
- **dopo** (scelta di partenza): la lettura anticipata resta una, larga quanto la voce, e `derivati` parla della memoria intera, quindi il cambio di immagine non cambia. In cambio tutti i pezzi stanno nella stessa FPGA;
- **prima**: ogni pezzo ha la sua lettura anticipata, con il suo controllo sulle scritture, e i pezzi possono andare in FPGA diverse. `derivati` andrebbe riscritto sulla memoria intera.

Si misurano tutte e due sullo stesso circuito (prova 5). Se "prima" fosse più veloce di oltre il 5% del VCPL si riapre questa scelta; se no resta "dopo".

## 3. La regola
### 3.1 Il taglio nel circuito (`split_memories.py`, nuovo, accanto a `images.py`)
Si taglia solo una memoria con più di 32.768 parole. Con A = indirizzo, basso = A[14:0], alto = il resto:
- **lettura:** per ogni fetta, una lettura in ogni banco all'indirizzo basso, poi un albero di `mux` sui bit di `alto`. Un banco che non c'è vale 0; se `alto` ha bit accesi oltre l'ultimo banco, 0. L'ultimo banco, se non è pieno, dà 0 da solo sopra la sua profondità. Così un indirizzo fuori dalla memoria vale 0, come nel contratto FNX-IR;
- **scrittura:** in ogni banco, abilitazione `and` (`alto` uguale al numero del banco), **su tutti i bit di `alto`**; ogni fetta prende i suoi 16 bit. L'ordine delle scritture resta quello del testo;
- un indirizzo più stretto di 15 bit arriva solo al banco 0.

`legalizza.py` **non cambia e continua a rifiutare**. Il taglio **si chiede**: `compila_fpga.prepara` e `fronte.prepara` prendono un parametro `split`, che di serie è spento. Lo accende solo chi poi rimette insieme la lista dei pezzi: `compila_fpga.compila_fpga`, `compila4.py`, `compila_v2.py`, `compile_lane.py`, `g1-g2/programma.py`. Tutti gli altri che chiamano `prepara` (`o8-memorie/misura.py`, `prova_pico_cpp.py`, `prepara_pico.py`, ...) si fermano come oggi.

Seconda difesa, contro un'immagine persa in silenzio: `program_images.attach` e `check` si fermano se la memoria di un'immagine non c'è nel programma ma ci sono i suoi pezzi ancora sciolti. E `documento.da_sola` deve fermarsi anche per l'immagine di una memoria tagliata: `fronte.con_contenuto` prende i nomi dal circuito della FPGA prima del taglio, non dal programma tagliato.

### 3.2 La memoria nel programma compilato
```json
"memorie": {"m": {"w": 76, "parole_per_voce": 5, "profondita": 131072, "banco": 32768,
                  "pezzi": [{"fpga": 0, "core": 2, "base": 0}, ...]}}
```
- `pezzi`: banco per banco, e in ogni banco fetta per fetta dalla più bassa. Ogni pezzo ha una parola per voce, `banco` voci (l'ultimo banco quelle che restano). `banco` è una potenza di 2.
- `fpga`, `core` e `base` **non ci sono** al livello della memoria. Chi non conosce i pezzi li cerca, non li trova e si ferma: per questo il numero di versione non cambia. Nel file `.fnxm` dei modelli C++ la riga di una memoria divisa ha -1 al posto del core, poi i pezzi: i lettori di oggi rifiutano il file. Dentro `motore.cpp` ogni memoria diventa una lista di pezzi (uno solo se non è divisa) e i campi `core` e `base` spariscono: un programma che include il modello e non conosce i pezzi (`lr10-program/run_model.cpp`) **non si compila**, invece di leggere al posto sbagliato, e si adatta nella stessa modifica.
- `immagini`, `loadable` e `derivati` parlano della memoria intera: non cambiano di una virgola.
- Un programma senza memorie grandi è uguale a oggi, byte per byte.

### 3.3 Chi guarda da fuori
| Chi | Come |
| --- | --- |
| modelli Python e C++ | lo stato per nome dà la memoria intera; il contenuto iniziale si scrive nei pezzi |
| UVM (`nomi.cpp`) | legge la memoria intera, per nome; la scrittura resta chiusa, come oggi per ogni memoria |
| host (`runtime-host`) | lettura, deposito, immagine, fotografia e letture anticipate da rifare: tutto passa da una funzione che dice dove sta la parola q della voce i |
| `load_image` | non cambia: lavora sulla memoria intera |
| `carica4.py`, `chip4.py`, `fast_run.py`, `motore4` | davanti a un programma con i pezzi riuniti si fermano |

Il controllo del programma finito (`controlla4.py`, `verify_program.py`) guarda i pezzi, uno per uno, con i nomi ricavati dalla loro posizione nella lista: due pezzi scambiati si vedono lì. Nella corsia (`compile_lane.py`) `carica4.py` e `verify_program.py` guardano il programma con i pezzi **ancora sciolti**, e si riuniscono solo alla fine, con l'immagine; per questo non cambiano. `join` rilegge sempre quello che ha scritto: la lista sciolta di nuovo deve ridare i pezzi di partenza, se no si ferma.

## 4. Le modifiche
In copia: `build_tree.py` costruisce l'albero delle memorie da file e ci mette sopra `patches/`. Niente si applica ai file veri.

| # | Modifica | File |
| --- | --- | --- |
| 1 | regola e contratto | `fase1/fnxir/split_memories.py` (nuovo), `ISA.md`, `ISA-v4.md` |
| 2 | compilatore | `compila_fpga.py`, `program_images.py`, `compila_v2.py`, `fronte.py`, `compila4.py`, `controlla4.py`, `prove.py` |
| 3 | modelli | `modello_rif.py`, `esporta.py`, `motore.cpp`, delle fasi 2 e 3; `test_guasti_cpp.py`; `lr10-program/run_model.cpp` |
| 4 | UVM | `programma.py`, `nomi.cpp` |
| 5 | core v4 e corsia | `modello_v4.py`, `compile_lane.py`, `tests.py` |
| 6 | host | `program.c`, `state.c`, `derived.c`, `internal.h` |

Il traduttore non cambia, se la prova 1 non dice il contrario.

## 5. Le prove
| # | Che cosa | Passa se |
| --- | --- | --- |
| 1 | 131.072 × 76 bit con un'immagine, 1 e 2 FPGA, contro Verilator dal ciclo 0, con letture e scritture alle voci prima e dopo ogni confine (32.767/32.768, 65.535/65.536, 98.303/98.304), alla prima e all'ultima | 0 diversi: uscite e registri a ogni ciclo, tutta la memoria alla fine e a metà. Con 2 FPGA almeno una lettura della memoria divisa deve essere anticipata, se no la prova fallisce |
| 2 | un circuito per forma: profondità non potenza di 2; più letture e più scritture nello stesso ciclo, anche allo stesso indirizzo; scritture a byte; indirizzo fuori dalla memoria, in lettura e in scrittura; parola più larga di 16 bit; memoria solo letta; indirizzo più stretto della memoria; sola larghezza (nessun banco) | 0 diversi, o fermi con un messaggio |
| 2b | circuiti a caso con il banco piccolo (4-64 voci invece di 32.768): stesso codice, tutte le voci toccate | 0 diversi dall'interprete su almeno 1.000 circuiti |
| 2c | chi non chiede il taglio: ogni chiamata di `prepara` del repository, trovata con `git grep`; e chi lo chiede ma non rimette insieme i pezzi, con un'immagine | tutti fermi con un messaggio |
| 3 | da fuori una memoria sola: modelli, UVM, host (lettura, deposito a cavallo di un confine, fotografia e ripristino), core v4 | valori uguali; i lettori di ieri davanti a un programma nuovo tutti fermi |
| 4 | un secondo file senza ricompilare, con le letture anticipate che cambiano valore al ciclo 0 | uguale a Verilator rilanciato con quel file |
| 5 | VCPL: PicoRV32 con la memoria dentro da 64 KiB (non divisa), 128 KiB, 256 KiB e 1 MiB, 1 e 2 FPGA, taglio dopo e prima delle letture anticipate | si scrivono i numeri. Da rimisurare dopo A3 |
| 6 | circuiti senza memorie grandi (quelli grandi della raccolta, per esempio `15_init16.sv` da 65.536 × 32, si contano a parte, con l'elenco dei nomi): `same.py` di `memory-images`, albero prima e dopo, **più** le strade che lui non guarda: fase 2 con 1 FPGA, `compila_v2.py`, `programma.py` | 0 diversi, byte per byte, con circuiti uguali più di zero in ogni strada |
| 6b | le prove che le cartelle toccate hanno già, prima e dopo. Cambiano solo quelle che chiedono proprio il rifiuto di ieri: `compilatore-v4/prove.py` e `lane-compiler/tests.py` (messaggio), `test_guasti_cpp.py` delle fasi 2 e 3 (il testo del guasto) | stesso esito di prima; le quattro prove adattate stanno nella modifica del loro padrone |
| 7 | guasti uno alla volta: pezzo sbagliato, confine spostato di uno, immagine nel pezzo accanto, bit alto dell'indirizzo perso (in lettura e in scrittura), fetta scambiata, abilitazione del banco persa; in ogni strada che conosce i pezzi | tutti visti, con l'errore atteso |
| 8 | ogni modifica entra sul ramo comune con sopra le memorie da file, e sui rami in corso, come `graft_check.sh` | si scrive che cosa entra e che cosa no. E dopo ogni modifica, nell'ordine 1-6, una memoria grande o funziona o si ferma: mai valori sbagliati |

Quale prova copre quale modifica:

| Modifica | Prove |
| --- | --- |
| 1 regola e contratto | 2, 2b, 7 |
| 2 compilatore | 1, 2, 2b, 2c, 4, 5, 6, 6b, 7 |
| 3 modelli | 1, 2, 3, 4, 6, 6b, 7 |
| 4 UVM | 2c, 3, 6, 7 |
| 5 core v4 e corsia | 1 (1 FPGA), 2, 3, 6, 6b, 7 |
| 6 host | 3, 4, 7 |

A ogni passo: skill gstack e un revisore nuovo, fino a zero critici e alti.

## 6. Rischi
- **Un bit perso senza avviso.** È il rischio più serio. Difese: `legalizza.py` resta a rifiutare; il banco piccolo prova ogni voce e ogni confine; il controllo del programma finito guarda i pezzi.
- **La prova grande che non prova niente.** Con indirizzi a caso su 131.072 voci non si legge quasi mai quello che si è scritto. Gli indirizzi della prova 1 vengono da una lista corta di voci vicine ai confini, e la prova conta quante letture trovano un valore scritto in ogni banco: se una è zero, fallisce.
- **Il compilatore cambia ancora.** Il taglio sta in un file suo; negli altri ci sono poche righe.
- **I core con memoria finiscono.** 20 pezzi pieni vogliono 20 core interi. Se non bastano il compilatore si ferma con un messaggio, come oggi.
