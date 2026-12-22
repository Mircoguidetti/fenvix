# G1-G2, revisione gstack `review` (full review, `--all-specialists`), giro 2 (22/12/2026)

**Bersaglio:** `git diff 28fe850f 6876c057 -- lab/rtl-fpga/g1-g2` (correzioni del giro 1), e tutti i file di
`lab/rtl-fpga/g1-g2/` al commit `6876c057` letti per intero da capo. Letti anche i rapporti del giro 1
(`01-review-giro1.md`, `02-revisore-esterno-giro1.md`), le parti usate di `fase2/modello/motore.cpp`, la corsa da zero
`/home/claude/agw/g12r3`, `/home/claude/agw/px2`, `picorv32.v` (r. 111, 121, 1038, 1476). Nessun file del repository
cambiato tranne questo rapporto. Prove del revisore in `/home/claude/agw/rev-g12-gstack2/` (catture gstack in
`qa/.qa-evidence/001-007`).

**Domande:** (1) ogni rilievo del giro 1 è corretto davvero? (2) il guscio generato fa quello che dice `RISULTATI.md`,
e le prove prendono i guasti che dicono di prendere? (3) i numeri di `RISULTATI.md` tornano con `risultati/` e con
`g12r3`? (4) errori nuovi?

## Esito: PULITO (0 CRITICO, 0 ALTO)

| Voto | Quanti |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 1 (M1) |
| BASSO | 5 (B1-B5) |

Tutti i 15 rilievi del giro 1 (8 gstack + 7 esterno) sono corretti o scritti in modo giusto (tabella sotto). Il
rilievo nuovo più serio (M1) è un passo indietro della correzione del segno: un chip scritto nello stile vecchio del
Verilog (porte dichiarate due volte) ora fa fermare `genera.py`, che prima lo accettava. Si vede (messaggio, uscita 1),
non dà valori sbagliati.

## Rilievi nuovi (con la prova)

### M1 (MEDIO). Porte non-ANSI: `genera.py --verilog` ora si ferma su un chip legale che prima accettava

- **Dove:** `genera.py:88-90`: `for n in cima[0].get('stmtsp', []): ... if ... n.get('type') == 'VAR' and
  n.get('varType') == 'PORT':`. Nell'albero di Verilator una porta dichiarata nello stile non-ANSI con la sua
  dichiarazione `reg` o `wire` a parte (`output [7:0] q; reg [7:0] q;`, Verilog 1995/2001, comune nei chip vecchi) è
  `VAR q varType VAR direction OUTPUT`, non `PORT`. Quindi `segni` non ha `q`, e `genera.py:251-252` si ferma.
- **Prova (catture 001-002):** `segni/c_vecchio.v` = `module c_vecchio (clk, d, q); input clk; input [7:0] d; output
  [7:0] q; reg [7:0] q; always @(posedge clk) q <= d; endmodule`.
  - `genera.py` di `28fe850f` (copiato in `vecchio/g1-g2/`): `chip c_vecchio: clock clk, F = 1, ...` (generato);
  - `genera.py` di `6876c057`: `genera.py: porte del sorgente diverse da quelle del FNX-IR: ['q']`, uscita 1.
  - Stesso stop con `reg signed [7:0] q;` (`c_nonansi.v`) e con `wire signed [7:0] q;` (`c_w1.v`); va con
    `output reg [7:0] q` nella lista (`c_vecchio2.v`) e con `output signed [7:0] q` senza la seconda dichiarazione (`c_w3.v`).
  - Albero di Verilator su `c_nonansi.v`: `VAR clk PORT INPUT`, `VAR d PORT INPUT`, `VAR q VAR OUTPUT`.
- **Perché MEDIO e non ALTO:** si ferma con un messaggio, non dà valori sbagliati; c'è la strada `--fnx ... --nessun-segno`
  (ma perde il segno se il chip ne ha). Però il limite non è scritto (`RISULTATI.md` r. 87-88, docstring di `genera.py`
  r. 11-24), e "G1 e G2 funzionano sui chip con un clock" (r. 39) non vale per questo stile.
- **Correzione:** prendere come porte le `VAR` del modulo che hanno `direction` diversa da `NONE` (o `INPUT`/`OUTPUT`/
  `INOUT`), e il segno dal loro `dtypep`; prova con i 4 file sopra (`c_vecchio`, `c_nonansi`, `c_w1`, `c_w3`): `c_nonansi`
  e `c_w1` devono dare `q` signed, e la traccia del guscio uguale al chip con un banco a filo largo come `tb_segno.sv`.

### B1 (BASSO). I nomi del guscio passano dalla ricerca "per persone": due nomi legali si scontrano

- **Dove:** `nomi.cpp:164` (`v.nome = "in:" + v.nome;`), `:186` (`"out:"`), `:218-231` (`trova`: anche con i `.`
  cambiati in `/`), usati dal guscio in `guscio_comune.cpp:124-125`. Il prefisso sta nella stessa mappa dei nomi dei
  registri, e il guscio cerca il suo registro anche con la forma "a punti", mentre il nome esatto lo conosce già.
- **Prova:** FNX-IR scritti a mano, legali per `fnx.py` (nomi senza spazi; l'interprete della fase 1 li esegue):
  - cattura 003: `in %0 x 8`, `reg %1 in:x 8 0`, `out o %1` -> `fnxg_pre_apri`: `nome ripetuto nel file .fnxm: in:x`;
    con il registro chiamato `y` si apre (`apri: ok`);
  - cattura 004: lo stesso FNX-IR di `prova_nomi.py` (`AMBIGUO`, registri `a.b` e `a/b`, `out o %1` da `a.b`) ->
    `porta a.b: nome ambiguo: a.b e a/b sono due nomi diversi`: il guscio di quel chip non si apre.
- **Perché BASSO:** si vede (il guscio non si apre), vuole nomi con `:` o `.` (da Verilog solo con identificatori con
  escape); è la stessa radice di B1 del giro 1, corretta solo per `in` contro registro.
- **Correzione:** mappe separate per tipo (ingressi, stato, uscite) e, nel guscio, ricerca esatta (senza la forma a
  punti); prova con i due FNX-IR sopra.

### B2 (BASSO). Le 2 uscite costanti di PicoRV32 non sono provate dall'impronta `altre`

- **Dove:** `RISULTATI.md` r. 139-143 (tabella: `altre` "7 uscite nuove: 5 registri, 2 costanti", uguale fra chip e
  guscio) e r. 150; `prova_pico.sh:10` ("il guscio le dà esatte").
- **Prova (cattura 007):** guscio di `g12r3/pico/gen` con `assign pcpi_insn = 'x; assign eoi = 'x;` al posto di
  `32'h0`, banco `tb_pico_porte.sv`: `G0 base: OK`, `tutto 05a0b1b32028b015`, **`altre 232cf090af3908ad`**, la stessa
  del chip e del guscio con le costanti. In Verilator (2 stati) X vale 0, e le due costanti valgono 0: la prova non le
  distingue da X. Il meccanismo delle costanti è provato davvero solo da `prova_segno.sh` (`k = 16'hbeef`, non zero).
- In più, r. 84 "`%174` costante 0: PCPI e IRQ spenti di default" è preciso per `eoi` (`picorv32.v:1476`, `eoi <= 0`),
  non per `pcpi_insn`: nel sorgente è `pcpi_insn <= WITH_PCPI ? mem_rdata_q : 'bx` (r. 1038), quindi in un simulatore a
  4 stati il chip dà X e il guscio 0 (lo 0 viene dal convertitore). Nessun numero cambia.
- **Correzione:** scrivere che `altre` non distingue le due costanti da X (le prova `prova_segno.sh`), e la riga sul
  `'bx` di `pcpi_insn`.

### B3 (BASSO). "Banco UVM ... anche con il programma diviso su 2 FPGA": il banco UVM non è stato fatto su 2 FPGA

- **Dove:** `RISULTATI.md` r. 39-41: "PicoRV32 dietro il guscio generato finisce il firmware con il banco UVM di G0
  (UVM_ERROR 0, stessa impronta del chip), anche con il programma diviso su 2 FPGA".
- **Prova:** `prova_pico.sh:39-47`: `gus-uvm17` usa `$GUS` (programma su 1 FPGA); su 2 FPGA c'è solo `gus2-porte`
  con `tb_pico_porte.sv` (riassunto `g12r3`: `gus2-porte: uscita 0, G0 base: OK, tutto ..., altre ...`). Il riquadro
  "Verificato" (r. 12-13) lo dice giusto; la frase del riassunto no.
- **Correzione:** "con i banchi di G0 (UVM su 1 FPGA), e con il banco della traccia anche su 2 FPGA". Nota: anche il
  commento di `prova_pico.sh:75` ("le impronte di tutte le uscite cambiano") non è vero: cambia solo `altre` (riassunto:
  `rotto-porte ... tutto 05a0b1b32028b015, altre ee8cbafef9e9b8f5`); il controllo di r. 77 è giusto.

### B4 (BASSO). La velocità è del guscio del giro 1, e non è scritto

- **Dove:** `RISULTATI.md` r. 154-159 (guscio generato 67,67 µs per ciclo).
- **Prova:** `risultati/velocita.csv` ha l'ultimo commit in `28fe850f` (`git log`), la corsa è in
  `/home/claude/agw/vel` (07:32-07:46); il guscio generato è cambiato dopo (controllo `fnx_g == null` a ogni fronte,
  `assign` delle costanti, `chandle fnx_g`). Il cambio è piccolo e la conclusione ("nessuna differenza misurabile")
  non è toccata, ma `misura_velocita.sh` oggi misura un guscio diverso da quello dei numeri.
- **Correzione:** scrivere "misurata il 22/12 alle 7:32-7:46 sul guscio del giro 1", o rifarla.

### B5 (BASSO). "Un quarto della stima bassa"

- **Dove:** `RISULTATI.md` r. 208: "circa 3 h 15 min di lavoro mio: un quarto della stima bassa, ancora molto meno: per
  la regola del progetto ...".
- **Prova:** 3 h 15 min / 11 h = 0,30 (un quarto sarebbe 2 h 45 min). La frase dopo i due punti è rotta (resto della
  frase del giro 1).
- **Correzione:** "circa tre decimi della stima bassa" e ricucire la frase.

## Rilievi del giro 1: corretti?

| Rilievo | Correzione | Verificato da me |
| --- | --- | --- |
| gstack A1 / esterno M2: segno delle porte | `segni_da_verilog`, `_decl(w, segno)` per ingressi e uscite | **Sì** per le porte ANSI: `g12r3/segno/gen/guscio_segno.sv` ha `signed` su `a`, `b`, `s`, `m`, `k`; traccia uguale al chip; prova mia `segno2/` (uscita `signed` di 1 bit, di 40 bit, costante `signed` di 70 bit, `dut.w < 0` letto dal banco): 300 righe uguali al chip. Riconosciuti anche `integer`, `int`, `byte`, typedef (anche in un package), struct `signed`, parametro di tipo (`segni/c_*.sv`). **No** per lo stile non-ANSI: M1 |
| gstack M1: nomi nel C++ senza escape | `testo_c` (ottale) per nomi, chip e percorso; `NOME_OK` sul chip | **Sì**: rifatti i casi del giro 1 (`prefisso/inj.fnx`: registro `x"};static/**/int/**/k=__builtin_puts("INIETTATO");` e registro `a\x62`): `NOMI_OUT = {"x\042\175\073static...", "a\134x62"}`, si compila, si apre, niente stampato. Il percorso con spazio e virgolette va (`prova_segno.sh`, `tb_strano: 200 cicli, 0 errori`) |
| gstack M2: X/Z e nomi ambigui verificabili qui | `prova_x.sh` + `prove/prova_x.cpp`; prova 7 di `prova_nomi.py` | **Sì**: le due copie rotte sono prese (ciclo 3 e ciclo 0); la prova 7 prende il guasto "una mappa sola" (il `.fnxm` di `DOPPIO` non si caricherebbe). Le due frasi "non si può fare qui" sono cambiate (resta giusto il limite del simulatore a 4 stati) |
| gstack B1: ingresso e registro con lo stesso nome | prefisso `in:` | **Sì** per quel caso; la stessa radice resta con altri nomi: B1 |
| gstack B2: controlli di `prova_pico.sh` | r. 74 (ritardo preso da "G0 base: ERRORE"), r. 76-77 (corsa rotta con le impronte) | **Sì** |
| gstack B3 / esterno B1: `fnx_da_v2` rotto | tolto | **Sì** (`grep fnx_da_v2` in `g1-g2/`: solo la riga della tabella delle revisioni di `RISULTATI.md`) |
| gstack B4 / esterno M3: uscite costanti | `assign` nel modulo, 13 uscite su 18 | **Sì** nel codice (`assign pcpi_insn = 32'h0; assign eoi = 32'h0;`, `assign k = 16'hbeef`); la prova su PicoRV32 non le distingue da X: B2 |
| gstack B5 / esterno B4: 26 minuti | "27 minuti per 5 passi" | **Sì** |
| esterno M1: porta `g` | chandle `fnx_g`, `fnx_` vietato alle porte | **Sì**: `chip/segno.v` ha la porta `g`, il guscio si costruisce e dà la traccia del chip |
| esterno B2: frase sull'adder | righe del FNX-IR v2 citate | **Sì**: `/home/claude/agw/u5r/adder.fnx2` r. 10 `reg %13 sum 9 0`, r. 19 `%15 = mux 9 %9 %14 %13`, r. 34 `out sum %15` |
| esterno B3: `largo` su 2 FPGA senza scambi | scritto (r. 118-119) e PicoRV32 su 2 FPGA (89 scambi) dietro il guscio | **Sì**: `gus2-porte`, 621.533 Vcycle, stesse impronte |
| esterno, aperti: chandle nullo al tempo 0; uscite prima del primo fronte | `$fatal` se `fnx_g == null` al fronte; scritti in "NON verificato" | **Sì** (codice `genera.py:189`; in Verilator non si può far vedere l'altro ordine) |

## Il guscio fa quello che dice `RISULTATI.md`? Le prove prendono i guasti?

- **Stesse uscite del chip:** sì (rifatto da zero, sotto). **Segno:** sì per le porte ANSI (sopra), no per le non-ANSI
  (M1, si ferma). **Costanti:** sì (`k`, e le mie `c1`, `c70`). **X/Z:** sì, chiamando la DPI-C da C++.
  **Nomi:** sì per i nomi strani; due nomi legali non si aprono (B1).
- **Le prove rotte:** prese per la ragione giusta in `prova_largo.sh`, `prova_largo_piu.sh`, `prova_nomi.py --rotto`,
  `prova_segno.sh` (`nosegno` diversa in 5.000 righe su 5.000: contate), `prova_x.sh`, `prova_pico.sh`. Le costanti di
  PicoRV32 non sono distinte da X (B2).

## I numeri tornano?

- `risultati/risultato-rifai.txt` è uguale byte per byte a `/home/claude/agw/g12r3/risultato.txt`.
- Ogni numero di `RISULTATI.md` r. 94-152 è in quel file: tabella G2 (29/29/10/175/175 nomi, 6.600/6.600/2.400/39.600/
  39.600 letture, 105/123/60/84/105 scritture, copie 1/1/0/67/147, scambi 0/0/0/0/89), rotto ai cicli 8, 7, 47, 49,
  `largo` riga 5 e riga 1, segno (`a`, `b`, `k`, `m`, `s`; `fffd` contro `00fd`; `ffffbeef` contro `0000beef`, riga 1),
  X/Z (48.108 bit, 18.000 pezzi: 6 pezzi con bit sopra la larghezza per ciclo × 3.000), PicoRV32 (impronte, 621.533,
  89 scambi, UVM `68aff4b0567ced7e`). I "10 ingressi" con X o Z sono in `/home/claude/agw/px2/prova_x.txt` (in `g12r3`
  la riga era tagliata a 8, come scritto in r. 197-199). Tempo: 423 + 398 + 61 + 93 + 31 + 37 + 776 = 1.819 s = 30,3 min.
  `.fnxm` di PicoRV32 sha256 `97eeb9e1...` uguale in `g12r2` e `g12r3`; commit `d5f512aa` del 22/12 alle 09:49:14 tocca
  `fase1/fnxir/converti.py`.
- **Corsa da zero mia** (`bash rifai_g12.sh /home/claude/agw/rev-g12-gstack2/rifai`, codice di `6876c057`): **7 passi su
  7 come attesi** (325 + 333 + 53 + 101 + 37 + 39 + 730 s = 27 min); `risultato.txt` uguale a quello di `g12r3`, tolti
  i percorsi e i secondi, tranne la riga di X/Z, che ora è intera (10 ingressi, con `wa` e `ra`), come dice r. 197-199.

## Consigli (non sono rilievi: il codice di oggi è giusto, la prova non lo vede)

- **Segno degli ingressi:** un guscio con gli ingressi senza segno (e le uscite giuste) dà la stessa traccia del chip
  in `tb_segno.sv` (cattura 005, `segno-in/`): il segno di un ingresso conta solo se il banco legge `dut.a`. Basta una
  colonna `dut.a < 0` nella traccia.
- **Maschera di `bval`:** `guscio_comune.cpp:223` senza `& mask` (`if (b) x = true;`) fa ancora passare `prova_x`
  (cattura 006, `xmask/`, uscita 0), ma conta X dove non ci sono (`a7 (3000 Vcycle)` invece di 424): con
  `+FNXG_X_FERMA` un simulatore che lascia bit a caso sopra la larghezza fermerebbe la corsa. La prova sa già quali
  ingressi hanno avuto X: può controllare i conti.
- `genera.py` prende solo `ErroreGuscio`: un errore del convertitore (es. una porta `struct`, `segni/c_pkg.sv`) esce
  come traceback Python; un messaggio sarebbe meglio.

## Come ho seguito la skill

`review/SKILL.md` letto per intero, con `sections/preamble.md`, `full-workflow.md`, `review-army.md`,
`edge-case-audit.md` (parte di rilevazione), `plan-completion.md` (indice e regole), `checklist.md`, i 9 file degli
specialisti scelti, e di QA `sections/exploratory.md`, `scope.md`, `system-functional.md`.

- **Passo 0-1:** base = `28fe850f` (il compito è il diff fino a `6876c057`; `HEAD` = `6876c057`, albero pulito).
  `gstack-skill-start --skill review`: la domanda sulla telemetria non fatta (nessun utente nella sessione; telemetria
  resta `off`). `gstack-review-log --start review` e `--start edge-case-audit`. `gstack-review-precision select
  --all-specialists`: `REVIEW_MODE: multi-agent`, `Dispatching 10 specialists: security, data-migration, api-contract,
  design, performance, state-machines, testing, maintainability, simplification, cross-cutting.` (conta tutto il diff
  del repository, 139 file; il bersaglio è la cartella `g1-g2`, 17 file, 651 righe in più). Questo agente non ha uno
  strumento per lanciare altri agenti: gli specialisti li ho applicati io, uno per uno, sui file di `g1-g2`:
  data-migration, design, state-machines non applicabili (nessuno schema, nessuna interfaccia grafica, nessuna macchina
  di approvazioni); api-contract: M1 (contratto del generatore), B1; testing: B2, i due consigli; security: rifatto il
  caso di codice estraneo del giro 1 (chiuso), percorsi e nomi con escape, niente `shell=True`; performance: niente di
  nuovo; maintainability: commento di `prova_pico.sh:75` (in B3); simplification: niente; cross-cutting ed edge-case
  (inline, "defensive-security and chaos engineer"): M1, B1, B4.
- **Passo 1.5 (piano = rilievi del giro 1):** `PLAN COMPLETION AUDIT`: 15 voci, 13 DONE, 2 PARTIAL (segno: M1; nomi
  separati: B1). Nessuna deriva fuori da `g1-g2` nel bersaglio.
- **Passo 3.5:** `gstack-gate-diff 28fe850f`: `listed=4 eligible=3 inspected=3 tagged={RH-13:3}`, nessuna riga in
  `g1-g2` (le tre sono in altre cartelle). `Gate edits: none in g1-g2`. Parole vietate: nessun elenco. Slop scan: non
  disponibile.
- **Passo 4.7 (QA, funzionale):** 7 catture con `gstack-qa-evidence` in `/home/claude/agw/rev-g12-gstack2/qa/`
  (`annotations.json`), più le prove a mano elencate sopra (`segni/`, `cost/`, `segno2/`, `prefisso/`, `picox/`,
  `segno-in/`, `xmask/`, `rifai/`).
- **Passo 4.8:** audit dei casi limite inline. `CODEX_MODE: not_installed`: voce esterna della skill non disponibile;
  il revisore esterno lo lancia il chiamante a parte, come nel giro 1.
- **Calibrazione:** `gstack-review-precision gate`: M1 tenuto come `CRITICAL` nella scala a due voti di gstack
  (difetto di comportamento provato); B1 tolto dalla porta (`source_quote_mismatch`), ma provato dalla cattura 003.
  Nella scala del progetto: M1 MEDIO (si ferma e si vede, non cambia numeri), B1 BASSO.
- **Passo 5.8:** `gstack-review-log` chiuso con `issues_found`, `completed: true` (review ed edge-case-audit).
- **Passo 5 (correzioni):** nessuna: revisione di sola lettura come chiesto.
