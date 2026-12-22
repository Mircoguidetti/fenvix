# Banco UVM con N agenti e ricognizione U5: revisione gstack `review`, giro 3 (22/12/2026)

**Bersaglio:** le correzioni dopo il giro 2, `git diff 55169eab 699edbd7 -- lab/rtl-fpga/g0-u0/agenti
lab/rtl-fpga/g0-u0/u5` (10 file, +318 −64). L'ho letto insieme ai file interi di `lab/rtl-fpga/g0-u0/agenti/`
(relazione `RISULTATI.md`, dati in `risultati/`) e a `lab/rtl-fpga/g0-u0/u5/RICOGNIZIONE.md`. Rapporti dei giri prima:
`17-review-agenti-giro1.md`, `18-revisore-esterno-agenti-giro1.md`, `19-review-agenti-giro2.md` e
`20-revisore-esterno-agenti-giro2.md`.

**Domande:**
1. Le correzioni risolvono i rilievi del giro 2, soprattutto l'ALTO del revisore esterno?
2. La prova "modo 3" (un guscio che rilegge da un file le uscite registrate, senza il motore sulla CPU) è fatta bene,
   e dice quello che scrive la relazione?
3. Ogni numero nuovo è vero (rifatto dal CSV) e ha l'etichetta giusta?
4. Ci sono errori nuovi nel codice o nel testo?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO.**

- **BASSO 1** (`agenti/RISULTATI.md` r. 155): "meno del 10%" è un numero vecchio. Veniva dalle mediane del giro 2
  (71,00 e 6,68 µs). Con le 8 corse di oggi lo stesso conto dà circa il 31%.
- **BASSO 2** (`agenti/RISULTATI.md` r. 58-62, 175-179, 244): "come nel modo 1 o meno" e "2,02-2,08×" vengono dal
  confronto fra corse di due giorni diversi: il modo 1 è del 21/12, il modo 3 del 22/12. Ho alternato le corse nella
  stessa sessione: il modo 3 costa solo il 3-4% meno del modo 1, non il 13-15%. Con quella differenza la velocità
  sarebbe 1,90-1,96×. La tabella in cima (modo 1) resta il numero giusto da usare, e la relazione lo dice già.
- **BASSO 3** (`agenti/RISULTATI.md` r. 93-96): `rifai_agenti.sh` non usa più "lo stesso schema" dei dati. Con 8 copie
  i dati hanno 8 corse dietro il guscio, mentre lo script ne fa 3. Rifatto così, darebbe le mediane vecchie
  (117,26 µs, non 104,09).
- **BASSO 4** (`agenti/rifai_agenti.sh` r. 8 e `RISULTATI.md` r. 96): per il modo 3 lo script scrive "18 min di corse".
  I tempi registrati danno 11,6 minuti di corse e circa 22 minuti in tutto, non 28-30.
- **BASSO 5** (`agenti/rifai_agenti.sh` r. 45-46): se si passano N senza 1 o senza 8 (per esempio `"2 4"`) e
  `MODO3` resta quello di default, lo script si ferma con 1 dopo tutte le misure, e le analisi non partono.

**L'ALTO del giro 2 è risolto.** La frase "il tempo in più viene dalla cache" non c'è più. Al suo posto c'è una prova
che toglie una sola cosa, il modello C++ (modo 3), ed è fatta bene: stesso banco, stesse uscite, stesse chiamate DPI,
e i log sono uguali riga per riga a quelli del modo 2. Le 15 corse in più con 8 copie mostrano un rumore enorme, ed è
scritto. Tutti i numeri nuovi tornano con il CSV. I BASSI parlano solo di quanto guadagna il modo 3 e di come si
rifà la misura. La conclusione (per lr10 si usa la tabella del modo 1) non cambia.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md` in modalità full con `--all-specialists`. Ho letto
`sections/preamble.md`, `sections/full-workflow.md` (passi 3-5.8; la revisione è in sola lettura, quindi niente
Fix-First), `sections/review-army.md` (rilevamento e scelta degli specialisti), `../qa/sections/exploratory.md`,
`scope.md` e `system-functional.md` per le prove del passo 4.7. Come checklist ho usato quella attiva stampata da
`gstack-review-precision select`.

**Binari di gstack che ho lanciato.** Li ho lanciati in un clone, `/tmp/rev21/repo`. Il ramo `base` è su `55169eab`.
Il ramo `bersaglio` è `base` più i soli due percorsi presi da `699edbd7`. `git diff base --stat` dà 10 file, +318 −64,
come il bersaglio.
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`. Ha stampato un blocco
  per chiedere della telemetria: non l'ho seguito, perché non faccio domande all'utente e non cambio impostazioni.
- `gstack-contributor-mode detect`: off (`CONTRIBUTOR_SOURCE_UNAVAILABLE`, nessuna PR).
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due. Review:
  `issues_found` con 5 rilievi INFORMATIONAL. Edge-case: `clean`, `source: in-host`.
- `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 382`,
  checklist attiva di 10 voci, "Dispatching 10 specialists: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting."
- `gstack-gate-diff base`: `listed=0 eligible=0 inspected=0 unread=0 tagged={} unmatched=10`.
- `gstack-banned-terms`: `none`. `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`, perché nel clone non c'è
  `origin/<base>`.
- `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`. Per la regola del progetto la voce esterna del passo 4.8
  è un'altra istanza di Claude, che lancia chi mi ha lanciato.
- `gstack-learnings-search`: nessuna voce. `gstack-specialist-stats`: 3 revisioni, nessuno specialista escluso.
  `gstack-skill-end`: `outcome=success`.

**Cose che ho fatto a mano:**
- **Sotto-agenti:** in questa sessione non ho lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho
  fatti io, uno dopo l'altro (tabella in fondo).
- **`gstack-review-precision gate`:** non l'ho lanciato, perché serve solo quando c'è un CRITICAL. Nella scala di
  gstack i 5 rilievi sono INFORMATIONAL.
- **QA (passo 4.7):** prove a riga di comando. Ho rifatto le due analisi dal CSV. Ho fatto 18 corse alternate con
  8 copie (modo 1 e modo 3), con gli eseguibili di `agw/lav/n8`. Ho dato al guscio del modo 3 un file corto, un file
  sbagliato e un file che non c'è. Ho lanciato `costruisci_agenti.sh` su una cartella senza `n1`. Ho clonato il banco
  di Tenstorrent.

**Dove ho lavorato:** solo in `/tmp/rev21`, cancellata alla fine. `/home/claude/agw` l'ho solo letto, e ho lanciato i
suoi eseguibili con i log in `/tmp/rev21/run`. Gli strumenti di gstack scrivono il loro registro in
`/root/.gstack/projects/claude-fenvix/`, come nei giri prima. Nel repo ho scritto solo questo file, senza commit.
Durante le mie corse girava anche un `Vtb` di un'altra sessione (`agw/lav/n8/obj-rip-uvm17`): il carico era circa 2
su 4 core. Per questo non confronto i miei tempi con quelli del CSV, ma solo fra di loro, perché le mie corse sono
alternate.

## Rilievi

### BASSO 1. "Meno del 10%" è un numero superato dai dati nuovi

**Dove:** `agenti/RISULTATI.md` r. 155: "Questi miss da soli non bastano a spiegare il tempo in più (revisione gstack
del giro 2: meno del 10%)".

**Prova.** Il 10% del giro 2 veniva da un conto preciso (`19-review-agenti-giro2.md`, MEDIO 1). Si prende il tempo per
miss di UVM 2017 (6,68 µs diviso 4.779,6 miss = 1,4 ns) e lo si usa per i 4.230,6 miss di UVM 2020: fa meno del 10%
di 71,00 µs. Con le mediane di oggi (`risultati/analisi_agenti_awk.txt`: "modo 2 meno modo 1 (mediane) 20.07 us" per
UVM 2017 e "57.83 us" per UVM 2020) lo stesso conto dà:
20,07 / 4.779,6 = 4,20 ns per miss; 4.230,6 × 4,20 ns = 17,8 µs; 17,8 / 57,83 = **31%**
(`python3 -I -c` con questi numeri). La frase "da soli non bastano" resta vera, ma il numero fra parentesi va
cambiato. Per la regola del progetto, un numero superato si aggiorna nello stesso commit.

**Come si sistema:** scrivere "circa il 31% con le mediane di oggi" (era meno del 10% con quelle del giro 2), oppure
togliere il numero, visto che la frase dopo dice già che la finestra di cachegrind non contiene il costo in più.

### BASSO 2. Il vantaggio del modo 3 sul modo 1 viene da due giorni diversi; nella stessa sessione è del 3-4%

**Dove:** `agenti/RISULTATI.md` r. 58-62 ("Lì il banco costa **come nel modo 1 o meno** ... 8 agenti danno
2,02-2,08× con RT 0 e 1,79-1,83× con RT 10 µs"), r. 172-179 (tabella e "un po' meno") e r. 244.

**Prova.**
- Date delle corse (`ls` di `agw/lav/n8`): le 10 corse `rtl-*` sono del 21/12, dalle 21:15 alle 23:07. Le 30 corse
  `rip-*` sono del 22/12, dalle 02:41 alle 02:52. Fra una ripetizione e l'altra la stessa corsa cambia fino al 52%
  (lo dice la relazione, r. 113).
- Il costo del modo 1 preso a coppie (corsa UVM meno corsa base della stessa ripetizione, dal CSV) con 8 agenti e
  UVM 2017 va da 37,3 a 52,5 µs (10 coppie, mediana 42,89). Quello del modo 3 va da 35,6 a 40,6 µs (mediana 36,49).
  La mediana del modo 3 è quasi uguale alla coppia più bassa del modo 1. La differenza fra le mediane viene dalle
  corse lente del modo 1, non da un costo più basso del modo 3.
- Ho fatto 3 ripetizioni alternate nella stessa sessione, con 8 copie e in questo ordine: rtl-base, rip-base,
  rtl-uvm17, rip-uvm17, rtl-uvm20, rip-uvm20 (`/tmp/rev21/corse.sh`). Tutte le 18 corse finiscono con 621.533 cicli,
  l'impronta `00ef9d4098959b85` e l'esito giusto. Costo del banco per ciclo:

| | ripetizione 1 | ripetizione 2 | ripetizione 3 | media |
| --- | --- | --- | --- | --- |
| UVM 2017, modo 1 | 52,9 | 56,0 | 67,5 | 58,8 |
| UVM 2017, modo 3 | 56,4 | 57,8 | 54,6 | 56,2 |
| UVM 2020, modo 1 | 62,3 | 55,9 | 59,7 | 59,3 |
| UVM 2020, modo 3 | 59,4 | 55,4 | 58,3 | 57,7 |

  Nella stessa sessione il modo 3 costa il 4,4% (UVM 2017) e il 2,7% (UVM 2020) meno del modo 1. Nella relazione
  invece è il 15% e il 13% meno (36,47 contro 42,89 e 40,17 contro 46,26). I miei tempi sono tutti più alti, perché la
  macchina era carica (sopra), ma le corse sono alternate.
- Con il rapporto della stessa sessione (0,956 e 0,973) applicato al modo 1 della relazione, la velocità su lr10 con
  RT 0 è (107,87 + 42,89) / (35,97 + 41,00) = 1,96× con UVM 2017 e (107,87 + 46,26) / (35,97 + 45,01) = 1,90× con
  UVM 2020. Con RT 10 µs fa 1,69-1,73×. La relazione scrive 2,02-2,08× e 1,79-1,83×.

**Perché è BASSO:** "come nel modo 1 o meno" resta vero anche nelle mie corse. La relazione usa comunque la tabella
del modo 1 come numero da tenere ("è il numero più prudente", r. 62 e r. 179). Quindi non cambia nessuna decisione.
La conclusione principale, cioè che senza il modello sulla CPU il tempo in più del modo 2 sparisce, regge: il modo 3
(36-40 µs) è lontano dalle mediane a coppie del modo 2 (49,84 e 94,38 µs).

**Come si sistema:** a r. 58-62 e r. 179 scrivere che il modo 3 costa come il modo 1 a meno del rumore: 13-15% in meno
con corse di giorni diversi, 3-4% in meno con corse alternate. Il valore 2,02-2,08× va dato come limite alto, non come
risultato (con corse alternate fa circa 1,90-1,96×).

### BASSO 3. `rifai_agenti.sh` non rifà più "lo stesso schema" dei dati

**Dove:** `agenti/RISULTATI.md` r. 93-96: "`rifai_agenti.sh CARTELLA_NUOVA` rifà tutto da zero con lo stesso schema
(3 ripetizioni con il guscio, 10 senza)".

**Prova.** Nei dati, `gus-*` con 8 copie ha 8 ripetizioni: `analisi_agenti.txt` "N=8 gus-base n=8", e le righe 4-8
del CSV sono quelle aggiunte. Le mediane della relazione (62,96 e 104,09 µs) vengono da queste 8 corse.
`rifai_agenti.sh` r. 41 lancia le varianti `gus` solo per `R` ripetizioni (di default 3). Le ripetizioni in più
(r. 42-44) sono solo per le varianti `rtl`, e il ciclo del modo 3 (r. 45-52) lancia solo `rip-*`. Rifatto così, lo
script darebbe le mediane del giro 1 su 3 corse: 117,26 µs con UVM 2020 e 8 agenti (`git show
55169eab:.../analisi_agenti_awk.txt`), non 104,09. Nel giro 1 lo stesso tipo di rilievo era stato corretto (BASSO 2
del giro 1).

**Come si sistema:** aggiungere a `rifai_agenti.sh` le ripetizioni da 4 a 8 di `gus-base gus-uvm17 gus-uvm20` con
8 copie, alternate, cioè `PRIMA=$((R + 1)) bash misura_agenti.sh "$LAV" 8 8 gus-base gus-uvm17 gus-uvm20`, quando 8
è fra gli N (circa 1,5 ore). Oppure scrivere in `RISULTATI.md` che lo script non le rifà.

### BASSO 4. Il tempo del modo 3 in `rifai_agenti.sh` è troppo alto

**Dove:** `agenti/rifai_agenti.sh` r. 8: "circa 4 min di costruzione, 6 min di registrazione e 18 min di corse per
N = 1 e 8"; `RISULTATI.md` r. 96: "più circa 30 minuti per il modo 3".

**Prova** (dai file di `agw/lav`):
- Costruzione: `modo3.txt` dà 7 + 5 + 73 + 88 + 4 + 5 + 70 + 86 = 338 s, cioè 5,6 min.
- Registrazione: `n1/registra.log` "walltime 26.654" e `n8/registra.log` "walltime 275.901", cioè 5,0 min.
- Corse: la somma dei `secondi` delle 60 righe `rip-*` del CSV fa 695,6 s, cioè **11,6 min** (163,2 s con 1 copia e
  532,3 s con 8). I log vanno dalle 02:41:14 alle 02:52:50, quindi anche contando l'orologio fa circa 11,6 min.
- In tutto fa circa 22 min, non 28-30.

**Come si sistema:** scrivere "circa 6 min di costruzione, 5 min di registrazione e 12 min di corse" e "circa
25 minuti" nella relazione.

### BASSO 5. `rifai_agenti.sh` si ferma prima delle analisi se fra gli N manca 1 o 8

**Dove:** `agenti/rifai_agenti.sh` r. 45-46: `for n in ${MODO3-1 8}; do bash "$QUI/costruisci_agenti.sh" "$LAV" "$n"
reg-base ...`. La riga d'uso (r. 9) permette di scegliere gli N (`["N..."="1 2 4 8"]`).

**Prova.** La cartella `nN` la prepara solo il ciclo `for n in $NN` (r. 33-37). Se gli N sono, per esempio, `"2 4"`,
`n1` non c'è. Ho lanciato `costruisci_agenti.sh` su una cartella che ha solo `libmotore.so`:

```
$ bash costruisci_agenti.sh /tmp/rev21/finto 1 reg-base
costruisci_agenti.sh: line 46: /tmp/rev21/finto/n1/costruisci-reg-base.log: No such file or directory
n1 reg-base: compilazione fallita, /tmp/rev21/finto/n1/costruisci-reg-base.log
uscita 1
```

`rifai_agenti.sh` ha `set -euo pipefail` (r. 10), quindi si ferma lì. Tutte le misure sono già fatte, ma le due
analisi (r. 53-54) non partono. Con gli N di default non succede, ed è il caso usato per i dati.

**Come si sistema:** nel ciclo del modo 3 tenere solo gli N che sono anche in `NN`, oppure dire nella riga d'uso di
mettere `MODO3=` quando 1 o 8 mancano.

## Rilievi del giro 2: esito

| Rilievo del giro 2 | Cosa c'è ora | Prova | Esito |
| --- | --- | --- | --- |
| ALTO 1 (esterno): la prova con cachegrind non conteneva il costo in più di UVM 2020; "non è rumore" non reggeva | 15 corse alternate in più (ripetizioni 4-8); "non è rumore" tolto; il rumore è scritto (a coppie da −7,81 a 175,68 µs); cachegrind "spiega solo la parte comune" (r. 152-158); prova nuova con il modo 3 (r. 160-180); risposta in breve riscritta (r. 55-63) | numeri rifatti dal CSV (sotto); il modo 3 è fatto bene (sotto) | **corretto** (restano BASSO 1 e BASSO 2 su due numeri) |
| MEDIO 1 (gstack): "il tempo in più viene dalla cache" andava troppo in là | r. 152-158: stesse istruzioni, l'86-88% dei miss in più è del modello, il meccanismo NON è verificato (r. 16-18, 182-183) | frasi uguali ai numeri di `19-review-agenti-giro2.md` | corretto (il "10%" è vecchio: BASSO 1) |
| BASSO 1 (gstack) / BASSO 1 (esterno): 2,2-2,7 min per ripetizione in più | `rifai_agenti.sh` r. 6 | come nel giro 2 | corretto (il tempo nuovo del modo 3 è sbagliato: BASSO 4) |
| BASSO 2 (esterno): UVM 2020 con 1 agente costa meno dietro il guscio | r. 124-128: "quasi sempre", "Fa eccezione UVM 2020 con 1 agente: 12,73 contro 14,41" | `analisi_agenti_awk.txt` "uvm20 N=1 ... -1.68 us" | corretto |
| BASSO 2 (gstack) / BASSO 3 (esterno): per la MMU serve rifare tutta la cartella privata | `RICOGNIZIONE.md` r. 50-56: `make` (r. 354), `-I` (r. 356-357), `DvMmu.hpp` e `WdRiscv::*` (r. 33), "un'intestazione, una libreria e un Makefile finti" | clone di `tt-riscv-mmu-tb` a `b0847b7`: `Makefile` r. 354 `$(MAKE) -C $(DVMMU_DIR) ... libdvmmu.a`, r. 356 `-I$(DVMMU_DIR) -I$(DVMMU_DIR)/whisper`, `whisper_dv_mmu_dpi.cpp` r. 33 `#include "DvMmu.hpp"` | corretto (nota: il numero dei metodi usati, 24, si poteva scrivere) |

## Confermati (con la prova)

### La prova del modo 3

| Domanda | Prova | Esito |
| --- | --- | --- |
| Il file ha un ciclo per riga e niente in più | `uscite.bin`: 14.916.816 byte = 621.534 × 24 (1 copia), 119.334.528 = 621.534 × 192 (8 copie). È 1 riga letta in `gm_inizia` più 621.533 cicli; `Uscite` è di 6 × 4 byte (`guscio_multi.cpp` r. 45) | vero; "14,9 MB" e "119,3 MB" giusti |
| Registra e rilegge nello stesso ordine | `gm_inizia` chiama `leggi_tutte` una volta, sia in `reg` (r. 87) sia in `rip` (r. 77); `gm_vcycle` una volta per ciclo, sia in `reg` (r. 112) sia in `rip` (r. 107) | vero |
| La registrazione è buona | `n1/registra.log` e `n8/registra.log`: "G0 base: OK", impronte `25f95a66e5a3a271` e `00ef9d4098959b85` | vero |
| Il banco fa lo stesso lavoro del modo 2 | i log di `rip-uvm20-1` e `gus-uvm20-1` (8 copie) e quelli di `rip-base-1` e `gus-base-1` (1 copia) sono uguali tolte le righe dei tempi (`diff` vuoto); tutti gli agenti danno 153.693 accessi, 11.075 scritture e la stessa impronta. Contro `rtl-uvm17` cambia solo l'unità del tempo di UVM (`@ 6215325000` invece di `@ 6215325`), perché il chip in Verilator ha un altro timescale | vero |
| Le costruzioni `rip` usano lo stesso UVM delle `gus` | stessa riga di UVM (`/home/claude/g0u0/est/uvmcore/src/...`) nei log; stesso `costruisci_agenti.sh`, cambia solo `-DGUSCIO_RIPETI` | vero |
| Un file sbagliato si vede | file corto (2,4 MB di 14,9): "G0 base: ERRORE: nessun trap in 1000000 cicli", uscita 1. File di 8 copie usato con 1 copia: stesso errore, uscita 1. File che non c'è: `$stop` in `guscio_1.sv:27`, uscita 1 | vero |
| Nel modo 3 non gira il modello | `rip`: `gm_inizia` esce prima di `fnxm_carica` (r. 75-80), `gm_vcycle` prima di `fnxm_vcycle` (r. 105-109), `gm_ingressi` prima di `scrivi` (r. 93-96). La libreria `libmotore.so` è collegata ma nessuna sua funzione viene chiamata | vero |
| Conclusione "il tempo in più del modo 2 viene dal modello C++" | il modo 3 toglie solo il modello e il lavoro del guscio sul modello (`scrivi`/`leggi`). Il costo scende da 49,84 / 94,38 µs (modo 2, mediane a coppie) a 36,49 / 40,17 µs, e le 10 corse stanno entro il 17%. Come prova che toglie una sola cosa è giusta; il meccanismo è scritto come NON verificato | regge (il guadagno sul modo 1 è più piccolo: BASSO 2) |

### Numeri nuovi rifatti dal CSV

| Frase (r.) | Prova | Esito |
| --- | --- | --- |
| Le due analisi rifanno i file | `python3 -I analisi_agenti.py risultati/misure_agenti.csv` e `awk -F, -f analisi_agenti.awk ...`: `diff` vuoto con `analisi_agenti.txt` e `analisi_agenti_awk.txt`, uscita 0 | vero |
| 231 corse = 156 + 15 + 60 (r. 12) | `git diff --numstat` del CSV: 75 righe aggiunte, 0 tolte; le prime 157 righe sono uguali a quelle di `55169eab` (`cmp`); il CSV è uguale a `agw/lav/misure_agenti.csv` | vero |
| Modo 3: 10,81 / 13,51 / 36,47 / 40,17 µs, modo 1 11,29 / 14,41 / 42,89 / 46,26 (r. 58-59, tabella r. 170-173) | rifatto da me con un terzo conto (mediane per variante dal CSV): rip-uvm17 con 1 copia, mediana (6,940 + 7,361) / 2 s = 11,505 µs, meno rip-base 0,692 µs = 10,81 | vero |
| Velocità con il modo 3: 2,55 / 2,44 / 2,10 ... 2,02 / 1,97 / 1,79 (tabella) | `analisi_agenti.txt` e `_awk.txt`, la stessa formula in tutti e due | vero (conto); vedi BASSO 2 |
| rip-base 0,692 e 2,931, rip-uvm 11,505 / 14,207 / 39,399 / 43,098 (r. 110) | mediane dal CSV | vero |
| "entro il 17%" (r. 111, 176) | più lenta / più veloce: 1,165 / 1,139 / 1,124 (1 copia), 1,132 / 1,134 / 1,040 (8 copie) | vero |
| Medie con 8 copie 517,156 / 582,009 / 604,791 (r. 107) | `analisi_agenti.txt` "n=8" | vero |
| Modo 2: 62,96 e 104,09 µs (r. 126-127, tabella) | `analisi_agenti_awk.txt` "B(N=8) 62.96 us" e "104.09 us" | vero |
| A coppie: da 20,25 a 123,26 (mediana 49,84), da −7,81 a 175,68 (mediana 94,38) (r. 130) | `analisi_agenti.txt`; ripetizione 6: (340,040 − 344,892) / 621.533 = −7,81 µs | vero |
| Caso meno favorevole 1,10 / 1,08 / 1,03, medie 1,25 / 1,23 / 1,15 (r. 134-135) | `analisi_agenti_awk.txt` "uvm20 N=8 ... 1.10 / 1.08 / 1.03"; `analisi_agenti.txt` "1.25 / 1.23 / 1.15" | vero |
| "5-7 minuti" con 8 copie dietro il guscio (r. 90, 128) | gus con 8 copie: da 481,3 a 678,4 µs per ciclo, cioè da 299 a 422 s | vero |
| Giro 2 "circa 2 h di macchina" (r. 199) | log da circa le 01:01 (prima corsa gus della ripetizione 4 finita alle 01:06) alle 02:52:50 | vero (circa 1,9 h) |
| Etichette | B del modo 3 MISURATO; velocità con la formula già detta STIMATO (r. 35, 87, 175); meccanismo e programma dell'host NON verificato (r. 16-19, 182-186) | giuste |

### Codice

| File | Cosa ho guardato | Esito |
| --- | --- | --- |
| `guscio_multi.cpp` | `REGISTRA`: `fwrite` senza controllo e file chiuso solo all'uscita. Il file però ha la lunghezza giusta, e un file corto si vede (sopra). `RIPETI`: `fread` che non riesce lascia le ultime uscite, e con un file corto il banco si ferma con un errore. `FNX_TRACCIA` mancante: errore e uscita 1 (r. 67) | giusto |
| `costruisci_agenti.sh` | varianti `reg-*` e `rip-*` con lo stesso `GUS_C`; varianti sconosciute: uscita 2 | giusto |
| `rifai_agenti.sh` | `${MODO3-1 8}`: senza la variabile fa 1 e 8, con `MODO3=` niente; registrazione controllata con `grep -q "G0 base: OK"`; `FNX_TRACCIA` passato a `misura_agenti.sh` | giusto, tranne BASSO 3, 4 e 5 |
| `analisi_agenti.py` | coppie per `ripetizione` (stringa), solo quando c'è la base della stessa ripetizione; modo 3 solo se ci sono tutte e tre le varianti `rip` | giusto |
| `analisi_agenti.awk` | `sec[N, variante, ripetizione]`; le coppie usano la stessa ripetizione; `m[]` è la mediana del modo 1 (dà 42,89 come Python) | giusto |
| `u5/RICOGNIZIONE.md` | righe del Makefile e del wrapper | giuste (tabella sopra) |

## Note (non contate come rilievi)

- r. 15: "il costo del banco per ciclo con N agenti, in due modi". Ora i modi sono tre.
- r. 164 e r. 178: "lo stesso guscio" e "non dal guscio". La parte SV e le chiamate DPI sono le stesse. Il lato C
  però nel modo 3 non fa `scrivi`/`leggi` sui posti del modello (r. 93-96, r. 52-54). Quindi la prova toglie il
  modello insieme al lavoro del guscio sul modello. Per il prodotto va bene così, perché lì il guscio scrive in un
  buffer.
- Nel modo 3 il banco non controlla che gli ingressi che manda siano quelli della registrazione: `gm_ingressi` li
  tiene senza confrontarli. Il banco è deterministico, e nei modi 1 e 2 dà gli stessi accessi e le stesse impronte,
  quindi qui non cambia niente. Un confronto con gli ingressi registrati renderebbe la prova più solida.
- r. 186: "circa 10 minuti in più" per il modo 3 con 2 e 4 copie. Contando costruzioni, registrazioni (64 e 117 s,
  dalle medie gus-base) e corse, il mio conto viene più vicino a 20 minuti. È una stima: non l'ho contata come rilievo.
- `RICOGNIZIONE.md` r. 56: "NON VERIFICATO quante funzioni e quanti tipi servono davvero". Quante ne servono davvero
  si sa solo costruendo. Quanti metodi usa il wrapper invece si conta: 24 (`grep -oE 'mmu->[a-zA-Z_]+' | sort -u`).

## Specialisti e audit dei casi limite (fatti da me, uno dopo l'altro)

| Specialista | Cosa ho guardato | Rilievi |
| --- | --- | --- |
| security | nessun segreto nel diff; `getenv("FNX_TRACCIA")` dentro `fopen`, ma è un percorso dato da chi lancia, su uno strumento locale | nessuno |
| data-migration | il CSV ha solo righe aggiunte (75), quelle vecchie sono uguali; `REGISTRA` apre il file con `wb`, ma solo quello dato da chi lancia | nessuno |
| api-contract | nuova variabile `MODO3` e nuove varianti `reg`/`rip`; codici di uscita di `costruisci_agenti.sh` | BASSO 5 |
| design | non c'è interfaccia grafica | n/a |
| performance | `fread` di 24-192 byte per ciclo con il buffer di stdio: rip-base 0,69-2,93 µs per ciclo, sotto rtl-base | nessuno |
| state-machines | ordine registra/rilegge (tabella del modo 3); dopo il trap restano le ultime uscite | nessuno |
| testing | due analisi uguali ai file; terzo conto mio sulle mediane; 18 corse alternate | BASSO 2 |
| maintainability (consiglio) | in `guscio_multi.cpp` ci sono rami `#if` con `return` e codice dopo che non si raggiunge (r. 75-80, 93-96, 105-109). Si capisce, ma è facile sbagliare | nessuno |
| simplification (consiglio) | niente da togliere | nessuno |
| cross-cutting | relazione contro CSV, log e script | BASSO 1, 3, 4 |
| audit dei casi limite (in-host) | file corto, file di un altro N, file che non c'è (tutti presi); `MODO3=`; N senza 1 o 8 (BASSO 5); `FNX_TRACCIA` non data alle varianti `rtl` (la ignorano) | BASSO 5, già contato |

**Pre-Landing Review: 5 issues (0 critical, 5 informational)** nella scala di gstack. Nella scala del progetto:
0 CRITICO, 0 ALTO, 0 MEDIO, 5 BASSO.

**Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted
idioms: cpp).** Il diff non tocca test, soglie o CI. Il controllo dell'esito in `misura_agenti.sh` non è cambiato.

## Riepilogo dei giri

| Giro | CRITICO | ALTO | MEDIO | BASSO | Esito |
| --- | --- | --- | --- | --- | --- |
| 1 (gstack) | 0 | 1 | 2 | 2 | NON PULITO |
| 1 (revisore esterno) | 0 | 0 | 2 | 5 | PULITO |
| 2 (gstack) | 0 | 0 | 1 | 2 | PULITO |
| 2 (revisore esterno) | 0 | 1 | 0 | 3 | NON PULITO |
| 3 (gstack, questo) | 0 | 0 | 0 | 5 | **PULITO** |

Restano aperti BASSO 1-5. Per la regola del progetto vanno corretti, oppure scritti con il motivo, e la correzione
ripassa da un revisore nuovo.
