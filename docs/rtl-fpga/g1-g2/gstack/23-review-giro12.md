# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 12 (23/12/2026)

**Bersaglio:** `git diff bb31a52e bba572c7 -- lab/rtl-fpga/g1-g2`. Sono le correzioni del giro 11: 7 file, 239 righe
aggiunte e 70 tolte.
- `confronto_casuale.py`:
  - tre corse da 2000 cicli: una con ogni bit a caso, una con i reset attivi alti, una con i reset attivi bassi;
  - il reset si riconosce dal nome con l'espressione `RESET`;
  - prima di ogni corsa, 6 cicli non confrontati con i reset a 0 e poi a 1;
  - confronto solo sulle uscite quando la fase 1 non sa nominare i registri (H5);
  - i nomi mai confrontati in modo stretto vanno nel resoconto;
  - `cicli < 1` ferma il confronto;
- i chip nuovi `chip/reset_ni.v` e `chip/generato.v` in `prova_vecchio.sh`;
- `rifai_g12.sh`: cambia solo un commento;
- `RISULTATI.md` e `risultati/risultato-rifai.txt`.

Stato del checkout: fra bba572c7 e HEAD le cartelle `g1-g2`, `fase1` e `fase2` non cambiano (`git diff --quiet`).

Non ho cambiato nessun file del repository, tranne questo rapporto. Le prove sono in `/home/claude/agw/rev-g12-gstack12/`:
- `s/gen.sh` e `s/conf.sh`: gli script del giro 11, con i percorsi cambiati;
- `c/` e `ce/`: i chip dei due revisori del giro 11, più i miei;
- `ce10/`: i chip del revisore esterno del giro 10;
- `b/`: i miei banchi;
- `p/`: le corse;
- `pv/`: `prova_vecchio.sh` rifatto.

Le cartelle `obj-*` sono cancellate. In `/tmp` non resta nessuna `fnx_confronto_*`.

## Esito: PULITO (0 CRITICO, 0 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 (M1) |
| BASSO | 2 (B1, B2) |

In breve:
- I rilievi del giro 11 sono corretti, e le correzioni li prendono tutti. Ho rifatto i loro casi (sotto).
- Le correzioni non rompono niente:
  - `prova_vecchio.sh` rifatto dà `esito: 0`, con un testo uguale a quello di `g12r14`;
  - gli 11 chip del giro 10 si fermano agli stessi cicli;
  - 9 chip normali passano, e nessuno si ferma per sbaglio.
- Il confronto lascia passare in silenzio un caso comune: i nomi di reset di AMBA (`ARESETn`, `PRESETn`, `HRESETn`,
  `S_AXI_ARESETN` dei modelli AXI di Vivado). Questi nomi non si riconoscono come reset (M1). Il limite c'è in
  `RISULTATI.md` ("un reset con un nome che non si riconosce"), ma il caso è comune e la differenza si tocca subito.
  Per questo lo conto MEDIO e non lo lascio fra i limiti.
- Due reset di verso opposto nello stesso chip tengono il chip in reset in tutte e due le corse con i reset (B1).
  È raro.
- Una frase di `RISULTATI.md` riporta i numeri di PicoRV32 del giro 11 ("6 registri e 6 uscite"), non quelli della
  corsa nuova (B2).
- Gli altri numeri di `RISULTATI.md` tornano con i file dei risultati.

## I rilievi del giro 11: sono corretti? Le correzioni li prendono?

| Rilievo del giro 11 | Caso rifatto | Ora |
| --- | --- | --- |
| A1 (tutti e due i revisori): verso del reset preso dal nome | `c/rr_rst_ni.v` (gstack) e `ce/rn_rst_ni.v` (esterno), con il guasto dopo 7 cicli fuori dal reset | si fermano tutti e due: rc 1, corsa "a caso", ciclo 462, "interprete 0x22, verilator 0x0" (`p/r1.txt`, `p/r2.txt`) |
| A1, con il guasto dopo 15 cicli | `chip/reset_ni.v` | si ferma nella corsa "reset attivi bassi" al ciclo 27 (`pv/prova_vecchio.txt`) |
| M1 gstack: registri in un `generate` | `c/gb.v`, `c/gi.v` | rc 0, "SOLO SULLE USCITE" (`p/r3.txt`, `p/r4.txt`) |
| M2 gstack: `mai_stretti` non detti | PicoRV32 in `risultato-rifai.txt` | il resoconto dà la percentuale e i nomi per ognuna delle tre corse |
| B1 gstack: `--cicli-confronto 0` | `c/sg1.v` con 0 e con -3 | rc 1, "cicli del confronto: 0, ne serve almeno 1". Con 1 dà "1 cicli uguali", ed è giusto |

I rilievi del giro 11 erano corretti: i revisori li avevano provati con le tracce, e io li ho rifatti.

**Il ripiego sulle sole uscite trova ancora le differenze.**
- `c/gen_cp.v` ha un `generate` e il `(* full_case *)` di `chip/caso_pieno.v` in un registro interno che arriva
  all'uscita.
- Risultato: rc 1, "ciclo 7: uscita q diversa su bit stretti".

**I nomi del giro 11 si riconoscono tutti.**
- Da `RESET` (stampato da Python):
  - presi come reset: `rst_ni`, `nrst`, `n_rst`, `rst_l`, `rstb`, `resetb`, `rst_in`, `i_rst_n`, `ap_rst_n`, `axi_resetn`;
  - non presi: `burst`, `first`.
- Il verso non si indovina più dal nome: le due corse con i reset lo provano tutti e due.

## Rilievi nuovi (con la prova)

### M1 (MEDIO). I nomi di reset di AMBA non si riconoscono: con `S_AXI_ARESETN`, `aresetn`, `presetn`, `hresetn` il confronto dice "2000 cicli uguali" e il guscio dà valori diversi dal chip

`confronto_casuale.py` r. 35:

```
RESET = re.compile(r'(^|[_\d])n?(rst|reset)', re.IGNORECASE)
```

L'espressione vuole `rst` o `reset` all'inizio del nome, o dopo `_` o una cifra, con al più una `n` davanti. Con una
lettera davanti non lo prende, e i nomi di reset di AMBA hanno proprio una lettera davanti:
- `ARESETn` (AXI);
- `PRESETn` (APB);
- `HRESETn` (AHB);
- `S_AXI_ARESETN`, `m_axis_aresetn` (i modelli AXI di Vivado).

Anche `arst_n`, `areset`, `srst`, `sreset` non si riconoscono (`p/`, stampa di Python). Un chip con un reset così ha
solo la corsa "a caso", dove il reset vale 0 o 1 a caso, al 50%. In 2000 cicli il tratto più lungo fuori dal reset è
di circa 11 cicli (circa log2 2000).

**Prova.** Ho preso `chip/reset_ni.v` del repository e ho cambiato solo il nome del reset (`c/rn_<nome>.v`):

| Nome | `genera.py` |
| --- | --- |
| `rst_ni` (il chip del repository) | rc 1, corsa "reset attivi bassi", ciclo 27 |
| `S_AXI_ARESETN`, `aresetn`, `presetn`, `hresetn` | rc 0, "reset riconosciuti nessuno; a caso: 2000 cicli uguali, 2 registri e 0 memorie a ogni fronte" (`p/a_*.txt`) |

Banco normale `b/tb_axi.sv` (reset per 3 cicli, poi `d` che sale di 1), chip contro guscio (`s/conf.sh axi`,
`p/axi`): `DIVERSE`. Riga 21: chip `21 d=15 q=00`, guscio `21 d=15 q=22`. Le differenze si ripetono dopo.

**Quanto è comune.** Nei modelli AXI4-Lite di Vivado il reset `S_AXI_ARESETN` è sincrono:
`always @( posedge S_AXI_ACLK ) ... if ( S_AXI_ARESETN == 1'b0 )`. È quindi il caso che `genera.py` non ferma come
reset asincrono. Si vede per esempio in un file di un corso del MIT che segue il modello
([good_axi_lite.v](https://rfsoc.mit.edu/6S965/_static/F24/assignments/week02/pynq_02/good_axi_lite.v)), e
`S_AXI_ARESETn` è il nome delle porte delle IP di AMD ([PG016](https://docs.amd.com/r/en-US/pg016_v_tc/S_AXI_ARESETn)).
Il prodotto è un simulatore su FPGA, quindi i chip dei clienti avranno spesso porte AXI.

**Perché MEDIO e non ALTO.**
- `RISULTATI.md` r. 224-225 scrive il limite e il suo effetto, e il testo è vero: "Un reset con un nome che non si
  riconosce riceve solo bit a caso: allora il chip esce dal reset solo per pochi cicli di fila". La regola dei nomi è
  scritta (r. 199-201).
- Il resoconto e il modulo scrivono "reset riconosciuti nessuno". Chi legge può accorgersene, anche se `genera.py` non
  si ferma.
- Il guasto vuole anche una delle cose che il convertitore traduce diverso (come `(* full_case *)`), e queste sono rare.

Non lo lascio però fra i limiti scritti, per l'eccezione della regola: il caso è comune (i nomi standard di AMBA) e
facile da toccare (ciclo 27 con il reset riconosciuto). Se il chiamante pesa di più la frequenza dei nomi AXI, il voto
più alto difendibile è ALTO. È lo stesso tipo di caso dell'A1 del giro 11, che era ALTO perché non era scritto.

**Come si sistema (consiglio, non provato).** Il verso ora si prova nei due modi, quindi riconoscere un ingresso in
più per sbaglio costa solo tempo. Per esempio:
- prendere ogni ingresso di 1 bit che contiene `rst` o `reset`, in qualsiasi punto del nome (anche `burst`: costa
  solo due corse in più);
- oppure aggiungere una lettera davanti, `(^|[_\d]|[a-z])`.

Poi aggiungere `S_AXI_ARESETN` a `prova_vecchio.sh`.

### B1 (BASSO). Due reset di verso opposto: tutte e due le corse con i reset tengono il chip in reset, e il guscio può dare valori diversi in silenzio

`confronto_casuale.py` r. 164 mette tutti i reset riconosciuti insieme alti o insieme bassi:

```
corse = [('a caso', None)] + ([('reset attivi alti', {n: 1 for n in rst}), ('reset attivi bassi', {n: 0 for n in rst})]
```

Prendiamo un chip con `rst_ni` (attivo basso) e `sw_reset_i` (un reset da programma, attivo alto):
- nella corsa "alti" è in reset `rst_ni`, al 98%;
- nella corsa "bassi" è in reset `sw_reset_i`, al 98%;
- nella corsa "a caso" il chip è fuori dal reset solo nel 25% dei cicli.

**Prova.**
- `c/rn_soft.v` è `chip/reset_ni.v` con un ingresso `sw_reset_i` in più: `if (!rst_ni || sw_reset_i)` reset.
- `genera.py`: rc 0, "reset riconosciuti ['rst_ni', 'sw_reset_i'] ...", tre corse da 2000 cicli uguali.
- Banco normale `b/tb_soft.sv` (`sw_reset_i` = 0), `s/conf.sh soft`: `DIVERSE`. Riga 21: chip `q=00`, guscio `q=22`.

**Perché BASSO.**
- Due reset di verso opposto nello stesso modulo sono rari:
  - i reset in più di lowRISC (`rst_shadowed_ni`, `rst_aon_ni`) hanno lo stesso verso;
  - un reset da programma di solito è un registro interno, non una porta.
- Rientra nel limite scritto "una differenza che gli ingressi a caso non toccano in 2000 cicli".
- Ma `RISULTATI.md` (r. 201-202, "una con il verso alto e una con il verso basso") non dice che i versi diversi fra due
  reset non si provano, e il guasto si tocca subito con i versi giusti. Per questo lo segnalo.

**Come si sistema.** Una corsa per ogni reset, con quel reset raro e gli altri fuori dal reset nei due versi, oppure
tutte le combinazioni fino a 2-3 reset. Se no, scriverlo come limite.

### B2 (BASSO). `RISULTATI.md` r. 213-214 riporta i numeri di PicoRV32 del giro 11, non quelli della corsa nuova

Il testo dice: "in PicoRV32 la memoria `cpuregs`, senza valore iniziale, non è mai confrontata in modo stretto, e così
6 registri e 6 uscite".

I numeri del giro 11 (13 nomi: `cpuregs`, 6 registri e 6 uscite) erano di una sola corsa. In
`risultati/risultato-rifai.txt` ora le corse sono tre:

| Corsa | Nomi mai stretti |
| --- | --- |
| "a caso" | 9, con `cpuregs` |
| "reset attivi alti" | 72 |
| "reset attivi bassi" | 11, senza `cpuregs` |

Nella corsa "bassi" i primi 8 nomi in ordine sono `alu_out_0_q, dbg_rs1val, …`. `cpuregs` verrebbe fra `alu_out_0_q`
e `dbg_rs1val` (la fase 1 fa `sorted`), quindi in quella corsa `cpuregs` ha bit confrontati in modo stretto.

Non cambia una conclusione: la frase dice da dove viene il rilievo, e il resoconto ha i numeri giusti. Ma il chiamante
chiede se i numeri tornano, e questi due non tornano con il file dei risultati.

**Come si sistema.** Scrivere i numeri della corsa nuova, o dire che sono quelli della corsa unica del giro 11.

## Le correzioni hanno rotto qualcosa? Fermano chip normali?

- **`prova_vecchio.sh` rifatto** (`pv/`, `p/pv.out`, 8 min 28 s): `esito: 0`. Tolti i percorsi, il testo è uguale a
  `g12r14/vecchio/prova_vecchio.txt` (`diff` vuoto), comprese le righe `reset_ni` (ciclo 27) e `generato`.
- **Gli 11 chip del giro 10** con `--accetta-rapporto` (`p/g10_*`) si fermano agli stessi cicli del giro 11:
  - `sg2` 2, `sg3` 6, `sgw` 4, `sgm` 2;
  - `o7` 1, `o8` 1, `o10` 3, `o11` 5;
  - `a5` 0, `a9` 16, `a10` 12.

  Nessuno ha un reset, quindi fanno solo la corsa "a caso", con gli stessi numeri a caso di prima (seme 7, stesso
  ordine di `getrandbits`). `n2` e `n3` passano.
- **Chip normali** (`p/n_*`, tutti rc 0, nessuna fermata per sbaglio):
  - `c/fsm_ni.sv`: macchina a stati stile lowRISC, `enum`, `unique case` con `default`, reset sincrono `rst_ni`,
    contatore fino a 20;
  - `c/sync3.v`: sincronizzatore del reset a 3 stadi;
  - `c/due_rst.v`: due reset di verso opposto, senza guasti;
  - `me.v` (memoria con `rst`), `sub.v`, `nu.v`, `ud.sv`, `ce/op.v`.

  La prima versione di `fsm_ni.sv` si fermava per un'uscita combinatoria: è il limite G3 di prima, non il confronto.
- **PicoRV32 con il reset chiamato `aresetn`** (`c/pico_aresetn.v`, 2 min 54 s): rc 0, "a caso: 2000 cicli uguali". La
  differenza prima del reset (`cpu_state` a 0) qui non ferma per sbaglio, perché con il seme 7 il reset arriva presto.
- **Il codice nuovo**:
  - le copie delle `.so` per ogni corsa servono perché ogni Verilator caricato abbia il suo stato;
  - nel ripiego il generatore a caso riparte dal seme, e la fermata per copertura viene prima del primo ciclo;
  - `_prefisso` ha un generatore suo (`seme + 1000`);
  - `finally` chiude i Verilator.
- **Il controllo nuovo di `prova_vecchio.sh`** (`.*a caso: 2000 cicli uguali, `) non accetta una corsa "SOLO SULLE
  USCITE": dopo `uguali` lì non c'è la virgola. `reset_ni` vuole sia rc ≠ 0 sia la corsa "reset attivi bassi".
- **Il testo del confronto va nel modulo** come commento `//`, e i nomi Verilog non hanno a capo.

## I numeri tornano?

- `g12r14/risultato.txt` e `risultati/risultato-rifai.txt` sono identici (`diff` vuoto).
- 421 + 393 + 104 + 163 + 78 + 74 + 516 + 586 = 2.335 s. Il file è delle 01:43:38, e meno 2.335 s fa le 01:04:43:
  "01:04-01:44" torna.
- `g12r13`:
  - il file è delle 01:01:27, e le sue 8 righe danno 1.825 s, cioè dalle 00:31:02. `RISULTATI.md` dice "00:31-01:03":
    la fine scritta è 2 minuti dopo, una differenza che non conta;
  - `pico` è uscito con 1: corsa "reset attivi alti", ciclo 0, `set_mem_do_rdata`, "interprete 0x1, verilator 0x0",
    come scritto.
- "Semi 8 e 9" (`seme + j`), "reset_ni ciclo 27", "PicoRV32: tre corse da 2000 cicli uguali, 142 registri e 1 memoria"
  e "un guasto dopo 7 cicli … chip `00`, guscio `22`" tornano.
- Il tempo:
  - la somma della lista fa 857 min (782 + 75), e 00:30-01:45 sono 75 min;
  - 857 / 660 = 129,8%, quindi "130%" torna;
  - 857 min sono 14 h 17 min, e "circa 14 h 15 min" torna.
- Tabella dei giri, riga 11: i voti sono quelli dei rapporti 21 e 22.
- Unica cosa che non torna: B2.

## Come ho seguito la skill

Ho usato `gstack` (il router), poi `review` con `full --all-specialists`, seguendo `review/SKILL.md`,
`sections/full-workflow.md` e `sections/review-army.md`.

**Comandi della skill:**
- `gstack-skill-start --skill review`.
- `gstack-review-log --start review` e `--start edge-case-audit`.
- `gstack-review-precision select --diff-base bb31a52e --all-specialists --markers` ha dato:
  - `REVIEW_MODE: multi-agent`;
  - `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
    testing, maintainability, simplification, cross-cutting.`
- Il diff di quel comando arriva fino al HEAD (74.100 righe, anche altre cartelle). Ho rivisto solo il bersaglio,
  `git diff bb31a52e bba572c7 -- lab/rtl-fpga/g1-g2`, e ho controllato che sia quello della domanda.
- Le richieste di aggiornamento e di telemetria chiedono una risposta della persona. Le ho lasciate senza risposta, e
  nessuna impostazione è cambiata.

**Gli specialisti:** questo agente non ha uno strumento per lanciare altri agenti, quindi li ho applicati io sui file
del bersaglio:
- data-migration, design, state-machines: non si applicano;
- api-contract: il patto è "il guscio come il chip, o una fermata con un messaggio". Lo rompono M1 e B1, in silenzio.
  `--cicli-confronto` ora ha il suo controllo;
- testing: i casi nuovi di `prova_vecchio.sh` hanno ognuno il suo `|| esito=1`. Manca una prova con un nome AXI (M1)
  e una con due reset di verso opposto (B1);
- security: `subprocess` con una lista, nessun percorso nuovo fuori dalla cartella temporanea, testo nel modulo senza
  a capo;
- performance: tre corse invece di una. Circa 20-25 s per ogni `genera.py --verilog`, scritto (io: 4 chip in
  parallelo in 37 s);
- maintainability e simplification: `banco.seme` messo da fuori dopo il costruttore, una cosa piccola. Niente da
  segnalare;
- cross-cutting ed edge-case (inline, con la lente "defensive-security and chaos engineer"): `EDGE-CASE AUDIT
  (inline):` ha trovato M1 (nomi AMBA), B1 (versi misti) e B2 (numeri vecchi). Ha controllato anche senza rilievi: il
  sincronizzatore a 3 stadi, PicoRV32 con un reset non riconosciuto e il ripiego sulle uscite con un guasto interno.

**Gli altri passi:**
- Gate (`gstack-gate-diff bb31a52e`): `listed=12 eligible=12 inspected=12 unread=0 tagged={RH-13:12}`. In `g1-g2` c'è
  un solo pezzo, `confronto_casuale.py`: il percorso dei moduli e l'`import` della fase 1, senza ombre.
  `prova_vecchio.sh` aggiunge due attesi e rende più stretto quello di `vecchio`/`tipi`/`pos`/`bl` (deve essere la
  corsa "a caso" piena, non solo le uscite). Quindi `Gate edits: none that relax a check`.
- Termini vietati: `none`. Passo 4.8: `CODEX_MODE: not_installed`, quindi nessun revisore esterno dentro la skill. Il
  revisore esterno lo lancia il chiamante, a parte.
- Gate di precisione (`gstack-review-precision gate --read-only --diff-base bb31a52e`, con `s/finding.jsonl`):
  - `[CRITICAL] (9/10) confronto_casuale.py:35` (M1);
  - `[INFORMATIONAL] (9/10) confronto_casuale.py:164` (B1);
  - `[INFORMATIONAL] (8/10) RISULTATI.md:214` (B2).
- Calibrazione: M1 è un difetto provato. Nella scala di gstack è `CRITICAL` (valori sbagliati con un chip legale).
  Nella scala del progetto è MEDIO, per la regola dei limiti scritti spiegata sopra.
- Ricerca sul web (WebSearch e WebFetch, Aside non c'è): solo il modello AXI-Lite di Vivado e il nome `S_AXI_ARESETn`,
  senza nomi del progetto.
- `gstack-review-log --finish` (review ed edge-case-audit) con `issues_found`, `completed: true`.
- Nessuna correzione nel repository: la revisione è di sola lettura, come chiesto.

`Pre-Landing Review: 3 issues (1 critical, 2 informational)`
- `[CRITICAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/confronto_casuale.py:35 — nomi di reset AMBA (S_AXI_ARESETN,
  aresetn, presetn, hresetn) non riconosciuti: solo la corsa a caso, "2000 cicli uguali", guscio q=22 contro chip q=00
  (limite scritto in RISULTATI: MEDIO nella scala del progetto)`
- `[INFORMATIONAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/confronto_casuale.py:164 — reset di verso opposto messi tutti
  alti o tutti bassi: chip in reset in tutte e due le corse con i reset, guscio diverso in silenzio`
- `[INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/g1-g2/RISULTATI.md:214 — "6 registri e 6 uscite" e "cpuregs mai
  stretta" sono del giro 11; le corse nuove danno 9, 72 e 11 nomi`

`Gate edits: none that relax a check`
