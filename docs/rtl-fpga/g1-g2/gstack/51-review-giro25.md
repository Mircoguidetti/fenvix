# G1-G2, giro 25: revisione gstack (`review`, full review con `--all-specialists`) — 23/12/2026

**Esito: PULITO** (zero CRITICO e zero ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 2, BASSO 2.

Bersaglio: `git diff fe96b0c3 0f1a5cb3 -- lab/rtl-fpga/g1-g2`, cioè le correzioni del giro 24. Nel checkout c'è
`3561866f`, un merge sopra `0f1a5cb3`: `git diff --stat 0f1a5cb3 HEAD -- lab/rtl-fpga/g1-g2` è vuoto. Ho cambiato solo
questo rapporto nel repository.

Le prove sono in `/home/claude/agw/rev-g25-gstack/`:
- chip in `c/`, banchi in `b/`;
- `corri.sh`, copiato da `/home/claude/agw/dc/corri2.sh` con `R` cambiata e `-j 2`;
- `lr/g1-g2m/`: una copia di `genera.py` con una sola riga cambiata, solo per la prova di R3.

Ho usato Verilator 5.054. Le cartelle `obj-*` sono cancellate alla fine.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO):**
  - i 7 chip di prova nuovi con i loro banchi e file prima, con i comandi di `prova_vecchio.sh` rifatti uno per uno;
  - `chip/macro_header/` (anche con il file prima che toglie la macro) e `chip/serie_header/` (anche con `+define+`);
  - i due controesempi del giro 24 sulla sonda `prima_scala` (`chip/eredita/` e il caso a un solo file `s0.v` del giro
    24);
  - PicoRV32 con `--senza mem_la_*`: `.fnxm` uguale, sonde uguali;
  - i 4 rilievi che la skill ha dato, rifatti da me con Verilator: 2 non reggono, 1 regge (R1), e 1 l'ho cambiato
    (R2, la forma con ` `` `);
  - un package senza `timescale` prima del modulo in cima;
  - `undefineall` in un ramo che non si prende e dentro una macro.
- **NON verificato:**
  - `prova_vecchio.sh` e `rifai_g12.sh` interi non li ho rifatti. `rifai_g12.sh` gira già in `/home/claude/agw/g25r1`:
    quando ho guardato, era al passo `vecchio`, con i 6 passi prima "come atteso". `prova_vecchio.sh` usa
    `-j $(nproc)`.
  - Non ho provato simulatori diversi da Verilator.

## Come ho usato la skill gstack

- Strumento Skill → `gstack` (router) → `review` con `full review --all-specialists`. Il preambolo segnalava un
  aggiornamento di gstack (1.113.1.0 → 1.113.3.0) e la domanda sulla telemetria. Non li ho seguiti: il compito vieta di
  aggiornare e di chiedere.
- La skill `review` è partita **"forked"**: ha restituito solo un elenco JSON con 4 rilievi "important", e non so
  quali specialisti ha fatto girare. Li ho rifatti tutti io con Verilator, uno per uno (sotto), poi ho fatto da me le
  prove della domanda.
- Il revisore esterno non tocca a questo passo: lo lancia chi mi ha chiamato.

| Rilievo della skill | Rifatto da me | Esito |
| --- | --- | --- |
| `ifdef` sul parametro nel ramo prudente (`except NonSeguito`) | `c/f1.v`: chip `q 42`, guscio `q 41` | **regge**, R1 |
| Parametri della macro su due righe con `\` | `c/f2.v`: anche Verilator prende `nome` per una macro vera e non per il parametro (`verilator -E -P +define+VELOCE` → `8'd1`; `+define+nome` → `8'd2`). Con `+define+nome` il guscio si ferma (`FNX_GUSCIO_FERMO_la_macro_nome_e_definita...`); con `+define+VELOCE` chip e guscio danno tutti e due `q 41` | **non regge** |
| `resetall` messo prima di `fnx_eredita_TOP` anche quando il sotto-modulo viene prima del `resetall` del chip | `c/f3/` (sub.sv, poi top.v con `resetall` e `timescale 1ns/10ps`): `genera.py` esce con 0; senza file prima chip e guscio `4065 q e2`, con `banco/prima_eredita.sv` (1ns/1ps) chip e guscio `4065 q e2` | **non regge** (né fermata per sbaglio, né valori diversi) |
| Solo il primo modulo che eredita va in `fnx_eredita_TOP` | `c/f4/` (ca a 10ps, cb a 1fs, poi la cima): `genera.py` esce con 0 (con `fnx_precisione_cs`); chip e guscio `4050 q d3` senza e con il file prima | **non regge** |

## Rilievi

| # | Voto | Dove | Cosa |
| --- | --- | --- | --- |
| R1 | MEDIO | `genera.py` r. 617-626 (ramo `except NonSeguito`) | Il controllo nuovo "`ifdef` sul parametro di una macro = fermata" c'è solo nel ramo principale di `macro_controllate`. Se un `include` non si segue, il ramo prudente controlla il nome del parametro. Con `+define+VELOCE`: chip `q 42`, guscio `q 41`, nessuna fermata |
| R2 | MEDIO | `genera.py` r. 454 (`CONTROLLO`) e r. 583-593 | Un `ifdef` su un nome fatto con il parametro e ` `` ` (`` `ifdef USA_``nome ``) non ferma. Si controlla la macro `USA_`, non quella vera. Con `+define+USA_VELOCE`: chip `q 42`, guscio `q 41`. Il revisore esterno del giro 24 aveva scritto questa forma nel suo R2 ("Lo stesso succede con un nome fatto con ` `` `"): quella parte del rilievo non è chiusa |
| R3 | BASSO | `genera.py` r. 717-728 e r. 833-834, `RISULTATI.md` r. 387-388 | La prova delle macro alla fine "con un file prima" non vede `undefineall`: `verilator -E --dump-defines` tiene le macro dei file prima anche dopo un `undefineall`. Così resta solo la regola scritta a mano, che sbaglia in due forme (`undefineall` in un ramo che non si prende, e `undefineall` dentro una macro). Il banco dà valori diversi senza fermata. `RISULTATI.md` dice "(si vede un `undefineall`)": non è vero |
| R4 | BASSO | `RISULTATI.md` r. 31-33 | Dice che le forme del giro 24 sono "Tutto rifatto da zero da `rifai_g12.sh`". L'ultima corsa scritta in "Rifatto da zero" è quella del giro 22 (`g22r1`). La corsa per questa versione è ancora in corso in `g25r1` |

### R1 (MEDIO): il ramo prudente non ferma l'`ifdef` sul parametro

`c/f1.v` (l'`include` sta in un ramo che non si prende, ed è la forma comune `ifdef FORMAL / include`; il file non
c'è, quindi `trova` lancia `NonSeguito` e si va nel ramo prudente):

```
`ifdef MAI_DEFINITA
`include "non_esiste.vh"
`endif
`define OPZ(nome, si, no) `ifdef nome si `else no `endif
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + `OPZ(VELOCE, 8'd2, 8'd1);
endmodule
```

```
$ ./corri.sh f1 pa c/f1.v b/tb_pa.sv
genera f1: uscita 0 ... uguali in 6 prove ...
rtl: 0 tb_pa: 5 cicli, q 41
gus: 0 guscio pa: 5 Vcycle tb_pa: 5 cicli, q 41
resoconto: "macro controllate dal chip con `ifdef, il guscio si ferma se il banco le cambia: MAI_DEFINITA, nome"
$ NOGEN=1 SUF=-def VLX="+define+VELOCE" ./corri.sh f1 pa c/f1.v b/tb_pa.sv
rtl: 0 tb_pa: 5 cicli, q 42
gus: 0 guscio pa: 5 Vcycle tb_pa: 5 cicli, q 41
```

Nel log del guscio l'unico avviso è `TIMESCALEMOD`, lo stesso che c'è nel chip. La causa: il ramo prudente (r. 617-626)
fa `CONTROLLO.finditer(t)` su tutto il file, corpi dei `define` compresi, senza guardare i parametri. Senza l'`include`
(`chip/macro_parametro.v`) `genera.py` si ferma come dice `RISULTATI.md` (provato: uscita 1, "un `ifdef sul parametro nome
della macro OPZ"). MEDIO come R2 del giro 24, perché è lo stesso errore.

### R2 (MEDIO): `ifdef` su un nome fatto con ` `` `

`c/f5.v`: `` `define OPZ(nome, si, no) `ifdef USA_``nome si `else no `endif `` e `` `OPZ(VELOCE, 8'd2, 8'd1) ``.
Verilator prova `USA_VELOCE`: `verilator -E -P +define+USA_VELOCE c/f5.v` → `8'd2`; senza → `8'd1`.

```
$ ./corri.sh f5 pa c/f5.v b/tb_pa.sv
genera f5: uscita 0 ...      resoconto: "... il guscio si ferma se il banco le cambia: USA_"
rtl: 0 tb_pa: 5 cicli, q 41      gus: 0 ... 5 cicli, q 41
$ NOGEN=1 SUF=-def VLX="+define+USA_VELOCE" ./corri.sh f5 pa c/f5.v b/tb_pa.sv
rtl: 0 tb_pa: 5 cicli, q 42
gus: 0 guscio pa: 5 Vcycle tb_pa: 5 cicli, q 41
```

La causa: `CONTROLLO` prende solo `USA_` (il nome si ferma a ` `` `). `USA_` non è un parametro, quindi non scatta la
fermata. `RISULTATI.md` r. 344-347 dà la forma "`ifdef` sul parametro di una macro" come chiusa con una fermata.

**Come si sistema (non provato):** fermarsi quando, nel corpo di un `define` con parametri, il nome dopo
`ifdef`/`ifndef`/`elsif` è seguito da ` `` ` o contiene un parametro. Lo stesso controllo va messo anche nel ramo
prudente (R1).

### R3 (BASSO): la prova delle macro con un file prima non vede `undefineall`

**1. Verilator `-E --dump-defines` non mostra l'effetto di `undefineall` sulle macro dei file prima.**

```
$ verilator -E -P --timing -Wno-fatal --dump-defines c/sonda_prima.sv chip/undefineall_coda.v | grep FNX_SONDA
`define FNX_SONDA_PRIMA 1                     # il chip finisce con `undefineall, ma la macro c'è ancora
$ (file a.sv: `define AAA 1; b.sv: `undefineall; e.sv: `ifdef AAA SI `else NO `endif)
$ verilator -E -P a.sv b.sv e.sv                         -> NO        (la macro è tolta)
$ verilator -E -P --dump-defines a.sv b.sv e.sv | grep AAA -> `define AAA 1
```

**2. La prova non serve a niente per `undefineall`.** Ho tolto da una copia di `genera.py` (`lr/g1-g2m/`) solo la riga
che ripete `undefineall` (r. 833: `if tutte_tolte:` → `if False:`). Con `chip/undefineall_coda.v` quella copia esce
con 0, scrive "uguali in 6 prove", e nel guscio non c'è `undefineall`. La prova "macro alla fine, con un file prima"
non si accorge di niente.

**3. Quindi resta solo la regola a mano (`tutte_tolte`), che sbaglia in due forme.** Banco `b/tb_lungo.sv` (20 cicli se
vede `TB_LUNGO`, se no 5) con `banco/prima_undefineall.sv` (`` `define TB_LUNGO ``) compilato prima:

- `c/ux.v`: `` `ifdef MAI_X `undefineall `endif `` in fondo. Il chip non lo esegue, il guscio ha `undefineall` in fondo
  lo stesso.
  ```
  rtl: 0 tb_pa: 20 cicli, q 53
  gus: 0 guscio pa: 5 Vcycle tb_pa: 5 cicli, q 44
  ```
- `c/um.v`: `` `define PULISCI `undefineall `` e `` `PULISCI `` in fondo. Il corpo del `define` si salta, quindi
  `tutte_tolte` resta falso e il guscio non lo ripete.
  ```
  rtl: 0 tb_pa: 5 cicli, q 44
  gus: 0 guscio pa: 20 Vcycle tb_pa: 20 cicli, q 53
  ```

In tutti e due i casi `genera.py` esce con 0, senza avvisi. BASSO come R3 esterno del giro 24 (stessa forma, ma qui è
ancora più rara). La frase di `RISULTATI.md` r. 387-388 ("si vede un `undefineall`") non è vera.

**Come si sistema (non provato):** cercare `undefineall` nel testo di `verilator -E` (senza `-P`), che lo scrive
quando lo esegue (`V3PreProc.cpp` r. 316-317, `insertUnreadback` con `-E` e `--dump-defines`), invece di cercarlo nel
sorgente. Oppure cambiare la prova "con un file prima": un `ifdef FNX_SONDA_PRIMA` in un file dopo, letto nel testo
`-E -P`.

### R4 (BASSO): "Tutto rifatto da zero" non vale ancora per questa versione

`RISULTATI.md` r. 31-33 mette fra le cose rifatte da `rifai_g12.sh` anche le forme del giro 24. Ma la sezione "Rifatto
da zero" (r. 646 e seguenti) scrive come ultima corsa quella del giro 22, in `/home/claude/agw/g22r1`. La corsa per
`0f1a5cb3` è in corso in `/home/claude/agw/g25r1`: quando ho guardato, `risultato.txt` aveva 6 passi "come atteso" ed
era al passo `vecchio`. Si chiude scrivendo la corsa quando finisce.

## Confermati (provati, reggono)

| Prova | Risultato |
| --- | --- |
| R1 gstack del giro 24 (ALTO), `chip/eredita/` + `tb_eredita.sv` | senza file prima chip e guscio `4065 q e2`; con `prima_eredita.sv` chip e guscio `4049 q d2` |
| R1 del giro 24, il caso a un solo file (`s0.v`, file prima `timescale 1ns/100fs`) | prima del giro 24: chip 4050, guscio 4049. Ora chip e guscio `4049 q d2` senza file prima e `4050 q d3` con il file prima; in testa c'è `fnx_eredita_cs` |
| R2 gstack del giro 24 (MEDIO), `chip/macro_header/` con il banco prima | chip e guscio `5 cicli, q 51`; con `prima_macro_header_tolta.sv` chip `q 52` e guscio fermato con `FNX_GUSCIO_FERMO_la_guardia_CFG_MH_VH_e_definita_ma_la_macro_MH_VELOCE_non_e_definita` |
| R3 gstack del giro 24 (BASSO), `serie_header` con `-I` | chip e guscio `q 41`; con `+define+PASSO=8'h05` chip `q 45`, guscio fermato con `..._PASSO_e_definita...` |
| R1 esterno del giro 24, `chip/undefineall.v` | senza define chip e guscio `q 41`; con `+define+VELOCE` chip `q 42`, guscio fermato con `..._VELOCE_e_definita...` |
| R2 esterno del giro 24, `chip/macro_parametro.v` | `genera.py` esce con 1: "un `ifdef sul parametro nome della macro OPZ" (ma vedi R1 e R2) |
| R3 esterno del giro 24, `chip/undefineall_coda.v` | chip e guscio `5 cicli, q 44`, senza e con `prima_undefineall.sv` (ma vedi R3) |
| R4 esterno del giro 24, `chip/resetall_spinta.v` | chip e guscio `5 cicli, q 40`, senza e con `prima_spinta.sv` |
| R5 esterno del giro 24, `chip/verilator_timing.v` | chip e guscio `q 42`; nel guscio c'è `ifndef VERILATOR_TIMING` con `FNX_GUSCIO_FERMO_..._non_e_definita_nel_banco_ma_il_guscio_e_fatto_con` |
| R6 esterno del giro 24 (testo sulle cartelle degli include) | la frase vecchia di r. 338 non c'è più; il commento di `trova` è corretto |
| Package senza `timescale` (con `timeunit` dentro) prima della cima (`c/pk/`) | `fnx_eredita_cs` in testa; chip e guscio `4065 q e2` senza file prima, `4049 q d2` con `prima_eredita.sv` |
| Rilievi della skill su `\` nei parametri, ordine di `resetall`, due moduli che ereditano | non reggono (tabella sopra) |
| PicoRV32 (`--senza mem_la_*`, `--F 1`) | uscita 0, "uguali in 6 prove", `.fnxm` `924658ef9f28...` come prima, 15 macro controllate; nel guscio non ci sono né `fnx_eredita` né `resetall` |
| Un sotto-modulo che lascia un ingresso scollegato prende un `unconnected_drive pull1` del file prima (`c/u1/`) | chip `q 40` senza file prima e `q 41` con il file prima, ma il convertitore si ferma sempre ("rete en ... senza assegnamento"): una fermata, non valori diversi |
| `coppia` in `prova_vecchio.sh` passa ora le opzioni anche alla costruzione del guscio | le chiamate di prima con opzioni (`separati` con `-I`, `serie_header_def`) restano giuste: `serie_header_def` costruisce di nuovo il guscio a parte con il solo `+define+` |

## Aperti

- R1 e R2: tutte e due vengono dal fatto che le prove dentro il corpo di un `define` si leggono con le espressioni
  regolari. Il giro 24 aveva già trovato una forma (il parametro). Qui ne trovo altre due: il ramo prudente e ` `` `.
  Restano altre forme che non ho costruito: un `define` che a sua volta scrive un `define`, o `ifdef` in un `define`
  dentro un `define`. Se si vuole chiudere la classe intera, si può fermare ogni `define` con parametri che ha dentro un
  `ifdef`/`ifndef`/`elsif`, invece di inseguire le forme una per una.
- R3: lo stesso controllo a mano manca per un `undef` dentro una macro (`` `define T `undef X ``). Non l'ho provato:
  la causa è la stessa (il corpo del `define` si salta), ma è un caso del giro 22, non di questo diff.
