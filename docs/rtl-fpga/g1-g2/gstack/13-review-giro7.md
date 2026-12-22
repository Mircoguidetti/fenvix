# G1-G2 e U5, revisione gstack `review` (full review, `--all-specialists`), giro 7 (22/12/2026)

**Bersagli:**
- `git diff 5921b194 83ce592e -- lab/rtl-fpga/g1-g2`: le correzioni del giro 6. Sono `uscite_bloccanti` in
  `genera.py` (il fronte cercato in tutto il blocco, le variabili confrontate per indirizzo `varp`), "non si sa" con
  il solo `--fnx`, i chip `chip/bl_corpo.v`, `bl_sempre.v`, `bl_ombra.v` in `prova_vecchio.sh`, `rifai_g12.sh`,
  `RISULTATI.md` e `risultati/risultato-rifai.txt`.
- `git diff 5921b194 83ce592e -- lab/rtl-fpga/g0-u0/u5`: i testi corretti dopo `49-revisore-esterno-u5-banchi-giro10.md`.

Ho letto anche i rapporti del giro 6 (`11-review-giro6.md`, `12-revisore-esterno-giro6.md`), le loro prove
(`/home/claude/agw/rev-g12-gstack6/c`, `/home/claude/agw/rev-g12-est6/c`) e la corsa da zero `/home/claude/agw/g12r8`.
Nel checkout (HEAD 22c34241) `g1-g2`, `u5`, `fase1`, `fase2` e `n5-clock` sono uguali a 83ce592e
(`git diff --stat 83ce592e HEAD` vuoto). Fra 5921b194 e 83ce592e il convertitore (`fase1`) non cambia. Non ho cambiato
nessun file del repository tranne questo rapporto.

Le mie prove sono in `/home/claude/agw/rev-g12-gstack7/`:
- `src/`: il codice preso con `git archive 83ce592e` (`lab/rtl-fpga` e `docs/rtl-fpga/contratti`);
- `c/`: i miei chip e banchi;
- `p/`: le corse;
- `s/conf.sh`: genera il guscio, costruisce chip e guscio con lo stesso banco in Verilator 5.054
  (`--x-initial 0 --x-assign 0`) e confronta le stampe;
- `s/scan.py`: dice se il convertitore accetta un chip e cosa trova `uscite_bloccanti`.

Ho cancellato tutte le cartelle `obj-*`.

## Esito: NON PULITO (0 CRITICO, 1 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 (A1) |
| MEDIO | 1 (M1) |
| BASSO | 1 (B1) |

In breve:
- I rilievi del giro 6 sono corretti, e le correzioni li chiudono. Ho rifatto i casi dei due revisori con il codice
  nuovo: tutti come il chip.
- Le correzioni non hanno rotto niente che io abbia trovato. Nessuna uscita è vista per sbaglio, e nessuna fermata è
  sbagliata.
- Resta però una forma che il convertitore accetta e che `uscite_bloccanti` non vede: l'uscita scritta attraverso un
  argomento `output` o `ref` di una `function void`, chiamata in un blocco con il fronte. Il guscio dà valori
  diversi dal chip, in silenzio (A1). È la stessa classe dell'A1 del giro 6, non un passo indietro.
- Una frase nuova di `RISULTATI.md` ("o la legge al fronte") non è vera per `bl_corpo` e `bl_sempre`, con un banco
  che legge l'uscita al fronte con `=` (M1).
- I numeri tornano. Resta un BASSO sul tempo (B1).

## Rilievi del giro 6: sono corretti? Le correzioni li chiudono?

| Rilievo del giro 6 | Rifatto con il codice di 83ce592e |
| --- | --- |
| A1 (tutti e due): fronte nel corpo | **Corretto, e chiuso.** Con `banco/tb_bl.sv` (`c/tb_blv.sv`, uguale con `$display`): `k_ev.v`, `k_ev2.v`, `k_forever.v` (gstack 6) e `ev/bl.v` (esterno 6) sono visti come `['q']`, `UGUALI (11 righe)` (`p/k_ev`, `p/k_ev2`, `p/k_for`, `p/e-ev`). Con il banco `#0` dell'esterno, che è senza corsa: `bl_ev.v` e `bl_for.v` `UGUALI` (`p/e-t0ev`, `p/e-t0for`) |
| M1 (tutti e due): variabile locale con il nome della porta | **Corretto, e chiuso.** `k_ombra.v` e `sh/bl.v` danno `[]`, `UGUALI` con `tb_blv.sv` e `tb_corsa.sv` (`p/k_ombra`, `p/k_ombra-c`, `p/e-sh`). `fp.v` con `#0`: `UGUALI` (`p/e-t0fp`) |
| B1 (esterno): "[]" con il solo `--fnx` | **Corretto, e chiuso.** `p/pv/gen-bl-intervalli/guscio_bl.txt` scrive "uscite che cambiano con = nel chip: non si sa senza --verilog (nel guscio tutte con <=...)". L'intestazione di `guscio_bl.sv` scrive "Fatto senza sorgente: tutte le uscite cambiano con <=..." |
| B1 (gstack): conto del tempo | **Corretto.** Il testo nuovo rifà la somma. Resta una voce (B1 sotto) |
| B2 (gstack) e MEDIO del giro 10 di U5: ostacoli della MMU | **Corretto, e chiuso.** Ora sono "almeno tre ostacoli noti" (i due D6 e S8c-bis), poi Q1/S3 (r. 133-135 e r. 152-153). Q1 e S3 sono scritti anche a r. 178. `git log -1 --format=%ci 47210950` dà `2026-12-22 13:28:59 +0000`, come scrivono RICOGNIZIONE r. 34 e RISULTATI r. 53 e r. 130 |
| Aperto (esterno): `=` e ripresa come ingresso | scritto fra i limiti (RISULTATI r. 128-131) |

Il giro 6 diceva che il convertitore ferma con un messaggio le uscite scritte con `=` attraverso `assign` o
un'istanza. L'ho ricontrollato con `s/scan.py` sui chip di tutti e due i revisori: `k_nome.v`, `k_pos.v`,
`k_netdecl.v`, `bl_sel.v`, `bl_star.sv`, `bl_task.v`, `bl_func.sv`, `bl_mix.v`, `k_misto.v`. Il convertitore li ferma
tutti con un messaggio (Q5). Quindi la frase di RISULTATI r. 125-127 è vera.

## Le correzioni hanno rotto qualcosa?

**`prova_vecchio.sh` rifatto** dal codice di 83ce592e (`p/pv`, 3.000 cicli, 4 min): uscita 0. Il testo è uguale alla
sezione di `risultati/risultato-rifai.txt`, tolti i percorsi (`diff` vuoto). Ci sono anche le tre righe nuove:
- `bl_corpo` e `bl_sempre` `['q']`, riga 4 `4 04 06 06`, traccia uguale;
- `bl_ombra` `[]`, riga 4 `4 04 09 09`, traccia uguale.

**Le prove nuove prendono un passo indietro?** Ho fatto due mutanti di `genera.py`:
- m1: il fronte cercato solo nella lista di sensibilità, come prima. `bl_corpo` e `bl_sempre` danno `[]`, quindi i
  `grep` di `prova_vecchio.sh` r. 136 danno `esito=1`.
- m2: le variabili confrontate per nome, come prima. `bl_ombra` dà `['q']`, quindi il `grep` di r. 137 dà `esito=1`.

Tutti e due presi.

**Forme che `uscite_bloccanti` vede bene** (il convertitore le accetta; guscio contro chip con `tb_blv.sv`, tutte
`UGUALI (11 righe)`):

| Chip (`c/`) | Che cosa ha |
| --- | --- |
| `t_inc.sv` | `q++` |
| `t_pe.sv` | `q += 1` |
| `t_plus.v` | `q[0 +: 4] = ...; q[7 -: 4] = ...` |
| `t_cat.sv` | `{q[3:0], q[7:4]} = ...` |
| `t_ffnamed.sv` | `always_ff` con un blocco con nome |
| `t_auto.sv` | variabile `automatic` locale con `=` e la porta con `<=` (giusto: `[]`) |

**Viste per sbaglio:** non ne ho trovate. Ho provato un `initial` con `q = ...` e poi `@(posedge clk)`, insieme a
un'altra scrittura con `<=` (`t_init1.sv`): il convertitore lo ferma (Q5). I PIN dei parametri e le porte di ingresso
in `celle` non portano a una scrittura.

**Fermate per sbaglio:** nessuna. Il controllo dell'`initial` del guscio non è cambiato in questo diff, e
`prova_vecchio.sh` passa.

**Altre cose controllate:**
- `genera(..., bloccanti=None)`: nessun altro chiamante nel repository (grep di `genera(`, `uscite_bloccanti`,
  `porte_da_verilog`).
- Con `--verilog`, `set(bloccanti or ())` dà lo stesso di prima.

**Gate:** `gstack-gate-diff 5921b194` dà `listed=1 eligible=1 inspected=1 unread=0`, e l'unica riga è in `core-v4`,
fuori dai bersagli. In `g1-g2` `prova_vecchio.sh` aggiunge solo controlli, nessuno è allargato.
`Gate edits: none in g1-g2 e u5`.

## I numeri tornano?

- `risultati/risultato-rifai.txt` è uguale a `g12r8/risultato.txt` (`diff` vuoto).
- 423 + 412 + 57 + 101 + 51 + 51 + 203 + 775 = 2.073 s. `g12r8/risultato.txt` è delle 18:13:26, quindi la corsa è
  partita alle 17:38:53, come scritto ("17:38-18:13 UTC").
- `rifai_g12.sh` r. 5 dice "31-35 minuti": 1.876 s sono 31,3 min, 2.073 s sono 34,6 min, quindi torna.
- "Rispetto alla corsa del giro 5 cambiano solo le tre righe nuove": `diff` fra `g12r7` e `g12r8`, tolti percorsi e
  tempi, dà solo le righe 77-79 (`bl_corpo`, `bl_sempre`, `bl_ombra`).
- Le righe nuove della sezione "Prove" (`4 04 09 09`, viste come `=` o come `<=`) sono uguali a `p/pv/prova_vecchio.txt`.
- U5: fra 5921b194 e 83ce592e cambiano solo i due `.md` (`git diff --stat`). `prove-d6` e il convertitore non
  cambiano, quindi resta valido il controllo del giro 10 (`rifai.sh` uguale a `risultati/prove-d6.txt`).
- Tempo: B1.

## Rilievi nuovi (con la prova)

### A1 (ALTO). Uscita scritta attraverso un argomento `output` o `ref` di una `function void`, chiamata in un blocco con il fronte: il convertitore l'accetta, `uscite_bloccanti` non la vede, e il guscio dà valori diversi dal chip, in silenzio

**Dove:** `genera.py` r. 160-162. Come scritture con `=` si contano solo i nodi `ASSIGN`:
```
            if any(si.get('edgeType') in ('POS', 'NEG', 'BOTH') for si in _nodi(proc, ('SENITEM',))):
                for a in _nodi(proc, ('ASSIGN',)):
                    bloccanti |= _lato_sinistro(a.get('lhsp'))
```
Prendiamo `always @(posedge clk) nx(s, q);`. Nell'albero di Verilator (`--json-only` di `c/t_ffout.sv`, stampato da
me) dentro l'`ALWAYS` non c'è nessun `ASSIGN` su `q`. C'è `STMTEXPR` → `TASKREF nx` → `ARG` →
`VARREF q varp=(I) access=WR`. L'`ASSIGN o = a + 1` sta nel corpo della funzione, fuori dal processo, e scrive `o`,
non `q`.

Il convertitore invece questa scrittura la conosce. `fase1/fnxir/converti.py` r. 405-407 conta come scrittura con `=`
"ogni riferimento in scrittura (WR, RW) che non è il bersaglio di un `<=` ...: anche gli argomenti `output`/`inout`
di una funzione o task (VARREF WR sotto TASKREF/ARG ...)". Qui `q` non è nominata fuori dal blocco, quindi la regola
Q5 l'accetta.

**Prova.** I due chip:
- `c/t_ffout.sv`:
  ```
  function automatic void nx(input logic [7:0] a, output logic [7:0] o); o = a + 8'd1; endfunction
  always @(posedge clk) begin nx(s, q); s <= s + 8'd1; end
  ```
- `c/t_ffunc.sv`:
  ```
  function automatic void inc(ref logic [7:0] o); o = o + 8'd1; endfunction
  always @(posedge clk) inc(q);
  ```

Le porte sono alla vecchia maniera, come `chip/bl.v`. Il convertitore accetta tutti e due (`s/scan.py`: `ACCETTA`).
`genera.py` esce con 0 e scrive "uscite che cambiano con = nel chip (e nel guscio): []". Il guscio ha `q <= fnx_t_q;`
(r. 32 di `guscio_bl.sv`).

Corse, con il guscio che esce sempre con 0 e senza messaggi:

| Banco | Chip | Guscio | Corsa |
| --- | --- | --- | --- |
| `c/tb_blv.sv` (`banco/tb_bl.sv` del repository con `$display`: q[0] fa da clock) | `1 01 00 00`, `3 03 06 06`, `5 05 0c 0c` | `1 01 03 03`, `3 03 09 09` | `p/t_ffunc-tb_blv`, `p/t_ffout-tb_blv` |
| `c/tb0.sv` (legge q con `#0` dopo il fronte: nessuna corsa per lo standard) | `snap` 01, 02, 03 | `snap` 00, 01, 02 | `p/t_ffunc-tb0`, `p/t_ffout-tb0` |
| `c/tb_corsa.sv` (`s <= q` al fronte) | `1 01 01 00` | `1 01 00 00` | `p/t_ffunc-tb_corsa` |

Il valore di `q` è giusto: il motore va bene. Cambia il punto del passo in cui `q` cambia. È lo stesso effetto dell'A2
del giro 5 e dell'A1 del giro 6.

Con `tb0.sv` la risposta del chip è fissata dallo standard:
- la chiamata della funzione scrive `q` nella regione attiva (`ref` subito, `output` al ritorno);
- il `#0` legge nella regione inactive, quindi dopo;
- il guscio scrive con `<=`, nella NBA, quindi ancora dopo.

**Perché ALTO:**
- Dà valori sbagliati in silenzio, con un chip in SystemVerilog legale che il convertitore accetta.
- Lo fa anche con il banco del repository e con un banco senza corse.
- `RISULTATI.md` r. 118-128 dice che sono scritte con `=` le uscite "che nel chip cambiano con `=` in un processo
  svegliato da un fronte". Come casi non coperti nomina solo `--fnx` e le espressioni. La docstring di
  `uscite_bloccanti` (r. 149-156) dice "un'assegnazione bloccante (ASSIGN ...)": non dice che le scritture attraverso
  gli argomenti non si vedono.
- Non è un passo indietro: anche il codice di 5921b194 contava solo `ASSIGN`. È la correzione dell'A1 del giro 6 che
  copre i blocchi ma non tutti i modi di scrivere.

**Correzione proposta:** contare le scritture come fa il convertitore. Nei processi con il fronte, ogni `VARREF`
(o `VARXREF`) con `access` `WR` o `RW` che non è il bersaglio di un `ASSIGNDLY` è una scrittura con `=` (copre anche
`ARG`, `++` e `+=`). Oppure fermarsi con un messaggio se un'uscita è scritta attraverso un argomento. Poi aggiungere
`c/t_ffout.sv` e `c/t_ffunc.sv` a `prova_vecchio.sh` con `banco/tb_bl.sv`.

Altre forme provate, che non danno errori:
- task con argomento `output` o `inout` (`t_task.v`, `t_taskout.sv`): il convertitore si ferma (J2, `llhd.prb`);
- funzione con valore di ritorno e argomento `inout` (`t_fret.sv`): il convertitore si ferma ("argomenti di uscita
  delle funzioni non supportati");
- task che aspetta il fronte (`t_taskwait.sv`): il convertitore si ferma (Q4).

### M1 (MEDIO). RISULTATI r. 123: "o la legge al fronte vede il valore nello stesso punto del passo del chip" non è vero per `bl_corpo` e `bl_sempre`, con un banco che legge l'uscita al fronte con `=`

**Dove:** `RISULTATI.md` r. 123-125, testo nuovo di questo diff: "Così chi usa l'uscita come clock (...) o la legge
al fronte vede il valore nello stesso punto del passo del chip (`chip/bl.v`, `bl_corpo.v`, `bl_sempre.v`, ...)".

**Prova:** `c/tb_corsa.sv` (prova del giro 6) legge q al fronte in due processi: `always @(posedge clk) s <= q;` e
`always @(posedge clk) s2 = q;`. Colonne: ciclo, q, s, s2.

| Chip del repository | Chip | Guscio | Esito |
| --- | --- | --- | --- |
| `chip/bl.v` | `1 01 01 00` | `1 01 01 00` | UGUALI (10 righe) |
| `chip/bl_corpo.v` | `1 01 01 01` | `1 01 01 00` | DIVERSE, 10 righe su 10 |
| `chip/bl_sempre.v` | `1 01 01 01` | `1 01 01 00` | DIVERSE, 10 righe su 10 |
| `chip/bl_ombra.v` | `1 01 00 00` | `1 01 00 00` | UGUALI |

Le corse sono in `p/bl-c`, `p/bl_corpo-c`, `p/bl_sempre-c` e `p/bl_ombra-c`.

Che cosa vuol dire:
- La colonna `s` (lettura con `<=`) ora è uguale. Con il codice di prima era diversa (giro 6, `p/k_ev-corsa`:
  guscio `1 01 00 00`).
- La colonna `s2` (lettura con `=`) resta diversa. In Verilator il processo del chip con `@(posedge clk)` nel corpo
  gira prima di quelli del banco. Il guscio invece scrive da un `always @(posedge clk)`, che gira dopo `s2 = q`.

**Perché MEDIO e non ALTO:** per lo standard `s2 = q` è una corsa (IEEE 1800 §4.7): tutti e due i valori sono
legali. Con i banchi senza corsa (`tb_bl.sv`, `#0`) guscio e chip sono uguali. Però il testo dice che "chi la legge al
fronte" vede il valore del chip, e per questi due chip con questo banco, che è comune, non è vero, in silenzio.

**Correzione proposta:** scrivere "chi la usa come clock, o la legge al fronte senza corsa (con `<=` o dopo un `#0`)".
Fra i limiti, scrivere che una lettura al fronte con `=` da un altro processo è una corsa, e che con il fronte nel
corpo del blocco il chip in Verilator e il guscio la risolvono in due modi diversi (`tb_corsa.sv`, colonna `s2`).

### B1 (BASSO). RISULTATI, "Tempo": il giro 6 è contato 50 minuti, ma il suo intervallo ne fa 45

**Dove:** `RISULTATI.md` r. 313-316: "correzioni del giro 6 dalle 17:30 alle 18:15 UTC circa ... circa 9 h 25 min
(1 h 45 + 1 h + 1 h 30 + 30 min + 1 h 15 + 45 min + 1 h 05 + 45 min + 50 min), l'86%".

**Prova:**
- Dalle 17:30 alle 18:15 sono 45 minuti. Il commit 83ce592e è delle 18:14:15 (`git log -1 --format=%ci`).
- Anche il giro 5 (dalle 16:22 alle 17:05) fa 43 minuti, e il testo ne conta 45.
- Con gli intervalli scritti: 105 + 60 + 90 + 30 + 75 + 45 + 65 + 43 + 45 = 558 min, cioè 9 h 18 min, l'85% di 11 h.
- La somma delle voci scritte nel testo (565 min, 9 h 25) torna, ma due voci non tornano con i loro orari.

**Perché BASSO:** sono 7 minuti, e la conclusione resta la stessa (sotto la forchetta 11-17 h).

**Correzione:** "circa 9 h 20 min (... + 43 min + 45 min), l'85%", oppure scrivere perché sono 50 minuti.

## Consigli (non sono rilievi)

- RISULTATI r. 129-131 sulla ripresa come ingresso (`.d(q)`) dice "come vuole lo standard per una corsa così (IEEE
  1800 §4.7)". Qui non è una corsa. Il processo non si ferma fra `q = ...` e `r <= d`, e la porta è
  un'assegnazione continua che si aggiorna in un evento a parte (§23.3.3, come scriveva il revisore esterno del
  giro 6). Quindi per lo standard `r` prende il valore vecchio, sempre. È più esatto citare §23.3.3 e togliere
  "corsa". Nessun numero cambia.
- La docstring di `uscite_bloccanti` dice "ASSIGN, non ASSIGNDLY". Dopo la correzione dell'A1 va aggiornata.

## Come ho seguito la skill

`gstack` (router), poi `review` con `full --all-specialists`.

**Primo lancio e prima parte:**
- Il primo lancio della skill (eseguita in un contesto suo) ha rivisto un diff diverso, `fase3/aws/raccogli.sh`, fuori
  dai bersagli. Il suo rilievo non lo riporto: non riguarda questo lavoro. Poi ho seguito a mano `review/SKILL.md`, le
  sezioni e l'elenco attivo stampato da `gstack-review-precision select`.
- `gstack-review-precision select --diff-base 5921b194 --all-specialists` ha dato:
  - `REVIEW_MODE: multi-agent`;
  - `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
    testing, maintainability, simplification, cross-cutting.`

**Gli specialisti:** questo agente non ha uno strumento per lanciare altri agenti. Li ho applicati io sui file dei
bersagli:
- data-migration, design, state-machines: non si applicano;
- api-contract: il contratto "uscite con `=` come nel chip" (A1, M1), e `bloccanti=None` (nessun altro chiamante);
- testing: i mutanti m1 e m2 sono presi da `prova_vecchio.sh`, e la prova che manca è quella dell'A1;
- security: `subprocess.run` con una lista, senza `shell=True`; nessun testo nuovo nel codice generato, tranne un
  commento fisso;
- performance: `_nodi` rivisita il sotto-albero di ogni processo. PicoRV32 è passato nella corsa da zero (775 s, come
  prima);
- maintainability: la docstring (consiglio);
- simplification: niente;
- cross-cutting ed edge-case (inline, con la lente "defensive-security and chaos engineer"): la ricerca sopra.

**Gli altri passi:**
- Gate: `gstack-gate-diff 5921b194`, sopra.
- QA funzionale: le corse in `p/`.
- Passo 4.8: `CODEX_MODE: not_installed`, quindi nessun revisore esterno dentro la skill. Il revisore esterno lo lancia
  il chiamante, a parte.
- Calibrazione: A1 è un difetto provato che dà valori sbagliati, quindi `CRITICAL` nella scala di gstack e ALTO nella
  scala del progetto (come l'A1 del giro 6). M1 e B1 sono INFORMATIONAL.
- `gstack-review-log --finish` con `issues_found`, `completed: true`.
- Nessuna correzione: la revisione è di sola lettura, come chiesto.

`Pre-Landing Review: 3 issues (1 critical, 2 informational)`.
