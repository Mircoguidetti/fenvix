# G0 e U0: revisione gstack `review`, giro 7 (21/12/2026)

**Bersaglio:** commit `c94316a7` del ramo `claude/agenti`, diff `git diff a1216b89 c94316a7 -- lab/rtl-fpga/g0-u0`
(2 file, +14 −4): la correzione del BASSO del giro 6 (`11-review-giro6.md`, `12-revisore-esterno-giro6.md`).

**Domande:** la correzione risolve il BASSO del giro 6? Le frasi nuove di `RISULTATI.md` e il commento nuovo di
`uvm-pico/pico_pkg.sv` sono veri rispetto al codice? Il cambio in `pico_pkg.sv` è solo un commento? Restano altri
punti con la frase sbagliata? Ci sono errori nuovi?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.**

- **Il BASSO del giro 6 è risolto.** I tre punti (r. 174, r. 207, commento di `atteso_impronta` in `pico_pkg.sv`
  r. 199-200) non dicono più "bit letti dal banco". Non resta nessun altro punto con quella frase riferita
  all'impronta (ricerca sotto).
- **Le frasi nuove sono vere rispetto al codice** (tabella sotto). In più ho fatto una prova con una corsa: anche nel
  ciclo del trap l'impronta e `banco_pico.usate` coprono gli stessi bit.
- **`pico_pkg.sv`: cambia solo un commento.** Ho tolto i commenti dalle due versioni e il codice è identico. Anche
  l'uscita del preprocessore di Verilator è identica byte per byte.
- **Un errore nuovo, BASSO:** il blocco "Correzioni del giro 6" è stato messo sopra la riga "Note: commenti di
  `costruisci.sh` e `traccia.sh` aggiornati…". Quella riga era del giro 5. Ora sembra una correzione del giro 6, ma il
  giro 6 non tocca quei due file (rilievo 1).

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md`, in modalità full con `--all-specialists`. Ho letto:
- `sections/preamble.md`, `full-workflow.md`, `review-army.md`, `edge-case-audit.md` e `plan-completion.md`;
- per il passo 4.7, `qa/sections/scope.md` ed `exploratory.md`.

**Binari di gstack che ho lanciato** (in un clone del repo, vedi sotto):
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`. Il blocco `telemetry-prompt` chiedeva di
  fare una domanda all'utente. Non l'ho fatta, perché sono un sotto-agente e non parlo con l'utente. Non ho cambiato
  impostazioni: la telemetria resta `off`.
- `gstack-contributor-mode detect`: off.
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due.
- `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 18`, una
  checklist attiva di 7 voci e la riga "Dispatching 10 specialists: security, data-migration, api-contract, design,
  performance, state-machines, testing, maintainability, simplification, cross-cutting."
- `gstack-gate-diff`: `listed=0 eligible=0 inspected=0 unread=0`. **Gate edits: none.** Nessun test, nessuna soglia e
  nessun controllo è cambiato: il diff tocca un file `.md` e una riga di commento.
- `gstack-banned-terms`: `none`.
- `gstack-diff-scope`: solo `SCOPE_DOCS=true`. `gstack-state-matrix detect`: false.
- `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`, perché il clone non ha un ramo `origin`. Il repo non ha
  `.gstack/approval-classes.json`, quindi non c'è niente da controllare.
- `gstack-codex-probe preflight` e `gstack-review-precision preflight --host claude`: `CODEX_MODE: not_installed`.
  La voce esterna del passo 4.8 non c'è.
- `gstack-specialist-stats`: 0 revisioni. `gstack-learnings-search`: nessuna. `gstack-review-read`: `NO_REVIEWS`.
- `gstack-skill-end`.

**Cose che ho fatto a mano, al posto dei binari o degli agenti:**
- **Base del diff.** Fra `a1216b89` e `c94316a7` c'è anche un merge con altre cartelle. Ho clonato il repo in
  `/tmp/rev7/repo` e ho fatto un ramo con solo il diff della cartella. Il confronto con il diff chiesto dà "DIFF
  IDENTICO AL BERSAGLIO". Così gli strumenti hanno visto solo il bersaglio.
- **Sotto-agenti.** In questa sessione manca lo strumento Agent. I 10 specialisti e l'audit dei casi limite li ho
  fatti io, uno dopo l'altro (tabella in fondo).
- **`gstack-review-precision gate`:** non l'ho lanciato, perché serve solo con un CRITICAL.
- **QA del passo 4.7:** prove a riga di comando in `/tmp/rev7`, senza `gstack-qa-evidence`. Le uscite sono qui sotto.

**Dove ho lavorato:** solo in `/tmp/rev7`, cancellata alla fine. Dentro c'erano il clone del repo e due cartelle di
prova. `/home/claude/g0u0-giro4` l'ho solo letto: ho usato `firmware.hex`. Nel repo ho scritto solo questo file, senza
commit.

## Il BASSO del giro 6 è corretto?

| Punto segnalato al giro 6 | Prima (`a1216b89`) | Ora (`c94316a7`) | Esito |
|---|---|---|---|
| `RISULTATI.md` r. 173-174 | "copre i bit che il banco legge" | "copre i bit che il banco usa per rispondere (`banco_pico.usate`, non `mem_instr`)" | corretto |
| `RISULTATI.md` r. 207 | "impronta di ogni bit letto, a ogni ciclo" | "impronta dei bit che il banco usa per rispondere, a ogni ciclo, più la traccia completa delle 6 uscite" | corretto |
| `pico_pkg.sv` r. 199-200 | "sbaglia anche un solo bit letto dal banco in un solo ciclo" | "sbaglia anche un solo bit usato dal banco per rispondere (non mem_instr), in un solo ciclo" | corretto |
| nota del giro 5, r. 305-307 | "Frase corretta qui" | "Frase corretta in cima e nel commento di `pico_pkg.sv` r. 5-7 (al giro 6 restavano altri tre punti, vedi sotto)" | corretto |

**Restano altri punti?** No. Ho cercato `legg`, `lett[oiae]`, `letti`, `usat[oiae]` e `impronta` in
`lab/rtl-fpga/g0-u0`. Poi ho cercato `il banco (legge|usa)`, `bit (letto|letti|usat)` e `ogni bit letto` in tutto il
repo, fuori dai rapporti di revisione. Le frasi con "il banco legge" che restano sono queste:
- `RISULTATI.md` r. 36 e r. 74, e `guscio_pico.sv` r. 4: "le 6 uscite che il banco legge". Parlano delle uscite, non
  dell'impronta, e sono vere: il monitor legge anche `mem_instr` (`pico_pkg.sv` r. 129).
- `RISULTATI.md` r. 176, `guscio_pico.cpp` r. 94 e `traccia.sh` r. 4: "un bit che il banco non legge", sul guscio
  `istr`. Il guscio `istr` sbaglia `mem_instr` solo nei cicli senza richiesta, e in quei cicli nessun banco lo legge:
  il monitor lo legge solo per una richiesta nuova (r. 123-129). Quindi sono vere.
- `fase1/banco/banco_pico.py` r. 26: "Bit delle uscite che il banco legge davvero". È il banco Python, che non legge
  `mem_instr`. È vera.

Fuori dalla cartella nessun file parla dell'impronta di G0: `docs/rtl-fpga/PIANO-v4.md` non contiene "impronta" né
`68aff4b0`.

## Le frasi nuove sono vere? Prove

- **"copre i bit che il banco usa per rispondere (`banco_pico.usate`, non `mem_instr`)" (r. 174).**
  - L'impronta mescola `trap` e `mem_valid` a ogni ciclo dopo il reset (`pico_pkg.sv` r. 115-116).
  - Per una richiesta nuova (`!pronto && mem_valid`, r. 122-123) mescola `mem_addr`, `mem_wstrb` e `mem_wdata & mask`,
    cioè solo i byte abilitati (r. 124-126).
  - `banco_pico.usate` (`fase1/banco/banco_pico.py` r. 25-36) dà gli stessi bit: niente durante il reset; `trap` e
    `mem_valid` sempre; indirizzo, strobe e byte abilitati solo per una richiesta nuova.
  - `mem_instr` non entra in nessuna chiamata a `mescola`: le uniche sono a r. 116 e r. 126.
  - Il driver (r. 63-72) usa `mem_valid`, `mem_addr`, `mem_wstrb` e i byte abilitati di `mem_wdata`. Tutti questi bit
    sono nell'impronta. Quindi "copre" è vero.
- **Il ciclo del trap.** L'unica differenza possibile fra il codice del monitor e `usate` è il ciclo del trap. Lì il
  monitor si ferma (r. 117-120) prima di mescolare l'indirizzo, mentre `usate` lo conterebbe se in quel ciclo ci fosse
  una richiesta nuova. **Prova con una corsa:** ho copiato `tb_base.sv` in `/tmp/rev7/p2` e ho aggiunto una sola
  stampa nel ramo `if (t)`. L'ho costruito con `picorv32.v` e Verilator 5.054, e l'ho fatto girare con
  `g0u0-giro4/firmware.hex`:
  ```
  SONDA trap: ciclo 621532 mem_valid 1 pronto 1
  G0 base: cicli 621533, accessi 153693, scritture 11075, testo "ok\n", fine 3331305460, impronta 68aff4b0567ced7e
  G0 base: OK
  ```
  Nel ciclo del trap `pronto` è 1. Quindi non c'è una richiesta nuova e `usate` non conta l'indirizzo. Con questo
  firmware l'impronta e `usate` coincidono anche lì, e l'impronta è quella attesa.
- **Commento nuovo di `pico_pkg.sv` r. 199-200** ("un guscio che sbaglia anche un solo bit usato dal banco per
  rispondere (non mem_instr), in un solo ciclo, la cambia"). La parte "(non mem_instr)" è vera per quanto detto sopra.
  Per il resto ho guardato come è fatta l'impronta, FNV-1a byte per byte (r. 96-101):
  - ogni passo `h = (h ^ b) * primo` cambia `h` in modo invertibile, perché il primo è dispari;
  - quindi, a parità degli altri byte, un byte diverso dà un'impronta finale diversa.

  Se il guscio sbagliato cambia anche quello che succede dopo, un'impronta uguale non è impossibile, ma ha probabilità
  di circa 2^-64. I giri 1-2 lo hanno anche provato con gusci sbagliati in un solo bit e in un solo ciclo (`sottile` e
  le prove dei revisori del giro 2). Il codice dell'impronta non è cambiato.
- **"più la traccia completa delle 6 uscite" (r. 207).** `tb_traccia.sv` mescola tutte e 6 le uscite a ogni ciclo, e
  `risultati/traccia.txt` dà `05a0b1b32028b015` per il chip e per il guscio (già controllato al giro 6, file non
  cambiato).
- **Blocco "Correzioni del giro 6" (r. 314-321):**
  - "restava in tre punti (sezione della traccia completa, sezione U0, commento di `atteso_impronta`)": sono proprio i
    tre punti di `12-revisore-esterno-giro6.md`. Il rapporto gstack del giro 6 ne aveva trovati due, compresi nei tre.
  - "`520f5ae30a1ee389` contro `05a0b1b32028b015`, MISURATO dal revisore gstack del giro 6": è in
    `11-review-giro6.md`, ed è anche in `10-revisore-esterno-giro5.md` r. 96.
  - Le note "`u0_rotti.txt` copiato a mano" e "`verilator_tag.txt` ha solo gli ultimi tre tag" sono quelle di
    `11-review-giro6.md` e `12-revisore-esterno-giro6.md`.
- **Riga 6 della tabella delle revisioni.** Dice PULITO, 0/0/0/1 per tutti e due i revisori, come
  `11-review-giro6.md` ("0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO") e `12-revisore-esterno-giro6.md` ("PULITO (0 CRITICO,
  0 ALTO, 0 MEDIO, 1 BASSO)"). La riga ha 4 colonne come le altre.
- **"al giro 6 restavano altri tre punti" e "`pico_pkg.sv` r. 5-7" (r. 306).** `git diff 3da2abec a1216b89 -U0 --
  pico_pkg.sv` dà un solo pezzo, `@@ -5,2 +5,3 @@`: il giro 5 ha cambiato proprio le righe 5-7. Vero.

## Il cambio in `pico_pkg.sv` è solo un commento? Sì

Le prove sono in `/tmp/rev7/p1`, sulle due versioni prese con `git show`:
```
200c200
<     // solo bit letto dal banco in un solo ciclo la cambia (revisione gstack giro 1, rilievo 1)
---
>     // solo bit usato dal banco per rispondere (non mem_instr), in un solo ciclo, la cambia (revisione gstack giro 1, rilievo 1)
--- senza commenti:
CODICE SENZA COMMENTI IDENTICO
vecchio: uscita 0 righe 201 errori 0      (verilator -E -P +define+uvm_component_utils)
nuovo: uscita 0 righe 201 errori 0
PREPROCESSORE: USCITE IDENTICHE
```
Il compilatore riceve gli stessi token, quindi il banco costruito è lo stesso.

Nota sulla prova: `+define+uvm_component_utils` serve solo a saltare `include "uvm_macros.svh"` (r. 10-12), che non è
nel percorso. Senza, tutte e due le versioni si fermano allo stesso punto con lo stesso errore.

## Rilievi

### 1. BASSO: la nota del giro 5 sui commenti di `costruisci.sh` e `traccia.sh` è finita sotto il giro 6

**Cosa c'è scritto:** `lab/rtl-fpga/g0-u0/RISULTATI.md` r. 314-322, al commit `c94316a7`:
```
Correzioni del giro 6 (solo testi e un commento; nessun codice che misura cambiato):
- BASSO (gstack e esterno, lo stesso): ...
- Note dei revisori, non rilievi, lasciate così: ...
- Note: commenti di `costruisci.sh` e `traccia.sh` aggiornati con le varianti `-traccia` e `istr`.
```

**Perché è falso:** al commit `a1216b89` la riga "- Note: commenti di `costruisci.sh` e `traccia.sh`…" era l'ultima
voce delle "Correzioni del giro 5". Il diff del giro 7 inserisce il blocco del giro 6 sopra quella riga (nel diff le
righe `+` vengono prima di ` - Note: commenti…`). Così ora la riga si legge come una correzione del giro 6. Prove:
- `git diff a1216b89 c94316a7 -- lab/rtl-fpga/g0-u0/costruisci.sh lab/rtl-fpga/g0-u0/traccia.sh | wc -l` → `0`: il
  giro 6 non tocca quei file;
- `git diff 3da2abec a1216b89 -U0 --` sugli stessi file → le due righe di commento cambiate (`# Varianti: …` e
  `# Esce con 1 se una di queste cose…`): le ha cambiate il giro 5;
- la riga contraddice anche il titolo del blocco, "solo testi e un commento".

**Perché BASSO:** riguarda la storia delle correzioni. Nessun numero e nessuna conclusione cambia.

**Correzione proposta:** rimettere la riga "- Note: commenti di `costruisci.sh` e `traccia.sh`…" in fondo alle
"Correzioni del giro 5", cioè prima della riga vuota e di "Correzioni del giro 6".

## Note che non conto come rilievi

- **Citazione non letterale.** r. 317 dice "Ora dice «i bit che il banco usa per rispondere (`banco_pico.usate`, non
  `mem_instr`)»". Con queste parole è vero solo per r. 174. r. 207 e `pico_pkg.sv` r. 200 dicono la stessa cosa con
  parole diverse. Il senso è giusto.
- **"usa per rispondere" dice meno di quello che l'impronta copre.** Il driver non legge `trap` (r. 56-79) e non legge
  `mem_valid` nei cicli con `pronto` = 1 (r. 64). L'impronta invece mescola tutti e due a ogni ciclo (r. 116): è così
  che prende il guscio `sottile`. Dove si dice "copre" (r. 174, commento r. 199-200) la frase resta vera, perché
  l'impronta copre di più. Dove si dice "impronta dei bit che il banco usa per rispondere" (r. 14, r. 207) la
  descrizione è un po' stretta, ma la parentesi `banco_pico.usate`, dove c'è, la definisce bene. Era già così nella
  frase di r. 14, accettata da tutti e due i revisori del giro 6.
- **Una nota del giro 6 non ripresa.** `rifai.sh` r. 33 stampa ancora "(chip e guscio uguali, sottile fermato)" senza
  `istr`. È una nota di `11-review-giro6.md` che il blocco del giro 6 non nomina. Il blocco non dice di riportarle
  tutte, quindi non è falso.

## Specialisti (`--all-specialists`, fatti da me uno per uno)

| Specialista | Esito |
|---|---|
| cross-cutting | rilievo 1 (nota del giro 5 spostata sotto il giro 6) |
| testing | NO FINDINGS. Nessun test o controllo cambiato; `gstack-gate-diff` vuoto |
| security | NO FINDINGS. Testo e un commento; ricerca di chiavi e token nel diff: niente |
| performance | NO FINDINGS. Nessun codice cambiato (preprocessore identico) |
| api-contract | NO FINDINGS. Nessuno script e nessuna uscita cambiata |
| data-migration, state-machines, design | non si applicano: NO FINDINGS |
| maintainability (solo consiglio) | NO FINDINGS |
| simplification (solo consiglio) | NO FINDINGS. Simplification: lean already — nothing to cut |

SPECIALIST REVIEW: 1 rilievo (0 critical, 1 informational) da 10 specialisti. PR Quality Score: 9,5/10.

**EDGE-CASE AUDIT (inline, fatto da me come "defensive-security and chaos engineer"; nessuna voce esterna, perché
`CODEX_MODE: not_installed`):** NO FINDINGS nuovi.
- Un commento cambiato in SystemVerilog potrebbe rompere la compilazione, per esempio con un `/*` o un apice inverso:
  il preprocessore dà un'uscita identica.
- Nessuno script legge `RISULTATI.md`. `grep -rn RISULTATI` su `.sh`, `.py` e `.awk` della cartella trova solo un
  commento in `analisi.py` r. 52, che non apre il file.
- La tabella nuova ha le stesse colonne delle altre.

## Conteggi

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 1 (r. 322: la nota del giro 5 su `costruisci.sh` e `traccia.sh` ora sta sotto il giro 6) |

Esito: **PULITO**.

## Cosa non ho verificato

- Che l'impronta coincida con `usate` nel ciclo del trap per altri firmware: l'ho provato solo con quello della fase 1
  (`pronto` = 1 nel ciclo del trap).
- Non ho ricostruito il banco UVM con il `pico_pkg.sv` nuovo. L'uscita del preprocessore è identica, quindi il
  binario è lo stesso.
