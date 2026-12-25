# Revisore esterno sul codice, giro 6 (commit 475c6dbb, 25/12/2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato, leggendo il codice:** `guscio_comune.cpp/.h`, `uvm_hdl_fnx.cpp`, `uvm_dpi_fnx.cpp`, `fnx_uvm.sv`, `deposit_check.py`, `deposit_check.cpp`, `firtool_names.py`, `list_binds.py`, `programma.py`, le parti di `genera.py` per `--backdoor`, l'inizio di `nomi.cpp`; fra le prove `random_backdoor.py`, `prova_errors.py`, l'inizio di `prova_rules.py` e di `tb_errors.sv`, `rifai_uvm.sh`.

**Verificato, con chip e banchi miei** (cartella `/tmp/rev-ext-c6`), sempre contro il chip in Verilator 5.054:

| Prova | Esito |
| --- | --- |
| `w1.sv`: registri `[10:3]`, `[3:10]`, `[0:71]`, `[70:5]`, `[0:0]`, 1 bit, con segno; due registri gemelli, due istanze uguali, registri con bit sempre a 0; memorie `[5:12]`, `[9:2]` con parola `[0:11]`, 40 bit. `random_backdoor.py` con 3 chiavi da 32 bit fisse, 1.500 cicli l'una | uguale tutte e tre le volte (1.254 scritture l'una) |
| `tbx.sv`: due istanze di `w1` in un blocco `generate`, pezzi da 33 e 65 bit, pezzi di parole di memoria, scritture fra i fronti | 796 righe, 0 diverse |
| `n1.sv`: array di istanze, `generate` annidati e senza nome, `\u.x `, `\e[1] ` accanto a `e`, `a__b`, `x$y`, registri con `=` in una funzione e a pezzi, memoria letta e scritta nello stesso blocco | 45 registri e 1 memoria per nome, 1.487 scritture, uguale |
| `tby.sv`: percorsi scritti in modi strani, una quarantina | nessun valore sbagliato; dove il guscio non accetta il percorso (`e[ 1]`, `e[+1]`, indici oltre 32 bit) dà un messaggio |
| `u1.sv`, `u2.sv`: `unique`, `priority`, `case` con `'x`, guardando solo il FNX-IR | senza ramo il registro tiene il valore; la forma con un latch si ferma |
| `t1`-`t8`, `h1`-`h5`: indice che può uscire da tabelle costanti, vettori, funzioni, memorie | c'è sempre un avviso che `deposit_check.py` riconosce, o il convertitore si ferma |
| `lb/`, `lb4/`: `list_binds.py` con costanti, package, interfacce, array di `bind`, `include`, `bind` in un sottomodulo, `$bits(dut.r)`, `force dut.r` | elenco giusto; con `--wrapper` quello che non si costruisce esce |

**NON verificato:** i miei chip con 2 FPGA; `firtool_names.py` con un FIRRTL mio (solo letto); il modello dei registri di UVM intero (ho usato `mini_uvm.sv`); PicoRV32 e Rocket (li fa la corsa in `/tmp/w/f5`, non rifatta); `prova_faults.py`, `prova_binds.py` e le prove G3, non lette. Le X e le Z nel valore le ho controllate solo leggendo il codice e le righe di `prova_errors.py`.

## Rilievi

### 1. MEDIO: l'avviso degli indici si taglia a 2.048 caratteri, e le memorie tagliate non hanno mai un avviso

**Dove:** `lab/rtl-fpga/g1-g2/uvm_hdl_fnx.cpp`, funzione `report` (`char text[2048]` e `snprintf`), insieme a `guscio_comune.cpp`, fine di `fnxg_hdl` (`g->noted.insert(x)`).

**Cosa succede.** La prima scrittura di un registro mette in un messaggio solo gli avvisi di tutte le memorie che dipendono da lui, circa 205 caratteri l'uno. `fnxg_hdl` li segna tutti come già dati, ma `report` ne stampa solo i primi 2.047 caratteri. Qui escono 10 nomi: dall'undicesima memoria in poi il nome non esce, e non uscirà più, nemmeno quando si scrive un altro registro che riguarda solo quella memoria. `PIANO.md`, punto 1.3 (c), promette un avviso "uno per ogni memoria".

**Controesempio:** `/tmp/rev-ext-c6/cut.sv` e `/tmp/rev-ext-c6/tbc.sv`. 12 memorie `[0:7]`; `p` (4 bit) è l'indice di tutte, `q` (4 bit) solo di `m9`. La lettura è dietro una chiave di 32 bit, quindi la prova a caso non trova niente e i registri si possono scrivere. Il banco scrive `p = 1` e poi `q = 12`:

```
chip:    123000 W q=12 returns 1    126000 O z 03
guscio:  123000 W q=12 returns 1    126000 O z a7
messaggio di p: ... m0 m1 m10 m11 m2 m3 m4 m5 m6 m7 depends on this register and can go out of the memory (H6, accept   <- tagliato
messaggio di q: nessuno
```

`m8` e `m9` non sono nominate in nessun messaggio, e la scrittura di `q` dà un valore diverso dal chip senza dire niente. Se il banco scrive solo `q` (`+ONLY_Q`), l'avviso per `m9` c'è: è il taglio a perderlo.

Per rifarlo: `cd /tmp/rev-ext-c6; bash twoc.sh tbc 0`, poi `x_tbc_chip.txt`, `x_tbc_wr.txt`, `x_tbc_wr.err`.

**Perché MEDIO e non ALTO:** servono più di 10 memorie con l'avviso H6 dietro lo stesso registro (meno, se i nomi sono lunghi); chi usa il guscio ha già accettato l'elenco intero con `--accetta-rapporto`; il primo messaggio esce e si vede che è tagliato. Sul Rocket piccolo di `/tmp/w/f5` l'avviso più lungo è di 271 caratteri, quindi lì non succede.

**La prova che manca:** `prova_errors.py` ha un registro con due memorie sole, quindi passa anche con il taglio.

**Come si sistema:** un `UVM_WARNING` per ogni memoria, o un testo senza limite di lunghezza; e una riga in `prova_errors.py` con almeno 12 memorie (con un nome corto).

## Conto

CRITICI 0, ALTI 0, MEDI 1, BASSI 0.

**PULITO** (0 critici e 0 alti). Il MEDIO va corretto, o scritto nei limiti con il motivo.
