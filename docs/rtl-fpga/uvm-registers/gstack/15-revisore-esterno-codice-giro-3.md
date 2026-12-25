# Revisore esterno, codice, giro 3 (commit ca48da96, 25/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** incarico (testo 1 e paragrafo 1), `PIANO.md` versione 7, `deposit_check.py`, `deposit_check.cpp`, `guscio_comune.cpp/.h`, `nomi.cpp`, `uvm_hdl_fnx.cpp`, `uvm_dpi_fnx.cpp`, `fnx_uvm.sv`, `list_binds.py`, le parti di `genera.py` per `--backdoor` e l'inizio di `programma.py`. Non ho letto i rapporti degli altri revisori.
- **Provato, con chip e banchi miei in `/tmp/rev-ext-c3`** (chip in Verilator 5.054 contro guscio, stesso banco, `run.sh`):
  - `k2`: istanza `g_0` e blocco `g[0]` nello stesso chip. **Valore sbagliato, rilievo 1**;
  - `k1`: 13 registri e 5 memorie scritti solo dietro un indirizzo di 32 bit, in array di istanze `[0:1]`, `[1:0]`, `[5:4]`, blocchi `generate` crescenti, decrescenti e annidati, memorie `[0:7]`, `[7:0]`, `[8:15]`, `[15:8]` e parola `[0:7]`: tutti i valori uguali;
  - `ta`: tre istanze dello stesso chip nello stesso banco, una con il clock fermato, una con il clock preso da un'uscita a registro della prima, una uscita logica della prima che entra nella seconda; pezzi di vettori `[11:4]`, `[4:11]`, `[0:39]`, `[35:3]`; più scritture nello stesso istante; tempo 1, durante il reset, clock alto, clock a X, blocco `final`. Uguali, tranne i messaggi, il rilievo 2 e il ritardo di un evento già scritto nei limiti (a 330 ns, scrivendo l'uscita usata come clock);
  - `random_backdoor.py`: `ta` con 1 FPGA (3.528 scritture) e con `--F 2` (2.381), `tw` (3.769) e `k3` (3.529) **con la chiave di 32 bit aperta**: tutto uguale. `tw` e `k3` hanno `unique case`, `priority case`, registri uguali fra loro, `casez`, spostamenti oltre la larghezza e bit che il chip da solo non accende mai;
  - `list_binds.py`: interfaccia legata, `bind` dentro un modulo già legato, parametro calcolato, asserzioni in un `generate`, immediate e `final`, `bind` spento da `ifdef`, modulo del chip usato anche dal banco: elenco giusto. Su `c/tb.sv` le righe delle asserzioni sono le stesse, a parte l'ordine e la riga finale del guscio che si mescola nel testo.
- **NON verificato:** PicoRV32 e Rocket; UVM intero (ho usato `mini_uvm.sv`); le prove della cartella `uvm-registers/` rifatte da capo; `--fnx`; `bind` su un percorso di istanza e con l'elenco delle istanze (Verilator 5.054 non li legge); accessi al tempo 0 esatto; blocchi `final` eseguiti dopo quello del guscio.

## Rilievi

### 1. ALTO: un nome letto dà il valore di un altro registro, senza messaggio
**Dove:** `lab/rtl-fpga/g1-g2/deposit_check.py`, `_table`: il ciclo `for r in f.regs.values(): n = reg_of.get(path(r['nome']))` e il controllo dopo, `times[_plain(n)] != 1`. Poi `guscio_comune.cpp`, `fnxg_names`: `g->names[x.d.path] = x`.

**Perché:** `genera._path` scrive nello stesso modo `g_0/c` (registro dell'istanza `g_0`) e `g_0.c` (registro del blocco `g[0]`). `_by_path` guarda se due nomi **del chip** diventano uguali, ma nessuno guarda se due registri **del motore** prendono lo stesso nome del chip. Il nome `g_0.c` è una volta sola nell'albero, quindi passa. Nella tabella entra due volte e in C++ vince l'ultimo, quello sbagliato.

**Controesempio:** `/tmp/rev-ext-c3/k2/k2.sv`, banco `/tmp/rev-ext-c3/k2/tb.sv`. Il bus scrive 11 nel registro dell'istanza `g_0`, 22 in `g[0].u.c`, 33 in `g[0].c`. Comandi: `bash gen.sh k2 k2`, poi `bash run.sh k2 k2 k2/k2.sv`.

| Lettura | Chip in Verilator | Guscio |
| --- | --- | --- |
| `tb.dut.g_0.c` | 11, ritorno 1 | **33, ritorno 1, nessun messaggio** |
| `tb.dut.g[0].u.c` | 22 | 22 |
| `tb.dut.g[0].c` | 33 | errore "not a register", ritorno 0 |

`k2/gen/names_k2.json` ha due righe con `"path": "g_0.c"`, una con `"engine": "g_0/c"` e una con `"engine": "g_0.c"`. `genera.py` finisce con esito 0. Il controllo a caso non trova la differenza nelle letture perché i registri cambiano solo a un indirizzo di 32 bit, come i normali registri di configurazione. Le scritture invece si fermano con un messaggio: tutte e due le righe sono in sola lettura.

**Quanto è raro:** serve un'istanza `X_N` e un blocco `X[N]` nello stesso modulo, con un registro dello stesso nome. Resta ALTO perché è un valore sbagliato in silenzio, e il piano (punto 1.2) dice che non può succedere. Se i registri cambiano spesso, `genera.py` si ferma con un messaggio (visto su una prima versione di `ta`).

**Correzione possibile:** se due registri o memorie del motore prendono lo stesso nome del chip, lasciarli fuori tutti e due; e in `fnxg_names` fermarsi su un nome ripetuto.

### 2. BASSO: un chip con il nome dell'istanza scritto con `\` non si raggiunge per nome
**Dove:** `genera.py`, `$sformatf("%m")` passato a `fnxg_names`, e `guscio_comune.cpp`, `fnxg_hdl`, confronto del percorso.
**Prova:** `/tmp/rev-ext-c3/a/tb.sv`, istanza `\u.x `. `uvm_hdl_read("tb.\u.x .up")` dà b6 con ritorno 1 sul chip; sul guscio dà "not inside a chip that the engine runs" e ritorno 0. C'è il messaggio, quindi nessun valore sbagliato in silenzio, ma non è fra i limiti.

### 3. BASSO: un `bind` con un array di istanze ferma `list_binds.py` con una causa sbagliata
**Dove:** `list_binds.py`, `statement`: confronta il testo con il nome dell'albero.
**Prova:** in `/tmp/rev-ext-c3/c/tb.sv` la riga `bind chip chk arr [1:0] (.clk(clk), .x({q, y}));` (tolta dopo la prova) dà `line 10: the bind of arr__BRA__0__KET__ comes from a macro, take it away by hand`. Non c'è nessuna macro e il `bind` prende solo porte. L'elenco non esce.

## Conto
CRITICO 0, ALTO 1, MEDIO 0, BASSO 2.

**NON PULITO**
