# N4, giro 4: gstack `review` (full review, `--all-specialists`) sul commit 3cd77da

Data: 18/12/2026, 11:10-11:20 UTC. Revisore: un'istanza di Claude nuova, con solo i file e la domanda.
gstack 1.113.0.0 (`~/.claude/skills/gstack/VERSION`), skill `review` (SKILL.md `version: 1.0.0`, preambolo condiviso
45dd687aefbf). Diff: `git diff 0c91836 3cd77da`, senza le aggiunte in `docs/rtl-fpga/n4-memoria/gstack/` (rapporti di
altri revisori, non letti come chiesto). File rivisti: `N4-MEMORIA.md`, `esegui.sh`, `conti_extra.sh` (nuovo),
`risultati/conti-extra.txt` (nuovo). Nessun file del repo cambiato tranne questo rapporto; niente commit né push.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 2 BASSO.**

| # | Voto | Dove | Rilievo in breve |
| --- | --- | --- | --- |
| 1 | MEDIO | `N4-MEMORIA.md` r. 44 e r. 117-118 | "In breve" e §1 dicono ancora che la soluzione A si conferma solo con la corsa A4; il documento stesso (r. 126, r. 290-291) dice che A4 prova il programma e non il chip, e che il chip a 64 KiB si controlla con A3 |
| 2 | BASSO | `N4-MEMORIA.md` r. 315 (riga 2 della tabella) | la storia del giro 2 è stata riscritta in "aperti P1-P3 in A1, A2, A3 e A4", ma il giro 2 non aveva toccato A3 (che diceva il contrario) |
| 3 | BASSO | `conti_extra.sh` r. 2-4, 17, 21 | l'intestazione dice "con i dati letti dai file di risultati/", ma le quote s (0,4760, 0,3851, 0,0909) e 0,524 sono scritte a mano due volte, uguali, nei due modi |

Le correzioni del giro 3 sono per il resto giuste: numeri rifatti e uguali (sotto).

## Rilievi con la prova

### 1. MEDIO: la conferma della soluzione A è ancora "solo A4" nel riassunto

- r. 41-44 ("In breve", la parte che legge Mirco): "...nel nostro flusso è il parametro `WithExtMemSize` del chip,
  `FnxRocket.scala` r. 47, già a 64 KiB nel 64 core) e lr10 sta nelle 2 URAM di oggi. **Da confermare con una corsa
  (A4).**"
- r. 117-118 (§1): "...dà gli stessi cicli: è la soluzione A. **Si conferma con una corsa (A4).**"
- r. 125-126 (§1, corretta in questo commit): "quando genereremo il FNX-IR di lr10 a 64 KiB bisogna contare anche le
  sue operazioni e memorie (A3), oltre ai cicli della corsa A4."
- r. 290-291 (A4, corretta in questo commit): "Prova il programma di prova, non il chip: ... **il chip a 64 KiB del
  nostro flusso si controlla con A3**."
- r. 286 (A3): la memoria più grande è "attesa 32.768 parole con 64 KiB": non è misurata.

Quindi la frase "lr10 sta nelle 2 URAM di oggi" nel nostro flusso la chiude A3 (FIRRTL di lr10 generato con Chipyard e
`WithExtMemSize(0x10000)`), non A4; il riassunto e il §1 nominano solo A4. È lo stesso difetto del MEDIO del giro 3
("`WithExtMemSize` non portato in A3 e A4"), corretto in §1 "Soluzioni" e in §5, ma non in "In breve" né a r. 117-118.
Conseguenza: chi legge solo il riassunto pensa che una corsa di Verilator (A4) basti a chiudere la soluzione A, mentre
serve anche la generazione del FIRRTL di lr10 (A3). Nessun numero cambia e la decisione (soluzione A, 0 g) resta, per
questo MEDIO e non ALTO. Correzione proposta: "Da confermare con A4 (il programma) e A3 (il chip a 64 KiB nel nostro
flusso)" a r. 44 e r. 117-118. Controllo collegato (stessa classe): la sezione "Cosa NON ha verificato" (r. 29-32) cita
le memorie di lr10 nel nostro FNX-IR ma non le sue operazioni a 64 KiB; si può aggiungere nella stessa riga.

### 2. BASSO: la riga del giro 2 nella tabella è stata riscritta in modo inesatto

Il commit cambia la colonna "Correzioni" del giro 2 da "aperti P1-P3 in A1, A2, A4" a "aperti P1-P3 in A1, A2, A3 e
A4" (r. 315). Prova che il giro 2 non aveva messo nulla in A3:

```
$ git diff d0ca4d2 0c91836 -- docs/rtl-fpga/n4-memoria/N4-MEMORIA.md | grep -n "^[-+].*A3"
157:+  il suo FNX-IR (A3): nel Verilog ha 5.605 memorie, ...     (riga di A1, non A3)
$ git show 0c91836:docs/rtl-fpga/n4-memoria/N4-MEMORIA.md | sed -n '281,283p'
- **A3 (O7):** memorie di lr10 nel nostro FNX-IR (numero di code piccole): ... la memoria più grande non cambia,
  perché è un parametro del banco di prova (`SIZE 16384`).
```

Al giro 2 la voce A3 non era cambiata e diceva il contrario di P3 (`WithExtMemSize` è del chip); è proprio quello che
il giro 3 ha trovato come MEDIO. La riga storica deve restare "A1, A2, A4" (oppure "A1 (con rimando ad A3), A2, A4").
Effetto: solo sulla storia della revisione.

### 3. BASSO: `conti_extra.sh` non legge le quote s dai file, e i due modi le hanno scritte a mano uguali

- r. 2: "ognuno in due modi (python e awk), con i dati letti dai file di risultati/"; r. 4: "s da o5-quota.txt".
- r. 17 (python): `C*(1-0.4760+0.4760/8)`, `C*(1-0.4760+0.3851/32+0.0909/8)`.
- r. 21 (awk): `a += 0.524 + 0.476 / 8; b += 0.524 + 0.3851 / 32 + 0.0909 / 8`.

Dai file legge solo C, M64, K64, LR; le quote sono costanti nel codice, copiate due volte. Le quote coincidono oggi con
`o5-quota.txt` (r. 7: 38.51%, r. 10: 9.09%, r. 15: 47.60%), quindi i numeri sono giusti; ma se le quote si rifanno,
i due "modi" restano d'accordo fra loro con il valore vecchio, e l'intestazione dice una cosa che il codice non fa. Il
secondo modo rifà l'aritmetica (somma per core invece di prodotto; conteggio con il modulo invece della divisione), non
i dati d'ingresso. Correzione proposta: leggere s da `o5-quota.txt` (le tre percentuali FNX-W) in almeno uno dei due
modi, o scrivere nell'intestazione che le s sono copiate a mano da `o5-quota.txt`.

## Cosa ho verificato delle correzioni (tutte giuste salvo i rilievi)

| Correzione del giro 3 | Prova | Esito |
| --- | --- | --- |
| `FnxRocket.scala` r. 47 (era 42), `FnxMultiProvaConfig` del 64 core | `cat -n lab/rtl-fpga/fase1/rocket/FnxRocket.scala`: r. 46-47 `class FnxMultiProvaConfig extends Config(` / `new WithFnxBootROM ++ new WithExtMemSize(0x10000) ++`; `esegui.sh` r. 24 usa `--config fenvix.FnxMultiProvaConfig` con `FNX_CORE=64` | giusto; nessun "r. 42" rimasto (grep) |
| A1 con N = 4 e N = 8: 64 core 64 e 32 core con memoria per FPGA, Gemmini 20 e 10; oggi 60-68 e 62 | `awk -F'\t' 'NR>1 && $5>0 {n[$1]++}' c64-f8-k256.core.tsv`: 66, 60, 63, 66, 66, 61, 68, 68; Gemmini 62; `o8-o5-conti.txt` r. 19-20 e 74-75: "contro 64 / 32", "contro 20 / 10" | giusto |
| A1 "circa 1 h: 4 compilazioni, 64 core circa 26 minuti l'una, Gemmini meno di 1" | `c64-f8-k256.info.txt`: 1546 s (25,8 min); `gemmini16-k80.info.txt`: 44 s; 2 × 1546 + 2 × 44 = 3.180 s = 53 min | giusto (stima, "circa") |
| "insieme sul minimo o appena sotto (9-10: 4 FPGA su 8 ne usano 9)" | `o8-o5-conti.txt` r. 4-11, colonna insieme: 10, 9, 9, 10, 10, 9, 10, 9 (FPGA 1, 2, 5, 7 a 9); `CAPACITA.md` §6 r. 214-215: "10-326" | giusto |
| 43,8 / 46,7 / circa 3 URAM e 8,8 / 1,8 rifatti in `conti_extra.sh` | rilanciato in `/tmp/rev4g/conti-extra.txt` (codice 0): righe senza `#` uguali a `risultati/conti-extra.txt`; a mano: 80 × 0,5835 = 46,68; 80 × 0,5474 = 43,79; 5.605 / 640 = 8,76; 945 / 518 = 1,82 | giusto (vedi rilievo 3) |
| A3 conta operazioni e memorie di lr10 a 64 KiB; A4 prova il programma e non il chip | r. 284-291 | giusto in §5; non portato nel riassunto (rilievo 1) |
| Nota in `esegui.sh` sul percorso del dump in `o7-lr10-awk.txt` | `risultati/o7-lr10-awk.txt` r. 16 (riga senza `#`): "6. programma di prova (/tmp/ext/parendi-paperspace-demo/...)" | giusto |
| Orari: giro 2 fino alle 10:59 (commit `0c91836`), giro 3 10:59-11:08 | `git log`: 0c91836 alle 10:59:34, 3cd77da alle 11:09:29 (UTC); data di modifica dei due rapporti del giro 3: 11:06:35 e 11:08:03; giro 1 10:29:50 e 10:30:35; giro 2 10:50:41 e 10:52:11 | giusto |
| Passo 7 di `esegui.sh` | stesso comando del file di risultati; legge `risultati/` come il passo 6 | giusto |
| Passo 6 di `esegui.sh` (non cambiato, rilanciato per i numeri citati) | uscite in `/tmp/rev4g/`; `diff` senza le righe `#` con `risultati/o8-o5-conti.txt` e `o8-o5-conti-awk.txt`: uguali | giusto |

Non verificate, per scelta della domanda: le colonne "gstack `review`" e "Revisore esterno" della riga 3 della tabella
(sono il riassunto dei rapporti del giro 3, che non dovevo leggere). Passo 5 di `esegui.sh` non rilanciato: non è
cambiato e i numeri delle quote citati da `conti_extra.sh` li ho letti in `o5-quota.txt`.

## Cosa ho fatto di ogni sezione della skill

- **Preambolo:** `gstack-skill-start` eseguito (`SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`).
  La domanda sulla telemetria (blocco `telemetry-prompt`) non l'ho fatta: è un cambio di configurazione, escluso dalla
  richiesta. Deciso dal revisore.
- **Step 0 (base):** nessuna PR; base fissata dalla richiesta, `DIFF_BASE=0c91836`, candidato 3cd77da.
- **Step 1:** `gstack-contributor-mode detect` → off (autore sconosciuto, nessuna PR); `gstack-review-log --start review`
  e `--start edge-case-audit` (token presi); `gstack-review-precision select --markers` → `DIFF_LINES: 349`,
  `PR_TYPE: mixed`; con `--all-specialists` → `REVIEW_MODE: multi-agent`, "Dispatching 10 specialists: security,
  data-migration, api-contract, design, performance, state-machines, testing, maintainability, simplification,
  cross-cutting." Le 349 righe contano anche i rapporti in `gstack/` (esclusi dalla revisione).
- **Step 1.5 (fuori scopo e piano):** nessun piano legato al ramo (nessuna PR, niente `docs/designs/`): "Plan completion
  audit: not run". Intento preso dal messaggio del commit e dalla riga 3 della tabella del documento. Scope Check:
  **CLEAN**; Diff read: full (4 file rivisti, tutti gli hunk); cambi non dichiarati: la riga del giro 2 della tabella
  (rilievo 2).
- **Step 2 (checklist):** `ACTIVE_CHECKLIST` dello Step 1 e `checklist.md` letti. Pass 1: SQL, concorrenza, LLM, iniezione
  di shell: non si applicano (nessun SQL, nessun LLM; `conti_extra.sh` mette in `python3 -I -c` solo numeri da `wc -l`);
  completezza dei valori: nessun valore nuovo; Gate Integrity: `gstack-gate-diff` → `GATE_SUMMARY: listed=0 eligible=0`;
  classi di approvazione: `gstack-approval-classes` non ha potuto leggere la base (`APPROVAL_SOURCE_UNAVAILABLE`; il repo
  non ha `.gstack/`). Pass 2: script con `set -euo pipefail` (sì), convenzioni del repo (bash + python come gli altri
  script della cartella: sì).
- **Step 2.5 (commenti di bot):** nessuna PR, niente da leggere.
- **Step 3 (diff):** letto tutto il diff (escluso `gstack/`), più il documento intero, `esegui.sh` intero,
  `FnxRocket.scala`, i file di risultati usati, `CAPACITA.md` §6 e il Verilog di Parendi (`SimTLRAM.sv`, `SimRAMLoadHex.sv`).
  Step 3.4 (versione): non si applica (nessun VERSION). Step 3.5: `gstack-banned-terms` → none; slop scan non disponibile.
  Step 3.6: learnings → nessuno; Aside non installato, ricerca sul web non necessaria (nessuna correzione dipende da
  fonti esterne).
- **Step 4 (passata critica) e Confidence Calibration:** rilievi sopra; in termini gstack sono tutti INFORMATIONAL
  (documentazione e coerenza), quindi `gstack-review-precision gate` non serve (0 CRITICAL). Prova per ognuno: riga
  citata e comando.
- **Step 4.5 (Review Army):** non posso lanciare sotto-agenti (non ho lo strumento Agent): i 10 specialisti fatti **in
  linea**, uno per uno, leggendo ogni checklist in `specialists/`:
  security: nessun segreto nel diff (ricerca di chiavi e token: niente), nessun input esterno → NO FINDINGS;
  data-migration: nessuno schema → NO FINDINGS; api-contract: `conti_extra.sh` senza argomenti, `esegui.sh` aggiunge solo
  il passo 7 → NO FINDINGS; design: nessuna interfaccia → NO FINDINGS; performance: cicli awk da 80 e 2.560 giri →
  NO FINDINGS; state-machines: `gstack-state-matrix detect` → `SCOPE_STATE_MACHINE=false`, nessuna macchina a stati →
  NO FINDINGS; testing: nessun test nel repo per questi script; la prova è il rilancio con uscite uguali (QA sotto) →
  NO FINDINGS; maintainability: costanti s duplicate (confluito nel rilievo 3); simplification: niente da togliere →
  "lean already"; cross-cutting (dopo gli altri): rilievi 1 e 2 (coerenza fra parti del documento e con la storia).
  `quality_score` 10 per gli specialisti (nessun difetto CRITICAL o INFORMATIONAL nuovo oltre ai tre sopra).
- **Step 4.7 (QA esplorativa, superficie funzionale):** `gstack-qa-deadline` (300 s) e `gstack-qa-evidence` in
  `/tmp/rev4g/qa`: cattura 001, `conti_extra.sh` da un'altra cartella → codice 0, numeri come in `risultati/`; cattura
  002, copia dello script senza `o7-lr10-lista.tsv.gz` → codice 1, nessun numero stampato (con un dato mancante fallisce,
  non stampa numeri sbagliati). `materialize` → verdict pass.
- **Step 4.8 (edge-case audit):** `CODEX_MODE: not_installed` (Codex non installato): passate Codex saltate, copertura
  esterna non disponibile. Audit Claude fatto in linea (niente sotto-agenti): `K64 = 0` darebbe divisione per zero in
  python e uscita con errore (`set -e`), non un numero falso; file mancante: errore (cattura 002); righe vuote in coda
  ai `.tsv`: no (80 righe in Gemmini, come il documento). EDGE-CASE AUDIT (inline): NO FINDINGS oltre a quelli sopra.
  La skill qui non ha un revisore esterno: quello lo lancia chi ha chiesto questa revisione.
- **Step 5 (Fix-First):** revisione in sola lettura per richiesta: nessuna correzione applicata, nessuna domanda;
  i tre rilievi restano aperti per l'autore. Step 5.0: nessuna revisione precedente con rilievi saltati.
  Shared-code (5.0): nessuna estrazione proposta (un solo script nuovo, nessun secondo chiamante).
- **Step 5.8:** risultati salvati con `gstack-review-log --finish` (review: `issues_found`, 0 critical, 3
  informational, completed, converged, 0 cicli; edge-case-audit: in-host, clean, outside unavailable).
- Saltati perché impossibili qui: Codex, PR, telemetria, cambi di configurazione (cross-project learnings non chiesto).

```
Pre-Landing Review: 3 issues (0 critical, 3 informational)
[INFORMATIONAL] (9/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:44 - conferma della soluzione A solo con A4 (anche r. 117-118); A3 manca
[INFORMATIONAL] (9/10) docs/rtl-fpga/n4-memoria/N4-MEMORIA.md:315 - riga del giro 2 riscritta: "A3" non fu toccato al giro 2
[INFORMATIONAL] (8/10) lab/rtl-fpga/n4-memoria/conti_extra.sh:2 - "dati letti dai file", ma le s sono costanti scritte due volte
Gate edits: none detected (0 listed, 0 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: none)
```
