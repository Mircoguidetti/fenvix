# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 11 (23/12/2026)

**Bersaglio:** `git diff 7453f5fa bb31a52e -- lab/rtl-fpga/g1-g2`, cioè le correzioni del giro 10 (8 file, 260 righe
aggiunte e 42 tolte):
- `confronto_casuale.py` (nuovo). Prima di scrivere il guscio fa girare il chip in Verilator contro il suo FNX-IR
  nell'interprete della fase 1:
  - ingressi a caso, 2000 cicli, seme 7;
  - usa da fuori `fase1/banco/confronto.py`;
  - alla prima differenza ferma `genera.py`;
  - `--senza-confronto` salta il confronto, e lo scrive nel resoconto e nel modulo;
- `genera.py`:
  - `_intervallo` conta `EXTENDS` con il segno;
  - un `unique`/`priority` `case` con `default` e rami costanti diversi non ferma più;
- i chip nuovi `chip/tagliato.v` e `chip/caso_pieno.v` in `prova_vecchio.sh`;
- i testi di `RISULTATI.md`.

Stato del checkout: fra bb31a52e e HEAD `g1-g2`, `fase1` e `fase2` non cambiano (`git diff --quiet`).

Ho letto:
- i rapporti del giro 10 (`19-review-giro10.md`, `20-revisore-esterno-giro10.md`) e le loro prove;
- la corsa da zero `/home/claude/agw/g12r12`, compreso `vecchio-2`.

Non ho cambiato nessun file del repository, tranne questo rapporto. Le prove sono in `/home/claude/agw/rev-g12-gstack11/`:
- `s/gen.sh CHIP TOP [opzioni]`: solo `genera.py` del repository. Stampa il codice di uscita e le righe chiave, e
  copia il log in `p/log-*`;
- `s/conf.sh NOME CHIP BANCO TOP [opzioni]`: genera il guscio, poi costruisce con Verilator 5.054
  (`--binary --x-initial 0 --x-assign 0`) il chip e il guscio con lo stesso banco, e confronta le tracce;
- `s/stretti.py TOP FILE`: lo stesso confronto di `confronto_casuale.confronta`, ma stampa anche quello che il
  resoconto non dice:
  - i nomi mai confrontati in modo stretto (`mai_stretti`);
  - i bit-ciclo stretti e quelli X;
  - i cicli fuori dal reset;
- `vecchio/g1-g2/genera.py`: il `genera.py` di 7453f5fa, con `fase1` e `fase2` del repository;
- `c/`: i miei chip e i chip del revisore gstack del giro 10. `ce/`: i chip del revisore esterno del giro 10;
- `p/`: le corse; `pv/`: `prova_vecchio.sh` rifatto.

Le cartelle `obj-*` sono cancellate.

## Esito: NON PULITO (0 CRITICO, 1 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 1 (A1) |
| MEDIO | 2 (M1, M2) |
| BASSO | 1 (B1) |

In breve:
- I rilievi del giro 10 sono corretti, e le correzioni li prendono tutti. Ho rifatto gli 11 chip: si fermano tutti fra
  il ciclo 0 e il 16.
- Il confronto a ingressi a caso è fatto bene nella parte che usa la fase 1:
  - due Verilator con X diverse;
  - copertura dei nomi;
  - cartella temporanea cancellata;
  - il FNX-IR non cambia: `.fnxm` e `.fnx` sono uguali con e senza confronto.
- Ma il reset si sceglie dal nome, e un reset attivo basso che non finisce in `n` (per esempio `rst_ni`) tiene il chip
  in reset il 98% dei cicli. Il confronto allora dice "2000 cicli uguali", e il guscio dà valori diversi dal chip in
  silenzio (A1).
- Nuova fermata per sbaglio: un registro dentro un blocco `generate` ferma `genera.py` con il messaggio "danno valori
  diversi". Ma i valori sono uguali: è la mappa dei nomi della fase 1 che non lo traduce (M1).
- Il resoconto dice "142 registri e 1 memorie confrontati a ogni fronte" per PicoRV32. Ma la memoria (`cpuregs`) e 6
  registri non sono mai confrontati davvero, perché sono sempre X (M2).
- Con `--cicli-confronto 0` il resoconto dice "1 cicli uguali" (B1).
- I numeri di `RISULTATI.md` tornano con i file dei risultati.

## I rilievi del giro 10: sono corretti? Le correzioni li prendono?

Ho rifatto gli 11 chip dei due revisori con `genera.py` di bb31a52e e `--accetta-rapporto`. Così il controllo del
sorgente non si ferma prima, e si vede il confronto (`p/giro10-11.txt`):

| Chip | Rilievo del giro 10 | Ora |
| --- | --- | --- |
| `sg2`, `sg3`, `sgw` | A1 gstack: indice con segno | senza `--accetta-rapporto`: fermati dal controllo `EXTENDS`. Con `--accetta-rapporto`: fermati dal confronto al ciclo 2, 6, 4 |
| `sgm` | A1 gstack: memoria con indice con segno | fermato dal confronto al ciclo 2 (anche senza `--accetta-rapporto`): interprete `0x66`, Verilator `0xee` |
| `o7`, `o8`, `o10`, `o11` | A1 esterno: indice già tagliato | fermati al ciclo 1, 1, 3, 5 |
| `a5`, `a9`, `a10` | A2 esterno: `(* full_case *)` | fermati al ciclo 0, 16, 12 |
| `ud.sv` | M1 gstack: `unique case` con `default` | non si ferma più. Il guscio dà la traccia del chip (`UGUALI (60 righe)`) |

I rilievi erano corretti (riprovati dai revisori del giro 10 con le tracce). Ora si fermano tutti, "fra il ciclo 0 e
il 16" come dice `RISULTATI.md`.

Anche `ce/o3.v` (`reg [15:8] v; v[d[2:0] + 6'd40]`) si ferma al ciclo 1.

Controprove, che devono restare come sono:
- Restano fermati con "case unique": `ucz.sv` (`casez`), `uci.sv` (rami variabili), `ui0.sv` (`unique0 if`) e
  `ufn.sv` (`unique case` senza `default` in una funzione).
- `ce/u1.sv` (`unique case` con `default` in una funzione) e due forme lowRISC che ho scritto non si fermano:
  - `c/ue.sv`: macchina a stati con `enum` e `unique case` con `default`;
  - `c/ul.sv`: rami `localparam`.

  `ue` dà la traccia del chip.
- `sg1.v` (indice con segno della stessa larghezza, senza `EXTENDS`) passa: "2000 cicli uguali".

B1 e B2 del giro 10 (22 chip, 107%) sono corretti nel testo.

## Il confronto è fatto bene?

**Banco.** Gli ingressi sono a caso su tutte le porte, con il seme fisso. `osserva` e `usate` sono vuote, come deve
essere per un banco che non guarda le uscite. Il clock lo salta `imposta` in tutti e due i Verilator.

**X.** I due Verilator sono costruiti come in `fase2/modello/confronto_verilator.py`:
- `x_assign='0'`;
- `x_assign='1'` con `x_initial='unique'` e `rand_reset=1`.

Il confronto è stretto sui bit uguali nei due, come nella fase 1.

**Copertura dei nomi.** La fa `Mappa` della fase 1. Un nome che non si traduce ferma il confronto (vedi M1).

**Cartelle temporanee.** `tempfile.TemporaryDirectory`, cancellata anche con un errore. Dopo le mie ~40 corse non
resta nessuna `fnx_confronto_*` in `/tmp`.

**Il FNX-IR non cambia.** `c/me.v` con e senza `--senza-confronto` (`p/mut-*`) dà:
- `.fnxm` con lo stesso sha256 `f358fb4e…`;
- `.fnx` uguale (`cmp`);
- il modulo diverso solo nel percorso.

Anche lo sha256 di PicoRV32 in `risultato-rifai.txt` è lo stesso del giro 9. `sys.path[:0]` mette davanti
`fase1/fnxir` e `fase1/banco`, ma nessun nome di modulo si scontra con quelli di `g1-g2` e `fase2`.

**Messaggi.**
- Una differenza dà "ciclo N: registro … diverso su bit stretti: interprete …, verilator …" e il consiglio
  `--senza-confronto`. Va bene.
- Un Verilator che non si costruisce dà "Verilator del confronto non si costruisce" (`bl_corpo`). Va bene.
- Una fermata per copertura dei nomi dice invece che i valori sono diversi (M1).

**Chip normali che passano** (`p/varie1.txt` e le corse sopra):
- `n2`, `n3`;
- `sub.v` (registro in un sottomodulo);
- `me.v` (memoria con reset `rst`);
- `nu.v` (ingresso non usato);
- `ud`, `ue`, `ul`, `sg1`.

**Il reset:** vedi A1.

## Rilievi nuovi (con la prova)

### A1 (ALTO). Un reset attivo basso che non finisce in `n` tiene il chip in reset il 98% dei cicli: il confronto dice "2000 cicli uguali" e il guscio dà valori diversi dal chip in silenzio

`confronto_casuale.py` r. 34 sceglie il valore attivo del reset solo dalla fine del nome:

```
    return 0 if b.endswith(('n', '_n', '_b')) and not b.endswith('reset') else 1
```

Con r. 53 (`attivo = k < 3 or self.r.random() < 0.02`) un reset preso con il verso sbagliato vale "non attivo" solo
nel 2% dei cicli. Quindi il chip sta in reset quasi sempre.

Ecco come `_reset` legge alcuni nomi comuni (comando in `s/`, stampato da Python):

| Nome | `_reset` | Vero verso | Effetto |
| --- | --- | --- | --- |
| `rst_n`, `rstn`, `resetn`, `reset_n`, `rst_b` | 0 | basso | giusto |
| `rst_ni`, `rst_n_i`, `arst_ni` | 1 | basso (`_n` attivo basso, `_i` ingresso: lo dice la guida di stile di lowRISC) | sbagliato |
| `nrst`, `n_rst`, `rst_l`, `resetb`, `rstb` | 1 | basso | sbagliato |
| `rst_in`, `reset_in` | 0 | alto (finisce in `n` per `_in`) | sbagliato |
| `first`, `burst` | 1 | non sono reset | presi come reset: valgono 0 nel 98% dei cicli |

**Prova.** `c/rr_rst_n.v` e `c/rr_rst_ni.v` sono lo stesso chip, cambia solo il nome del reset:
- reset sincrono attivo basso;
- un contatore che arriva a 7;
- poi un `(* parallel_case, full_case *) case (1'b1)` con lo `w = 8'h00` prima, come `chip/caso_pieno.v`, cioè la
  differenza A2 del revisore esterno del giro 10.

Risultati:
- `rr_rst_n.v`: `genera.py` rc 1, "ciclo 12: registro q diverso su bit stretti: interprete 0x22, verilator 0x0". Va
  bene.
- `rr_rst_ni.v`: `genera.py` rc 0. Il resoconto dice "niente che vada diverso" e "confronto con Verilator a ingressi a
  caso: 2000 cicli uguali con ingressi a caso (seme 7), 2 registri e 0 memorie confrontati a ogni fronte".
- `s/stretti.py top1 c/rr_rst_ni.v`: `rst_ni` vale 0 (chip in reset) in 1.954 cicli su 2.000. Con `rst_n` il chip è
  fuori dal reset in 10 dei 13 cicli prima della differenza.
- Banco normale `c/tbr_rst_ni.sv` (reset per 3 cicli, poi libero), `s/conf.sh rr_ni` (`p/rr_ni`):
  - riga 13: chip `13 af 00`, guscio `13 af 22`;
  - poi altre righe diverse (`DIVERSE`).

**Perché ALTO.**
- Dà valori sbagliati in silenzio.
- Il resoconto e il modulo dicono "2000 cicli uguali": il controllo che dovrebbe proteggere dice che va bene.
- La differenza si tocca subito: ciclo 12 con il reset preso nel verso giusto. Non è una differenza che gli ingressi a
  caso non toccano.
- È proprio la protezione che `RISULTATI.md` dà per i casi A1 e A2 del giro 10 ("per questi c'è il confronto a
  ingressi a caso"). Per un chip così il rilievo A2 del giro 10 si riapre.
- `RISULTATI.md` scrive la regola ("attivo basso se finisce in n"), ma non il suo effetto: un reset con il verso
  sbagliato tiene il chip in reset e toglie quasi tutto il confronto, e il resoconto lo dà per fatto. Quindi non lo
  conto come limite scritto.

**Perché non di più, e il limite del voto.** La guida di stile di lowRISC
([VerilogCodingStyle.md](https://github.com/lowRISC/style-guides/blob/master/VerilogCodingStyle.md)) usa `rst_ni`, ma
con il reset asincrono. Quel reset `genera.py` lo ferma già ("più di un fronte"). Il caso vuole insieme:
- un reset sincrono con uno di quei nomi;
- una delle cose che il convertitore traduce diverso.

È lo stesso tipo di rarità dell'A1 del giro 10 (indice con segno più stretto del vettore), che è stato contato ALTO
per la stessa ragione: valori sbagliati in silenzio con un chip legale. Se il chiamante pesa la rarità di più, il voto
più basso difendibile è MEDIO.

**Come si sistema (consiglio, non provato).**
- Non indovinare il verso dal nome. Per esempio, fare il confronto con tutte e due le scelte. Oppure scegliere il
  verso per cui i registri del chip cambiano più spesso.
- In ogni caso, scrivere nel resoconto e nel modulo il nome del reset, il verso preso e quanti cicli il chip è stato
  fuori dal reset. Fermarsi, o avvisare, se sono pochi (per esempio meno del 50%).
- Aggiungere `rr_rst_ni.v` a `prova_vecchio.sh`.

### M1 (MEDIO). Un registro dentro un blocco `generate` ferma `genera.py` con "danno valori diversi", ma i valori sono uguali

La mappa dei nomi della fase 1 non traduce i registri dentro un blocco `generate`. È un limite scritto in
`fase1/banco/confronto.py` r. 12-13: "un registro dentro un blocco generate con nome ha in FNX-IR un nome con il punto
(`g_0.r`) che la mappa non traduce: il confronto si ferma per copertura (H5)".

`confronto_casuale.py` r. 80-83 trasforma ogni `Differenza` in "il chip in Verilator e il suo FNX-IR danno valori
diversi con ingressi a caso", anche quando è solo la copertura dei nomi.

**Prova** (`p/log-gb.v-top1`, `p/log-gi.v-top1`):
- `c/gb.v`: `for (i = 0; i < 2; i = i + 1) begin : g reg [3:0] r = 4'd0; always @(posedge clk) r <= d[i*4 +: 4] +
  4'd1; end`, con `q <= {g[1].r, g[0].r}`. Risultato: `genera.py` rc 1, "danno valori diversi … copertura dei nomi
  sotto il 100% (H5): mancano in Verilator ['g_0.r', 'g_1.r']".
- `c/gi.v` (`generate if` senza nome): lo stesso, con `['genblk1.r']`.
- Con `--senza-confronto` il guscio dà la traccia del chip, per tutti e due (`s/conf.sh gb`, `s/conf.sh gi`:
  `UGUALI (60 righe)`).
- Il `genera.py` di 7453f5fa (`vecchio/`) li faceva tutti e due: rc 0, "niente che vada diverso". Quindi la correzione
  ferma chip che prima andavano.

**Perché MEDIO.** È una fermata prudente con un messaggio, quindi non più di MEDIO. Ma:
- è una forma comune: un blocco `for` con `generate` che contiene registri;
- il messaggio è falso: dice valori diversi;
- `RISULTATI.md` dice che il confronto "passa sui chip normali" e scrive come limite solo i chip che il Verilator della
  fase 1 non costruisce.

**Come si sistema (consiglio).**
- Separare la copertura dei nomi dalle differenze di valore, nel messaggio e nel testo.
- Scrivere il limite in `RISULTATI.md`, o tradurre i nomi `g_0.r` in `g[0].r` / `genblk1.r` prima della `Mappa`
  (fuori dalla fase 1, come `nomi_firtool.py`).

### M2 (MEDIO). "142 registri e 1 memorie confrontati a ogni fronte": la memoria e 6 registri di PicoRV32 non sono mai confrontati, e il resoconto non lo dice

`fase1/banco/confronto.py` rende `mai_stretti`, con il commento "nomi mai confrontati in modo stretto (sempre X in
Verilator): il chiamante deve dichiararli". `confronto_casuale.py` r. 87-88 usa solo `cicli`, `registri_confrontati` e
`memorie_confrontate`. Gli altri chiamanti del progetto invece li dichiarano (`gemmini/classifica_mai_stretti.py`).

**Prova** (`s/stretti.py picorv32 …/picorv32.v`, lo stesso confronto, 39 s):

```
cicli 2000 registri 142 memorie 1
bit-ciclo stretti 1670360 X 2517640
mai_stretti 13 ['cpuregs', 'dbg_rs1val', 'dbg_rs2val', 'mem_wdata', 'reg_op1', 'reg_op2', 'reg_sh',
  'uscita mem_la_wdata', 'uscita mem_wdata', 'uscita pcpi_insn', 'uscita pcpi_rs1', 'uscita pcpi_rs2', 'uscita trace_data']
```

Quindi l'unica memoria (`cpuregs`, il banco dei registri) non è mai confrontata su nessun bit, e il 60% dei bit-ciclo
è X. Ma il resoconto, il modulo e `RISULTATI.md` ("PicoRV32: 2000 cicli uguali, 142 registri e 1 memoria") dicono che
è confrontata a ogni fronte.

**Perché MEDIO e non ALTO.** Non cambia un numero misurato e non dà da solo valori sbagliati. Ma dice al lettore che la
protezione copre parti che non copre. E il patto della funzione della fase 1 chiede di dirlo.

**Come si sistema.** Scrivere nel resoconto e nel modulo i nomi `mai_stretti` (o quanti sono, e la parte X dei
bit-ciclo), e correggere la frase di `RISULTATI.md`.

### B1 (BASSO). `--cicli-confronto 0` (o negativo) non fa nessun ciclo, ma il resoconto dice "1 cicli uguali"

`fase1/banco/confronto.py` rende `k + 1` con `k = 0` quando `range(cicli)` è vuoto. `confronto_casuale.py` lo copia
nel testo.

**Prova:** `s/gen.sh c/sg1.v "" --cicli-confronto 0` e `--cicli-confronto -5` danno tutti e due rc 0 con "confronto con
Verilator a ingressi a caso: 1 cicli uguali".

**Come si sistema:** in `main`, `--cicli-confronto` deve essere almeno 1 (`ap.error`).

## Le correzioni hanno rotto qualcosa?

**`prova_vecchio.sh` rifatto** (`pv/`, `p/pv.out`, 3.000 cicli, 8 min 38 s): `esito: 0`. Il testo, tolti i percorsi,
è uguale a `g12r12/vecchio-2/prova_vecchio.txt` (`diff` vuoto).

**`.fnxm` e `.fnx`** uguali con e senza confronto (sopra).

**Il cambio di `controlla_albero` per `unique`** lascia fermati i casi che falliscono davvero (`ucz`, `uci`, `ui0`,
`ufn`, sopra).

**`EXTENDS`**, controprove:
- non ferma `sg1` (indice con segno della stessa larghezza);
- non ferma `n2` e `n3` (`w[d[1:0]*8 +: 8]`, `w[8*b +: 8]`);
- non ferma PicoRV32: il resoconto della corsa da zero dice "niente che vada diverso".

**Non è di questo diff, solo per chi viene dopo.** Una porta che si chiama come una parola del C++ (`c/kw.v`, porta
`switch`):
- ferma il confronto ("porte diverse … `__SYM__switch`");
- con `--senza-confronto` è il guscio a non costruirsi (errore di `make`).

C'era già prima, e si ferma con un errore. Non lo conto.

## I numeri tornano?

- `risultati/risultato-rifai.txt` contro `g12r12/risultato.txt`:
  - cambiano solo la nota sulla riga `vecchio`, la riga `vecchio-2` e la sezione `prova_vecchio`;
  - la sezione `prova_vecchio` è uguale a `g12r12/vecchio-2/prova_vecchio.txt` (`diff` vuoto);
  - `vecchio-2.log` dice `real 7m37` = 457 s, e uscita 0.
- 358 + 411 + 84 + 146 + 73 + 68 + 545 + 776 = 2.461 s. `risultato.txt` è delle 23:36:35, meno 2.461 s fa le 22:55:34:
  "22:55-23:36" torna. `rifai_g12.sh` dice "31-42 minuti": 2.461 s sono 41 min, torna.
- "Rispetto alla corsa del giro 9 cambiano …": il `diff` fra `g12r11` e questa corsa, tolti percorsi e tempi, dà solo
  queste righe, e torna:
  - `tagliato`, `caso_pieno`;
  - `bl_corpo` con e senza confronto;
  - le due righe di `mem_fuori`;
  - la riga del confronto di PicoRV32;
  - gli esiti.
- "ciclo 3 e ciclo 5" (`tagliato`, `caso_pieno`), "ciclo 9" (`mem_fuori`) e "142 registri e 1 memoria" sono nel file
  dei risultati. Ma su cosa vuol dire "1 memoria" vedi M2.
- "circa 22 s l'uno": io misuro 27 s per `sg1.v` e `me.v` con il confronto, contro 2 s senza, sulla macchina condivisa
  con un'altra revisione. L'ordine di grandezza torna.
- Il tempo:
  - 708 + 74 = 782 min, circa 13 h;
  - 782 / 660 = 118,5%, quindi "118%" torna;
  - 22:36-23:50 sono 74 min. Il commit bb31a52e è delle 23:45:53, quindi "circa" torna.
- Tabella dei giri, riga 10: i voti sono quelli dei rapporti 19 e 20.

## Come ho seguito la skill

Ho usato `gstack` (il router), poi `review` con `full --all-specialists`, seguendo `review/SKILL.md`,
`sections/full-workflow.md` e `sections/review-army.md`.

**Comandi della skill:**
- `gstack-skill-start --skill review`.
- `gstack-review-log --start review` e `--start edge-case-audit`.
- `gstack-review-precision select --diff-base 7453f5fa --all-specialists --markers` ha dato:
  - `REVIEW_MODE: multi-agent`;
  - `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
    testing, maintainability, simplification, cross-cutting.`
- Il diff di quel comando arriva fino al HEAD, quindi tocca anche `lr10-fnxir`, `n5-clock` e `quota-scambio`. Ho
  rivisto solo il bersaglio, `git diff 7453f5fa bb31a52e -- lab/rtl-fpga/g1-g2`: 8 file. Ho controllato che sia
  quello della domanda.
- Le richieste di aggiornamento, di telemetria e di learnings fra progetti chiedono una risposta della persona. Le ho
  lasciate senza risposta, e nessuna impostazione è cambiata.

**Gli specialisti:** questo agente non ha uno strumento per lanciare altri agenti. Li ho applicati io sui file del
bersaglio:
- data-migration, design, state-machines: non si applicano.
- api-contract: il patto è "il guscio come il chip, o una fermata con un messaggio". Lo rompe A1. M1 è una fermata con
  un messaggio falso. B1 è un'opzione senza controllo.
- testing: i casi nuovi di `prova_vecchio.sh` hanno ognuno il suo `|| esito=1`, compresi `tagliato`, `caso_pieno`,
  `bl_corpo` e il "2000 cicli uguali" di `vecchio`, `tipi`, `pos` e `bl`. Mancano una prova di A1 e una di M1.
- security: `subprocess` con una lista. Il testo del confronto va in un commento `//` del modulo senza a capo. Il
  percorso dei moduli della fase 1 non fa ombra a nessun modulo.
- performance: circa 25 s in più per ogni `genera.py --verilog`, scritto.
- maintainability e simplification: niente oltre a M1 e M2.
- cross-cutting ed edge-case (inline, con la lente "defensive-security and chaos engineer"): `EDGE-CASE AUDIT
  (inline):` ha trovato A1 (verso del reset dal nome), M1 (`generate`), M2 (`mai_stretti`) e B1 (0 cicli).

**Gli altri passi:**
- Gate (`gstack-gate-diff 7453f5fa`): `listed=11 eligible=11 inspected=11 unread=0 tagged={RH-13:11}`. Le due righe in
  `g1-g2` sono il percorso dei moduli in `confronto_casuale.py` e l'`import` in `genera.py`, senza ombre (provato).
  `prova_vecchio.sh` cambia un atteso: `mem_fuori` con `--accetta-rapporto` ora si deve fermare. È più stretto, e la
  forma vecchia resta provata con anche `--senza-confronto`. Quindi `Gate edits: none in g1-g2 that relax a check`.
- Termini vietati: `none`.
- Passo 4.8: `gstack-codex-probe preflight` dà `CODEX_MODE: not_installed`, quindi nessun revisore esterno dentro la
  skill. Il revisore esterno lo lancia il chiamante, a parte.
- Gate di precisione (`gstack-review-precision gate --read-only --diff-base 7453f5fa`, con `s/finding.jsonl`):
  - `[CRITICAL] (confidence: 9/10, blocking: yes) confronto_casuale.py:34` (A1);
  - tre `INFORMATIONAL`: `:82` (M1), `:87` (M2, B1).
- Calibrazione: A1 è un difetto provato, `CRITICAL` nella scala di gstack e ALTO in quella del progetto (valori
  sbagliati in silenzio, come A1 del giro 10). M1, M2 e B1 sono INFORMATIONAL.
- Ricerca sul web (WebFetch, Aside non c'è): solo la guida di stile di lowRISC per i nomi dei reset, senza nomi del
  progetto.
- `gstack-review-log --finish` (review ed edge-case-audit) con `issues_found`, `completed: true`.
- Nessuna correzione nel repository: la revisione è di sola lettura, come chiesto.

`Pre-Landing Review: 4 issues (1 critical, 3 informational)`
- `[CRITICAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/confronto_casuale.py:34 — verso del reset dal nome: rst_ni, nrst,
  rst_l, rstb, rst_in presi al contrario, chip in reset il 98% dei cicli, "2000 cicli uguali" e guscio diverso dal chip
  in silenzio`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/confronto_casuale.py:82 — registro in un blocco generate:
  fermata con "danno valori diversi" per la sola copertura dei nomi; prima il guscio si faceva ed era uguale`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/confronto_casuale.py:87 — mai_stretti non detti: cpuregs e 6
  registri di PicoRV32 mai confrontati, il resoconto dice "1 memorie confrontati a ogni fronte"`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/confronto_casuale.py:87 — --cicli-confronto 0 dà "1 cicli
  uguali"`

`Gate edits: none in g1-g2 that relax a check`
