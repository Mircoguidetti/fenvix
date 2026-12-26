# gstack `review` completo sul codice, giro 6 (U3, U4, U5b) — 25/12/2026

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** commit `475c6dbb`: `git diff 225f1559 475c6dbb` di `lab/rtl-fpga` e `PIANO.md` versione 10; `list_binds.py`, `firtool_names.py`, `nomi_firtool.py`, `fnx_da_firrtl.py`, `rifai_uvm.sh`; i rapporti 18 e 19. Inizio dell'impronta md5: `firtool_names.py` `42d41c16`, `list_binds.py` `57657881`. `genera.py`, `guscio_comune.cpp` e `deposit_check.py` non sono cambiati dal giro 5.
- **Eseguito, nomi da FIRRTL:** `as`, `fi`, `fi2`, `w`, `z` rifatti con il codice nuovo. I file dei nomi sono identici, byte per byte, a quelli del giro 5 fatti con il `chip.sv` giusto. Lo stesso per il Rocket piccolo (file di `/tmp/w/f5`): 672 nomi.
- **Eseguito, chip in Verilator contro guscio:** `as` (reset asincrono) e un banco nuovo con `bind` (`r1.sv`) sul chip `binds/chip.sv`.
- **Eseguito, `list_binds.py`:** i banchi `b1`-`b8` del rapporto 19; `lb5`, `lb6`, `lbx`, `lby`, `pkb` del rapporto 18; circa 20 banchi nuovi, uno con UVM 2020.3.2 vero (senza DPI). Per i casi sospetti ho girato anche il codice di prima (`225f1559`).
- **NON verificato:**
  - le nove prove di chiusura: la corsa `/tmp/w/f5` era ancora alla parte `gen` (9 righe in `result.txt`, tutte con uscita 0);
  - `prova_binds.py`, `prova_firtool.py`, `prova_faults.py`: non lanciati. Per i 45 guasti nei file del repo ho controllato che il testo da cambiare ci sia una volta sola. Il guasto nuovo (il `;` tolto) l'ho provato a mano su `b6` e `b7`: visto;
  - `fi`, `fi2`, `w`, `z` in simulazione: non rifatti, perché i nomi sono identici e `genera.py` non è cambiato;
  - confronto a caso su PicoRV32 e Rocket, 2 FPGA, modello dei registri, casi G3.
- **Skill:** gstack `review`, "full review" con `--all-specialists`, a mano, un solo revisore, senza preambolo, telemetria e domande. Nessun altro agente. Codex non c'è. Scelte: **deciso da Claude, da rivedere**.

## 1. MEDIO: `list_binds.py` si ferma su un banco buono se una funzione del banco è chiamata solo da un `bind` che va via
**Dove:** `lab/rtl-fpga/g1-g2/list_binds.py`, `own()` (riga 180) e il confronto `again.own() != bench.own()` (riga 308). È nuovo di questo giro.

**Causa:** Verilator toglie dall'albero le funzioni e i `task` che nessuno chiama. Se li chiamava solo il modulo legato, nella copia non ci sono più. `own()` lo prende per un cambiamento del banco.

**Controesempio (`/tmp/rev-gstack-c6/r1.sv`, chip `binds/chip.sv`):** un package con la funzione `ok`; `bind chip chk inner(clk, a);` la usa e va tolto; `bind chip pub outer(clk, q);` è buono.

| Codice | Esito |
| --- | --- |
| `475c6dbb` | uscita 1: `the copy of the bench is not the same bench without those binds: take them away by hand`. Nessun `binds.txt` |
| `225f1559` | uscita 0: `inner` REMOVED, `outer` KEPT |

La copia era giusta. Con quella del codice di prima il guscio stampa `85 c2`, `95 c2`, `end`: le stesse righe di `outer` sul chip.

Succede anche in questi casi (stessa cartella, uscita 1 adesso, 0 con il codice di prima):

| Banco | Chi è chiamato solo dal modulo legato | Codice di prima |
| --- | --- | --- |
| `n1.sv` | funzione di un package | 0 |
| `n4.sv` | funzione `static` di una classe | 0 |
| `p2.sv` | funzione fuori dai moduli | 0 |
| `p3.sv` | `task` di un package che conta gli errori | 0 |
| `s1.sv` | `tb.fail("...")`, un `task` del banco | 0 |

Con UVM vero e `` `uvm_error `` non succede (`u1.sv`): quelle funzioni le usa anche UVM.

**Perché MEDIO:** c'è un messaggio e nessun valore sbagliato, e togliendo il `bind` a mano si va avanti. Però è una forma comune, il motivo scritto è falso, il messaggio non dice quale `bind`, e quelli tolti a mano non sono più nell'elenco che chiede la prova 4.

**Correzione provata (deciso da Claude, da rivedere):** in `own()` non contare i nodi `FUNC` e `TASK`: `if x and x[0] not in ('FUNC', 'TASK')`. In `/tmp/rev-gstack-c6/flt/fix.py`: `n1`, `n4`, `p2`, `p3`, `s1` finiscono, e senza il `;` `b6` e `b7` si fermano ancora. Prova da aggiungere in `binds/tb.sv`: una funzione usata solo da un `bind` tolto.

## 2. BASSO: `own()` va in errore di Python con una catena `else if` molto lunga nel banco
**Dove:** `list_binds.py`, `own()`, funzione `shape()`, che richiama se stessa a ogni livello. **Prova:** `deep600.sv` (600 rami) finisce con uscita 0; `deep1200.sv` (1.200 rami) dà `RecursionError: maximum recursion depth exceeded`, uscita 1. Con il codice di prima `deep1200.sv` finiva con uscita 0. Raro, e si vede. **Correzione:** alzare il limite con `sys.setrecursionlimit`, oppure un giro senza ricorsione come in `inside()`.

## I rilievi dei giri prima
| Rilievo | Stato | Come l'ho rifatto |
| --- | --- | --- |
| 18-1 ALTO: copia con il reset al fronte data a `firtool_names.py` | **chiuso** | `--verilog` non c'è più, il Verilog si rifà dal `.fir`. `as`: `0 names ... without: u/reg`. Nel guscio a 33 ns la lettura di `u.reg_0` dà il messaggio e torna 0; sul chip 00 |
| 18-2 BASSO: `bind` giusti tolti in quattro forme rare | **chiuso** | sono scritte nel piano; `lb5.sv`: ancora REMOVED, nell'elenco |
| 19-1 ALTO: `bind` in un `if` senza `begin` | **chiuso** | `b7`: chip con il banco e chip con la copia danno le stesse 3 righe (`55 tb.m_in.never`, `65 tb.m_out.never`, `end`). `b6`: nella copia l'`always` non è più dentro l'`if`; non girato |
| 19-2 BASSO: porta scritta `chip.y` | **chiuso** | è scritto nel piano; `b2`: REMOVED, nell'elenco |
| 16, 17 e prima | **chiusi al giro 5** | qui rifatti solo i nomi (`fi`, `fi2`) e i `bind` (`pkb`, `lbx`, `lby`): stessi esiti |

## Provato a rompere, nessun rilievo
- **`bind` tolto:** dopo `else`, in un `case`, in un ciclo `generate`, dentro un'`interface`, con un attributo `(* keep *)` davanti, in un file incluso, con i fine riga di Windows: la copia si legge ed è giusta.
- **Falsi allarmi di `own()`:** parametri di tipo e di testo, `parameter` e `typedef` di un package, `fork` con variabili `automatic`, una classe nel banco, `interface` con funzione, package usati in un altro ordine: nessuno.
- **`--anno` dimenticato sul Rocket:** 263 nomi invece di 672, tutti uguali a quelli giusti; gli altri sono nell'elenco `without`. Nessuno scambio.

## Specialisti
| Foglio | Esito |
| --- | --- |
| testing, testing-reliability, targeted | manca la prova del rilievo 1 |
| reliability, cross-cutting, caso limite | rilievi 1 e 2 |
| api-contract | l'opzione `--verilog` tolta non è più usata in nessuno script del repo |
| maintainability, simplification, security, performance | niente di provato |
| data-migration, design, state-machines | non riguardano questo diff |

Controllo dei cancelli (`gstack-gate-diff 225f1559`): 3 segnalazioni, nessuna è un rilievo. Una è `noqa` sull'ordine degli import, due sono `[skip ci]` nei messaggi dei commit, voluti.

## Conto
CRITICO 0, ALTO 0, MEDIO 1, BASSO 1. Prove in `/tmp/rev-gstack-c6` (cartella temporanea): `lb.sh` (codice di adesso), `oldlb.sh` (codice di prima), `fn.sh`, `pair.sh`, `owndiff.py`, i banchi.

**PULITO** (0 critici, 0 alti)
