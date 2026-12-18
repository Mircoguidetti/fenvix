# Revisione gstack `review` (full review, `--all-specialists`) della prova N5 passo 1 (18/12/2026)

- **Skill:** gstack `review`, file in `/tmp/gstack/review/` (gstack commit `c2a5f2a`, non installato in `~/.claude`),
  eseguita a mano. Modo "full review" con `--all-specialists`.
- **Bersaglio:** ramo `claude/agenti`, `git diff 95f13e0 HEAD` (commit `668c025` e `65aa1ab`): 9 file, 234 righe
  aggiunte, 0 tolte. `docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md` e `lab/rtl-fpga/n5-clock/prova-divisore/`
  (`div.v`, `rs.v`, `banco.cpp`, `banco_rs.cpp`, `prova.py`, `prova_rs.py`, `risultato.txt`, `risultato_rs.txt`).
- **Cosa ho verificato (comandi eseguiti, tutto compilato in `/tmp`, niente dentro il repo):**
  - rifatto le due prove con Verilator 5.054 (`source /home/claude/strumenti/ambiente.sh`): stessi numeri del
    documento e dei file `risultato*.txt` (dettaglio sotto);
  - rifatto il convertitore (`fase1/fnxir/converti.py`) sui due chip: stessi due messaggi d'errore del documento;
  - letto S8c-bis nel convertitore (`converti.py` r. 943-948 e 1462-1465): lo schema di `prova_rs.py` è lo stesso;
  - quattro prove in più, scritte da me in `/tmp/revscripts` e `/tmp/revvar` (non nel repo): (1) mutazioni del
    modello del reset, per vedere se la prova sa scoprire uno schema sbagliato; (2) reset con registri che partono
    bassi, per controllare la spiegazione della differenza al ciclo 0; (3) un sincronizzatore classico (asserzione
    asincrona dalla porta); (4) il divisore scritto con assegnazione bloccante `dv = ~dv;`, e il MLIR di CIRCT dei
    due divisori.
- **Cosa NON ho verificato:** il testo vero di IEEE 1800-2017 (non ce l'ho; vedi la nota alla fine); gli orari
  09:31-09:33 e i "4 minuti" dell'installazione (non ci sono log: ho visto solo che l'ora dei commit, 09:34, viene
  dopo); divisori dentro design pubblici; Icarus o un altro simulatore (non installato).

## Passi della skill fatti

Gli script `gstack-*` ci sono in `/tmp/gstack/bin/`, ma la skill li chiama da `~/.claude/skills/gstack/bin/`, che non
esiste: **script assente** in tutti i casi. Non li ho lanciati da `/tmp` perché scrivono file di stato (registro
della revisione, artefatti del gate) e la regola era di non modificare nessun file tranne questo rapporto. Ogni passo
l'ho fatto a mano.

| Passo | Cosa dice la skill | Cosa ho fatto |
|---|---|---|
| Preambolo | `gstack-skill-load`, `gstack-skill-start` | script assente; modo "degradato" (sessione interattiva, niente telemetria né onboarding) |
| Step 0 base | `gh pr view` / `origin/HEAD` | base data dal chiamante: `95f13e0` |
| Step 1 ramo | fetch, `DIFF_BASE`, `gstack-contributor-mode`, `gstack-review-log --start`, `gstack-review-precision select`, `gstack-gate-diff` | diff non vuoto (9 file); nessun file non tracciato; tutti gli script assenti, fatto a mano |
| Step 1.5 scope e piano | `gstack-issue-guard`, `gstack-paths`, `gstack-slug`, `gstack-learnings-log` | script assenti. Piano legato: `CONTROLLO.md` N5 (lo cita il documento). Voce "prova di circa 10 minuti sul divisore contro Verilator, primo passo del thread": FATTA. Prova del reset da sincronizzatore: in più, chiesta dal rilievo 3 (`02-plan-eng-review.md` r. 119-122). Nessun `TODOS.md`. **Scope Check: CLEAN**; Diff read: full (9 file, 9 blocchi); comportamenti cambiati non dichiarati: nessuno (nessun file del motore, del compilatore o del convertitore toccato: controllato con `git diff --stat`) |
| Step 2 checklist | `checklist.md`, `references/` | letti. Tipo di PR: **mixed** (documenti + `.py`, `.cpp`, `.v`) |
| Step 2.5 commenti dei bot | `greptile-triage.md` | nessuna PR, nessun commento: saltato |
| Step 3 diff e full workflow | `full-workflow.md`; 3.4 `gstack-next-version`; 3.5 `gstack-gate-diff`, `gstack-banned-terms`, `slop:diff`; 3.6 `gstack-learnings-search`, Aside | letto tutto il diff e i file attorno. Script assenti: gate fatto a mano (nessun test, CI o soglia nel diff); niente VERSION; nessuna learning. Ricerca web con WebSearch (Aside assente) solo per la nota su IEEE |
| Step 4 passo critico | passi 1 e 2 della checklist | Passo 1: SQL, corse fra processi, LLM, enum: non applicabili (niente DB, niente LLM, nessun valore nuovo). Shell injection: `subprocess.run` con lista e senza `shell=True` (`prova.py` r. 17, `prova_rs.py` r. 15): a posto. Gate integrity: nessun test o soglia allentata. Passo 2: completezza e convenzioni (`python3 -I`, cartella `lab/`, come il resto del repo): rilievi 1 e 3 sotto |
| Step 4.5 squadra di specialisti | `gstack-state-matrix`, `gstack-diff-scope`, `gstack-specialist-stats`, Agent | script assenti; questo agente non ha lo strumento Agent, quindi ogni specialista l'ho fatto io in sequenza (sotto) |
| Step 4.7 QA esplorativa | `../qa/sections/exploratory.md` | la cartella `qa` di gstack non è installata: QA come prova funzionale fatta a mano (le prove rifatte e le quattro in più) |
| Step 4.8 audit dei casi limite | `gstack-codex-probe`, `gstack-outside-voice` | Codex non installato (`command -v codex` vuoto): `CODEX_MODE: not_installed`, voce esterna non disponibile (copertura mancante, non un via libera). Audit Claude fatto inline (sotto) |
| Calibrazione | `gstack-review-precision gate` se CRITICAL ≥ 1 | 0 critici: non serve |
| Step 5 Fix-First | correzioni | revisione in sola lettura: nessuna correzione, nessuna domanda |
| Step 5.8 registro | `gstack-review-log --finish` | script assente: il registro è questo file |

## Specialisti (`--all-specialists`)

DIFF_LINES = 234 (> 200), quindi c'è anche cross-cutting.

| Specialista | Esito |
|---|---|
| testing | rilievo 1 (manca la variante del divisore che cambia il risultato). Semi fissi: a posto. Le prove sanno fallire: per il caso 1 il modello V sbaglia 9.954 cicli; per il caso 2 ho provato io le mutazioni (prova B) |
| maintainability | rilievo 3 (`risultato.txt` messo insieme a mano, un blocco senza etichetta) |
| security | NO FINDINGS (nessun ingresso esterno, nessun segreto, `subprocess` senza shell) |
| performance | NO FINDINGS (10.000 cicli, meno di un secondo) |
| data-migration | NO FINDINGS (niente dati salvati) |
| api-contract | NO FINDINGS (nessuna interfaccia cambiata; convertitore non toccato) |
| simplification | NO FINDINGS (programmi di 17-41 righe, niente struttura in più) |
| state-machines | NO FINDINGS (nessuna macchina a stati di proposte o approvazioni) |
| design | non applicabile (niente interfaccia grafica) |
| cross-cutting | rilievo 2 (il piano N5 non è aggiornato con la misura); il rilievo 1 confermato da un'altra strada: il MLIR è uguale nei due casi |

## Prove rifatte (i numeri coincidono)

```
verilator --cc --exe --build -Wno-fatal -O2 --Mdir /tmp/rev1 div.v banco.cpp -o banco      -> exit 0
verilator --cc --exe --build -Wno-fatal -O2 --Mdir /tmp/rev2 rs.v banco_rs.cpp -o banco    -> exit 0
python3 -I prova.py /tmp/rev1/banco 10000 {5,11,23}
  seme 5:  V b 9954, N b 0;  seme 11: V b 9966, N b 0;  seme 23: V b 9946, N b 0;  c e dv/a: 0 ovunque
python3 -I prova_rs.py /tmp/rev2/banco 10000
  cicli 10000, cambi di arst 492, cicli con r2 alto 5267, differenze 1 (ciclo 0)   -> identico a risultato_rs.txt
converti.py verilog --top div div.v -> "ERRORE: registro alla riga 16: il clock non è un ingresso del modulo
  (clock generato: non supportato in v0)", exit 2      ("riga 16" è la riga del MLIR, non di div.v)
converti.py verilog --top rs rs.v   -> "ERRORE: registro x: reset asincrono non preso direttamente da un ingresso
  di 1 bit (attivo basso, logica o registro sul reset): non supportato in v0 (S8c-bis)", exit 2
```

Tabella del caso 1 e numeri del caso 2 nel documento: **tutti uguali alle uscite**. Il modello V del caso 1 sbaglia
salvo quando `d` = 0 nel ciclo del fronte: attese circa 10.000/256 ≈ 39 coincidenze; osservate 46, 34 e 54.
Coerente.

Prove in più sul caso 2 (scritte da me, in `/tmp`):

- **B. La prova sa scoprire uno schema sbagliato?** Sì. Semi 7, 1, 2, 3: schema S8c-bis 1 differenza (ciclo 0);
  "reset sincrono" (senza mux in lettura) 490, 474, 526, 502 differenze; "mux solo in lettura" 4.980-5.327.
- **C. La spiegazione del ciclo 0 è giusta?** Sì. Con `r1 = r2 = 0` all'inizio (copia di `rs.v` in `/tmp/revvar`):
  0 differenze (semi 7 e 1).
- **D. Sincronizzatore classico** (asserzione asincrona dalla porta `arst`, rilascio sincrono, `x` resettato da
  `r2`): 0 differenze con S8c-bis (semi 7, 1, 2). La conclusione del caso 2 regge anche per la forma più comune.

## Rilievi

### 1. MEDIO (confidenza 9/10) — `PROVA-DIVISORE.md` r. 37-39 e 56-60: la regola "legge il valore nuovo" vale solo se il divisore è scritto con `<=`; con `dv = ~dv;` Verilator dà l'opposto, e il convertitore non vede la differenza

Testo del documento, r. 37-38: "Un registro su un clock fatto da un registro del chip legge il valore **nuovo** del
dominio veloce, non quello di inizio ciclo". Poi, r. 56-57, la strada per la v2 si basa sul modello N: "il modello N
è esatto in questa prova ... facendola leggere i valori `next` dei registri veloci".

Prova (controesempio con numeri): stesso `div.v` con una sola riga cambiata, `dv <= ~dv;` → `dv = ~dv;`
(`sed` in `/tmp/revvar/div.v`), stesso banco, stesso `prova.py`:

```
verilator --cc --exe --build -Wno-fatal -O2 --Mdir /tmp/rev3 div.v banco.cpp -o banco   -> exit 0, nessun avviso
python3 -I prova.py /tmp/rev3/banco 10000 5
  V (inizio ciclo): differenze su b 0
  N (stato nuovo):  differenze su b 9954
  primi cicli: 0 1 130 0 130 / 2 1 71 57 14   (b prende la `a` vecchia)
```

Ed ecco perché il convertitore non può distinguere i due casi: il MLIR dopo i passi di `converti.py`
(`PASSI_CIRCT_OPT`, r. 30) è **identico** per le due versioni:

```
circt-verilog X.v | circt-opt <PASSI_CIRCT_OPT> ; diff dei due file -> uguali
  %dv = seq.firreg %0 clock %clk preset 0 : i1
  %b  = seq.firreg %a clock %2 preset 0 : i8
```

Verilator avvisa solo con `-Wall` (`%Warning-BLKSEQ: div.v:9:8`); con le opzioni del progetto compila in silenzio.

Cosa vuol dire:
- La misura del documento è giusta, e anche la decisione per la v1 (fermare i clock generati) esce rafforzata: con
  un'abilitazione semplice si sbaglia in un caso, con il modello N nell'altro.
- La frase generale e la "strada per una v2" non seguono dai dati: una v2 costruita sul modello N darebbe un
  risultato **sbagliato in silenzio** sui divisori scritti con `=`. È proprio quello che il convertitore promette di
  non fare mai (J2, `converti.py` r. 3-4). La stima "2-3 g" non conta questo caso.
- La lista "NON verificato" (r. 15-17) non cita lo stile dell'assegnazione, che cambia il risultato.

Correzione proposta: scrivere "con un divisore scritto con `<=` (stile normale)"; aggiungere alla lista NON
verificato (o meglio: verificato, con questi numeri) il caso `=`; nella strada v2 dire che serve un controllo
sul sorgente (per esempio l'avviso BLKSEQ di Verilator sul registro del clock) prima del modello N, perché il MLIR
non porta l'informazione.

Voto MEDIO e non ALTO: la misura è giusta, la decisione della v1 è giusta, e la v2 è scritta come STIMATO, non
fatta e "da decidere solo se un chip che conta ha un divisore".

### 2. BASSO (confidenza 8/10) — `controllo-piano/CONTROLLO.md` r. 279-285 non è aggiornato con la misura

`CONTROLLO.md` N5 dice ancora "(STIMATO dalla regola dello standard, non provato con Verilator)" e mette il "reset
fatto da un sincronizzatore" fra i casi che sbagliano di un ciclo. La prova ora dice: divisore misurato (confermato
per `<=`); reset da registro esatto con S8c-bis, salvo il registro che parte alto (prove C e D sopra: vale anche per
il sincronizzatore classico). Il diff non tocca `CONTROLLO.md` (`git diff --stat 95f13e0 HEAD`: 9 file, nessuno in
`controllo-piano/`). Chi legge solo il piano trova la stima vecchia. Correzione: una riga in N5 che rimanda a
`n5-clock/PROVA-DIVISORE.md` e aggiorna la parte sul reset.

### 3. BASSO (confidenza 9/10) — `prova-divisore/risultato.txt` r. 10-16: il blocco "primi 6 cicli" è del seme 5 ma sta dopo il seme 23, senza etichetta

Prova: rifatto `prova.py ... 23`: primi cicli `0 1 148 148 148 ...`; rifatto `prova.py ... 5`: `0 1 130 130 130 ...`,
che è quello scritto nel file. Il file non è l'uscita di un comando solo: è stato messo insieme a mano e chi lo legge
attribuisce quelle righe al seme 23. I numeri sono giusti. Correzione: scrivere "primi 6 cicli (seme 5)", oppure
salvare l'uscita intera di ogni seme.

## Audit dei casi limite (inline; Codex non installato)

- Banco: `scanf` fino alla fine dell'ingresso; `zip` taglierebbe senza dirlo se Verilator desse meno righe, ma
  `prova.py` stampa `cicli 10000`, quindi qui non succede. Nessun rilievo.
- Ciclo 0 e valori iniziali: spiegati e controllati (prova C).
- Stile dell'assegnazione del divisore: è il rilievo 1.
- Reset attivo basso, reset da logica combinatoria, divisori per 3: fuori dalla prova e detti dal documento o dal
  convertitore (che li ferma). Nessun rilievo.

## Nota non contata come rilievo (prova solo indiretta)

Il "secondo modo" del documento (r. 44-46, IEEE 1800-2017 §4.4-4.5) dice che lo standard porta allo stesso
risultato. Lo standard però dice anche che gli eventi della regione attiva si possono eseguire in qualsiasi ordine:
quando gli aggiornamenti NBA passano nella regione attiva, il processo di `posedge dv` e l'aggiornamento di `a`
stanno lì insieme, e allora l'ordine non sarebbe fissato. Cioè: Verilator mostra uno dei risultati permessi, non
l'unico. Fonti trovate: una bozza Accellera 2003 della semantica di SystemVerilog 3.1 ("The active region ... can
be processed in any order", https://accellera.org/images/eda/sv-ec/att-0836/01-schedSem-svLRM-v6.pdf) e un
articolo che cita il testo dello standard (arXiv 2502.19348, §5.1.4: "its events are allowed to execute in any
order", https://arxiv.org/pdf/2502.19348). Il testo del 2017 non l'ho letto: **non verificato**, quindi non conta.
Se è vero, il secondo modo resta una conferma debole ("permesso"), non indipendente ("obbligato"), e conviene una
seconda misura con un altro simulatore.

## Esito

```
Pre-Landing Review: 3 issues (0 critical, 3 informational)
  CRITICO 0, ALTO 0, MEDIO 1 (rilievo 1), BASSO 2 (rilievi 2 e 3)
Gate edits: none detected (0 listed, 0 read; a mano, gstack-gate-diff assente)
Voce esterna (Codex): non disponibile (not_installed): copertura mancante
```

**PULITO** (zero critici e zero alti provati). Il programma misura quello che il documento dice, e i numeri
coincidono con le uscite. Le conclusioni per la v1 seguono dai dati. Da correggere prima di usarle: la frase
generale del caso 1 e la strada v2 (rilievo 1).
