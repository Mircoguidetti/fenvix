# Passaggio: l'innesto C delle memorie riempite da file, per chi vede solo il repository (25/12/2026)

**In breve.** Le modifiche da 1 a 6 sono nel ramo comune (innesto A, a6fff021; innesto B, c219dd64). Resta l'innesto **C**: la modifica 7, il traduttore. Non può partire oggi: aspetta il traduttore nuovo, che è un lavoro di altri.

Parole usate: **innesto** è portare nei file veri una modifica già provata in copia; **ramo comune** è `claude/agenti`; **cancello** è l'elenco di quello che dev'essere finito prima di un innesto; **immagine** è il contenuto iniziale di una memoria.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** gli innesti A e B, con le prove di `INNESTO-A.md` e `INNESTO-B.md`. In quelle prove la modifica 7 c'era, sul traduttore del commit 30076969: da `$readmemh` ai valori, uguale a Verilator.
- **NON verificato:** la 7 sul traduttore di oggi, dove **non entra** (`front/check.py`, `front/execute.py` e `front/netlist.py` sono cambiati); niente su una FPGA vera.

## 1. Dove siamo
| Innesto | Modifiche in `lab/rtl-fpga/memory-images/ported/` | Stato |
| --- | --- | --- |
| A | 1 contratti e lettori, 2 compilatore, 3 modelli | **entrato** |
| B | 4 UVM, 5 core v4 e corsia, 6 libreria dell'host, `host-v4.patch` | **entrato** |
| C | 7 traduttore | da riportare a mano, aspetta il cancello |

Finché manca C, un circuito Verilog con `$readmemh` si ferma nel traduttore. Fermarsi è giusto: nessuno parte in silenzio con la memoria a 0.

## 2. Il cancello
**C parte quando nel ramo comune c'è, chiuso, il traduttore nuovo:** lettura pulita, corsa intera a zero, ChiBench, chip interi. Il 25/12 **manca**: è sul ramo `claude/project-thread-onealv`, e il lavoro continua su `claude/project-thread-txxx7j`. Mettere il traduttore nuovo dentro `converti.py` è un'altra cosa e vuole il sì di Mirco.

**Prima dell'innesto si chiede al coordinatore del progetto se qualcun altro sta innestando** e si aspetta la risposta.

## 3. Preparare la macchina
1. Clonare con tutta la storia: servono i commit c63cefc3 e 30076969.
2. `bash lab/rtl-fpga/installa.sh`, poi `source /home/claude/strumenti/ambiente.sh` e `P=/home/claude/strumenti/venv/bin/python3`. In quel Python devono esserci `kahypar==1.3.7` e `numpy==2.2.6`: senza `kahypar` i compilatori si fermano tutti uguale e le prove sembrano passare.
3. Tutto fuori dal repository. Il file da seguire è `lab/rtl-fpga/memory-images/README.md`. Le cartelle di lavoro si fanno così, da `lab/rtl-fpga/memory-images/`:

```
$P -I build_tree.py /tmp/tree; $P -I build_tree.py /tmp/base --base                # l'albero vecchio intero: serve solo per WORK e PICO
make -C /tmp/tree/lab/rtl-fpga/runtime-host; make -C /tmp/base/lab/rtl-fpga/runtime-host
$P -I proofs/prove_circuits.py /tmp/tree /tmp/work --no-batches                    # WORK
$P -I proofs/uvm.py /tmp/tree /tmp/work 1; $P -I proofs/uvm.py /tmp/tree /tmp/work 2
$P -I proofs/lane.py /tmp/tree /tmp/work; $P -I proofs/stops.py /tmp/tree /tmp/base /tmp/work
$P -I proofs/pico_reference.py /tmp/tree /tmp/pico                                 # PICO
```

## 4. Innesto C, passo per passo
1. **Riportare la 7 a mano** sul traduttore finale, partendo da `ported/7-translator.patch`. Cambia solo `traduttore-radice/front/`. `patches/` non si cambia mai.
2. **Fare il commit candidato** in un worktree, senza push. Nello stesso commit le righe di `ported/paths.txt` passano in `proofs/paths.txt`, e in `docs/rtl-fpga/contratti/FNX-IR.md` §5 si toglie "oggi si ferma anche lui".
3. **Le due copie, senza `--front`:** si prova il traduttore vero. `build_tree.py /tmp/before --at COMMIT_PRIMA --base` e `build_tree.py /tmp/after --at CANDIDATO --base`.
4. **Le prove**, tutte sull'albero innestato: `prove_circuits.py` (43 circuiti, 0 sbagliati), `rom_values.py` e `uvm.py` 1 e 2, `lane.py`, `host.py`, `stops.py`, `same.py`, `opening.py` con `--more ported/paths.txt`, `faults.py` senza `--graft`. In `faults.py` si devono vedere anche "the range of the call is not in the image" e "an `if` around the call is forgotten".
   Senza `--graft`, `stops.py`, `opening.py` e `faults.py` vogliono come BASE un albero **senza nessuna** delle sette modifiche: `/tmp/base`, non `/tmp/before`. Per `opening.py` questa forma è stata provata il 26/12 sul ramo comune b887835e, con la 7 sul traduttore del 30076969: passa tutta. Le altre due dentro il repository di oggi: `stops.py` passa, è una delle sue prove; `faults.py` **non è stata provata**.
   Se `opening.py` dice "not in paths.txt", dopo sono arrivati altri file: si guarda ognuno e si aggiunge la riga, come in [OPENING-26-12.md](OPENING-26-12.md).
5. **Tutti i casi noti del traduttore** senza file di memoria, prima e dopo: 0 diversi. Poi una sua corsa.
6. **gstack `review` completa e un revisore esterno nuovo**, finché è pulito. Poi un solo push su `claude/agenti`. Se il `git pull` prima del push porta cambi sotto `lab/rtl-fpga/` o `docs/rtl-fpga/`, si rifanno `prove_circuits.py`, `same.py` e l'unione con i rami in corso.

## 5. Trappole
- **"Entra senza conflitti" non vuol dire "funziona".** Nell'innesto B tutto entrava, e le prove dello scambio si fermavano: un programma di prova copiava le memorie senza dire `loadable`.
- **Guardare il codice d'uscita di ogni prova,** non solo l'ultima riga: `uvm.py` si fermava perché il generatore del guscio era diventato più severo.
- `same.py` sul ramo comune con il traduttore che si ferma passa sempre: i circuiti "uguali" devono essere più di zero per il v4 con 1 e 2 FPGA e per la corsia (218 il 25/12).
- Una modifica fatta a mano al compilatore la vede solo `prove_circuits.py`. Se il compilatore cambia (A3), rilanciarla, e `proofs/changed_mutants.py` sulle righe nuove.
- `faults.py` si ferma subito se un testo da cambiare non c'è più: quel file è cambiato, e l'errore apposta va riscritto.
- `cl-v4-exchange/make_rtl.py` aggiorna solo le righe che ci sono già in `sources.txt`: un file nuovo letto dalle prove va aggiunto a mano.
- Prove più lunghe di pochi minuti: GitHub Actions, con una riga per macchina in `github/run.txt`. Parte solo dal ramo scritto in `.github/workflows/memory-images.yml`: chi lavora da un altro ramo cambia quella riga. Solo macchine gratuite, al massimo 4 insieme.

## 6. Limiti che restano
- Programma che comanda le FPGA: rifiuta un programma con immagini e dice perché. Per accettarlo serve che le sue corse a caso lo provino: lavoro a parte.
- Memorie più grandi di 64 KiB per core: è un altro lavoro (ramo `claude/project-thread-nk9jy3`), che parte dopo B.
- Un file di programma 101 o 102 rovinato a mano, con dentro chiavi della v4, dà un errore di Python e non un messaggio chiaro quando si cambia l'immagine. Non dà valori sbagliati. Altri due casi simili sono in `INNESTO-B.md`.
- `genera.py --backdoor` (la scrittura dei registri per nome da UVM) si ferma con un circuito che ha immagini, con un errore di Python. Oggi nessun circuito così ci arriva; dopo l'innesto C, chi tiene `g1-g2` deve insegnargli `take_images`.
- Le decisioni prese da Claude e da rivedere sono in `RISULTATI.md` e in `gstack/`.
