# gstack `review` completo sul codice, giro 2 (U3, U4, U5b) — 25/12/2026

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** commit `c44ae512`: `deposit_check.py`, `list_binds.py`, le parti nuove di `genera.py`, `guscio_comune.cpp` e `programma.py`, `uvm_hdl_fnx.cpp`, gli script di prova, `PIANO.md` versione 6, il paragrafo 1 dell'incarico, i rapporti 09, 10 e 11. Impronte md5: `genera.py` `e8132450`, `deposit_check.py` `45ac5b57`, `list_binds.py` `b40a9ce9`, `guscio_comune.cpp` `48fb962e`.
- **Eseguito, stesso banco sul chip in Verilator 5.054 (funzioni C vere di UVM 2020.3.2) e sul guscio, con `mini_uvm.sv`, 1 FPGA:** 8 chip nuovi scritti per questa lettura e 3 controesempi vecchi (`bitsel`, `w2`, `pk`). Quasi tutti i gusci sono fatti con `--senza-confronto`; la prova chip contro motore di `--backdoor` è girata sempre.
- **Eseguito, solo convertitore e `blocking()`:** circa 40 chip piccoli.
- **Eseguito, prove del repo:** `prova_rules.py` senza PicoRV32 (0 sbagliate), `prova_falling.py` (0 sbagliate), `prova_p0_p1.sh` su 2 gusci (uscita 0), `rifai_uvm.sh gen random` senza `SRC`, `list_binds.py` su un banco nuovo con 7 `bind`. I testi dei guasti che toccano il codice (non i gusci `.sv` già generati) ci sono tutti, una volta sola.
- **NON verificato:** la corsa intera dei 40 guasti, `prova_errors.py`, `prova_binds.py`, `random_backdoor.py`, il modello dei registri, le prove di G3, `rifai_g12.sh`; PicoRV32 e Rocket; 2 FPGA; UVM intero; altri simulatori.
- **Skill:** gstack `review`, "full review" con `--all-specialists`, seguita a mano da un solo revisore, senza preambolo, telemetria e domande. Nessun altro agente. Codex non c'è; il revisore esterno è un lavoro a parte (rapporto 13, non letto). Scelte prese con la raccomandazione: **deciso da Claude, da rivedere**.

## 1. ALTO: un registro scritto con `=` che ha `__` nel nome, o nel nome della sua istanza, si legge vecchio dopo il fronte, senza messaggio
**Dove:** `lab/rtl-fpga/g1-g2/deposit_check.py`, `_tree()` righe 89-93, `blocking()` righe 136-137, e il confronto `int(n in now)` alle righe 317 e 318.

**Causa:** nell'albero di Verilator i nomi sono codificati: `a__b` diventa `a___05Fb`, `u__1` diventa `u___05F1`, `\x[1] ` diventa `x__05b1__05d`. La tabella usa invece i nomi di VPI (`a__b`). I due testi non sono uguali, quindi il registro non viene segnato come "scritto con `=`". Nessun controllo lo dice.

**Controesempio A (`uu.sv`), nome normale con due trattini bassi.** Due registri uguali di forma, uno con un nome semplice:
```
a__b = rst ? 0 : a__b + d;  plain = rst ? 0 : plain + 9;  q <= rst ? 0 : a__b ^ plain;
```
Il resoconto dice "written with `=` at the edge ...: 1", ma sono 2. Lettura dopo `@(posedge clk); #0`:

| Tempo | `plain` chip | `plain` guscio | `a__b` chip | `a__b` guscio |
| --- | --- | --- | --- | --- |
| 55 | 12 | 12 | **21** | **10** |
| 65 | 1b | 1b | **33** | **21** |
| 75 | 24 | 24 | **46** | **33** |

Ogni lettura torna 1; messaggi: 0 in tutti e due. Un'unità di tempo dopo sono uguali.

**Controesempio B (`names.sv`), nome dell'istanza.** Due istanze dello stesso modulo, `u0` e `u__1`. `u0.t` è uguale (20, 30, 40). `u__1.t` è 22, 33, 44 sul chip e **11, 22, 33** sul guscio, 0 messaggi. Quindi basta un `__` nel nome di un'istanza per perdere tutti i registri scritti con `=` che ci sono sotto.

**Controesempio C (`nest2.sv`), nomi con la barra** (`\x[1] `, `\b$c `): stesso errore (12 contro 09, 0e contro 07 a 55). Nello stesso chip i registri con `=` dentro i blocchi `generate`, con o senza nome, sono giusti.

**Perché ALTO:** valore sbagliato senza messaggio, e fuori dai limiti scritti. Il piano dice il contrario (§1.4: "il nuovo se il chip scrive quel registro con `=`"). Non è CRITICO: succede solo fra il fronte e l'aggiornamento, e solo per registri scritti con `=`.

**Perché le prove non lo vedono:** in `chips/blocking.v` e in `prova_rules.py` tutti i nomi sono semplici.

**Correzione consigliata (deciso da Claude, da rivedere):** in `_tree()` riportare i nomi alla forma del sorgente (`__0XX` è il carattere con quel codice esadecimale) e confrontarli con quelli di VPI senza la barra e lo spazio dei nomi con la barra. Poi un controllo che chiude tutta la classe: se un registro o una memoria della tabella non si trova fra i percorsi dell'albero, ci si ferma. Aggiungere `uu.sv` e `names.sv` alle prove, con un guasto. `kept_cases()` usa gli stessi percorsi: lì un nome non trovato blocca tutti i registri, quindi è dalla parte sicura (solo letto).

## 2. BASSO: l'opzione `-D` di `random_backdoor.py` non serve più a nessuno
**Dove:** `lab/rtl-fpga/uvm-registers/random_backdoor.py`, righe 8, 166 e 190. **Prova:** la macro `FNXG_NO_REFRESH` non c'è più (`grep` in `lab/rtl-fpga`: 0 righe) e nessuno script passa `-D` (`grep` in `uvm-registers`: solo queste tre righe). Era la seconda metà del rilievo 09-3. **Correzione:** toglierla.

## I rilievi del giro prima
| Rilievo | Stato | Come l'ho rifatto |
| --- | --- | --- |
| 09-1, 11-1 A: bit di un vettore con indice che esce | **chiuso** | `bitsel`: 4 registri con avviso (prima 0); l'avviso esce alla prima scrittura. Il valore resta diverso (`b` 1 contro 0), come scritto nel piano |
| 09-1 B, 10-1, 11-1 B: array con indice che esce | **chiuso** | `pk`: l'avviso esce (`q` 00 contro 11). `oob`: avviso su 10 registri su 10, solo dal resoconto. `vsel` non rifatto: stessa forma di `oob` |
| 09-2, 10-4: `rifai_uvm.sh` senza `SRC` | **chiuso** | `gen random` senza `SRC`: messaggio e uscita 2 |
| 09-3: `FNXG_NO_REFRESH` nel codice vero | **chiuso**, resta `-D` | rilievo 2 |
| 10-2: P0 e P1 sul guscio nuovo | **chiuso** | `prova_p0_p1.sh` su `chip` e `vector`: uscita 0; dal simulatore vuole solo `svGetScope` e `svSetScope` |
| 10-3: due memorie, un avviso solo | **chiuso** | `w2`: un avviso per `m` e uno per `n` |
| 10-5: costante dopo `:` senza spazio | **chiuso** | `rst ?8'h01:TOP` è REMOVED; `:pp::PMAX` di un package resta KEPT, ed è giusto |
| 10-6: numero dei controlli nel testo | **chiuso** | il piano dice "tutti" |
| 11-2: scrittura al fronte di discesa e asserzioni | **chiuso** | limite scritto; `prova_falling.py`: 4 righe su 4 |

## Provato a rompere, nessun rilievo
- **Task o funzione che scrive un registro con `=`, `=` e `<=` sullo stesso registro (stesso blocco o due blocchi), cicli `for`, ritardi `<= #1`, argomenti `output` e `inout`:** il convertitore si ferma con un messaggio. Quindi `blocking()`, che non guarda dentro i task, qui non può sbagliare in silenzio.
- **Memoria scritta con `=` accanto a una scritta con `<=`, `a++`, `{c, e} = ...`:** `blocking()` trova i registri giusti.
- **Indici:** 18 forme (`+:`, `-:`, con segno, `[1:4]`, `[7:4]`, dentro una funzione). Quelle che possono uscire danno una riga che `indexes()` riconosce, o il convertitore si ferma. Una sola non dà avviso: un indice con segno di 3 bit su una memoria di 8 parole (`k5.sv`); girata con gli 8 valori, chip e guscio danno le stesse righe.
- **Dietro una chiave di 32 bit (`sg.sv`), 64 giri con indici e stati fuori dal normale:** scorrimenti, scorrimento con segno, `case` senza un ramo, `casez`, pezzo di una parola di memoria: 64 righe uguali.
- **Due scritture nella stessa parola di memoria,** possibili solo se il banco rende uguali i due indici (`pw.sv`): 6 righe uguali.
- **`default: 8'hxx` raggiunto con una scrittura (`xdef.sv`):** guscio 00, chip 00 o ff secondo `--x-assign`: è un bit che dipende dalla X.
- **`unique if` senza ramo dopo una scrittura (`uif.sv`):** il chip si ferma con la sua asserzione, il guscio va avanti. Non è un rilievo: `genera.py` lo scrive e vuole `--accetta-rapporto`.
- **`list_binds.py`:** 7 `bind` (interfaccia, `generate`, parametri, `.*`, `$bits(r)`, tipo del chip): tutti nell'elenco, con le loro asserzioni.

## Specialisti
| Foglio | Esito |
| --- | --- |
| testing, testing-reliability, targeted | al rilievo 1 mancano prova e guasto |
| reliability, cross-cutting, caso limite | rilievo 1 |
| maintainability, simplification | rilievo 2 |
| security, performance, api-contract | niente di provato |
| data-migration, design, state-machines | non riguardano questo diff |

Controllo dei cancelli (`gstack-gate-diff`): nelle due cartelle le righe segnalate che ho visto sono `# noqa: E402`, per l'ordine degli import. Nessuna spegne una prova.

## Conto
CRITICO 0, ALTO 1, MEDIO 0, BASSO 1. Prove in `/tmp/rev-gstack-c2` (`uu.sv`, `names.sv`, `nest2.sv` con i loro `tb_*.sv`; `gen.sh` e `sim.sh`; `old/` per i controesempi vecchi), cartella temporanea.

**NON PULITO**
