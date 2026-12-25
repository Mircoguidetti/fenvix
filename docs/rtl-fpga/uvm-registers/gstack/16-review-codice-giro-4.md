# gstack `review` completo sul codice, giro 4 (U3, U4, U5b) — 25/12/2026

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** commit `3b0698b1`: `deposit_check.py` e `list_binds.py` quasi interi, l'inizio di `deposit_check.cpp`, `git diff ca48da96 3b0698b1` di `lab/rtl-fpga`, `PIANO.md` versione 8, il paragrafo 1 dell'incarico, i rapporti 14 e 15, `g4/fnx_da_firrtl.py`, l'inizio di `fase1/banco/nomi_firtool.py`. Impronta md5 di `deposit_check.py`: `694c765e`.
- **Eseguito, stesso banco sul chip in Verilator 5.054 e sul guscio, con `mini_uvm.sv`, 1 FPGA:** i chip dei giri prima, tutti rifatti con il codice di adesso (elenco nella tabella in fondo), e 2 chip nuovi che vengono da FIRRTL (`fi`, `fi2`, fatti con `--senza-confronto`).
- **Eseguito, solo i nomi (`nm.py`):** per 3 chip Verilog nuovi (`gb`, `gc`, `gd`) il nome del convertitore contro quello dell'albero. Ogni registro ha una larghezza diversa, così uno scambio si vede. 33 nomi trovati, nessuno scambiato.
- **Eseguito, `list_binds.py`:** 13 `bind` nuovi con `__` nei nomi, array, costanti, package e nomi con la barra; senza `--wrapper`.
- **NON verificato:** le prove del repo (`prova_*.py`, `rifai_uvm.sh`, `rifai_g12.sh`) e i guasti, non rilanciati: le nove prove di chiusura non sono rifatte qui. PicoRV32, Rocket, 2 FPGA, UVM intero, modello dei registri, casi G3. Non ho cercato se nel Rocket c'è una coppia di nomi come quella del rilievo 1, né se quel rilievo c'era già nei commit prima. `genera.py` e `guscio_comune.cpp` letti solo dove sono cambiati.
- **Skill:** gstack `review`, "full review" con `--all-specialists`, seguita a mano da un solo revisore, senza preambolo, telemetria e domande. Nessun altro agente. Scelte prese con la raccomandazione: **deciso da Claude, da rivedere**.

## 1. ALTO: chip da FIRRTL, un nome cambiato da `firtool` può essere quello di un altro registro. Valori sbagliati senza messaggio
**Dove:** `lab/rtl-fpga/g1-g2/deposit_check.py`, `_table()`, riga 282 (`moved`), usata alle righe 287 e 297.

**Causa:** `firtool` aggiunge `_0` ai nomi che sono parole riservate (`small`, `time`, `reg`, `large`). Se il nome con `_0` c'è già, cambia anche quello. L'FNX-IR tiene i nomi di prima:

| FIRRTL e motore | Verilog |
| --- | --- |
| istanza `small` | `small_0` |
| istanza `small_0` | `small_0_0` |
| filo `time` | `time_0` |
| registro `time_0` | `time_0_0` |

`moved` cerca questo caso solo se il nome cambiato è l'**ultimo pezzo** del nome di **un altro registro**. Non vede un'istanza (`small_0/c` non finisce con `_0`) e non vede un filo (`time` non è nel motore).

**Controesempio A, due istanze (`fi.fir`, `tb_fi.sv`).** Due registri di configurazione a due indirizzi di 32 bit. Il banco scrive 11 in `small` e 22 in `small_0`, poi legge e scrive `tb.dut.small_0.c`:

| | Chip | Guscio |
| --- | --- | --- |
| lettura di `small_0.c` | 11, ritorno 1 | **22, ritorno 1, nessun messaggio** |
| `q` prima della scrittura | ce | ce |
| `q` dopo aver scritto 77 | a8, ritorno 1 | **9b, ritorno 1, nessun messaggio** |

`gen/fi/names_fi.json` ha `"path": "small_0.c"` con `"engine": "small_0/c"`. `genera.py` finisce bene: "0 registers that cannot be written".

**Controesempio B, le uscite sono diverse e c'è anche un filo (`fi2.fir`, `tb_fi2.sv`).** Qui la prova a caso vede la differenza **in scrittura** e mette i due registri in sola lettura, ma la lettura resta sbagliata:

| Lettura | Chip | Guscio |
| --- | --- | --- |
| `small_0.c` | 11 | **22, ritorno 1, nessun messaggio** |
| `time_0` | 00 | **33, ritorno 1, nessun messaggio** |

**Perché ALTO:** valore sbagliato senza messaggio. Nei limiti c'è scritto il contrario: i registri che `firtool` ha rinominato danno un messaggio. Anche la frase del piano "due registri diversi non possono diventare uguali" non vale per questa strada. Non CRITICO: servono insieme un nome riservato e lo stesso nome con `_0`, e registri che cambiano di rado. La strada è quella usata per il Rocket (`--fnx-from firrtl`).

**Correzione consigliata (deciso da Claude, da rivedere):** non indovinare. `fase1/banco/nomi_firtool.py` legge già da `firtool` il nome finale di ogni istanza e registro (`hw.verilogName`): usarlo per la tabella. In più piccolo: fuori dalla tabella ogni nome in cui **un pezzo qualsiasi** del percorso, senza `_N` finale, è una parola riservata. Aggiungere `fi.fir` e `fi2.fir` alle prove, con un guasto: oggi `with_names` prova solo la strada Verilog.

## 2. MEDIO: un `bind` sulle porte che usa una costante di un package viene tolto, con un motivo falso
**Dove:** `lab/rtl-fpga/g1-g2/list_binds.py`, `constants_read()`, riga 158: `[A-Za-z_][\w$]*(?!\s*::)`.

**Causa:** davanti a `cfg_pkg::MAX` l'espressione torna indietro di una lettera e prende `cfg_pk`.

**Prova (`pkb.sv`, chip `c1x.sv`):**
```
bind c1x chk #(cfg_pkg::MAX) p1 (...)   REMOVED ... p1: it names cfg_pk, which is not a port of c1x
bind c1x chk #(8'h12)        p2 (...)   KEPT
```
Il piano (§2) dice che un nome di un package va bene, e la prova 4 dell'incarico vuole che le asserzioni sulle porte restino. Il `bind` è nell'elenco, quindi non sparisce in silenzio: per questo MEDIO.

**La prova del repo non lo vede per caso:** in `binds/tb.sv` il package si chiama `limits` e il modulo legato `limit`. La lettera persa dà proprio `limit`, che è un nome permesso.

**Correzione consigliata:** `[A-Za-z_][\w$]*+(?!\s*::)` (provata: resta fuori `cfg_pk`); nella prova cambiare il nome del package.

## 3. BASSO: `if (A) if (B) begin : foo` e i cicli con indice negativo non si trovano per nome, e non è nei limiti
**Dove:** `deposit_check.py`, `_tree()`, `walk`. **Prova (`nm.py` su `gd.sv` e `gb.sv`):** il convertitore chiama il registro `foo.r`, Verilator `genblk1.foo.r`; il blocco `neg[-1]` è `neg_-1.r` nel motore. Nei due casi il registro non ha un nome nella tabella. Finisce nell'elenco dei registri senza nome, quindi nessun valore sbagliato. **Correzione:** scriverlo nei limiti.

## 4. BASSO: un `bind` con il nome scritto con `\` ferma `list_binds.py` con una causa sbagliata
**Dove:** `list_binds.py`, `statement()`, riga 221. **Prova (`lbx.sv`, riga 12):** `bind c1x chk__a #(1) \k.9 (...)` dà `line 12: the bind of k.9 comes from a macro, take it away by hand`. Non c'è nessuna macro. Si ferma, quindi niente in silenzio. **Correzione:** accettare la barra davanti al nome.

## I rilievi dei giri prima, rifatti con il codice di adesso
| Rilievo | Stato | Come l'ho rifatto |
| --- | --- | --- |
| 14-1 A: `u__031` confuso con `u1`, lettura | **chiuso** | `ins`: a 55, 65 e 75 tutte le letture uguali su chip e guscio (22, 11, 11, 22 a 55) |
| 14-1 B: regola (b) sul registro sbagliato | **chiuso** | `sci`: in sola lettura ora è `u1.s`; la scrittura dà il messaggio e torna 0 |
| 14-2: nomi `st_2`, `u_1` in un `generate` | **chiuso** | `ge`: i 7 nomi uguali su tutti e due, 0 messaggi |
| 14-3 e 15-3: `bind` di un array di istanze | **chiuso** | `lb.sv`: `a1` KEPT; altri due array giusti in `lby.sv` |
| 14-4: `coverage.dat` nel repo | **chiuso** | `git ls-files` non lo ha più |
| 15-1: istanza `g_0` e blocco `g[0]` | **chiuso** | `k2`: 11, 22, 33 su tutti e due |
| 15-2: istanza del chip con la barra | **chiuso** | è scritto nei limiti del piano |
| 12-1 A, B, C | **chiuso** | `uu`, `names`, `nest2`: tutte le righe uguali |
| 13-1: variabile di un blocco | **chiuso** | `shad`: `ph` in sola lettura, la scrittura dà il messaggio e torna 0 |
| 13-2: registro con `<=` letto già nuovo | **chiuso** | `shab`: 11, 22, 33, 44 su tutti e due |
| 13-3 e 13-5: `\esc.x `, array di istanze | **chiuso** | `genb`: tutte le righe uguali |
| 13-4: due istanze in un `bind` | **chiuso** | `lby.sv`: `k__9` e `k__10` trattate insieme |

## Provato a rompere, nessun rilievo
- **Strada Verilog:** blocchi senza nome (`genblk1`, `genblk4` dopo uno con un nome), `case` e `if` a catena, cicli annidati, cicli che scendono, istanze direttamente in un ciclo, `else` con lo stesso nome, un'istanza `y` nel blocco `x`, registri `ar_0` e array `ar`: nessuno scambio.
- **`\x.y ` insieme a `y` nel blocco `x`:** il convertitore si ferma con `nome x.y/r ripetuto`.
- **`list_binds.py`:** costanti `K__031` e `K1`, etichetta `B__1`, registro `r__1`, istanza chiamata `k__BRA__0__KET__`: KEPT e REMOVED giusti.

## Specialisti
| Foglio | Esito |
| --- | --- |
| testing, testing-reliability, targeted | ai rilievi 1 e 2 mancano prova e guasto; la prova del package passa per caso |
| reliability, cross-cutting, caso limite | rilievi 1 e 3 |
| maintainability, simplification | `moved` si può togliere usando `nomi_firtool.py` (rilievo 1) |
| api-contract | rilievi 2 e 4 |
| security, performance | niente di provato |
| data-migration, design, state-machines | non riguardano questo diff |

Controllo dei cancelli (`gstack-gate-diff ca48da96`): una sola riga segnalata, `[skip ci]` nel messaggio del commit. È voluta.

## Conto
CRITICO 0, ALTO 1, MEDIO 1, BASSO 2. Prove in `/tmp/rev-gstack-c4` (chip, `tb_*.sv`, `g.sh` e `pair.sh`, `nm.py`), cartella temporanea.

**NON PULITO**
