# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 4 (22/12/2026)

**Bersaglio:** `git diff d676fbc1 2f214d97 -- lab/rtl-fpga/g1-g2` (correzioni del giro 3: `genera.py`, `prova_vecchio.sh`,
`chip/tipi.v`, `chip/vecchio.v`, `banco/tb_tipi.sv`, `banco/tb_scrivi.sv`, `banco/tb_vecchio.sv`, `rifai_g12.sh`,
`RISULTATI.md`, `risultati/risultato-rifai.txt`; 10 file, +298 -94). Letti anche i rapporti del giro 3
(`05-review-giro3.md`, `06-revisore-esterno-giro3.md`), le loro prove (`/home/claude/agw/rev-g12-gstack3`,
`rev-g12-est3`) e la corsa `/home/claude/agw/g12r5`. Nessun file del repository cambiato tranne questo rapporto.
Prove mie in `/home/claude/agw/rev-g12-gstack4/` (codice preso da `git archive 2f214d97`; chip e banchi miei in `c/`,
corse in `p/`, mutanti in `mut/`, corsa da zero in `rifai/`, catture gstack in `qa/.qa-evidence/001-005`). Cartelle
`obj-*` cancellate alla fine.

**Domande:** (1) ogni rilievo del giro 3 è corretto davvero? (2) le correzioni hanno rotto qualcosa (chip o banco
legale che il guscio sbaglia in silenzio, o che il controllo nuovo ferma per sbaglio)? (3) i numeri di `RISULTATI.md`
tornano con `risultati/risultato-rifai.txt` e `g12r5`? (4) errori nuovi?

## Esito: PULITO (0 CRITICO, 0 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 (M1) |
| BASSO | 2 (B1, B2) |

In breve: tutti i rilievi del giro 3 sono corretti, rifatti con i loro chip e banchi. Il controllo nuovo non ha mai
fermato per sbaglio un banco legale (catena di istanze, clock scritto con `<=`, clock preso da un'uscita, PicoRV32 con
i banchi di G0 e quello UVM). Il più serio dei rilievi nuovi (M1) è un buco rimasto nella correzione del M2 esterno del
giro 3: il controllo guarda solo le uscite a registro. Un'uscita che il convertitore fa costante (nel chip è un
registro che non cambia mai) non viene controllata: se il banco la forza o la scrive da fuori, il guscio dà valori
sbagliati senza messaggio. Corsa da zero mia: 8 passi su 8 come attesi, riassunto uguale a
`risultati/risultato-rifai.txt` (tolti percorsi e secondi).

## Rilievi nuovi (con la prova)

### M1 (MEDIO). Uscita costante forzata o scritta da fuori: valori sbagliati in silenzio

- **Dove:** `genera.py:225-226`, il controllo nuovo è fatto solo `for n, _w in reg_out`, e `reg_out` (r. 166) tiene
  solo le uscite con `t == 'reg'`. Le uscite `t == 'const'` sono scritte `output wire` con `assign k = ...` (r. 208) e
  non hanno nessun controllo. Nel chip invece una di queste uscite può essere un registro vero: `reg [7:0] k = 8'h77;`
  con `k <= k;`, che il convertitore fa costante (lo diceva già il revisore esterno del giro 3, `kreg/`).
- **Prova (catture 003 e 004, chip `c/kf.v`):** `reg [7:0] q = 8'h00; reg [7:0] k = 8'h77; always @(posedge clk)
  begin k <= k; q <= q + k + d; end`, `d = 1`. Resoconto di `genera.py`: `uscite a registro 1; costanti: ['k']`; nel
  guscio `output wire [7:0] k` e `assign k = 8'h77;`.
  - banco `c/tb_kf.sv` con `initial #12 force dut.k = 8'h01;`: chip `2 q=7a k=01`, `3 q=7c`, ...; guscio
    `2 q=f0 k=01`, `3 q=68`, ...; uscita 0 di tutti e due, nessun messaggio (`k` sulla porta è giusto, `q` no);
  - banco `c/tb_kw.sv` con `initial #12 dut.k = 8'h01;`: chip `2 q=7a k=01`; guscio `2 q=f0 k=77`; uscita 0, nessun
    messaggio. Verilator 5.054 costruisce il banco anche con le opzioni normali (senza `-Wno-*`: nessun avviso), anche
    se nel guscio `k` è un filo.
- **Perché MEDIO e non ALTO:** stessa radice e stesso voto del M2 esterno del giro 3: serve un banco che scriva dentro
  il chip, su un registro che il chip non cambia mai e che la logica del chip legge. Nessun numero di `RISULTATI.md`
  cambia (in PicoRV32 le due costanti `pcpi_insn` ed `eoi` non sono lette dentro il chip, e nessun banco le scrive).
  Ma `RISULTATI.md` r. 20 ("un'uscita a registro scritta da fuori (il guscio si ferma)") e r. 99-102 valgono solo per le
  uscite a registro del guscio, non per tutti i registri del chip che sono porte.
- **Correzione:** scrivere anche le uscite costanti come `output reg [w] k = w'hV` (senza `assign`) e metterle nello
  stesso controllo a ogni fronte (`if (k !== w'hV) $fatal(...)`); oppure scrivere il caso fra i limiti. Prova: `c/kf.v`
  con i due banchi, nel modo di `prova_vecchio.sh`.

### B1 (BASSO). "Tempo": "5 h con le corse" non conta le corse della prima versione e del giro 1

- **Dove:** `RISULTATI.md` r. 251-256. La somma che dà "circa 5 h" è 1 h 45 + 1 h 30 + 1 h 15 + 40 min = 5 h 10, e la
  frase la chiama "lavoro mio con le corse". Ma la stessa sezione mette fuori "circa 1 h di macchina" della prima
  versione e "30 min della corsa da zero" del giro 1, mentre per i giri 2 e 3 le corse sono dentro (giro 3: 13:00-13:40,
  e la corsa `g12r5` va da 13:10 a 13:43). Con tutte le corse: 6 h 40, il 61% della stima bassa, non il 45%.
- **Perché BASSO:** la conclusione ("ancora meno della stima") resta vera; è sbagliato il numero con la sua definizione.
- **Correzione:** contare allo stesso modo tutti i giri (con o senza corse) e rifare la percentuale.

### B2 (BASSO). Limite delle struct: il convertitore si ferma prima del guscio

- **Dove:** `RISULTATI.md` r. 35-37: "porte con un tipo senza intervallo semplice (struct impacchettate, typedef di
  struct): il guscio le scrive `[w-1:0]`, quindi un campo ... non c'è e il banco non si costruisce". Il giro 3 ha
  aggiunto "e il banco non si costruisce" senza cambiare il resto.
- **Prova:** `c/t3.sv` (`typedef struct packed {...} st; ... input st s`): `genera.py: convertitore o FNX-IR:
  ErroreConversione: ingresso s di tipo !hw.struct<hi: i3, lo: i5> non supportato` (corsa `p/n-t3`); per un'uscita
  struct lo stesso (`rev-g12-est3/w-sts/genera.log`: `registro q di tipo !hw.struct<hi: i4, lo: i4> non supportato`).
  Quindi non si arriva mai a un guscio con la porta `[w-1:0]`.
- **Perché BASSO:** il guscio non dà valori sbagliati (si ferma prima, con un messaggio); è sbagliata la descrizione.
- **Correzione:** scrivere che le porte struct (e gli array impacchettati a più dimensioni, `c/t2.v` prima versione:
  `ingresso b di tipo !hw.array<4xi2> non supportato`) fermano il convertitore.

## Rilievi del giro 3: corretti?

Rifatti tutti con il codice di `2f214d97` (`confronta.sh`: genera il guscio, costruisce chip e guscio con lo stesso
banco in Verilator, confronta le tracce).

| Rilievo | Correzione | Verificato da me |
| --- | --- | --- |
| gstack M1 / esterno M1: tipi con nome | si segue `dtypep` / `refDTypep` fino al tipo con `range` | **Sì.** `td.sv` (typedef `[0:7]`, typedef signed `[8:1]`), `pk.sv` (typedef in un package, parametro di tipo), `en.sv` (enum `[0:1]`) del giro 3, `tdef.sv` dell'esterno: tracce uguali (cattura 001; `p/g3-*`, `p/e3-tdef`). Miei, uguali: `c/t1.sv` (enum con base un typedef, parametro di tipo con valore un typedef, typedef signed `[0:7]`, `bit [0:4]`), `c/t2.v` (typedef in una porta alla vecchia maniera), `c/t4.sv` (enum senza base: `signed [31:0]`, typedef di `integer`, `shortint`, letti su fili più larghi), `c/t5.sv` (enum con base `logic signed [0:3]` e valori negativi, `dut.e < 0`; `logic [W:1]` con parametro) |
| gstack B2: porta `[0:0]` | `[0:0]` resta `[0:0]` | **Sì**: `b1.v` del giro 3 (`input [0:0] d`, `output [0:0] q`, `[5:5] p`), il banco con `dut.q[0]` si costruisce e dà la traccia del chip |
| esterno M2: uscita a registro scritta da fuori | a ogni fronte `if (q !== fnx_t_q) $fatal(...)` | **Sì** per le uscite a registro: `acc.v`/`tb_acc.sv` dell'esterno si ferma al fronte dopo (`[5] %Fatal ... l'uscita q e' stata scritta da fuori`, cattura 002); `force`/`release` prima del fronte (`c/tb_forza2.sv`) e `force` tenuto (`/home/claude/agw/forza/tb_forza.sv`): si ferma a 15, e prima del fronte il banco legge 40 come il chip. **No** per le uscite costanti: M1 |
| gstack B1: prova del tempo 0 | riga `t0` da un `initial` a parte, variante `senza-inizio` che deve dare un'altra traccia | **Sì**: `g12r5` e la mia corsa: `senza-inizio` dà `t0 00 00` contro `t0 5a 81` |
| consiglio gstack: porta alla vecchia maniera con segno | `m` in `chip/vecchio.v` (`reg signed`) | **Sì**: `porte signed: ['m']`, 1.726 righe con `m < 0`; il mutante che perde il segno (m7, sotto) è preso |
| esterno B1: fronte al tempo 0 con `initial` | scritto in "NON verificato" (r. 38-42) | **Sì**: `cat.v` dell'esterno dà ancora tracce diverse, `cat3.v` uguali, come scritto |
| gstack B3 / esterno B2: testi e tempo | riscritti | **Sì** per `in:x` (r. 138-139) e velocità (r. 195-198, con "STIMATO"); il tempo ha ancora un errore: B1 |
| esterno, aperto: banco UVM | rifatto in `g12r5` | **Sì**: `gus-uvm17: UVM_ERROR : 0 ... impronta 68aff4b0567ced7e`, anche nella mia corsa |

## Le correzioni hanno rotto qualcosa?

- **Il controllo nuovo ferma per sbaglio?** No, in nessuna prova. `c/tb_nba.sv`: tre istanze di `vecchio`, il clock
  scritto con `<=`, la seconda con il clock diviso da un registro del banco, la terza con il clock preso da un bit di
  un'uscita della prima (cambia nella regione NBA), 200 cicli: stesso testo del chip, uscita 0 (cattura 005).
  `cat3.v`/`tb_cat.sv` dell'esterno (fronte al tempo 0, clock da un'uscita): uguale. PicoRV32 con i banchi di G0, su 1 e
  2 FPGA, e con il banco UVM: stesse impronte della corsa del giro 2.
- **Il tipo seguito sbaglia in silenzio?** No: provati i tipi sopra (tabella). Le porte struct e gli array impacchettati
  a due dimensioni fermano il convertitore con un messaggio (B2). Albero di Verilator di `chip/tipi.v`: ogni catena è
  `REFDTYPE -> BASICDTYPE` o `REFDTYPE -> ENUMDTYPE -> BASICDTYPE`; il segno è anche sul `REFDTYPE` (`ts`).
- **Le prove nuove prendono un passo indietro?** Sì, quasi sempre. Mutanti di `genera.py` con `prova_vecchio.sh`
  (3.000 cicli, `mut/esiti.txt`): senza il ramo `ENUMDTYPE` -> uscita 1 (`tipi-gus` diversa); un solo passo nella
  catena -> 1; controllo delle uscite tolto -> 1 (`scrivi-gus: uscita 0`); `[0:0]` tolto -> 1; segno finale tolto -> 1;
  `PARAMTYPEDTYPE` tolto -> **0**, perché con Verilator 5.054 un parametro di tipo arriva come `REFDTYPE` (`qt: REFDTYPE
  T -> BASICDTYPE 0:3`): il ramo non si usa, quindi non è un errore (vedi "Consigli").

## I numeri tornano?

- `risultati/risultato-rifai.txt` = `/home/claude/agw/g12r5/risultato.txt` (tolti percorsi e secondi: `diff` vuoto).
  Fra `g12r4` e `g12r5` cambiano solo `nomi` (in `g12r4` si era fermato, rifatto in `nomi-2`) e la parte
  `prova_vecchio`; tutte le altre righe sono uguali, PicoRV32 compreso, come dice `RISULTATI.md` r. 240-243.
- `RISULTATI.md` r. 237-239: 8 passi su 8, 1.932 s = 387 + 407 + 60 + 93 + 49 + 49 + 89 + 798 (somma giusta);
  13:10-13:43 torna con i file di `g12r5` (`nomi.log` 13:17 dopo 387 s, `risultato.txt` 13:42:48). `rifai_g12.sh` r. 5
  ha gli stessi numeri.
- `RISULTATI.md` r. 160-168 (`prova_vecchio`): `t0 5a 81`, `vecchio` diversa dalla riga del tempo 1, `tipi` dalla riga
  1, `tipi` intervalli non si costruisce (`Illegal bit or array select`), `t0 00 00` senza valore iniziale
  (`g12r5/vecchio/traccia-vecchio-senza-inizio.txt`), il chip va avanti da 41: tutto uguale al file.
- **Corsa da zero mia** (`bash rifai_g12.sh /home/claude/agw/rev-g12-gstack4/rifai`, 13:48-14:25 UTC, con i mutanti
  in parallelo): **8 passi su 8 come attesi**, uscita 0, 2.190 s (400 + 488 + 82 + 118 + 89 + 46 + 130 + 837: più lenta
  per i mutanti accanto); `risultato.txt` uguale a `risultati/risultato-rifai.txt`, tolti percorsi e secondi.

## Consigli (non sono rilievi)

- `genera.py:101`: il ramo `PARAMTYPEDTYPE` non si usa con Verilator 5.054 (mutante m2 sopravvissuto). Non sbaglia
  niente; si può lasciare (per un'altra versione di Verilator) ma il commento di r. 94-95 dice che "PARAMTYPEDTYPE ha in
  dtypep il tipo già risolto" come se fosse provato.
- `chip/tipi.v` r. 1-4 e `tb_tipi.sv`: il "parametro di tipo" provato è quello con il valore di default; un parametro
  di tipo cambiato da chi istanzia non conta, perché il guscio è per i valori con cui il chip è stato convertito
  (`genera.py` r. 22-23).

## Come ho seguito la skill

`review/SKILL.md` letto per intero, con `sections/preamble.md`, `full-workflow.md`, `review-army.md`, `checklist`
attivo (stampato da `gstack-review-precision select`), e di QA `sections/exploratory.md`, `scope.md`,
`system-functional.md`.

- **Passo 0-1:** base `d676fbc1`, bersaglio fino a `2f214d97` (albero pulito, `HEAD` = `6d1868f8`, unione con altri
  rami che non tocca `g1-g2`). `gstack-skill-start --skill review` (telemetria: la domanda non l'ho fatta, nessun utente
  in questa sessione; resta `off`). `gstack-review-log --start review` e `--start edge-case-audit`.
  `gstack-review-precision select --all-specialists`: `REVIEW_MODE: multi-agent`, `Dispatching 10 specialists:
  security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting.` (conta tutto il diff del repository; il bersaglio è `g1-g2`). Questo agente non ha
  uno strumento per lanciare altri agenti: gli specialisti li ho applicati io sui file di `g1-g2`. data-migration,
  design, state-machines: non applicabili (nessuno schema, interfaccia grafica o macchina a stati). api-contract: M1
  (il contratto "si ferma se un'uscita è scritta da fuori"), B2. testing: i 6 mutanti sopra. security: nessun
  `shell=True`; il nuovo testo `$fatal` usa solo nomi di porta già controllati da `NOME_OK` (r. 140). performance:
  un confronto in più per uscita a registro a ogni fronte, scritto come STIMATO in `RISULTATI.md`; niente da segnalare.
  maintainability: B1. simplification: niente. cross-cutting ed edge-case (inline, lente "defensive-security and chaos
  engineer"): M1, la ricerca di fermate sbagliate sopra.
- **Passo 1.5 (piano = rilievi del giro 3):** 8 voci, 7 DONE, 1 PARTIAL (M2 esterno: solo uscite a registro, M1).
- **Passo 3.5:** `gstack-gate-diff d676fbc1`: `listed=16 eligible=16 inspected=16 unread=0`, nessuna riga in `g1-g2`
  (tutte in `core-v4`, `fase3a`, `n5-clock`, fuori dal bersaglio). In `prova_vecchio.sh` nessun controllo è stato
  allentato: i vecchi ci sono ancora (con i nomi nuovi), più quelli nuovi. `Gate edits: none in g1-g2`. Parole vietate:
  nessun elenco. Slop scan: non disponibile.
- **Passo 4.7 (QA funzionale):** 5 catture con `gstack-qa-evidence` in `/home/claude/agw/rev-g12-gstack4/qa/`, più le
  corse in `p/`, i mutanti in `mut/` e la corsa da zero in `rifai/`.
- **Passo 4.8:** audit dei casi limite inline (la skill chiede un agente: non disponibile qui, scritto).
  `CODEX_MODE: not_installed`: la voce esterna della skill non c'è; il revisore esterno lo lancia il chiamante a parte.
- **Calibrazione:** `gstack-review-precision gate` su M1: tenuto `CRITICAL` nella scala a due voti di gstack (difetto di
  comportamento provato, confidenza 9). Nella scala del progetto è MEDIO (motivo sopra, stesso voto del M2 esterno del
  giro 3 da cui viene).
- **Passo 5.8:** `gstack-review-log` chiuso con `issues_found`, `completed: true`.
- **Passo 5 (correzioni):** nessuna: revisione di sola lettura, come chiesto.
