# G1, giro 30: revisione gstack (`review`, full, `--all-specialists`)

## Cosa ha verificato / cosa NON ha verificato

- Verificato (MISURATO, Verilator 5.054, `run_case.sh` del giro 29): i due difetti qui sotto, ognuno con chip, banco e
  uscite salvati in `/home/claude/agw/rev30-gstack/`; che tutti e due nascono dal giro 29 (stesso chip e banco con
  `genera.py` del commit `4a890fbe`, estratto in `/home/claude/agw/rev30-gstack/old/`); il caso `clock_glitch` del
  giro 29 con il banco del commit (chip `tb_ac2: end q 02`, guscio fermato mentre gira); i conti della tabella della
  prova a caso del giro 29 (`awk '{print $3}' risultati/fuzz-env-s200-299.txt | sort | uniq -c`: 114 discard, 81
  genera_stop, 99 same, 105 stop, 1 stop_run, come scritto); la corsa di PicoRV32 del giro 29
  (`/home/claude/agw/pico29/prova_pico.txt`: `esito: 0`, `.fnxm` 924658ef…, le 15 macro); una prova a caso nuova
  `fuzz_env.py` semi 300:319 (risultato in fondo).
- NON verificato: non ho rifatto `prova_vecchio.sh` né `rifai_g12.sh` (gira un'altra corsa, `g30r1`); il numero "13
  chip del giro 29 (21 casi)" di RISULTATI.md non l'ho ricostruito (non so come è contato: non lo segno come errore).

## Skill e modo

- Skill gstack: router `gstack` → `review` (`~/.claude/skills/gstack/review/SKILL.md`), modo full con
  `--all-specialists`, letti `sections/full-workflow.md` e `sections/review-army.md`.
- Specialisti: questo revisore è un sotto-agente senza lo strumento Agent, quindi gli specialisti della skill
  (testing, reliability, state-machines, cross-cutting, api-contract, security, maintainability, performance,
  data-migration, simplification) non sono partiti come agenti separati: le loro domande le ho fatte io, sul codice e
  con le prove qui sotto. Lo scrivo come limite di questo giro.
- Voce esterna della skill (passo 4.8): `gstack-codex-probe preflight` → `CODEX_MODE: not_installed`. Il revisore
  esterno indipendente (un'altra istanza di Claude, regola del CLAUDE.md) non è questo: lo lancia chi coordina.
- Gate scan, coda delle versioni, bot di revisione: non si applicano (nessuna PR, nessun file di test toccato fuori da
  `lab/`).

## Cosa ho controllato

1. Il diff del giro (`git diff 4a890fbe 4275c730 -- lab/rtl-fpga/g1-g2`) e le parti di `genera.py` che usa:
   `controlla_stato`, `direttive_da_verilog`, `testo_sv`, `_unit_items`, `PEZZO_TEMPO`, `final_macros` /
   `_dump_last_list` / `_dump_macros`, `_measured_macros` (`kept`), `_kept_checks`, il controllo dei due fronti.
2. Lettura esatta di `--dump-defines` (`_dump_last_list`): cercato a mano un corpo di macro che faccia trovare un
   "doppio" più corto in fondo. Ogni forma che ho costruito o non è un doppio, o mette due volte all'inizio un nome
   definito (si ferma), o comincia con un nome non definito (si ferma: "do not agree"). Nessun difetto trovato.
3. `ifdef su un nome fatto da `` `` `` (`` `define SEL USE_``FAST ``, `` `ifdef `SEL ``): `genera.py` si ferma.
4. Package del chip con un valore da una macro tolta dopo e `+define+` sulla riga di comando: il guscio non compila
   con `FNX_GUSCIO_FERMO_macro_KVAL_overridden_by_a_command_line_define` (giusto).
5. Package con una variabile letta dal chip e scritta dal banco: il convertitore si ferma (`llhd.prb`), giusto.
6. Guardia definita dal banco come un'altra macro (`` `define GB_VH `EMPTY ``): il guscio non compila con un nome
   FNX (giusto).
7. Due fronti nello stesso istante: il guscio si ferma mentre gira, con il suo messaggio.
8. I due difetti qui sotto.

## Rilievi

### R1 — ALTO: il package del chip copiato nel guscio prende il `timescale` del modulo, non il suo

**Dove.** `genera.py` r. 1528-1536 (`testo_sv`): il testo del package (`x`, da `direttive_da_verilog` r. 1217) va
dopo `endmodule` del guscio e prima delle direttive ripetute (`r += dopo`, r. 1545). Nel guscio il package si compila
quindi con il `timescale` di testa (quello dove comincia il modulo del chip), non con quello che vale dove il package
sta nei file del chip. Le sonde di `controlla_stato` misurano solo moduli, quindi non lo vedono.

**Prova 1** (task del package con un ritardo). File: `/home/claude/agw/rev30-gstack/t1/top.sv` (`` `timescale
1ns/1ps``, modulo `wt`), `/home/claude/agw/rev30-gstack/t1/pkg.sv` (`` `timescale 1us/1ns``, `package wait_pkg`
con `task wait3(); #3; endtask`), banco `/home/claude/agw/rev30-gstack/t1/tb.sv` (3 fronti, poi
`wait_pkg::wait3()`, stampa `$time`). Comando:

```
cd /home/claude/agw/rev30-gstack/t1 && R=/home/claude/agw/rev30-gstack/r1 bash /home/claude/agw/rev29/run_case.sh t1b wt "$PWD/top.sv $PWD/pkg.sv" $PWD/tb.sv
genera t1b: uscita 0 ... uguali in 6 prove ...
rtl: 0 tb_wt: q 41 at 3030000
gus: 0 guscio wt: 3 Vcycle tb_wt: q 41 at 33000
```

Il chip aspetta 3 us, il guscio 3 ns, senza nessun messaggio. Nel guscio (`r1/gen-t1b/guscio_wt.sv`) la riga 1 è
`` `timescale 1ns/1ps``, il package è alle righe 51-56, il `` `timescale 1us/1ns`` del chip arriva solo alla riga 59.

**Prova 2** (forma più comune: il semiperiodo del clock del banco preso da una costante di tempo del package).
`/home/claude/agw/rev30-gstack/t1/pkg_t.sv` (`` `timescale 1us/1ns``, `localparam realtime HALF = 5ns;`), banco
`/home/claude/agw/rev30-gstack/t1/tb_t.sv` (`#(per_pkg::HALF)`):

```
R=/home/claude/agw/rev30-gstack/r1 bash /home/claude/agw/rev29/run_case.sh t1d wt "$PWD/top.sv $PWD/pkg_t.sv" $PWD/tb_t.sv
rtl: 0 tb_wt: q 41 at 0
gus: 0 guscio wt: 3 Vcycle tb_wt: q 41 at 30000
```

**Nato nel giro 29.** Con `genera.py` di `4a890fbe` lo stesso chip e lo stesso banco: `genera.py` esce 0 e il guscio
non compila, `%Error: t1/tb.sv:8:15: Can't find definition of task/function: 'wait3'`
(`/home/claude/agw/rev30-gstack/old-t1b-build.log`): un errore senza nome FNX, ma non un'uscita diversa. La copia del
package (correzione (4) del giro 29) lo ha reso silenzioso.

**Come si sistema (proposta).** Mettere prima di ogni package copiato lo stato del tempo che vale dove il package sta
nel testo del chip (il `timescale` e i `timeunit`/`timeprecision` fuori dai moduli scritti prima di lui, come fa già
`righe`), oppure fermarsi quando quello stato è diverso da quello di testa; e aggiungere una sonda di
`controlla_stato` con un package (una costante `realtime` o un task con un ritardo letto da un file dopo).

### R2 — MEDIO: una direttiva sulla riga di `endmodule : nome` (o dopo un commento `/*verilator ...*/`) non si ripete nel guscio

**Dove.** `PEZZO_TEMPO`, `genera.py` r. 447: il gruppo `dir` prende una direttiva solo a inizio riga o subito dopo
`endmodule`/`endinterface`/`endpackage`/... (`(?<=endmodule)`). Dal giro 29 `endmodule : nome` passa (`_unit_items`,
correzione (5)), ma `PEZZO_TEMPO` non salta l'etichetta; lo stesso con un commento che `verilator -E` tiene
(`/*verilator lint_off ...*/`) fra `endmodule` e la direttiva. La direttiva non va in `righe`, quindi non va in fondo
al guscio, e `` `unconnected_drive``/`` `default_nettype`` non hanno una sonda che lo veda. È la stessa forma del
rilievo R6 del revisore esterno del giro 28 (`chip/directive_after_endmodule.v`), corretta solo per `endmodule`
seguito subito dalla direttiva.

**Prova.** Chip `/home/claude/agw/rev30-gstack/t5/chip_c.v` (ultima riga `` endmodule : ud5 `unconnected_drive
pull1``), banco `/home/claude/agw/rev30-gstack/t5/tb.v` (dopo il chip, un modulo `helper` con l'ingresso `a`
scollegato):

```
cd /home/claude/agw/rev30-gstack/t5 && R=/home/claude/agw/rev30-gstack/r5 bash /home/claude/agw/rev29/run_case.sh t5c ud5 "$PWD/chip_c.v" $PWD/tb.v
genera t5c: uscita 0 ... uguali in 6 prove ...
rtl: 0 tb_ud5: q 41 y 1
gus: 0 guscio ud5: 3 Vcycle tb_ud5: q 41 y 0
grep -c unconnected r5/gen-t5c/guscio_ud5.sv  ->  0
```

Stessa cosa con `` endmodule /*verilator lint_off UNUSEDSIGNAL*/ `unconnected_drive pull1`` (`t5/chip_b.v`, caso
`t5b`: chip `y 1`, guscio `y 0`). Con `` `default_nettype `` la stessa riga dà il caso opposto (un banco con un filo
implicito che il chip accetta e il guscio no, senza nome FNX), stessa causa: un solo rilievo.

**Nato nel giro 29 (la forma con l'etichetta).** Con `genera.py` di `4a890fbe`, `t5/chip_c.v` ferma `genera.py`
("declarations outside the modules ... first word ":"", `/home/claude/agw/rev30-gstack/old-t5c.log`). La forma con il
commento (`chip_b.v`) c'era già prima.

**Voto.** MEDIO e non ALTO: l'uscita è diversa senza messaggio, ma la forma (una direttiva sulla stessa riga dopo
`endmodule : nome` o dopo un commento di Verilator) è rara; il giro 28 aveva dato BASSO alla forma vicina.

**Come si sistema (proposta).** In `PEZZO_TEMPO` accettare prima della direttiva anche l'etichetta (`:` nome) e i
commenti che `verilator -E` tiene, oppure (meglio, come per le macro) misurare: una sonda dopo il chip con un modulo
dall'ingresso scollegato (`unconnected_drive`) e un filo implicito (`default_nettype`), confrontata fra chip e guscio
in `controlla_stato`.

## Conti

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 (R1) |
| MEDIO | 1 (R2) |
| BASSO | 0 |

## Prova a caso nuova

`fuzz_env.py --seeds 300:319 -j 1` con il `genera.py` del commit (MISURATO, circa 60 minuti, insieme a `rifai_g12.sh`):
80 casi, 25 same, 16 stop, 16 genera_stop, 23 discard, 0 WRONG, 0 WRONG_BUILD (`/home/claude/agw/rev30-gstack/fuzz/summary.txt`;
contati due volte: le righe stampate da `fuzz_env.py` in `fuzz.log` e `awk '{print $3}' summary.txt | sort | uniq -c`,
uguali). Non trova R1 e R2 perché i suoi pezzi non scrivono un package con un `timescale` suo né una direttiva dopo
un'etichetta: è il limite che RISULTATI.md già scrive ("trova i difetti che i suoi pezzi sanno scrivere"). Da
aggiungere ai pezzi di `fuzz_env.py` con la correzione.

## Esito

**NON PULITO**: 1 ALTO provato (R1), 1 MEDIO provato (R2).

Uscita della skill (`gstack-review-precision gate --read-only --diff-base 4a890fbe`, con i due rilievi in
`/home/claude/agw/rev30-gstack/findings.jsonl`): "Pre-Landing Review: 2 issues (1 critical, 1 informational)"; R1
CRITICAL (riga cambiata nel giro), R2 abbassato a INFORMATIONAL perché la riga 447 è fuori dal diff
(`outside_diff_preexisting`), anche se la forma con l'etichetta diventa raggiungibile per la modifica del giro a
`_unit_items`. I voti CRITICO/ALTO/MEDIO/BASSO di questo file sono quelli del CLAUDE.md. Gate edits: none (nessun file
di test o di configurazione dei controlli nel diff fuori da `lab/`, nessuna PR).
