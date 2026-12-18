# plan-eng-review del piano A4 e A2 (18/12/2026)

Obiettivo della revisione (fisso): `docs/rtl-fpga/n4-memoria/PIANO-A4-A2.md`, commit 9321112, ramo `claude/agenti`.
Skill: gstack `plan-eng-review` (versione 1.0.0, preambolo 45dd687aefbf), eseguita da un revisore Claude lanciato dalla
sessione principale. Non ho letto i file in `docs/rtl-fpga/n4-memoria/gstack/` (regola del compito). Non ho
modificato altri file del repo. Prove fatte da me: lettura dei file, 5 piccole sintesi Yosys in `/tmp/rev-a2/`
(sorgenti in fondo), diff delle cartelle già preparate in `/tmp/a4/`, una lettura dell'articolo di Manticore.

**Esito: NON PULITO.** Rilievi provati: CRITICO 0, ALTO 1, MEDIO 5, BASSO 3.

## Come è andata la skill (passi e cosa ho saltato, con il motivo)

- **Scelta dell'obiettivo:** il compito nomina il file: eccezione 2 della skill, nessuna domanda.
- **Preambolo:** `gstack-skill-start` eseguito (`SKILL_START_PROTO: 1`, `SESSION_ID 415-1797600919-4d8211ee`).
  Il blocco "telemetry-prompt" chiedeva di cambiare la configurazione: **saltato** (il compito vieta telemetria e cambi
  di configurazione). Stessa cosa per la domanda "cross-project learnings" (configurazione): saltata, ricerca delle
  lezioni senza opzione: 0 lezioni.
- **Brain context:** "brain unreachable; no cache available" (nessun dato).
- **Ricerca web:** Aside non installato (`NEEDS_ASIDE`); ho usato WebFetch una volta (articolo di Manticore), senza
  nomi del progetto.
- **Design doc / piano CEO:** nessuno trovato. L'offerta di `/office-hours` è **saltata**: sessione lanciata da un
  altro agente, non c'è un utente a cui chiedere.
- **Domande (AskUserQuestion):** non disponibili qui; a ogni punto di decisione ho preso la raccomandazione, segnata
  "deciso dal revisore".
- **Voce esterna (Codex):** Codex non installato. La riserva della skill (sotto-agente "Plan" in background con
  TaskStop) **non è disponibile**: in questa sessione non ho lo strumento per lanciare sotto-agenti. Quindi "Outside
  voice unavailable: Agent/Plan non offerto a questo revisore". Il revisore esterno richiesto da `CLAUDE.md` va
  lanciato dalla sessione principale (questo rapporto non lo sostituisce).
- **PR, ship-policy, TODOS.md:** non esistono qui (nessun `TODOS.md`, nessun `.gstack/ship-policy.json`): righe
  segnate sotto.

## Passo 0: Scope Challenge

### A. Cosa esiste già

- A4: il Verilog di lr10 (`/tmp/ext/parendi-paperspace-demo`, commit 46cb8a77), l'imbracatura `common/VHarness.cpp`
  (copiata identica in `/tmp/a4/VHarness.cpp`: `diff` vuoto), il Makefile x86 (`common/rules.mk` r. 60-69,
  `medium/rocket/Makefile` r. 28-39), lo strumento `a4/SimRAMLoadHex.sv` e `a4/corsa_a4.sh`.
- A2: Yosys 0.72 (`yowasp-yosys -V`: "Yosys 0.72 (git sha1 fef57373c)"), `synth_xilinx -family xcup` funziona (provato).
  La formula dei core per FPGA è in `lab/rtl-fpga/n4-memoria/conti_n4.py` r. 25 e `conti_n4.awk` r. 18.
- Già fatto altrove? `git log origin/claude/agenti` non ha commit di A4 o A2 dopo il piano: no.

### Complessità

File nuovi proposti: circa 4-6 (`a4/` 2 già scritti più la preparazione, `a2/` 3-4 sorgenti e uno script, 2 file di
risultati). Nessuna classe o servizio nuovo. Sotto la soglia (8 file, 2 servizi): parte B saltata, "scope accepted
as-is".

### Righe di realtà

| Premessa del piano | Prova | Verdetto |
| --- | --- | --- |
| Corsa x86 con Verilator nel Makefile di Parendi | `rules.mk` r. 67-69 (`__VLT_FLAGS ... --cc --exe`) | vera |
| `mt-mm_32.hex` finisce da solo con "Test passed" e `$finish` | `SimMMIOToHostSnooper.sv` r. 38-46 | vera (se arriva entro 1 M cicli: non verificato, lo dice la corsa) |
| Vivado non raggiungibile | proxy: `www.xilinx.com`, `download.amd.com`, `www.amd.com` "HTTP 403 ... don't allow this host" (visto in questa sessione) | vera |
| Yosys 0.72 da PyPI, cartella isolata | `/home/claude/strumenti/venv-yosys/bin/yowasp-yosys -V` | vera |
| `SIZE(16384)` in `SimTLRAM.sv` r. 318 | r. 317-318 | vera |
| 2 scritture: "una porta di scrittura dalla rete, oltre a quella della pipeline" (`ISA.md` r. 122-123) | `ISA.md` r. 123 | vera |
| `LUT` legge 4 registri | `isa.csv` riga LUT: `a b c d` | vera |
| Manticore usa 4 copie con 1 scrittura | articolo arXiv 2301.09413: "four identical write-mirrored BRAMs" | vera (RIPORTATO) |
| Formula floor(1.680/b) "di `N4-MEMORIA.md`" | non è in `N4-MEMORIA.md`; è in `conti_n4.py` r. 25 | citazione sbagliata (R9) |

unverified=1 (fine del programma entro 1 M cicli; lo misura la corsa stessa).

```
REALITY: premise-table finding 8 vere, 1 citazione sbagliata, unverified=1 PIANO-A4-A2.md:48
REALITY: already-done pass nessun risultato A4/A2 su origin/claude/agenti PIANO-A4-A2.md:1
REALITY: surface-check pass verilator 5.054 e synth_xilinx -family xcup provati corsa_a4.sh:14
REALITY: binding-decisions finding Vivado chiesto da Mirco, piano usa Yosys senza chiederlo (R5) PIANO-A4-A2.md:3
REALITY: numbers finding uscita senza tetto LUT e senza secondo modo (R3, R4) PIANO-A4-A2.md:43
REALITY: deferred-asks pass A4 e A2 coperti; O8 sì e O5 no non chiedono lavoro qui PIANO-A4-A2.md:3
REALITY: pr-count n/a nessuna PR (lavoro su claude/agenti, niente ship-policy) PIANO-A4-A2.md:47
```

(`gstack-plan-reality check` non eseguito: il file del rapporto è fuori dal flusso standard e il controllo chiede
righe sul piano; le righe sono qui sopra.)

### C. Rilievi del passo 0

Nessun taglio. Scope accettato com'è. I rilievi sono nelle sezioni sotto.

## Sezione 1: Architettura

### A4: la prova risponde alla domanda? Sì, e anche meglio di quanto dice il piano

- L'indirizzo che arriva alla memoria è `d_address[16:3]` o `auto_in_a_bits_address[16:3]` (`SimTLRAM.sv` r. 322),
  14 bit. Con `SIZE(8192)` la porta ha 13 bit e Verilator tiene i bit [15:3] (troncamento, `-Wno-WIDTH`).
- Quindi: se nella corsa a 128 KiB `max_addr` < 8.192, ogni accesso ha il bit 16 = 0, e lo stesso accesso nella
  corsa a 64 KiB va alla stessa voce. Il resto del circuito è identico (`diff` delle due cartelle in `/tmp/a4`: solo
  r. 318, `.SIZE(16384)` contro `.SIZE(8192)`). **La corsa a 128 KiB da sola basta a rispondere "sì"; la seconda è
  una conferma.** Utile da scrivere: se la memoria non basta per due corse, la seconda si può saltare con questo
  argomento.
- Gli accessi contati sono veri: `wen = d_wb | a_fire & ...`, `ren = ~wen & a_fire` (`SimTLRAM.sv` r. 141-142).
- Corse deterministiche: `RANDOMIZE_REG_INIT` non è definita, `-URANDOMIZE_MEM_INIT -URANDOMIZE_GARBAGE_ASSIGN`,
  `--x-assign 0` (`corsa_a4.sh` r. 14-15): nessun valore iniziale a caso.
- `final` viene eseguito: `VHarness.cpp` r. 57 chiama `top->final()` dopo `$finish`.

### A2: le varianti coprono il banco del contratto? Solo con la variante più cara (R1)

Letture: al più 4 per istruzione (`LUT`); `ADDC`/`SUBB` leggono `V[a]`, `V[b]` e `C[c]`: 3 voci. Con `C` come 17° bit
4 porte di lettura bastano. Il piano ha ragione su questo. Scritture: 2 (pipeline e rete, `ISA.md` r. 123).

**Due forme (design-twice).** Il piano ha una forma per le 2 scritture su un solo clock: LVT. Una seconda forma,
diversa nella struttura, è il **banco diviso**: i registri scritti dalla rete in una metà (1.024), quelli scritti
dalla pipeline nell'altra; ogni metà ha 1 scrittura e 4 letture. Misura (Yosys 0.72, `synth_xilinx -family xcup`):

| Banco 2.048 × 17 | BRAM | LUT | FF | File |
| --- | --- | --- | --- | --- |
| 1 scrittura, 4 letture sincrone (variante 1) | 4 RAMB36E2 | 0 | 0 | `rf1w4r.v` |
| 2 scritture, 4 letture, LVT (variante 2) | 8 RAMB36E2 | 6.926 | 2.052 | `rflvt.v` |
| 2 scritture, 4 letture, **banco diviso** (manca nel piano) | **8 RAMB18E2 = 4 RAMB36** | 68 | 4 | `rfpart.v` |

Costo del banco diviso: una regola del compilatore (il `rd` di `SEND` sta nella metà della rete, la pipeline non
scrive lì), che è un cambio del contratto (`ISA.md` §4), non della codifica. Una terza forma, quella di Manticore:
secondo l'articolo (arXiv 2301.09413, letto oggi) i valori della rete sono messi nella memoria di programma e
eseguiti come `SET`, cioè passano dalla porta della pipeline, con 4 BRAM. Questo contraddice anche `ISA.md` r. 126
("Differenza da Manticore: nessuna") accanto alla r. 123: è fuori da questo piano, lo segnalo.

Scelta del revisore: misurare tutte e tre le forme a un clock (1, LVT, diviso) più la doppia frequenza, e scrivere il
costo di ognuna (BRAM, LUT, FF, regola del contratto).

**Bandiere rosse (8):** nessuna applicabile: il piano non crea moduli di codice usati da altro codice (sono prove).

**Guasto realistico per percorso nuovo:** A4: Verilator o g++ finiscono la memoria (R6); A2: Yosys trasforma la
memoria in FF e il conto dei BRAM esce 0 (R2).

## Sezione 2: Qualità

- R2, R4, R7, R9 (sotto).
- Diagramma del flusso di A4:

```
/tmp/ext/... (Verilog lr10) --prepara (NON salvato, R7)--> /tmp/a4/s16384/src, /tmp/a4/s8192/src
     |   (diff: solo SimTLRAM r.318; SimRAMLoadHex con misure)
     v
corsa_a4.sh: verilator -O3 --threads 1 --> make -j4 --> VMain +binary=mt-mm_32.hex +max-cycles=1000000
     |
     +-- "Test passed" (snooper r.45, $finish) --> final: riga N4A4 ---> confronto
     +-- "Test failed" (snooper r.42, $stop)  --> niente riga N4A4 ---> esito non definito (R8)
     +-- "Timed out!" (Main.sv r.36)          --> riga N4A4         ---> esito non definito (R8)
```

## Sezione 3: Prove (test)

Nessun framework di test nel progetto per queste prove (sono misure). Mappa dei percorsi:

```
PERCORSI                                             STATO
A4 corsa 128 KiB, max_addr < 8192                    [PIANIFICATO] decide da sola (vedi Sezione 1)
A4 corsa 64 KiB, stesse impronte                     [PIANIFICATO] conferma
A4 timeout o Test failed                             [GAP] nessun esito scritto (R8)
A2 variante 1 (1W4R)                                 [PROVATO dal revisore] 4 RAMB36E2
A2 variante 2 (LVT)                                  [PROVATO dal revisore] 8 RAMB36E2, 6.926 LUT
A2 banco diviso                                      [GAP] manca nel piano (R1); provato dal revisore: 8 RAMB18E2
A2 doppia frequenza                                  [PIANIFICATO] solo conto; i tempi no (scritto nel piano)
A2 controllo "nessuna memoria in FF o LUTRAM"        [GAP] (R2)
A2 secondo modo indipendente del conto               [GAP] (R4)
```

Prove da aggiungere (deciso dal revisore, da approvare dalla sessione principale):
- A2: per ogni variante, controllo nel log di Yosys che nessuna memoria sia finita in FF o LUTRAM (conteggio FDRE e
  RAM64M*/RAM32M* accanto ai RAMB). Value: protects=conto BRAM vero; fails_when=lettura asincrona o 2 scritture
  scritte come una memoria sola; why_new=nel piano non c'è; seam=none; no_claim=tempi e piazzamento.
- A2: conto a mano dalla forma dei blocchi (RAMB36E2 = 2K × 18, RAMB18E2 = 1K × 18) come secondo modo.
- A4: confronto di tutta l'uscita `corsa.txt` (non solo "Test passed") ed esito scritto per timeout e "Test failed".

Il "Test Plan Artifact" della skill non l'ho scritto nella cartella di stato di gstack: le prove sono quelle sopra.

## Sezione 4: Prestazioni (memoria e tempo)

- Memoria (R6): `corsa_a4.sh` r. 12 `ulimit -v 14000000` (KiB, 13,4 GiB) su una macchina da 15 GiB (`free -g`):
  sopra l'80% di `CLAUDE.md` (12 GiB circa). Mentre scrivevo, `verilator_bin` di lr10 era a 7,0 GB di memoria
  residente dopo 223 s (`ps -eo pid,rss,etimes,comm`). Poi `make -j 4` lancia 4 g++ sul C++ di lr10.
- Tempo: non stimabile senza la corsa; il piano lo dice.
- Yosys: le 5 sintesi qui sopra girano in meno di qualche minuto ognuna. Nota: con `ulimit -v 4000000` Yosys (WASM)
  non parte ("mmap failed to reserve 0x104000000 bytes"): se lo script di A2 mette un tetto alla memoria virtuale,
  deve essere più largo.

## Rilievi (con prova)

**R1 — ALTO.** `PIANO-A4-A2.md` r. 38-40: le varianti per 2 scritture sono solo LVT (8 BRAM) e doppia frequenza (tempi
non misurabili). Manca il banco diviso, che dà 2 scritture e 4 letture con **4 RAMB36 equivalenti** (prova: Yosys,
`rfpart.v` → 8 RAMB18E2, 68 LUT, 4 FF; `rflvt.v` → 8 RAMB36E2, 6.926 LUT, 2.052 FF). Con il piano com'è, la risposta
per il banco del contratto sarebbe 8 BRAM (core per FPGA dal tetto BRAM: floor(1.680/8) = 210, floor(2.016/8) = 252)
oppure 2 BRAM non verificabili nei tempi; con il banco diviso 4 BRAM (420 / 504). Il numero entra nelle decisioni O8
(N) e O5 (`N4-MEMORIA.md` §In breve punti 2-3). Correzione: aggiungere la variante "banco diviso" (e citare la forma
di Manticore, consegna come `SET`) con il cambio del contratto che chiede.

**R2 — MEDIO.** Il piano non fissa la forma del Verilog (lettura sincrona, una memoria per scrittore). Prova: Yosys con
lettura asincrona (`rf1w4r_async.v`) → 0 BRAM, 384 RAM64M8; con 2 scritture in una memoria sola (`rf2w4r.v`) → 0 BRAM,
34.884 FDRE, circa 117.000 LUT. In tutti e due i casi "BRAM per core" uscirebbe 0. Correzione: lettura sincrona,
banchi espliciti a 1 scrittura, e il controllo della Sezione 3.

**R3 — MEDIO.** Uscita (r. 43-44): i core per FPGA solo dal tetto BRAM. Con LVT il tetto vero è il LUT: 2.392 × 545 =
1.303.640 LUT (`CAPACITA.md` §2), diviso (545 + 6.926) = **174 core**, meno dei 210 del tetto BRAM. Correzione: per
ogni variante scrivere anche il tetto LUT e FF (dichiarando che i LUT di Yosys non sono quelli di Vivado).

**R4 — MEDIO.** A2 non ha un secondo modo indipendente (`CLAUDE.md`, "Calcoli e mercato": "rifatto in un secondo modo
indipendente"; nel piano r. 34-44 c'è solo Yosys). Il secondo modo naturale è il conto dalla forma dei blocchi
(2.048 × 17 sta in un RAMB36E2 da 2K × 18; 1.024 × 17 in un RAMB18E2 da 1K × 18), che risponde anche alla domanda
"Yosys conta i BRAM come Vivado?": per queste memorie semplici il numero dipende dalla forma del blocco, non dallo
strumento; per LUT e FF no.

**R5 — MEDIO.** Mirco ha chiesto Vivado (r. 3-4: "se il Vivado gratuito non supporta la VU47P, sintetizza su una FPGA
UltraScale+ supportata"); il piano passa a Yosys e lo scrive solo nel risultato (r. 36-38). La prova che Vivado non
si scarica c'è (proxy, HTTP 403 su `www.xilinx.com`, `download.amd.com`, `www.amd.com`). Ma è una scelta diversa da
quella chiesta: va detta a Mirco come "deciso da Claude, da rivedere", con l'alternativa che solo lui può attivare
(permettere quegli host nelle impostazioni di rete dell'ambiente e un account AMD: casi 2 di "Autorizzazione").

**R6 — MEDIO.** `corsa_a4.sh` r. 12 `ulimit -v 14000000` permette 13,4 GiB su 15 GiB, sopra il tetto dell'80% di
`CLAUDE.md` ("memoria usata sotto l'80% del tetto della sessione"). Correzione: tetto a circa 12 GiB
(`ulimit -v 12000000`) e `make -j` più basso se serve; il piano B (r. 27-28) c'è già.

**R7 — BASSO.** `corsa_a4.sh` r. 6 rimanda a `prepara_a4.sh`, che non è nel repo (`ls lab/rtl-fpga/n4-memoria/a4/`:
solo `SimRAMLoadHex.sv` e `corsa_a4.sh`). Le cartelle in `/tmp/a4` sono giuste (verificato con `diff`: solo r. 318,
`SimRAMLoadHex.sv` con le misure, `Main.sv` aggiunto), ma la preparazione va salvata con i dati.

**R8 — BASSO.** Esiti non scritti per "Timed out!" (`Main.sv` r. 35-37, `+max-cycles=1000000`) e "Test failed"
(`SimMMIOToHostSnooper.sv` r. 42-43 chiama `$stop`: `final` non gira e la riga N4A4 non esce). Con l'"Esito no" di
r. 22 si andrebbe al piano B per un motivo che non è la memoria. Inoltre il confronto (r. 17-18) dovrebbe essere su
tutta l'uscita, che comprende anche gli "Unexpected MMIO write" (r. 48 del modulo).

**R9 — BASSO.** r. 44: la formula floor(1.680/b), floor(2.016/b) non è in `N4-MEMORIA.md` (grep: nessun risultato);
è in `lab/rtl-fpga/n4-memoria/conti_n4.py` r. 25 e `conti_n4.awk` r. 18.

Confermato senza rilievi: A4 (argomento del bit 16, Sezione 1); letture del banco (4 bastano, anche per `ADDC`);
variante 1 = 4 RAMB36E2 come la stima di `CAPACITA.md` §2; il limite di A4 (programma, non chip, r. 23) è scritto.

## Registro delle decisioni (deciso dal revisore)

| ID | Rilievo | Scelta | Stato |
| --- | --- | --- | --- |
| D1 | R1 | aggiungere la variante "banco diviso" e citare la forma di Manticore | deciso dal revisore, da approvare |
| D2 | R2 | fissare la forma del Verilog e aggiungere il controllo | deciso dal revisore, da approvare |
| D3 | R3 | aggiungere il tetto LUT/FF all'uscita | deciso dal revisore, da approvare |
| D4 | R4 | secondo modo: conto dalla forma dei blocchi | deciso dal revisore, da approvare |
| D5 | R5 | dirlo a Mirco prima, con l'alternativa | deciso dal revisore, da approvare |
| D6 | R6 | tetto della memoria a 12 GiB | deciso dal revisore, da approvare |
| D7-D9 | R7-R9 | salvare `prepara_a4.sh`, esiti per timeout/failed, citazione giusta | deciso dal revisore, da approvare |

Approval readiness: nessuna approvazione vera (revisore senza utente): tutte le scelte restano da approvare.

## NOT in scope

- La sintesi del core intero (O1 della fase 3): il piano misura solo il banco dei registri.
- I tempi della doppia frequenza: Yosys non li dà; il piano lo scrive.
- A1 e A3: punti aperti separati.

## What already exists

Verilog di Parendi, imbracatura, Makefile (riusati com'è); `conti_n4.py`/`.awk` per i core per FPGA (riusare, non
riscrivere).

## Failure modes

| Percorso | Guasto realistico | Coperto? | Silenzioso? |
| --- | --- | --- | --- |
| A4 Verilator/g++ | memoria finita | piano B r. 27-28; tetto sopra l'80% (R6) | no (errore visibile) |
| A4 corsa | timeout o Test failed | no (R8) | sì per la riga N4A4 |
| A2 Yosys | memoria mappata in FF/LUTRAM, BRAM = 0 | no (R2) | **sì: gap critico se non si aggiunge il controllo** |

1 gap critico (A2, conto a 0 BRAM senza errore), che sparisce con la correzione di R2.

## Parallelizzazione

Due corsie indipendenti: A4 (Verilator, pesante in memoria) e A2 (Yosys, leggero). Possono andare insieme solo se la
memoria resta sotto l'80% con le due accese; altrimenti A2 dopo A4.

## Implementation Tasks

- [ ] **T1 (P1, umano ~2h / CC ~15min)** — a2 — aggiungere il banco diviso (e la forma di Manticore) — da R1 — `lab/rtl-fpga/n4-memoria/a2/`, piano r. 38-40 — Verifica: 8 RAMB18E2.
- [ ] **T2 (P1, ~1h / ~10min)** — a2 — lettura sincrona, banchi espliciti, controllo FF/LUTRAM — da R2.
- [ ] **T3 (P2, ~30min / ~5min)** — a2 — tetto LUT/FF nell'uscita — da R3.
- [ ] **T4 (P2, ~30min / ~5min)** — a2 — conto dalla forma dei blocchi — da R4.
- [ ] **T5 (P1, ~10min / ~2min)** — piano — riga per Mirco su Vivado/Yosys — da R5.
- [ ] **T6 (P2, ~5min / ~1min)** — a4 — `ulimit -v` a 12 GiB — da R6.
- [ ] **T7 (P3)** — a4 — salvare `prepara_a4.sh`; esiti per timeout e Test failed; confronto su tutta l'uscita — da R7, R8.
- [ ] **T8 (P3)** — piano — citazione della formula — da R9.

## Unresolved decisions

D1-D9 da approvare dalla sessione principale (nessun utente in questa revisione).

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe scritte (pr-count n/a), 1 premessa non verificata
- Architecture Review: 3 issues (R1, R3, R5)
- Code Quality Review: 3 issues (R4, R7, R9)
- Test Review: diagramma fatto, 2 gap del piano (R2, R8)
- Performance Review: 1 issue (R6)
- NOT in scope: scritto
- What already exists: scritto
- TODOS.md updates: 0 (file assente)
- Failure modes: 1 gap critico (R2)
- Unresolved decisions: 9
- Outside voice: Codex non installato; riserva (sotto-agente Plan) non disponibile per questo revisore — unavailable
- Parallelization: 2 corsie, 1 parallela se c'è memoria
- Lake Score: N/A

## Sorgenti delle prove Yosys (in `/tmp/rev-a2/`, comando uguale per tutti)

```
yowasp-yosys -q -p "read_verilog X.v; synth_xilinx -family xcup -top X; tee -o X.stat stat"
```

```verilog
// rfpart.v: pipeline scrive in [0,1023], rete in [1024,2047]; 4 letture
module rfpart(input clk, input we0, we1, input [9:0] wa0, wa1, input [16:0] wd0, wd1,
  input [10:0] ra0, ra1, ra2, ra3, output [16:0] q0, q1, q2, q3);
  reg [16:0] lo [0:1023]; reg [16:0] hi [0:1023];
  reg [16:0] l0,l1,l2,l3,h0,h1,h2,h3; reg s0,s1,s2,s3;
  always @(posedge clk) begin
    if (we0) lo[wa0] <= wd0;
    if (we1) hi[wa1] <= wd1;
    l0 <= lo[ra0[9:0]]; l1 <= lo[ra1[9:0]]; l2 <= lo[ra2[9:0]]; l3 <= lo[ra3[9:0]];
    h0 <= hi[ra0[9:0]]; h1 <= hi[ra1[9:0]]; h2 <= hi[ra2[9:0]]; h3 <= hi[ra3[9:0]];
    s0 <= ra0[10]; s1 <= ra1[10]; s2 <= ra2[10]; s3 <= ra3[10];
  end
  assign q0 = s0 ? h0 : l0; assign q1 = s1 ? h1 : l1; assign q2 = s2 ? h2 : l2; assign q3 = s3 ? h3 : l3;
endmodule
```

`rf1w4r.v`: una memoria `reg [16:0] m [0:2047]`, 1 scrittura, 4 letture registrate. `rf2w4r.v`: come sopra con due
`if (weN) m[waN] <= wdN`. `rf1w4r_async.v`: letture con `assign`. `rflvt.v`: due banchi da 1 scrittura e 4 letture
più `reg lvt [0:2047]` scritta da tutte e due le porte.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | Codex (non installato), riserva non disponibile | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 9 issues (1 ALTO, 5 MEDIO, 3 BASSO), 1 critical gap |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** Codex, plan-review, unavailable (non installato; sotto-agente Plan non offerto a questo revisore). Il revisore esterno di `CLAUDE.md` va lanciato dalla sessione principale.
- **VERDICT:** NON PULITO (1 ALTO). Nessuna review CLEAR; eng review required dopo le correzioni.

**UNRESOLVED DECISIONS:**
- D1-D9: correzioni R1-R9 decise dal revisore, da approvare dalla sessione principale
