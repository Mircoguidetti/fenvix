# Revisione del pezzo 1 di E2 con `review`, giro 1 (24/12/2026)

**Critici 0 / alti 1 / medi 1 / bassi 5. NON PULITO.**
Nel circuito non ho trovato errori. L'alto è nelle prove: un filo dello scambio si può legare a 1 e nessun programma sbaglia. Il comando dei guasti del pezzo stesso oggi finisce con guasti non visti.

Skill: gstack `review`, tutta, con tutti gli specialisti (`--all-specialists`), fatta a mano. Diff: `11cdaefa..2c761d25`, senza i rapporti in `gstack/`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato eseguendo** (Verilator 5.054, copie in `/tmp/review-g`; nel repository è cambiato solo questo file):
- `run_tests.py` con `check`, `lint`, `reset` e `port` corti, `mirror:0`, `full` da 0 a 15, `full no rst` intero, `crowded`, `dense`, `stop`, `mirror`, `outputs` interi: con il circuito giusto passano tutti;
- guasti miei o della lista, uno alla volta: i risultati sono sotto;
- contatori messi in una copia del top, per vedere quante volte lo scambio ferma davvero la macchina;
- i programmi che si costruiscono: 271 su 300, 29 saltati, tutti in `circuits`.

**Verificato leggendo:** i tre file di `rtl/` contro gli originali (`diff`), `exchange_shell.sv`, `exchange_ocl_tap.sv`, `fnxs_send.sv`, `fnx4_macchina.sv`, `fnx4_passo.sv`, `fnx4_core.sv`, `fnx_nodo.sv`, i banchi, il workflow, `SCAMBIO.md` §4-5, le prove di chiusura di E2.

**NON verificato:** la serie intera dei 152 guasti (gira su GitHub: ne ho rifatti 7 della lista); la corsa su GitHub; Vivado, il clock e la shell vera (gratis non si può).

## Sezioni e specialisti
- **Passi 1-3** (diff, chi chiama, casi limite, controlli allentati): fatti. **Gate edits:** none, i file sono tutti nuovi e nessun controllo di prima è cambiato.
- **Passo 4, `specialists/cross-cutting.md`** (l'unico specialista che c'è in questa versione): fatto da me, senza altri agenti come chiesto. Danno che non si annulla: nessuno trovato.
- **`gate-integrity.md`:** RH-5 e PL-2 (prove che non possono fallire, verde a vuoto) danno A1, M1 e B1.
- **Passo 5** (correzioni): saltato, la richiesta è di sola revisione. **Registro e script di gstack:** non lanciati.
- **`checklist.md` non esiste** nella cartella `review` di questa versione.
- **Non si applicano:** dati di utenti, permessi, pagamenti, database, modelli di linguaggio: qui non ce ne sono.

## Rilievi
Percorsi sotto `lab/rtl-fpga/cl-v4-exchange/`.

| # | Voto | Dove | In breve |
| --- | --- | --- | --- |
| A1 | **ALTO** | `run_faults.py:21, 25-29`; `bench/cl_cores.py` (`full`) | `tx_pronto` e `cr_pronto` legati a 1: 6 guasti della lista non visti. Per `tx_pronto` nessun programma sbaglia |
| M1 | **MEDIO** | `bench/cl_cores.py:79-81`; `PIANO.md` prova 4 | in 12 casi `full` su 32 lo scambio non è pieno dalla parte della macchina: 510 righe, non "più di 512" |
| B1 | BASSO | `run_tests.py`, `programs` | con zero programmi fatti la prova dice "ALL PASSED" |
| B2 | BASSO | `PIANO.md` §1; `sources.txt` | "tutte le prove lanciano `--check` per primo" e "l'impronta di ogni file preso dagli altri": non è così |
| B3 | BASSO | `run_tests.py:106`, `run_faults.py` | `--save` si rompe in una copia pulita del repository |
| B4 | BASSO | `run_faults.py`, gruppo `ocl` | mancano 4 fili OCL nuovi del top |
| B5 | BASSO | `bench/cl_cores.py:243`; `PIANO.md` prova 4 | "senza `rst`": 6 casi su 16 contano come visti senza traffico vecchio |

### A1. ALTO: il filo che ferma la macchina non è provato
`tx_pronto` dice alla macchina "aspetta, non ho posto"; `cr_pronto` lo dice per i crediti. Se si rompono, righe e crediti si perdono.

**Prova 1, il comando del pezzo:** `run_faults.py --processes 1 1 25` e `18 42 66`:
```
UNSEEN   1 wires, fnx4_per_cl.sv, tx_pronto always 1: every test passes
UNSEEN  25 wires, fnx4_cl.sv, tx_pronto always 1: every test passes
UNSEEN  18 wires, fnx4_per_cl.sv, cr_pronto always 1: every test passes
UNSEEN  42 wires, fnx4_cl.sv, cr_pronto always 1: every test passes
UNSEEN  66 wires, fnx_cl_f2.sv, cr_pronto always 1: every test passes
```
Il sesto (49, `tx_pronto` nel top) l'ho provato con le stesse prove della lista: passano tutte. Quindi `run_faults.py` esce con rc 1 e la prova di chiusura 5 ("tutti visti") oggi non è raggiunta.

**Prova 2, `tx_pronto` a 1 nel top con i gruppi interi:** `circuits`, `dense`, `crashes`, `starts`, `outputs`, `inputs`, `sizes`, `mirror`, `stop`, `crowded`, `no memory`, `commands`, `large`, `full`: **0 sbagliati**. Se ne accorge solo `full no rst`, per caso: 8 casi su 16 falliscono con un messaggio diverso da quello atteso.

**Perché:** nei 271 programmi lo scambio non si riempie. In `full` si riempie, ma poi la regola 7 butta tutto, e nessuno controlla che le righe fermate arrivino.

**`cr_pronto`** lo vedono `dense` 21, 32, 51 e `starts` 2, 29 ("the transport does not empty"), che nella lista `PROGRAMS` non ci sono.

**Rimedio, già provato:** un caso `full` in cui, ad anello pieno e macchine ferme, l'host **ricomincia a leggere** invece di fare la regola 7, e si contano i lotti (`v_fill`, poi `svuota`, poi 2 × F × Q lotti).

| Circuito | Semi 0, 1, 2 |
| --- | --- |
| giusto | 16, 16, 24 lotti, ci sono tutti |
| `tx_pronto` a 1 | tre volte "the transport does not empty" |
| `cr_pronto` a 1 | non lo vede: aggiungere `dense:21` e `starts:2` alla lista |

Meglio ancora confrontare anche i valori dei lotti con il modello.

### M1. MEDIO: 12 casi "scambio pieno" su 32 non lo riempiono
- **Che cosa dicono:** il piano, "ogni FPGA manda all'host più di 512 righe"; il commento in `cl_cores.py:79-81`, 1.020 righe e "the other 129 stay in the machine, and only its reset can clear them".
- **Che cosa succede** con le macchine legate fra loro e ancora in corsa (semi 0-3, 6, 7, provati; 16-19, 22, 23 hanno la stessa forma ma non li ho contati): si aspettano a vicenda e si fermano prima.

| Semi provati | Righe date allo scambio | Cicli con `tx_v` alto e `tx_pronto` basso |
| --- | --- | --- |
| 0, 1, 2, 6 (in corsa, legate) | 510 | 0 |
| 3, 7 (in corsa, legate) | non contate | 0 |
| 4, 5 (in corsa, una FPGA) | non contate | 2.550 e 2.075 |
| 8 e 12 (ferme) | 893 | 5.319 e 5.104 |

- **Conseguenza:** l'anello dell'host è pieno, ma la macchina non viene mai fermata. Proprio il caso "in corsa, più FPGA" non prova quello che dice.
- **Rimedio:** lotti più lunghi nei casi legati, oppure far partire il lotto di stato prima; e far fallire la prova se `tx_pronto` non è mai stato basso con `tx_v` alto. Correggere il commento.

### B1. BASSO: verde anche con zero programmi
- **Prova:** con `cores.one` sostituita da una che salta sempre: `circuits: 0 programs, 60 skipped`, `dense: 0 programs, 100 skipped`, **ALL PASSED, rc 0**.
- Oggi i conti tornano (271 fatti, 29 saltati), ma su GitHub sono divisi su 3 macchine e nessuno li somma.
- **Rimedio:** elenco dei semi che si possono saltare (29, tutti in `circuits`); un salto fuori elenco è un errore.

### B2. BASSO: il controllo dei file degli altri non è dove dice il piano
È la correzione N2 del giro 2, fatta a metà.
- **`--check` gira solo nei gruppi `check` e `lint`.** Prova in una copia con `core-v4/rtl/fnx4_macchina.sv` cambiato: `run_tests.py --quick port mirror:0` dà ALL PASSED, rc 0; `run_tests.py check` invece lo dice.
- **I file dei banchi non sono in `sources.txt`** (`exchange_platform.c`, `fnx_host.c`, `piattaforma_cl.cpp`, `real_cores.cpp`, `prove4.py`, `specchio.py`, `prove_ponte.py`...). Prova: `exchange_platform.c` cambiato, `check` dà "ok".
- **Rimedio:** `make_rtl.check()` all'inizio di `main()` in `run_tests.py` e `run_faults.py`; nel piano scrivere "ogni file **della CL**", o aggiungere anche i banchi.

### B3. BASSO: `--save` si rompe in una copia pulita
- **Prova:** in un clone, `run_tests.py --save check` finisce con `FileNotFoundError: .../results/tests.txt`. La cartella `results/` è vuota e git non la tiene. L'errore arriva alla fine, dopo tutte le prove. `run_faults.py` ha la stessa riga (letto, non eseguito).
- **Rimedio:** `os.makedirs(..., exist_ok=True)`.

### B4. BASSO: quattro fili OCL nuovi senza guasto e senza spiegazione
Il piano chiede un guasto in ogni riga nuova, o scritto perché non cambia niente. Nel gruppo `ocl` mancano `bready`, `rready`, `bresp`, `rresp`. Provati nel top:
- `bready` a 1 e `rready` a 1: `lint`, `mirror:0` e `commands:0` passano. Non cambiano niente: il rubinetto li alza già quando aspetta (`exchange_ocl_tap.sv`, `m_bready`, `m_rready`);
- `bresp` e `rresp` tagliati: visti ("OCL: bresp diverso da OKAY", "fnxh_apri: 1").

**Rimedio:** aggiungerli alla lista, i primi due in `SAME` con il motivo.

### B5. BASSO: "senza `rst`" conta come visti anche i casi che il piano esclude
- **Il piano:** "vale solo se all'host arriva davvero un lotto o un credito vecchio, non se la macchina è solo rimasta ferma".
- **Il codice** accetta anche gli altri se la macchina era in corsa. Uscita: `16 times seen, 0 not; machine not free: 6; old traffic seen: 10`.
- I casi a macchina ferma chiedono davvero il traffico vecchio, quindi la prova può fallire: è il testo che non torna.
- **Rimedio:** contare come visti solo i 10, o correggere il piano.

## Controllato e giusto
- **Differenze dagli originali:** nei due file generati ci sono solo quelle scritte in `make_rtl.py`; in `fnx4_per_cl.sv` sono via l'anello e la zona 6, che legge 0 come dichiarato.
- **Fili:** i 22 dello scambio hanno nome, verso e larghezza giusti ai tre livelli; PCIM e OCL collegati come in `exchange-shell/RISULTATI.md` §4; `rx_pronto` a 1. Il guasto `cr_lotto cut` (21) è visto.
- **`rst` dei soli core:** azzera la macchina, non il ponte né lo scambio. Il reset della shell azzera anche il bit. La richiesta del ciclo in cui il bit torna a 0 passa, quella del ciclo prima si perde e accende il bit 4.
- **Bit 4 di 0x08:** copre richieste durante il reset, in viaggio, dello stesso ciclo e scritture PCIS aperte. Il banco corto: 30.811 reset, 7.135 con una perdita, tutte viste, nessun avviso senza motivo. Una perdita senza avviso non l'ho trovata nemmeno leggendo.
- **0x30** non tocca 0x28, 0x2C, 0x3C, che `test_cl.py:213` vuole a 0.
- **Parametri del top:** `large` rilegge le misure senza dirne nessuna; un core senza memoria nel valore di partenza di `MEM_MASK` è visto.
- **Workflow:** sola lettura, nessuna chiave, nessun artefatto, 6 macchine al più, parte solo da `run.txt`; ricerca di segreti nel diff: niente.

**Correzioni del giro 2 nel `PIANO.md`:**
| Rilievo | Nel piano | Nel codice |
| --- | --- | --- |
| N1, eccezioni del confronto | sì (prova 2) | pezzo 2 |
| N2, file di partenza | sì (§1) | a metà: B2 |
| Esterno 1, motivo giusto senza `rst` | sì (prova 4) | quasi: B5 |
| Esterno 2, rilettura dopo lo 0 e 0x08 | sì (§2, prova 1) | sì (`cl_patches.py`, `rst` e `no_cl_errors`) |

Pre-Landing Review: 7 issues (0 critical, 7 informational). Gate edits: none.

**NON PULITO** (0 critici, 1 alto)
