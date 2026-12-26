# gstack `review` completo sul codice, giro 3 (U3, U4, U5b) — 25/12/2026

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** commit `ca48da96`: `deposit_check.py`, `list_binds.py`, tutto `git diff c44ae512 ca48da96`, `PIANO.md` versione 7, il paragrafo 1 dell'incarico, i rapporti 12 e 13. Impronte md5: `deposit_check.py` `f0fe6038`, `list_binds.py` `0f77fc6e`. `uvm_hdl_fnx.cpp` letto in parte; `genera.py` e `guscio_comune.cpp` non riletti in questo giro.
- **Eseguito, stesso banco sul chip in Verilator 5.054 e sul guscio, con `mini_uvm.sv`, 1 FPGA:** i 6 controesempi vecchi (`uu`, `names`, `nest2`, `shad`, `shab`, `genb`) e 3 chip nuovi (`ins`, `sci`, `ge`). I gusci di `genb` e `names` sono quelli già pronti in `/tmp/w/n3`; gli altri li ho rifatti con `--senza-confronto` (la prova chip contro motore di `--backdoor` è girata).
- **Eseguito, solo generazione:** `sc3` (due registri con nomi che si confondono) e `coll` (array `arr` e istanza `arr_0`).
- **Eseguito, codice vecchio:** `ge` generato anche con una copia di `c44ae512`, per vedere se il rilievo 2 è nuovo.
- **Eseguito, `list_binds.py`:** il `bind` doppio del giro prima e altri 7 `bind`, uno su un array di istanze; senza `--wrapper`.
- **NON verificato:** le prove del repo (`prova_*.py`, `rifai_uvm.sh`, `rifai_g12.sh`) e i guasti, non rilanciati; PicoRV32, Rocket, 2 FPGA, UVM intero, modello dei registri, casi G3. Quindi le nove prove di chiusura non sono rifatte qui: ho cercato errori nel codice cambiato.
- **Skill:** gstack `review`, "full review" con `--all-specialists`, seguita a mano da un solo revisore, senza preambolo, telemetria e domande. Nessun altro agente. Scelte prese con la raccomandazione: **deciso da Claude, da rivedere**.

## 1. ALTO: il nome di un'istanza con `__0` e due cifre esadecimali si confonde con un'altra istanza. Valori sbagliati senza messaggio
**Dove:** `lab/rtl-fpga/g1-g2/deposit_check.py`, `_plain()` riga 73 e `_tree()` riga 102. Effetti alle righe 286-287 (`times`), 297 (regola b) e 333-334 (scritto con `=`).

**Causa:** `_tree()` passa da `_plain()` solo il nome della variabile, non il percorso davanti (`before`). La tabella invece passa da `_plain()` tutto il percorso. Quindi `u__031.t` resta `u__031.t` nell'albero, ma nella tabella diventa `u1.t` (31 è il codice di "1"). Se nel chip c'è anche `u1`, il controllo "il nome c'è una volta sola" passa, sul registro sbagliato:
```
albero:  u1.t  u2.t  u__031.t  u__032.t        tabella dopo _plain: u1.t  u1.t  u2.t  u2.t
```

**Controesempio A (`ins.sv`, `tb_ins.sv`), lettura dopo il fronte.** `u1` e `u__032` scrivono `t` con `=`; `u__031` e `u2` con `<=`. Lettura dopo `@(posedge clk); #0 #0`:

| Tempo | `u1.t` chip / guscio | `u__031.t` chip / guscio | `u2.t` chip / guscio | `u__032.t` chip / guscio |
| --- | --- | --- | --- | --- |
| 55 | 22 / 22 | **11 / 22** | 11 / 11 | **22 / 11** |
| 65 | 33 / 33 | **22 / 33** | 22 / 22 | **33 / 22** |
| 75 | 44 / 44 | **33 / 44** | 33 / 33 | **44 / 33** |

Ogni lettura torna 1; messaggi: 0 in tutti e due. Un'unità di tempo dopo sono uguali.

**Controesempio B (`sci.sv`, `tb_sci.sv`), regola (b) sul registro sbagliato.** `u1.s` sceglie il ramo di un `full_case` che il convertitore tiene; `u__031.s` non c'entra. Il resoconto dice `only to read: u__031.s`, e `u1.s` resta scrivibile. La prova a caso non lo vede: la differenza è dietro una chiave di 32 bit. Stesso banco, `uvm_hdl_deposit("tb.dut.u1.s", 3)` al tempo 80:

| | la scrittura dà | `q` a 91 | messaggi |
| --- | --- | --- | --- |
| chip in Verilator | 1 | **11** | 0 |
| guscio | 1 | **55** | 0 |

Per lo standard è giusto il chip. È lo stesso danno del rilievo 13-1, con un'altra strada.

**Perché ALTO:** valore sbagliato senza messaggio, fuori dai limiti scritti; il piano (§1.2) dice che un nome che non c'è una volta sola resta fuori dalla tabella. Non CRITICO: servono nel chip due nomi così insieme, e sono rari.

**Quando non succede:** se i due nomi sono di variabili dello stesso modulo (`x__031` e `x1`, chip `sc3`), tutti e due i lati si trasformano uguale, il nome risulta doppio e i registri restano fuori: è dalla parte sicura.

**Correzione consigliata (deciso da Claude, da rivedere):** non decodificare più niente. L'albero JSON di Verilator 5.054 dà già i nomi leggibili (visto su `esc.sv`: `a__b`, `x[1]`, `b$c`, `u[1].z`, `u__031`). Basta togliere la barra e lo spazio dai nomi di VPI e lasciare gli altri come sono; il controllo "una volta sola" ferma il resto. Aggiungere `ins.sv` e `sci.sv` alle prove, con un guasto; quello di oggi su `_plain` (`prova_faults.py` riga 57) va rifatto.

## 2. MEDIO: registri dentro un blocco `generate` non raggiungibili se un nome finisce con `_` e un numero; non è nei limiti
**Dove:** `lab/rtl-fpga/g1-g2/deposit_check.py`, `hidden` in `_table()`: `re.sub(r'_(\d+)(?=[./])', r'[\1]', ...)` cambia **ogni** `_N` in `[N]`, anche quando fa parte del nome.

**Prova (`ge.sv`, `tb_ge.sv`):** un blocco `st_2`, e un'istanza `u_1` dentro `g[0]` e `g[1]`.

| Nome | Chip | Guscio |
| --- | --- | --- |
| `st_2.t` a 55 | 11 | errore, ritorno 0 |
| `g[0].u_1.t` a 55 | 22 | errore, ritorno 0 |
| `g[1].u_1.o` a 55 | 10 | errore, ritorno 0 |
| `g__a.t`, `g__a.c`, `arr[0].t`, `arr[1].o` | 22, 11, 22, 11 | uguali |

Il resoconto li elenca (`g_0.u_1/o, g_0.u_1/t, g_1.u_1/o, g_1.u_1/t, st_2.t`), quindi non è in silenzio. MEDIO perché nomi come `u_1` sono comuni, l'incarico chiede i registri per nome, e il piano scrive questo limite solo per le memorie.

**In parte è un passo indietro di questo commit.** Lo stesso chip con il codice di `c44ae512` (copia in `oldrepo/`) dà fuori dalla tabella solo `arr_0/o, arr_0/t, arr_1/o, arr_1/t, st_2.t`: `g[0].u_1` e `g[1].u_1` c'erano. La correzione del rilievo 13-5 ha cambiato `(?=\.)` in `(?=[./])`: ora gli array di istanze si trovano, ma si perdono le istanze `u_1` dentro un `generate`. `st_2.t` mancava già prima.

**Correzione consigliata:** partire dai percorsi dell'albero: per ognuno calcolare la forma del convertitore (`[N]` diventa `_N`) e tenere quelli che danno una sola corrispondenza.

## 3. BASSO: `bind` di un array di istanze fermato con un motivo falso
**Dove:** `lab/rtl-fpga/g1-g2/list_binds.py`, `statement()`. **Prova (`lb.sv`):** `bind c0 chk a1 [1:0] (.clk(clk), .x(q));`, tutto sulle porte, scritto senza macro. Uscita: `line 3: the bind of a1__BRA__0__KET__ comes from a macro, take it away by hand`, e nessun elenco. Si ferma, quindi niente in silenzio. **Correzione:** cercare nel testo il nome senza `__BRA__N__KET__`.

## 4. BASSO: un file prodotto da una corsa è nel repo
**Dove:** `lab/rtl-fpga/uvm-registers/coverage.dat`. **Prova:** `git ls-files` lo elenca; il commit `ca48da96` lo aggiunge; dentro c'è un percorso di `/tmp/w/q-binds`. È l'uscita di Verilator per un `cover`. **Correzione:** toglierlo, e far girare quella prova nella sua cartella di lavoro.

## I rilievi del giro prima
| Rilievo | Stato | Come l'ho rifatto |
| --- | --- | --- |
| 12-1 A: `a__b` scritto con `=` | **chiuso** | `uu`: 21, 33, 46 su chip e guscio |
| 12-1 B: istanza `u__1` | **chiuso**, resta la forma `__0XX` | `names`: 22, 33, 44 su tutti e due; vedi il rilievo 1 |
| 12-1 C: nomi con la barra | **chiuso** | `nest2`: tutte le righe uguali |
| 12-2: opzione `-D` | **chiuso** | tolta da `random_backdoor.py` |
| 13-1: regola (b) sul registro sbagliato (variabile di un blocco) | **chiuso** | `shad`: `ph` è in sola lettura, la scrittura dà il messaggio e torna 0. Un'altra strada è aperta: rilievo 1 B |
| 13-2: registro con `<=` letto già nuovo | **chiuso** | `shab`: 11, 22, 33, 44 su tutti e due. Un'altra strada è aperta: rilievo 1 A |
| 13-3: `\esc.x ` | **chiuso** | `genb`: 99 prima, aa al fronte, su tutti e due |
| 13-4: due istanze in un `bind` | **chiuso** | `tb3.sv`: `four` e `five` KEPT |
| 13-5: array di istanze | **chiuso** | `genb`: `arr[1].t` 77 poi 88 su tutti e due; il limite sulle memorie è nel piano. La correzione ha aperto il rilievo 2 |

## Provato a rompere, nessun rilievo
- **Array `arr[1:0]` e istanza `arr_0` nello stesso chip (`coll.sv`):** il convertitore si ferma: `nome arr_0/t ripetuto`.
- **`same_statement`:** due `bind` sulla stessa riga, un commento con `;` in mezzo, un'istanza che si chiama `K` come una costante di un altro modulo, una porta con un nome simile (`four_`): KEPT e REMOVED giusti.
- **Registro con `=` in un blocco `generate` con `__` nel nome (`g__a.t`):** uguale al chip.

## Specialisti
| Foglio | Esito |
| --- | --- |
| testing, testing-reliability, targeted | al rilievo 1 mancano prova e guasto |
| reliability, cross-cutting, caso limite | rilievi 1 e 2 |
| maintainability, simplification | rilievi 3 e 4; `_plain` si può accorciare (rilievo 1) |
| security, performance, api-contract | niente di provato |
| data-migration, design, state-machines | non riguardano questo diff |

Controllo dei cancelli (`gstack-gate-diff c44ae512`): una sola riga segnalata, `[skip ci]` nel messaggio del commit. È voluta (zero macchine di GitHub).

## Conto
CRITICO 0, ALTO 1, MEDIO 1, BASSO 2. Prove in `/tmp/rev-gstack-c3` (chip, `tb_*.sv`, `g.sh` per il guscio, `pair.sh` per il confronto), cartella temporanea.

**NON PULITO**
