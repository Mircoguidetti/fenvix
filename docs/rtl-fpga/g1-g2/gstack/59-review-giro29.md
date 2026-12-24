# G1, giro 29: revisione gstack

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, con Verilator 5.054 e `run_case.sh`): i 9 casi qui sotto, ognuno con chip e banco salvati in
  `/home/claude/agw/rev29-gstack/` (`chip/`, `banco/`, risultati in `r/`, tutto si rifà con `repro.sh`); i conteggi
  della tabella "Prova a caso dell'ambiente" di `RISULTATI.md` contro `risultati/fuzz-env-s100-199.txt`; il numero di
  chip del giro 28 scritto in `RISULTATI.md`; il comportamento del giro prima (commit `4d5ed132`, estratto in
  `/home/claude/agw/rev29-gstack/old/`) per i due casi che ora si fermano.
- NON verificato: non ho rifatto `prova_vecchio.sh` né `rifai_g12.sh` (quest'ultimo girava già, non andava toccato), né
  i tempi scritti (53m21s, 62m35s); non ho fatto girare `fuzz_env.py` con semi nuovi. Le forme `endpackage : p` e
  `endinterface : i` non le ho provate (solo `endmodule : m`).

## Skill e modo

- Skill: `gstack` (router) → `review`, modo full review con `--all-specialists` (eseguita dalla skill in un processo a
  parte, "forked"). Bersaglio: commit `4a890fbe`, `lab/rtl-fpga/g1-g2/`, diff del giro `4d5ed132..08db5bf8`.
- La skill ha dato 7 rilievi possibili, tutti "important" e senza prova eseguita. Li ho provati uno per uno: 5 sono
  confermati con una corsa (sotto, rilievi 1-5, con voto mio), 1 è falso nella parte "PKGNODECL" (`tipi-gus` si
  costruisce e dà la stessa traccia del chip: `rtl: 0 ... 2000 cicli`, `gus: 0 ... 2000 cicli`), e dalla sua seconda
  parte viene il rilievo 7; il rilievo sulla riga di commento (n. 7 della skill) è confermato come rilievo 2. Ho
  aggiunto io i rilievi 8 e 9 (affermazioni di `RISULTATI.md`).
- Revisore esterno: la skill `review` non ne ha uno; non ho uno strumento per lanciare un'altra istanza di Claude da
  qui. Il revisore esterno di questo giro va lanciato a parte da chi mi ha lanciato (regola del CLAUDE.md).

## Cosa ho controllato

La domanda: con gli stessi file del banco (prima e dopo il chip), le stesse opzioni `+define+`/`-D`/`-U` e lo stesso
comando Verilator 5.054, il banco con il guscio stampa le stesse righe del banco con il chip, o il guscio non si
costruisce con un nome `FNX_GUSCIO_FERMO`, o `genera.py` si ferma con un messaggio. Ho letto `genera.py` nelle parti
del giro (`_unit_items`, `_define_elements`, `_last_dump`, `controlla_stato`, `_measured_macros`, la ricerca di
`` `ifdef `M( ``, `alla_fine`, i segnaposto dei moduli e package) e per ogni punto debole ho scritto un chip e un banco
e li ho fatti girare con `/home/claude/agw/rev29/run_case.sh` (`R=/home/claude/agw/rev29-gstack/r`).

## Rilievi

### 1. ALTO: una dichiarazione fuori dai moduli sulla stessa riga di una direttiva passa, chip `q 44`, guscio `q 41`

`_unit_items` (riga 816) toglie le direttive con `` `[A-Za-z_][A-Za-z0-9_$]*[^\n]* ``: tutto fino alla fine della
riga, quindi anche la dichiarazione scritta dopo la direttiva. È lo stesso caso ALTO del giro 28 (`$unit` condiviso
con i file del banco), e `RISULTATI.md` dice "ora `genera.py` si ferma su ogni cosa fuori dai moduli": non è vero.

- Chip `chip/unit_import_sameline.sv`: `package ipkg; localparam logic [7:0] K = 8'd1; endpackage`, poi
  `` `default_nettype wire import ipkg::*; `` su una riga, modulo `ip` con `q <= d + K`.
- File prima `banco/before_unit_k.sv`: `localparam logic [7:0] K = 8'd4;`. Banco `banco/tb_ip.sv` (3 fronti, d = 40).
- Comando: `PRIMA=$W/banco/before_unit_k.sv bash run_case.sh uisl ip chip/unit_import_sameline.sv banco/tb_ip.sv`
- Risultato: `genera uisl: uscita 0`; `rtl: 0 tb_ip: q 44`; `gus: 0 guscio ip: 3 Vcycle tb_ip: q 41`. Righe diverse,
  nessun arresto.

Voto ALTO come il caso del giro 28 di cui è la stessa classe (uscita sbagliata in silenzio). Correzione: togliere
solo la direttiva e i suoi argomenti fissi (oppure fermarsi se dopo una direttiva sulla stessa riga resta del testo).

### 2. MEDIO: riga di commento in una macro su più righe + riga del corpo che comincia con `define: il guscio perde macro, senza nessuna opzione

`--dump-defines` di Verilator 5.054 stampa la riga `// nota \` del corpo come una riga vuota senza `\` (già scritto nel
commento di `macro()`), così `_define_elements` (riga 772) prende la riga dopo, `` `define BUS_W 8 ``, come un elemento
nuovo; `_last_dump` vede `BUS_W` < `CFG` e fa cominciare lì l'ultimo elenco, e `AAA` e `CFG` spariscono. Il controllo
finale di `controlla_stato` usa la stessa funzione sui due lati e non vede niente.

- Chip `chip/comment_body_define.v`: `` `define AAA 1 ``, `` `define CFG \ `` / `  // note \` / `` `define BUS_W 8 ``,
  `` `define ZZZ 2 ``. Banco `banco/tb_cb.sv`, che prova `` `ifdef AAA `` e `` `ifdef BUS_W `` dopo il chip.
- Comando: `bash run_case.sh cbd cb chip/comment_body_define.v banco/tb_cb.sv` (nessuna opzione).
- Risultato: `genera cbd: uscita 0`; chip `tb_cb: AAA defined, q 41 tb_cb: BUS_W not defined`; guscio
  `tb_cb: AAA not defined, q 41 tb_cb: BUS_W defined`. In fondo al guscio ci sono solo `` `define BUS_W 8 `` e
  `` `define ZZZ 2 `` (`r/gen-cbd/guscio_cb.sv`, righe 69-70).

Voto MEDIO: stessa forma del MEDIO (4) del giro 28 (`define nel corpo di una macro), qui con un commento in mezzo; non
serve nessuna opzione del banco. Correzione: prendere come continuazione anche una riga vuota dentro un elemento il cui
`` `define `` non è finito (o leggere il testo con i commenti, `--pp-comments`).

### 3. MEDIO: `alla_fine` legge ancora il dump riga per riga, e l'`undef` del chip si perde

Riga 1214: `alla_fine` cerca `` ^`define NOME `` con `re.M` in tutto il dump, quindi conta come "lasciata dal chip"
anche una riga del corpo di una macro. Lo stesso errore che il giro 28 ha corretto in `_define_elements`.

- Chip `chip/undef_body_line.v`: `` `define CFG \ `` / `` `define TB_N 8 ``, modulo `ub`, in fondo `` `undef TB_N ``.
- File prima `banco/before_tb_n.sv` (`` `define TB_N 3 ``), banco `banco/tb_ub.sv` (`` `ifdef TB_N `` dopo il chip).
- Comando: `PRIMA=$W/banco/before_tb_n.sv bash run_case.sh ubl ub chip/undef_body_line.v banco/tb_ub.sv`
- Risultato: `genera ubl: uscita 0`; chip `tb_ub: TB_N not defined, q 41`; guscio `tb_ub: TB_N defined, q 41`. Nel
  guscio non c'è `` `undef TB_N `` (`grep` su `r/gen-ubl/guscio_ub.sv`: solo `` `define CFG \ `` / `` `define TB_N 8 ``).

Voto MEDIO (stessa classe del MEDIO 4 del giro 28). Correzione: costruire `alla_fine` e il test `con` (riga 1223) con i
nomi di `_define_elements(...)`, come fa `state()`.

### 4. MEDIO: `ifdef su una macro che chiama una macro con argomenti, forma indiretta: `+define+FAST_ON` chip `q 42`, guscio `q 41`

La ricerca della riga 1186 vede solo il testo `` `ifdef `M( ``. Con `` `define SEL `USE(FAST) `` e `` `ifdef `SEL ``,
e il chip che toglie `SEL` e `USE` alla fine, il nome provato (`FAST_ON`) non è scritto da nessuna parte né nelle macro
finali, e non viene provato.

- Chip `chip/indirect_call_ifdef.v`: `` `define USE(x) x``_ON ``, `` `define SEL `USE(FAST) ``,
  `` `define P `ifdef `SEL 8'd2 `else 8'd1 `endif ``, `q <= d + `P`, poi `` `undef P ``, `` `undef SEL ``,
  `` `undef USE ``. Banco `banco/tb_ic.sv`.
- Comandi: `bash run_case.sh icd ic chip/indirect_call_ifdef.v banco/tb_ic.sv`, poi
  `VLX=+define+FAST_ON NOGEN=1 SUF=def bash run_case.sh icd ic chip/indirect_call_ifdef.v banco/tb_ic.sv`
- Risultato: senza opzioni `rtl: q 41`, `gus: q 41` (uguali); con `+define+FAST_ON`: `rtl: 0 tb_ic: q 42`,
  `gus: 0 guscio ic: 3 Vcycle tb_ic: q 41`, nessun `FNX_GUSCIO_FERMO`.
- Nota: se il nome `FAST_ON` compare anche solo in un commento del chip, `genera.py` lo prova e il guscio si ferma
  (`FNX_GUSCIO_FERMO_la_macro_FAST_ON_...`, MISURATO alla prima prova): il buco c'è solo quando il nome non è scritto.

Voto MEDIO (stessa classe del MEDIO 3 del giro 28). Correzione: fermarsi su ogni `` `ifdef `X `` dove `X` è una macro
il cui testo contiene una chiamata con argomenti (o su ogni `` `ifdef `X ``).

### 5. MEDIO: `endmodule : nome` (etichetta di fine, SystemVerilog valido) ora ferma `genera.py`

Dopo `endmodule` `_unit_items` legge `:` e `nome` fuori dai moduli e li prende per una dichiarazione.

- Chip `chip/end_label.v` (come `chip/module_name_clash.v` ma con `endmodule : inc8` e `endmodule : md`), banco
  `banco/tb_module_name_clash.sv` del repo.
- Risultato: `genera endlabel: uscita 1 genera.py: declarations outside the modules ..., first word ":"`; il chip
  gira (`rtl: 0 tb_md2: q 41`). Con `genera.py` del commit `4d5ed132` lo stesso chip fa il guscio (uscita 0,
  `guscio_md.sv` scritto in `/home/claude/agw/rev29-gstack/oldgen/`).

Non è un'uscita sbagliata (si ferma), ma ferma con un motivo falso ogni chip scritto con le etichette di fine, uno
stile comune in SystemVerilog; prima del giro passava. Voto MEDIO. Correzione: dopo una parola di chiusura saltare
`: nome`.

### 6. BASSO: modulo del chip con nome "escaped" (`\inc8$1`): `genera.py` si ferma con un errore di sintassi interno

Il segnaposto prende il nome `\` (il `\` è una parola da solo) e scrive `\ #(.FNX_GUSCIO_PLACEHOLDER(2)) fnx_dup_0 ();`.

- Chip `chip/escaped_sub.v`, banco `banco/tb_module_name_clash.sv` del repo.
- Risultato: `genera esc: uscita 1 ... Verilator --cc (sonde del tempo, banco dopo) si è fermato: %Error:
  /tmp/fnx_guscio_.../guscio_md.sv:24:3: syntax error, unexpected invalid token  \ #(.FNX_GUSCIO_PLACEHOLDER(2)) ...`;
  il chip gira (`q 41`). Con `genera.py` di `4d5ed132`: uscita 0, guscio fatto (`oldgen-esc/`).

Si ferma (niente uscita sbagliata), ma con un messaggio che non spiega il motivo, su chip che prima passavano (netlist
sintetizzate). Voto BASSO.

### 7. BASSO: un banco che usa un tipo del package del chip (senza compilarne un'altra copia) non si costruisce, senza nome `FNX_GUSCIO_FERMO`

- Banco `banco/tb_tipi_pk.sv` (`tipi_pk::p8 a;`) con `chip/tipi.v` del repo.
- Risultato: `rtl: 0 tb_tipi_pk: qa 05`; guscio `%Error: banco/tb_tipi_pk.sv:4:12: Can't find typedef/interface: 'p8'`.
- Con una copia del package compilata prima (`banco/tipi_pk_copy.sv`) il guscio si ferma bene
  (`FNX_GUSCIO_FERMO_package_tipi_pk_also_defined_by_the_bench`).

Già così prima del giro (il guscio di `4d5ed132` non aveva `tipi_pk`), e non è un'uscita sbagliata; ma la domanda
chiede un nome `FNX_GUSCIO_FERMO` nell'errore. Voto BASSO.

### 8. BASSO: `RISULTATI.md` dice che un banco che usa un modulo del chip "non compila e dice quale (`..._of_the_chip_used_outside_the_wrapper`)": con le porte collegate non lo dice

- Banco `banco/tb_md_uses_sub.sv` (istanza `inc8 chk(.a(d), .y(y2));`) con `chip/module_name_clash.v` del repo.
- Risultato con il comando di `run_case.sh`: `%Error-PINNOTFOUND: ... Pin not found: 'a'` e `'y'`, poi "Exiting due to
  2 error(s)", nessun `FNX_GUSCIO_FERMO`. Con `-Wno-PINNOTFOUND` in più compare
  `FNX_GUSCIO_FERMO_module_inc8_...` (MISURATO).

Il guscio non si costruisce (niente uscita sbagliata) e l'errore indica il segnaposto `module inc8 #(parameter
FNX_GUSCIO_PLACEHOLDER = 1) ();`, ma l'affermazione di `RISULTATI.md` vale solo per un'istanza senza porte. Voto BASSO.

### 9. BASSO: numero dei chip del giro 28 scritto in due modi, nessuno giusto

`RISULTATI.md` riga 37: "più 14 nel giro 28"; riga 437: "`prova_vecchio.sh` con i 15 chip del giro 28 in più". Il diff
`4d5ed132..08db5bf8` aggiunge 12 file in `chip/` (`git diff --name-status ... -- chip | wc -l` → 12) e
`prova_vecchio.sh` ha 15 righe `coppia` nuove più 3 chip che devono fermare `genera.py` (18 casi). Voto BASSO.

### Affermazioni di `RISULTATI.md` controllate e giuste

- Tabella della prova a caso: `awk '{print $3}' risultati/fuzz-env-s100-199.txt | sort | uniq -c` → 115 same, 133
  stop, 66 genera_stop, 86 discard (400 righe), come scritto. Dentro i 66: 35 dichiarazioni, 14 `include` in cerchio,
  10 macro finali diverse (4 + 3 + 3), 7 convertitore: come scritto. Dentro i 133: 13 `fz_sub`, 1 guardia, 119 macro
  (120 con la guardia, come nella parentesi): giusto.
- `chip/tipi.v`: il segnaposto del package dopo il modulo non dà PKGNODECL; `tipi-gus` dà la stessa traccia del chip.

## Conteggi

| Voto | Rilievi provati |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 (n. 1) |
| MEDIO | 4 (n. 2, 3, 4, 5) |
| BASSO | 4 (n. 6, 7, 8, 9) |

## Verdetto

**NON PULITO**: 1 ALTO provato (dichiarazione fuori dai moduli sulla stessa riga di una direttiva, chip `q 44`, guscio
`q 41`, `genera.py` uscita 0). I rilievi 2, 3 e 4 sono altre uscite sbagliate in silenzio della stessa famiglia dei
giri 26-28 (lettura di `--dump-defines` e `ifdef` su nomi fatti dalle macro): per la regola di Mirco sul cambio di
metodo, conviene aggiungere a `fuzz_env.py` i pezzi che li scrivono (direttiva e dichiarazione sulla stessa riga,
commento dentro una macro su più righe, macro che chiama una macro con argomenti in un `ifdef`, etichette di fine).
