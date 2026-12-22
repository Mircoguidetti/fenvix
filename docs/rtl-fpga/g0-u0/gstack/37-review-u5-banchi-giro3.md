# Revisione gstack `review` (full review, `--all-specialists`) di U5 proposta 2, i tre banchi UVM: giro 3 (22/12/2026)

## Bersaglio

- `git diff 3c2a8e0b 9e8df0f1 -- lab/rtl-fpga/g0-u0/u5`: la correzione del giro 2. Sono 5 file, 71 righe aggiunte e 19
  tolte: `RICOGNIZIONE.md`, `banchi/RISULTATI.md`, `banchi/rifai_banchi.sh`, il file nuovo
  `banchi/prova_regfile_reset.sh` e il file nuovo `banchi/risultati/regfile-reset.txt`. Fra 9e8df0f1 e `HEAD`
  (9e8df0f1) la cartella non cambia.
- Ho letto per intero anche gli altri file di `u5/` e i rapporti dei giri 1 e 2 (`33-`, `34-`, `35-`, `36-`).
- Ho confrontato con i log in `/home/claude/agw/u5b`, `u5r`, `u5r/regfile-reset` (1203 file) e `rfreset.log`, con il
  sorgente di Verilator 5.054 (`inst/share/verilator/include/verilated.cpp`, `src-verilator/docs/guide/*.rst`) e con
  `docs/rtl-fpga/contratti/FNX-IR-v2.md` §4.
- Le mie prove sono in `/home/claude/agw/rev-u5-gstack3/`. Non ho rifatto nessuna conversione della MMU.

## Domande

1. Le correzioni risolvono i rilievi dei giri 1 e 2, con testi veri?
2. Ogni numero di `RISULTATI.md` è sostenuto da un file o da una misura?
3. Gli script fanno quello che dice il testo?
4. Ci sono errori nuovi?

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 2 |
| BASSO | 3 |

Formato gstack: `Pre-Landing Review: 5 issues (1 critical, 4 informational)`. gstack ha solo due voti: un errore di
comportamento provato è sempre CRITICAL. Il suo CRITICAL è R5, cioè lo script lanciato con una cartella sbagliata. Ho
lanciato `gstack-review-precision gate` su R5: `[CRITICAL] (confidence: 9/10, blocking: yes)
lab/rtl-fpga/g0-u0/u5/banchi/prova_regfile_reset.sh:9`. Con la scala del progetto gli do BASSO. Lo script si ferma
con uscita 1, non scrive nessun numero, e lascia solo una cartella vuota. Nessun numero e nessuna conclusione
cambiano. Gli altri quattro rilievi riguardano il testo.

## Rilievi (tutti provati)

### R1 — MEDIO: `+verilator+rand+reset+1` non dà "valori a caso": mette tutto a 1. Il valore "a caso" è 2, e con 2 tornano gli errori falsi

Dove: `RISULTATI.md` r. 34-35 dice "`+verilator+rand+reset+1` (valori iniziali a caso, quindi `rst_n` parte a un
valore a caso)". `prova_regfile_reset.sh` r. 4 dice "(valori iniziali a caso, nessun file cambiato) `rst_n` parte a un
valore a caso".

Prova dal sorgente e dalla guida di Verilator 5.054:

- `exe_sim.rst` r. 119-124: "+verilator+rand+reset+<value> ... 0 = Reset to zeros. 1 = Reset to all-ones. 2 =
  Randomize."
- `verilated.cpp` r. 607-616 (`VL_SCOPED_RAND_RESET_I`): `if (randReset == 0) return 0; IData data = ~0; if
  (randReset != 1) { // if 2, randomize`.
- Il default di `--x-initial` è `unique` (`exe_verilator.rst` r. 2528). Per questo l'opzione agisce anche senza
  cambiare la costruzione.

Quindi con 1 `rst_n` vale sempre 1, a ogni seme: non è a caso.

Prova misurata (`rev-u5-gstack3/rr2/`): stesso eseguibile (`u5r/regfile/.obj_dir/Vtb_top`), stessi argomenti, semi
1-300, ma con `+verilator+rand+reset+2`, cioè valori davvero a caso. Risultato: `matched 44 mismatch 23 semi_err 20`,
e tutte le 23 differenze hanno `actual=0x0`. Con il chip giusto tornano gli errori falsi, perché in circa metà dei
semi `rst_n` parte a 0 e il chip resta in reset.

Perché pesa:

- Il motivo scritto ("a caso") è sbagliato. Chi lo segue e sceglie l'opzione "a caso" (2) ritrova gli errori falsi.
- Il punto 2 dice "va controllato che il valore iniziale del modello sia lo stesso". Il valore da avere nel modello è
  "tutto a 1", non un valore a caso.

I numeri e la conclusione (77 letture, 0 differenze, 77 differenze in 73 semi) restano giusti.

Correzione: scrivere "(le variabili mai scritte partono tutte a 1, quindi anche `rst_n`)" in tutti e due i posti.

### R2 — MEDIO: il punto 2 dimentica che il chip del regfile, dentro `regfile_porte.sv`, si ferma sulla regola dell'interface (Q2d), non sulla memoria

Dove: `RISULTATI.md` r. 130-131 dice "Per arrivarci serve il convertitore di N5 con le memorie senza valore iniziale
(punto 1) e un modulo nostro che porta l'interface su porte semplici (`regfile_porte.sv`, già scritto)".

Prova:

- `rifai_banchi.sh` r. 62-63 passa al convertitore proprio `regfile_porte.sv`, con `regfile_if.sv` e `regfile.sv`.
- Il convertitore si ferma lì: `u5r/conv-regfile.log` r. 1 dice "variabile di interface senza valore iniziale scritta
  in un blocco con fronte: rdata (e,9:15,9:20) ... (Q2d)". È la regola di FNX-IR v2 §4 ("Si ferma anche ogni
  variabile di una interface senza valore iniziale scritta in un blocco con fronte ... Q2d").
- La memoria compare solo nel chip riscritto da noi (`conv-regfile-riscritto.log`: "memoria senza valore iniziale
  ... regfile_riscritto.mem"). Lo stesso file lo dice: è un chip cambiato, "non il chip del cliente" (r. 44).
- Nel chip vero `rdata` è una variabile dell'interface (`tb/regfile_if.sv` r. 10), scritta in `always_ff @(posedge
  vif.clk, negedge vif.rst_n)` (`tb/regfile.sv` r. 6-14).

Quindi `regfile_porte.sv` c'è già, ma il convertitore si ferma lo stesso. Per il chip vero servono due correzioni del
convertitore: Q2d (la variabile di interface) e la memoria. Lo stesso file lo dice altrove: r. 38-39 ("due regole") e
r. 111 ("Il regfile ha lo stesso problema più l'interface"). Il punto 2 si contraddice con queste righe e chiede al
padrone di N5 meno di quello che serve.

Correzione: nel punto 2 scrivere che servono le due correzioni del convertitore, Q2d e la memoria. Oppure scrivere
che senza Q2d serve il chip riscritto, che però è un chip cambiato.

### R3 — BASSO: "35 semi" è rimasto nella tabella "Revisioni"

Dove: `RISULTATI.md` r. 154, nella riga del giro 1: "il banco del regfile non pilota il reset (errori falsi su 35
semi su 300 con il chip giusto)". Al giro 2 il gstack R3 e il revisore esterno (punto 2) avevano indicato proprio
questa riga (allora r. 145) insieme alla r. 41. La correzione ha cambiato solo la tabella in alto (r. 44: "34 semi").
Eppure la riga del giro 2 (r. 155) dà "BASSI: 34 semi (non 35)" come corretto.

Prova: `grep -LE 'UVM_ERROR : +0$' u5r/regfile-reset/giusto-senza-*.log | wc -l` dà 34, e anche `grep -l 'mismatch
at'` dà 34.

### R4 — BASSO: "Tutto è stato rifatto da zero ... da `rifai_banchi.sh`" ora comprende anche la prova del reset, che `rifai_banchi.sh` non fa

Dove: `RISULTATI.md` r. 12-17. Nell'elenco del "Verificato" la correzione ha aggiunto "il regfile con
`+verilator+rand+reset+1` su 300 semi, chip giusto e rotto (`prova_regfile_reset.sh`)". Subito dopo il testo dice
"Tutto è stato rifatto da zero in una cartella nuova da `rifai_banchi.sh`, con gli stessi numeri".

Prova:

- `grep -c prova_regfile_reset rifai_banchi.sh` dà 0.
- `prova_regfile_reset.sh` è girato una volta sola, dopo, sulla cartella `u5r` (file dalle 08:43 alle 08:47, mentre
  `u5r` è delle 06:23-06:40).

I numeri sono confermati lo stesso: il revisore gstack del giro 2 aveva fatto la stessa prova da solo
(`rev-u5-gstack2/rf/rr1`: 77 giuste e 0 differenze; `rotto-rr1`: 77 differenze in 73 semi). Ma la frase dice che lo fa
`rifai_banchi.sh`, e non è vero.

Correzione: "Tutto tranne la prova del reset del regfile (`prova_regfile_reset.sh`, lanciata dopo sulla stessa
cartella)".

### R5 — BASSO (CRITICAL per gstack): con una cartella che non esiste, `prova_regfile_reset.sh` crea `/regfile-reset` e dà un messaggio sbagliato

Dove: `prova_regfile_reset.sh` r. 8 (`set -uo pipefail`, senza `-e`) e r. 9 (`W=$(cd "$1" && pwd)`).

Prova (comando eseguito):

```
$ bash -c 'set -uo pipefail; W=$(cd "/home/claude/agw/rev-u5-gstack3/non-esiste" && pwd); echo "rc=$? W=[$W] D=[$W/regfile-reset]"'
bash: line 1: cd: ...: No such file or directory
rc=1 W=[] D=[/regfile-reset]
```

Passo per passo:

1. Senza `-e` lo script va avanti con `W` vuoto.
2. La r. 13 fa `mkdir -p /regfile-reset`, alla radice (la sessione è root).
3. Alla r. 15 `cp -r /regfile` fallisce.
4. Alla r. 16 il `grep` non trova il file, e lo script esce con "riga del chip non trovata", che non è la causa vera.

Non esce nessun numero sbagliato, perché lo script si ferma con uscita 1. `rifai_banchi.sh` non ha questo problema
(`set -euo pipefail`, r. 13).

Non l'ho lanciato davvero, per non creare una cartella in `/`: la prova è il comando qui sopra, più le righe dello
script.

Correzione: `W=$(cd "$1" && pwd) || { echo "cartella $1 non trovata"; exit 2; }`.

## Punti corretti (rilievi dei giri 1 e 2, controllati)

- **Giro 2, gstack R1 (ALTO): corretto.** Il punto 2 ora dice che il regfile si usa senza cambiare il banco
  (r. 127-133). Tabella, risultato in breve e `RICOGNIZIONE.md` r. 25-29 hanno i numeri misurati. Restano R1 e R2 di
  questo giro, che riguardano il testo nuovo.
- **Giro 2, gstack R2 / esterno 1 (MEDIO): corretto.** R. 66-68: l'adder usa `uvm-verilator` 5d72b661, e "Solo la MMU
  usa UVM 1.2 di `gchinna/uvm-1.2` a3cb9113 (`UVM_ROOT=$W/uvm12`, r. 98)". Ho controllato le righe dello script:
  `rifai_banchi.sh` r. 45 (`U=$W/uvmvlt/src`), r. 50 (regfile con `$U/uvm_pkg.sv`), r. 72 (adder) e r. 98
  (`UVM_ROOT=$W/uvm12`).
- **Giro 2, gstack R3 / esterno 2 (BASSO): corretto a metà.** La r. 44 dice 34. La r. 154 dice ancora 35 (R3).
- **Giro 2, gstack R4 (BASSO): corretto.** `rifai_banchi.sh` r. 11 dice "3,9-4,3 GiB", come le misure (3983 e 4403
  MiB).
- **Giro 2, gstack R5 / esterno 4 (BASSO): corretto.** I punti di "Cosa serve dopo" ora sono 1, 2, 3, 4 (r. 100, 127,
  134, 137). Il rimando "(punto 3)" della r. 133 va al punto giusto (valore iniziale del modello).
- **Giro 2, esterno 3 (BASSO): corretto.** R. 144-145: "circa il 60% della stima bassa (1 h 15 min su 2 h)". Il
  calcolo dà 75/120 = 62,5%.
- **Giro 2, esterno 5 (BASSO): corretto.** R. 93-95: "Cambiano i tempi (costruzione della MMU 124,3 s contro 144,2 s
  ...; costruzione del regfile 92 s contro 72 s) e la memoria". `grep Walltime` dà `u5r/mmu-build.log:4971: Walltime
  124.278 s` e `u5b/mmu-build.log:4968: Walltime 144.180 s`.
- **Rilievi del giro 1:** il giro 2 li aveva già confermati corretti (`35-` "Altre correzioni"). Questa correzione non
  tocca quelle righe (`git diff`), quindi restano corretti.
- **Tabella "Revisioni", riga del giro 2:** i conteggi tornano con i rapporti. gstack 0/1/1/3 (`35-`), esterno
  0/0/1/4 (`36-`).

## Punti confermati (numeri e script, con la prova)

- **`risultati/regfile-reset.txt`** è uguale byte per byte a `u5r/regfile-reset/riassunto.txt` (`diff`: nessuna
  differenza). Ha le stesse 4 righe di `rfreset.log`.
- **I conteggi, rifatti da me dai 1200 log:**

  ```
  giusto-senza: 300 file, matched 1,  mismatch 37, semi con differenze 34, semi con UVM_ERROR≠0 34, letture 755, saltate 717
  giusto-rand:  300 file, matched 77, mismatch 0,  semi 0,  UVM_ERROR≠0 0,  letture 755, saltate 678
  rotto-senza:  300 file, matched 1,  mismatch 37, semi 34, UVM_ERROR≠0 34, letture 755, saltate 717
  rotto-rand:   300 file, matched 0,  mismatch 77, semi 73, UVM_ERROR≠0 73, letture 755, saltate 678
  ```

  Nessun log ha UVM_FATAL diverso da 0. Quindi "77 letture controllate" (755 - 678 = 77), "0 differenze", "77
  differenze in 73 semi", "1 giusta, 37 differenze, 34 semi" (r. 35-36, 44, 128-129; `RICOGNIZIONE.md` r. 28-29) sono
  tutti sostenuti dai file.
- **Il chip rotto è proprio quello scritto:** `diff -r u5r/regfile/tb u5r/regfile-reset/rotto/tb` dà solo la r. 14
  (`vif.rdata <= mem[vif.addr];` diventa `vif.rdata <= ~mem[vif.addr];`). `rotto-build.log` è vuoto (0 byte,
  costruzione senza messaggi) ed esiste `rotto/.obj_dir/Vtb_top`.
- **Lo script fa quello che dice:**
  - La costruzione del chip rotto usa le stesse opzioni di `rifai_banchi.sh` r. 48-50.
  - La lista dei file (`regfile.f`, `rifai_banchi.sh` r. 47) ha percorsi relativi, quindi dentro `$D/rotto` compila
    proprio il `regfile.sv` cambiato. `$PWD` si legge dopo il `cd`, quindi vale `$D/rotto`.
  - Le corse partono da `$W/regfile` con gli stessi argomenti di `rifai_banchi.sh` r. 55, più l'opzione.
  - I conteggi (`matched:`, `mismatch at`, log senza `UVM_ERROR : 0`) sono quelli del riassunto.
  - Il controllo `grep -q` sulla riga del chip c'è prima del `sed`. Nel file la riga c'è una volta sola.
- **"Il banco non pilota mai `rst_n`":** confermato al giro 2 (`grep -rn rst_n tb/`). `tb/regfile.sv` e
  `tb/regfile_if.sv` sono quelli letti sopra.
- **Righe citate:** `rifai_banchi.sh` r. 45 e r. 98, `adder-build.log` r. 1 (giro 2), `Makefile` del regfile r. 36-38,
  68, 76.
- **Segreti:** il diff non contiene chiavi né token (`grep -iE "token|secret|api[_-]?key|password|ghp_|sk-|PRIVATE"`
  sul diff: niente).

## Punti aperti

- I 72 s della prima costruzione del regfile non hanno un log. Il testo lo dice già come punto aperto.
- Non si sa ancora se il modello della MMU con la RAM a 0 parte davvero da 0. Si potrà vedere solo quando la
  conversione arriverà alla fine. Anche questo il testo lo dice come aperto.
- Con `+verilator+rand+reset+2` le letture catturate sono 788 invece di 755, perché i valori iniziali cambiano il
  traffico. Non l'ho indagato: non riguarda il testo, che usa 1.

## Risposte brevi

1. Sì per quasi tutti i rilievi: ALTO e MEDIO del giro 2, e i bassi su memoria, ordine dei punti, 60% e tempi. Resta a
   metà il 35 → 34 (R3).
2. Sì. Ogni numero nuovo torna con i log (`u5r/regfile-reset`, `rfreset.log`, `mmu-build.log`) e con
   `risultati/regfile-reset.txt`, rifatto da me.
3. Sì, quando l'argomento è giusto. Con una cartella che non esiste, lo script crea `/regfile-reset` e dà il messaggio
   sbagliato (R5).
4. Sì, quattro errori nuovi nel testo nuovo. Il meccanismo di `+verilator+rand+reset+1` è descritto sbagliato (R1). Il
   punto 2 dimentica la regola Q2d (R2). "Tutto rifatto da `rifai_banchi.sh`" non vale più (R4). E c'è R5 nello script.

## Come ho seguito la skill

- **Letti:** `review/SKILL.md`, `sections/preamble.md`, `sections/full-workflow.md` (tutto), l'inizio di
  `sections/plan-completion.md`, `sections/review-army.md`, `sections/edge-case-audit.md` (passo inline e Codex),
  `references/blocker-gate.md`, `references/secondary-flows.md`, `references/specialist-dispatch.md`. Il resto
  (`checklist.md` attivo stampato da `select --markers`, `shared-code-reuse.md`, liste in `specialists/`) è stesso
  file e stessa installazione dei giri 1-2.
- **Eseguiti:**
  - `gstack-skill-start`: `SESSION_KIND: interactive`, `TELEMETRY: off`. La domanda sulla telemetria non l'ho fatta,
    perché sono un sotto-agente e non posso chiedere. Anche `cross_project_learnings` non è impostato: non l'ho
    cambiato e ho cercato solo nel progetto.
  - `gstack-contributor-mode detect`: spento.
  - `gstack-review-log --start`, per review e per edge-case.
  - `gstack-review-precision select --diff-base 3c2a8e0b --all-specialists --markers`: "Dispatching 10 specialists:
    security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
    simplification, cross-cutting.", `REVIEW_MODE: multi-agent`.
  - `gstack-gate-diff 3c2a8e0b`, `gstack-banned-terms` (nessuna lista), `gstack-approval-classes`
    (`APPROVAL_SOURCE_UNAVAILABLE`: la base non è su origin), `gstack-learnings-search` (1 voce, su `g1-g2`, non
    pertinente), `gstack-review-read`, `gstack-specialist-stats`, `gstack-state-matrix detect`
    (`SCOPE_STATE_MACHINE=false`), `gstack-diff-scope`.
  - `gstack-codex-probe preflight --native-review`: `CODEX_MODE: not_installed`, quindi la voce esterna di gstack
    (`gstack-outside-voice --pass edge-case`) non è partita. È copertura mancante.
  - `gstack-review-precision gate` su R5, e `gstack-review-log --finish` per i due record.
- **Base:** gli strumenti di gstack confrontano col `HEAD`, quindi vedono anche i commit di altre cartelle. Ho guardato
  solo `u5/`. Gate edits: `none detected (0 listed in u5/, 0 read; patterns:
  RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c,cpp)`. I 5 pezzi elencati (RH-13) sono in `fase3/` e
  `g1-g2/`, fuori dal bersaglio.
- **Specialisti:** in questa sessione non ho lo strumento per lanciare altri agenti. Ho applicato io, a mano, i 10
  specialisti scelti, e anche l'audit dei casi limite (come difensore e "chaos engineer"):
  - testing → R1 (prova con `rand+reset+2`) e i conteggi rifatti;
  - cross-cutting → R2 (punto 2 contro la r. 111 e il log del convertitore), R3 e R4 (correzione fatta in un posto e
    non nell'altro);
  - casi limite / affidabilità → R5;
  - security → nessun rilievo (nessun segreto, nessun download nuovo);
  - maintainability e simplification → niente;
  - performance, data-migration, api-contract, design, state-machines → non applicabili.
- **Prove** (solo lettura sul repository): `rev-u5-gstack3/rr2/` (300 semi con `+verilator+rand+reset+2`) e
  `cand.jsonl` (rilievo per il gate).
- **Revisore esterno:** non c'è Codex, e non posso lanciare altri agenti. Il revisore esterno lo lancia chi mi ha
  chiamato.
- Nessun file del repository cambiato tranne questo rapporto. Nessun commit.
