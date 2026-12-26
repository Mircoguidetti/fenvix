# gstack `review` completa, giro 7 (25/12/2026)

Guardato: `git diff d2c2c21c HEAD -- lab/rtl-fpga docs/rtl-fpga/uvm-registers/PIANO.md docs/rtl-fpga/uvm-registers/RISULTATI.md`, a `e259d49c`.

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con prove eseguite** (in `/tmp/rev-gstack-c7`, cartella temporanea):
- `prova_binds.py` intera con il codice di adesso: `0 wrong`, uscita 0 (`pb.log`). 25 `bind`, 11 restano, 14 nell'elenco, 52 asserzioni, le stesse 82 righe con chip e guscio.
- 10 banchi nuovi (`t/`): campi di una `struct` e di un package su una porta, interfaccia con `clocking` e `modport`, `property` con argomenti, `assert #0`, `assert final`, `default clocking`, `default disable iff`, parametri di tipo, asserzioni da una macro con `` `" ``, `bind` in un file incluso, `bind` da una macro, un controllore che contiene un modulo del chip (anche con `.*`), chip con `-y` e con `include`.
- I controesempi del giro 26 rifatti (`s1`, `r6`, `up`, `homo`, `uvm_with`, più `r2`, `s2`): i due medi sono corretti; il basso (`homo`) è come scritto nel piano.
- `RISULTATI.md` contro i log: i numeri delle righe 1, 2, 4 e 7, il modello di UVM, i registri in sola lettura di PicoRV32 e del Rocket, i 602 avvisi del Rocket. Tutti i conteggi della tabella delle revisioni contro i rapporti 01-26: uguali.
- I 64 guasti: ognuno ha una riga `seen` in `faults.log`, `faults2.log` o `faults3.log`.

**NON verificato:**
- una corsa sola con tutti i 64 guasti sul codice finale: nei log ci sono tre corse parziali (51 su 53, 18 su 22, 25 su 25), e i 64 vengono dalla loro somma;
- che `prova_x` ora passi: nell'unico log che ho trovato (`/tmp/w/g12.log`) `x` esce ancora con 1. Ho letto le due funzioni aggiunte, non le ho costruite;
- `@P5@`, `@P8@`, `@FIN@` (numeri che devono arrivare); la riga 3 (uscite) l'ho solo letta;
- Codex non è installato: il revisore esterno è un altro passo.

## Come è stata fatta
Skill `review` completa con tutti gli specialisti, fatti da me uno per uno. Test, manutenzione, affidabilità, controlli che lasciano passare (`targeted`, parte `gate`) e lettura trasversale: rilievi qui sotto. API: rilievo 1 (messaggio). Prestazioni, sicurezza, semplificazione: niente di provato. Migrazione dei dati, macchine a stati, parte grafica: il cambiamento non ne ha. Correzioni automatiche della skill: nessuna, perché si poteva solo leggere (deciso da Claude, da rivedere). Prova dei casi limite fatta da me: nessuna asserzione persa e nessuna copia sbagliata senza messaggio.

## Rilievi

### 1. MEDIO: un chip con moduli presi da `-y` o da un `include` ferma lo strumento, con un motivo falso
`lab/rtl-fpga/g1-g2/list_binds.py`, `Bench.__init__`, `if self.place(c)[0] in self.chip_files`. Un'istanza scritta in un file che non è fra quelli di `--chip` è presa per un `bind` del banco.

Prova, `t/u1.sv` (un solo `bind`, buono, sulle porte):
```
$ CHIP=cl.sv bash run.sh u1 -- -y lib -Iinc        (leaf e tiny trovati con -y)
list_binds.py: line 1: the bind of t is not a plain `bind ... ;`, take it away by hand      exit 1
$ CHIP=ci.sv bash run.sh u1 -- -y lib -Iinc        (l'istanza è in inc/body.svh)
list_binds.py: line 1: the bind of l is not a plain `bind ... ;`, take it away by hand      exit 1
$ CHIP="cl.sv lib/leaf.sv lib/tiny.sv" bash run.sh u1
KEPT .../u1.sv:2 bind chip chk c1                                                           exit 0
```
`t` e `l` sono istanze del chip, non `bind`, e il messaggio non dice in che file sono. Non è ALTO perché si ferma e non perde niente. Con `-y` basta dare tutti i file a `--chip`. Per l'`include` non ho provato un rimedio. Correzione possibile: riconoscere il `bind` dal testo, o almeno dire il file e "se è del chip, mettilo in `--chip`". Non è nei limiti.

### 2. MEDIO: "I rilievi alti e medi sono tutti corretti" non è vero per uno
`RISULTATI.md`, ultimo paragrafo. L'ALTO 2 di `gstack/11` ("dopo una scrittura al fronte di discesa, un'asserzione sulle porte dà un altro esito") non è corretto: è diventato un limite scritto. Lo dicono:
- `RISULTATI.md` stesso, limite 3: "un'asserzione vede il vecchio sul chip e il nuovo sul guscio";
- `/tmp/w/f5/falling.log`, riga 4: `ok: the limit: without it the chip in Verilator prints others`.

Non è ALTO perché nessun risultato di una prova è falso e il limite è scritto nello stesso foglio. Correzione: "tutti corretti, tranne uno che è il limite 3".

### 3. BASSO: il limite 7 non nomina 15 registri del Rocket senza nome
`RISULTATI.md`, limite 7, dice senza nome i registri con il reset asincrono ("3 sul Rocket piccolo"), le memorie in un `generate` o in un array di istanze, e "qualche nome strano". In `/tmp/w/f5/gen-rocket.log` ("of the engine without a name in the chip") sono 18: quei 3 e altri 15, i registri della porta di 5 memorie (`..._rw5751_ind_d0`, `_en_d0`, `_modo_d0` e simili). Nel chip esistono: `/tmp/w/f5/chip_mux.sv`, righe 12342-12344, `_RW0_raddr_d0`, `_RW0_ren_d0`, `_RW0_rmode_d0`. L'elenco del resoconto li ha; il foglio e il piano no. Non ho provato a leggerne uno per nome.

### 4. BASSO: "Due volte ... il metodo è cambiato", ma il piano ne conta di più
`RISULTATI.md`, ultimo paragrafo, cita i nomi e le asserzioni. `PIANO.md` dice "il metodo è cambiato" anche per la regola (b) del punto 1.3 ("sbagliata tre volte di fila") e per i `bind` ("Metodo cambiato (secondo rilievo sullo stesso punto)", la copia letta con il guscio). Sono quattro.

### 5. BASSO: un `bind` collegato a un segnale del banco va via con un motivo falso
`list_binds.py`, `why_removed()`: ogni nome con il punto in una connessione è detto "inside the chip". Prova, `t/x2.sv` riga 13, `bind chip chk c4(.clk, .q(tb.d), .en(tb.rst));`:
```
REMOVED .../x2.sv:13 bind chip chk c4: it is connected to chip.d, inside the chip; it is connected to chip.rst, inside the chip
```
`tb.d` e `tb.rst` sono del banco. È nell'elenco, quindi si vede. È della famiglia di `chip.y`, già nei limiti, ma questa forma non c'è.

## Risposta alla domanda
- **È giusto?** Sì per quello che promette: in tutti i casi provati niente si perde e nessuna copia è sbagliata senza un messaggio.
- **Manca qualcosa senza messaggio?** Non l'ho trovato. Il controllore che contiene un modulo del chip, la forma più pericolosa che ho provato, dà `DOES NOT BUILD with the wrapper`, anche con `.*`.
- **Il foglio dice cose non vere?** I numeri delle prove che ho controllato sono giusti. Sono da correggere due frasi del paragrafo finale (rilievi 2 e 4) e il limite 7 (rilievo 3).

## Conto
Pre-Landing Review: 0 critici, 5 altri. Gate edits: none (nessun critico).

0 CRITICI, 0 ALTI, 2 MEDI, 3 BASSI.

**PULITO** (0 critici, 0 alti)
