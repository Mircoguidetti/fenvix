## Cosa ha verificato / cosa NON ha verificato
**Verificato** (commit `c33ed79b`, Verilator 5.054, prove in `/tmp/rev-ext-c13`; "prima" = la versione del commit precedente, eseguita sugli stessi file):
- letta tutta `list_binds.py` e il cambio delle due prove;
- circa 30 banchi piccoli scritti apposta: `bind` fatti da macro nel banco (una riga, più righe con `\`, macro dentro macro, due `bind` in una macro, nome incollato con ``` `` ```, `ifdef` in mezzo, commenti con `;` negli argomenti, istanze in vettore), `bind` in un blocco `generate`, nomi con `\` (anche con `;` nel nome: esce un messaggio), stringhe e commenti che contengono `bind` o `;`, file `include`, `-f`, `-y`, `+incdir+`, percorsi relativi e con link simbolici, più istruzioni sulla stessa riga, chip in più file;
- `prova_binds.py --quick`: 0 errori. I testi dei tre guasti di `prova_faults.py` che toccano il cambio si trovano una volta sola nel codice, e l'elenco ha 67 guasti;
- le due frasi cambiate della riga 1 di `RISULTATI.md`, contro `random_backdoor.py` e `rifai_uvm.sh`.

**NON verificato:** i guasti non li ho rieseguiti; le prove della riga 1 non le ho rieseguite (i numeri li ho confrontati con i log in `/tmp/w/f5/random-*.log`: uguali); nessuna prova con un banco UVM grande oltre a quello di `prova_binds.py`.

## Il cambio è giusto?
Nel banco dato con `--bench`, e nei file che include o che arrivano con `-f`, sì: nessun `bind` perso. Ogni `bind` in una macro provato lì ferma con il messaggio, come prima. Resta un buco nei file che Verilator trova da solo (`-y`).

## Rilievi

### 1. MEDIO: in un file trovato con `-y`, un `bind` scritto con una macro o dopo un commento sparisce dall'elenco senza messaggio (nuovo)
`list_binds.py` righe 141-143 (`in_bind`). Un file di `-y` non è nel testo dopo le macro, quindi si guarda il testo grezzo alla colonna dell'albero. Con una macro nel testo grezzo la parola `bind` non c'è. Con un commento prima, sulla stessa riga, la colonna è sbagliata, perché Verilator conta le colonne dopo aver tolto i commenti. In tutti e due i casi il `bind` passa per un'istanza del chip.

Prova con il commento (`c14/lib/far.sv`, trovato con `-y`; il banco ha `bind chip far p(...)`):
```
/* the output y */ bind chip far two(.clk(clk), .x(y));
```
```
KEPT /tmp/rev-ext-c13/c14/tb.sv:3 bind chip far p
    assert property in_far /tmp/rev-ext-c13/c14/lib/far.sv:2
```
`two` non c'è, nessun messaggio, anche con `--wrapper`. Lo stesso con la macro: `c10` (``` `BIND_SVA(chip, two, y) ```). La versione di prima su `c10` si fermava: `line 5: the bind of two comes from a macro ..., take it away by hand`.

Se il `bind` è su un modulo interno e legge i suoi segnali (`c8`, `c9`), con `--wrapper` esce almeno `DOES NOT BUILD with the wrapper`. Senza `--wrapper` (`c8`) c'è solo `NOT CHECKED with the wrapper`, e il `bind` dentro il chip non è nominato.

Perché non ALTO: serve un file di `-y` con dentro un `bind` in macro o dopo un commento, e il `bind` resta nella copia. È l'elenco a essere incompleto. Non ho trovato un caso in cui l'asserzione smette di funzionare in silenzio con il guscio.

Correzione possibile: aggiungere al testo di `expand` anche i file dell'albero che non ci sono, come fa già `run` con `others`.

### 2. MEDIO: un `bind` da togliere in un file dato con `-f` ferma lo strumento, con un consiglio sbagliato (c'era già)
`list_binds.py` righe 431 e 437-440. La copia del file si scrive, ma la rilettura usa ancora le opzioni di prima, quindi rilegge l'originale. Prova (`c15`: `bench.f` nomina `binds.sv`, con `bind sub probe s(...)`), opzioni `-- -f c15/bench.f`:
```
list_binds.py: the copy of the bench has not the binds of the list: is one in a file that an `include names with its folder? Take them away by hand
```
Uguale con la versione di prima. Lo stesso file dato in `--bench` funziona (`REMOVED ... bind sub probe s`, `USE ...`). Un banco UVM con un file `-f` è normale: basta che il messaggio dica di mettere quel file in `--bench`.

### 3. BASSO: molto lento con un chip grande dato con `-f` (nuovo)
`in_bind` rilegge e ripulisce tutto il file per ogni istanza. `c17`, un file di 311 KB con 4.000 istanze: 78,6 s, prima 0,7 s. Lo stesso file dato in `--chip`: 0,6 s. Basta tenere in memoria il testo di ogni file.

### 4. BASSO: direttiva `` `line `` verso un file che non c'è: errore di Python, non un messaggio (c'era già)
`c5chip.sv`, un chip che comincia con `` `line 1 "gen/chip.vpp" 1 ``: `FileNotFoundError` alla riga 141. Prima si fermava allo stesso modo in un altro punto (`labels`). Lo stesso per un `bind` nel banco (`c16/7.sv`, riga 377).

### 5. BASSO: una macro definita due volte nel banco ferma tutto (c'era già)
`expand` (riga 58) chiama Verilator senza `-Wno-fatal`, che la lettura dell'albero ha. `c7.sv` (`` `define A 1 `` e poi `` `define A 2 ``): `Verilator does not read the bench: %Warning-REDEFMACRO`. Con `-- -Wno-fatal` funziona.

### 6. BASSO: un commento prima del nome, sulla riga di un `bind` del banco, ferma con un motivo sbagliato (c'era già)
`statement`, righe 334-336. `c16/10.sv`, `/* x */ bind sub probe b(...)`: `the bind of b comes from a macro (or its line has letters with accents)`. Non c'è né una macro né un accento. Stessa causa della seconda parte del rilievo 1.

## Riga 1 di `RISULTATI.md`
Giusta. `show` legge tutti i registri due volte per ciclo (`low` e `high`), e delle memorie alcune parole ogni volta, tutte quando `cycle % 64 == 63`. `rifai_uvm.sh` prova 4 chip piccoli (`dev`, `blocking`, `c1`, `c2`), con `dev` anche con `--F 2`, e 2.000 cicli è il valore di default.

## Conto
0 CRITICI, 0 ALTI, 2 MEDI (1 nuovo, 1 che c'era già), 4 BASSI (1 nuovo, 3 che c'erano già).

**PULITO** (0 critici, 0 alti).
