## Cosa ha verificato / cosa NON ha verificato

Revisore esterno indipendente, 25/12/2026, sul commit `a677285d`. Ha ricevuto solo i file e la domanda. Non ha letto gli altri file di questa cartella.

**Verificato:**
- letto tutto `lab/rtl-fpga/g1-g2/list_binds.py`, `prova_binds.py`, `binds/chip.sv`, `binds/tb.sv` e la modifica `git diff d2c2c21c HEAD -- lab`;
- 16 banchi nuovi in `/tmp/rev-ext-c8` (`a1.sv` ... `a16.sv`), tutti passati a `list_binds.py` con il guscio vero `/tmp/w/f5/chip/guscio_chip.sv`; il comando è in `/tmp/rev-ext-c8/run.sh`;
- per 6 di questi (`a2`, `a7`, `a8`, `a9`, `a10`, `a14`) la simulazione con il chip; per `a2` e `a14` anche quella della copia;
- la modifica nuova, dove regge:
  - una classe usata solo da un `bind` tolto, con una variabile `static` che conta: stesse righe con il banco e con la copia (`a2`);
  - classi con parametri di numero e di tipo, dove la prima la usa solo il `bind` tolto: nessuna fermata sbagliata (`a3`, `a15`);
- `bind chip:dut`, `bind chip:tb.dut`, `bind tb.dut` e un modulo dentro un altro: Verilator non li legge e il programma si ferma con un messaggio (`a4`, `a5`, `a12`, `a13`).
- una cartella di uscita con un file dentro ferma il programma: `give a new folder, or an empty one`, uscita 1.

**NON verificato:**
- `prova_binds.py` e `prova_faults.py` non rifatti (era in corso la corsa intera delle prove);
- nessuna corsa della copia con il guscio: il guscio è stato solo letto da Verilator, con `--wrapper`;
- nessun banco UVM vero; l'opzione `-v` non provata; nessun simulatore diverso da Verilator.

## Rilievi

### 1. ALTO: le asserzioni di un modulo trovato con `-y` non sono nell'elenco, senza messaggio
`list_binds.py`, funzione `expanded` (righe 225-245; il testo si legge alla riga 227), usata alla riga 320 con `written.get(x['origName'], ())`.

Le asserzioni si cercano nel testo di `verilator -E` sui soli file dati. Un modulo che Verilator trova da solo in una cartella (`-- -y CARTELLA`, un'opzione normale per i moduli di controllo) è nell'albero ma non in quel testo. `written.get(..., ())` dà allora un elenco vuoto e non dice niente.

Prova: `a8.sv` ha `bind chip speaks s(.clk(clk), .x(a));`, e `lib/speaks.sv` ha `c: assert property (...)`.

```
$ bash /tmp/rev-ext-c8/run.sh a8 -- -y /tmp/rev-ext-c8/lib
REMOVED /tmp/rev-ext-c8/a8.sv:1 bind chip speaks s: it is connected to chip.a, inside the chip
USE /tmp/rev-ext-c8/out_a8/a8.sv in the place of /tmp/rev-ext-c8/a8.sv
exit 0
```

L'asserzione c'è e lavora. Con il banco intero e il chip (`obj_a8orig/Vtb`; per questa corsa il valore controllato in `lib/speaks.sv` è stato cambiato da `8'h12` a `8'h11`, così l'asserzione fallisce):

```
c fails tb.dut.s.c
end 45
```

Perché ALTO: il lavoro del programma è dire quali asserzioni si perdono. Qui il `bind` è nell'elenco come tolto, ma sembra che non avesse asserzioni, e l'uscita è 0. La copia del banco è giusta.

**Stessa causa, forme più rare (BASSO, contate insieme come rilievo 3):** vedi sotto.

Come si può chiudere tutta la classe: l'albero di Verilator ha già le asserzioni di ogni modulo legato. Se il testo non ne trova quante ne ha l'albero, o se il modulo non è nel testo, serve un messaggio.

### 2. MEDIO: un `bind` che resta può cambiare quello che legge, e il confronto non lo guarda
`list_binds.py`, `own` (righe 180-209; il punto è la riga 199): `below['addr'] not in self.chip` salta il chip, e con il chip salta anche i moduli dei `bind` rimasti. Inoltre di un nome gerarchico si confronta solo l'ultimo pezzo (`x.get('name')`, riga 197), non dove arriva. `in_chip` dice che un'istanza aggiunta da un `bind` non è il chip, quindi nemmeno il motivo del `bind` lo segnala.

Prova: `a14.sv`. Il modulo `watch` legge `k.n`. `k` è il contatore aggiunto al chip da un altro `bind`, che viene tolto. Nel banco c'è un altro `k`: nella copia `watch` legge quello.

```
$ bash /tmp/rev-ext-c8/run.sh a14
REMOVED /tmp/rev-ext-c8/a14.sv:3 bind chip counter k: it is connected to chip.a, inside the chip
KEPT /tmp/rev-ext-c8/a14.sv:4 bind chip watch w
    assert property c /tmp/rev-ext-c8/a14.sv:2
USE /tmp/rev-ext-c8/out_a14/a14.sv in the place of /tmp/rev-ext-c8/a14.sv
exit 0

banco intero con il chip:   75 c fails
                            end 45
copia con il chip:          end 45
```

L'asserzione è segnata KEPT, ma nella copia non fallisce più. Perché MEDIO e non ALTO: servono insieme un `bind` che legge dentro un altro `bind`, quello letto tolto, e un'istanza con lo stesso nome più in alto. Senza il secondo `k` il programma si ferma con un messaggio (`a16.sv`: `Can't find definition of scope/variable: 'k'`, uscita 1).

### 3. BASSO: altre asserzioni non elencate, stessa causa del rilievo 1
Tutte con uscita 0 e senza messaggio. In tutte e tre la corsa con il chip stampa `c fails tb.dut.s.c` (stesso cambio di valore del rilievo 1).
- `a7.sv`: asserzione dentro `` `ifdef VERILATOR_TIMING ``. L'albero si fa con `--timing`, che definisce quel nome; `verilator -E` in `expanded` no.
- `a9.sv`: modulo con un nome con `\` (`\chk-1 `). Il piano scrive questi nomi solo come `bind` buoni tolti, non come asserzioni perse.
- `a10.sv`: modulo scritto con `macromodule`.

## Conto

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 1 |
| MEDIO | 1 |
| BASSO | 1 |

La modifica nuova (`own` con funzioni e classi a parte, cartella nuova) non ha mostrato errori suoi. I tre rilievi sono in parti che c'erano già prima.

**NON PULITO**
