# Banco UVM con 1, 2, 4 e 8 agenti e ricognizione U5: revisione gstack `review`, giro 1 (21/12/2026)

**Bersaglio:** commit `dd3df4ed` del ramo `claude/agenti`, diff `git diff 9572a363 dd3df4ed` (19 file, +1213):
`lab/rtl-fpga/g0-u0/agenti/` (codice, script, `RISULTATI.md`, `risultati/`) e `lab/rtl-fpga/g0-u0/u5/RICOGNIZIONE.md`.

**Domande:** il codice misura quello che dice la relazione? Ogni numero è vero rispetto a `agenti/risultati/` e ha
l'etichetta giusta? Le conclusioni per lr10 seguono dai numeri? Ogni affermazione della ricognizione U5 è vera
rispetto ai repository ai commit scritti?

## Esito: NON PULITO

**0 CRITICO, 1 ALTO, 2 MEDIO, 2 BASSO.**

- **ALTO 1** (`agenti/RISULTATI.md`): la risposta in breve per lr10 usa solo il modo 1. Questa scelta poggia su
  un'ipotesi che la relazione stessa scrive come non verificata. Con lo stesso conto di G0 ("caso meno favorevole":
  modo 1 dal lato di Verilator, modo 2 dal nostro), i numeri dello stesso file danno **0,94-1,01×** con UVM 2020 e 8
  agenti. La relazione invece scrive "il prodotto resta più veloce di Verilator" e "la stima del piano regge".
- **MEDIO 1** (`u5/RICOGNIZIONE.md`): l'esempio di Antmicro non ha un chip. `reg_dut` l'abbiamo scritto noi in U0.
  Quindi non è "un banco pubblico che si può usare per U5", e i chip pubblici con RTL vera sono 4, non 5.
- **MEDIO 2** (`u5/RICOGNIZIONE.md`): la strada proposta per la MMU di C910 ("si salta il modello privato con i test
  che non lo chiamano, da verificare") non va così com'è. Il Makefile collega il modello privato a ogni costruzione
  con Verilator, anche quella di `mmu_base_test`. La verifica si poteva fare (l'ho fatta in due minuti).
- **BASSO 1** (`agenti/RISULTATI.md` r. 89): il rumore arriva fino al 52%, non al 40%.
- **BASSO 2** (`agenti/rifai_agenti.sh`): una ripetizione dura 31-34 minuti, non 20. Inoltre con il valore di
  default lo script rifà 3 ripetizioni di ogni variante, mentre la relazione ne ha 10 per le varianti `rtl`.

Il resto è **confermato**: il banco con N agenti usa le classi di G0 senza cambiarle, ogni agente controlla la sua
copia, l'impronta attesa è giusta (rifatta in un terzo modo), le due analisi sono indipendenti e rifanno byte per
byte i file in `risultati/`, e tutti gli altri numeri della relazione tornano. Tabelle sotto.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md`, in modalità full con `--all-specialists`. Ho letto
`sections/preamble.md`, `full-workflow.md`, `edge-case-audit.md` (la parte che serve), `review-army.md` (indice e passi)
e l'indice di `plan-completion.md` e `shared-code-reuse.md`. Come checklist ho usato quella attiva che stampa
`gstack-review-precision select`.

**Binari di gstack che ho lanciato** (in un clone del repo, `/tmp/rev17/repo`: ramo `rev` su `dd3df4ed`, ramo `base`
su `9572a363`; `git diff base --stat`: 19 file, +1213, cioè il bersaglio):
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`. Non ho fatto domande
  all'utente e non ho cambiato impostazioni.
- `gstack-contributor-mode detect`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR).
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due
  (review: `issues_found`, 5 rilievi; edge-case: `clean`, `source: in-host`).
- `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 1213`,
  checklist attiva di 10 voci, "Dispatching 10 specialists: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting."
- `gstack-gate-diff base`: `listed=2 eligible=2 inspected=2 unread=0 tagged={RH-13:2}`, su `genera.py` e
  `prepara_multi.py`. Sono file nuovi: non allentano nessun test, soglia o controllo che c'era prima. **Gate edits:
  2 listed, 2 read, 0 findings.**
- `gstack-banned-terms`: `none`. `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (nel clone non c'è
  `origin/<base>`, e il repo non ha `.gstack/approval-classes.json`).
- `gstack-codex-probe preflight`: `CODEX_MODE: offline` (Codex non è installato). La voce esterna del passo 4.8 non
  c'è: per la regola del progetto il revisore esterno è un'altra istanza di Claude, lanciata da chi mi ha lanciato.
- `gstack-skill-end`.

**Cose che ho fatto a mano:**
- **Sotto-agenti.** In questa sessione non ho lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho
  fatti io, uno dopo l'altro (tabella in fondo).
- **`gstack-review-precision gate`:** non lanciato, perché serve solo con un CRITICAL. Nella scala di gstack i 5
  rilievi sono INFORMATIONAL: sono errori di testo e di conclusione, non errori di comportamento del codice.
- **QA del passo 4.7:** al posto delle prove funzionali ho fatto le prove a riga di comando qui sotto: ho rilanciato
  5 eseguibili già costruiti, ho rifatto le due analisi e ho provato i loro controlli con tre CSV rotti apposta.
- **Plan completion (passo 1.5):** non c'è un piano legato al ramo. Ho preso l'intento dalla richiesta scritta in
  `RISULTATI.md` r. 3-5 e da `PIANO-v4.md` r. 479. Scope Check: CLEAN (il commit non tocca file di G0, del motore o
  del compilatore: `git show --stat dd3df4ed`). Diff letto tutto.

**Dove ho lavorato:** solo in `/tmp/rev17` (clone, eseguibili rilanciati con i log in `/tmp`, repository pubblici,
prove del convertitore), cancellata alla fine. `/home/claude/agw/lav` l'ho solo letto. Gli strumenti di gstack scrivono
il loro registro in `/root/.gstack/projects/claude-fenvix/`, come nei giri prima. Nel repo ho scritto solo questo file,
senza commit.

## Rilievi

### ALTO 1. La conclusione per lr10 dipende dal modo 1, scelto con un'ipotesi non verificata

**Dove:** `agenti/RISULTATI.md` r. 24-47 (risposta in breve, tabella e "Cosa vuol dire") e r. 105-107.

**Cosa dice la relazione:** la tabella della velocità su lr10 usa solo il modo 1 (chip in Verilator). R. 41 dice "La
stima del piano regge" e r. 46 "Il prodotto resta più veloce di Verilator con un banco UVM vero". La scelta del modo 1
è spiegata solo nel "Punto aperto" (r. 105-107): "Ipotesi: il modello C++ del motore … e UVM 2020 si contendono la
cache … quindi il numero che conta per lr10 è il modo 1; ma l'ipotesi va provata". La stessa relazione scrive la causa
come NON verificata (r. 15 e r. 104).

**Prova.** Se l'ipotesi è falsa, cioè se il costo in più viene dall'incontro fra UVM 2020 e il guscio e non dal
modello, nel prodotto il nostro lato paga il B del modo 2. Il lato di Verilator paga invece quello del modo 1. È proprio
il "caso meno favorevole" che G0 calcola e scrive (`../RISULTATI.md` r. 123-125: "Se si conta il modo 1 sul lato di
Verilator e il modo 2 sul lato nostro"). Con le mediane di `risultati/analisi_agenti_awk.txt` e la formula della
relazione (`rel = (T_VER + B1) / (T_NOI + B2 + RT)`):

| UVM, N | B1 (modo 1) | B2 (modo 2) | velocità RT 0 / 2 / 10 µs, caso meno favorevole | relazione (solo modo 1) |
| --- | --- | --- | --- | --- |
| 2020, 4 | 28,98 | 51,87 | 1,56 / 1,52 / 1,40 | 2,11 / 2,04 / 1,83 |
| 2020, 8 | 46,26 | 117,26 | **1,01 / 0,99 / 0,94** | 1,87 / 1,83 / 1,67 |
| 2017, 8 | 42,89 | 49,57 | 1,76 / 1,72 / 1,58 | 1,91 / 1,86 / 1,70 |

(conto rifatto con `python3 -I -c` su quei numeri). Anche con il solo modo 2, `analisi_agenti_awk.txt` dà
1,47 / 1,45 / 1,38 con UVM 2020 e 8 agenti, e la quota del 50% già con 7,4 agenti (non 21-22).

Non è rumore. La corsa di gus-uvm20 più veloce con 8 copie (606,19 µs) meno la gus-base più lenta (502,77 µs) fa
103 µs, più del doppio del B del modo 1 (46,26 µs) (`misure_agenti.csv`: 376,765 s e 312,485 s su 621.533 cicli).

Quindi con UVM 2020 e 8 agenti, in un caso che la relazione non sa escludere, il prodotto non è più veloce di
Verilator. La risposta in breve presenta come conclusione una cosa che vale solo se l'ipotesi è vera.

**Come si sistema (una delle due):** (a) nella risposta in breve si scrive che la tabella vale se l'ipotesi della
cache è vera, e si aggiunge la riga del caso meno favorevole con questi numeri, come in G0. Oppure (b) si fa prima la
prova con `cachegrind` già proposta a r. 107-110 (0 €, circa 1 h) e si scrive la conclusione dopo.

### MEDIO 1. L'esempio di Antmicro non ha un chip: `reg_dut` è nostro

**Dove:** `u5/RICOGNIZIONE.md` r. 22-23 e riga 32 della tabella ("Esempio Antmicro | e2c9b49a | registro (`reg_dut`)
| … | niente: già usato in U0 con il guscio").

**Prova:** in `antmicro/verilator-uvm-example` al commit `e2c9b49a` (`git ls-tree -r HEAD`) ci sono solo `tb.sv`,
`sig_*.sv/svh` e i file di contorno. `tb.sv` ha il solo modulo `tbench_top`, che istanzia l'interfaccia `sig_if` e non
istanzia nessun chip (`git grep -n module HEAD -- '*.sv'`: una riga, `tb.sv:1: module tbench_top;`). `reg_dut` è
`lab/rtl-fpga/g0-u0/u0/reg_dut.v`, scritto da noi. Il suo commento r. 1 dice "chip minimo da mettere fra driver e
monitor dell'esempio Antmicro (che di suo non ha un chip …)".

**Perché conta:** U5 chiede banchi pubblici con il loro chip ("stesso esito e stessa copertura con e senza guscio",
piano r. 479). Per lo stesso motivo la ricognizione scarta `axi-vip` (r. 34: "non ha un chip … non c'è niente da
mettere dietro il guscio"), ma tiene l'esempio di Antmicro. Allora:
- "oltre all'esempio di Antmicro" (r. 22) non vale: oggi i banchi pubblici usabili per U5 sono 0, non 1;
- "3 dei 5 chip con RTL vera" (r. 23) diventa 3 su 4 (`memory`, `regfile`, `adder` e la MMU di C910).

La conclusione principale (U5 dipende da N5) non cambia, anzi si rafforza.

### MEDIO 2. Il modello privato della MMU entra in ogni costruzione con Verilator

**Dove:** `u5/RICOGNIZIONE.md` r. 46-48: "Per la MMU il modello privato si salta usando i test che non lo chiamano (da
verificare nel Makefile: `mmu_base_test` …), oppure si prende solo l'esito dello scoreboard interno."

**Prova:** in `tenstorrent/tt-riscv-mmu-tb` al commit `b0847b7d`:
- `Makefile` r. 133-139: "Whisper reference model (libdvmmu.a) + its DPI wrapper, compiled into simv",
  `DVMMU_DIR = external/tt-whisper-mmu`;
- `Makefile` r. 655, nel target `compile` di Verilator (r. 642, con r. 644 "EXPERIMENTAL: building full UVM TB with
  Verilator"; anche la costruzione di r. 374, per gli altri simulatori, lo collega a r. 383):
  `$(abspath $(WHISPER_OBJ)) $(abspath $(DVMMU_LIB))` sono sempre nella riga di Verilator, senza condizioni e qualunque
  sia `TEST`;
- `Makefile` r. 356-357: l'oggetto `whisper_dv_mmu_dpi.o` si compila con `-I$(DVMMU_DIR)`, cioè con il repository
  privato;
- README r. 16-17 e r. 21: "Every translation is scored against the Whisper reference model".

Quindi nessun test, nemmeno `mmu_base_test`, si costruisce con il Makefile del banco senza il repository privato. Lo
scoreboard confronta con Whisper, quindi non c'è un "esito dello scoreboard" che stia in piedi da solo. Per usare la
MMU servirebbe un sostituto delle funzioni DPI di Whisper scritto da noi (che però non dà più lo stesso controllo del
banco vero), oppure aspettare che il repository diventi pubblico. Il "da verificare" si poteva togliere leggendo il
Makefile (regola di `CLAUDE.md`, 13/12).

### BASSO 1. Il rumore arriva fino al 52%, non al 40%

**Dove:** `agenti/RISULTATI.md` r. 89: "la stessa corsa breve cambia fino al 40%".

**Prova:** massimo/minimo per variante da `misure_agenti.csv`: rtl-uvm20 con N = 1 dà 21,783 / 14,292 = 1,524
(**52%**), rtl-base con N = 1 dà 1,462 (46%). L'esempio della relazione (rtl-uvm17, N = 8) dà 1,397. Non cambia
nessuna conclusione, ma il numero va corretto (per esempio "fino al 52%").

### BASSO 2. `rifai_agenti.sh`: il tempo per ripetizione e il numero di ripetizioni

**Dove:** `agenti/rifai_agenti.sh` r. 5 ("20 min per ripetizione") e r. 9 (`R=${2:-3}`, una sola chiamata di
`misura_agenti.sh` per tutte le varianti, r. 38). Insieme a `RISULTATI.md` r. 73-76 ("10 ripetizioni delle varianti
con il chip in Verilator, 3 di quelle dietro il guscio"; "`rifai_agenti.sh CARTELLA_NUOVA` rifà tutto da zero").

**Prova:** la somma dei `secondi` di `misure_agenti.csv` per le ripetizioni 1-3 (tutte le varianti) fa 1854, 2042 e
1976 s, cioè **31-34 min**, non 20. Con il valore di default lo script fa 3 ripetizioni anche delle varianti `rtl`, non
le 10 della relazione. Le "2 ore" di r. 76 vanno bene come ordine di grandezza (circa 36 min di costruzione da
`costruisci_rtl.txt` e `costruisci_gus.txt`, più le prove rotte, più 3 × 33 min). Si sistema scrivendo 30-35 min e
come rifare le 10 ripetizioni `rtl` (per esempio una seconda chiamata con `PRIMA=4`).

## Confermati (con la prova)

### Il codice misura quello che dice la relazione

| Domanda | Prova | Esito |
|---|---|---|
| Il banco con N agenti usa le classi di G0 così come sono | `costruisci_agenti.sh` r. 37-39 compila `$G0/pico_if.sv $G0/pico_pkg.sv` (`G0=$QUI/../uvm-pico`); `git show --stat dd3df4ed`: nessun file di `uvm-pico/` cambiato; `Vtb__verFiles.dat` di `n8/obj-rtl-uvm17`, `n8/obj-gus-uvm20`, `n1/obj-rtl-uvm20`, `n8/obj-rotto-uvm17`: i sorgenti sono quelli del repo, con le stesse date e dimensioni di oggi | vero |
| Ogni agente controlla la sua copia | `genera.py` r. 24-32: `vif<i>` è legato alle porte `_<i>` di `multi` e dato a `uvm_test_top.env.agt<i>.*`; `multi_pkg.sv` r. 50-54: memoria `mem<i>` solo per `env.agt<i>.*`, r. 30 monitor `i` → scoreboard `i`, r. 59-67 controlli per ogni agente. Il percorso `env.agt1.*` non prende `agt10` (serve il punto dopo `agt1`) | vero |
| Il guscio rotto è preso solo sull'agente della copia sbagliata | rilanciato `n1/obj-rotto-uvm17`: 5 `UVM_ERROR`, tutti di `agt0.mon` o "agente 0"; `n1/obj-rotto-base`: uscita 1, "Assertion failed in tb.b0.banco"; `risultati/prove_rotte.txt` uguale per N = 1, 2, 4, 8 | vero (provato con UVM 2017 e con il banco senza UVM, come dice r. 116) |
| Il guscio con N copie fa lo stesso di quello di G0 | `guscio_multi.cpp` contro `guscio/guscio_pico.cpp`: stessa `scrivi`/`leggi`, stesso ordine (ingressi, Vcycle, lettura); `prima[i] = ora[i]` prima del Vcycle dà il ritardo di un ciclo come in G0; `prepara_multi.py` controlla nomi e larghezze di ingressi e registri | vero |
| `banco1.sv` ha la stessa logica di `tb_base.sv` | confronto riga per riga: stessa memoria, stessi tempi (`<= #1`), stessa impronta; al trap scrive `ok` e `finito` invece di `$fatal`/`$finish`, e `tb_base_N.sv` chiude quando tutte le copie hanno finito | vero |
| L'impronta attesa è giusta | terzo calcolo indipendente (FNV-1a sui byte di `0x68aff4b0567ced7e.to_bytes(8,'little')` ripetuti N volte): `25f95a66e5a3a271`, `a666c9a5ed8bef9d`, `d6cefb2d1a029775`, `00ef9d4098959b85`, uguali a Python, awk e a tutte le 39 corse di ogni N del CSV; rilanciati `n2/obj-rtl-base` e `n2/obj-rtl-uvm17` (`a666c9a5ed8bef9d`, OK) e `n1/obj-rtl-uvm20` (`25f95a66e5a3a271`, `UVM_ERROR 0`) | vero |
| Le due analisi sono indipendenti e danno i numeri scritti | `analisi_agenti.py` (medie, minimi quadrati) e `analisi_agenti.awk` (mediane, pendenza fra N = 1 e 8, aritmetica a 64 bit in due metà) rifatte su `risultati/misure_agenti.csv`: uscita identica byte per byte a `risultati/analisi_agenti.txt` e `analisi_agenti_awk.txt` (`diff` vuoto) | vero |
| I controlli delle analisi funzionano | tre CSV rotti apposta: impronta di N = 4 su una riga di N = 8 → Python e awk escono con 1 ("corse non valide" / "corsa non valida"); una variante tolta → tutte e due "varianti mancanti"; 621534 cicli → tutte e due si fermano | vero |
| Le 156 corse | CSV di 157 righe: 4 N × (3 varianti × 10 + 3 × 3) = 156, tutte `621533,OK`; `cmp` con `/home/claude/agw/lav/misure_agenti.csv`: uguali; 156 log `corsa-*.log`: tutti i log UVM con `UVM_ERROR : 0` e `UVM_FATAL : 0`, tutti i log base con "G0 base: OK"; i file generati da `genera.py` oggi sono uguali a quelli in `agw/lav/nN` | vero |

### I numeri della relazione

| Frase (r.) | Prova | Esito |
|---|---|---|
| 4,51 e 4,55 µs (mediane), 4,74 e 4,42 (retta) (r. 24-25) | awk: "per agente in più 4.51 / 4.55"; Python: "retta 6.54 + 4.74*N", "11.05 + 4.42*N" | vero |
| 11-16 µs con un agente, 43-46 µs con 8 (r. 25-26) | mediane 11,29 / 14,41 e 42,89 / 46,26; medie 11,87 / 15,60 e 44,36 / 46,21 | vero |
| Tabella r. 30-35 (B, quota, velocità) | 24 numeri su 24 uguali alle righe `rtl` di `analisi_agenti_awk.txt` | vero |
| "con le medie B cambia fino a 1,5 µs" (r. 37-38) | differenza media − mediana massima: 44,36 − 42,89 = 1,47 | vero |
| Piano 1,4-2,1× per il 20-50% (r. 41-42) | `velocita.py` r. 31-33: s = 20% → 2,14 / 1,85; s = 50% → 1,50 / 1,40 | vero (RIPORTATO dal piano, STIMATO giusto) |
| 20% con 3,6-4,5 agenti, 50% con 21-22 (r. 42-43) | Python 4,3 / 3,6 e 21,4 / 21,9; awk 4,5 / 3,8 e 22,4 / 21,5 | vero |
| 1,4-1,5× con la quota del 50% (r. 44-45) | Python: "quota 50%: RT 0 1.50, RT 10 1.40" | vero |
| Un quarto dei passaggi (r. 49-50) | 153.693 / 621.533 = 0,247 (log `n8/corsa-rtl-uvm17-1.log`, ogni agente: "accessi 153693"); scritto STIMATO | vero |
| Strada B e test lungo nel piano (r. 48-52) | `STIMA.md` §4: "Strada B … Non prima dei numeri della fase 4"; "si vende il test lungo, dove resta il 3×" | vero |
| Core e VCPL (r. 57-59) | `risultati/chip.txt`; G0 VCPL 587 (`../RISULTATI.md` r. 69) | vero |
| Tabella delle medie (r. 82-87) | 24 numeri su 24 uguali a `analisi_agenti.txt` | vero |
| G0: 9,0-12,6 µs e 0,62 µs; oggi 0,76-1,12 (r. 91-92) | `../RISULTATI.md` r. 19-20 e r. 102; min/max di rtl-base con N = 1: 0,763 / 1,115 | vero |
| Modo 2 contro modo 1 (r. 96-99) | awk: 4,77 / 4,51; differenze UVM 2017 4,92 / 8,28 / 8,45 / 6,68; Python 29,96 con N = 8; CSV gus-uvm17 N = 8: 342,858 / 389,093 / 341,004 s; UVM 2020: 28,82 / 18,37, 51,87 / 28,98, 117,26 / 46,26 | vero |
| 1,6-2,5 volte; 377-422 s contro 309-312 s (r. 103-104) | 28,82 / 18,37 = 1,57; 117,26 / 46,26 = 2,53; CSV 376,765-421,674 e 309,854-312,485 | vero |
| Etichette | T_VER RIPORTATO e T_NOI, RT STIMATO come in `velocita.py` r. 8-13; misure MISURATO; lr10 STIMATO; covergroup RIPORTATO (blog Antmicro 10/2025: "parsing of covergroup constructs and their initial elaboration", nessuna esecuzione dichiarata) | giuste |

### La ricognizione U5

Repository clonati con `git clone --depth 1 --filter=blob:none --no-checkout`. Il commit in cima è quello scritto
per tutti e 8: `e2c9b49a`, `589d1af9`, `933d67da` (ramo `verilator`), `f6afd725`, `41aed9ff`, `b0847b7d`,
`f3bbd357` (ramo `tt-mmu-fixes`, ed è anche il commit fissato come sottomodulo in `tt-riscv-mmu-tb`), `fd11c3df`.

| Affermazione | Prova | Esito |
|---|---|---|
| Righe del piano 479, 75, 77, 550 | `PIANO-v4.md`: r. 479 U5; r. 75 UVM su G1-G4; r. 77 "FNX-IR v2 accetta" il reset asincrono attivo basso; r. 550-551 "il loro chip si passa prima dal convertitore, guardando la memoria" | vero |
| `mem-tb`: memoria 4×8, `mem` scritta con `=` in `always @(posedge reset)`, due fronti; da verificationguide.com | `tests/uvm-testbenches/mem-tb/hdl/design.sv`: `ADDR_WIDTH = 2`, `DATA_WIDTH = 8`, `always @(posedge reset) … mem[i] = 8'hFF`; intestazioni "www.verificationguide.com" | vero |
| `mem-tb`: il convertitore si ferma (Q5), MISURATO | `converti.mlir_da_verilog` + `converti_testo` sul file: "variabile mem scritta con '=' in un blocco con fronte … (Q5)" | vero |
| `mem-tb` gira per Antmicro | blog Antmicro 10/2023: "successfully running a UVM memory testbench", con il percorso `tests/uvm-testbenches/mem-tb`. Nel repository non c'è un risultato salvato per `mem-tb` (in `output-master/` c'è solo `uvm-cookbook.xml`): la fonte giusta è il blog (RIPORTATO), non "DICHIARATO dal repository". Il fatto è vero, quindi non lo conto come rilievo | vero nel fatto |
| `axi-vip`: nessun chip | `modules/vip/axi/axi_tb_top.sv`: solo `sys_if`, `axi_if` e `test_initiator`; c'è `axis_memory.svh`; blog 09/2024: "Verilator can now simulate axi-vip" | vero |
| Cookbook: 33 provati, 21 passano, 12/09/2025, Verilator di sviluppo; sorgenti fuori dal repository | `output-master/uvm-cookbook.xml`: `pass="21" fail="12"`, `generated="2025-09-12…"`, "Verilator 5.041 devel"; `scripts/test-cookbook` r. 15 `UVM_COOKBOOK="$3"`, r. 51; `tests/uvm-cookbook/*` contiene solo `test_config.sh` | vero |
| `UVM_3.1_Testbench`: MIT, regfile 16×8, reset asincrono, porta a interface, Verilator 5.055 di sviluppo, UVM della CHIPS Alliance | `LICENSE` MIT; `tb/regfile.sv`: `logic [7:0] mem [16]`, `always_ff @(posedge vif.clk, negedge vif.rst_n)`, porta `regfile_if vif`; readme: "5.055 devel", "chipsalliance/uvm-verilator" | vero |
| `regfile`: "Unsupported: Interfaced port on top level module", MISURATO | convertitore lanciato: "%Error-UNSUPPORTED … Unsupported: Interfaced port on top level module" | vero |
| `Verilator_UVM`: sommatore con uscite a registro, reset asincrono, MISURATO | `rtl/adder.sv`: `always_ff @(posedge clk or negedge rst_n)`; convertitore: "registro valid_out: reset asincrono non preso direttamente … non supportato in v0 (S8c-bis)" | vero |
| MMU di C910: Verilator di default, v5.050; `ct_mmu_iplru.v` r. 396; modello privato; `gated_clk_cell` è un `assign` | README r. 39 "(default simulator)", r. 132 `v5.050`; `ct_mmu_iplru.v` r. 396 `always @(posedge lru_clk or negedge cpurst_b)`; `.gitmodules` "the repo is still private"; `gated_clk_cell.v` r. 47 `assign clk_out = clk_in;` | vero (per la strada proposta vedi MEDIO 2) |
| `Ibex_dv`: pyuvm con cocotb | README: "UVM environment (pyuvm + cocotb)" | vero |

## Specialisti e audit dei casi limite (fatti da me, uno dopo l'altro)

| Specialista | Cosa ho guardato | Rilievi |
|---|---|---|
| security | script con le variabili fra virgolette; `rifai_agenti.sh` scarica uvm-core per hash fisso; nessun segreto nel diff | nessuno |
| data-migration | nessun dato persistente toccato; `rifai_agenti.sh` si ferma se la cartella esiste (r. 10) | nessuno |
| api-contract | codici di uscita: `costruisci_agenti.sh` 1/2, `prove_rotte_agenti.sh` `exit $male`, `misura_agenti.sh` senza `-e` di proposito (la riga del CSV porta l'esito), le analisi escono con 1 su corse non valide (provato) | nessuno |
| design | non c'è interfaccia grafica | n/a |
| performance | i tempi misurati sono quelli del programma intero, avvio compreso, come dice `misura_agenti.sh` r. 4-5 | nessuno |
| state-machines | `banco1.sv`: `finito` ferma il blocco; tutte le copie finiscono allo stesso ciclo; una copia che non finisce si ferma a 1.000.000 di cicli con `$fatal` (provato con `rotto-base`) | nessuno |
| testing | prove rotte per N = 1, 2, 4, 8 sul banco base e su UVM 2017; i controlli delle analisi provati con CSV rotti | nessuno serio (la prova rotta è un errore grosso, il firmware non finisce; l'impronta per copia è nel codice, ma nessuna prova la mette alla prova da sola su una copia: nota, non rilievo) |
| maintainability (consiglio) | `banco1.sv` copia la logica di `tb_base.sv` (scritto nel commento r. 1-3) | nessuno |
| simplification (consiglio) | niente da togliere | nessuno |
| cross-cutting | relazione contro codice e risultati; conclusioni contro numeri | ALTO 1, BASSO 1, BASSO 2 |
| audit dei casi limite (in-host) | glob di `config_db` con N ≥ 10; `Lista in[4]` con meno parole; esito con `rc = 0` ma `UVM_ERROR > 0` (`rotto-uvm17` esce con 0 e 5 errori: `misura_agenti.sh` r. 29 lo segna ERRORE) | nessuno |

**Pre-Landing Review: 5 issues (0 critical, 5 informational)** nella scala di gstack; nella scala del progetto
1 ALTO, 2 MEDIO, 2 BASSO.

**Gate edits: 2 listed, 2 read, 0 findings — 0 kept, 0 restored, 0 open** (RH-13 su due file nuovi, `genera.py` e
`prepara_multi.py`: non allentano nessun controllo).

## Riepilogo del giro

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
|---|---|---|---|---|---|
| 1 (questo) | 0 | 1 | 2 | 2 | NON PULITO |

Aperti: ALTO 1, MEDIO 1, MEDIO 2, BASSO 1, BASSO 2, da correggere e far rileggere da un revisore nuovo.

Fonti web lette: [Antmicro, UVM 2017 in Verilator, 10/2025](https://antmicro.com/blog/2025/10/support-for-upstream-uvm-2017-in-verilator),
[Antmicro, axi-vip in Verilator, 09/2024](https://antmicro.com/blog/2024/09/open-source-uvm-verification-axi-in-verilator),
[Antmicro, primi banchi UVM in Verilator, 10/2023](https://antmicro.com/blog/2023/10/running-simple-uvm-testbenches-in-verilator/).
