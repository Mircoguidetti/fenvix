# G1-G2, giro 28: revisione gstack (`review`, full review con `--all-specialists`) — 23/12/2026

**Esito: PULITO** (0 CRITICO, 0 ALTO provati). Rilievi provati: CRITICO 0, ALTO 0, MEDIO 2, BASSO 2.

Tutti i casi dei rapporti 55 e 56 (giro 27) ora reggono: rifatti uno per uno con i chip originali dei revisori, danno
le stesse righe del chip o fermano il guscio. Restano 2 MEDI, tutti e due "chip e guscio danno valori diversi senza
fermarsi", e uno dei due (R1) è una **regressione** di questo diff: la funzione nuova `_last_dump` taglia l'elenco
delle macro nel posto sbagliato quando una macro su più righe ha una riga che comincia con `` `define ``. Con
`9ff1648a` il guscio dava le righe del chip.

Bersaglio: `git diff 9ff1648a 4d5ed132 -- lab/rtl-fpga/g1-g2` (le correzioni del giro 27). Nel checkout c'è
`03241b12`, un merge sopra `4d5ed132`; `git diff 4d5ed132 HEAD -- lab/rtl-fpga/g1-g2` è vuoto. Nel repository ho
cambiato solo questo rapporto.

Le prove sono in `/home/claude/agw/rev-g28-gstack/`:
- `corri.sh`: copia di `/home/claude/agw/dc/corri2.sh` con `R=/home/claude/agw/rev-g28-gstack/r` e `-j 2`;
- `vecchio/` e `corri_v.sh`: `git archive 9ff1648a lab/rtl-fpga docs/rtl-fpga/contratti`, per vedere come andava la
  versione di prima (risultati in `rv/`);
- `c/`: i miei chip e banchi (`ml2.v`, `tb_an.sv`, `ml_define.v`, `def_after.v`, `pick2.v`, `prima_fast.sv`), e le
  copie dei casi dei revisori del giro 27 (`c/g27g/` da `rev-g27-gstack/c`, `c/g27e/` e `c/g27eb/` da
  `rev-g27-est/c` e `/b`);
- `lotto.sh` … `lotto4.sh` con le loro uscite `lotto*.out`; `m/`: le misure di `--dump-defines`;
- `cand.jsonl`: i due rilievi passati al controllo `gstack-review-precision gate`.

Verilator 5.054. Le cartelle `obj-*` sono cancellate. Non ho toccato `/home/claude/agw/g28r1` (`rifai_g12.sh`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, Verilator 5.054):**
  - i 12 chip nuovi del giro 27 in `lab/rtl-fpga/g1-g2/chip/`, con i banchi e i define di `prova_vecchio.sh`: 21 prove,
    tutte danno quello che `prova_vecchio.sh` si aspetta (tabella "Confermati");
  - i 14 casi originali dei rapporti 55 (R1-R6) e 56 (M1-M4, B1-B3), con i chip dei revisori: tutti reggono ora;
  - 4 casi nuovi miei (sotto), ognuno con la versione nuova e con `9ff1648a`;
  - come Verilator 5.054 stampa `--dump-defines` con più file e con `` `undefineall ``: un elenco ordinato dopo ogni
    file, e le macro di Verilator (`SV_COV_*`, `verilator3`...) ci sono sempre, anche dopo un `` `undefineall ``
    (`m/f1.v`, `m/f2.v`, `m/f3.v`); una macro su più righe è stampata con le sue righe così come sono, anche una riga
    che comincia con `` `define `` (`m/s1.v`);
  - un banco costruito senza `-Wno-fatal -Wno-lint` con un file prima che definisce `PASSO`: il chip
    `chip/redefined_at_end.v` non si costruisce (`REDEFMACRO`), il guscio sì e dà `q 41`. La riga nuova
    `lint_off REDEFMACRO` del guscio quindi non ferma un banco più severo;
  - `prova_vecchio.sh`: ho letto il diff; aggiunge solo casi nuovi, non toglie e non allarga nessun controllo
    (`gstack-gate-diff`: nessuna modifica a un controllo in `lab/rtl-fpga/g1-g2`).
- **NON verificato:**
  - `prova_vecchio.sh` e `rifai_g12.sh` interi: non li ho fatti girare (in `g28r1` gira `rifai_g12.sh`; quando ho letto
    `g28r1.out`, alle 23:18 UTC, c'erano 6 passi "come atteso: si": nomi, nomi-rotto, largo, largo-piu, segno, x);
  - PicoRV32 con `genera.py` e i tempi DICHIARATI in `RISULTATI.md` (3m01s, 33m15s): non rifatti;
  - simulatori diversi da Verilator;
  - un `-U` sulla riga di comando.

## Come ho usato la skill gstack

- Strumento Skill → `gstack` (router) → skill `review` (letta da `~/.claude/skills/gstack/review/SKILL.md` e dalle
  sezioni `full-workflow.md`, `review-army.md`, `edge-case-audit.md`), modalità full review con `--all-specialists`.
  Il preambolo segnalava un aggiornamento di gstack (1.113.1.0 → 1.113.3.0) e la domanda sulla telemetria: non li ho
  seguiti, il compito non chiede di aggiornare e non posso chiedere a Mirko (deciso da Claude, da rivedere).
- `gstack-review-precision select --all-specialists` ha scelto 10 specialisti (security, data-migration, api-contract,
  design, performance, state-machines, testing, maintainability, simplification, cross-cutting). In questa sessione
  **non c'è lo strumento Agent**, quindi non ho potuto lanciarli come istanze separate: ho applicato io i loro elenchi
  uno dopo l'altro, nello stesso contesto (sotto, "Specialisti"). Anche l'edge-case audit l'ho fatto io, non con una
  istanza separata. Codex non è installato (`CODEX_MODE: not_installed`); il revisore esterno non tocca a questo passo,
  lo lancia chi mi ha chiamato.
- Scan del diff: `gstack-gate-diff 9ff1648a` non trova modifiche a controlli in `lab/rtl-fpga/g1-g2` (le 8 che
  elenca sono in altre cartelle, venute dai merge); `gstack-banned-terms`: nessun elenco nel repository.
- I due MEDI (per gstack sono "CRITICAL": difetto di comportamento provato) sono passati da
  `gstack-review-precision gate` (`cand.jsonl`): tutti e due tenuti, "blocking: yes", fiducia 9/10.
- Ai punti di approvazione della skill (Fix-First, AskUserQuestion) non correggo niente: il compito vieta di
  cambiare file oltre al rapporto (deciso da Claude, da rivedere).

## Rilievi

| # | Voto | Dove (`genera.py` a `4d5ed132`) | Caso (in `/home/claude/agw/rev-g28-gstack/`) | Chip | Guscio |
| --- | --- | --- | --- | --- | --- |
| R1 | MEDIO (regressione) | r. 766-776 (`_last_dump`) | `c/ml2.v` + `c/tb_an.sv`, niente define, niente file prima | `5 cicli, q 44` | `20 cicli, q 53`, senza fermata (con `9ff1648a`: `5 cicli, q 44`) |
| R2 | MEDIO | r. 829-839 e 854-860 (`_measured_macros`, misura con un file prima) | `c/def_after.v` + `banco/tb_undef_last_file.sv`, file prima `banco/prima_undefineall.sv` | `5 cicli, q 44` | `20 cicli, q 53`, senza fermata (uguale con `9ff1648a`) |
| R3 | BASSO (regressione) | r. 823-824 e 842-863 (sonda dopo il chip) | `c/pick2.v` + `banco/tb_macro_name.sv`, file prima `c/prima_fast.sv` | `q 41` | non compila: `FNX_GUSCIO_FERMO_la_macro_TB_FAST_e_definita...` (con `9ff1648a`: `q 41`) |
| R4 | BASSO | `RISULTATI.md` r. 33-38 e riga 27 della tabella Revisioni | — | — | — |

### R1 (MEDIO, regressione): `_last_dump` taglia l'elenco dentro una macro su più righe

`_last_dump` (nuova in questo diff) prende l'ultimo elenco di `--dump-defines` e decide dove comincia con questa
regola (r. 772-774):
```
for m in re.finditer(rf'^`define[ \t]+({NOME_MACRO})', text, re.M):
    if prev is not None and m.group(1) < prev:
        starts.append(m.start())
```
Ma una riga che comincia con `` `define `` può anche essere la **seconda riga di una macro su più righe**. Verilator la
stampa così com'è (MISURATO, `m/s1.v`):
```
`define A_UNO 8'd1
`define SETUP \
`define AAA 1
`define SV_COV_ASSERTION 20
```
Se il nome della seconda riga (`AAA`) viene prima, nell'ordine, del nome della macro (`SETUP`), `_last_dump` crede che
lì cominci un elenco nuovo e butta tutto quello che c'è prima: le macro con un nome che viene prima di `SETUP`, e
`SETUP` stessa.

Prova, `c/ml2.v`:
```
`define A_N 5
`define CFG_DEFAULTS \
`define BUS_W 8
module pa(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= d + 8'd1;
endmodule
```
Banco `c/tb_an.sv` = `banco/tb_undef_last_file.sv` con `A_N` al posto di `TB_N` (`` `ifdef A_N `` N = `` `A_N ``,
altrimenti 20), compilato dopo il chip.

| Comando | Chip | Guscio |
| --- | --- | --- |
| `./corri.sh ml2 pa c/ml2.v c/tb_an.sv` (versione nuova) | `5 cicli, q 44` | `20 cicli, q 53`, `genera.py` esce 0, il guscio compila e gira |
| `./corri_v.sh ml2 pa c/ml2.v c/tb_an.sv` (`9ff1648a`) | `5 cicli, q 44` | `5 cicli, q 44` |

Nel guscio nuovo (`r/gen-ml2/guscio_pa.sv`) dopo il modulo c'è solo `` `define BUS_W 8 ``: `A_N` e `CFG_DEFAULTS` non ci
sono (`grep -c A_N` dà 0). Nel guscio di `9ff1648a` (`rv/gen-ml2/guscio_pa.sv`, r. 39-41) ci sono tutte e tre. Il
controllo `controlla_stato` non lo vede perché passa anche lui da `_last_dump` (r. 738): l'elenco del chip, tagliato,
e quello del guscio sono uguali.

Stessa causa, dalla parte sicura: `c/ml_define.v` (`` `define TB_N 5 ``, `` `define SETUP \ `` / `` `define AAA 1 ``)
con `banco/tb_undef_last_file.sv` ferma `genera.py` ("macro diverse alla fine del chip e del guscio
(`define FNX_SONDA_PRIMA 1, con un file prima)"), mentre con `9ff1648a` chip e guscio danno `5 cicli, q 44`.

Voto MEDIO e non ALTO: serve una macro su più righe con una riga che comincia proprio con `` `define `` (una riga
rientrata con spazi non conta: MISURATO con `m/s2.v`, la riga resta con gli spazi davanti e la regex vuole
`` `define `` a inizio riga) e un banco dopo che prova con `` `ifdef `` una macro del chip con un nome che viene prima
(se la usa come `` `A_N `` il banco non si costruisce). È la stessa gravità dei MEDI del giro 27 (forma rara, valore
diverso senza fermata), ma è una regressione: va corretta prima di chiudere. Si corregge non contando come inizio di
elenco una riga che segue una riga finita con `\` (oppure, più semplice, cominciando l'elenco nuovo solo dove torna
la prima macro di Verilator, `` `define SV_COV_ASSERTION ``, dopo la riga di `verilator3`).

### R2 (MEDIO): una macro del banco che fa definire al chip una macro nuova per i file dopo non si misura

La sonda del giro 27 (r. 823-824, 842-850) prova dopo il chip solo le macro che il chip lascia **senza** macro del
banco (`final`, dall'elenco di base). Se una macro del banco, in un file prima, fa sì che il chip **definisca** una
macro in più, quella macro non è nella sonda; un `` `define `` non lascia testo in `verilator -E -P`; quindi il testo
non cambia e il nome non si trova. La regola scritta a mano non vede il nome se è scritto in una delle forme del giro
26 (qui `` `ifdef `SCELTA `` dentro un `define`).

Prova, `c/def_after.v`:
```
`define SCELTA TB_LUNGO
`define FORSE `ifdef `SCELTA `define TB_N 5 \
`endif
`FORSE
module pa(...); ... endmodule
```

| Comando | Chip | Guscio |
| --- | --- | --- |
| `./corri.sh da pa c/def_after.v banco/tb_undef_last_file.sv` | `20 cicli, q 53` | `20 cicli, q 53` |
| lo stesso con `PRIMA=banco/prima_undefineall.sv` (`` `define TB_LUNGO ``) | `5 cicli, q 44` | `20 cicli, q 53`, compila e gira |
| `9ff1648a`, con lo stesso file prima | `5 cicli, q 44` | `20 cicli, q 53` |

Non è una regressione, ma è il caso "una macro del banco che cambia solo quello che il chip lascia ai file dopo" che
`RISULTATI.md` (r. 370-373, punto (1) del giro 27) dà per chiuso: è chiuso per una macro che il chip **toglie**
(`chip/state_after_chip.v`, rifatto: fermato), non per una che il chip **aggiunge**. Effetto in più visto nel guscio
(`r/gen-da/guscio_pa.sv`, r. 44): `TB_LUNGO` è finito fra i controlli con la sentinella (un `-D` cambia l'elenco delle
macro), e quelle righe fanno `` `undef TB_LUNGO `` dentro il modulo del guscio, cioè tolgono la macro del banco, che il
chip invece lascia. Con un `+define+TB_LUNGO` il guscio si ferma (`changed()` guarda anche l'elenco delle macro).

Voto MEDIO, come M4 del giro 27 (stessa famiglia, forma rara). Si corregge confrontando nella misura con il file prima
anche l'ultimo elenco di `--dump-defines` (come fa già `changed()` per i `-D`), non solo il testo con la sonda.

### R3 (BASSO, regressione): la sonda ferma un chip normale

La sonda espande dopo il chip ogni macro che il chip lascia. Se il corpo di una macro ha un `` `ifdef `` su una macro
del banco, l'espansione cambia con quella macro anche quando il chip non usa mai la macro: allora il nome si trova e il
guscio si ferma. Ma il banco dopo, che espande la macro, vede la stessa cosa con il chip e con il guscio (il guscio
ripete il corpo così com'è), quindi non c'è niente da fermare.

Prova, `c/pick2.v`: `` `define SEL TB_FAST ``, `` `define PICK `ifdef `SEL 8'd2 `else 8'd1 `endif ``, `PICK` mai
usata nel chip. File prima `c/prima_fast.sv` (`` `define TB_FAST ``), banco `banco/tb_macro_name.sv`.

| Versione | Chip | Guscio |
| --- | --- | --- |
| nuova, senza file prima | `q 41` | `q 41` |
| nuova, con il file prima | `q 41` | non compila: `FNX_GUSCIO_FERMO_la_macro_TB_FAST_e_definita_nel_banco_ma_il_guscio_e_fatto_senza` |
| `9ff1648a`, con il file prima | `q 41` | `q 41` |

Con `` `ifdef TB_FAST `` scritto direttamente (`c/pick.v`) si fermano tutte e due le versioni (la regola a mano lo
vedeva già), quindi la regressione è solo nelle forme che la regola a mano non vede. Dalla parte sicura: voto BASSO.

### R4 (BASSO): "Tutto rifatto da zero" anche per i chip del giro 27

`RISULTATI.md` r. 33-38 dice che i chip dei giri 26 e 27 "danno le righe del chip o fermano il guscio. Tutto rifatto da
zero da `rifai_g12.sh` (sezione "Rifatto da zero")", e la riga 27 della tabella Revisioni dice "(corsa nuova sotto)".
Ma nella sezione "Rifatto da zero" l'ultima corsa è ancora quella del giro 22 (`/home/claude/agw/g22r1`); `grep` di
`g23r1`…`g28r1` in `RISULTATI.md` non trova niente, e `grep -c "three_names\|guard_other_header"
risultati/risultato-rifai.txt` dà 0. La corsa gira ora in `g28r1` (6 passi finiti alle 23:18 UTC). È lo stesso punto
di B4 del giro 27: va scritta quando finisce, o la frase va tolta fino ad allora.

## Confermati (provati, reggono)

Chip nuovi del giro 27 (banchi e define come in `prova_vecchio.sh`; le prove senza file prima dei chip con header le
ho rifatte passando `-I` anche a Verilator, `lotto2.out` e `lotto3.out`):

| Chip | Senza niente: chip / guscio | Con il define o il file prima: chip / guscio |
| --- | --- | --- |
| `chip/guard_other_header/` | `q 41` / `q 41` | `banco/before_guard_other_header.sv`: `q 42` / fermato `..._la_macro_A_VH_e_definita...` |
| `chip/guard_tested_next_line/` | `q 41` / `q 41` | `banco/before_guard_tested_next_line.sv`: `q 42` / fermato `..._la_macro_CFG_VH_e_definita...` |
| `chip/three_names.v` | `q 41` / `q 41` | `+define+NA +define+NB`: `q 42` / fermato `..._la_macro_NA_e_definita...` |
| `chip/pasted_name.v` | `q 41` / `q 41` | `+define+VELOCE`: `q 42` / fermato `..._la_macro_VELOCE_e_definita...` |
| `chip/line_macro.v` | `q 41` / `q 41` | — |
| `chip/protect_comment/` | — | `banco/prima_undefineall.sv`: `5 cicli, q 44` / `5 cicli, q 44` |
| `chip/undef_last_file/` | `20 cicli, q 57` / `20 cicli, q 57` | — |
| `chip/redefined_at_end.v` | `q 41` / `q 41` | `+define+PASSO=8'd2`: `q 42` / fermato `..._macro_PASSO_overridden_by_a_command_line_define` |
| `chip/state_after_chip.v` | `5 cicli, q 44` / `5 cicli, q 44` | `banco/prima_undefineall.sv`: `20 cicli, q 53` / fermato `..._la_macro_TB_LUNGO_e_definita...` |
| `chip/two_files_redefine/` | `q 43` / `q 43` | — |
| `chip/verilator_macro.v` | `q 41` / `q 41` | `+define+SV_COV_OK=2`: `q 42` / fermato `..._macro_SV_COV_OK_overridden...` |
| `chip/define_value_at_end.v` | `5 cicli, q 44` / `5 cicli, q 44` | `+define+SEL=VERILATOR`: `20 cicli, q 53` / fermato `..._macro_SEL_overridden...` |

Casi originali dei rapporti del giro 27, con i chip dei revisori (`lotto.out`, `lotto3.out`):

| Rilievo | Prima (dal rapporto) | Ora |
| --- | --- | --- |
| 55-R1 (`r5/`, file prima con `a.vh`) | chip `q 42`, guscio `q 41` | chip `q 42`, guscio fermato `..._la_macro_A_VH_e_definita...` |
| 55-R2 (`r1/n3g.v`, `+define+NA +define+NB`) | chip `q 42`, guscio `q 41` | senza define `q 41`/`q 41`; con: chip `q 42`, guscio fermato `..._NA_...` |
| 55-R3 (`r4/pa.v`, `+define+VELOCE`) | chip `q 42`, guscio `q 41` | chip `q 42`, guscio fermato `..._VELOCE_...` |
| 55-R4 (`r6/`, file prima con `cfg.vh`) | chip `q 42`, guscio `q 41` | chip `q 42`, guscio fermato `..._CFG_VH_...` |
| 55-R5 (`r3/li.v`, `r3/af.v`) | guscio fermato sempre | chip `q 41`, guscio `q 41` (tutti e due) |
| 55-R6 (`r2/pa.v`, file prima `prima_u.sv`) | chip `5 cicli`, guscio `20 cicli` | chip `5 cicli, q 44`, guscio `5 cicli, q 44` |
| 56-M1 (`tolta/`) | chip `20 cicli, q 57`, guscio `5 cicli, q 48` | `20 cicli, q 57` / `20 cicli, q 57` |
| 56-M2 (`ridefinita.v`, `+define+PASSO=8'd2`) | chip `q 42`, guscio `q 41` | chip `q 42`, guscio fermato `..._macro_PASSO_overridden...` |
| 56-M3 (`incolla.v`, `+define+VELOCE`) | chip `q 42`, guscio `q 41` | chip `q 42`, guscio fermato `..._VELOCE_...` |
| 56-M4 (`coda_macro.v`, file prima `prima_lungo.sv`) | chip `20 cicli, q 53`, guscio `5 cicli, q 44` | chip `20 cicli, q 53`, guscio fermato `..._TB_LUNGO_...` |
| 56-B1 (`due/`) | `genera.py` fermato | `q 43` / `q 43` |
| 56-B2 (`riga.v`) | guscio fermato sempre | `q 41` / `q 41` |
| 56-B3 (`cov.v`, `+define+SV_COV_OK=2`) | chip `q 42`, guscio `q 41` | chip `q 42`, guscio fermato `..._macro_SV_COV_OK_overridden...` |

Altre cose provate senza rilievi:
- `--dump-defines` con un `` `undefineall `` nel secondo file (`m/f3.v`): l'ultimo elenco ha ancora le macro di
  Verilator, quindi `_last_dump` lo trova; fuori dal caso di R1 la regola regge, perché ogni elenco finisce con un nome
  che viene dopo `verilator3` o uguale, e comincia con uno che viene prima di `SV_COV_ASSERTION` o uguale.
- La riga `` `define n FNX_PROBE_SENTINEL `` del guscio con un banco severo (senza `-Wno-fatal`): vedi sopra, non ferma
  il guscio.
- Il ciclo nuovo di `_measured_macros` (`while True`) finisce sempre: a ogni giro `found` cresce o si esce.

## Specialisti (fatti da me, uno dopo l'altro, senza istanze separate)

| Specialista | Risultato |
| --- | --- |
| security | niente: `subprocess.run` con elenchi, senza shell; file temporanei in `mkdtemp`/`TemporaryDirectory`, uno per thread |
| performance | nessun difetto: ora si misurano anche tutti i nomi del testo del chip (3 corse di `verilator -E` per nome); il tempo su PicoRV32 (3m01s) è DICHIARATO, non rifatto |
| testing | nessun difetto: `prova_vecchio.sh` aggiunge 21 controlli e non ne toglie; nota: `stopped three_names_def ... FNX_GUSCIO_FERMO_la_macro_N` accetta qualsiasi nome che comincia con N (va bene NA, NB o NC) |
| maintainability (solo consigli) | `_espanse` calcola ancora il secondo valore (`provate_piu`) che nessuno usa più, e `_guardia_del_file` ha ancora il parametro `provate_piu`; la docstring di `_override_checks` parla solo delle macro "che un `-D` cambia", ma dal giro 27 vale per tutte quelle che il chip lascia (lo dice il commento a r. 1111) |
| state-machines | il ciclo di `_measured_macros` finisce (vedi sopra) |
| api-contract | le funzioni cambiate sono interne; l'unico chiamante (`direttive_da_verilog`) è aggiornato |
| data-migration, design | non si applicano |
| simplification (solo consigli) | niente da aggiungere ai consigli di maintainability |
| cross-cutting | R1: la stessa funzione `_last_dump` è usata sia per fare il guscio sia per controllarlo, quindi il controllo non vede il suo errore |

## Aperti

- R1 è da correggere prima di chiudere G1-G2 (regressione). R2 e R3 sono della famiglia "macro" dei giri 21-27: per
  R2 la misura con il file prima dovrebbe guardare anche le macro che il chip lascia, come già fa per i `-D`.
- `rifai_g12.sh` in `g28r1` non era finito (R4).

## Pre-Landing Review (formato gstack)

`Pre-Landing Review: 4 issues (2 critical, 2 informational)` — i 2 "critical" di gstack sono R1 e R2 (difetti di
comportamento provati), che nella scala del progetto sono MEDI; R3 e R4 sono BASSI.
- [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/g1-g2/genera.py:773` — R1
- [CRITICAL] (confidence: 9/10) `lab/rtl-fpga/g1-g2/genera.py:832` — R2
- [INFORMATIONAL] (confidence: 9/10) `lab/rtl-fpga/g1-g2/genera.py:823` — R3
- [INFORMATIONAL] (confidence: 9/10) `lab/rtl-fpga/g1-g2/RISULTATI.md:38` — R4

Gate edits: none detected in `lab/rtl-fpga/g1-g2` (8 listed in the whole repository diff, 8 read, all outside this
folder; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: cpp).
INCOMPLETE per gstack: specialisti ed edge-case audit fatti senza istanze separate (manca lo strumento Agent), Codex
non installato.
