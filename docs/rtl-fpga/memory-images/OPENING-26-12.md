# La prova d'apertura, rimessa a posto (26/12/2026)

**In breve.** `opening.py` cerca i file che aprono un circuito o un programma e chiede, per ognuno, una prova o un motivo: così nessuno perde in silenzio il contenuto iniziale di una memoria. Chiedeva 15 righe, per file arrivati dopo l'elenco. **Nessuno di quei file dà valori sbagliati.** Ora la prova passa sul ramo comune di oggi.

## Cosa ha verificato / cosa NON ha verificato
**Verificato**, sul ramo comune b887835e con la modifica 7 sul traduttore del commit 30076969: `opening.py` intera, 347 file, 0 senza riga, 14 prove passate. E sulla copia di partenza del commit c63cefc3, quella che usa `PASSAGGIO.md` §3: 293 file, 0 senza riga, 12 prove passate (le altre due sono di file nati dopo).
**NON verificato:** che la ricerca trovi ogni file possibile: va a parole, aiuta chi scrive un file nuovo ma non garantisce. Non vede, per esempio, chi conta soltanto le righe di un circuito (`fase2/analisi`, `lr10-fnxir`). La modifica 7 sul traduttore nuovo, che non è ancora finito; niente su una FPGA vera.

## Che cosa era
Il thread delle memorie grandi ne aveva contate 11; altre 4 sono arrivate con la scrittura dei registri da UVM.

| File | Che cosa succede con un'immagine |
| --- | --- |
| `host-v4`: `check.c`, `tests/loader.py`, `tests/programs.py` | il programma è rifiutato con il motivo. Prova nuova `host4`: la loro stessa prova `images` |
| `host-v4`: `machines/model.cpp`, `tests/chip.py`, `tests/faults.py` | non ne possono ricevere uno: si ferma prima |
| `g1-g2/deposit_check.cpp` | parte con il contenuto giusto. Prova nuova in `uvm.py`, con 1 e 2 FPGA |
| `unseen-faults`: `chip.h`, `fault_effect.py`, `test_compile_sh.sh`, `witness_states.py` | si fermano: conoscono solo le versioni senza immagini, o un solo chip fisso |
| `uvm_hdl_fnx.cpp`, `random_backdoor.py`, `xz.cpp`, `probes/backdoor.cc` | falso allarme: usano la funzione `uvm_hdl_deposit` di UVM, che arriva al motore solo da `guscio_comune.cpp`, già in elenco. La ricerca ora la salta |

## Che cosa ho cambiato
- `ported/paths.txt`: 17 righe; `proofs/paths.txt`: una. `proofs/uvm.py` e `proofs/opening.py`: le due prove nuove.
- **La ricerca non vedeva `unseen-faults/fault_effect_2.py`**, che legge i programmi con un lettore suo: cercava "FNXM" solo fra virgolette doppie. Ora lo vede. Anche quel file si ferma davanti a un'immagine.
- Il revisore ne ha trovati altri due che cambiano un programma come testo, `unseen-faults/pick_faults.py` e `lr10-program/faults.py`. Ora la ricerca vede anche questi, e altri tre file uguali. Lasciano nel file l'immagine e la versione, oppure lavorano su un solo programma fisso senza immagini.

## Errori messi apposta
| Errore | Visto da |
| --- | --- |
| un lettore nuovo, copiato in un file senza riga | la ricerca |
| `deposit_check.cpp` apre il programma senza dire che conosce le immagini | la ricerca, e `uvm.py` |
| `check.c` accetta un programma con immagini | la prova `host4` |
| un'altra immagine nel file del programma | `uvm.py`, a ogni corsa |

## Limite trovato, da sistemare dopo l'innesto C
`genera.py --backdoor` con un circuito che ha immagini si ferma con un errore di Python (`deposit_check.py` guarda le memorie dalla porta chiusa). Oggi nessun circuito così ci arriva. Non dà valori sbagliati. Il file è di chi tiene `g1-g2`.

Revisione: [gstack/07-review-opening.md](gstack/07-review-opening.md).
