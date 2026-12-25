# Passaggio: gli innesti B e C delle memorie riempite da file, per chi vede solo il repository (25/12/2026)

**In breve.** Le modifiche 1, 2 e 3 sono nel ramo comune (innesto A, a6fff021). Restano due innesti: **B** (modifiche 4, 5 e 6, più le correzioni per il programma che comanda le FPGA) e **C** (modifica 7, il traduttore). Nessuno dei due può partire oggi: aspettano lavori di altri, scritti qui sotto.

Parole usate: **innesto** è portare nei file veri una modifica già provata in copia; **ramo comune** è `claude/agenti`; **cancello** è l'elenco di quello che dev'essere finito prima di un innesto; **immagine** è il contenuto iniziale di una memoria; **impronta** è un codice che cambia se il file cambia.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** l'innesto A, con le prove di `INNESTO-A.md`. Le modifiche 4, 5, 6 e `host-v4.patch` entrano sul ramo comune del 25/12 (73e28dc2 con l'innesto A) unito al programma che comanda le FPGA al commit 5dad7d76.
- **Verificato, ma sui file di stamattina e non su quelli di dopo:** le prove della 4, 5 e 6 (`uvm.py`, `lane.py`, `host.py`, `opening.py`) e di `host-v4` con le correzioni.
- **NON verificato:** le prove di B sul ramo comune di domani; la 7 sul traduttore di oggi, dove **non entra** (`front/check.py`, `front/execute.py` e `front/netlist.py` sono cambiati); niente su una FPGA vera.

## 1. Dove siamo
| Innesto | Modifiche in `lab/rtl-fpga/memory-images/ported/` | Stato |
| --- | --- | --- |
| A | 1 contratti e lettori, 2 compilatore, 3 modelli | **entrato** |
| B | 4 UVM, 5 core v4 e corsia, 6 libreria dell'host, `host-v4.patch` | pronte in copia, aspettano il cancello B |
| C | 7 traduttore | da riportare a mano, aspetta il cancello C |

Finché manca C, un circuito Verilog con `$readmemh` si ferma ancora nel traduttore. Finché manca B, un programma con immagini gira nei modelli delle fasi 2 e 3 e si ferma nella corsia, nell'UVM e nell'host. Fermarsi è giusto: nessuno parte in silenzio con la memoria a 0.

## 2. I cancelli
**B parte quando nel ramo comune ci sono, chiusi:**
1. l'UVM G4: c'è già (c350446c è nel ramo comune);
2. l'innesto dell'orologio (E3): c'è già (c09ba66b);
3. il programma che comanda le FPGA, `lab/rtl-fpga/host-v4/`: **manca**. È sul ramo `claude/project-thread-zat7kr` (5dad7d76 il 25/12). `tests/cl.py --first 61 --sequences 1` a 484d4f48 era sbagliata, senza niente di nostro: chiedere se è stata corretta.

**C parte quando nel ramo comune ci sono, chiusi:** il traduttore nuovo (lettura pulita, corsa intera a zero, ChiBench, chip interi) e gli innesti A e B. Il 25/12 **manca**: è sul ramo `claude/project-thread-onealv`, con difetti aperti nel suo `PASSAGGIO.md`. Mettere il traduttore nuovo dentro `converti.py` è un'altra cosa e vuole il sì di Mirco.

**Prima di ogni innesto si chiede al coordinatore del progetto se qualcun altro sta innestando** e si aspetta la risposta. "Far stare 324 core nella FPGA" cambia gli stessi file dello scambio, e il formato v4 del compilatore (A3) quelli del compilatore: se A3 deve cambiare un file della modifica 5, prima entra la 5.

## 3. Preparare la macchina
1. Clonare con tutta la storia: servono i commit c63cefc3 e 30076969.
2. `bash lab/rtl-fpga/installa.sh`, poi `source /home/claude/strumenti/ambiente.sh` e `P=/home/claude/strumenti/venv/bin/python3`. In quel Python devono esserci `kahypar==1.3.7` e `numpy==2.2.6`: senza `kahypar` i compilatori si fermano tutti uguale e le prove sembrano passare.
3. Per lo scambio: `bash lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh CARTELLA`, e `sdk/userspace` di `aws-fpga` al commit c0671419 (i comandi sono in `lab/rtl-fpga/memory-images/github/run.sh`, funzione `aws`).
4. Tutto fuori dal repository. Il file da seguire è `lab/rtl-fpga/memory-images/README.md`; le cartelle di lavoro si fanno così, da `lab/rtl-fpga/memory-images/`:

```
$P -I build_tree.py /tmp/tree; $P -I build_tree.py /tmp/base --base                # l'albero vecchio intero: serve solo per WORK e PICO
make -C /tmp/tree/lab/rtl-fpga/runtime-host; make -C /tmp/base/lab/rtl-fpga/runtime-host
$P -I proofs/prove_circuits.py /tmp/tree /tmp/work --no-batches                    # WORK
$P -I proofs/uvm.py /tmp/tree /tmp/work 1; $P -I proofs/uvm.py /tmp/tree /tmp/work 2
$P -I proofs/lane.py /tmp/tree /tmp/work; $P -I proofs/stops.py /tmp/tree /tmp/base /tmp/work
$P -I proofs/pico_reference.py /tmp/tree /tmp/pico                                 # PICO
```

## 4. Innesto B, passo per passo
1. **Provare che entrano.** `bash github/tree.sh /tmp/prova "4 5 6 host" RAMO_COMUNE`. Se una non entra, si riporta a mano e si riscrive in `ported/`; `patches/` non si cambia mai.
2. **Fare il commit candidato** in un worktree, senza push: `git apply --index` di `4-*.patch`, `5-*.patch`, `6-*.patch`, `host-v4.patch`. Nello stesso commit togliere da `docs/rtl-fpga/contratti/ISA.md` §9 la frase "**Che cosa c'è già (25/12/2026)** …", che dopo B non è più vera. `ISA.md` §8.1 è già entrato con A.
3. **Le due copie** (README, "How a graft is proved"): `--at COMMIT_PRIMA --front --base` e `--at CANDIDATO --front --only 7`. Il traduttore del commit 30076969 va solo nelle copie, **mai nel commit dell'innesto**.
   Per `prefixes.py` servono altri tre alberi, uno per tappa, dal commit di prima: `build_tree.py /tmp/s4 --at COMMIT_PRIMA --front --patches ported --only 4`, poi `/tmp/s5` con `--only 4,5` e `/tmp/s6` con `--only 4,5,6`; si passano con `--tree 4=/tmp/s4 --tree 5=/tmp/s5 --tree 6=/tmp/s6`.
4. **Le prove**, tutte: `prove_circuits.py` (43 circuiti, 0 sbagliati), poi `uvm.py` 1 e 2, `lane.py`, `host.py`, `stops.py --graft 6`, `same.py`, `prefixes.py` per le tappe 4, 5 e 6 con `--tree`, `faults.py --graft 6`, `host_faults.py`. Della corsia (`lane-compiler/README.md`) anche P4, che per l'innesto A non è stata rifatta: STIMATE circa tre ore su 4 processori, si divide con `--part`. Tutte le prove di `host-v4` (`loader.py runs.py reset.py cl.py map.py pico.py`). Le prove della corsia (`lane-compiler/README.md`). Le prove dello scambio (`cl-v4-exchange/github/run.txt`): con file nuovi non partono, quindi **in una copia da buttare** si lancia prima `make_rtl.py` e poi le prove. `lab/rtl-fpga/g4/prova_g4.sh CARTELLA small`, che vuole `installa-rocket.sh` e `pyslang==9.1.0` (comandi in `github/run.sh`, caso `g4`).
5. **Le impronte nel commit vero, solo dopo che le prove sono passate nella copia:** `cl-v4-exchange/make_rtl.py` e `lane-compiler/sources.py write`. Poi il guasto apposta: si cambia un file dell'elenco e il controllo deve fermarsi.
6. **I rami in corso:** `lab/rtl-fpga/lavori-lanciabili/graft_check.sh` con `COMMON`, `HOST`, `BRANCHES` del giorno, `PATCHES=…/ported APPLY="4 5 6" STEPS="6"`. Attenzione: `graft_check.sh` non mette `host-v4.patch`, e senza quella `loader.py` dà differenze. Se `host-v4` è già nel ramo comune, la si mette prima in `COMMON`.
7. **gstack `review` completa e un revisore esterno nuovo**, finché è pulito. Poi un solo push su `claude/agenti`. Se il `git pull` prima del push porta cambi sotto `lab/rtl-fpga/` o `docs/rtl-fpga/`, si rifanno `prove_circuits.py`, `same.py` e i rami in corso.

## 5. Innesto C, che cosa cambia
- La 7 si riporta a mano sul traduttore finale, partendo da `ported/7-translator.patch`. Cambia solo `traduttore-radice/front/`.
- **Niente `--front`:** si prova il traduttore vero. `prove_circuits.py` con tutti i 43 circuiti sull'albero innestato, e `opening.py` sulla sua cartella con `--more ported/paths.txt`. In `faults.py` si devono vedere anche "the range of the call is not in the image" e "an `if` around the call is forgotten".
- Tutti i casi noti del traduttore senza file di memoria, prima e dopo: 0 diversi. Poi una sua corsa.
- Nello stesso commit: le righe di `ported/paths.txt` passano in `proofs/paths.txt`, e in `docs/rtl-fpga/contratti/FNX-IR.md` §5 si toglie "oggi si ferma anche lui".

## 6. Trappole
- **"Entra senza conflitti" non vuol dire "funziona".** Con la 5 senza `host-v4.patch` il caricatore dell'host si unisce e sbaglia.
- `same.py` sul ramo comune senza le due copie passa sempre: il traduttore si ferma uguale nei due alberi. I circuiti "uguali" devono essere più di zero per il v4 con 1 e 2 FPGA e per la corsia (218 il 25/12).
- Una modifica fatta a mano al compilatore la vede solo `prove_circuits.py`. Se il compilatore cambia (A3), rilanciarla, e `proofs/changed_mutants.py` sulle righe nuove.
- `faults.py` si ferma subito se un testo da cambiare non c'è più: vuol dire che quel file è cambiato, e l'errore apposta va riscritto.
- Prove più lunghe di pochi minuti: GitHub Actions, con una riga per macchina in `github/run.txt`. Parte solo dal ramo scritto in `.github/workflows/memory-images.yml`: chi lavora da un altro ramo cambia quella riga. Solo macchine gratuite, al massimo 4 insieme.

## 7. Limiti che restano
- Programma che comanda le FPGA: rifiuta un programma con immagini e dice perché. Per accettarlo serve che le sue corse a caso lo provino: lavoro a parte, dopo B.
- Memorie più grandi di 64 KiB per core: è un altro lavoro ("Memorie più grandi di 64 KiB", ramo `claude/project-thread-nk9jy3`).
- Un file di programma 101 o 102 rovinato a mano, con dentro chiavi della v4, dà un errore di Python e non un messaggio chiaro quando si cambia l'immagine. Non dà valori sbagliati.
- Le decisioni prese da Claude e da rivedere sono in `RISULTATI.md` e in `gstack/`.
