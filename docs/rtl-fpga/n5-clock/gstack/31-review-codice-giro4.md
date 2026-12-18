# N5: review del codice e dei risultati, giro 4 (skill gstack `review`, full review, `--all-specialists`)

Data: 18/12/2026. Revisore: istanza di Claude separata. Solo rapporto: nessun file del repo cambiato tranne questo,
niente pull, commit o push. Tutto il mio lavoro sta in `/tmp/g11r4`.

## Skill usata e file letti

- Skill: gstack `review` (commit c2a5f2a, in `/tmp/gstack/review/`, non installata in `~/.claude`), eseguita a mano.
  Letti: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, tutti gli
  specialisti in `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance,
  reliability, security, simplification, state-machines, targeted, testing, testing-reliability).
- Passi fatti a mano, e perché: i programmi `~/.claude/skills/gstack/bin/*` non ci sono (`gstack-skill-start`,
  `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`, `gstack-codex-probe`, `gstack-outside-voice`).
  Scansione dei "gate", controllo delle righe citate e deduplica li ho fatti a mano. Non ho lo strumento per lanciare
  sotto-agenti: **gli specialisti li ho fatti io, uno per uno** (tabella in fondo). Codex non è installato: outside
  voice del passo 4.8 = `CODEX_MODE: not_installed` (il revisore esterno lo lancia chi mi ha chiamato).
- Approvazioni della skill (piano al passo 1.5, Fix-First al passo 5, domande sui gate): non chieste; ho scelto la
  raccomandazione ("deciso da Claude, da rivedere"). Modalità solo rapporto: nessuna correzione applicata.
- Contesto letto: `CLAUDE.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md`,
  `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, i rapporti del giro 3 `gstack/29-review-codice-giro3.md` e
  `gstack/30-revisore-esterno-codice-giro3.md` (nessun altro file di `gstack/`), codice della fase 1
  `fase1/fnxir/converti.py` (Q5, `_bersagli`, `_conta_riferimenti`, raccolta di `sempre`) e `fase1/fnxir/fnx.py`
  (`_nome_nuovo`). File dei revisori del giro 3 (`/tmp/g11r3`, `/tmp/rev11e3`) solo letti o copiati nella mia
  cartella. `n4-memoria` ignorato.

## Bersaglio

`git diff db4cba6b HEAD -- lab/rtl-fpga/n5-clock lab/rtl-fpga/fase1 docs/rtl-fpga/n5-clock/PROGETTO-n5.md
docs/rtl-fpga/n5-clock/RISULTATI-n5.md docs/rtl-fpga/contratti/FNX-IR-v2.md` (HEAD 8f1a7ef1, ramo `claude/agenti`):
56 file, +5.300 / -27 righe. Attenzione all'ultimo commit `8f1a7ef1` (correzioni del giro 3), letto per intero:
`converti.py` (`_bersagli`, controllo "scrittura dentro il lato sinistro", `con_fronte` con il fronte nel corpo,
`INITIAL` in `sempre`), `guscio.py` (valore iniziale dei reset dalla prima riga R, `visti = 1` con valore iniziale 1,
messaggi), `converti2.py` (registro scritto da più blocchi), `test_converti2.py`, `misura_t10.py` (o1-o3, chip `rb`),
`casi_q5.py` (fronti nel corpo, `mm[kq++] <=`, `--timing`), controesempi `kk`, `kl`, `qa`, `qe`,
`misura_q5_giro3.sh`, testi. PR type: application.

## Cosa ho rifatto (`source /home/claude/strumenti/ambiente.sh`)

| Programma | Mia corsa | Uguale al file salvato? |
|---|---|---|
| `guscio/misura_t10.py` (22 forme SV + 5 C++) | 11 provate, 11 fermate (SV) | identico (`diff` vuoto) |
| `fnxir2/test_converti2.py` | 27 su 27; 7 "accettato:" (quindi 20 fermate) | identico |
| `fnxir2/test_guasti.py` | 36 su 36 | identico |
| `fnxir2/test_fnx2.py` | 0 falliti | identico |
| `fnxir2/test_forme.py` | 224 corse, 0 fermate | identico |
| `controesempi/misura_q5.sh` | 14 su 14 fermati (Q5) | identico a `risultato_q5_dopo_D7.txt` (tolte le posizioni `(e,…)`) |
| `controesempi/misura_q5_giro3.sh` oggi | 4 su 4 fermati (Q5) | identico a `risultato_q5_giro3.txt` |
| idem con `CONV=` converti.py di 02f40286 | kk 2483/2469/2528, kl 6320/6389/6291, qa e qe 5061/5092/5006 | identico a `risultato_q5_giro3_prima.txt` |
| `q5/casi_q5.py 300 1` oggi | uguali 32, fermati Q5 268 | identico |
| idem con converti.py di 02f40286 | DIVERSI 5, uguali 50, fermati 245 | identico a `risultato_casi_q5_giro3.txt` (stessi casi) |
| PicoRV32 con converti.py di oggi | sha256 `72a19ad2…cbeb` | uguale a T8 |
| test della fase 1 `test_lettore`, `test_errori`, `test_istanze`, `test_banco` | 24/24, 77/77, passato, 16/16 | uguali a T8, ultima sezione |

Prove dei revisori del giro 3 rifatte con il codice di oggi (file copiati in `/tmp/g11r4/rif3`, stesso banco
`banco_q.cpp` e `prova_q.py` dei controesempi, semi 7/11/23; guscio con `misura_t10.misura_sv` del repo):
- Q5: `K.v`, `K3.v`, `K4.v`, `qb.v`, `qb2.v`, `qj.v` fermati ("scrittura dentro il lato sinistro"); `qa.v`, `qe.v`,
  `qc`, `qf`, `qg`, `qh`, `F.v`, `M.v`, `fo.v` fermati (Q5); `A.v`, `V2`, `V3`, `Vb`, `qb3` accettati con 0/0/0;
  `V.v` accettato con differenze (nota del giro 3, valore che lo standard lascia X: non un rilievo).
- Guscio, forme `mie.py` del giro 3 rifatte nella mia cartella: q1 accettata 0 differenze; q2 fermata (senza fermata
  il modello sbaglia); q3 fermata (messaggio nuovo); r1, r3 fermate (senza fermata il modello sbaglia); r4, r5
  accettate 0 differenze; **r2 ora fermata** con 0 differenze senza fermata (rilievo 2 sotto).
- Impulso del revisore esterno (`rst_n` dichiarato 1, 0 a T+2, 1 a T+5, chip `rb`, fasi ≥ 1): fermato.
- `r12.v` (registro scritto da due clock) con `converti2.py`: "registro q: scritto da più di un blocco always".

Prove mie in più (programmi in `/tmp/g11r4/q5n`, `/tmp/g11r4/gus`, `/tmp/g11r4/v2`, non nel repo):
- Q5, chip giusti (nessuna fermata falsa portata dall'ultimo commit): `m1.v` (`m[p] <= d` normale, memoria letta da
  un filo e da un altro blocco), `m2.v` (`{m[p], r} <= …`), `n3.v` (`{r1, r2} <= …`), `n4.v` (`v[{k,1'b0} +: 2] <= …`),
  `n8.v` (temporanea con `=` usata come indice), `r1.v` (`y <= v[k++]`, `++` a destra), `r2.v` (`w <= k++ + a`),
  `r4.v` (`x = k++;`): tutti accettati, 0/0/0. I `for` con indice si fermano già per Q4 (ciclo in un processo) o per
  H6-bis o, con l'indice condiviso fra due blocchi, per Q5, come prima dell'ultimo commit (stesse fermate con
  converti.py di 02f40286): l'ultimo commit non cambia niente lì. `s1.v` (pezzo di memoria `m[0:1] <= n[2:3]`,
  `SLICESEL` non in `_bersagli`) ora si ferma per Q5, ma prima si fermava già per S3: nessun chip in più fermato.
- Q5, fronte in posti diversi: `e1.v` (fronte dentro un task chiamato dal blocco) fermato da Q4; `e2.v`
  (`always begin forever @(posedge clk) …`) fermato da Q5; `e3.v` (`always @(clk) if (clk)`) fermato da J2.
- Guscio, valore iniziale dei reset (3 semi ciascuna): p5 (`rst_n` dichiarato 1, a 0 con `<=` sul primo fronte di
  clka, fasi ≥ 1) 0 differenze; p6 (stesso, a 0 dopo il primo tick attivo) 0 differenze; p7 (reset attivo alto da 0,
  a 1 fra il tick 0 e il primo tick attivo) 0 differenze; p8 (`rst_n` da 0, a 1 fra il tick 0 e il primo tick attivo)
  0 differenze; p1, p1b, p3: rilievo 2.
- Convertitore v2 (`prova2.py`, modi v2 e v0, 2 semi): `w2.v` (3 clock 6@2, 10@3, 4@1; reset attivo alto e attivo
  basso, discesa con reset, memoria scritta su clka e letta su clkb, registro con valore iniziale): 0 differenze in
  600 tick attivi. `w1.v`: rilievo 1.

## Esito

**Non pulito.** Rilievi provati: **0 CRITICI, 1 ALTO, 0 MEDI, 2 BASSI.**
(L'alto c'era già prima di N5, come il rilievo 2 del giro 3: lo conto perché dà un risultato sbagliato in silenzio nel
convertitore che N5 usa, nella stessa classe che l'ultimo commit dice di fermare.)

Risposte brevi:
1. Il codice fa quello che dicono progetto, contratto e risultati? Sì per convertitore v2, abbassa, Interprete2,
   calendario e banco (tutte le misure rifatte identiche, `w2.v` 0 differenze). Q5 fa quello che scrive RISULTATI §5
   ("una scrittura dentro il lato sinistro di un assegnamento … si ferma sempre"), ma la stessa scrittura dentro
   l'argomento `output`/`inout` di una funzione passa (rilievo 1). Il guscio fa quello che dice il contratto §5, ma
   ora ferma anche forme giuste (rilievo 2).
2. Risultati sbagliati in silenzio: rilievo 1 (convertitore v0 e v2). Nel guscio, in calendario, abbassa,
   Interprete2 e banco non ne ho trovati. Fermate mancanti: rilievo 1.
3. I numeri di RISULTATI-n5.md si rifanno dai programmi salvati: sì, tutti quelli che ho rifatto sono identici
   (27/20/7; 18 su 18; 22 SV = 11 + 11; 300 casi oggi e con 02f40286; sha256 di PicoRV32; test della fase 1).
4. Le prove vedono davvero un errore? Sì: `misura_q5_giro3.sh` con il convertitore di 02f40286 dà 4 accettati
   sbagliati e `casi_q5.py` 5 DIVERSI; o1 e o3 senza fermata danno differenze. Ma nessuna prova ha la forma del
   rilievo 1 (`casi_q5.py` scrive `setv(x, …)` solo con un registro intero come argomento).
5. Le correzioni del giro 3 sono giuste per quello che dovevano coprire (tabella sotto) e non danno fermate false nei
   chip giusti che ho provato per Q5 (`m[addr] <= d`, concatenazioni a sinistra, `+:`, `++` a destra, PicoRV32
   identico). Nel guscio la regola "valore iniziale 1 = un cambio" ha rotto una forma che prima si accettava giusta
   (rilievo 2, fermata in più, nessun risultato sbagliato).

## Rilievi del giro 3: sono corretti?

| Rilievo | Stato | Prova (rifatta da me) |
|---|---|---|
| 29-1 ALTO Q5, `mm[k++] <= …` con k letta fuori (regressione del giro 2) | **corretto** | `kk.v`, `K.v`, `K4.v` fermati; con 02f40286 kk accettato 2483/2469/2528 |
| 29-2 ALTO (preesistente) `mm[k++] <= …` con k solo nel blocco | **corretto** per l'assegnamento; la stessa scrittura dentro un argomento `output` passa ancora (rilievo 1) | `kl.v`, `K3.v`, `qb2.v` fermati; con 02f40286 kl accettato 6320/6389/6291 |
| 29-3 BASSO guscio, messaggio che parla di `=` con ingressi e clock fatti con `<=` | **corretto** (messaggio) | q3 fermata con il messaggio nuovo (`guscio.py:239-241`); il contratto §5 copre il caso con "un fronte che arriva dopo le `<=`" |
| 30-1 ALTO guscio, `rst_n` dichiarato 1 che scende prima del primo tick attivo con fasi ≥ 1 | **corretto**, ma la correzione ferma anche forme giuste (rilievo 2) | o1, o3 e l'impulso del revisore esterno fermati; o2, p5, p6, p8 accettati 0 differenze |
| 30-2 ALTO Q5, `arr[i++] <= …` | **corretto** | `qb.v` fermato |
| 30-3 ALTO Q5, fronte nel corpo (`always begin @(posedge clk) …`, `initial forever`) | **corretto** | `qa.v`, `qe.v`, mio `e2.v` fermati; con 02f40286 qa, qe accettati 5061/5092/5006 |
| 30-4 BASSO registro scritto da due clock, messaggio "nome ripetuto" | **corretto** | `r12.v`: "scritto da più di un blocco always"; caso nuovo in `test_converti2.py` (27/27); contratto §4 aggiornato |

## Rilievi nuovi

### 1. ALTO (preesistente, fase 1) — Q5: un `++` dentro l'argomento `output`/`inout` di una funzione void (`setv(mm[k++], v)`) è accettato e il modello sbaglia

- File: `lab/rtl-fpga/fase1/fnxir/converti.py:398-407`. Il controllo nuovo cerca le scritture annidate solo nel lato
  sinistro di `ASSIGN`/`ASSIGNDLY`:
  ```
  for x in _nodi(parte):
      if x.get("type") in ("ASSIGN", "ASSIGNDLY"):
          mie = {id(y) for y in _bersagli(x.get("lhsp", []))}
  ```
  L'argomento attuale di un `output`/`inout` (sotto `TASKREF`/`ARG`) è anche lui un posto dove si scrive, ma il `k++`
  che sta nel suo indice non è guardato. La regola Q5 normale ferma solo se `k` è nominata fuori dal blocco.
  Q2e-quater ferma gli argomenti di uscita delle funzioni non void, non quelli delle `function void` (Verilator le
  tiene come `TASK`).
- Prova (`/tmp/g11r4/q5n/t1.v`, `corri.sh`: converti.py di oggi, poi `banco_q.cpp` e `prova_q.py` del repo, semi
  7/11/23, 10.000 cicli):
  ```
  module q(input clk, input a, output y_o, output r_o);
    reg r1 = 1'b0, y = 1'b0, z = 1'b0;
    reg [1:0] mm = 2'b0;
    reg k = 1'b0;
    function automatic void setv(output logic o, input logic i); o = i; endfunction
    always @(posedge clk) r1 <= a;
    always @(posedge clk) begin setv(mm[k++], a ^ r1); y <= mm[0]; z <= mm[1] ^ k; end
    assign y_o = y; assign r_o = z;
  endmodule
  ```
  - converti.py di oggi (8f1a7ef1): **ACCETTATO, differenze 6258/6235/6187**. Uguale con converti.py di 02f40286 e
    di db4cba6b (c'era prima di N5).
  - Controllo `t2.v`: stesso chip con `setv(mm[k], …); k = k + 1'b1;` → accettato, **0/0/0**. Quindi la causa è
    il `++` dentro l'argomento.
  - `t4.v` (`inout`, `flip(mm[k++], …)`): **ACCETTATO, 7573/7498/7461**. `t3.v` (stesso con un `task`): fermato da J2.
  - Chi ha ragione: banco SV (`/tmp/g11r4/tb1/tb.sv`, Verilator `--binary`), con a = 1, 1, 0, 1:
    `k=1 mm=01`, `k=0 mm=01`, `k=1 mm=01`, `k=0 mm=11`: si scrive `mm[k vecchio]` e poi k cresce, come vuole un
    `k++` postfisso. Il `.fnx` del convertitore non ha nessun registro per `k` (`reg` solo r1, mm, y, z):
    `next mm = {mm[1], 0} | {0, a ^ r1}` scrive sempre `mm[0]`, e `z = mm[1]` senza `k`. La scrittura di `k` sparisce.
  - Strada a più clock: `/tmp/g11r4/v2/w1.v` (stessa forma su clka, 2 clock `clka=2 clkb=6@1`) con `prova2.py`:
    accettato, **DIFFERENZA** al tick attivo 2 in tutti e due i semi e tutti e due i modi (v2 e v0).
- Perché le prove non l'hanno visto: `casi_q5.py` usa `setv(x, …)` solo con un registro intero come argomento; nessun
  controesempio ha questa forma.
- Correzione proposta: nel controllo di `converti.py:398-407` guardare anche gli argomenti attuali degli `ARG` di
  `TASKREF`/`FUNCREF` con riferimenti in scrittura (WR/RW): ogni scrittura lì dentro che non è il bersaglio
  (`_bersagli` dell'argomento) si ferma, con lo stesso messaggio. Più semplice e più largo: fermare ogni `ASSIGN`
  (cioè ogni `++`, `+=`) annidato dentro un'espressione che non è un'istruzione (`EXPRSTMT` sotto un lato sinistro o
  sotto un `ARG`). Aggiungere `t1.v` e `t4.v` ai controesempi e `setv(mm[kq++], …)` a `casi_q5.py`.

### 2. BASSO — Guscio: un reset attivo alto a 1 dalla dichiarazione che torna a 0 prima del tick 0 (o prima del primo tick attivo) ora si ferma, ma il modello era giusto

- File: `lab/rtl-fpga/n5-clock/guscio/guscio.py:221-223`:
  ```
  iniziale[p] = 1 - prime[0][3] if prime else (per_istante[tempi[0]].get(p, 0) if tempi else 0)
  if iniziale[p]:
      _reset_prima_del_tick0(p, 0, iniziale[p], "valore iniziale del banco, nessun cambio visto", alti, bassi)
  ```
  Per un reset attivo alto il valore iniziale 1 si ferma sempre, anche se la porta torna a 0 prima che il modello la
  campioni. Prima dell'ultimo commit la regola guardava solo il valore al primo campionamento.
- Prova (`/tmp/g11r4/gus/forme.py` e `forme_old.py`, `misura_t10.misura_sv` del repo, 3 semi):
  - p1, chip `due.v`, `--clock clka=2 clkb=6@1`, `reg rst = 1` e `initial begin #(T/2); rst = 0; end`: oggi
    **guscio FERMATO** ("reset rst vale 1 prima del tick 0 … resetterebbe al tick 0"); **senza la fermata: 0
    differenze**, 3 semi su 3. Con `guscio.py` di 02f40286: **accettata, 2000 tick attivi, 0 differenze**.
  - p1b (come p1 più i cambi di reset della forma (a)): stesso esito.
  - p3, chip mio `rbh.v` (come `rb.v` con reset attivo alto), fasi ≥ 1 (`clka=4@1 clkb=8@3`), `reg rst = 1` e 0 al
    tempo 15 (dopo il tick 0, prima del primo tick attivo): oggi fermata, senza fermata 0 differenze; con il guscio
    di 02f40286 accettata, 1125 tick attivi, 0 differenze.
  - È anche la forma r2 del giro 3 (accettata giusta allora): oggi fermata, senza fermata 0 differenze.
- Danno: nessun risultato sbagliato (è una fermata in più). Il motivo nel messaggio è falso per questa forma (al
  tick 0 il reset vale già 0, il modello non resetta), e il contratto `FNX-IR-v2.md:108` dice "fermate provate:
  senza fermata il modello sbaglia, o la forma è una corsa", che per questa forma non è vero.
- Correzione proposta: per un reset attivo alto con valore iniziale 1, fermarsi solo se vale ancora 1 al primo
  campionamento (come prima); il conteggio "valore iniziale 1 = un cambio" serve solo ai reset attivi bassi. Oppure,
  se la fermata è voluta per prudenza, scriverlo nel contratto con il motivo giusto. Aggiungere p1 a `misura_t10.py`.

### 3. BASSO — `converti2.py`: il controllo nuovo sul registro ripetuto rifà un confronto su tutti i registri a ogni registro (tempo che cresce col quadrato)

- File: `lab/rtl-fpga/n5-clock/fnxir2/converti2.py:71`:
  `if any(d["nome"] == nome for d in self.regs.values()):`
  `fnx.py:53-56` tiene apposta un insieme dei nomi per un controllo O(1) ("prima si ricostruivano, O(R^2), rapporto
  16").
- Prova (`/tmp/g11r4/bench_reg.py` e `bench_reg2.py`: N chiamate a `_Fnx2Conv.registro` contro `Fnx2.registro`):
  5.000 registri 0,41 s contro 0,008 s; 20.000: 7,64 s contro 0,025 s; 40.000: 27,52 s contro 0,041 s;
  **78.173 (i registri di rocket a 64 core, `fase1/risultati/rocket-64core-300cicli.txt`): 98,67 s contro 0,079 s**.
- Danno: nessun risultato sbagliato; su un chip grande la conversione v2 perde circa 100 s solo qui. Il controllo
  della memoria (`converti2.py`, `memoria`) ha la stessa forma, ma solo per le memorie fatte da un registro-array.
- Correzione proposta: usare l'insieme che `fnx.py` tiene già (`nome in self._nomi_stato` e `nome` fra i registri) o
  un insieme dei nomi dei registri tenuto in `_Fnx2Conv`.

## Note (non rilievi: nessun danno provato)

- `RISULTATI-n5.md` §5 dice ancora "«Scritta con `=`» vuol dire ogni riferimento in scrittura che non sta a sinistra
  di un `<=`" (il giro 3 proponeva "che non è il bersaglio di un `<=`"). Con la regola nuova le altre scritture nel
  lato sinistro si fermano comunque, quindi il comportamento descritto nel suo insieme è giusto; la frase è solo
  imprecisa.
- `_bersagli` (`converti.py:337`) non scende in `SLICESEL` (pezzo di un array unpacked, `m[0:1] <= …`): il bersaglio
  conta come scrittura con `=` e come scrittura nel lato sinistro. Oggi non cambia niente perché quella forma si
  ferma già per S3 (`s1.v`, uguale con 02f40286).
- `misura_t10.py`, `misura_q5.sh` e `misura_q5_giro3.sh` sono misure, non test: un controesempio accettato o una
  fermata sparita si vede solo confrontando il file del risultato (le uscite restano 0). La prova automatica resta
  `casi_q5.py` (esce con 1 se c'è un DIVERSO).
- Gate integrity (a mano, ultimo commit): nessun test tolto o ammorbidito. Aggiunti: un caso in
  `test_converti2.py`, 4 controesempi, 3 forme in `misura_t10.py`, forme nuove in `casi_q5.py`. `--timing` aggiunto
  alla compilazione di Verilator in `casi_q5.py`: serve ai blocchi con il fronte nel corpo; non nasconde errori (con
  il convertitore di 02f40286 gli stessi 300 casi danno ancora 5 DIVERSI, rifatto). `--maschera-p1` come nei giri
  prima. Disposizione: "tenuto, giustificato (verificato)", deciso da Claude, da rivedere.
- Plan completion (passo 1.5): piano = `PROGETTO-n5.md`; l'ultimo commit doveva chiudere i 7 rilievi del giro 3:
  7 su 7 fatti (tabella sopra). Scope Check: CLEAN; Diff read: full (ultimo commit letto per intero; resto del
  diff letto nelle parti toccate dalle domande). Cambi di comportamento non scritti nel commit: il guscio ferma ora
  anche un reset attivo alto a 1 dalla dichiarazione che scende prima del tick 0 (rilievo 2).
- Shared-code (passo 5.0): `_bersagli` (`converti.py`) e `_radici_scritte` (`forme_negedge.py`) fanno un lavoro
  simile in due programmi diversi; consiglio facoltativo, nessun difetto provato.

## Specialisti (fatti uno per uno da me, `--all-specialists`)

| Specialista | Esito |
|---|---|
| testing | nessuna prova con una scrittura annidata dentro un argomento `output` (causa del passaggio del rilievo 1); nessuna forma del guscio con reset attivo alto che scende prima del tick 0 (rilievo 2) |
| maintainability (consultivo) | frase di RISULTATI §5 imprecisa (nota) |
| security | NO FINDINGS (nessun segreto; `subprocess` con liste; download a commit e sha256 fissati) |
| performance | rilievo 3 (confronto su tutti i registri a ogni registro) |
| data-migration | NO FINDINGS (non pertinente) |
| api-contract | contratto §5: la frase "fermate provate: senza fermata il modello sbaglia" non vale per la forma del rilievo 2 |
| design | non pertinente (nessuna interfaccia grafica) |
| simplification (consultivo) | NO FINDINGS (nota sui due aiuti simili, sopra) |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| reliability / cross-cutting | rilievo 1 (scrittura annidata in un posto di scrittura diverso dal lato sinistro), rilievo 2 |
| targeted | NO FINDINGS (nessuna spesa, segreto o accesso) |

Edge-case audit (a mano, come "defensive-security and chaos engineer"): ha trovato i rilievi 1, 2 e 3. Provati e
scartati: `++` a destra di un `<=` e come istruzione (0 differenze); `++` nel lato sinistro in un blocco
combinatorio (circt-verilog fallisce: fermato); fronte dentro un task chiamato (Q4), `forever` dentro `always` (Q5),
`always @(clk) if (clk)` (J2); `1 - prime[0][3]` su un valore X (non raggiungibile: il passo 4, `guscio.py:200-203`,
si ferma prima); reset attivo basso a 1 dalla dichiarazione cambiato con `<=` sul primo fronte, dopo il primo tick
attivo, o fra i fronti (0 differenze); reset che sale fra il tick 0 e il primo tick attivo, alto o basso (0
differenze, giusto accettarli). Outside voice (Codex): non installato, copertura esterna assente in questo giro.

Pre-Landing Review: 3 issues (1 alto, preesistente; 2 bassi). Gate edits: 0 nuovi ammorbiditi; 1 tenuto dai giri
prima (giustificato, verificato).
