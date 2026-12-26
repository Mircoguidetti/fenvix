# Programma host per i programmi con la corsia: piano (26/12/2026)

**Che cosa cambia:** il programma che comanda le FPGA oggi rifiuta un programma con la corsia (formato `isa` 5). Alla fine lo carica, lo fa correre e ne legge lo stato. Per i programmi senza corsia non cambia una parola.
Incarico: `../lavori-lanciabili/CONTROLLO-26-12-scambio-host.md` §2 (file permessi, trappole, 10 prove di chiusura). Contratto: `../corsia-v4/CORSIA-v4.md`. Riferimento parola per parola: `lab/rtl-fpga/lane-circuit/loader5.py`. Costo 0 €. Partenza: commit 0961c531.

## Cosa ha verificato / cosa NON ha verificato
- **LETTO:** contratto della corsia, `loader5.py`, `modello_v5.py`, `corsia_isa.py`, `carica4.py`, tutto `runtime-host/src/program.c` e `host-v4/src`, `model.cpp`, registro 21 in `fnx4_macchina.sv`, prove di `host-v4`.
- **NON verificato quando il piano è stato scritto:** nessun codice esisteva ancora. Che cosa è stato provato dopo sta in `RISULTATI.md`. Chi usa la struttura del backend da Python con una copia sua: trovate solo `runtime-host/tests/lib.py` e le sue (ricerca nel repository).

## 1. Scelte
**A. Il file della corsia.** Un campo nuovo in fondo a `fnx_backend`: `int (*lane)(void *x, const uint64_t *words, size_t n, char *err)`, facoltativo. Il nucleo lo chiama solo con `isa` 5, subito prima di `program`; una parola della corsia sono due da 64 bit, prima la bassa, come nel file. Le parole valgono fino alla chiusura del programma. In `host-v4` il puntatore sta fuori dalla zona che `forget()` azzera; `program()` lo prende e lo cancella subito, anche se poi rifiuta: così un programma non vede mai la corsia di quello prima. Se il campo manca, `isa` 5 è "non adatto". `program` non cambia forma. Chi scrive la struttura a zero (`{...}` del C) non se ne accorge; `lib.py`, che la ricopia in Python, si aggiorna nello stesso commit, se no il C leggerebbe oltre la sua fine.

**B. Chi controlla che cosa** (come oggi: il nucleo i nomi e i file, il backend le tabelle).
| Dove | Controlli |
| --- | --- |
| `runtime-host/src/program.c` | `isa` 4, 104, 5; 105 "non adatto" con testo suo; 6, 106 e gli altri sbagliati come oggi. Prima i campi (`Lf`, `Sc`, `Pc`, `corsie`, `corsia_sha256`: se ne manca uno il programma è sbagliato), poi il file `.fnxc.bin`: esiste (se no "file non leggibile"), multiplo di 16 byte, impronta `corsia_sha256`; al più una corsia per FPGA; 8 posti uno dopo l'altro senza buchi né avanzi. Nomi: core NX·NY solo dove c'è la corsia, registri 0-4.095; una memoria mai nella corsia. Con `isa` 5 NX·NY ≤ 2.047 |
| `host-v4/src/check.c` | K1 prima metà, K2-K12; il resto di K13 (`init`, tabella, 56 bit alti, in tutto il documento nessun numero con la virgola e nessun vero/falso) |
| `host-v4/src/image.c` | K1 seconda metà: Lf e Sc uguali al registro 21, se almeno una FPGA ha la corsia anche Pc uguale a quello del documento (come `controlla_misure`). Se la macchina ha la corsia, NX·NY ≤ 2.047 anche per `isa` 4. Prima di scrivere qualunque parola |

I controlli K6 e K8-K12 con `isa` 5 valgono per tutti i core di tutte le FPGA, anche dove la corsia non c'è (così fa `modello_v5.py`).

**C. La corsia dentro il programma controllato.** `struct program` prende `lane[F]`, ognuna con dentro una `struct core`: `core_of(p, f, NX·NY)` rende quella. Così stato, copie, uscite, costanti e raccolta passano dallo stesso codice dei core normali, che resta uno solo. Dopo il controllo la raccolta la vede come la coda numero NX·NY.
- `XSEND` della corsia: per lotti e scadenze conta s + L; nel conto del riempimento della coda entra a s + Lf (CORSIA §10, C7 (e)).
- La lista degli `XSEND` della corsia si ordina per ciclo dopo la lettura degli otto posti: `internal.h` la vuole così, e letta posto per posto non lo è.
- Istruzioni: tabella nuova da `corsia-v4.csv`, scritta da `make_isa_table.py` accanto a quella di oggi, con gli stessi numeri di operazione.
- K9 e K10 (scritture in volo, riporti): le scritture di una FPGA in un vettore ordinato per (core, registro, ciclo); ogni lettura cerca l'ultima scrittura prima di lei. Costo con lr10 da misurare; obiettivo: apertura sotto 10 secondi.

**D. Le parole scritte.** `sizes` prende le tre misure del registro 21 (0 = niente corsia). Se la macchina ha la corsia, per ogni FPGA del programma si scrivono sempre 32 voci di tabella, 8 lunghezze e 4.096 registri, a zero dove la corsia non c'è. I programmi dei posti si scrivono solo dove c'è. Se la macchina non ce l'ha, nessuna parola in più. Unica differenza per tutti: una **lettura** in più, il registro 21.
- Un programma `isa` 5 vuole una macchina con la corsia e con gli stessi Lf e Sc, anche se nessuna sua FPGA la usa: come `loader5.py`.

**E. Pausa più lunga.** Il programma host non sceglie X e non conta pause: l'avviso "può fare pause" parla dei cicli di consegna, che la corsia non cambia, e `loader5.py` li dà uguali. Quindi nessun numero da cambiare. Si prova che gli avvisi siano gli stessi di `loader5.py`, e che l'attesa di `run.c` regga nelle corse sulla CL. Se una prova dice di no, si corregge.

**F. La macchina di prova `model.cpp`.** `motore4.cpp` sa già eseguire la corsia. Si aggiungono: registro 21 (con una funzione nuova, così chi usa le vecchie non cambia), porta dell'host verso il core NX·NY, confronto delle parole e dei 4.096 registri. `motore4.cpp` crea il core NX·NY solo se Lf non è 0: se la macchina ha la corsia il modello gli dà sempre Lf e Sc, anche quando il programma non la usa.

## 2. File
- `runtime-host/`: `include/fnx_backend.h`, `src/program.c`, `tests/lib.py`, una prova nuova in `run_tests.py`.
- `host-v4/`: `src/{check,image,backend,places,isa}.c`, `internal.h`, `isa_table.h`, `make_isa_table.py`, `include/fnx_v4_map.h`, `machines/model.cpp`, `tests/recorder.c` e la sua copia della struttura in `tests/loader.py` (registro 21, in fondo), `tests/{map,circuit}.py` (numeri nuovi).
- `host-lane/`: prove nuove della corsia. Prendono da fuori quelle di `host-v4/tests`.

- `memory-images/ported/paths.txt` (solo righe nostre) e le frasi superate in `docs/rtl-fpga/host-v4/RISULTATI.md` e `docs/rtl-fpga/runtime-host/`.

## 3. Prove (numeri del foglio di incarico)
| # | File | Che cosa |
| --- | --- | --- |
| 1 | `host-lane/words.py` | parole uguali a `loader5.py`: 1.000 buoni (`genera_v5`, `dense5`, `multi-fpga`; 1-8 FPGA; corsia in tutte, alcune, nessuna; anche `isa` 4 e `isa` 5 senza corsie su macchina con corsia), 3.000 rotti, una regola K alla volta con il suo guasto, misure della macchina cambiate (anche Pc più piccolo e più grande), 5 poi 4 poi 5 sulla stessa macchina; coda lunga appena quanto basta e poi la metà, scadenza al limite e un ciclo oltre |
| 2 | quelle che ci sono | tutte, prima e dopo; e le parole scritte su macchina senza corsia identiche, confrontate con la libreria del commit di partenza |
| 3 | `host-lane/runs5.py` | sequenze a caso di `runs.py` con programmi con la corsia |
| 4 | `host-lane/cl_lane.py` | la CL con `FNX4_LANE 1`; con, senza, con. Le lunghezze a zero sono una seconda difesa, perché `program()` dà già un reset che le azzera: si provano scrivendo una corsia vecchia dalla porta dopo il reset e poi caricando; senza gli zeri questa deve fallire |
| 5 | `map.py` | i numeri nuovi, provati e cambiati |
| 6 | `host-lane/lr10.py` | lr10, 8 FPGA, 10.000 cicli dal reset, contro `fast_multi.py`. Chip e programmi restano fuori dal repository e dai log |
| 7 | `host-lane/faults.py` | un guasto per ogni K e per ogni scrittura nuova; in più il conto della coda e quello dei lotti con il ciclo sbagliato |
| 8, 9, 10 | – | ASan e UBSan; prove degli altri sui due alberi; gstack e revisore esterno |

## 4. Che cosa può andare storto
| Rischio | Come si vede o si evita |
| --- | --- |
| la corsia di prima resta accesa con un programma senza corsia | il reset di `program()` le azzera, e le lunghezze si scrivono sempre; prova 4 |
| posto [f, NX·NY, r] letto fuori dal vettore dei core (`places.c`) | un'unica `core_of`; ASan nella prova 3 |
| documento con numeri enormi (VCPL fino a 2^40) | nessun vettore lungo VCPL; solo liste lunghe quanto le istruzioni |
| un controllo K scritto male ma uguale nelle due parti | i rotti confrontano con un codice scritto da altri (`corsia_isa.py`); in più guasti nel nostro |
| prove degli altri che imitano la macchina e non conoscono il registro 21 | prova 9 |

**Ordine:** nucleo e controlli; parole; modello e sequenze; CL e mappa; lr10; guasti; alberi. Push dopo ognuno.
**Fuori:** `isa` 6 e 104/105, sintesi, F2 vera, aggiornare la copia di `small-cl`.
