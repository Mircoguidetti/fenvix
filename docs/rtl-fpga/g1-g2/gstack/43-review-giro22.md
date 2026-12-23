# G1-G2, revisione gstack, giro 22 (23/12/2026)

Skill: gstack `review`, modalità full con `--all-specialists` (strumento Skill: router `gstack`, poi `review`).
Bersaglio: `git diff e1042f1d 803192de -- lab/rtl-fpga/g1-g2` (8 file, 162 righe in più e 59 in meno: `genera.py`,
`prova_vecchio.sh`, `rifai_g12.sh`, `RISULTATI.md`, `risultati/risultato-rifai.txt`, i file nuovi
`chip/macro_corpo.v`, `banco/tb_macro_corpo.sv`, `banco/prima_macro_header_tolta.sv`). Ho controllato con
`git diff --stat` che il diff letto sia questo, e che `g1-g2` in `HEAD` (6f345825) sia uguale a `803192de`
(`git diff 803192de HEAD -- lab/rtl-fpga/g1-g2` vuoto).

Prove in `/home/claude/agw/rev-g21-gstack22/`:
- `script/corri.sh NOME TOP CHIP BANCO`: è `corri.sh` dei giri 19-21 con la cartella cambiata (prima `genera.py` di
  serie, con il confronto a ingressi a caso; poi chip + banco e guscio + banco in Verilator 5.054; `VLX` dà opzioni o
  file in più prima degli altri, `ORD=tb` compila il banco prima, `NOGEN=1` usa il guscio già fatto);
- `script/mc.py FILE...`: stampa le macro controllate e i legami nuovi (`direttive_da_verilog`, codice di oggi);
  `script/mc_vecchio.py` lo stesso con `genera.py` di `e1042f1d` (preso con `git archive` in `vecchio/`, poi
  cancellato per il disco: si rifà con lo stesso comando);
- `c/`: i chip dei revisori dei giri 18-21 (copiati) e i miei (`v/`, `crlf/`, `cwd/`); `p/`: le uscite.

Non ho cambiato nessun file del repository tranne questo. Cartelle `obj-*` cancellate. `rifai_g12.sh` intero non l'ho
rifatto: ho letto la corsa in `/home/claude/agw/g21r1` e `/home/claude/agw/g21r1-vecchio`.

Come è andata la skill:
- Ho seguito le sezioni della modalità full, tranne le parti legate a una PR (coda delle versioni, correzioni: qui si
  legge e basta). `gstack-gate-diff e1042f1d` guarda tutto il ramo (anche altre cartelle): i 5 pezzi che segna sono
  fuori da `g1-g2` (un workflow e prove di `traduttore-radice`). Per `g1-g2` ho letto io il diff di `prova_vecchio.sh`:
  si aggiungono 3 controlli e due voci ai cicli dei confronti, non se ne toglie nessuno (Gate edits: nessuna che
  indebolisca un controllo).
- Gli specialisti non sono partiti come agenti separati: qui non c'è lo strumento Agent. Ho fatto io i loro controlli
  (sezione 5). Gli avvisi della skill su aggiornamento e telemetria non li ho seguiti: sono domande a Mirko, e
  aggiornare gstack cambia la macchina.
- Voce esterna della skill: `gstack-codex-probe preflight` dice `CODEX_MODE: not_installed`. Per la regola del progetto
  il revisore esterno lo lancia a parte chi mi ha lanciato.

## Esito: PULITO (0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO)

| Voto | Rilievi |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 3 (B1, B2, B3) |

In breve:
- I rilievi del giro 21 erano veri, e con il codice di oggi sono sistemati; i casi dei giri 18-20 sulle macro non
  tornano indietro (sezione 1). Le due prove nuove di `prova_vecchio.sh` prendono i guasti del giro 21: con
  `genera.py` di `e1042f1d` `macro_corpo.v` e `macro_header.v` non hanno nessun controllo.
- Non ho trovato una forma comune in cui un banco cambia il chip con un `define` e il guscio passa in silenzio, né una
  in cui il guscio si ferma con un banco normale e comune (sezione 3).
- **B1 (BASSO).** Il nuovo controllo "due file diversi con lo stesso nome" conta anche la cartella di lavoro (e la
  cartella del file che include), dove Verilator con le `-I` non guarda: se si lancia `genera.py` da una cartella con
  un altro `cfg_mh.vh`, `chip/macro_header` passa al ramo prudente e il banco del giro 19 (caso comune) ferma il guscio.
  Fermata con il messaggio, caso raro.
- **B2 (BASSO).** `RISULTATI.md` r. 341-343: il limite "un banco che definisce da solo la guardia ... dà valori diversi
  senza avvisi (chip `q 10`, guscio `q 13`)" ora è falso per il suo esempio: il guscio non si costruisce.
- **B3 (BASSO).** Testi nel codice non aggiornati: le docstring di `macro_controllate` e `direttive_da_verilog` dicono
  cosa danno in un modo che non è più vero, e il resoconto `guscio_X.txt` dice "nessuna" anche quando il guscio ha i
  controlli nuovi delle guardie.
- I numeri di `RISULTATI.md` tornano con `risultati/risultato-rifai.txt` e con le corse `g21r1` e `g21r1-vecchio`
  (sezione 4).

## 1. I rilievi dei giri 18-21 sono corretti? (rifatti con il codice di oggi)

`p/01-mc-giro21.txt`, `p/02-giro21-corse.txt`, `p/03-giri18-20.txt`, `p/06-prove-nuove-codice-vecchio.txt`,
`p/07-prove-del-repository.txt`:

| rilievo | chip | codice di oggi (`803192de`) |
|---|---|---|
| MEDIO giro 21 gstack: `ifdef LENTO` nel corpo di un `define` | `c/dm/dm.v` | `LENTO` controllata. Senza define chip e guscio `q 41`; con `+define+LENTO` chip `q 42`, guscio non costruito (`` `FNX_GUSCIO_FERMO_la_macro_LENTO_e_definita_nel_banco_ma_il_guscio_e_fatto_senza ``) |
| MEDIO giro 21 esterno: `ifdef GRANDE` nel corpo | `c/est21/mb.v` | `GRANDE` controllata |
| stesso, chip del repository | `chip/macro_corpo.v` | senza define `q 41` e `q 41`; con `+define+GRANDE` chip `q 42`, guscio non costruito (`..._GRANDE_e_definita...`). Con `genera.py` di `e1042f1d`: `controllate: []` (la prova nuova lo prende) |
| B1 giro 21: due `cfg.vh` diversi in due cartelle | `c/dd/` | ramo prudente: `USA_PIU` controllata; con `+define+USA_PIU` chip `q 42`, guscio non costruito |
| B2 giro 21: file prima che include l'header e toglie `USA_PIU` | `c/gu/` + `tb_pre.sv` | chip `q 42`, guscio non costruito (`` `FNX_GUSCIO_FERMO_la_guardia_GU_VH_e_definita_ma_la_macro_USA_PIU_non_e_definita ``) |
| stesso, chip del repository | `chip/macro_header/` + `banco/prima_macro_header_tolta.sv` | chip `5 cicli, q 52`, guscio non costruito (`..._CFG_MH_VH_..._MH_VELOCE_non_e_definita`). Con `e1042f1d`: nessun controllo (la prova nuova lo prende) |
| B3 giro 21: `include` con il nome da una macro | `c/t/tf.v` | ramo prudente, `CFG_FAST` controllata, guardia `CFGF_VH` tolta: come dice ora il testo |
| ALTO giro 20: valore di serie `PASSO` | `c/dw.v`, `c/pu.v`, `c/inc_est/pi.v` | `PASSO` controllata; con `+define+PASSO=8'h05` (o `scheda.v` prima) chip `q 45`, guscio non costruito |
| MEDIO giro 20: due `ifdef` uno dentro l'altro | `c/nn.v` | `FPGA, USA_DSP` controllate; con tutti e due chip `q 42`, guscio non costruito |
| MEDIO giro 19: banco prima con lo stesso header | `c/g18g/inc/sh.v`, `tb_sh.sv` | nessuna fermata (il controllo nuovo `ifdef CFG_VH` / `ifndef CFG_FAST` passa): chip e guscio `5 cicli, q 51` |
| giro 19: guardia con un valore, header con CRLF | `gv.v`, `crlf/cr.v` | chip e guscio `5 cicli, q 51` |
| giro 19: due gusci con lo stesso header | gusci `sh` + `sh2` + `tb_due.sv` | si costruisce e gira (uscita 0): il secondo guscio vede `CFG_VH` e `CFG_FAST` dal `define` ripetuto in fondo al primo |
| MEDIO esterno giro 19: pacchetto del banco prima | `c/g18e/hdr/hc.v` + `tb_pkg.sv` | chip e guscio `q 13 (passo 03) ...` |
| MEDIO esterno giro 19: `ifdef VERILATOR` | `c/g18e/vl.v` | `VERILATOR` controllata, chip e guscio `q 41` |
| PicoRV32 | `g21r1/pico` | 15 macro controllate, nessun controllo delle guardie nuovo nel guscio (`grep -c FNX_GUSCIO_FERMO_la_guardia` 0) |

## 2. Rilievi nuovi (con la prova)

### B1 (BASSO). Il controllo dei "due file con lo stesso nome" guarda anche dove Verilator non guarda: fermata prudente di un banco comune che dipende dalla cartella da cui si lancia `genera.py`

**Dove.** `genera.py` r. 455-460 (`trova`):

```
        for c in [*cartelle, os.path.dirname(os.path.abspath(da)), os.getcwd()]:
            ...
        if not trovati or len({open(q, 'rb').read() for q in trovati}) > 1:
            raise NonSeguito(nome)
```

Verilator 5.054 (`src-verilator/src/V3Options.cpp`, `filePath`): prima le cartelle `-I` in ordine, poi le cartelle di
riserva; la cartella del file solo con `--relative-includes` (che `genera.py` non dà). Se il file c'è in una `-I`,
Verilator non legge mai quello della cartella di lavoro o della cartella del file. `trova` invece, se trova un file con
lo stesso nome e un contenuto diverso in una di quelle due, passa al ramo prudente, dove la forma (a) non vale.

**Prova** (`p/05-cwd-stesso-nome.txt`). Cartella di lavoro `cwd/` con un suo `cfg_mh.vh` (guardia `ALTRO_VH`), e in
`cwd/chip/` la copia di `chip/macro_header/` del repository:
- `genera.py` lanciato da `cwd/`: "il guscio si ferma se il banco le cambia: MH_VELOCE";
- lanciato da `cwd/chip/`: "nessuna" (come nella prova del repository);
- `banco/tb_macro_header.sv` (che include `cfg_mh.vh`, il caso comune del giro 19) compilato prima del guscio fatto da
  `cwd/`: **guscio non costruito** (`FNX_GUSCIO_FERMO_la_macro_MH_VELOCE_e_definita_nel_banco_ma_il_guscio_e_fatto_senza`),
  mentre il chip con lo stesso banco va (`tb_mh: 5 cicli, q 51`).
- Verilator con `-Ichip` prende `chip/cfg_mh.vh` (`verilator -E -P -Ichip sub/m.v` dà il ramo senza `ALTRO`).

**Perché BASSO.** È una fermata con il messaggio, non un valore sbagliato; serve un header con lo stesso nome e un
contenuto diverso nella cartella da cui si lancia `genera.py` (o accanto a un header che ne include un altro). È nata
con questo diff (prima `trova` prendeva il primo e basta). Il testo (`RISULTATI.md` r. 328-329, "se due file diversi
hanno il suo nome") non dice che conta anche la cartella di lavoro. **Come si sistema.** Contare per i doppioni solo le
cartelle che Verilator guarda prima di trovare il file (le `-I` in ordine; la cartella di lavoro solo se il file non
c'è nelle `-I`), o scrivere il caso fra i limiti.

### B2 (BASSO). Il limite del giro 19 ("un banco che definisce da solo la guardia") ora è falso per il suo esempio

**Dove.** `RISULTATI.md` r. 341-343: "Limiti: un banco che definisce da solo la guardia di un header del chip, con
macro sue al posto di quelle dell'header, dà valori diversi senza avvisi (revisore esterno del giro 19, BASSO: chip
`q 10`, guscio `q 13`; caso raro, e controllare le guardie fermerebbe il caso comune del banco che include lo stesso
header)".

**Prova** (`p/03-giri18-20.txt`, ultima parte). Il caso del giro 19: `c/g18e/hdr/hc.v` con `tb_cfg_suo.sv` compilato
prima (`` `define CFG_VH `` e `` `define PASSO 8'h07 ``, senza `USA_PIU`): chip `q 10 (passo 07)`; il guscio **non si
costruisce** (`` `FNX_GUSCIO_FERMO_la_guardia_CFG_VH_e_definita_ma_la_macro_USA_PIU_non_e_definita ``). Il controllo
delle guardie del giro 21 c'è, e non ferma il caso comune (sezione 1, `sh` e `macro_header`). Resta vero solo per una
parte: se il banco con la sua guardia cambia solo un valore che il chip non prova (`PASSO`), il guscio si costruisce
(con l'avviso `REDEFMACRO` di Verilator, vedi gli aperti).

**Perché BASSO.** Il testo dice peggio di com'è (un valore diverso in silenzio dove ora c'è una fermata), e la sua
ragione ("controllare le guardie fermerebbe il caso comune") non vale più. Nessun numero delle prove cambia.
**Come si sistema.** Riscrivere il limite: con la guardia definita dal banco il guscio si ferma se una macro provata
dal chip ha uno stato diverso da quello dell'header; restano diversi senza fermata i valori delle macro che il chip
usa senza provarle.

### B3 (BASSO). Testi nel codice non aggiornati con i legami nuovi

**Dove e prova** (letti nel codice):
- `genera.py` r. 433: `macro_controllate` "-> nomi delle macro ..."; dà ora una coppia (nomi, legami) (r. 520-521,
  r. 529). R. 442-444: "Se un `include non si trova ..., non si toglie niente: si controllano tutte ... meno le guardie
  (b)" (la frase che il giro 21 ha corretto in `RISULTATI.md`, B3 del giro 21, qui è restata); non dice dei doppioni
  né dei corpi dei `define`.
- `genera.py` r. 533-534: `direttive_da_verilog` "-> (... , [(macro controllata ...)], {macro di Verilator: corpo})",
  5 elementi; r. 606 ne dà 6 (`legami` in più).
- `genera.py` r. 864: il resoconto `guscio_X.txt` scrive solo `direttive[3]`; per `chip/macro_header` dice "il guscio
  si ferma se il banco le cambia: nessuna" (`p/07-prove-del-repository.txt`), ma il guscio ha il controllo
  `` `ifdef CFG_MH_VH `` / `` `ifndef MH_VELOCE `` (r. 2-4 di `o/gen-mhr/guscio_mh.sv` nella mia cartella) e si ferma con
  `prima_macro_header_tolta.sv`.

**Perché BASSO.** Nessun valore sbagliato e nessun numero cambia; chi legge la docstring o il resoconto ha una
descrizione vecchia. I chiamanti in `genera.py` usano già i 6 elementi giusti (`direttive[:4]`, `direttive[4]`,
`direttive[5]`; nessun altro file di `lab/rtl-fpga` chiama queste funzioni: `grep -rn`).

## 3. Le correzioni hanno rotto qualcosa? Forme comuni

Con `mc.py` e, dove serve, con `corri.sh`:

| forma | esito |
|---|---|
| banco che include l'header del chip e basta (`gu/tb_inc.sv`; `tb_sh.sv`; `tb_macro_header.sv`) | nessuna fermata, chip e guscio uguali (`q 41`, `5 cicli, q 51`) |
| due gusci con lo stesso header (`tb_due.sv`) | nessuna fermata |
| header con CRLF (`crlf/cr.v`) | nessuna fermata, `5 cicli, q 51` |
| `define` su più righe con un `ifdef` nel corpo, file con CRLF (`crlf/mc_crlf.v`) | `GRANDE` controllata (il `\` prima di `\r` non si vede, ma le righe del corpo si leggono come direttive: controllata lo stesso) |
| `ifdef` nel corpo di un `define` su una riga sola (`crlf/una_riga.v`) | `UNARIGA` controllata |
| banco che definisce da solo la guardia, con un'altra macro provata | ora il guscio si ferma (B2: il testo dice il contrario) |
| file prima che include l'header e poi cambia il **valore** di una macro che il chip usa senza provarla (`v/tb_pre_valore.sv`, `` `undef PASSO `` / `` `define PASSO 8'h07 ``) | chip `q 17`, guscio `q 13`, il guscio si costruisce con `%Warning-REDEFMACRO` (non è in silenzio: con `-Wno-fatal` è un avviso, senza è un errore). Non è nata con questo diff (anche con `e1042f1d`); stessa famiglia del limite r. 341-343. Aperto, non contato |
| header con lo stesso nome nella cartella di lavoro | **B1** |
| macro definita in un header con guardia e poi tolta dal chip stesso in fondo al file | ragionato sul codice: il guscio ripete in fondo i `define` che restano, quindi un secondo guscio vede lo stesso stato del chip vero; nessun caso silenzioso trovato |

## 4. I numeri di `RISULTATI.md` tornano?

- La prima parte di `risultati/risultato-rifai.txt` (fino a "--- prova_vecchio rifatta") è uguale a
  `/home/claude/agw/g21r1/risultato.txt` (`diff` vuoto); la parte dopo è uguale a
  `/home/claude/agw/g21r1-vecchio/prova_vecchio.txt` (`diff` vuoto).
- `g21r1.inizio` 13:36:31, `pico.log` 14:14:02: torna con "13:37-14:14 UTC". `g21r1-vecchio`: primo file 14:28:49,
  `prova_vecchio.txt` 14:42:32: torna con "14:28-14:42", 826 s. `g21r1/vecchio.log`: "prova_vecchio.sh: line 204: MH:
  unbound variable" (il secondo errore, "Cannot find file", non ha lasciato un file da leggere: non l'ho verificato).
- `genera.py` ha l'ora 13:33:16, prima della corsa (13:36:31); `prova_vecchio.sh` 14:28:37, prima della corsa rifatta:
  le due corse hanno il codice del commit.
- 229 + 237 + 61 + 118 + 46 + 48 + 826 + 734 = 2.299 s, come è scritto (e nel commento di `rifai_g12.sh`); è la somma di
  sette passi di una corsa e del passo `vecchio` rifatto da solo, come dice il testo.
- Righe nuove: `macro_corpo con i define: chip uscita 0, tb_mc: q 42; guscio costruito uscita 1,
  FNX_GUSCIO_FERMO_la_macro_GRANDE_...`, `macro_corpo: chip tb_mc: q 41 ; guscio ... q 41`, `macro_header con l'header
  già letto e MH_VELOCE tolta: chip uscita 0, tb_mh: 5 cicli, q 52; guscio costruito uscita 1,
  FNX_GUSCIO_FERMO_la_guardia_CFG_MH_VH_e_definita_ma_la_macro_MH_VELOCE_non_e_definita`. Tornano con il testo.
- Ore: 1.322 + 85 = 1.407 min (23 h 27, "circa 23 h 25 min"); 1.407 / 660 = 213%; 1.407 - 1.020 = 387 min ("circa
  6 h 25 min"). Tornano.
- Riga 21 della tabella: 0/0/1/3 gstack e 0/0/1/0 esterno, come i rapporti 41 e 42.

## 5. Specialisti (fatti da me, senza agenti)

- **testing**: le due prove nuove prendono i guasti del giro 21 (con `genera.py` di `e1042f1d` non c'è nessun
  controllo per `macro_corpo.v` e `macro_header.v`, quindi `rc_cd_macro_corpo_gus -ne 0` e `rc_mht_gus -ne 0`
  darebbero `esito=1`). `rc_prima_macro_corpo` lo scrive `prima()` (r. 177). Manca una prova del ramo dei doppioni
  (B1 del giro 21) in `prova_vecchio.sh`: l'ho provata a mano (`c/dd/`), va.
- **reliability**: il ramo prudente scatta anche per doppioni che Verilator non legge (B1).
- **security**: niente di nuovo; `trova` legge con `open` i file trovati, nessuna shell.
- **performance**: `trova` legge tutti i candidati a ogni `include`; su PicoRV32 (nessun `include`) e sui chip di prova
  non conta. Tempo di `vecchio` 826 s contro 775 del giro 20, con la macchina condivisa: non lo attribuisco al codice.
- **maintainability / simplification**: due liste parallele (`controllate` e `legami`) per due controlli simili nel
  guscio; solo un consiglio.
- **api-contract**: `direttive_da_verilog` passa da 5 a 6 elementi; i chiamanti in `genera.py` sono aggiornati, la
  docstring no (B3).

## 6. Confermati, corretti, aperti

- Confermati e sistemati: MEDIO del giro 21 (tutti e due i revisori), B1, B2, B3 del giro 21; i casi dei giri 18-20
  sulle macro non tornano indietro (sezione 1).
- Da correggere: B1, B2, B3 (BASSI).
- Aperti, non contati: un file compilato prima che include l'header del chip e poi cambia il valore di una macro che il
  chip usa senza provarla (chip `q 17`, guscio `q 13`, con l'avviso `REDEFMACRO`; non nato qui, della famiglia del
  limite r. 341-343); `+incdir+` del banco diversi da quelli di `genera.py` (aperto del giro 21); altri simulatori (qui
  non ci sono).

## Pre-Landing Review

Pre-Landing Review: 3 issues (0 critical, 3 informational).
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/g1-g2/genera.py:455` — doppioni cercati anche nella cartella di lavoro e del
  file: fermata prudente di un banco comune (B1).
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/g1-g2/RISULTATI.md:341` — limite del giro 19 falso per il suo esempio (B2).
- [INFORMATIONAL] (9/10) `lab/rtl-fpga/g1-g2/genera.py:433,533,864` — docstring e resoconto non aggiornati (B3).

Gate edits: nessuna che tolga o indebolisca un controllo in `g1-g2` (`prova_vecchio.sh` aggiunge 3 controlli); i 5 pezzi
di `gstack-gate-diff` sono fuori da `g1-g2`.
