# G0 e U0: revisione gstack `review`, giro 3 (21/12/2026)

**Bersaglio:** commit `7358a16a` del ramo `claude/agenti`, cartella `lab/rtl-fpga/g0-u0/`, con più attenzione alle
correzioni del giro 2 (`git diff 6724e0e4 7358a16a -- lab/rtl-fpga/g0-u0`: 10 file, +193 −32). Fra `7358a16a` e
`HEAD` (`09eae6da`) la cartella non cambia (`git diff --stat 7358a16a HEAD -- lab/rtl-fpga/g0-u0` vuoto).
Contesto letto: `docs/rtl-fpga/PIANO-v4.md` r. 453-475, `lab/rtl-fpga/testbench-clienti/velocita.py`, i due rapporti
del giro 2 (`03-review-giro2.md`, `04-revisore-esterno-giro2.md`). Corsa usata: `/home/claude/g0u0-giro3` e
`/home/claude/g0u0-giro3.log` (solo lette).

## Esito: PULITO

**0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.** Nessun numero pubblicato e nessuna conclusione cambiano. Ho ricontrollato
ogni numero toccato dal diff con un programma mio, scritto da zero (`/tmp/rev-g0u0-g3/conti.awk`).

- I rilievi del giro 2 erano **giusti**: li ho riprodotti sul codice vecchio (sotto).
- Quattro correzioni su cinque funzionano.
- Una correzione funziona a metà (rilievo 1, MEDIO): il confronto delle liste di U0 con l'esempio originale non ferma
  `rifai.sh`.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md`, modalità full con `--all-specialists`. Ho letto
`sections/preamble.md`, `full-workflow.md`, `plan-completion.md`, `review-army.md`, `edge-case-audit.md`,
`checklist.md`, `references/blocker-gate.md`, `secondary-flows.md` e `specialist-dispatch.md`, poi le liste degli
specialisti.

- **Binari di gstack usati davvero:**
  - `gstack-skill-start`: `SKILL_START_PROTO: 1`;
  - `gstack-review-log --start review` ed `--start edge-case-audit`, poi `--finish` per tutti e due;
  - `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, 10 specialisti,
    checklist attiva di 12 voci;
  - `gstack-gate-diff 6724e0e4`: `listed=27 eligible=27 inspected=17 unread=10`;
  - `gstack-banned-terms` (`none`) e `gstack-specialist-stats` (0 revisioni);
  - `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`;
  - `gstack-review-precision gate` sui rilievi: c'era un CRITICAL nella scala di gstack.
- **Fatto a mano, al posto dei binari:**
  - Base del diff: `6724e0e4`, come chiesto. Il commit è già sul ramo e non c'è una PR. Gli strumenti di gstack
    contano tutto il repo (19.618 righe, anche `fase3/`, `fase3a/` e `idee-fable/`). Io ho guardato solo la cartella
    del bersaglio.
  - Niente sotto-agenti: in questa sessione non c'è lo strumento Agent. Ho fatto io i 10 specialisti e l'audit dei
    casi limite, uno dopo l'altro (tabella in fondo).
  - Voce esterna del passo 4.8: non c'è (`not_installed`).
  - `gstack-approval-classes`: non ha controllato niente (`APPROVAL_SOURCE_UNAVAILABLE`).
  - Piano: nessun piano legato al ramo. Ho preso come "cosa doveva fare il diff" la lista "Correzioni del giro 2" di
    `RISULTATI.md` e i rilievi dei due rapporti del giro 2. Li ho controllati uno per uno.
  - QA del passo 4.7: prove a riga di comando, tutte in `/tmp/rev-g0u0-g3`, un processo pesante alla volta.
- **Gate integrity:**
  - Le 27 parti segnate da `gstack-gate-diff` sono tutte fuori dal bersaglio (`grep -c g0-u0` sul file dell'elenco
    → `0`).
  - Nel bersaglio ho letto a mano ogni controllo cambiato:
    - `prove_rotte.sh` r. 21: più stretto (ora c'è anche "NON VALIDA");
    - `analisi.awk` r. 18-19: più stretto (si ferma se manca una variante);
    - `rifai.sh` r. 42-46: controllo nuovo, che funziona a metà (rilievo 1).
  - Nessun controllo è allentato. **Gate edits: none** (nessun allentamento; il controllo nuovo a metà è il rilievo 1).
- **Scala dei voti:** gstack ha solo CRITICAL e INFORMATIONAL. Nella sua scala, ogni difetto provato di un controllo è
  CRITICAL, e infatti `gstack-review-precision gate` tiene il rilievo 1 come `[CRITICAL] (10/10)`. Nella scala chiesta
  qui gli do MEDIO, per due motivi provati: (a) la metà che controlla il guscio (`rtl` contro `gus`) funziona; (b) le
  liste della corsa di oggi sono uguali davvero, quindi nessun risultato pubblicato è sbagliato.
- **Dove ho lavorato:** solo `/tmp/rev-g0u0-g3`. `/home/claude/g0u0*` e il repo li ho solo letti. Ho scritto solo
  questo file. `git status` è pulito, a parte questo file.

## I rilievi del giro 2 erano giusti? (sì, tutti quelli che ho riprovato)

| Rilievo del giro 2 | Prova mia sul codice di `6724e0e4` | Correzione in `7358a16a` |
|---|---|---|
| gstack 1, esterno B2: `prove_rotte.sh` accetta una corsa mai partita | `bash vecchio_prove_rotte.sh pr1 non-esiste` → "fallisce come deve (uscita 127)", **uscita 0** | funziona: `non-esiste` → "NON VALIDA", uscita 1. Un guscio buono dato come rotto → "NON VALIDA", uscita 1. `sottile-base` senza `pico.fnxm` → "NON VALIDA", uscita 1 (prima passava) |
| esterno B5: `analisi.awk` non si ferma se manca una variante | senza `gus-uvm20`: `B -37.435 us, quota -53.1%`, **uscita 0** | funziona: "manca la variante gus-uvm20", uscita 1; senza `gus-base`: uscita 1 |
| gstack 2, esterno B4: liste di U0 non controllate e non nel repo | `risultati/u0.txt` ha solo i conteggi | a metà: rilievo 1 qui sotto. `risultati/u0_liste.txt` è uguale a `liste-orig-17/20.txt` della corsa di oggi (`diff` vuoto) |
| esterno B3: "confronti uguali" conta anche quelli diversi | `est/ex/sig_scoreboard.svh` r. 24-33: il `uvm_info "are the same"` viene dopo `assert ... else`, quindi si stampa sempre | non corretto, con il motivo scritto (r. 255-256). Il motivo regge: `UVM_ERROR 0` è controllato (`rifai.sh` r. 38) |
| gstack 3: conti senza programma | — | quasi tutto: ora li stampa `analisi.py`, ma solo in un modo (rilievo 3) |
| gstack 4: citazione di `REGISTRO-GSTACK.md` | `git show 7358a16a:docs/rtl-fpga/REGISTRO-GSTACK.md`, r. 34 = voce 21 "regola "molto prima" scattata" | funziona |
| esterno B1: modi mischiati | il mio `conti.awk` su `risultati/misure.csv`: `misto 2.007-2.519` | funziona: "2,01-2,52" (r. 120), uguale ad `analisi.txt` |

Altre prove sul diff:
- `analisi.py` e `analisi.awk` rilanciati su `risultati/misure.csv` danno file identici ad `analisi.txt` e
  `analisi_awk.txt` (`diff` vuoto). Rilanciati su `/home/claude/g0u0-giro3/misure.csv`, danno la parte di
  `risultati/rifai.txt` riga per riga.
- `risultati/rifai.txt` è uguale a `/home/claude/g0u0-giro3.log`, a parte le righe "costruito" e la riga `FINE`.
- `storico/rifai-6724e0e4.txt` è uguale al `rifai.txt` del commit `6724e0e4` (`git show`, `diff` vuoto).
- I numeri nuovi della relazione, rifatti col mio `conti.awk`, sono tutti uguali:
  - scarti 1,20-5,71%, 59,26 volte;
  - B 9,015-12,577, velocità 2,028-2,598, perdita 13,4-32,4%;
  - 2,144-2,991 e 8,577-11,966 volte;
  - 16,35 µs → 2,374;
  - 2,577 e 2,501;
  - modi mischiati 2,007-2,519;
  - modo 2 − modo 1 = 1,426 e 1,265 ("1,3-1,4").
- Le formule sono quelle di `velocita.py` r. 22-27 (`rel(1, banco, rt)`, banco per la quota s = s/(1−s)·T_VER).

## Rilievi

### 1. MEDIO: `rifai.sh` non si ferma se le liste di U0 dell'esempio originale e del registro in Verilator sono diverse

**Codice:** `lab/rtl-fpga/g0-u0/rifai.sh` r. 44, con `set -euo pipefail` (r. 6):
```
  cmp "$LAV/liste-orig-$u.txt" "$LAV/liste-rtl-$u.txt" && cmp "$LAV/liste-rtl-$u.txt" "$LAV/liste-gus-$u.txt"
```
In bash, `set -e` non ferma lo script se fallisce un comando di una lista `&&` che non è l'ultimo. Quindi, se il
primo `cmp` (orig contro rtl) trova una differenza, lo script non si ferma, salta il secondo `cmp` e va avanti.
La riga r. 45 scrive poi "liste uguali fra orig, rtl e gus".

**Prova (eseguita):** ho copiato le r. 42-46 di `rifai.sh`, con `set -euo pipefail`, in
`/tmp/rev-g0u0-g3/pezzo_rifai.sh`. L'ho lanciato sui registri veri di `/home/claude/g0u0-giro3`, togliendo una riga
"Sent length" da `corsa-u0-orig-17.log` (una transazione in meno nell'esempio originale):
```
/tmp/rev-g0u0-g3/lista/liste-orig-17.txt /tmp/rev-g0u0-g3/lista/liste-rtl-17.txt differ: char 14, line 1
UVM 17: liste uguali fra orig, rtl e gus (9 confronti)
UVM 20: liste uguali fra orig, rtl e gus (10 confronti)
ARRIVATO_IN_FONDO
uscita 0
```
`liste-orig-17.txt` ha 8 righe, `rtl` e `gus` 9. Controprova: se tolgo la riga da `gus-17` invece, lo script si ferma
con uscita 1. Quindi la metà rtl-contro-gus funziona.

**Cosa non torna:** `RISULTATI.md` r. 190-192 dice che "`rifai.sh` confronta anche le liste dei confronti, una per
una, fra esempio originale, registro in Verilator e registro dietro il guscio". La riga "Correzioni del giro 2" dice
"Ora `rifai.sh` confronta le liste". Il confronto con l'esempio originale c'è, ma non ferma niente. Il caso che non
viene preso è proprio quello di r. 189-190: una transazione persa da tutti e due i monitor in `rtl` e in `gus`, per
esempio per un errore futuro in `u0/tb_reg.sv`. In quel caso `rifai.sh` scriverebbe "liste uguali" e finirebbe con 0.

**Perché MEDIO e non di più:** nella corsa di oggi le liste sono uguali davvero. Ho rilanciato `cmp` sui file
`liste-*.txt` di `/home/claude/g0u0-giro3`: "UVM 17 uguali", "UVM 20 uguali". Il confronto del guscio (rtl contro
gus) ferma lo script. Nessun numero e nessun esito pubblicato cambia.

**Ricerca dei casi simili** (`grep -n "&&"` su tutti gli `.sh` della cartella): l'unico altro `&&` dopo `set -e`, a
metà script, è `rifai.sh` r. 9 (`[ -e "$LAV" ] && { ...; exit 2; }`), che è voluto. La r. 57
(`[ "$n" = 0 ] && [ "$neg" -gt 0 ]`) è l'ultima riga, quindi decide l'uscita: provato con `n=1` → uscita 1.

**Correzione proposta:** due righe separate (`cmp A B` e poi `cmp B C`), oppure `cmp A B || exit 1`.

### 2. BASSO: la forchetta di B della quarta corsa mischia medie e mediane, e r. 19 conta ancora tre corse

**Cosa:** `RISULTATI.md` r. 123-125: "Quattro corse complete ... 8,78-13,10 µs (`rifai.sh` con le correzioni del giro
2, `risultati/rifai.txt` ...)".

**Prova:** in `risultati/rifai.txt`:
- con le medie (Python), B va da 8,781 (uvm17 modo 1) a 12,907 µs (uvm20 modo 2). La riga di `analisi.py` lo dice:
  "B da 8.78 a 12.91 us";
- 13,10 è la **mediana** di awk (`uvm20 modo 2: B 13.103 us`).

Le altre tre forchette della stessa frase sono tutte medie di Python:
- 8,988-12,397 (`storico/analisi-prima-corsa.txt`);
- 9,072-12,629 (`storico/rifai-ae5fe100.txt`);
- 9,015-12,577 (`analisi.txt`).

Il numero giusto, con lo stesso metodo, è **8,78-12,91**. Poi la r. 19 dice ancora "tre corse complete in tre cartelle
diverse danno 8,99-12,63 µs". Era giusto per tre corse. Con la quarta il minimo scende a 8,78.

Infine la r. 40 dice "tutti i conti di questo file escono da `analisi.py`". Non è vero per tre numeri. Nessun
programma stampa "1,3-1,4 µs" (r. 118: lo rifà il mio `conti.awk`, 1,426 e 1,265), "0,17 µs" (r. 109: 12,749 −
12,577, da due file diversi) e il "13,10" di r. 124. Tutti e tre i numeri sono giusti, tranne il 13,10.

**Perché è BASSO:** la forchetta di velocità della stessa frase (2,03-2,61) è giusta. Le tabelle e la risposta in
breve usano la corsa di `6724e0e4` e non cambiano.

**Correzione proposta:** "8,78-12,91" a r. 124; a r. 19 "quattro corse ... 8,78-12,91"; a r. 40 "quasi tutti",
oppure aggiungere ad `analisi.py` la differenza fra modo 2 e modo 1.

### 3. BASSO: i conti nuovi di `analisi.py` non sono rifatti in un secondo modo

**Regola:** CLAUDE.md, "Calcoli e mercato": "Ogni calcolo: ... fatto da un programma salvato con i dati, rifatto in
un secondo modo indipendente."

**Prova:** la parte nuova "altri conti della relazione" (`analisi.py` r. 52-74) non c'è in `analisi.awk`. Il diff di
`analisi.awk` aggiunge solo il controllo delle varianti (r. 18-19), e `grep -c "scarto\|perdita\|quota 20\|misto"
analisi.awk` → 0. Eppure la docstring di `analisi.py` r. 14 dice ancora "Rifatto in analisi.awk (secondo modo ...)".
La proposta del giro 2 (rilievo 3) chiedeva di aggiungerli "ad `analisi.py` e ad `analisi.awk`".

**Perché è BASSO:** li ho rifatti io con un programma diverso (`/tmp/rev-g0u0-g3/conti.awk`) e sono tutti uguali
(sopra).

**Correzione proposta:** le stesse righe in `analisi.awk`, con le mediane, come gli altri conti.

## Specialisti (`--all-specialists`, fatti da me uno per uno)

| Specialista | Esito |
|---|---|
| testing | rilievo 1. Il ramo nuovo "NON VALIDA" di `prove_rotte.sh` l'ho provato con 3 casi (variante che non c'è, guscio buono, `pico.fnxm` mancante): uscita 1 in tutti. Nella corsa di oggi i 6 gusci rotti veri danno ancora "fallisce come deve" (`g0u0-giro3.log`) |
| security | NO FINDINGS. Nessun ingresso non fidato: cartelle e varianti le dà chi lancia gli script; nessun `eval`, nessun `shell=True` |
| performance | NO FINDINGS. Nota sui numeri: nella quarta corsa G = 0,70 µs (Python) e 0,35 µs (awk), e lo scarto di `rtl-uvm20` è 6,0%, più del "5,7%" di r. 106. Quella frase però parla delle tabelle (corsa `6724e0e4`), dove 5,71% è giusto |
| api-contract | NO FINDINGS. Le uscite di `prove_rotte.sh` (0 o 1) e di `analisi.awk` (1 su errore) sono quelle che `rifai.sh` si aspetta con `set -e`. Il commento in testa a `prove_rotte.sh` (r. 2-4) non parla ancora di "NON VALIDA": è solo un commento, non un rilievo |
| state-machines, data-migration, design | non si applicano: NO FINDINGS |
| maintainability (solo consiglio) | `risultati/u0_liste.txt` non lo scrive nessuno script (`grep -rn u0_liste` sugli script → niente). È copiato a mano dai `liste-orig-*.txt`, ed è uguale (`diff` vuoto) |
| simplification (solo consiglio) | NO FINDINGS |
| cross-cutting | rilievi 2 e 3 |

**Audit dei casi limite** (fatto qui, senza voce esterna, come "defensive-security and chaos engineer"):
- lista di orig con una transazione in meno: non presa (rilievo 1);
- lista di gus con una transazione in meno: presa, uscita 1;
- `prove_rotte.sh` con una variante che non c'è, con il guscio buono, o senza `pico.fnxm`: "NON VALIDA", uscita 1;
- `analisi.awk` senza una variante: uscita 1; `analisi.py`: uscita 1;
- nessuna lista nel registro (un `UVM_ERROR` "Received is not equal sent"): `grep` esce con 1 e `set -e` ferma
  lo script. Prima ancora lo ferma la r. 38 (`UVM_ERROR 0`).

## Cosa non ho verificato

- Che i file del repo usati da `/home/claude/g0u0-giro3` fossero proprio quelli di `7358a16a`, byte per byte. Nel
  registro ci sono le righe che solo il codice nuovo stampa ("altri conti", "liste uguali"), e il `rifai.txt` del
  commit è uguale al registro. Non ho rifatto `rifai.sh` da zero (31 minuti): la cartella era già pronta, come chiesto.
- La prova dell'esterno del giro 2 sulle altre uscite (`4230fb5f68100858` contro `0273467278becd65`). La correzione
  restringe solo la frase (r. 34-35), quindi non cambia nessun risultato.
- Le cose che il giro 2 già non poteva verificare (ora del sì di Mirco, macchina libera durante le misure).
