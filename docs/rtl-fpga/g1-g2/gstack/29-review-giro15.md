# G1-G2, revisione gstack, giro 15 (23/12/2026)

Skill: gstack `review`, modalità full con `--all-specialists` (strumento Skill, router gstack → `review`).
Bersaglio: `git diff 44ebef1d b9298e14 -- lab/rtl-fpga/g1-g2` (13 file, 419 righe in più e 65 in meno:
`confronto_casuale.py`, `genera.py`, `prova_semi.py`, `prova_vecchio.sh`, `rifai_g12.sh`, `RISULTATI.md`,
`risultati/risultato-rifai.txt`, `risultati/semi.txt`, `chip/reset_quattro.v`, `chip/timer.v`, `chip/trappola.v`,
`chip/scala.v`, `banco/tb_scala.sv`). Ho controllato che il diff letto sia questo (`git diff --stat`). HEAD è
`b9298e14`, e la cartella `lab/rtl-fpga/g1-g2` non ha modifiche non salvate.
Prove in `/home/claude/agw/rev-g14-gstack15/`: chip in `c/`, banchi in `b/`, script in `s/`, uscite in `p/`. In
`vecchio_codice/` c'è il codice di `44ebef1d` (`git archive`). Non ho cambiato nessun file del repository, tranne
questo. Non ci sono cartelle `obj-*` rimaste (gli script le cancellano dopo ogni corsa).

Come è andata la skill:
- `gstack-review-precision select --all-specialists`: "Dispatching 10 specialists: security, data-migration,
  api-contract, design, performance, state-machines, testing, maintainability, simplification, cross-cutting."
  **Qui non c'è lo strumento Agent, quindi gli specialisti non sono partiti come agenti separati.** Ho fatto io i loro
  controlli, uno per uno, e anche l'edge-case audit (sezione 5).
- Gate scan (`gstack-gate-diff 44ebef1d`): `listed=2`, tutti e due `RH-13` in `lab/rtl-fpga/divisione-urgenti/`
  (sono arrivati con il merge `6b3c8472`, fuori dal bersaglio). Le modifiche di `prova_vecchio.sh` le ho lette a mano.
  Nessuna prova è più debole: il controllo di `reset_lungo` ora chiede proprio la corsa "solo nel primo quarto",
  e se ne aggiungono quattro (`reset_quattro`, `timer`, `trappola`, `scala`).
- Voce esterna della skill (`gstack-codex-probe preflight`): `CODEX_MODE: not_installed`. Il revisore esterno lo
  lancia a parte chi mi ha lanciato (regola del progetto).

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO)

| Voto | Rilievi |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 2 (B1, B2) |

In breve:
- I rilievi del giro 14 erano corretti, e con il codice di oggi sono sistemati tutti. Gli 8 processori `tr0`…`tr7` si
  fermano tutti (prima 3 su 8). Nei 4 casi del revisore esterno il guscio dà la stessa riga del chip.
- **B1.** `genera.py` ora si ferma su un chip che ridefinisce una macro con un altro valore (`REDEFMACRO`). Prima il
  guscio si faceva. La fermata ha un messaggio, ma non c'è un'opzione per saltarla.
- **B2.** La docstring di `BancoCasuale` dice "il chip riparte dal reset circa 40 volte". Questo vale con 2000 cicli.
  Con gli 8000 di serie le ripartenze sono circa 160, come dice `RISULTATI.md`.
- Le correzioni non fermano chip normali: 12 chip normali passano, e anche PicoRV32 (sezione 3).
- I numeri di `RISULTATI.md` tornano con i file dei risultati (sezione 4).

## 1. I rilievi del giro 14 erano corretti? (rifatti)

**A1 gstack (i processori che vanno in trap).** Ho usato `s/gen.sh`, che lancia `genera.py` del repository. Uscite in
`p/rilievi14.txt`.

| chip | giro 14 (codice `44ebef1d`, dal rapporto 27) | oggi (`b9298e14`) |
|---|---|---|
| tr0, tr3, tr6 | rc 0 | rc 1: ciclo 5250, 1178, 14 |
| tr1, tr5, tr7 | rc 1 | rc 1: ciclo 5272, 385, 517 |
| **tr2**, **tr4** | **rc 0** | **rc 1**: ciclo 1463, 82 |
| rn300, rn180, tm | rc 1 | rc 1 (rn300 e tm nella corsa "solo nel primo quarto", ciclo 2287 e 2839) |
| r4 | rc 1 | rc 1, corsa "rst_ni basso, rst_aon_ni basso, trst_ni basso, sw_rst_i alto", seme 36, ciclo 31 |

Tutti gli 8 `tr` si fermano nella corsa "reset attivi bassi" (quella con i reset in tutta la corsa, seme 10). Il
rilievo era vero: con il solo primo quarto `tr2` e `tr4` passavano. La correzione lo sistema. Il seme 36 di `r4`
torna con il codice: (0,0,0,1) è la combinazione numero 14 di `itertools.product((1, 0), repeat=4)`, quindi la
corsa è la 1 + 2·14 = 29 e il seme 7 + 29 = 36.

**ALTO esterno (`timescale` e `define`).** Ho rifatto i casi di `riproduci_timescale.sh` con i gusci fatti dal codice di
oggi (`s/riproduci_ts.sh`, uscite in `p/riproduci_ts.txt`):

| caso | chip | guscio di oggi | guscio al giro 14 (rapporto 28) |
|---|---|---|---|
| `ts.v` + `tb_ts_mix.sv` (banco senza `timescale`) | `a 120ns: d 21 q 22` | `guscio ts: 12 Vcycle`, `d 21 q 22` | 12000 Vcycle, `d 9d q 9e` |
| `ts.v` + `tb_ts.sv` (banco con `timescale`) | costruzione 0 | costruzione 0, stessa riga | TIMESCALEMOD, non si costruisce |
| `ts.v` + `tb_ts_nots.sv` | `t 10000` | `t 10000` | `t 10` |
| `mac.v` + `tb_mac2.sv` (`ifdef` sulla macro) | `q 41` | `q 41` | `q 21` |
| `mac.v` + `tb_mac.sv` (il banco usa la macro) | `ok q 21` | `ok q 21` | macro non definita |

La prova nuova del repository prende davvero il guasto. Con il codice di `44ebef1d`, `chip/scala.v` con
`banco/tb_scala.sv` dà `guscio sc: 12000 Vcycle`, `d bd q be` (il chip dà `d 61 q 62`). Con quello di oggi dà
`12 Vcycle`, `d 61 q 62`. Quindi il controllo di `prova_vecchio.sh` (`a 120ns d 61 q 62` e `12 Vcycle`) prende un
ritorno indietro.

**B1 gstack (4 reset senza prova).** Ora c'è: `chip/reset_quattro.v` è in `prova_vecchio.sh`, e nella corsa da zero
(`risultato-rifai.txt`) si ferma nella corsa con quei versi.

## 2. Rilievi nuovi (con la prova)

### B1 (BASSO). `genera.py` ora si ferma su un chip che ridefinisce una macro con un altro valore

`genera.py` r. 391 chiama il preprocessore senza `-Wno-fatal`:

```
        r = subprocess.run([verilator, '-E', '-P', *arg], capture_output=True, text=True)
```

Un `` `define `` ridefinito con un altro valore dà `%Warning-REDEFMACRO`. Senza `-Wno-fatal` Verilator lo tratta come
un errore. Chip di prova `c/rd.v`: `` `define RD_K 8'd1 ``, poi `` `define RD_K 8'd2 ``, poi `q <= d + `RD_K`.
Uscite in `p/redef.txt`:

```
oggi (b9298e14):   rd.v rc=1 | genera.py: Verilator -E (direttive del chip) si è fermato: %Warning-REDEFMACRO: c/rd.v:3:19: Redefining existing define: 'RD_K', with different value: '8'd2'
giro 14 (44ebef1d): rd.v rc=0 | confronto ... a caso: 2000 cicli uguali ...
```

Prima del diff questo chip passava il convertitore e il confronto, e il guscio si faceva. Ora si ferma, e né
`--senza-confronto` né altre opzioni saltano questo passo. Con `-Wno-fatal` lo stesso comando va, e `--dump-defines`
dà il valore finale giusto (`` `define RD_K 8'd2 ``, provato).

Perché BASSO e non di più:
- è una fermata con un messaggio chiaro, non un valore sbagliato;
- non è un caso comune: un chip di un file solo che ridefinisce una macro è raro. Succede di più con più file
  (`--verilog a.v b.v` che definiscono tutti e due, per esempio, `IDLE` con valori diversi);
- un utente Verilator ha già lo stesso problema: `verilator --binary` di serie su `rd.v` si ferma (rc 1, provato).

Come si sistema: aggiungere `-Wno-fatal` alla chiamata di r. 391 (come fa `porte_da_verilog`, r. 86).

### B2 (BASSO). La docstring di `BancoCasuale` dice "circa 40 volte", ma con gli 8000 cicli di serie sono circa 160

`confronto_casuale.py` r. 51-52: "una con i reset rari in tutta la corsa (il chip riparte dal reset circa 40 volte".
L'ho misurato con il `BancoCasuale` vero (`attivo={'rst_ni': 0}`, seme 10):

```
2000 cicli, reset in tutta la corsa:  ripartenze 27,  tratto più lungo fuori dal reset 278
8000 cicli, reset in tutta la corsa:  ripartenze 159, tratto più lungo fuori dal reset 278
8000 cicli, solo nel primo quarto:    ripartenze 27,  tratto più lungo fuori dal reset 6048
```

`RISULTATI.md` dice il numero giusto ("circa 160 volte in 8000 cicli"). Il commento è rimasto quello dei 2000 cicli.
Non cambia nessun numero né il codice. Come si sistema: scrivere "circa 160 volte con 8000 cicli" (o "il 2% dei
cicli").

## 3. Le correzioni rompono qualcosa, o fermano chip normali?

**Chip normali, con il codice di oggi** (`p/normali.txt`, 4 alla volta): rc 0 per `it`, `mm`, `un`, `sm`, `op`, `nu`,
`sub`, `ud.sv` (senza reset), `r3n` (3 reset), `me` (`rst`), `sync3` (`rst_n`) e `fsm_ni.sv` (`rst_ni`). `due.v`
si ferma, ma lì il guasto `full_case` c'è apposta (`!rst_ni || sw_rst`, come `reset_axi`). PicoRV32 passa: cinque
corse da 8000 cicli uguali (`p/pico8000.log`, e la corsa da zero `g14r1`).

**Chip con direttive e `define` particolari** (provati con chip e guscio, lo stesso banco):

| chip | cosa ha | esito |
|---|---|---|
| `c/fz.v` | stile delle librerie verilog-axis: `` `resetall ``, `` `timescale 1ns / 1ps ``, `` `default_nettype none ``, modulo, `` `resetall `` | guscio con `` `timescale `` in cima e le 4 righe nello stesso ordine; con banco con `timescale` e senza: chip e guscio `t 120000 d 41 q 42` |
| `c/mm2.v` | macro su tre righe con `\`, argomenti con valore di serie, stringa con `//`, `` `" ``, ` `` `, macro vuota, commento dopo la macro | il guscio ripete le 6 macro (anche le righe con `\`); il banco che le usa tutte dà la stessa riga con chip e guscio |
| `c/inc/chip_inc.v` | `` `include "defs_inc.vh" `` con la guardia `ifndef` | lanciato dalla cartella del chip: guscio con le 2 macro. Lanciato da un'altra cartella si ferma, ma si fermava già prima: il convertitore non trova l'`include` né con il codice di `44ebef1d` né con quello di oggi |
| `c/pk.v` | `` `begin_keywords ``, `` `pragma ``, `` `end_keywords `` | rc 0 come prima (queste direttive non si ripetono; a coppie non cambiano niente per il banco) |
| PicoRV32 | `` `timescale 1 ns / 1 ps `` e 4 macro (`FORMAL_KEEP`, `PICORV32_V`, `assert`, `debug`) | 5 righe, solo le macro del chip: quelle di Verilator sono tolte giuste |

**Il confronto lascia passare in silenzio un caso comune?** Non ne ho trovati. Ho guardato questi casi:
- un divisore lungo (UART a 9600 baud con 50 MHz: 5208 cicli): sta dentro i 6.000 cicli senza reset della corsa con il
  solo primo quarto (è un calcolo dal tratto misurato di 6048 cicli; non l'ho provato con un chip);
- un guasto che si vede solo dopo più tratti di questo tipo: `RISULTATI.md` lo scrive già come limite ("più di 3/4 dei
  cicli dopo l'ultimo reset", e `--cicli-confronto`).

**Tempi (MISURATO, uno alla volta).** PicoRV32 con `genera.py` intero ci mette 125 s con 8000 cicli e 100 s con 2000.
`RISULTATI.md` dice "130 s invece di 107": il rapporto è lo stesso, e la differenza viene dalla macchina. `me.v` ci
mette 16 s e `reset_ni.v` 14 s ("circa 20-25 s l'uno": va bene).

## 4. I numeri di `RISULTATI.md` tornano?

Sì.
- `risultati/risultato-rifai.txt` è identico a `/home/claude/agw/g14r1/risultato.txt` (`diff`: nessuna differenza).
- 224 + 218 + 55 + 99 + 45 + 47 + 455 + 553 = 1.696 s. `risultato.txt` è delle 05:23:27, quindi la corsa è partita
  alle 04:55: torna con "04:55-05:23 UTC".
- I cicli delle fermate (`reset_ni` 18, `reset_axi` 22, `reset_lungo` 2287, `reset_quattro` 31, `timer` 2839,
  `trappola` 1463) e la riga di `scala` sono nel file. Ho rifatto io quelli dei chip uguali: rn300 2287, tm 2839,
  tr2 1463 e r4 31.
- PicoRV32 (`g14r1`): 39% e 8 nomi; 22% e 72; 39% e 15; 43% e 7 (senza `cpuregs`); 46% e 6 (senza `cpuregs`). Tornano.
- `semi.txt`: le righe "preso" sono 14 su 20, 15 su 20, 20 su 20, 10 su 10 e 10 su 10. Tornano con il testo. Ho
  rifatto i semi 100-107 di `timer` con 2000 cicli, con il `prova_semi.py` del repository (`p/semi-tm-2000-8.txt`):
  7 presi e il 107 che passa, come nel file. Senza i commenti, `chip/timer.v` e `chip/trappola.v` sono uguali a
  `tm.v` e `tr2.v` del giro 14. `chip/reset_lungo.v` è uguale a `rn300.v` tranne il nome del modulo.
- Ore: 937 + 65 = 1.002 min, cioè 16 h 42 min ("circa 16 h 40 min"). 1.002 / 660 = 151,8%, cioè 152%.
- Tabella dei giri, riga 14: gstack 0/1/0/1, esterno 0/1/0/0. Torna con `27-` e `28-`.
- Il testo della riga delle direttive cambiato dopo la corsa ("... 5 righe dopo il modulo") è quello che il codice di
  oggi scrive (provato su `ts.v`: "`timescale 1ns/1ps, 1 righe dopo il modulo").

## 5. Specialisti (fatti da me, senza agenti separati) ed edge-case audit

- **security**: `subprocess.run` riceve una lista, senza shell. Verilator viene da `FNX_STRUMENTI`, come in
  `porte_da_verilog`. Il file vuoto sta in `tempfile.TemporaryDirectory`. Niente da segnalare.
- **data-migration, design**: non toccati.
- **api-contract**: `--cicli-confronto` passa a 8000 di serie, ed è scritto in `genera.py`, `confronto_casuale.py` e
  `RISULTATI.md`. `genera()` e `testo_sv()` hanno l'argomento nuovo `direttive=None`. Fuori da `genera.py` nessuno
  li chiama (`grep` in `lab/rtl-fpga`).
- **performance**: con 4 reset le corse sono 1 + 2·16 = 33 da 8000 cicli. `r4` ci mette 42 s. Su un chip grande come
  PicoRV32 (circa 25 s a corsa) sarebbero circa 14 minuti. È lento ma non sbagliato, e non lo conto.
- **state-machines / testing**: le corse e i semi tornano con il codice (seme di `r4` sopra). Le prove nuove di
  `prova_vecchio.sh` prendono i ritorni indietro: `scala` con il codice vecchio dà 12000 Vcycle; `trappola` con il
  solo primo quarto passava (rc 0); `timer` con i reset in tutta la corsa non arriva mai a 300 (tratto massimo 278).
- **maintainability**: B2.
- **simplification**: niente di serio.
- **cross-cutting**: B1. La funzione `macro()` divide bene le macro su più righe (provato con `mm2.v`). Il confronto
  con le macro di serie toglie solo quelle di Verilator (PicoRV32: restano le 4 del chip).
- **Edge-case, non contati (nessun numero cambia):**
  - Con `--cicli-confronto` sotto 4, la corsa "solo nel primo quarto" ha `fine_rari` 0. Va bene: ha solo i 3 cicli
    di reset iniziali.
  - In `prova_semi.py` i semi di due corse vicine si sovrappongono (corsa `j` del seme `s` usa `s + j`). Per esempio
    la corsa "alti, tutta la corsa" del seme 101 e la corsa "alti, primo quarto" del seme 100 usano tutte e due 102.
    Fino al ciclo 2000/4 hanno gli stessi ingressi, poi si separano. Quindi i 20 semi non sono 20 prove del tutto
    indipendenti. Non cambia la conclusione (con 8000 cicli 10 su 10), e non lo conto.
  - Una direttiva sulla stessa riga di altro codice (per esempio `` `timescale 1ns/1ps module x(...); ``) verrebbe
    copiata tutta dopo il modulo. È raro e non l'ho provato.
