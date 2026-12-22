# Banco UVM con N agenti e ricognizione U5: revisione gstack `review`, giro 2 (21/12/2026)

**Bersaglio:** correzioni dopo il giro 1, `git diff dd3df4ed 55169eab -- lab/rtl-fpga/g0-u0/agenti lab/rtl-fpga/g0-u0/u5`
(26 file, +528 −51), letto insieme ai file interi di `lab/rtl-fpga/g0-u0/agenti/` (relazione `RISULTATI.md`) e
`lab/rtl-fpga/g0-u0/u5/RICOGNIZIONE.md`. Rapporti del giro 1: `17-review-agenti-giro1.md` e
`18-revisore-esterno-agenti-giro1.md`.

**Domande:** le correzioni risolvono i rilievi del giro 1 (soprattutto l'ALTO)? La prova con cachegrind è fatta bene e
dice quello che scrive la relazione? Ogni numero nuovo è vero e ha l'etichetta giusta? Ci sono errori nuovi?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.**

- **MEDIO 1** (`agenti/RISULTATI.md` r. 53-57 e r. 137-141): la relazione scrive che la prova con cachegrind "dice che
  ... il tempo in più viene dalla cache divisa con il modello C++". La prova dice meno di così. Prova bene che il banco
  fa le stesse istruzioni. Per UVM 2020 però i miss della cache non spiegano il tempo: UVM 2020 ha meno miss in più di
  UVM 2017 (4.231 contro 4.780 per ciclo), ma 10,6 volte più tempo in più (71,00 contro 6,68 µs). È proprio il caso
  di UVM 2020 con 8 agenti che dà il caso meno favorevole. La stessa relazione lo scrive più sotto (r. 142-143). La
  conclusione pratica (per lr10 conta il modo 1) regge comunque, per un altro motivo che i dati mostrano (sotto). Va
  corretta solo la frase sulla causa.
- **BASSO 1** (`agenti/rifai_agenti.sh` r. 5-6): ogni ripetizione in più delle varianti senza guscio dura 2,2-2,7
  minuti, non 3-4.
- **BASSO 2** (`u5/RICOGNIZIONE.md` r. 48-55): per la "libreria finta" al posto di `libdvmmu.a` non basta la libreria.
  Anche l'intestazione `DvMmu.hpp` e il `make` del sottomodulo sono nel repository privato. E il wrapper non chiama
  funzioni C: usa classi C++.

**L'ALTO del giro 1 è risolto.** La risposta in breve ora dice la condizione (si usa il modo 1) e il caso meno
favorevole (0,94-1,01× con UVM 2020 e 8 agenti). La prova proposta è stata fatta, ed è fatta bene. Tutti i numeri
nuovi sono veri rispetto ai file di `risultati/`. Anche gli altri rilievi del giro 1 sono corretti (tabelle sotto).

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md`, in modalità full con `--all-specialists`. Ho letto
`sections/preamble.md`, `sections/full-workflow.md` (passi 3-5.8; la revisione è in sola lettura, quindi niente
Fix-First), `sections/review-army.md` (rilevamento e passi), l'inizio di `specialists/cross-cutting.md` e
`specialists/testing.md`. Come checklist ho usato quella attiva che stampa `gstack-review-precision select`.

**Binari di gstack che ho lanciato.** Li ho lanciati in un clone, `/tmp/rev19/repo`. Il ramo `base` è su `dd3df4ed`.
Il ramo `bersaglio` è `base` più i soli due percorsi presi da `55169eab`, perché fra i due commit ci sono anche commit
di altri lavori (A2). `git diff base --stat` dà 26 file, +528 −51: è il bersaglio.
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`. Ha stampato un blocco
  per chiedere della telemetria: non l'ho seguito, perché non faccio domande all'utente e non cambio impostazioni.
- `gstack-contributor-mode detect`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR).
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due. Review:
  `issues_found` con 3 rilievi. Edge-case: `clean`, `source: in-host`.
- `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 579`,
  checklist attiva di 9 voci, "Dispatching 10 specialists: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting."
- `gstack-gate-diff base`: `listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=26`. **Gate edits: none:
  il diff non tocca test, soglie o controlli di CI.** La modifica a `misura_agenti.sh` aggiunge solo `PRIMA` alla
  riga d'uso: il controllo dell'esito resta com'era.
- `gstack-banned-terms`: `none`. `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`, perché nel clone non c'è
  `origin/<base>`.
- `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Per la regola del progetto la voce esterna del passo 4.8
  è un'altra istanza di Claude, lanciata da chi mi ha lanciato.
- `gstack-learnings-search`: nessuna voce. `gstack-skill-end`: `outcome=success`.

**Cose che ho fatto a mano:**
- **Sotto-agenti:** in questa sessione non ho lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho
  fatti io, uno dopo l'altro (tabella in fondo).
- **`gstack-review-precision gate`:** non l'ho lanciato, perché serve solo con un CRITICAL. Nella scala di gstack i 3
  rilievi sono INFORMATIONAL.
- **QA (passo 4.7):** prove a riga di comando, descritte sotto. Ho rifatto le analisi. Ho rilanciato gli eseguibili
  costruiti con `+FERMA` per misurare il tempo nella stessa finestra dei profili. Ho analizzato i file `.out` di
  cachegrind funzione per funzione. Ho clonato il banco di Tenstorrent.

**Dove ho lavorato:** solo in `/tmp/rev19`, cancellata alla fine. `/home/claude/agw` l'ho solo letto e ho lanciato i
suoi eseguibili con i log in `/tmp`. Gli strumenti di gstack scrivono il loro registro in
`/root/.gstack/projects/claude-fenvix/`, come nei giri prima. Nel repo ho scritto solo questo file, senza commit.

## Rilievi

### MEDIO 1. La prova con cachegrind non mostra che il tempo in più di UVM 2020 venga dalla cache

**Dove:** `agenti/RISULTATI.md`.
- r. 54-56: "La prova con cachegrind ... dice che dietro il guscio il banco fa le stesse istruzioni e il tempo in più
  viene dalla cache divisa con il modello C++ del motore".
- r. 138-141: "Fa però circa 4.200-4.800 miss della L2 per ciclo ... il banco e il modello C++ si tolgono la cache a
  vicenda. ... quindi il numero che conta per lr10 è il modo 1".

**Prova.** Metto insieme i numeri della relazione (`risultati/profilo.txt`, `risultati/analisi_agenti_awk.txt`):

| | miss L2 in più del banco per ciclo, dietro il guscio | tempo in più, modo 2 meno modo 1 (mediane) | tempo per miss |
| --- | --- | --- | --- |
| UVM 2017, 8 agenti | 4.779,6 | 6,68 µs | 1,4 ns |
| UVM 2020, 8 agenti | 4.230,6 | 71,00 µs | 16,8 ns |

Se il tempo in più venisse da questi miss, ogni miss costerebbe 12 volte di più con UVM 2020 che con UVM 2017. Quindi
per UVM 2020 i miss misurati spiegano al massimo la parte grande come quella di UVM 2017, cioè meno del 10% di 71 µs.
Il resto non ha una causa misurata. Proprio UVM 2020 con 8 agenti dà il caso meno favorevole (0,94-1,01×). La stessa
relazione lo scrive più sotto, a r. 142-143 ("I miss non spiegano la differenza fra UVM 2017 e 2020"). Le due frasi
sopra invece presentano la causa come trovata.

**Perché la conclusione pratica regge lo stesso.** Su questo punto la prova dice più di quello che scrive la
relazione. Ho diviso i file `.out` di cachegrind (`/home/claude/agw/cg/n8/profilo-*/`) fra le funzioni del modello
(`Macchina::*`, `fnxm_*`) e tutto il resto, con la differenza fra 20.000 e 10.000 cicli. Ecco i valori per ciclo:

| variante | istruzioni del modello | miss L2 del modello | istruzioni del resto | miss L2 del resto |
| --- | --- | --- | --- | --- |
| gus-base | 2.968.721 | 3.797,4 | 32.353 | 207,7 |
| gus-uvm17 | 2.968.721 | 8.012,8 | 356.210 | 771,9 |
| gus-uvm20 | 2.968.721 | 7.449,9 | 372.218 | 785,8 |

Il modello fa esattamente le stesse istruzioni in tutte e tre le varianti. L'86-88% dei miss in più è del modello
(+4.215 e +3.652), solo 564-578 sono del banco. Inoltre, con il chip in Verilator, il banco divide la CPU con un codice
del chip di 36.094 istruzioni per ciclo (`rtl-base`), e il costo in più non c'è. Il guscio da solo è grande più o meno
così (32.353). Quindi la differenza fra i due modi è il modello da 3 milioni di istruzioni per ciclo, che nel prodotto
non c'è. Questo sostiene "conta il modo 1". Non sostiene però "viene dalla cache": per UVM 2020 il meccanismo resta
aperto. Cachegrind non simula TLB, prefetch e L3, come la relazione scrive a r. 143-144.

**Da misure mie, solo indicative.** Ho fatto le corse native con gli eseguibili di `agw/cg` (con `+FERMA`), 3 volte.
Il costo in più di UVM 2020 dietro il guscio cambia molto da una corsa all'altra. Nella finestra dei profili (cicli
10.000-20.000), B2 meno B1 va da −61 a +100 µs. Nelle corse intere di oggi gus-uvm20 dura 336-356 s, contro 310 s di
gus-base (nel CSV erano 377-422 s). Durante le mie corse il carico della macchina era circa 1,9, e alla fine girava
anche un `Vtb` di un'altra sessione. Per questo non uso questi tempi come prova di un rilievo. Vanno però d'accordo
con un effetto che dipende dall'ambiente e non dal lavoro del banco.

**Come si sistema:** a r. 54-56 e r. 138-141 si scrive quello che la prova mostra. Il banco fa le stesse istruzioni
(−1,94%). L'86-88% dei miss in più è del modello. Il tempo in più quindi non viene da lavoro in più del banco: viene
dal fatto che sulla stessa CPU gira il modello. Per UVM 2020 il meccanismo (cache, TLB o altro) NON è verificato. La
conclusione "conta il modo 1" e la riga sul programma dell'host della fase 4 restano.

### BASSO 1. `rifai_agenti.sh`: una ripetizione in più delle varianti senza guscio dura 2,2-2,7 minuti

**Dove:** `agenti/rifai_agenti.sh` r. 5-6: "3-4 min per ogni ripetizione in più delle varianti senza guscio".

**Prova:** ho sommato i `secondi` di `risultati/misure_agenti.csv` per le ripetizioni 4-10, che hanno solo le varianti
`rtl`: 157, 141, 139, 132, 139, 144 e 162 s, cioè 2,2-2,7 min. La durata totale scritta in `RISULTATI.md` (2,5 ore)
torna: 36 min di costruzione (somma dei "costruito in" di `agw/lav/costruisci_*.txt`, 2183 s), più 3 × 31-34 min, più
7 × 2,2-2,7 min, fa circa 2,5 ore. Il resto delle correzioni di `rifai_agenti.sh` è giusto (sotto).

### BASSO 2. La "libreria finta" per la MMU deve sostituire anche l'intestazione privata e il suo `make`

**Dove:** `u5/RICOGNIZIONE.md` r. 48-55: "una libreria finta scritta da noi al posto di `libdvmmu.a`, con le stesse
funzioni che chiama `sv/checkers/whisper_dv_mmu_dpi.cpp` (... il banco resta com'è)".

**Prova:** `tenstorrent/tt-riscv-mmu-tb` al commit `b0847b7` (clonato da me):
- `Makefile` r. 354: `$(MAKE) -C $(DVMMU_DIR) CXX=$(CXX) OFLAGS= libdvmmu.a`. La costruzione chiama `make` dentro la
  cartella privata.
- `Makefile` r. 356: il wrapper si compila con `-I$(DVMMU_DIR) -I$(DVMMU_DIR)/whisper`.
- `whisper_dv_mmu_dpi.cpp` r. 33: `#include "DvMmu.hpp"`. Il wrapper usa classi C++, non funzioni C: `new DvMmu(...)`,
  `WdRiscv::PrivilegeMode`, `WdRiscv::VirtMem::Mode`, `WdRiscv::ExceptionCause::NONE`, oggetti `Walk` con
  `result()` e `complete()`. Usa 24 metodi diversi di `mmu->` (`translate`, `configStage`, `memRead`, `mmrWrite`,
  `isPmpEnabled`, ...).

Per lasciare il banco com'è, la parte finta deve quindi rifare la cartella `external/tt-whisper-mmu`: un `DvMmu.hpp`
con quelle classi e quegli enum (con gli stessi valori: il wrapper dice che NONE è 24), la libreria e un Makefile con
il target `libdvmmu.a`. Non basta "una libreria al posto di `libdvmmu.a`". Il testo dice già "NON VERIFICATO quante
funzioni servono", e U5 viene dopo N5, quindi non cambia nessuna decisione. Correzione: una frase, con il numero (24
metodi più i tipi di `WdRiscv`).

## Rilievi del giro 1: corretti (con la prova)

| Rilievo del giro 1 | Cosa c'è ora | Prova | Esito |
| --- | --- | --- | --- |
| ALTO 1 (gstack): conclusione su lr10 solo con il modo 1, ipotesi non verificata | r. 53-57: condizione e caso meno favorevole 0,94-1,01× nella risposta in breve; prova con cachegrind fatta; aperto scritto (r. 142-148) | numeri sotto; la prova è fatta bene (sotto). La frase sulla causa va troppo in là: MEDIO 1 | **corretto**, resta MEDIO 1 |
| MEDIO 1 (gstack) / MEDIO 2 (esterno): Antmicro senza chip | `RICOGNIZIONE.md` r. 22-27 e tabella: "nessuno suo", "0" banchi usabili, "3 dei 4" | come nel giro 1 (`reg_dut` è `u0/reg_dut.v`) | corretto |
| MEDIO 2 (gstack): modello privato sempre collegato | r. 47-55: "non si può saltare scegliendo un test"; Makefile r. 642-655 citato | `Makefile` r. 642 `compile:`, r. 644 "EXPERIMENTAL", r. 655 `$(abspath $(WHISPER_OBJ)) $(abspath $(DVMMU_LIB))`; `.gitmodules`: "switch it back to https://... when it is made public" | corretto (la strada nuova: BASSO 2) |
| MEDIO 1 (esterno): Verilator 5.054 esegue i covergroup | r. 20-22: "Verilator li esegue dalla 5.050", RIPORTATO dal file `Changes` e MISURATO dal revisore | etichette giuste per quello che dice | corretto |
| BASSO 1: rumore 52% | r. 101-102 | rtl-uvm20 N=1: 21,783 / 14,292 = 1,524 | corretto |
| BASSO 2 (gstack) / BASSO 4 (esterno): ripetizioni e tempo di `rifai_agenti.sh` | 4° argomento `RR=10`, seconda chiamata con `PRIMA=$((R + 1))` solo per le `rtl`; 31-34 min | `misura_agenti.sh` r. 13 `seq "${PRIMA:-1}" "$R"`: ripetizioni 4..10 con log `corsa-$v-$r.log` nuovi (nessun file sovrascritto) e righe aggiunte allo stesso CSV (intestazione solo se manca, r. 12); con `R ≥ RR` la seconda chiamata non parte (r. 40) | corretto (resta BASSO 1 sui minuti) |
| BASSO 2 (esterno): anche UVM 2017 costa di più nel modo 2 | r. 112-115: tutte le 16 mediane | uguali a `analisi_agenti_awk.txt` (16,21/11,29 ... 117,26/46,26) | corretto |
| BASSO 3 (esterno): Ibex_dv senza banco | tabella: "Ibex sì, il banco no" | come nel giro 1 esterno | corretto |
| BASSO 5 (esterno): agente senza sequencer | r. 23-25, NON misurato | — | corretto |
| fonte 2023 per `mem-tb` | tabella "RIPORTATO, blog del 10/2023" e fonte aggiunta | — | corretto |

## Confermati (con la prova)

### La prova con cachegrind

| Domanda | Prova | Esito |
| --- | --- | --- |
| I profili nel repo sono quelli costruiti | righe di riepilogo (`refs`, `misses`, `miss rate`) dei 12 log di `risultati/profilo-*` uguali a quelle di `agw/cg/n8/profilo-*` (`cmp`) | vero |
| Le due analisi danno i file scritti | `python3 -I profilo.py risultati/profilo-10000 10000 risultati/profilo-20000 20000` e `awk -v C1=10000 -v C2=20000 -f profilo.awk ...`: `diff` vuoto con `profilo.txt` e `profilo_awk.txt` | vero |
| I conti sono giusti | `profilo.awk`: `$4` delle righe `I refs:`, `D1  misses:`, `LL misses:` (il modello `LL misses:` non prende `LLi`/`LLd`); un file visto due volte → seconda lunghezza; `profilo.py` uguale con le regex. Rifatto da me sui `.out` (somma per funzione): gus-base LL 3.797,4 + 207,7 = 4.005,1, uguale a `profilo.txt` | vero |
| Cache simulata come un core di questa macchina | `lscpu`: L1d 192 KiB / 4, L1i 128 KiB / 4, L2 8 MiB / 4 → 48 KiB, 32 KiB, 2 MiB; `desc:` dei `.out`: 49152 B 12-way, 32768 B 8-way, 2097152 B 16-way | vero |
| `+FERMA` ferma a C cicli | clock `always #5` in `tb_uvm_8.sv` e `tb_base_8.sv`, stop a `#(10 * f)`: f fronti di salita; tutti i 12 log con "FERMA: chiuso a C cicli"; nei miei 54 lanci nativi tutti OK | vero |
| Senza `+FERMA` non cambia niente | `if ($value$plusargs(...))` falso → il blocco finisce; corse intere con gli eseguibili `cg` (con FERMA): 621.533 cicli e impronta `00ef9d4098959b85`, come quelli di `lav` | vero |
| `genera.py` del repo dà i file usati | `python3 -I genera.py 8 /tmp/...`: i 4 file uguali (`cmp`) a `agw/cg/n8`; contro `agw/lav/n8` cambiano solo i due blocchi FERMA (`diff`); guscio, chip, `multi.fnxm`, `mappa_multi.h`, firmware e `libmotore.so` uguali | vero |
| La finestra contiene il fenomeno | corse native mie nella finestra 10.000-20.000: B2 di UVM 2020 fra −14 e +139 µs, molto variabile (sopra, MEDIO 1); la relazione dice già che le finestre sono all'inizio e non su tutta la corsa (r. 144-145) | scritto giusto |
| Tabella r. 130-135 | 330.267,5 / 323.857,4 / 346.584,4 / 339.865,7 istruzioni; miss L2 −0,0 / 4.779,6 / 0,0 / 4.230,6 (`profilo.txt`) | vero |
| "−1,9% di istruzioni", "4.200-4.800 miss" | −1,94% per tutte e due le versioni | vero |

### Numeri nuovi della relazione

| Frase (r.) | Prova | Esito |
| --- | --- | --- |
| Caso meno favorevole 0,94-1,01× (r. 54) e 1,01/0,99/0,94, medie 0,91/0,90/0,86 (r. 119-120) | `analisi_agenti_awk.txt` "uvm20 N=8 ... 1.01 / 0.99 / 0.94"; `analisi_agenti.txt` "uvm20 N=8 ... 0.91 / 0.90 / 0.86"; stessa formula del giro 1, `(T_VER + B1) / (T_NOI + B2 + RT)` in tutti e due i programmi | vero |
| Le analisi rifanno i file | `analisi_agenti.py` e `.awk` su `misure_agenti.csv`: `diff` vuoto con `analisi_agenti.txt` e `analisi_agenti_awk.txt` | vero |
| 16 mediane modo 2 / modo 1 (r. 112-115) | `analisi_agenti_awk.txt` r. 2-20 e differenze 4,92 / 8,28 / 8,45 / 6,68 e −1,68 / 10,45 / 22,89 / 71,00 | vero |
| 31-34 min, 1854 / 2042 / 1976 s (r. 87-88) | somma dei `secondi` per ripetizione nel CSV | vero |
| 64 core simulati (r. 122) | `chip.txt`, 8 copie 64 core | vero |
| Etichette | profili MISURATO; Changes di Verilator RIPORTATO; covergroup del revisore MISURATO; sequencer NON misurato | giuste |

### Script nuovi o cambiati

| File | Cosa ho guardato | Esito |
| --- | --- | --- |
| `profilo.sh` | `set -euo pipefail`; 4 corse insieme (i conteggi di cachegrind non dipendono dal carico); si ferma con 1 se una corsa non arriva a C cicli; se `valgrind` o `Vtb` escono con un errore, `xargs` dà 123 e lo script si ferma | giusto |
| `rifai_agenti.sh` | `RR` e `PRIMA` (tabella del giro 1) | giusto, tranne BASSO 1 |
| `misura_agenti.sh` | solo la riga d'uso è cambiata; `PRIMA` era già letto a r. 13 | giusto |
| `analisi_agenti.py` / `.awk` | righe nuove del caso meno favorevole; non toccano i controlli sulle corse | giusto |
| `genera.py` | blocco FERMA in tutte e due le cime | giusto |

## Note (non contate come rilievi)

- I profili a 10.000 cicli sono stati lanciati a mano, con percorsi relativi (`Command: ./n8/obj-.../Vtb
  +FIRMWARE=firmware.hex`). Quelli a 20.000 cicli invece hanno i percorsi assoluti, come li scrive `profilo.sh`. Cambia
  solo la lunghezza delle stringhe dei percorsi, cioè poche istruzioni all'avvio, contro 10.000 cicli da 36.000-3,3
  milioni di istruzioni l'uno. I numeri non cambiano.
- r. 112-113: "Dietro il guscio il banco costa di più ..." non vale per UVM 2020 con 1 agente (12,73 contro 14,41).
  Il numero però è scritto subito dopo.
- `profilo.awk` dipende dall'ordine dei file (prima quelli di C1). È scritto nella riga d'uso.
- `RICOGNIZIONE.md` r. 17, "i blog di Antmicro del 2024 e del 2025": ora c'è anche quello del 2023.

## Specialisti e audit dei casi limite (fatti da me, uno dopo l'altro)

| Specialista | Cosa ho guardato | Rilievi |
| --- | --- | --- |
| security | nessun segreto nel diff; `profilo.sh` mette i percorsi senza virgolette dentro `sh -c`, ma vengono solo dall'argomento di chi lancia | nessuno |
| data-migration | `rifai_agenti.sh`: la seconda chiamata aggiunge righe allo stesso CSV e scrive log con numeri nuovi; `profilo.sh` scrive solo in `nN/profilo-C/` | nessuno |
| api-contract | nuovo 4° argomento di `rifai_agenti.sh` con default; codici di uscita di `profilo.sh` (1 se non si ferma, 123 da `xargs`) | nessuno |
| design | non c'è interfaccia grafica | n/a |
| performance | finestra e misure di cachegrind (MEDIO 1) | MEDIO 1 |
| state-machines | `+FERMA` oltre la fine della corsa: il banco finisce da solo, `profilo.sh` non trova la riga FERMA ed esce con 1 | nessuno |
| testing | due analisi dei profili uguali; rifatte da me con un terzo conto (somme per funzione dai `.out`) | nessuno |
| maintainability (consiglio) | blocco FERMA ripetuto in due funzioni di `genera.py` | nessuno |
| simplification (consiglio) | niente da togliere | nessuno |
| cross-cutting | relazione contro profili, CSV e banco di Tenstorrent | MEDIO 1, BASSO 1, BASSO 2 |
| audit dei casi limite (in-host) | `PRIMA` più grande di `R` (`seq` vuoto: nessuna corsa); `RR ≤ R`; log di cachegrind con "brk segment overflow" (avviso di valgrind sulla crescita dello heap; la corsa arriva comunque alla riga FERMA, quindi la finestra è completa) | nessuno |

**Pre-Landing Review: 3 issues (0 critical, 3 informational)** nella scala di gstack; nella scala del progetto
0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.

**Gate edits: none: `gstack-gate-diff` non elenca nessuna modifica a test, soglie o CI (listed=0).**

## Riepilogo dei giri

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 (gstack) | 0 | 1 | 2 | 2 | NON PULITO |
| 1 (revisore esterno) | 0 | 0 | 2 | 5 | PULITO |
| 2 (gstack, questo) | 0 | 0 | 1 | 2 | **PULITO** |

Aperti: MEDIO 1, BASSO 1 e BASSO 2. Per la regola del progetto vanno corretti o scritti con il motivo, e la correzione
ripassa da un revisore nuovo.
