# G1-G2, revisione gstack, giro 19 (23/12/2026)

Skill: gstack `review`, modalità full con `--all-specialists` (strumento Skill: router `gstack`, poi `review`).
Bersaglio: `git diff c3837698 f02762d8 -- lab/rtl-fpga/g1-g2` (8 file, 161 righe in più e 37 in meno: `genera.py`,
`programma.py`, `prova_vecchio.sh`, `rifai_g12.sh`, `RISULTATI.md`, `risultati/risultato-rifai.txt`, i file nuovi
`chip/macro_banco.v` e `banco/tb_macro_banco.sv`). Ho controllato che il diff letto sia questo (`git diff --stat`) e
che il codice nella cartella di lavoro sia lo stesso di `f02762d8` (`git diff f02762d8 HEAD` su `g1-g2`, `fase1`,
`fase2`: vuoto).

Prove in `/home/claude/agw/rev-g18-gstack19/`: script in `script/` (`corri.sh NOME TOP CHIP BANCO`: `genera.py`, poi
chip + banco e guscio + banco in Verilator 5.054 con le opzioni di `prova_vecchio.sh`; `ORD=tb` compila il banco prima,
come fanno `corsa()` di `prova_vecchio.sh` e `prova_pico.sh`; `VLX` dà opzioni in più, per esempio `+define+`), chip
miei in `c/` e `uc/`, codice di `c3837698` in `vecchio/` (`git archive`; `fase1` e `fase2` sono collegamenti perché il
diff non li cambia), uscite in `p/` e `o/`. Non ho cambiato nessun file del repository tranne questo. Cartelle `obj-*`
e file da 150 MB cancellati (si rifà con `script/fai_grande.py`). Non ho rifatto `rifai_g12.sh` intero: ho letto la
corsa in `/home/claude/agw/g18r1`.

Come è andata la skill:
- Le sezioni della modalità full le ho seguite tranne le parti legate a una PR (coda delle versioni, correzioni: qui
  si legge e basta). La scansione dei file di prova (`gstack-gate-diff`) segna `prova_vecchio.sh` e `rifai_g12.sh`:
  `prova_vecchio.sh` aggiunge 3 controlli e non ne toglie; in `rifai_g12.sh` cambia solo un commento (i tempi).
- Gli specialisti non sono partiti come agenti separati: qui non c'è lo strumento Agent. Ho fatto io i loro controlli
  (sezione 5).
- Voce esterna della skill: `gstack-codex-probe` dice `CODEX_MODE: not_installed`. Per la regola del progetto il
  revisore esterno lo lancia a parte chi mi ha lanciato.

## Esito: PULITO (0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO)

| Voto | Rilievi |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 (M1) |
| BASSO | 1 (B1) |

In breve:
- I rilievi del giro 18 erano veri (rifatti con il codice di `c3837698`). Con il codice di oggi sono sistemati
  (sezione 1).
- **M1 (MEDIO).** Il nuovo controllo delle macro ferma per sbaglio il guscio quando la macro la definisce il chip
  stesso (in un suo `include`) e un file compilato prima del guscio ha già letto quell'`include`: un banco compilato
  per primo che include l'header del chip, o il guscio di un altro chip con lo stesso header. Lo stato della macro è
  lo stesso del chip, ma l'errore dice "è definita nel banco ma il guscio è fatto senza". Il chip dà le righe giuste.
- **B1 (BASSO).** Il blocco di SIGTERM durante la cancellazione alla fine lo sblocca sempre: se `genera.py` parte con
  SIGTERM già bloccato (lo eredita dal processo che lo lancia), dopo il convertitore non lo è più. Con un SIGTERM in
  attesa `genera.py` esce con 143 invece di finire. Con il codice di `c3837698` finiva con uscita 0.
- Commenti, stringhe, guardie di include normali (anche con fine riga CRLF) non fermano niente (sezione 3). I numeri di
  `RISULTATI.md` tornano con i file dei risultati (sezione 4).

## 1. I rilievi del giro 18 erano corretti? (rifatti)

| rilievo | prova | codice `c3837698` | codice di oggi (`f02762d8`) |
|---|---|---|---|
| MEDIO esterno: `+define+` che il chip controlla con `ifdef` | `c/cf.v` + `c/tb_cf.sv` (chip del revisore esterno), `+define+LUNGO` (`p/01-giro18-esterno.txt`) | chip `N_CICLI 20, q 41`, guscio `N_CICLI 5, q 51`, nessun errore | chip uguale; il guscio non si costruisce: `` `FNX_GUSCIO_FERMO_la_macro_LUNGO_e_definita_nel_banco_ma_il_guscio_e_fatto_senza `` |
| stesso, `timescale` scelto con `ifdef` | `c/ct.v` + `c/tb_ct.sv`, `+define+SIM_NS` | chip `Time scale of tb is 1ns / 1ps`, guscio `1us / 1ns` | il guscio non si costruisce (`..._SIM_NS_e_definita_nel_banco...`) |
| stesso, senza `+define+` | `cf`, `ct` | le stesse righe | le stesse righe (`q 51`; `2000 fronti`, `1us / 1ns`) |
| B1 gstack: SIGTERM mentre la copia si scrive | `script/spara.py` su un chip da 150 MB, 3 volte per codice (`p/02-sigterm-150mb.txt`) | uscita 143, copia rimasta 3 su 3 | uscita 143, nessuna copia 3 su 3 |
| B2 gstack ed esterno: testo sugli enum | `uc/enum.sv` (4 stati su 2 bit), `uc/enum3.sv` (3 stati su 2 bit), `uc/unsized.sv` (`0: 1: 2: 3:`), `p/05-enum.txt` | - | `enum` uscita 0 (8000 cicli uguali); `enum3` e `unsized` uscita 1, "case unique ... asserzione implicita": come dice ora `RISULTATI.md` r. 192-196 |

## 2. Rilievi nuovi (con la prova)

### M1 (MEDIO). Una macro che il chip si definisce da solo ferma il guscio quando un file compilato prima ha letto lo stesso `include`

**Dove.** `genera.py` r. 405-427 (`macro_controllate`) e r. 499-501: ogni macro provata con `ifdef`/`ifndef`/`elsif`
nei file del chip (tranne le guardie `ifndef X` + `define X` vuoto) diventa un controllo; la coppia è
`(n, n in di_verilator)`, cioè "definita in `genera.py`" vuol dire solo "definita da Verilator da solo". Poi
`testo_sv` r. 554-564 scrive in testa al guscio `` `ifdef X `` + `` `FNX_GUSCIO_FERMO_la_macro_X_e_definita_nel_banco_ma_il_guscio_e_fatto_senza ``.
Ma se la macro la definisce il chip (in un suo header) prima di provarla, il chip la vede definita comunque e il guscio
è fatto **con** la macro, non senza. Quando un file compilato prima del guscio la definisce allo stesso modo (perché
ha incluso lo stesso header), lo stato è uguale e il guscio si ferma lo stesso.

**Prova 1: banco compilato per primo che include l'header del chip** (`c/inc/cfg.vh` con la guardia `CFG_VH` e
`` `define CFG_FAST ``; `c/inc/sh.v` fa `` `include "cfg.vh" `` e `` `ifdef CFG_FAST q <= d + 1 `else q <= d + 2 ``;
`c/tb_sh.sv` fa `` `include "cfg.vh" `` per usare `` `CFG_N ``):

```
$ VLX=-I.../c/inc script/corri.sh sh sh c/inc/sh.v c/tb_sh.sv           # chip e guscio prima del banco
genera sh: uscita 0 macro controllate dal chip con `ifdef, il guscio si ferma se il banco le cambia: CFG_FAST
rtl: 0 tb_sh: 5 cicli, q 51
gus: 0 guscio sh: 5 Vcycle tb_sh: 5 cicli, q 51
$ VLX=-I.../c/inc ORD=tb NOGEN=1 script/corri.sh sh sh c/inc/sh.v c/tb_sh.sv   # banco prima, come prova_pico.sh
rtl: 0 tb_sh: 5 cicli, q 51
gus: 1 ... %Error: .../gen-sh/guscio_sh.sv:3:1: Define or directive not defined:
     '`FNX_GUSCIO_FERMO_la_macro_CFG_FAST_e_definita_nel_banco_ma_il_guscio_e_fatto_senza'
```

Il chip con il banco prima dà `q 51` (cioè `CFG_FAST` definita, come nel guscio). Il guscio è giusto ma non si costruisce.

**Prova 2: due chip con lo stesso header, compilati insieme nell'ordine normale (chip prima del banco)**
(`c/inc/sh2.v` è `sh.v` con il modulo `sh2`; `c/tb_due.sv` li istanzia tutti e due):

```
chip sh + chip sh2 + banco: tb_due: q1 51 q2 51
guscio sh + guscio sh2 + banco: costruzione uscita 1 %Error: o/gen-sh2/guscio_sh2.sv:3:1: Define or directive not defined:
     '`FNX_GUSCIO_FERMO_la_macro_CFG_FAST_e_definita_nel_banco_ma_il_guscio_e_fatto_senza'
```

Qui il banco non fa niente di speciale: il guscio di `sh` ripete in fondo `` `define CFG_FAST `` (giusto, per il
banco) e il guscio di `sh2` si ferma.

**Prova 3: guardia con un valore** (`c/inc/g1.vh`: `` `ifndef G1_VH `` + `` `define G1_VH 1 ``): `G1_VH` entra fra
le macro controllate; con il banco prima, che include `g1.vh`, il guscio non si costruisce
(`..._G1_VH_e_definita_nel_banco...`), il chip sì (`q 51`).

**Perché MEDIO.** È una fermata alla compilazione con un messaggio (nessun valore sbagliato), ma su un banco normale e
in un caso comune: un header di configurazione con le macro delle opzioni, incluso dal chip e dal banco, è una forma
diffusa, e il banco compilato per primo è l'ordine che usano gli script del progetto (`corsa()` in
`prova_vecchio.sh` r. 119-125, tutti i casi di `prova_pico.sh` r. 41-47, anche il banco UVM). Il messaggio dice una
cosa falsa ("il guscio è fatto senza") e manda a usare il chip vero quando il guscio va bene. Anche il testo è più
largo del vero: `RISULTATI.md` r. 303-309 dice "se nel banco lo stato è diverso, il guscio non compila" (qui lo stato
è uguale) e il commento scritto nel guscio (r. 556) dice "il guscio è fatto con il loro stato in genera.py (definite
solo quelle di Verilator)", falso per una macro che il chip definisce da solo.

**Come si sistema (proposta).** Mettere il controllo solo per le macro che cambiano davvero il chip: per ogni macro
controllata, `verilator -E -P` dei file del chip con `-DX` (e, per quelle già definite, senza) e confronto con il
testo di sempre; se il testo è uguale (il chip la definisce da solo prima di provarla, o è una guardia di qualunque
forma), niente controllo. Sono poche corse del preprocessore (15 per PicoRV32). Così restano presi `cf.v`, `ct.v` e
`macro_banco.v` (con `-DLUNGO` il testo cambia) e passano le prove 1-3. In alternativa, scriverlo fra i limiti e
correggere il messaggio.

### B1 (BASSO). SIGTERM sbloccato alla fine anche se era bloccato prima: un SIGTERM in attesa ferma `genera.py`

**Dove.** `programma.py` r. 173-186: `signal.pthread_sigmask(signal.SIG_BLOCK, {SIGTERM})` prima della cancellazione e
`signal.pthread_sigmask(signal.SIG_UNBLOCK, {SIGTERM})` dopo. La maschera di prima non si salva: se SIGTERM era già
bloccato (per esempio ereditato dal processo che lancia `genera.py`), dopo la chiamata non lo è più. Il blocco si fa
a ogni chiamata dal thread principale, anche senza copie.

**Prova.** `script/bloccato_exec.py` blocca SIGTERM, si manda un SIGTERM (resta in attesa) e fa `exec` di
`genera.py --top cf --verilog c/cf.v` (la maschera e i segnali in attesa passano con `exec`; `p/04-genera-bloccato.txt`):

```
vecchio: genera.py uscita 0, guscio scritto: cf.fnx cf.fnxm chip-cf.fnxp.bin chip-cf.fnxp.json guscio_cf.cpp guscio_cf.sv guscio_cf.txt
nuovo: genera.py uscita 143, guscio scritto:
```

Con una chiamata diretta (`script/maschera.py`, `p/03-maschera.txt`): con `c3837698` dopo `fnx_e_rapporto` SIGTERM è
ancora bloccato e in attesa e lo script arriva in fondo (uscita 0); con il codice di oggi esce con 143 dentro
`fnx_e_rapporto`.

**Perché BASSO.** Lanciare `genera.py` con SIGTERM bloccato è raro, e il risultato è una fermata (uscita 143, nessun
file scritto), non un valore sbagliato. Ma è un cambio di comportamento di `genera.py` portato da questa correzione.
**Come si sistema:** `prima = signal.pthread_sigmask(signal.SIG_BLOCK, {signal.SIGTERM})` e alla fine
`signal.pthread_sigmask(signal.SIG_SETMASK, prima)`.

## 3. Le correzioni rompono qualcosa? Fermano chip o banchi normali?

| caso | prova | esito |
|---|---|---|
| `ifdef`/`ifndef`/`elsif` in commenti `//`, `/* */`, in una stringa (`parameter ... = "x `ifdef NELLA_STRINGA"`) e dopo il codice | `c/cs.v`, senza e con `+define+` di tutti quei nomi | nessuna macro controllata; con i `+define+` il guscio si costruisce e dà le righe del chip (`q 51`) |
| guardia di include normale (`ifndef CFG_VH` + `define CFG_VH`) | `c/inc/cfg.vh` | `CFG_VH` non è fra le macro controllate (resta solo `CFG_FAST`: vedi M1) |
| guardia con fine riga CRLF | `c/crlf/cr.vh`, `c/crlf/cr.v`, banco prima e dopo | nessuna macro controllata; guscio uguale al chip (`open` legge `\r\n` come `\n`) |
| guardia con un valore (`define G1_VH 1`) | `c/inc/g1.vh` | controllata: ferma con il banco prima (M1, prova 3) |
| include comune al banco | `cfg.vh` | ferma con il banco prima (M1) |
| `+define+` di una macro che il chip controlla | `cf.v`, `ct.v`, `macro_banco.v` (corsa `g18r1`) | il guscio non si costruisce, con il nome della macro (giusto) |
| `define senza `ifdef` cambiato da `+define+` | `c/ov.v` (`` `define OV_INC 8'h01 ``, `q <= d + `OV_INC``) con `+define+OV_INC=5` | chip `q 55`, guscio `q 51`, solo l'avviso `DEFOVERRIDE` di Verilator in tutte e due le costruzioni: vedi gli aperti (limite già scritto) |
| PicoRV32 | `g18r1/risultato.txt` | 15 macro controllate; il banco UVM e i banchi di G0 (compilati prima del guscio) passano come prima |

Il blocco di SIGTERM: a parte B1, il gestore resta quello di `fnx_e_rapporto` (uscita 143 come prima); un SIGTERM in
attesa arriva quando si sblocca, dentro il `with TemporaryDirectory`, che pulisce la sua cartella; il blocco vale solo
per il thread principale (vedi gli aperti).

La copia messa in `copie` prima di `open(copia, 'x')`: se `open` fallisce la voce si toglie (`del copie[copia]`) e
non si cancella un file che non è nostro. Se il SIGTERM arriva fra le due righe, si prova a cancellare un file che non
c'è (`OSError` ignorato), o una copia rimasta da una corsa uccisa con SIGKILL con lo stesso PID: va bene.

## 4. I numeri di `RISULTATI.md` tornano?

- `risultati/risultato-rifai.txt` è uguale a `/home/claude/agw/g18r1/risultato.txt` (`diff` vuoto).
- 246 + 239 + 59 + 100 + 46 + 50 + 704 + 676 = 2.120 s. `nomi.log` alle 10:36:34 (246 s: partenza 10:32:28),
  `pico.log` e `risultato.txt` alle 11:07:48: torna con "10:32-11:07 UTC". 2.120 s sta in "circa 28-47 minuti" di
  `rifai_g12.sh`.
- Righe nuove: `macro_banco con +define+LUNGO: chip uscita 0, tb_mb: 20 cicli, q 41, a 200000; guscio costruito uscita 1,
  FNX_GUSCIO_FERMO_la_macro_LUNGO_e_definita_nel_banco...` e `macro_banco: chip tb_mb: 5 cicli, q 51, a 50000 ; guscio
  ... tb_mb: 5 cicli, q 51, a 50000`: come dice il testo ("5 cicli, q 51"; con `LUNGO` 20 cicli e il guscio non si
  costruisce). Le tre condizioni nuove di `prova_vecchio.sh` le chiedono, e con il codice di `c3837698` la terza
  fallisce (il guscio si costruiva: `p/01-giro18-esterno.txt`).
- PicoRV32: 15 macro nel resoconto (`DEBUG` ... `RISCV_FORMAL_BLACKBOX_REGS`), sha256 `924658ef...` come il giro 17.
- Ore: la somma della lista (21 voci) fa 1.222 min = 20 h 22 ("circa 20 h 20"); 1.222 / 660 = 185%; 1.222 - 1.020 =
  202 min = 3 h 22 ("circa 3 h 20"). Tornano.
- Riga del giro 18 nella tabella: 0/0/0/2 e 0/0/1/1, come i rapporti 35 e 36.

## 5. Specialisti (fatti da me, senza agenti)

- **testing**: `prova_vecchio.sh` prende il ritorno indietro del MEDIO esterno (provato con `c3837698`). Nessuna prova
  per il caso dell'header comune (M1) né per la maschera di SIGTERM (B1).
- **reliability/state-machines**: B1 (maschera dei segnali); con il thread del convertitore ancora vivo il blocco del
  solo thread principale non basta (aperti).
- **security**: niente di nuovo; i file letti da `macro_controllate` sono quelli che Verilator ha già letto.
- **performance**: una corsa in più di `verilator -E` (con `line) e una lettura dei file: trascurabile (PicoRV32 nei
  tempi di sempre).
- **maintainability**: il nome `FNX_GUSCIO_FERMO_..._e_definita_nel_banco_ma_il_guscio_e_fatto_senza` dice il vero solo
  per le macro che il chip non definisce (M1).
- **api-contract**: `direttive_da_verilog` ora dà 4 elementi; l'unico chiamante è `genera.py` r. 774 e `testo_sv`
  r. 547 ha il valore vuoto a 4 elementi. Nessun altro chiamante nel repository.
- **data-migration, design**: non c'entrano.

## 6. Aperti (non contati)

- **`define senza `ifdef` cambiato da `+define+`** (`c/ov.v`): in Verilator la riga di comando vince sul `define del
  file (`DEFOVERRIDE`), quindi il chip prende `OV_INC=5` (`q 55`) e il guscio no (`q 51`), senza errori. È il limite
  già scritto ("`define dati al simulatore: genera.py non passa -D", `RISULTATI.md` r. 44), quindi non lo conto; ma
  il consiglio della stessa frase ("va convertito con il `define già scritto nel sorgente") qui non basta, e il
  controllo nuovo non lo prende. Si potrebbe scriverlo, o mettere il controllo anche per le macro che il chip usa.
- **Un secondo SIGTERM durante la cancellazione**, dopo un primo SIGTERM arrivato nel `join` del convertitore: il
  thread del convertitore è ancora vivo e non blocca SIGTERM, quindi il segnale può arrivare a lui e il gestore Python
  gira comunque nel thread principale, a metà del ciclo. Solo letto nel codice (`converti.py` r. 2442-2444), non
  provato: servono due SIGTERM a microsecondi di distanza.
- **Un banco che definisce la guardia di un header del chip** (per mettere la sua configurazione al posto di quella
  del chip): la guardia è esclusa apposta (scritto in `RISULTATI.md`), quindi non ferma; solo ragionato, caso raro.
- `ifdef VERILATOR_TIMING`: Verilator lo definisce con `--timing` (provato con `--dump-defines`), `genera.py` legge le
  macro senza `--timing`: un chip che lo prova fermerebbe il guscio costruito con `--binary` (fermata prudente). Non
  provato con un chip.
- Non ho provato simulatori diversi da Verilator.
