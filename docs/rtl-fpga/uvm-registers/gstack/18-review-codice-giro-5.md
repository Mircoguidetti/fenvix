# gstack `review` completo sul codice, giro 5 (U3, U4, U5b) — 25/12/2026

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** commit `225f1559`: `git diff 3b0698b1 225f1559` di `lab/rtl-fpga`, `deposit_check.py`, `list_binds.py`, `firtool_names.py`, `nomi_firtool.py`, `fnx_da_firrtl.py`, le parti `--backdoor` di `genera.py` e `guscio_comune.cpp`, `PIANO.md` versione 9, i rapporti 16 e 17. Inizio dell'impronta md5: `firtool_names.py` `781fc601`, `deposit_check.py` `fe61a4d3`, `list_binds.py` `4c138e64`.
- **Eseguito, chip in Verilator 5.054 contro guscio, stesso banco, 1 FPGA:** `fi`, `fi2`, `ins`, `sci`, `ge`, `k2` (giro 4) e `as` (nuovo).
- **Eseguito, confronto a caso (`random_backdoor.py`, 2.000 cicli):** due chip nuovi da FIRRTL, `w` (1.733 scritture) e `z` (1.538 scritture). Tutto uguale.
- **Eseguito, nomi di `firtool_names.py` contro la larghezza della variabile nel Verilog:** `w`, `z` e Rocket piccolo. Sul Rocket: 672 nomi, nessuna larghezza diversa. Uno scambio fra due registri larghi uguale così non si vede.
- **Eseguito, `list_binds.py`:** i `bind` dei giri prima e 14 nuovi; il banco del repo con il guscio (12 KEPT, 11 REMOVED, uscita 0).
- **NON verificato:**
  - `uu`, `nest2`, `shad`, `names`, `genb`: non rifatti in simulazione, la macchina era carica. Ho controllato solo che la tabella dei nomi sia la stessa del giro 4 e che `_tree()` non sia cambiata. `shab` non è rifatto per niente;
  - le nove prove di chiusura: la corsa `/tmp/w/f5` era ancora alla parte `gen`. I guasti non li ho lanciati: ho controllato solo che il testo da cambiare ci sia una volta sola, per quelli nei file del repo;
  - confronto a caso su PicoRV32 e Rocket, 2 FPGA, UVM intero, modello dei registri, casi G3.
- **Skill:** gstack `review`, "full review" con `--all-specialists`, a mano, un solo revisore, senza preambolo, telemetria e domande. Nessun altro agente. Scelte: **deciso da Claude, da rivedere**.

## 1. ALTO: `firtool_names.py` accetta la copia con il reset al fronte. Il registro prende un nome e la lettura è sbagliata senza messaggio
**Dove:** `lab/rtl-fpga/g1-g2/firtool_names.py`, `asynchronous()` e il controllo `p not in there` in `main()`.

**Causa:** i registri con il reset asincrono si cercano nel file dato con `--verilog`, non in quello che dice `firtool`. Se quel file è la copia con il reset al fronte (quella che `genera.py` vuole), non se ne trova nessuno. Il controllo "is it the Verilog of ...?" guarda solo i nomi, che nella copia sono gli stessi. Il file dei nomi non dice da quale Verilog viene, e `genera.py` non può accorgersene.

**Controesempio (`as.fir`, `tb_as.sv`):** un registro da 8 bit con il reset asincrono. La copia è fatta con `reset_at_once.py` del repo.

| `--verilog` di `firtool_names.py` | Esito |
| --- | --- |
| `chip.sv` | `0 names ... without: u/reg` (giusto) |
| la copia | `1 names ... without: none` |

Con il secondo file `genera.py --backdoor` finisce bene ("0 registers that cannot be written"). Poi, a 33 ns, con il reset salito e prima del fronte:

| Lettura | Chip | Guscio |
| --- | --- | --- |
| `u.reg_0` | 00, ritorno 1 | **5a, ritorno 1, nessun messaggio** |

Sul Rocket succede lo stesso: con `chip_mux.sv` escono **675 nomi** invece di 672, senza messaggio.

**Perché ALTO, e che cosa lo riduce:** la regola di questo giro dà almeno ALTO a un valore sbagliato senza messaggio, se non è scritto nei limiti **e** giusto per lo standard. Il piano ne parla, ma il valore giusto è 00. Però serve dare allo strumento un file diverso da quello scritto nelle sue istruzioni (`chip.sv`). Con il comando di `rifai_uvm.sh` non succede: lì i 3 registri del Rocket restano fuori. Chi conta solo l'uso scritto nelle istruzioni può dargli MEDIO.

**Correzione consigliata (deciso da Claude, da rivedere):** prendere i registri asincroni da `firtool`, che lo strumento chiama già, oppure rifare il Verilog dal `.fir` e fermarsi se `--verilog` è diverso. Prova da aggiungere: `as.fir` con la copia deve fermarsi o lasciare `u/reg` senza nome.

## 2. BASSO: `list_binds.py` toglie ancora un `bind` giusto, con un motivo falso, in quattro forme rare
**Dove:** `lab/rtl-fpga/g1-g2/list_binds.py`, `constants_read()`, le righe che riempiono `words`. **Prova (`lb5.sv`, `lb6.sv`, chip `c1x.sv`):**

| `bind` | Esito |
| --- | --- |
| porta del modulo legato con la barra: `.\d.x (d__i)` | REMOVED: `it names d.x, which is not a port of c1x` |
| parametro con la barra: `#(.\LIM (8'h4))` | REMOVED: `it names LIM, ...` |
| modulo legato con la barra: `bind c1x \chk.z p2 (...)` | REMOVED: `it names chk, ...` |
| spazio dopo `::`, e il chip ha una costante con lo stesso nome: `cfg:: K1` | REMOVED: `it names c1x.K1, a constant inside the chip` |

**Causa:** i nomi con la barra si prendono tutti, anche quelli dopo un punto, che sono del modulo legato. `(?<!::)` non vede lo spazio. Con il codice di prima (`3b0698b1`) questi `bind` erano già REMOVED: non è un peggioramento. Sono nell'elenco, quindi niente in silenzio. **Correzione:** saltare i nomi con la barra dopo un punto e gli spazi dopo `::`, oppure scriverlo nei limiti.

## I rilievi dei giri prima
| Rilievo | Stato | Come l'ho rifatto |
| --- | --- | --- |
| 16-1 A: `small_0` di `firtool`, due istanze | **chiuso** | `fi`: 11, 22, `q` ce poi a8 su tutti e due, 0 messaggi |
| 16-1 B: con un filo `time` | **chiuso** | `fi2`: 11, 22, 33 su tutti e due; `time_0`, che è un filo, dà il messaggio e torna 0 |
| 16-2: costante di un package | **chiuso** | `pkb.sv`: `p1` e `p2` KEPT |
| 16-3: `if` dentro `if`, indice negativo | **chiuso** | è scritto nei limiti |
| 16-4: istanza `\k.9` | **chiuso** | `lbx.sv`: KEPT |
| 17-1: `.*` con un parametro | **chiuso** | `bs1` ... `bs4`: 4 su 4 KEPT |
| 17-2: accesso in un `final` o al tempo 0 | **chiuso, solo letto** | messaggio nuovo in `guscio_comune.cpp` e riga nei limiti; non rifatto |
| 14-1 A, 14-1 B, 14-2, 15-1 | **chiusi** | `ins`, `sci`, `ge`, `k2`: stessi valori; in `sci` la scrittura di `u1.s` dà il messaggio e torna 0 |
| 14-3, 15-3, 13-4: array e più istanze in un `bind` | **chiusi** | `lby.sv`: esiti giusti |
| 14-4: `coverage.dat` nel repo | **chiuso** | `git ls-files` non lo ha |
| 15-2: istanza del chip con la barra | **chiuso** | è scritto nei limiti |
| 12-1, 13-1, 13-3, 13-5 | **chiusi al giro 4** | qui solo la tabella dei nomi: uguale |
| 13-2: registro con `<=` letto già nuovo | **chiuso al giro 4** | non rifatto |

## Provato a rompere, nessun rilievo
- **Nomi da FIRRTL (`w`, `z`):** catene `logic`, `logic_0`, `logic_0_0`; parole riservate su tre livelli di istanze; `0y` insieme a `_0y`; `a__b`; memorie `reg` e `reg_0`; memoria con maschera. Nessuno scambio.
- **Istanza `m_ext` insieme alla memoria `m`:** tutte e due restano senza nome e sono nell'elenco.
- **Campo `v.a` insieme al registro `v_a`:** il convertitore si ferma con `nome v_a ripetuto`.
- **`list_binds.py`:** `$clog2`, `$bits`, `inside`, fette, `cfg ::A`: KEPT giusti; costante del chip scritta `\K1`: REMOVED giusto.

## Specialisti
| Foglio | Esito |
| --- | --- |
| testing, testing-reliability, targeted | al rilievo 1 manca la prova: `arst` controlla solo il Verilog giusto |
| reliability, cross-cutting, caso limite | rilievo 1 |
| api-contract | rilievi 1 e 2 |
| maintainability, simplification, security, performance | niente di provato |
| data-migration, design, state-machines | non riguardano questo diff |

Controllo dei cancelli (`gstack-gate-diff 3b0698b1`): 3 segnalazioni, nessuna è un rilievo. Due sono `noqa` sull'ordine degli import, una è `[skip ci]` nel messaggio del commit, voluta.

## Conto
CRITICO 0, ALTO 1, MEDIO 0, BASSO 1. Prove in `/tmp/rev-gstack-c5` (cartella temporanea): `fn.sh`, `gf.sh`, `pair.sh`, `cmpw.py`, i chip e i banchi.

**NON PULITO**
