# Revisore esterno: unione con `claude/agenti` e lista dei `bind`

HEAD letto: `ef3cb1ef`. Cartella delle prove: `/tmp/rev-ext-c18`.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (con comandi eseguiti):**
- **Niente perso nell'unione.** Per ogni file di `lab` cambiato dal nostro lato, le righe aggiunte e tolte rispetto all'altro lato sono le stesse del nostro lavoro da solo. Nessun file diverso.
- **Memorie con `$readmem`, strada `--verilog`.** 43 circuiti di `memory-images/circuits` e 5 miei, con `--backdoor --senza-confronto --accetta-rapporto`: nessun guscio, sempre un messaggio del convertitore. L'unico che passa è `outside_ram`, che non ha `$readmem`.
- **Strada FIRRTL** (`fnx_da_firrtl.py`, due annotazioni diverse per il file della memoria): si ferma, "contenuto iniziale da file ... non supportato".
- **Strada `--fnx` con `--firtool-names`** e un FNX-IR `fnxir 100` fatto a mano: si ferma sia con il confronto sia con `--senza-confronto`. `firtool_names.py` si ferma anche lui su quel file. Il modo in cui si ferma è nel rilievo 1.
- **Programma di versione 101 con accesso per nome.** Oggi non ci si arriva. L'ho provato in una copia del codice con i due blocchi tolti (`deposit_check.py` e la chiamata in `genera.py`), sul circuito `shell`:
  - 1 FPGA (0 letture anticipate): letture, scritture di `pc` e `sum` e memoria uguali al chip in Verilator; l'unica differenza è l'uscita letta nello stesso istante della scrittura, limite 3 già scritto;
  - 2 FPGA (1 lettura anticipata): le scritture danno il messaggio e tornano 0, i valori letti restano quelli del motore. Nessun valore sbagliato in silenzio.
- **`deposit_check.cpp` con `fnxm_carica_images`** (`ef3cb1ef`): giusto, è la stessa funzione del guscio. Con un programma di versione 1 il guscio si fa ancora (cartelle `base` e `i4`).
- **`list_binds.py`**, versione di prima (`cd7e9ccc`) e di adesso, su 8 forme di file incluso: rilievo 2.

**NON verificato:**
- le prove intere (`rifai_uvm.sh`), che girano già altrove;
- chip grandi con memorie riempite da file; altri circuiti di versione 101 oltre a `shell`;
- il traduttore dell'altro lato non ancora unito (patch 7): quando arriva, la strada `--verilog` si aprirà e questa lettura va rifatta;
- nessun `bind` perso trovato con il codice nuovo, ma è una lettura del codice più 8 forme, non una prova di tutte le forme.

## Rilievi

### 1. BASSO: con `--fnx` e `--senza-confronto` ci si ferma con un errore di Python, non con un messaggio di `genera.py`
`genera.py` riga 2272: attorno a `DC.table` si prende solo `DC.DepositError`; `f.mems` con un'immagine dà `ErroreFnx`, che passa.

Comando (in `/tmp/rev-ext-c18/b`): `genera.py --top shell --verilog shell.sv --fnx img.fnx --rapporto rep.json --firtool-names img.names.json --backdoor --senza-confronto --accetta-rapporto -o i2`
```
  File ".../fase1/fnxir/fnx.py", line 49, in mems
fnx.ErroreFnx: shell: memorie con un contenuto iniziale (immagine), qui non gestito: mem
exit 1
```
Il guscio non si fa e l'ultima riga dice il motivo, quindi nessun danno. Restano nella cartella `shell.fnx` e `shell.fnxm`. Il limite 10 è vero nella sostanza (non si genera mai). La frase "si ferma con un messaggio" qui è un traceback. In più, con il confronto acceso, il messaggio consiglia `--senza-confronto`, che porta proprio a questo errore.

### 2. BASSO: un chip con un `include` che comincia con una direttiva adesso ferma `list_binds.py`
`list_binds.py`, ciclo su `left` in `Bench.__init__`: ogni accento grave che resta nel testo vale come macro rimasta, anche `` `default_nettype``, `` `timescale``, `` `celldefine``, `` `pragma``, `` `begin_keywords``. Queste non finiscono con `;`, quindi si scarta anche l'istanza che viene dopo. Se quell'istanza è in un file incluso, il controllo sulle righe del modulo non vale (file diverso) e l'istanza del chip passa per un `bind`.

Controesempio (`/tmp/rev-ext-c18/d`): `chip.v` con dentro il modulo `` `include "body.vh"``, e `body.vh`:
```
`default_nettype none
sub u(.clk(clk), .d(d), .q(q));
```
- prima (`cd7e9ccc`): `KEPT tb.sv:7 bind chip check c`, giusto;
- adesso: `list_binds.py: line 2: the bind of u is not a plain bind ... ;, take it away by hand. If it is an instance of the chip, give the file of the module that contains it to --chip`.

Il consiglio non serve: `chip.v` è già in `--chip`, e aggiungere `body.vh` fa fermare Verilator. Lo stesso con le altre quattro direttive. Se fra la direttiva e l'istanza c'è un `;` (per esempio un `wire x;`), funziona. È una forma rara e si ferma con un messaggio: nessuna asserzione persa. Rimedio possibile: non contare le direttive note come macro rimaste.

## Conto
CRITICI 0, ALTI 0, MEDI 0, BASSI 2.

**PULITO**
