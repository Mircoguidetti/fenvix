# Revisione gstack `review` (full review, `--all-specialists`) di U5 proposta 2, i tre banchi UVM: giro 5 (22/12/2026)

## Bersaglio

- `git diff 70d2f967 0e2a96f1 -- lab/rtl-fpga/g0-u0/u5`: le correzioni dei rilievi medi e bassi del giro 4. Sono 5 file,
  44 righe aggiunte e 10 tolte: `banchi/RISULTATI.md` e i 4 moduli piccoli nuovi `banchi/prove-d6/filo.v`, `sotto.v`,
  `v95.v` e `v01.v`. `HEAD` è 0e2a96f1. Fra 0e2a96f1 e l'albero di lavoro `u5/` e `n5-clock/` non cambiano
  (`git diff --stat` e `git status`: niente).
- Ho letto per intero `RISULTATI.md` e i rapporti del giro 4 (`39-` e `40-`).
- Ho confrontato con `/home/claude/agw/u5r` (`mmu_unico.v`, `regfile-reset/`, `regfile/`), `/home/claude/agw/d6`,
  `rev-u5-gstack4/` e `rev-u5-est4/`, solo leggendo. Con `n5-clock/fnxir2/converti2.py` e `forme_negedge.py`.
- Le mie prove sono in `/home/claude/agw/rev-u5-gstack5/` (`d6/` e `conta/`). Non ho rifatto la conversione intera
  della MMU.

## Domande

1. Ogni rilievo del giro 4 è corretto con un testo vero?
2. Le affermazioni nuove sono vere?
3. Ci sono errori nuovi?

## Esito: PULITO

| Voto | Rilievi |
| --- | --- |
| CRITICO | 0 |
| ALTO | 0 |
| MEDIO | 0 |
| BASSO | 3 |

Formato gstack: `Pre-Landing Review: 3 issues (0 critical, 3 informational)`. I tre rilievi riguardano il testo e
quanto si possono rifare le prove. Nessuno cambia un numero o una conclusione. Non c'è nessun CRITICAL, quindi
`gstack-review-precision gate` non serviva.

## Rilievi (tutti provati)

### R1 (BASSO): "136 (non 137: `grep` contava 6 righe di commento)": il conto non torna, e i blocchi `always` sono 162

Dove: `RISULTATI.md` r. 139-140: "Nella MMU i blocchi `always` sono 136 (non 137: `grep` contava 6 righe di
commento); 131 hanno il clock da `gated_clk_cell`, 5 da una porta".

Il numero 136 è giusto, ma la spiegazione è sbagliata. Prova su `u5r/mmu_unico.v`:

- `grep -c "always @(posedge"` dà 137, e 6 di queste righe sono commenti (r. 711, 5772, 7208, 7216, 7224, 13759).
  Quindi 137 − 6 = **131**, non 136.
- Gli altri 5 blocchi sono scritti `always@(posedge`, senza spazio, e `grep` non li conta: r. 820 e 956 (`CLK`, i due
  `ct_f_spsram_*`) e r. 13036, 13060, 13070 (`tlboper_clk`). Il rapporto `39-` ne nominava solo due.
- Conto giusto: `grep -nE "always\s*@\s*\(\s*posedge" | grep -v "//"` dà **136** (142 righe, meno 6 commenti).
- Inoltre "i blocchi `always`" sono 162 (`grep -cE "^\s*always\b"`). I 136 sono quelli con un fronte (`posedge`); gli
  altri 26 sono `always @(` combinatori.

Perché è BASSO: 136, 131 e 5 sono giusti e la strada non cambia. È sbagliata solo la spiegazione fra parentesi.

Correzione proposta: "Nella MMU i blocchi `always` con fronte sono 136 (`grep "always @(posedge"` ne dava 137: 6 sono
commenti e 5 sono scritti `always@(` senza spazio)".

### R2 (BASSO): la sezione in cima "Cosa ha verificato / cosa NON ha verificato" non parla delle cose nuove

Dove: `RISULTATI.md` r. 10-29.

La regola del progetto (CLAUDE.md) vuole che la sezione in cima copra quello che il file afferma. Il giro 4 ha aggiunto
cose misurate e cose non provate:

- misurate: i 4 moduli di `prove-d6/`;
- misurata solo dal revisore esterno, una volta: la conversione con la prima riscrittura;
- non provate: la seconda riscrittura (`output reg`), i 5 test in Verilator con le riscritture, e dove si ferma dopo
  la conversione.

Nella sezione in cima non c'è niente di tutto questo: `sed -n 10,29p RISULTATI.md | grep -cE "D6|prove-d6|riscritt|dutlb|gated"`
dà 0. Il testo sotto (r. 141-149) però lo dice in modo giusto ("MISURATO da lui", "non provato").

Perché è BASSO: nessun numero è sbagliato, e il testo sotto avverte già. Chi legge solo la sezione in cima però non lo
vede.

Correzione proposta: aggiungere in "Verificato" i moduli di `prove-d6/` con il convertitore, e in "NON verificato" la
conversione della MMU con le due riscritture (la prima l'ha fatta solo il revisore esterno, una volta; la seconda non è
stata fatta) e i 5 test con il chip riscritto.

### R3 (BASSO): `prove-d6/` non ha né il comando né le uscite, e con il top più ovvio `sotto.v` non si rifà

Dove: `RISULTATI.md` r. 138 ("moduli in `prove-d6/` `filo.v` e `sotto.v`") e r. 146; la cartella `prove-d6/` ha solo
i 4 file `.v`.

Il testo non dice con quale comando e con quale top si rifà la prova. In `sotto.v` il modulo che passa è `cima`, non
`sotto`. Prova (`rev-u5-gstack5/d6/`):

- `converti2.py verilog sotto.v --top sotto --clock clk=2` dà uscita 2:
  "ERRORE: --clock clk: non è un ingresso di clock del modulo (clock: ['c'])";
- con `--top cima` dà uscita 0 ("cima: 7 operazioni, 2 registri").

Non ci sono log salvati: il giro 4 l'aveva già scritto fra gli aperti ("conviene salvare l'uscita insieme alla prova").
Manca anche il percorso della conversione del revisore esterno (`rev-u5-est4/conv-mmu-clk.log`, con il suo
`riscrivi.py`). Il testo la cita come misura (159,1 s, 4.524 MiB) senza dire dove si trova.

Perché è BASSO: i risultati sono veri (li ho rifatti tutti, sotto), ma per rifarli bisogna indovinare il top.

Correzione proposta: in `prove-d6/` un file con i 4 comandi
(`converti2.py verilog FILE --top MODULO --clock clk=2 -o OUT`, con top `filo`, `cima`, `v95` e `v01`) e le 4 uscite
salvate; in `RISULTATI.md` il percorso del log del revisore esterno.

## Corretti (rilievi del giro 4, controllati con la prova)

- **Esterno R1 (MEDIO), "due cose" → la terza correzione per l'uscita su due righe: corretto.** R. 130-133 ora dice
  "almeno tre cose", e r. 141-149 descrive la prova del revisore e la causa. Ho controllato ogni pezzo:
  - `rev-u5-est4/conv-mmu-clk.log`: "ERRORE: registro x_ct_mmu_dutlb/x_ct_mmu_dutlb_read0/dutlb_plru_read_hit_x: ...
    (D6 ...)" e "MEMORIA: uscita 2, 159.1 s, massimo RSS 4524 MiB". Corrisponde a r. 141-143.
  - "ha già clock e reset su porte": in `mmu_unico.v`, nel modulo `ct_mmu_dutlb_read`, c'è `input dplru_clk;`, e il
    blocco è `always @(posedge dplru_clk or negedge cpurst_b)`, con `cpurst_b` anch'esso `input`. Il mio conteggio
    mette `ct_mmu_dutlb_read`/`dplru_clk` fra i 5 blocchi con il clock da una porta.
  - "`output [15:0] x;` e poi `reg [15:0] x;`": `mmu_unico.v` r. 3521 `output  [15:0]  dutlb_plru_read_hit_x;` e
    r. 3541 `reg     [15:0]  dutlb_plru_read_hit_x;`. (Il rapporto `40-` scriveva 3522/3542. `RISULTATI.md` non cita
    i numeri di riga, quindi non c'è niente da correggere.)
  - "Verilator dà al blocco una riga e il MLIR un'altra": l'ho provato su `v95.v` (`conta/pos.py`).
    `forme_negedge.forme_negedge(['v95.v'], 'v95')` dà la posizione `('v95.v', 3, 10)`, cioè la riga di `output q;`.
    `circt-verilog --mlir-print-debuginfo` mette invece `loc("v95.v":4:7)`, la riga di `reg q;`. Per `v01.v`
    Verilator dà `('v01.v', 1, 56)`.
  - "`converti2.py` cerca il blocco per posizione (r. 233-234)": vero. Al commit 0e2a96f1, r. 233 è
    `blocchi = self.forme_negedge.get(_posizione(op.loc))` e r. 234 è `if not blocchi:`, seguita da `return False`.
    Poi r. 304 dà l'errore D6.
  - "le due forme dichiarano la stessa porta", cioè la seconda riscrittura funziona: l'ho provato anche nella forma
    che serve davvero alla MMU, che ha le porte dichiarate dentro il modulo (stile non-ANSI) e non nell'intestazione
    come `v01.v`. `v95b.v` (`output reg q;` dentro il modulo) e `v95c.v` (`output reg [15:0] q;`, come nella MMU)
    passano tutti e due: uscita 0, 7 e 8 operazioni.
- **gstack R1 (BASSO), 136 blocchi e 131 con `gated_clk_cell`: corretto nei numeri.** Li ho ricontati con un mio
  script (`conta/clock.py`: toglie i commenti, legge per ogni modulo le porte `input` e le uscite `clk_out` delle
  istanze di `gated_clk_cell`). Risultato: `{'porta': 5, 'gcc': 131} 136`. I 5 sono `fpga_ram` `PortAClk`,
  `ct_f_spsram_256x196` `CLK`, `ct_f_spsram_256x84` `CLK` e `ct_mmu_dutlb_read` `dplru_clk` e `dutlb_clk`. Ci sono 20
  istanze di `gated_clk_cell`. La spiegazione fra parentesi invece è sbagliata (R1 qui sopra).
- **gstack R2 ed esterno R2 (BASSO), `prova_regfile_reset.sh` girato due volte: corretto** (r. 18-21). Prove:
  - `rfreset.log` è delle 08:47:19 e `rfreset2.log` delle 09:07:23;
  - il chip rotto è costruito una volta sola (`rotto/.obj_dir/Vtb_top`, 08:45:17). Torna con lo script: r. 18
    ricostruisce solo se l'eseguibile manca;
  - "600 log su 600 uguali byte per byte": l'ho rifatto con `cmp` su ogni file di `rev-u5-gstack4/ripristino/`
    contro `u5r/regfile-reset/`: 600 confrontati, 0 diversi (300 `giusto-rand` e 300 `giusto-senza`);
  - `git status` in `u5r/regfile` è pulito.
- **gstack R3 (BASSO), il "Risultato in breve": corretto** (r. 46-49). Ora nomina le due regole volute e i due casi D6
  della MMU, e dice "servono più correzioni ... oppure una copia del chip riscritta da noi". È coerente con i punti 1
  e 2.
- **Tabella "Revisioni", riga 4:** i conteggi tornano con i rapporti. gstack: PULITO 0/0/0/3 (`39-`). Esterno:
  PULITO 0/0/1/1 (`40-`).

## Confermati (affermazioni nuove, con la prova)

Ho copiato i 4 file del repository in `rev-u5-gstack5/d6/` (copie vere, non collegamenti). Comando:
`converti2.py verilog FILE --top MODULO --clock clk=2 -o OUT`, con `source ambiente.sh` e il `venv`.

| File | Top | Uscita | Messaggio |
| --- | --- | --- | --- |
| `filo.v` | `filo` | 2 | "ERRORE: registro q: reset attivo basso non scritto come `negedge porta` ... (D6 ...)" |
| `sotto.v` | `cima` | 0 | "cima: 7 operazioni, 2 registri, 0 memorie, 2 ingressi, 1 uscite" |
| `v95.v` | `v95` | 2 | lo stesso errore D6 di `filo.v` |
| `v01.v` | `v01` | 0 | "v01: 7 operazioni, 2 registri, 0 memorie, 2 ingressi, 1 uscite" |

- `filo.v` e `sotto.v` sono uguali byte per byte a quelli di `/home/claude/agw/d6` (`cmp`). Il mio `cima.fnx2` è
  uguale a `/home/claude/agw/d6/cima.fnx2`.
- Segreti: nel diff non ci sono chiavi né token
  (`grep -iE "token|secret|api[_-]?key|password|ghp_|sk-|PRIVATE KEY"`: niente).
- Controllo di lato: nelle altre parti di `u5/` e del piano non c'è più "due cose", "135" o "una correzione" riferiti
  a U5. `RICOGNIZIONE.md` r. 56 ("si ferma perché il fronte del blocco è un filo") è fuori dal diff ed è ancora vero.

## Aperti

- Dopo le due riscritture non si sa dove si ferma la conversione della MMU, e i 5 test con il chip riscritto non sono
  stati fatti. Il testo lo dice già ("non provato").
- I 72 s della prima costruzione del regfile restano senza log, come già scritto.

## Risposte brevi

1. Sì. I rilievi del giro 4 (esterno R1 MEDIO, R2 BASSO; gstack R1, R2, R3 BASSI) sono corretti con testi veri.
   Resta solo la spiegazione fra parentesi del 136 (R1).
2. Sì, tutte:
   - `filo.v` e `v95.v` si fermano su D6;
   - `sotto.v` (top `cima`) e `v01.v` passano;
   - i blocchi sono 136, 131 con il clock da `gated_clk_cell` e 5 da una porta;
   - r. 233-234 di `converti2.py` cercano il blocco per posizione;
   - le due posizioni sono diverse (riga 3 per Verilator, riga 4 per il MLIR);
   - la riscrittura `output reg` passa anche nella forma della MMU (`v95c.v`).
3. Solo tre errori piccoli: la spiegazione del 136 (R1), la sezione in cima (R2), comando e uscite di `prove-d6/`
   (R3). Tutti BASSI.

## Come ho seguito la skill

- **Letti:** `review/SKILL.md`, `sections/preamble.md`, `sections/full-workflow.md`, `sections/review-army.md` (le
  regole su `--all-specialists`) e la lista attiva stampata da `gstack-review-precision select --markers`.
- **Eseguiti:**
  - `gstack-skill-start`: `SESSION_KIND: interactive`, `TELEMETRY: off`. Non ho fatto la domanda sulla telemetria:
    sono un sotto-agente e non posso chiedere, e non ho cambiato la configurazione.
  - `gstack-review-log --start`, per review e per edge-case.
  - `gstack-review-precision select --diff-base 70d2f967 --all-specialists --markers`: "Dispatching 10 specialists:
    security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
    simplification, cross-cutting.", `REVIEW_MODE: multi-agent`.
  - `gstack-contributor-mode detect`: spento.
  - `gstack-gate-diff 70d2f967`: `GATE_SUMMARY: listed=9 eligible=5 inspected=5 unread=0 tagged={}`. Le 5 parti
    sono tutte di `lab/rtl-fpga/fase3/` (altro lavoro nell'albero di lavoro), nessuna di `u5/`. Per il bersaglio:
    `Gate edits: none (nessuna parte di test o di soglia in u5/; i 4 .v sono prove nuove, non tolgono niente)`.
  - `gstack-banned-terms`: nessuna lista.
  - `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE` (la base non è su `origin`).
  - `gstack-learnings-search`: 1 voce, su `g1-g2`, che non c'entra.
  - `gstack-codex-probe preflight --native-review`: `CODEX_MODE: not_installed`.
    `gstack-outside-voice runners`: tutti e tre `UNAVAILABLE`. Quindi la voce esterna di gstack
    (`--pass edge-case`) non è partita: è copertura che manca. Il revisore esterno lo lancia chi mi ha chiamato.
  - `gstack-review-log --finish` per i due record.
- **Base:** gli strumenti di gstack confrontano con l'albero di lavoro, quindi vedono anche altre cartelle (37 file).
  Ho guardato solo `u5/`.
- **Specialisti:** in questa sessione non ho lo strumento per lanciare altri agenti, quindi i 10 specialisti e l'audit
  dei casi limite (come difensore e "chaos engineer") li ho applicati io:
  - testing: i 4 moduli rifatti; due moduli in più (`v95b.v`, `v95c.v`) per la forma della MMU; il conteggio dei
    blocchi rifatto con un mio script;
  - cross-cutting: R1, R2, controllo di lato in `u5/` e nel piano;
  - casi limite: top sbagliato su `sotto.v` (R3), spaziature diverse di `always@(` (R1);
  - security: nessun rilievo;
  - maintainability e simplification: niente;
  - performance, data-migration, api-contract, design, state-machines: non riguardano questi file.
- Nessun file del repository cambiato tranne questo rapporto. Nessun commit, nessun push. Le cartelle `u5b` e `u5r`
  sono state solo lette.
