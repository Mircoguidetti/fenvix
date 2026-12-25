**Rilievi: 0 critici, 0 alti, 1 medio, 1 basso. Corsa (caricatore, run, backend, places): PULITO, 0 rilievi. Porta (cl.c, aws.c e le sue prove): PULITO, 1 medio e 1 basso, tutti e due nelle prove**

# Revisione gstack della corsa e della porta, giro 6 (25/12/2026)

Skill gstack `review`, revisione completa in sola lettura. Codice al commit 60785176, cambi 86f41502..60785176 più i file interi. Lavoro solo in `/tmp/rev10-gstack` e `/tmp/rev10-gstack-build`.

**Risposta breve**
- In `src/` non ho trovato difetti. I rilievi del giro 5 sono chiusi, tutti riprovati.
- **Medio (M1):** se una FPGA perde l'orologio **in mezzo a una lettura DMA**, il banco si rompe da solo e la prova dice DIFFERENT con la libreria giusta: 28 volte su 30 in una prova diretta. La libreria in quel caso è giusta: provato con il banco corretto (30 su 30).
- **Basso (B1):** nessuna prova guarda un registro che vale davvero `0xBAADC1DF`. Il codice di oggi è giusto.

Parole: **accesso perso** = la shell lo chiude da sola: una scrittura è buttata, una lettura torna tutta a 1. **Guasto** = errore messo apposta. **0x0C** = conto delle parole arrivate con il DMA. **0x34** = stato dell'orologio dei core.

## Cosa ha verificato / cosa NON ha verificato
**Verificato con comandi miei** (programmi in `/tmp/rev10-gstack-build/t`, esiti in `/tmp/rev10-gstack-build/log`):

| Prova | Esito |
| --- | --- |
| `port.py`: 1.500 blocchi da 2 a 9 parole con 0x0C a 0, vicino al giro e a `0xBAADC1DF`, letture perse, parole in ritardo | 0 sbagliati in silenzio (533 giusti, 967 errori dichiarati) |
| `mine.py load`: 9 sequenze (72 azioni sul circuito a due orologi, 36 su quello di E2) di caricamenti, corse e depositi con accessi persi a disegno, parole in ritardo e 0x0C ovunque; dopo ogni azione tutto lo stato | 0 sbagliati, 0 errori falsi |
| `mine.py open`: l'orologio si perde in un punto a caso di 93 aperture (57 con il banco corretto di M1), o nel caricamento e nella corsa dopo | sempre giusto o un errore sull'orologio. Un "BAD" (caso 23) è della mia prova: il testo giusto c'era |
| `mine.py mix`: orologio perso insieme ad accessi persi, 25 casi | sempre un errore, mai un valore sbagliato |
| `mid.py`: orologio perso in mezzo a un DMA da 8 KB, 60 casi | la libreria è giusta; il banco no, vedi M1 |
| `runs.py`, 250 sequenze da 991000; `cl.py` sul circuito di E2, 8 da 881000 | RIGHT |
| `cl.py --often lost_clock`, due orologi: 14 da 992000; le 60 da 220000 di `run.txt`; 2 con ASan e UBSan | RIGHT |
| `map.py --groups clock cl` | RIGHT |
| 15 guasti del progetto (quelli nuovi, più quelli nati dal giro 5) | 15 visti su 15 |
| 12 guasti miei | sotto, domanda 4 |

La riga da 220000 l'ho rifatta intera, anche se gira altrove: serviva a sapere se M1 la fa fallire. Non la fa fallire.

**Letto:** `cl.c`, `aws.c`, `run.c`, `backend.c`, `places.c`, `common.c`, la fine di `image.c`, `include/`, `internal.h`, `cl.cpp`, `cl.py`, `reset.py` (quasi tutto), `circuit.py` e `faults.py` in gran parte, i cambi di `map.py`, `runs.py`, `model.cpp`, il workflow, `run.txt`, `CL.md`, il README e il banco `clock_cores.py`, `fnxk_control.sv`, `fnxk_flush.sv`, `exchange_platform.c`, `fnxs_host.h` quasi tutto, `cdev_sgdma.c` nei punti del trasferimento.

**NON verificato:**
- la F2, la shell e il driver veri;
- l'allineamento del driver: `cdev_sgdma.c` r. 241-250 rifiuta (`-EINVAL`) un trasferimento se memoria e indirizzo della scheda non hanno gli stessi ultimi bit, quanti lo dice un registro della scheda vera. Se ne chiedesse più di 8 byte, il caricamento darebbe un errore chiaro, non un valore sbagliato. Quel numero nei file che ho non c'è: si vede solo sulla F2;
- un orologio che si ferma con l'aggancio ancora alto (eccezione di `CL.md` §2): il banco non lo fa;
- 4-8 FPGA (provate 1-3); `loader.py`, `pico.py`, `map.py --change`, la lista intera dei guasti: non lanciati;
- `check.c`, `ISA-v4.md`, `model.cpp` interi, `SCAMBIO.md` prima della r. 120: non riletti. Gli esiti su GitHub: non guardati.

## 1. I rilievi del giro 5
| Rilievo | Stato | Prova mia |
| --- | --- | --- |
| `09` C1: la parola in più copre una persa | **chiuso** | senza un conto vero `write_block` si ferma. `port.py`: 0 in silenzio su 1.500, con lo stesso disegno (0x4ff, parole in ritardo, conto a 0) |
| `09` A1 e `09b` P1: 4 guasti che non valgono | **chiuso** | tutti e 4 visti. `third` adesso sceglie 3 FPGA e scritture perse: «FPGA 2 is turned on with…». Un testo che non c'è più ferma `faults.py` subito |
| `09b` P2: DMA che si ferma a metà e poi dà errore | **chiuso** | il banco lo fa; il guasto `done ? 0 : -1` è visto da `dead` |
| `09` B1 e `09b` P3: righe nuove senza prova | **chiuso** | i tre guasti sono in lista e visti; `map.py` legge anche registri e riguarda j |
| `09b` C1: errori letti prima degli stati | **chiuso** | guasto nuovo del modello (13), visto da `runs` |
| `09` B2: `PIANO.md` con la regola vecchia | **chiuso** | §5 dice la regola nuova e il caso che resta (conto già a tutti 1) |

## 2. Rilievi della porta

### M1. MEDIO. L'orologio perso in mezzo a una lettura DMA rompe il banco, e la prova dà un errore falso
**Dove:** `machines/cl.cpp` r. 111-115 (`connect_shell`) e r. 435-438 (`dma`).
**Contratto violato:** incarico §3, prova 8 («si usa il suo banco a due orologi»): `clock_cores.py`, in `break_it` tipo 2, dopo l'errore tiene `rready` e `bready` alti per 200 cicli, perché la shell finta smette alla prima battuta e le altre 7 devono ancora uscire. Il nostro ricollega subito, senza farle uscire. È la situazione di `CL.md` §2, regola 2.

**Prova (a), diretta** (`t/mid.py`: 1.024 parole lette o scritte, orologio perso entro 1.200 cicli):
```
banco com'è:      30 write: clock lost   2 read: clock lost   28 read: banco rotto, «OCL: risposta AXI non chiesta»
banco corretto:   30 write: clock lost  30 read: clock lost
```
**Prova (b), con un comando del README e la libreria consegnata:**
```
python3 tests/cl.py --sequences 3 --first 220018 --steps 1 --processes 2 --often lost_clock
DIFFERENT: sequence 220019 … register 0x34 cannot be read … | cycle 97058: OCL: risposta AXI non chiesta
WRONG: 1
```
Con il banco corretto la 220019 dice RIGHT, e altre 65 sequenze (da 300000) restano RIGHT.

**Conseguenza:** nessuna per chi usa la libreria. Per le prove, due: il caso non è mai guardato davvero, e ogni tanto esce un WRONG falso. `faults.py` poi conta quel WRONG come «seen»: mi è successo con un guasto mio.
**Quanto è probabile:** 1 volta su circa 230 orologi persi (4 gruppi miei, un solo caso). Le 60 sequenze da 220000 di `run.txt` passano (861 s, RIGHT). Le altre righe di `cl.py` potrebbero caderci, e allora non è colpa della libreria: non ho guardato.
**Perché non è alto:** la riga di `run.txt` fatta per questo passa, e il codice è giusto anche nel caso che manca.
**Correzione, provata** (`/tmp/rev10-gstack-build/w`), in `connect_shell`:
```cpp
for (auto &v : x) v->pcis_awvalid = v->pcis_wvalid = v->pcis_arvalid = 0, v->pcis_bready = v->pcis_rready = 1;
for (int i = 0; i < 400; i++) step();      // le battute che la shell finta non ha aspettato
```
Conviene aggiungere al gruppo `clock` di `map.py` l'orologio perso in mezzo a un DMA lungo, come in `mid.py`.

### B1. BASSO. Nessuna prova guarda un registro che vale davvero `0xBAADC1DF`
**Dove:** `src/cl.c` r. 54. Il commento e `PIANO.md` §5 dicono: quel numero si crede se l'orologio c'è.
**Contratto:** prova 7, «guasti messi apposta, tutti visti».
**Prova:** guasto mio: con l'orologio a posto quel numero diventa «does not answer». `map` (gruppi `cl` e `rereads`), `clock` e `cl` dicono RIGHT. Non è in `faults.py` né fra quelli spiegati.
**Oggi il codice è giusto:** `port.py` scrive e rilegge `0xBAADC1DF` nei registri 6 e 7 e porta 0x0C attorno a quel numero.
**Conseguenza:** se la riga si rompe, un errore falso quando j passa da 3.131.949.535 o quando 0x0C vale quello. Probabilità minima.
**Correzione:** `0xBAADC1DF` fra i valori del giro da 6.000 di `map.py` (`words` e `new`), e il guasto in lista.

## 3. Le cinque domande
1. **Giro 5 chiuso?** Sì, tutto.
2. **0x34 rispetta il contratto?** Sì: si aspetta fino a 1 ms, si confronta la frequenza fra le FPGA, si guarda dopo ogni lettura DMA; dopo le scritture basta 0x0C, che sta dalla parte dei core. «Perso» resta acceso fino al reset della shell, quindi guardarlo una volta dopo più pezzi basta. Con l'orologio perso la chiusura spegne lo scambio. Errori nuovi in `src/`: nessuno trovato.
3. **Altri valori sbagliati, blocchi, errori falsi, lotti o crediti persi, scritture fuori posto?** Nessuno trovato. Resta il caso già scritto nel piano: 0x0C già a tutti 1 vuole un'AFI ricaricata.
4. **Le prove vedono gli errori?** Quasi sempre. Dei miei 12 guasti, 9 visti. Uno solo da una prova più lunga di quella in lista: dopo un DMA si guarda l'orologio della FPGA 0 invece della sua (`loses` no; 65 sequenze sì). Tre non visti: B1; 0,3 ms invece di 1 per l'orologio e `>=` al posto di `==` nel conto delle parole. Per gli ultimi due non ho trovato un danno.
   **Banco fedele a `cl-v4-clock`?** Sì nei fili (li prende da `TOP`), nel generatore, nelle fasi e nel tremolio dei fronti. No in M1.
5. **Workflow sicuro?** Sì: `contents: read`, nessun segreto, credenziali non tenute, `ubuntu-24.04` standard, `max-parallel: 6`, parte solo da `run.txt` sul ramo del lavoro. Il commit b1b6b9a1 è un antenato, quindi le righe `E2` lo trovano. Nessun segreto nel diff.

## Parti della skill
- **Eseguite:** passo 1 (cambi e file), passo 3 (lettura, casi limite, controlli allentati), passo 4 con `sections/review-army.md` e `specialists/cross-cutting.md`, l'unico specialista che c'è, fatto da me e non da un altro agente, come chiesto. Prove riviste per intero, non in riassunto. Nessun danno che non si può annullare.
- **`gate-integrity.md`:** nessuna prova tolta. `map.py`, `group_states`: finestra da 120 a 200 giri: giustificata, i core ora sono più lenti. `cl.py`, `not_written`: il conto esatto diventato intervallo (giro 5) è ancora senza motivo scritto; nessun danno provato.
- **`sections/edge-case-audit.md`:** letto, non eseguito: vuole Codex, che non è installato.
- **Saltate perché gstack non è installato:** avvio, telemetria, `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`. Passo 5 saltato: sola lettura.

Pre-Landing Review: 2 issues (0 critical, 2 informational)
- `[INFORMATIONAL] (10/10) machines/cl.cpp:436` - orologio perso in mezzo a una lettura DMA: banco rotto, WRONG falso
- `[INFORMATIONAL] (9/10) src/cl.c:54` - il valore vero 0xBAADC1DF non è provato

Gate edits: `map.py` `group_states`: kept (core più lenti); `cl.py` `not_written`: open.
