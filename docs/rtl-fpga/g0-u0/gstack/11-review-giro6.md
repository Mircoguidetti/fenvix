# G0 e U0: revisione gstack `review`, giro 6 (21/12/2026)

**Bersaglio:** commit `a1216b89` del ramo `claude/agenti`, diff `git diff 3da2abec a1216b89 -- lab/rtl-fpga/g0-u0`
(6 file, +38 −14): le correzioni dopo il giro 5 (`09-review-giro5.md`, `10-revisore-esterno-giro5.md`). Fra `a1216b89`
e `HEAD` (`a63340ce`) la cartella `lab/rtl-fpga/g0-u0` e `docs/rtl-fpga/g0-u0` non cambiano (`git diff --stat` vuoto).

**Domande:** le correzioni risolvono i rilievi del giro 5? Le frasi nuove di `RISULTATI.md` sono vere rispetto ai file?
Il cambio in `pico_pkg.sv` cambia solo il commento? Ci sono errori nuovi?

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO.**

- 3 rilievi del giro 5 su 4 sono risolti del tutto (gstack 1, 2, 3). Il rilievo dell'esterno (BASSO 1, `mem_instr`
  fuori dall'impronta) è corretto in cima al file e nel commento di `pico_pkg.sv`, ma la stessa frase falsa resta in
  due punti di `RISULTATI.md` (rilievo 1 qui sotto).
- Le frasi nuove sono vere rispetto ai file: le ho controllate una per una (tabella sotto), con due corse nuove.
- `pico_pkg.sv`: cambia solo il commento. Il codice senza commenti è identico, e il file nuovo compila e gira.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md`, modalità full con `--all-specialists`. Ho letto
`sections/preamble.md`, `full-workflow.md`, `review-army.md`, `edge-case-audit.md` e, per il passo 4.7,
`qa/sections/scope.md` ed `exploratory.md`.

**Binari di gstack usati davvero** (in una copia del repo, vedi sotto):
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`. Il blocco `telemetry-prompt` chiedeva una
  domanda all'utente: non l'ho fatta (sono un sotto-agente, non parlo con l'utente). Non ho cambiato impostazioni:
  la telemetria resta `off`.
- `gstack-contributor-mode detect`: off.
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due.
- `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, `DIFF_LINES: 52`,
  10 specialisti (security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting), checklist attiva di 8 voci.
- `gstack-gate-diff`: `listed=0 eligible=0 inspected=0 unread=0`. **Gate edits: none** (nessun test, soglia o
  controllo cambiato: le uniche righe cambiate in `.sh` sono commenti, provato sotto).
- `gstack-banned-terms`: `none`. `gstack-diff-scope`: solo `SCOPE_DOCS=true`. `gstack-state-matrix detect`: false.
- `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`; il repo non ha `.gstack/approval-classes.json`, quindi non
  c'è niente da controllare.
- `gstack-codex-probe preflight`: `CODEX_MODE: offline`; `gstack-review-precision preflight --host claude`:
  `CODEX_MODE: not_installed`. Voce esterna del passo 4.8: non c'è.
- `gstack-specialist-stats`: 0 revisioni. `gstack-learnings-search`: nessuna. `gstack-skill-end`.

**Fatto a mano, al posto dei binari o degli agenti:**
- **Base del diff.** Il range `3da2abec..a1216b89` contiene anche un merge con altre cartelle (50 file). Ho clonato il
  repo in `/tmp/rev6/repo` e fatto un ramo con solo il diff della cartella (`diff` con quello chiesto: identico), così
  gli strumenti hanno visto solo il bersaglio.
- **Sotto-agenti:** in questa sessione manca lo strumento Agent. Ho fatto io i 10 specialisti e l'audit dei casi limite,
  uno dopo l'altro (tabella in fondo).
- **`gstack-review-precision gate`:** non lanciato: serve solo con un CRITICAL.
- **QA del passo 4.7:** prove a riga di comando in `/tmp/rev6` (senza `gstack-qa-evidence`: le uscite sono qui sotto).

**Dove ho lavorato:** solo in `/tmp/rev6` (clone, copia del codice, tre cartelle di prova; `/home/claude/g0u0-giro4`
solo letto, con link simbolici), cancellata alla fine. Nel repo ho scritto solo questo file, senza commit.

## I rilievi del giro 5 sono corretti?

| Rilievo del giro 5 | Cosa dice ora il bersaglio | Prova mia | Esito |
|---|---|---|---|
| BASSO esterno: l'impronta UVM non copre `mem_instr` | `RISULTATI.md` r. 14-16: "impronta dei bit delle uscite che il banco usa per rispondere … `mem_instr` … non è nell'impronta: lo copre la traccia completa"; `pico_pkg.sv` r. 5-7 | vero (sotto). Ma r. 174 e r. 207 dicono ancora il contrario | **in parte**: rilievo 1 |
| BASSO gstack 1: "con `istr` `traccia.sh` si ferma" | r. 177-178: "`traccia.sh` esce con 0 perché lo prende, e si fermerebbe se `tutto` restasse uguale a quello del chip" | corsa di `traccia.sh` con `istr` vero: uscita 0; con `gus-traccia` al posto di `istr`: uscita 1 | corretto |
| BASSO gstack 2: origine di 9,00-12,45 scritta come certa | r. 292-294: "molto probabilmente … ma non è verificabile" | coerente con r. 285 ("tolte le mie cartelle vecchie e rifatta da zero") e con `07-review-giro4.md` r. 139 | corretto |
| BASSO gstack 3: tre dati senza file | `Null pointer` → `risultati/u0_rotti.txt`; tag → `risultati/verilator_tag.txt`; orari → r. 224 "nessuno dei due orari è in un file del repo" | sotto | corretto |
| Note (commenti di `costruisci.sh`, `traccia.sh`, tabella delle revisioni) | aggiornati | sotto | corretto |

## Le frasi nuove sono vere? Prove

- **`pico_pkg.sv` cambia solo il commento.** Tolte le parti `//…` e le righe vuote, le due versioni sono identiche
  (`diff` vuoto: "CODICE SENZA COMMENTI IDENTICO"). Nel diff nessuna riga `+`/`-` che non sia un commento. In più ho
  costruito una variante UVM 2017 con il `pico_pkg.sv` nuovo: compila e gira (corsa sotto).
- **"`mem_instr` … il monitor copia nella transazione senza usarlo, non è nell'impronta".** Le sole chiamate a
  `mescola` sono `pico_pkg.sv` r. 116 (`trap`, `mem_valid`) e r. 126 (`mem_addr`, `mem_wstrb`, `mem_wdata & mask`);
  `mem_instr` compare solo a r. 24 (campo) e r. 129 (`t.instr = vif.cb.mem_instr;`). Nessuno legge `t.instr`. Vero.
- **"come `banco_pico.usate`"**: `fase1/banco/banco_pico.py` r. 25-36 dà `trap`, `mem_valid` e, per una richiesta
  nuova, `mem_addr`, `mem_wstrb`, i byte abilitati di `mem_wdata`. Sono i bit di r. 116 e 126. Vero.
- **"lo copre la traccia completa" / "lo controlla traccia.sh"**: `tb_traccia.sv` r. 52 mescola `mem_instr` a ogni
  ciclo. Vero.
- **`traccia.sh` con `istr`** (cartella mia, binari della quinta corsa `/home/claude/g0u0-giro4/obj-*-traccia`,
  `traccia.sh` del commit):
  - con il vero `istr-traccia`: **uscita 0**, e `traccia.txt` uguale riga per riga a `risultati/traccia.txt`;
  - con `gus-traccia` al posto di `istr-traccia`: riga `istr-traccia: uscita 0, G0 base: OK, tutto 05a0b1b32028b015`,
    **uscita 1**. Quindi "si fermerebbe se `tutto` restasse uguale" è vero (`traccia.sh` r. 24, `[ "$c" != "$a" ]`).
- **`risultati/u0_rotti.txt`**: rifatto con `grep -m1 'Null pointer' corsa-u0-rotto-{17,20}.log` in
  `/home/claude/g0u0-giro4` → identico al file. Quella cartella è la quinta corsa: `risultati/rifai.txt` r. 1 dice
  "scritti in /home/claude/g0u0-giro4", e `traccia.txt` e `u0.txt` della cartella sono uguali a quelli di `risultati/`.
- **`risultati/verilator_tag.txt`**: rifatto ora (`git ls-remote --tags https://github.com/verilator/verilator`,
  ordinati per versione, 21/12/2026 17:23 UTC): gli ultimi sono `v5.050`, `v5.052`, `v5.054`. Uguale al file. L'orario
  17:19 del file non lo posso controllare, ma è prima del commit (17:20:02).
- **"nessuno dei due orari è in un file del repo"**: `git grep "12:48:13\|11:55" a1216b89` fuori dai rapporti di
  revisione trova solo orari di altre fonti (`docs/ricerca-idee/fonti/…`), niente di questo lavoro. Vero.
- **Tabella delle revisioni, righe 4 e 5**: `07-review-giro4.md` r. 19 (0/0/1/1), `08-revisore-esterno-giro4.md` r. 10
  (0/0/1/0), `09-review-giro5.md` (0/0/0/3), `10-revisore-esterno-giro5.md` (0/0/0/1). Messaggi dei commit `6fbc8165`
  ("correzioni del giro 3") e `3da2abec` ("correzioni del giro 4"). Tutto giusto.
- **Commenti di `costruisci.sh` e `traccia.sh`**: solo righe `#` cambiate. Le varianti nuove del commento
  (`{rtl,gus,sottile,istr}-traccia`) sono accettate dal `case` (r. 28-43) e sono quelle che lancia `traccia.sh` r. 13.
- **Segreti nel diff**: ricerca di chiavi e token, niente.

## Rilievi

### 1. BASSO: la frase "l'impronta copre i bit che il banco legge" resta in due punti di `RISULTATI.md`

**Cosa c'è scritto:**
- `lab/rtl-fpga/g0-u0/RISULTATI.md` r. 173-174: "**Traccia completa** (…): l'impronta di sopra copre i bit che il
  banco legge."
- r. 207: "La prova seria del guscio resta quella di G0 (impronta di ogni bit letto, a ogni ciclo)."

La nota del giro 5 (r. 304-306) dice: "'l'impronta copre tutti i bit che il banco legge' era falso per `mem_instr` …
Frase corretta qui". Corretta in cima (r. 14-16), ma non in questi due punti.

**Perché è falsa:** per lo stesso file (r. 74) `mem_instr` è una delle "6 uscite che il banco legge", e il monitor UVM
la legge a ogni accesso (`pico_pkg.sv` r. 129). L'impronta non la mescola (r. 116, 126).

**Prova con una corsa** (copia del codice in `/tmp/rev6/code`, una sola riga cambiata in `guscio_pico.cpp` r. 97:
`if (u.valid) v.instr ^= 1;`, cioè `mem_instr` sbagliato in **tutti** i cicli con richiesta, quelli che il monitor
legge; costruito con `costruisci.sh … istr-uvm17 istr-traccia`, `Vtb.mk` con `GUSCIO_ISTR`):

```
uscita UVM17: 0
[G0] cicli 621533, accessi 153693, scritture 11075, testo "ok\n", fine 3331305460, impronta 68aff4b0567ced7e
UVM_ERROR :    0
uscita traccia: 0
G0 base: OK
G0 traccia: tutto 520f5ae30a1ee389          (chip: 05a0b1b32028b015)
```

Un guscio che sbaglia un bit letto dal banco in 153.693 accessi passa il banco UVM con l'impronta del chip. È lo stesso
risultato del revisore esterno del giro 5, rifatto da me.

**Perché BASSO:** la conclusione non cambia. La traccia completa prende questo guscio (`520f…` ≠ `05a0…`), e r. 14-16
dice già la cosa giusta. Sbagliate sono solo due descrizioni, e la nota che dice "corretta".

**Correzione proposta:** r. 174: "l'impronta di sopra copre i bit che il banco usa per rispondere (non `mem_instr`)";
r. 207: "(impronta dei bit usati dal banco e traccia completa delle 6 uscite, a ogni ciclo)".

## Note che non conto come rilievi

- `rifai.sh` r. 33 stampa ancora "(chip e guscio uguali, sottile fermato)" senza `istr` (già nota del giro 5). Solo una
  stampa.
- `risultati/u0_rotti.txt` è scritto a mano dalla quinta corsa: un `rifai.sh` nuovo non lo rifà (`esegui_u0.sh` non
  salva la riga `%Error`). La nota del giro 5 dice da dove viene, quindi non è falso. Consiglio: farlo scrivere da
  `esegui_u0.sh`.
- r. 33-36: "Un banco UVM … dà lo stesso comportamento … bit per bit … (traccia completa, `traccia.sh`)". La traccia la
  fa `tb_traccia.sv`, che non è il banco UVM. Il chip è deterministico e i due banchi danno gli stessi ingressi (stessi
  cicli, accessi e impronta), quindi è una deduzione ragionevole, ma non l'ho potuta dimostrare falsa: non lo conto.

## Specialisti (`--all-specialists`, fatti da me uno per uno)

| Specialista | Esito |
|---|---|
| testing | NO FINDINGS. Nessun test cambiato; i controlli di `traccia.sh` provati con 2 corse (uscita 0 e 1) |
| security | NO FINDINGS. Diff di testo e commenti, nessun segreto; `u0_rotti.txt` contiene solo un percorso locale |
| performance | NO FINDINGS. Nessun codice che misura è cambiato |
| api-contract | NO FINDINGS. Uscite di `traccia.sh` e `costruisci.sh` invariate (righe di codice identiche) |
| data-migration, state-machines, design | non si applicano: NO FINDINGS |
| cross-cutting | rilievo 1 (frase corretta in un punto, rimasta in altri due) |
| maintainability (solo consiglio) | nota su `u0_rotti.txt` scritto a mano |
| simplification (solo consiglio) | NO FINDINGS |

**Audit dei casi limite** (come "defensive-security and chaos engineer", in linea, senza voce esterna): un cambio di
commento in SystemVerilog può rompere la compilazione (per esempio un `//` dentro una stringa o un `*/`): il codice
senza commenti è identico e la variante con il file nuovo compila e gira. Nei `.sh` cambiano solo righe `#`. I due file
nuovi in `risultati/` non sono letti da nessuno script (`grep -rn "u0_rotti\|verilator_tag"` trova solo
`RISULTATI.md`), quindi non cambiano nessun controllo. Nessun rilievo nuovo.

## Conteggi

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 1 (r. 174 e r. 207: "impronta dei bit letti", `mem_instr` resta fuori) |

Esito: **PULITO**.

## Cosa non ho verificato

- L'orario 17:19 di `verilator_tag.txt`: ho rifatto la ricerca alle 17:23 con lo stesso risultato.
- Che la cartella della corsa fermata dal disco pieno sia stata cancellata: nessun file lo dice né lo smentisce; la
  frase lo scrive come non verificabile.
