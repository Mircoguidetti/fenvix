# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 13 (23/12/2026)

**Bersaglio:** `git diff bba572c7 9bb44c28 -- lab/rtl-fpga/g1-g2`. Sono le correzioni del giro 12: 6 file, 89 righe
aggiunte e 35 tolte.
- `confronto_casuale.py`:
  - un reset si riconosce se il nome contiene `rst` o `reset` in qualunque punto;
  - una corsa per ogni combinazione dei versi dei reset: con 1-3 reset tutte, con di più 8 corse;
- il chip nuovo `chip/reset_axi.v` in `prova_vecchio.sh`;
- `rifai_g12.sh`: cambia solo un commento;
- `RISULTATI.md` e `risultati/risultato-rifai.txt`.

Stato del checkout: fra 9bb44c28 e HEAD le cartelle `g1-g2`, `fase1` e `fase2` non cambiano (`git diff --quiet`).

Non ho cambiato nessun file del repository, tranne questo rapporto. Le prove sono in `/home/claude/agw/rev-g12-gstack13/`:
- `s/gen.sh` e `s/conf.sh`: gli script del giro 12, con i percorsi cambiati. `s/gen2.sh` fa lo stesso con il codice di
  `bba572c7`;
- `vecchio_codice/`: il codice di `bba572c7` (`git archive`), per rifare i casi del giro 12 con il codice di prima;
- `c/`: i chip (quelli dei due revisori del giro 12, più i miei);
- `b/`: i banchi;
- `p/`: le corse (`log-*` sono i resoconti di `genera.py`);
- `s/finding.jsonl`: i rilievi per il gate di precisione.

Le cartelle `obj-*` sono cancellate. In `/tmp` non resta nessuna `fnx_confronto_*`.

## Esito: PULITO (0 CRITICO, 0 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 2 (B1, B2) |

In breve:
- I rilievi del giro 12 erano corretti: con il codice di `bba572c7` i loro chip passano in silenzio. Le correzioni li
  prendono tutti: con il codice di oggi gli stessi chip si fermano.
- Le correzioni non rompono niente. Nessuno dei chip normali si ferma per sbaglio. Ho provato i chip normali del giro
  12, uno nuovo con tre reset e PicoRV32 con il reset chiamato `aresetn`.
- **B1.** Il confronto lascia passare in silenzio un caso, ma il caso è raro. Con 4 o più reset le combinazioni sono
  scelte a caso. Con 4 reset ne restano 6 diverse su 16, e manca ogni combinazione con tre reset attivi bassi e uno
  attivo alto.
- **B2.** Due commenti di `confronto_casuale.py` descrivono ancora il codice di prima.
- I numeri di `RISULTATI.md` tornano con i file dei risultati.

## I rilievi del giro 12: sono corretti? Le correzioni li prendono?

Ho rifatto i loro chip. Ho usato `genera.py` del commit di prima (`bba572c7`, in `vecchio_codice/`) e quello di oggi
(`9bb44c28`).

| Rilievo del giro 12 | Chip | `bba572c7` | `9bb44c28` |
| --- | --- | --- | --- |
| M1 gstack, ALTO esterno: reset AMBA | `c/rn_aresetn.v`, `c/ax.v` (`aresetn`) | rc 0, "reset riconosciuti nessuno; a caso: 2000 cicli uguali" (`p/giro12_vecchio.txt`) | rc 1, corsa "reset attivi bassi", seme 9, ciclo 27, "interprete 0x22, verilator 0x0" (`p/giro12.txt`) |
| lo stesso | `c/rn_S_AXI_ARESETN.v`, `rn_hresetn.v`, `rn_presetn.v`, `rn_arst_n.v`, `rn_areset_n.v` | (il revisore del giro 12: rc 0) | tutti rc 1, corsa "reset attivi bassi", ciclo 27 |
| B1 gstack, MEDIO esterno: due reset di verso opposto | `c/rn_soft.v` (`!rst_ni \|\| sw_reset_i`), `c/due.v` (`!rst_ni \|\| sw_rst`) | rc 0, "reset riconosciuti ['rst_ni', 'sw_reset_i']", tre corse uguali | rc 1, corsa "reset attivi rst_ni basso, sw_reset_i alto" (e "... sw_rst alto"), seme 10, ciclo 19 |
| il chip nuovo del repository | `chip/reset_axi.v` | rc 0, "reset riconosciuti ['sw_rst']" (`p/log-reset_axi-vecchio`) | rc 1, corsa "reset attivi aresetn basso, sw_rst alto", seme 10, ciclo 19 |
| B2 (tutti e due): numeri di PicoRV32 | `RISULTATI.md` r. 216-219 | — | ora 39% e 9 nomi, 22% e 72 nomi, 41% e 11 nomi: tornano con `risultato-rifai.txt` |

Quindi la prova nuova di `prova_vecchio.sh` (`reset_axi`) distingue davvero il codice di prima da quello di oggi. Con
il codice di prima `reset_axi.v` passa, con quello di oggi si ferma.

`seme 10` torna con il codice. `itertools.product((1, 0), repeat=2)` dà, in ordine, (1,1), (1,0), (0,1) e (0,0). Le
corse sono `j` = 1, 2, 3 e 4, con il seme `7 + j`. La combinazione (0,1) è la corsa `j` = 3, quindi seme 10.

## Rilievi nuovi (con la prova)

### B1 (BASSO). Con 4 o più reset le combinazioni sono scelte a caso. Con 4 reset ne restano 6 diverse su 16, e manca ogni combinazione con tre reset attivi bassi e uno attivo alto: il guscio diverso dal chip passa

`confronto_casuale.py` r. 171-174:

```
            rv = random.Random(seme + 2000)
            versi = [tuple([1] * len(rst)), tuple([0] * len(rst))] + \
                [tuple(rv.getrandbits(1) for _ in rst) for _ in range(MAX_COMBINAZIONI - 2)]
```

Il seme è fisso (`seme` = 7, quello di `genera.py` r. 617), quindi la scelta è sempre la stessa. Stampata da Python:
- con 4 reset: 8 corse, ma solo 6 combinazioni diverse: (0,0,0,0), (0,1,1,1), (1,0,1,0), (1,1,0,0), (1,1,0,1) e
  (1,1,1,1);
- da 5 a 12 reset: 8 combinazioni diverse.

Con 4 reset mancano tutte e quattro le combinazioni con tre `0` e un `1`, qualunque sia la posizione del reset attivo
alto: (0,0,0,1), (0,0,1,0), (0,1,0,0) e (1,0,0,0). Sono i chip con tre reset attivi bassi e uno attivo alto. Nelle
corse che mancano, almeno un reset resta attivo il 98% dei cicli.

**Prova.**
- `c/r4.v` è `chip/reset_axi.v` con quattro reset: `if (!rst_ni || !rst_aon_ni || !trst_ni || sw_rst_i)`.
- `genera.py`: rc 0. Il resoconto dice "reset riconosciuti ['rst_ni', 'rst_aon_ni', 'trst_ni', 'sw_rst_i']" e dà 9
  corse da "2000 cicli uguali" (`p/r4/gen/guscio_r4.txt`).
- Banco normale `b/tb_r4.sv`: i tre reset bassi per 3 cicli, poi alti; `sw_rst_i` = 0; `d` sale di 1. Con
  `s/conf.sh r4` le tracce del chip e del guscio sono `DIVERSE`. Riga 21: chip `21 d=15 q=00`, guscio `21 d=15 q=22`.
  Le differenze si ripetono dopo (riga 25).
- Lo stesso chip con i quattro reset dello stesso verso (`c/r4s.v`) si ferma: corsa "tutti bassi", ciclo 123. Quindi
  il guasto si tocca, se c'è la combinazione giusta.

Anche i nomi presi per sbaglio contano fra i reset (`first`, `burst`, scritto in `RISULTATI.md`). Con due reset veri di
verso opposto e due ingressi così, si arriva a 4. Anche lì una combinazione può mancare: per esempio con le porte in
ordine `x, rst_ni, y, sw_rst` serve (?,0,?,1), e fra le 6 non c'è (stampato da Python).

**Perché BASSO.**
- Quattro porte di reset nello stesso modulo, con una sola di verso opposto, sono rare.
- Con al più 3 reset tutte le combinazioni ci sono, e i casi del giro 12 sono presi tutti.
- `RISULTATI.md` r. 201-202 scrive "con di più 8 combinazioni, fra cui tutti alti e tutti bassi". Dice quindi che non
  sono tutte, ma non dice che il chip può restare in reset in tutte le corse. Inoltre con 4 reset le combinazioni
  diverse sono 6, non 8.

**Come si sistema (consiglio, non provato).**
- Con 4 reset fare tutte le 16 combinazioni.
- Con di più, mettere prima le combinazioni con un solo reset diverso dagli altri (2·n combinazioni, fra cui le 2·4 =
  8 che mancano qui), poi quelle a caso senza doppioni.
- Oppure scrivere il limite in `RISULTATI.md`.

### B2 (BASSO). Due commenti di `confronto_casuale.py` descrivono ancora il codice di prima

- r. 151-152, docstring di `confronta`: "per ogni verso dei reset (tutti attivi alti, tutti attivi bassi) una con i
  reset rari". Il codice ora fa una corsa per ogni combinazione.
- r. 38: "con di più, 8 combinazioni a caso". Il codice ne fa 2 fisse (tutti alti, tutti bassi) e 6 a caso, che
  possono ripetersi (B1).

Non cambia nessun numero né il comportamento. Il commento delle r. 33-36 e `RISULTATI.md` descrivono il codice nuovo in
modo giusto.

## Le correzioni hanno rotto qualcosa? Fermano chip normali?

**Chip normali, tutti rc 0, nessuna fermata per sbaglio** (`p/nuovi.txt`):
- i chip normali del giro 12: `due_rst.v` (due reset di verso opposto, `['rst', 'sw_rst_n']`), `fsm_ni.sv`, `sync3.v`
  (sincronizzatore del reset a 3 stadi), `me.v`, `sub.v`, `nu.v`, `ud.sv`;
- `c/r3n.v`, nuovo: tre reset (`rst_ni`, `aresetn` attivi bassi, `srst` attivo alto) e un accumulatore. Fa 9 corse
  uguali, in 18 s.

**PicoRV32 con il reset chiamato `aresetn`** (`c/pico_aresetn.v`, con il `--senza` di `prova_pico.sh`, 1 min 56 s):
- rc 0;
- il reset ora è riconosciuto: "reset riconosciuti ['aresetn']";
- tre corse da 2000 cicli uguali, con 39%, 22% e 41% di bit stretti, gli stessi numeri di `resetn` in
  `risultato-rifai.txt`.

Con il giro 12 aveva solo la corsa "a caso".

**Nomi presi per sbaglio:**
- `c/fb.v` (`rst_ni`, più `first_i` e `burst_i` di 1 bit) fa 8 combinazioni.
- Il guasto, che vuole `first_i` o `burst_i`, è preso: rc 1, corsa "rst_ni basso, first_i alto, burst_i basso", ciclo
  23.

**La corsa "a caso" non cambia per i chip senza reset.** Gli 11 chip del giro 10 non hanno nomi con `rst` o `reset`
(grep), quindi fanno la stessa corsa di prima. Nei chip del repository i nomi presi sono `rst`, `rst_ni`, `aresetn` e
`sw_rst`, e il `prova_vecchio.sh` di `g12r15` dà lo stesso testo di `g12r14`, più la riga `reset_axi`.

**I resoconti della corsa da zero.** Ho confrontato tutti i `guscio_*.txt` di `g12r15` con quelli di `g12r14`, tolti i
percorsi: sono uguali, compreso `segno/cartella "strana"/gen/guscio_strano.txt` (confrontato a parte, perché il nome
ha uno spazio).

**Il tempo:** `nu.v` 16 s, `r3n.v` (9 corse) 18 s, `reset_axi.v` (5 corse) 17 s. Il "circa 20-25 s l'uno" di
`RISULTATI.md` resta vero.

**Il controllo nuovo di `prova_vecchio.sh`** vuole sia rc ≠ 0 sia il nome esatto della corsa ("reset attivi aresetn
basso, sw_rst alto"). Non si accontenta di un'uscita diversa da 0.

**Fuori dal bersaglio, non contato.** Ho scritto anche uno slave AXI4-Lite alla maniera del modello di Vivado
(`c/axil.v`), e lo ferma il convertitore. La scrittura per byte `r0[i*8 +: 8]` dentro un ciclo `for` dà l'errore
H6-bis ("indice fino a 4294967295"), con il messaggio e il consiglio di restringere l'indice. È un limite del
convertitore già scritto in `docs/rtl-fpga/contratti/FNX-IR.md` (H6-bis r. 150-151; i cicli `for` nei blocchi con
clock, Q4, r. 175-180). Non viene dalle correzioni di questo giro. Lo segnalo perché quel modello è comune nei chip
con porte AXI.

## I numeri tornano?

- `g12r15/risultato.txt` e `risultati/risultato-rifai.txt` sono identici (`diff` vuoto).
- 364 + 333 + 58 + 104 + 52 + 58 + 465 + 666 = 2.100 s. Il file è delle 02:53:39, e 2.100 s prima sono le 02:18:39:
  "02:18-02:54" torna. `g12r15.log` finisce con "uscita 0".
- Fra `g12r14/risultato.txt` e `g12r15/risultato.txt` (tolti i percorsi e i secondi) cambia solo la riga `reset_axi`:
  la frase "cambia solo la riga nuova di `reset_axi`" torna.
- `reset_axi`: "corsa 'reset attivi aresetn basso, sw_rst alto', seme 10): ciclo 19", in `risultato-rifai.txt` e in
  `g12r15/vecchio/prova_vecchio.txt`.
- PicoRV32 (r. 216-219): 39% e 9 nomi (con `cpuregs`), 22% e 72 nomi, 41% e 11 nomi. Tornano con la riga del
  resoconto.
- `cpuregs` "confrontata in modo stretto" nella corsa bassi:
  - `mai_stretti` è ordinato (`fase1/banco/confronto.py` r. 205, `sorted`);
  - nella corsa bassi i primi 8 nomi sono `alu_out_0_q, dbg_rs1val, ...`;
  - `cpuregs` verrebbe fra quei due, quindi non è fra i nomi mai stretti.
- Il tempo:
  - 857 + 40 = 897 min, cioè 14 h 57 min: "circa 14 h 55 min" torna;
  - 897 / 660 = 135,9%, quindi "136%" torna;
  - 02:17-02:57 sono 40 min.
- La riga 12 della tabella dei giri ha i voti dei rapporti 23 (PULITO, 0/0/1/2) e 24 (NON PULITO, 0/1/1/1).
- `rifai_g12.sh`: "2100 s dopo il giro 12" torna.

Unica cosa inesatta: "8 combinazioni" con 4 reset (sono 6 diverse, B1).

## Come ho seguito la skill

Ho usato `gstack` (il router), poi `review` con `full --all-specialists`, seguendo `review/SKILL.md` e
`sections/full-workflow.md`.

**Comandi della skill:**
- `gstack-skill-start --skill review`.
- `gstack-review-log --start review` e `--start edge-case-audit`.
- `gstack-review-precision select --diff-base bba572c7 --all-specialists --markers` ha dato:
  - `REVIEW_MODE: multi-agent`;
  - `Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines,
    testing, maintainability, simplification, cross-cutting.`
- Il diff di quel comando arriva fino al HEAD (70.610 righe, anche altre cartelle). Ho rivisto solo il bersaglio,
  `git diff bba572c7 9bb44c28 -- lab/rtl-fpga/g1-g2`, e ho controllato che sia quello della domanda.
- Le richieste di aggiornamento e di telemetria chiedono una risposta della persona. Le ho lasciate senza risposta, e
  nessuna impostazione è cambiata.

**Gli specialisti:** questo agente non ha uno strumento per lanciare altri agenti, quindi li ho applicati io sui file
del bersaglio:
- data-migration, design, state-machines: non si applicano;
- api-contract: il patto è "il guscio come il chip, o una fermata con un messaggio". Lo rompe B1, in un caso raro;
- testing: la prova nuova `reset_axi` distingue il codice di prima da quello di oggi (provato). Manca una prova con 4
  reset (B1);
- security: niente di nuovo. I nomi delle porte finiscono solo nel testo del resoconto e nei nomi delle corse, mentre i
  nomi dei file `.so` usano il numero della corsa;
- performance: fino a 9 corse invece di 3, ma la costruzione dei Verilator è una sola (18 s con 9 corse);
- maintainability e simplification: i commenti di B2;
- cross-cutting ed edge-case (inline, con la lente "defensive-security and chaos engineer"): `EDGE-CASE AUDIT
  (inline):` ha trovato B1. Ha controllato anche, senza trovare rilievi:
  - i nomi presi per sbaglio (`fb.v`);
  - i doppioni fra le combinazioni;
  - il seme fisso;
  - il prefisso di 6 cicli con reset di verso opposto (tutti e due i reset danno un reset al chip);
  - i chip senza reset.

**Gli altri passi:**
- Gate (`gstack-gate-diff bba572c7`): `UNAVAILABLE`. Lo strumento si ferma su un file binario fuori dal bersaglio
  (`lab/rtl-fpga/n5-clock/fuzz/esiti/pm_fix3_b2.jsonl.xz`). Ho letto a mano i pezzi di prova del bersaglio:
  - `prova_vecchio.sh` aggiunge un chip e un atteso più stretto (rc ≠ 0 e il nome esatto della corsa);
  - `rifai_g12.sh` cambia solo un commento.

  Quindi `Gate edits: none that relax a check`.
- Termini vietati: `none`.
- Passo 4.8: `CODEX_MODE: not_installed`, quindi nessun revisore esterno dentro la skill. Il revisore esterno lo lancia
  il chiamante, a parte.
- Gate di precisione (`gstack-review-precision gate --read-only --diff-base bba572c7`, con `s/finding.jsonl`):
  - `[CRITICAL] (9/10, blocking: yes) confronto_casuale.py:173` (B1);
  - `[INFORMATIONAL] (8/10) confronto_casuale.py:152` (B2).
- Calibrazione: B1 è un difetto provato. Nella scala di gstack è `CRITICAL` (valori sbagliati in silenzio con un chip
  legale). Nella scala del progetto è BASSO, perché il caso è raro e in parte scritto.
- `gstack-review-log --finish` (review ed edge-case-audit) con `issues_found`, `completed: true`.
- Nessuna correzione nel repository: la revisione è di sola lettura, come chiesto.

`Pre-Landing Review: 2 issues (1 critical, 1 informational)`
- `[CRITICAL] (confidence: 9/10) lab/rtl-fpga/g1-g2/confronto_casuale.py:173 — con 4 reset 6 combinazioni diverse su
  16, nessuna con tre attivi bassi e uno alto: c/r4.v passa con 9 corse uguali, guscio q=22 contro chip q=00 (BASSO
  nella scala del progetto: caso raro)`
- `[INFORMATIONAL] (confidence: 8/10) lab/rtl-fpga/g1-g2/confronto_casuale.py:152 — docstring di confronta e commento
  di MAX_COMBINAZIONI descrivono il codice di prima`

`Gate edits: none that relax a check`
