# Memorie riempite da file: l'innesto B (25/12/2026)

**In breve.** Le modifiche 4, 5 e 6 sono nei file veri: il guscio UVM, il core v4 con la sua corsia e la libreria dell'host sanno partire con una memoria già piena. Chi non usa memorie riempite da file ha gli stessi valori di prima. **Un circuito Verilog con `$readmemh` si ferma ancora** nel traduttore: manca solo l'innesto C.

Parole usate: **innesto** è portare nei file veri una modifica già provata in copia; **ramo comune** è `claude/agenti`; **immagine** è il contenuto iniziale di una memoria; **impronta** è un codice che cambia se il file cambia; **scambio** è il pezzo che fa passare i dati fra le FPGA. Regole e prove da fare: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-memorie.md`, paragrafo 1.

## Cosa ha verificato / cosa NON ha verificato
**Verificato:** quello che è nella tabella, sul ramo comune al commit 35f024ff (programma che comanda le FPGA e innesto dei 324 core compresi) con le modifiche sopra. Prima del push il ramo comune era andato avanti (097d7c6f: `small-cl` e `uvm-attach`, che non usano i file cambiati qui): `prove_circuits.py`, `uvm.py`, `lane.py`, `host.py`, `same.py` e l'unione con i rami in corso sono state rifatte lì, con lo stesso risultato. Dove serve partire dal Verilog, nelle due copie c'era il traduttore del commit 30076969, e in quella innestata la modifica 7: nel commit dell'innesto non ci sono.

**NON verificato:**
- le prove del circuito con gli errori messi apposta (`run_faults.py`, `guasti4.py`): il Verilog non è cambiato;
- il programma che comanda le FPGA (`host-v4`) con un'immagine: la rifiuta apposta e dice perché;
- P6 della corsia sul Rocket intero;
- niente su una FPGA vera.

## Le prove
| Prova | Risultato |
| --- | --- |
| `prove_circuits.py`, dal ciclo 0 contro Verilator | 43 circuiti, 0 sbagliati |
| `rom_values.py`, `uvm.py`, con 1 e 2 FPGA; `lane.py`; `host.py` | valori giusti, 0 errori |
| `stops.py --graft 6`: chi non conosce le immagini si ferma | 125 casi, 0 errori |
| `prefixes.py`, tappe 4, 5 e 6, ognuna sul suo albero | 72 prove, 0 sbagliate |
| `same.py`, circuiti senza immagini, byte per byte, contro il ramo comune di un attimo prima | 273 circuiti, 0 diversi; fino in fondo 218 con il v4 a 1 FPGA, 218 a 2 FPGA, 218 con la corsia |
| errori messi apposta: `faults.py --graft 6`; `host_faults.py` sulle righe cambiate della libreria dell'host | 68 su 68 visti; libreria dell'host: 108 errori, 104 visti, 3 già spiegati in `known-faults.txt`, 1 fermato solo dal limite di tempo (`state.c:415`: un giro a vuoto lunghissimo, nessun valore cambia) |
| corsia (`lane-compiler/README.md`): `tests.py`, P1, P2, P3, P5, P6, P9; PicoRV32 e Rocket interi per P1, P5, P7 e P8, PicoRV32 anche per P6 | tutte passate (`tests.py` 49 su 49) |
| corsia, P4: errori messi apposta nel suo compilatore | 1.292 errori, 0 sfuggiti: 1.194 visti, 7 non finiscono mai, 17 non si compilano, 74 già dichiarati uguali con il motivo |
| `host-v4`: caricatore, sequenze a caso, mappa, reset, circuito intero, accessi persi, PicoRV32, errori messi apposta | tutte passate: caricatore giusto, 3.000 sequenze sul modello, 200 sul circuito intero e 100 con accessi persi, 24 reset, mappa, PicoRV32 sul modello e 3.000 cicli sul circuito intero; 132 errori messi apposta, 132 visti (corsa 51818973578) |
| scambio (`run_tests.py`), tutti i gruppi | tutti passati, 0 programmi sbagliati: su GitHub, corse 51811269030, 51818973578 (`rest`, dopo la correzione) e 51824591727 (`form` e `mailbox`: nelle prime due si erano fermati per un percorso di yosys sbagliato) |
| `g4/prova_g4.sh` sul Rocket piccolo | passa: 0 cicli diversi dal chip, i tre errori messi apposta sono visti |
| impronte rifatte dopo le prove: `cl-v4-exchange/sources.txt` (7 file cambiati, 3 aggiunti) e `lane-compiler/sources.txt` (5 file) | con un file cambiato dopo, i due controlli e `run_tests.py` si fermano |
| rami in corso uniti in copia | gli otto rami di oggi con lavoro non ancora unito si uniscono senza conflitti; con quello che cambia il guscio UVM (`b42jsr`, cd7e9ccc) unito, `uvm.py` passa con 1 e 2 FPGA |
| gstack `review` e revisori esterni | `gstack/06-review-innesto-B.md`, ultimo giro pulito |

## Che cosa ha trovato questo innesto
- **Le prove dello scambio si fermavano** (alto). `core-v4-shell/banco/specchio.py` copia un programma su due FPGA, e non copiava `loadable`, il campo che dice quali memorie si possono cambiare. Il modello rifiutava il deposito. Corretto: una riga, ora nella modifica 5.
- **L'elenco delle impronte dello scambio** non conosceva tre file che le sue prove ora leggono (`fase1/fnxir/derived.py`, `images.py`, `ops.py`). Aggiunti: `make_rtl.py` aggiorna solo le righe che ci sono già.
- **L'avviso "due memorie dallo stesso file"** mancava quando se ne può cambiare una sola. Corretto in `runtime-host/src/program.c`.
- `uvm.py` andava aggiornata: il generatore del guscio adesso vuole sapere che il rapporto del traduttore non c'è.

## Che cosa cambia per chi lavora nel ramo comune
- `isa` 104 e 105 (`ISA-v4.md` §8, `CORSIA-v4.md`): chi non le conosce si ferma, serve `images=True`.
- **Chi scrive a mano un programma v4 o v5 e poi deposita in una memoria deve dire `loadable`.** Il ripristino di una fotografia vuole tutti i registri.
- Chi porta una modifica su `runtime-host/src/program.c`, `isa-v4/modello_v4.py`, `core-v4/prove4.py` o `lane-compiler/` parte da qui: per esempio le memorie oltre 64 KiB.

## Limiti che restano, non corretti
- `g1-g2/genera.py` con `--fnx`, `--verilog` e `--senza-confronto`: se un'uscita senza registro legge una memoria con immagine, finisce con un errore di Python e non con un messaggio. Il guscio non viene scritto. Quel file lo sta cambiando un altro lavoro.
- Un file immagine con un nome che non è UTF-8: il compilatore lo accetta e la libreria dell'host rifiuta il programma ("half a character"). Si ferma, non dà valori sbagliati.

## Dopo
L'innesto C è in [PASSAGGIO.md](PASSAGGIO.md), scritto per chi ha solo il repository.
