# G0 e U0: revisione gstack `review`, giro 5 (21/12/2026)

**Bersaglio:** commit `3da2abec` del ramo `claude/agenti`, cartella `lab/rtl-fpga/g0-u0/`. Ho guardato con più
attenzione le correzioni del giro 4 (`git diff 6fbc8165 3da2abec -- lab/rtl-fpga/g0-u0`: 6 file, +38 −10). Fra
`3da2abec` e `HEAD` (`0152c4d3`) la cartella non cambia (`git diff --stat 3da2abec HEAD -- lab/rtl-fpga/g0-u0` non
stampa niente). Il repo non ha modifiche nella cartella (`git status --short` vuoto per `lab/`).

**Contesto letto:** i due rapporti del giro 4 (`07-review-giro4.md`, `08-revisore-esterno-giro4.md`), tutta la cartella
del bersaglio, `testbench-clienti/velocita.py` e `testbench-clienti/risultato_velocita.txt`.

## Esito: PULITO

**0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO** (uno dei tre è preesistente, fuori dal diff).

- Le due correzioni del giro 4 sono giuste e funzionano. Le ho provate con una **corsa completa e nuova di `rifai.sh`**
  al commit `3da2abec`: uscita 0, e la riga `istr-traccia` esce uguale a `risultati/traccia.txt`.
- Ho controllato i numeri di `RISULTATI.md` contro i file di `risultati/`: tutti tornano, tranne tre punti piccoli
  (rilievi 1-3).
- Nessuna conclusione cambia.

## Come ho seguito la skill

Ho seguito a mano `/root/.claude/skills/gstack/review/SKILL.md`, in modalità full con `--all-specialists`. Ho letto:
- `sections/preamble.md`, `full-workflow.md`, `review-army.md` ed `edge-case-audit.md`;
- l'indice di `plan-completion.md`, `shared-code-reuse.md`, `references/specialist-dispatch.md` e `secondary-flows.md`;
- `checklist.md` e `references/blocker-gate.md`;
- le liste di `specialists/` (testing, security, cross-cutting, maintainability, reliability, testing-reliability).

**Binari di gstack usati davvero:**
- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`. Il blocco `telemetry-prompt` chiedeva
  una domanda all'utente: non l'ho fatta, perché non parlo con l'utente. Non ho cambiato nessuna impostazione:
  la telemetria resta `off`.
- `gstack-contributor-mode detect`: off.
- `gstack-review-log --start review` e `--start edge-case-audit`, poi `--finish` per tutti e due.
- `gstack-review-precision select --all-specialists --markers`: `REVIEW_MODE: multi-agent`, 10 specialisti
  (security, data-migration, api-contract, design, performance, state-machines, testing, maintainability,
  simplification, cross-cutting), checklist attiva di 12 voci.
- `gstack-gate-diff 6fbc8165`: `listed=2 eligible=2 inspected=2 unread=0`.
- `gstack-banned-terms`: `none`.
- `gstack-codex-probe preflight`: `CODEX_MODE: not_installed`.
- `gstack-approval-classes`: `APPROVAL_SOURCE_UNAVAILABLE`, quindi non ha controllato niente.
- `gstack-review-read`: i giri di prima, nessun rilievo saltato da riusare.
- `gstack-specialist-stats`: 1 revisione, nessuno specialista escluso.
- `gstack-skill-end`.

**Fatto a mano, al posto dei binari:**
- **Base del diff:** `6fbc8165`, come chiesto. Gli strumenti di gstack contano anche `fase3a/`, `n5-clock/` e
  altro (2.555 righe). Io ho rivisto solo la cartella del bersaglio.
- **Sotto-agenti:** in questa sessione manca lo strumento Agent. Ho fatto io i 10 specialisti e l'audit dei casi
  limite, uno dopo l'altro (tabella in fondo).
- **Voce esterna del passo 4.8:** non c'è (`not_installed`).
- **Piano:** nessun piano è legato al ramo. Come "cosa doveva fare il diff" ho preso la lista "Correzioni del giro 4"
  di `RISULTATI.md` (r. 285-295) e i rilievi dei due rapporti del giro 4.
- **QA del passo 4.7:** prove a riga di comando in `/tmp/rev5-g0u0`.
- **`gstack-review-precision gate`:** non l'ho lanciato. Si lancia solo con un CRITICAL, e qui non ce ne sono.

**Gate integrity:** le 2 parti segnate da `gstack-gate-diff` sono in `n5-clock/`, fuori dal bersaglio. Nel bersaglio
l'unico controllo cambiato è l'ultima riga di `traccia.sh` (r. 23-24). Aggiunge 4 condizioni e non ne toglie
nessuna, quindi il controllo è più stretto (provato sotto). **Gate edits: none detected** (2 listed, 2 read, nessuna
nel bersaglio).

**Dove ho lavorato:**
- tutto in `/tmp/rev5-g0u0`: copia del commit con `git archive 3da2abec lab/rtl-fpga docs`, e la cartella della corsa;
- 11 GB, cancellata alla fine;
- `/home/claude/g0u0*` e il repo li ho solo letti;
- nel repo ho scritto solo questo file, senza commit.

## I rilievi del giro 4 sono corretti davvero? Sì, tutti e due

| Rilievo del giro 4 | Prova mia su `3da2abec` | Esito |
|---|---|---|
| MEDIO (tutti e due): i numeri della quinta corsa (9,00-12,45 µs, 2,03-2,60×) non erano quelli di `risultati/rifai.txt` | `RISULTATI.md` r. 128-129 ora dice 9,18-12,61 µs, 2,02-2,59×, 2,01-2,52×. `risultati/rifai.txt` r. 32 e 35: `9.183`, `12.615`; r. 49: `B da 9.18 a 12.61 us; velocità da 2.02 a 2.59`; r. 54: `2.01-2.52`. Ho cercato le altre quattro corse: `storico/analisi-prima-corsa.txt` 8.988-12.397, `rifai-ae5fe100.txt` 9.072-12.629, `rifai-6724e0e4.txt` 9.015-12.577, `rifai-7358a16a.txt` 8.78-12.91. Quindi "8,78-12,91 in cinque corse" (r. 19, 38, 229) è giusto. r. 275 dice "cinque corse" | corretto |
| BASSO (gstack): la prova negativa della traccia non metteva alla prova `tutto` | `guscio_pico.cpp` r. 93-98 (`GUSCIO_ISTR`: `if (!u.valid) v.instr ^= 1;`), `costruisci.sh` r. 29 e 37, `rifai.sh` r. 26-27, `traccia.sh` r. 13, 16, 21 e 23-24. Le prove sono sotto | corretto |

**Prove sulla variante `istr` e su `traccia.sh`:**
- **Corsa completa nuova** (`bash rifai.sh /tmp/rev5-g0u0/lav`, codice di `3da2abec`): **`FINE 0`** in 34 min 39 s.
  Righe della traccia:
  ```
  rtl-traccia: uscita 0, tutto 05a0b1b32028b015
  gus-traccia: uscita 0, tutto 05a0b1b32028b015
  sottile-traccia: uscita 1 (deve essere diversa da 0); G0 base: ERRORE
  istr-traccia: uscita 0, G0 base: OK, tutto b642092267ecad95 (deve essere diversa da quella del chip)
  ```
  Sono uguali, riga per riga, a `risultati/traccia.txt`.
- **Da dove viene `risultati/traccia.txt`:**
  - è uguale a `/home/claude/g0u0-giro4/traccia.txt` (`diff` vuoto);
  - `guscio_pico.cpp` è cambiato alle 16:32:49, `obj-istr-traccia/Vtb` è nato alle 16:32:53, `traccia.txt` alle
    16:34:05 e il commit è delle 16:34:18;
  - `obj-istr-traccia/Vtb.mk` contiene `GUSCIO_ISTR`.

  Quindi è quello che dice `RISULTATI.md` r. 292-295.
- **Prove negative su `traccia.sh`** (cartella mia, binari della mia corsa, cambiato solo `obj-istr-traccia`):

  | Al posto di `istr-traccia` | Riga `istr` | Uscita di `traccia.sh` |
  |---|---|---|
  | binario `gus-traccia` (`tutto` uguale al chip) | `uscita 0, G0 base: OK, tutto 05a0b1b32028b015` | **1** |
  | binario `rtl-traccia` | `uscita 0, G0 base: OK, tutto 05a0b1b32028b015` | **1** |
  | binario `sottile-traccia` (il banco si ferma) | `uscita 1, , tutto nessuna` | **1** |
  | nessun binario | `uscita 127, , tutto nessuna` | **1** |
  | binario `istr-traccia` vero | `uscita 0, G0 base: OK, tutto b642092267ecad95` | **0** |

  Quindi se `tutto` smettesse di dipendere da `mem_instr`, `traccia.sh` si fermerebbe. Era la richiesta del giro 4.
- **Il bit che il banco non legge è vero:** `tb_base.sv` e `tb_traccia.sv` non usano `mem_instr` nell'impronta.
  Le uniche righe con `mem_instr` sono quelle delle porte, e in `tb_traccia.sv` la r. 52, cioè `tutto`.
- **`istr` non tocca le altre varianti:** il codice è un `#elif` nuovo. Le misure della mia corsa sono nella forchetta
  scritta:
  - Python: `B da 9.11 a 12.37 us; velocità da 2.03 a 2.60`, modi mischiati `2.01-2.52`;
  - awk: `B da 9.12 a 12.20`.

  Sono dentro "8,8-12,9 µs" e "2,0-2,6×". U0, P0 e P1 danno gli stessi esiti dei file: liste uguali con 9 e 10
  confronti, 0 errori, 0 e 5 simboli.

## Numeri di `RISULTATI.md` contro i file di `risultati/`

Controllati e giusti:
- **Tabella dei tempi** (r. 100-106): uguale ad `analisi.txt` r. 2-8. Scarti 1,2-5,7%.
- **Costi del banco** (r. 116-118): B 9,02 / 10,44 / 11,31 / 12,58 µs e G 0,84 µs.
- **Altri conti** (`analisi.txt`): 1,3-1,4 µs (1.43 e 1.26); 2,01-2,52 e 2,03-2,60; 2,58 e 2,50 col banco semplice
  dentro B; 59 volte (59.3).
- **Tabella di lr10** (r. 145-148): tutte le celle.
- **Righe 20% e 50%** (r. 149-150): da `testbench-clienti/risultato_velocita.txt` r. 20-21. T_VER 107,87 e T_NOI
  35,97 vengono da `analisi.py` r. 21-22 (1e6/9270 e 1e6/27800).
- **Forchette di r. 152-154:** 2,34-2,60; 16,4 µs (16.35) → 2,37; 13-32%; 2,1-3 e 8,6-12 volte (2.14-2.99 e
  8.58-11.97).
- **Accessi** (r. 158): 153.693 accessi e 621.533 cicli da `riassunti.txt`.
- **Prove rotte** (r. 164-167, `prove_rotte.txt`): 5 e 1 `UVM_ERROR`, impronte `7b7be821e2cf026e` e
  `cc24953d101cd4ef`.
- **Traccia** (r. 171-176, `traccia.txt`): `05a0…` e `b642…`.
- **U0** (r. 187-190): 9/10 confronti da `u0.txt` e `u0_liste.txt`.
- **P0** (`p0_slang.txt`): 0 errori.
- **P1** (`p1_nm.txt`, `p1_nm_negativo.txt`): 7 funzioni `fnxm_*`; nel negativo 5 simboli `Verilat*`.
- **VCPL 587 e 8 core** (r. 67): da `rifai.txt` r. 1.
- **Le cinque corse** (r. 126-130): come nella tabella sopra.

Tre punti non tornano: sono i rilievi qui sotto.

## Rilievi

### 1. BASSO: "e `traccia.sh` si ferma" descrive una prova che non è quella del repo

**Cosa c'è scritto:** `lab/rtl-fpga/g0-u0/RISULTATI.md` r. 174-176:
```
Il guscio `istr` (…) passa il controllo del banco ma cambia `tutto`, e `traccia.sh` si ferma: la traccia prende
anche quello che l'impronta del banco non vede.
```

**Cosa fa davvero il codice:** con il guscio `istr`, `traccia.sh` **non** si ferma. Chiede che `tutto` sia diverso
(`traccia.sh` r. 24: `… && [ -n "$c" ] && [ "$c" != "$a" ]`) ed esce con 0.

**Prova:**
- `risultati/traccia.txt` r. 4 dice `istr-traccia: uscita 0, …`;
- nella mia corsa completa `traccia.sh` è passato e `rifai.sh` è arrivato a `FINE 0`;
- `traccia.sh` esce con 1 solo se `tutto` di `istr` è uguale a quello del chip: l'ho visto mettendo al posto di
  `istr` il binario `gus-traccia` (uscita 1, tabella sopra).

"Si ferma" descrive la prova del revisore del giro 4, fatta in `/tmp`, con `istr` al posto di `gus`. Quella prova non
è in nessun file del repo. Nella stessa frase, "il guscio `sottile` si ferma" vuol dire "la corsa esce con errore", e
per `istr` succede il contrario.

**Perché BASSO:** la conclusione ("la traccia prende anche quello che l'impronta del banco non vede") è vera e sta nel
file: `G0 base: OK` e `tutto` `b642…` invece di `05a0…`. È sbagliata solo la descrizione di cosa fa lo script.

**Correzione proposta:** "… ma cambia `tutto`, e `traccia.sh` lo controlla (si ferma se `tutto` resta uguale a quello
del chip) …".

### 2. BASSO: l'origine dei numeri vecchi è scritta come certa, ma nessun file la mostra

**Cosa c'è scritto:** `RISULTATI.md` r. 287-288:
```
la forchetta della quinta corsa (9,00-12,45 µs, 2,03-2,60×) veniva dalla corsa fermata dal disco
pieno, non da `risultati/rifai.txt`.
```

**Prova che non è verificata:**
- I due rapporti del giro 4 dicono che non si può verificare. Il primo (`07-review-giro4.md`, "Cosa non ho
  verificato") scrive: "quella corsa non ha lasciato file". Il secondo (`08-revisore-esterno-giro4.md`) scrive: "il
  numero non esce da nessun file".
- Ho cercato anch'io: `grep -lsE "12\.45|9\.00 a"` su `/home/claude/*.log` e `/home/claude/*.txt` non trova niente,
  e nel repo 12,45 c'è solo in `RISULTATI.md` e nei rapporti di revisione.

La spiegazione è credibile: l'analisi si fa prima di U0, che è il passo che riempie il disco. Ma la regola del
progetto chiede di scrivere "non l'ho verificato" quando non c'è un dato (`CLAUDE.md`, "Verifica").

**Perché BASSO:** è una nota nella storia delle correzioni e non tocca nessun risultato.

**Correzione proposta:** "… non usciva da `risultati/rifai.txt`; probabilmente veniva dalla corsa fermata dal disco
pieno, che non ha lasciato file (non verificabile)".

### 3. BASSO, preesistente (fuori dal diff): tre dati di `RISULTATI.md` non sono in nessun file di `risultati/`

| Riga | Cosa c'è scritto | Dove l'ho cercato |
|---|---|---|
| r. 191 (sezione "MISURATO, `risultati/u0.txt`") | "`Null pointer dereferenced` in `sig_scoreboard.svh:24`" | `u0.txt` dice solo `rotto-17: uscita 1, UVM_ERROR ?, …`; `grep -rn "Null pointer\|sig_scoreboard" risultati/` non trova niente |
| r. 220 | "12:48:13 UTC, `date -u` di quel comando" | `grep -rln "12:48:13"` nel bersaglio trova solo `RISULTATI.md` (la r. 221 dice che manca in un file solo l'orario d'inizio) |
| r. 214 | "l'ultimo tag di Verilator oggi è ancora v5.054 (`git ls-remote --tags`, 21/12)" | è solo nei rapporti di revisione dei giri 1 e 2, non in `risultati/` |

**Il dato di r. 191 è vero:** nella mia corsa, `lav/corsa-u0-rotto-*.log` contiene
`%Error: …/sig_scoreboard.svh:24: Null pointer dereferenced`.

**Perché BASSO:** i dati sono veri o dichiarati con la loro fonte. Manca solo il file salvato, che il bersaglio chiede
per ogni numero.

**Correzione proposta:**
- salvare la riga `%Error` dei due `rotto` in `risultati/u0.txt` (per esempio in `esegui_u0.sh`) o in un file accanto;
- scrivere che 12:48:13 e v5.054 non sono in un file.

## Note che non conto come rilievi (commenti vecchi, senza effetto sul comportamento)

- `traccia.sh` r. 6: "Esce con 1 se una delle due cose non è vera". Ora le condizioni sono quattro: chip uguale al
  guscio, `sottile` fermato, `istr` che passa il banco, `istr` con un altro `tutto`.
- `costruisci.sh` r. 4: la lista `{rtl,gus,rotto,sottile}-{base,uvm17,uvm20}` non ha né `istr` né `-traccia`.
- `rifai.sh` r. 33: la stampa "(chip e guscio uguali, sottile fermato)" non nomina `istr`.
- `RISULTATI.md` r. 236-240: la tabella delle revisioni si ferma al giro 3. Il giro 4 c'è solo nel testo (r. 285-286).

## Specialisti (`--all-specialists`, fatti da me uno per uno)

| Specialista | Esito |
|---|---|
| testing | NO FINDINGS. Il ramo nuovo di `traccia.sh` è provato con 5 casi (tabella sopra), e ognuno dà l'uscita giusta |
| security | NO FINDINGS. Nessun ingresso non fidato: cartelle e varianti le dà chi lancia gli script. Nessun `eval`. Le variabili non quotate di `traccia.sh` (`$r1`… `$r4`) sono codici di uscita |
| performance | NO FINDINGS. `istr-traccia` non entra nelle misure (`rifai.sh` r. 36 lancia solo le 7 varianti di prima) e costa circa 4 s di costruzione e 23 s di corsa |
| api-contract | NO FINDINGS. `traccia.sh` esce con 0 o 1, ed è quello che `rifai.sh` (`set -e`) si aspetta. `costruisci.sh` accetta `istr-*` e rifiuta il resto con 2, come prima |
| data-migration, state-machines, design | non si applicano: NO FINDINGS |
| cross-cutting | rilievi 1, 2 e 3 (frasi e numeri contro i file) |
| maintainability (solo consiglio) | i commenti vecchi delle note sopra |
| simplification (solo consiglio) | NO FINDINGS |

**Audit dei casi limite** (fatto qui come "defensive-security and chaos engineer", senza voce esterna):
- `istr` sostituito da un guscio buono: preso, uscita 1;
- `istr` sostituito dal chip in Verilator: preso, uscita 1;
- `istr` sostituito da un guscio che fa fermare il banco: preso, uscita 1;
- `istr` mancante: preso, uscita 1.

Il codice di `GUSCIO_ISTR` cambia solo il valore passato alla porta. `prima = u` (r. 102) resta il valore vero del
motore, quindi gli ingressi del motore e il firmware non cambiano: lo conferma `G0 base: OK`, con 621.533 cicli e
l'impronta uguale.

## Cosa non ho verificato

- **Da dove viene 9,00-12,45** (rilievo 2). Ho cercato nei file del repo e nei log di `/home/claude`, e non c'è.
- **Le note sui commenti** non le ho contate come rilievi: non sono errori di comportamento.
