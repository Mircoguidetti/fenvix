# N5: review del codice e dei risultati, giro 5 (skill gstack `review`, full review, `--all-specialists`)

Data: 18/12/2026. Revisore: istanza di Claude separata. Solo rapporto: nessun file del repo cambiato tranne questo,
niente pull, commit o push. Tutto il mio lavoro sta in `/tmp/g11r5`.

## Skill usata e file letti

- Skill: gstack `review` (commit c2a5f2a, in `/tmp/gstack/review/`, non installata in `~/.claude`), eseguita a mano.
  Letti: `SKILL.md`, `sections/preamble.md`, `sections/plan-completion.md`, `sections/full-workflow.md`,
  `sections/review-army.md`, `sections/edge-case-audit.md`, `sections/shared-code-reuse.md`, `checklist.md`,
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`, tutti gli
  specialisti in `specialists/` (api-contract, cross-cutting, data-migration, maintainability, performance,
  reliability, security, simplification, state-machines, targeted, testing, testing-reliability).
- Passi fatti a mano, e perché: i programmi `~/.claude/skills/gstack/bin/*` non ci sono (`gstack-skill-start`,
  `gstack-review-log`, `gstack-gate-diff`, `gstack-review-precision`, `gstack-codex-probe`, `gstack-outside-voice`,
  `gstack-learnings-*`, `gstack-specialist-stats`). Fatti a mano: scansione dei "gate" (passo 3.5), controllo delle
  righe citate e deduplica (gate di precisione), scelta degli specialisti, registro finale. Non ho lo strumento per
  lanciare sotto-agenti: **gli specialisti li ho fatti io, uno per uno** (tabella in fondo). Codex non è installato:
  outside voice del passo 4.8 = `CODEX_MODE: not_installed` (il revisore esterno lo lancia chi mi ha chiamato).
  QA esplorativa (passo 4.7): niente browser né server; le "prove di fumo" sono le corse dei programmi del repo e i
  miei chip (sotto).
- Approvazioni della skill (piano al passo 1.5, Fix-First al passo 5, domande sui gate): non chieste; ho scelto la
  raccomandazione ("deciso da Claude, da rivedere"). Modalità solo rapporto: nessuna correzione applicata.
- Contesto letto: `CLAUDE.md`, `docs/rtl-fpga/n5-clock/PROGETTO-n5.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md`,
  `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, i rapporti del giro 4 `gstack/31-review-codice-giro4.md` e
  `gstack/32-revisore-esterno-codice-giro4.md` (nessun altro file di `gstack/`). Codice: diff intero dell'ultimo
  commit di correzioni `22aaa04f` (`converti.py`, `converti2.py`, `guscio.py`, `misura_t10.py`, `casi_q5.py`,
  `test_converti2.py`, controesempi `fa.v`, `fi.v`, `misura_q5_giro3.sh`, testi), `guscio.py` per intero,
  `converti.py` righe 330-430 (Q5) e 100-140 (alberi di Verilator), `converti2.py` 60-100 e 235-255, `fnx2.py`
  (registro, memoria). `n4-memoria` e `mercato/` ignorati.

## Bersaglio

`git diff db4cba6b HEAD -- lab/rtl-fpga/n5-clock lab/rtl-fpga/fase1 docs/rtl-fpga/n5-clock
docs/rtl-fpga/contratti/FNX-IR-v2.md` (HEAD `9f383c6d`, ramo `claude/agenti`; l'ultimo commit di N5 è `22aaa04f`,
il merge `9f383c6d` porta solo `mercato/`): 68 file, +6.952 / -27 righe. PR type: application.

## Cosa ho rifatto (`source /home/claude/strumenti/ambiente.sh`)

| Programma | Mia corsa | Uguale al file salvato? |
|---|---|---|
| `controesempi/misura_q5_giro3.sh` | 6 su 6 fermati (Q5), compresi `fa.v`, `fi.v` | identico a `risultato_q5_giro3.txt` (tolte le posizioni `(e,…)`) |
| `controesempi/misura_q5.sh` | 14 su 14 fermati | sì (14 righe FERMATO) |
| `fnxir2/test_converti2.py` | 28 su 28 come atteso (21 fermate, 7 accettati) | identico |
| `fnxir2/test_guasti.py`, `test_fnx2.py`, `test_forme.py`, `test_t6.py` | uscita 0 | identici |
| `fnxir2/test_cella.py` | uscita 0 | uguale tranne il percorso della cartella temporanea in un messaggio |
| `q5/casi_q5.py 300 1` | uguali 32, fermati Q5 268 | identico a `risultato_casi_q5.txt` |
| `guscio/misura_t10.py` | 25 forme SV (13 provate, 12 fermate) + 5 C++ | identico; la forma (d) la prima volta non si è compilata (due corse di Verilator in parallelo alle mie), rifatta da sola: identica |
| PicoRV32 con `converti.py` di oggi | sha256 `72a19ad2…cbeb` | uguale a T8 |
| 78.173 registri in `_Fnx2Conv.registro` (`/tmp/g11r5/bench.py`) | 0,147 s; il nome ripetuto si ferma ancora | (giro 4: 98,67 s) |
| `pv.v` del revisore esterno del giro 4 con `prova2.py` | fermato con "… o registro scritto da più di un blocco always (con fronti diversi)" | — |

## Esito

**Non pulito.** Rilievi provati: **0 CRITICI, 2 ALTI, 0 MEDI, 0 BASSI.**
Tutti e due gli alti c'erano già prima di N5 (stesso esito con `converti.py` di `db4cba6b`), ma danno un risultato
sbagliato in silenzio nel convertitore che N5 usa (strada v0 e strada v2), nella stessa regola Q5 che N5 ha toccato
quattro volte. Il primo è la causa vera dei buchi Q5 dei giri 3 e 4 (prova sotto): le correzioni di quei giri fermano
due posti dove si scrive il `++`, non la causa.

## Rilievi del giro 4: sono corretti?

| Rilievo | Stato | Prova (rifatta da me) |
|---|---|---|
| 31-1 ALTO Q5, `setv(mm[k++], v)` (argomento `output`/`inout`) | **corretto per la forma** (`fa.v`, `fi.v` fermati); la causa vera non è l'ordine delle scritture ma il `++` su 1 bit, che passa ancora in altre forme (rilievo 1) | `misura_q5_giro3.sh`: 6/6 fermati; con `k` di 2 bit (`fa2.v`) il convertitore del giro 4 (`8f1a7ef1`) accettava **0/0/0** |
| 31-2 BASSO guscio, reset attivo alto a 1 che torna a 0 prima del tick 0 fermato | **corretto** | forma (p1) in `misura_t10.py`: 2000 tick attivi, 0 differenze, 3 semi |
| 31-3 BASSO `converti2.py`, controllo dei registri ripetuti O(R²) | **corretto** | 78.173 registri in 0,147 s; il ripetuto si ferma ancora |
| 32-1 MEDIO guscio, valore iniziale di un ingresso preso come 0 | **corretto** | (b2) 0 differenze, (h2) fermata, 3 semi; righe `V` in `guscio.py:84-86`, `232-236` |
| 32-2 BASSO messaggio di un registro scritto da due blocchi, uno in discesa | **corretto** | `pv.v`: messaggio nuovo; caso nuovo in `test_converti2.py` (28/28) |

## Rilievi nuovi

### 1. ALTO (preesistente, fase 1) — Q5: un `++` o `--` su una variabile di 1 bit in un blocco con fronte sparisce (circt-verilog 1.165), il convertitore accetta e il modello sbaglia

- File: `lab/rtl-fpga/fase1/fnxir/converti.py:412-422` (Q5, `bloccanti_letti_da_altri_blocchi`): una variabile scritta
  con `=` (anche con `++`, commento alle righe 389-392) e nominata solo nel suo blocco si accetta:
  ```
  if tot_var.get(v, 0) > in_var.get(v, 0):
      trovate.add(f"variabile {nome} scritta con '=' in un blocco con fronte ...
  ```
  Nessun controllo guarda la larghezza del `++`. circt-verilog 1.165 butta via l'istruzione `k++` quando `k` è di 1
  bit: nell'IR Moore (`circt-verilog --ir-moore g3.v`) il blocco ha solo le due letture di `k` e le due `<=`, nessuna
  scrittura di `k`.
- Prova (chip in `/tmp/g11r5/q5/`, `corri.sh` = `converti.py` del repo, poi `banco_q.cpp` e `prova_q.py` dei
  controesempi del repo, semi 7/11/23, 10.000 cicli). Chip minimo `g3.v`:
  ```
  module q(input clk, input a, output y_o, output r_o);
    reg y = 1'b0, z = 1'b0;
    reg k = 1'b0;
    always @(posedge clk) begin k++; y <= a ^ k; z <= k; end
    assign y_o = y; assign r_o = z;
  endmodule
  ```
  - `converti.py` di oggi: **ACCETTATO, differenze 5000/5000/5000**. Il `.fnx` non ha il registro `k` e scrive
    `next z = const 0`. Uguale con `converti.py` di `db4cba6b` (prima di N5).
  - Chi ha ragione: banco SV con Verilator `--binary` (`tb/tb2.sv`): `k=1 z=1`, `k=0 z=0`, `k=1 z=1`, `k=0 z=0`:
    `k` cambia a ogni fronte, come vuole un `++`.
  - Altre forme, stesso esito: `k--` (h1) 5000; `v[0]++` su un bit di un vettore (h2) 5000; `v[2]--` (i3) 5000;
    `logic k` (h3) 5000; `++k` su `bit k` (h4) 5000; `if (a) k++;` (h7) 5119/5021/5025; `y <= a ^ (k++)` (g5) 5000;
    `mm[k] <= a ^ (k++)` (e2) 8744/8783/8788; `mm[k] = a ^ (k++)` (e5) 8727/8703/8759.
  - Controlli: `k = k + 1` (h5), `k += 1` (i1), `k -= 1'b1` (i2) su 1 bit: 0/0/0; `k++` su 3 bit (h6): 0/0/0. Quindi
    la causa è proprio `++`/`--` con un operando di 1 bit.
  - Strada a più clock (`/tmp/g11r5/v2/w3.v`, `k++` di 1 bit su clka, `prova2.py --clock clka=2 --clock clkb=6@1`):
    convertitore v2 accetta, **DIFFERENZA al tick attivo 0** in tutti e due i semi e tutti e due i modi (v2 e v0).
- È la causa dei buchi Q5 dei giri 3 e 4: `kl.v` (giro 3) e `fa.v` (giro 4) hanno `reg k = 1'b0`. Stessi chip con `k`
  di 2 bit: `kl2.v` con il convertitore di `02f40286` (prima della correzione del giro 3) **0/0/0**; `fa2.v` con
  quello di `8f1a7ef1` (prima della correzione del giro 4) **0/0/0**. Le regole "scrittura dentro il lato sinistro" e
  "dentro un argomento" fermano due posti dove il `++` può stare; il `++` come istruzione (`k++;`) o a destra passa.
  Anche il motivo scritto nel messaggio e in RISULTATI §5 ("l'ordine delle scritture non è tradotto come in
  Verilator") non è quello vero per quei chip.
- Perché le prove non l'hanno visto: in `casi_q5.py` `kq` è di 1 bit ma compare solo dentro un indice a sinistra o
  dentro un argomento (fermati dalle regole dei giri 3-4); nessun caso ha `k++;` come istruzione.
- Correzione proposta: fermare ogni `++`/`--` (prima o dopo) con un operando di 1 bit, con un messaggio che chiede di
  scrivere `k = k + 1'b1`. Nell'albero finale di Verilator il `++` non si vede più (V3LinkInc lo riscrive come
  `k = k + 1'h1`), ma c'è nell'albero dopo V3LinkJump (`--dumpi-V3LinkJump 3`, file `*_007_linkjump.tree.json`, nodo
  `POSTINC`, provato su `g3.v`); la larghezza si prende dalla variabile o dalla selezione. Più semplice e più largo:
  fermare ogni `++`/`--`. Aggiungere `g3.v`, `h2.v`, `h7.v` ai controesempi e `k++;` con un registro di 1 bit a
  `casi_q5.py`.

### 2. ALTO (preesistente, fase 1) — Q5: una scrittura a destra di un assegnamento (`k++`, `k += …`) con `k` letta nell'indice a sinistra dello stesso assegnamento è accettata e il modello sbaglia

- File: `lab/rtl-fpga/fase1/fnxir/converti.py:400-411`. Il controllo dei giri 3-4 guarda le scritture **dentro** il
  lato sinistro (o dentro un argomento); qui la scrittura sta a destra e il lato sinistro **legge** la stessa
  variabile nell'indice. circt-verilog calcola l'indice col valore di prima, Verilator col valore dopo il `++`.
- Prova (stesso `corri.sh`, `k` di 2 bit, così il rilievo 1 non c'entra). `g8.v`:
  ```
  module q(input clk, input a, output y_o, output r_o);
    reg y = 1'b0, z = 1'b0;
    reg [1:0] k = 2'b0; reg [1:0] mm = 2'b0;
    always @(posedge clk) begin mm[k[0]] <= a ^ (k++ == 2'd1); y <= mm[0]; z <= mm[1] ^ k[0]; end
    assign y_o = y; assign r_o = z;
  endmodule
  ```
  - oggi: **ACCETTATO, 4961/5046/4956**; uguale con `converti.py` di `db4cba6b`. Nel `.fnx` l'indice della scrittura
    di `mm` è `extract %1 #0` (k di prima).
  - `g9.v` (lo stesso con `=`): **4961/5047/4956**. `f10.v` (`k` di 1 bit, `mm[k] <= a ^ (k += 1'b1)`; `+=` su 1 bit
    da solo è giusto, i2): **4938/4907/4993**, uguale con `db4cba6b`.
  - Chi fa cosa: banco SV con Verilator (`tb/tb.sv`, `f10.v`, a = 1, 1, 0, 1, …): `k=1 mm=00`, `k=0 mm=01`,
    `k=1 mm=11`: al secondo ciclo Verilator scrive `mm[0]` (indice col k nuovo, 0), il modello scrive `mm[1]`
    (k vecchio, 1). Il riferimento di tutte le prove Q5 è Verilator (come per `kk`, `kl`, `fa`).
  - Controlli: `++` a destra senza `k` a sinistra, con `k` di 2 bit (`e1`, `e4`, `e7`, `e8`, `g4`): 0/0/0.
- Correzione proposta: nello stesso ciclo di `converti.py:400-411`, per ogni `ASSIGN`/`ASSIGNDLY`, fermarsi se una
  variabile scritta nel lato destro (`VARREF` WR/RW dentro `rhsp`) è nominata anche nel lato sinistro (dentro gli
  indici di `lhsp`). Aggiungere `g8.v`, `f10.v` ai controesempi.

## Note (non rilievi: nessun danno provato)

- `casi_q5.py`: con la funzione presente, metà dei `mm[kq++] <= …` sono diventati `setv(mm[kq++], …)`; la forma del
  giro 3 compare meno spesso nei casi casuali, ma resta nei controesempi (`kk`, `kl`). Non è un gate ammorbidito.
- Guscio, righe `V`: ho provato un ingresso dichiarato senza valore iniziale (`reg [7:0] x;`) messo a T/2 (forme
  x1-x3, `/tmp/g11r5/gus/mie.py`): 0 differenze, nessuna fermata (Verilator parte da 0, non da X). In un simulatore a
  4 stati la riga `V` varrebbe X e il guscio si fermerebbe ("a X o Z all'avvio"): non provato qui, solo una fermata.
- Guscio, regola nuova del reset attivo alto (`guscio.py:229`): un reset a 1 dall'inizio che scende proprio
  all'istante del primo tick attivo, prima del campionamento, si ferma (la condizione è `x[1] < tempi[0]`). Il
  modello sarebbe giusto: fermata in più su una forma che è comunque una corsa; non misurata.
- RISULTATI §5 dice ancora "«Scritta con `=`» vuol dire ogni riferimento in scrittura che non sta a sinistra di un
  `<=`" (nota del giro 4, ancora vera).
- Gate integrity (a mano, commit `22aaa04f`): nessun test tolto o ammorbidito. Aggiunti: 1 caso in
  `test_converti2.py`, 2 controesempi, 3 forme in `misura_t10.py`, forme nuove in `casi_q5.py`; i file dei risultati
  dei convertitori vecchi rifatti con il generatore nuovo (stessi casi per tutti). Disposizione: nessun gate da
  decidere.
- Plan completion (passo 1.5): piano = `PROGETTO-n5.md`; l'ultimo commit doveva chiudere i 5 rilievi del giro 4:
  5 su 5 fatti (tabella sopra). Scope Check: CLEAN. Diff read: ultimo commit per intero; resto del diff letto nelle
  parti toccate dalle domande. Cambi di comportamento non scritti nel commit: `fa2.v`, `kl2.v` (chip giusti con `k`
  di 2 bit) ora si fermano per Q5 (fermate in più, nessun risultato sbagliato).
- Shared-code (passo 5.0): nessuna proposta nuova (la nota del giro 4 su `_bersagli` e `_radici_scritte` resta).

## Specialisti (fatti uno per uno da me, `--all-specialists`)

| Specialista | Esito |
|---|---|
| testing | nessuna prova con `k++;` su un registro di 1 bit (causa del passaggio del rilievo 1); nessuna con una scrittura a destra e la stessa variabile nell'indice a sinistra (rilievo 2) |
| maintainability (consultivo) | messaggio e testi di Q5 danno come motivo "l'ordine delle scritture" anche dove la causa è il `++` su 1 bit (dentro il rilievo 1) |
| security | NO FINDINGS (nessun segreto; `subprocess` con liste; le righe `V` scrivono solo valori di porte nel file del guscio) |
| performance | NO FINDINGS (rilievo 3 del giro 4 corretto: 0,147 s per 78.173 registri) |
| data-migration | NO FINDINGS (non pertinente) |
| api-contract | NO FINDINGS sul contratto v2 §5 (b2, h2, p1 misurate come scritto) |
| design | non pertinente (nessuna interfaccia grafica) |
| simplification (consultivo) | NO FINDINGS |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| reliability / cross-cutting | rilievo 1 (causa comune dei buchi Q5 dei giri 3 e 4), rilievo 2 |
| targeted | NO FINDINGS (nessuna spesa, segreto o accesso) |

Edge-case audit (a mano, come "defensive-security and chaos engineer"): ha trovato i rilievi 1 e 2. Provati e
scartati: `++` a destra di un `<=` con `k` di 2 bit, anche due volte nella stessa espressione, in una
concatenazione, in un `case`, in un `if` (`e1`, `e3`, `e4`, `e6`, `e7`, `e8`: 0/0/0); assegnamento dentro
un'espressione (`(k += 2'd1) + k`, 0/0/0); `+=`/`-=` su 1 bit (0/0/0); guscio con ingresso senza valore iniziale
(x1-x3, 0 differenze); reset attivo alto a 1 tolto prima del tick 0 (p1, 0 differenze). Outside voice (Codex): non
installato, copertura esterna assente in questo giro.

Pre-Landing Review: 2 issues (2 alti, tutti e due preesistenti; 0 medi, 0 bassi). Gate edits: none detected (fatto a
mano: 0 test tolti o ammorbiditi).

File delle mie prove (non nel repo): `/tmp/g11r5/q5/` (`corri.sh`, chip `e*.v`, `f*.v`, `g*.v`, `h*.v`, `i*.v`,
`fa2.v`, `kl2.v`, banchi `tb/tb.sv`, `tb/tb2.sv`), `/tmp/g11r5/v2/` (`w3.v`, `pv.v`), `/tmp/g11r5/gus/mie.py`,
`/tmp/g11r5/bench.py`, convertitori vecchi in `/tmp/g11r5/vecchi/` (`db4cba6b`, `02f40286`, `8f1a7ef1`).
