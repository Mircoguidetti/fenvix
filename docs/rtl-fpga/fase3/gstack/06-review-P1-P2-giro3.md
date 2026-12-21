# gstack `review` completa su P1-P2, giro 3 (rilettura delle correzioni del commit `f61eb465`)

- **Chi:** un'istanza di Claude (Opus 5.5) che esegue la skill gstack `review` (`~/.claude/skills/gstack/review/SKILL.md`
  v1.0.0, preambolo `45dd687aefbf`), modalità "full review" con `--all-specialists`. Ho ricevuto solo i file e la
  domanda. Non ho cambiato file del repo tranne questo rapporto; niente commit né push. `git status` pulito a fine prove.
- **Bersaglio:** commit `f61eb465` sul ramo `claude/agenti` (genitore `aab2f030`): `lab/rtl-fpga/fase3/modello/motore.cpp`,
  `test/test_v2.py`, `test/test_guasti_cpp.py`, `docs/rtl-fpga/fase3/P1-P2-modello-e-programmi-v2.md`. Su questi file
  `git diff f61eb465 HEAD` è vuoto (HEAD = `2f3325e2`). Rilievi di partenza: `05-review-P1-P2-giro2.md` (G1, G2) e
  `revisore-esterno-P1-P2-giro2.md` (M1, B1, B2, B3).
- **Domanda:** ogni correzione risolve il suo rilievo senza errori nuovi? Le prove nuove in `prova_fnxm_fatto_a_mano`
  provano quello che dicono? I numeri del documento sono veri?

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO** (tutti provati, sotto).

Le 4 correzioni (6 rilievi: G1 = M1, G2 = B3) risolvono il loro rilievo, provato con comandi. La prova nuova del
messaggio **fallisce sul `motore.cpp` di prima** e passa su quello nuovo. I numeri della tabella sono veri (rifatti
tutti, tranne la corsa completa di PicoRV32). Restano tre cose piccole:
- **H1 (BASSO):** il confine `Rn = R/2` (valore permesso) nel lettore C++ non ha prova: un guasto che lo rifiuta passa
  tutte le prove. È l'altro lato del confine di B1; c'era già prima del commit.
- **H2 (BASSO):** il commento nuovo in `test_v2.py` r. 248 dice "al ciclo 3"; la prova usa il ciclo 4.
- **H3 (BASSO):** il documento dice che la caduta della libreria è capitata "1 volta nei giri 1-2"; i rapporti dei
  giri 1 e 2 dicono 0 volte nel giro 1 e a ogni corsa (almeno 4 corse) nel giro 2.

## Come è girata la skill, e cosa ha saltato

| Passo della skill | Cosa è successo |
|---|---|
| Preambolo (`gstack-skill-start`) | fatto (`SKILL_START_PROTO: 1`, `TELEMETRY: off`). La skill ha chiesto se suggerire skill da sola: scelta la raccomandazione, **A, solo le quattro di base** (`proactive core`), *deciso da Claude, da rivedere*. |
| Step 1 (base, `gstack-review-log --start`, `gstack-review-precision select --all-specialists`, `gstack-gate-diff`) | fatto, base = `aab2f030` (genitore del bersaglio). Lo strumento confronta con HEAD, che contiene anche commit di altri lavori (fase3a, g0-u0): `DIFF_LINES: 1907`, 10 specialisti, `multi-agent`. Il bersaglio ha 37 righe di codice e prove. Ho guardato solo i file del bersaglio. Contributor mode: off (nessuna PR). |
| Step 1.5 (piano) | il piano sono i 6 rilievi del giro 2; ogni correzione è controllata contro il suo rilievo (tabella sotto). |
| Step 2 / 2.5 | lista `ACTIVE_CHECKLIST` applicata alle righe cambiate (confini e contratti, chiamanti di lato, gate integrity, prove). Nessuna PR, quindi nessun commento di bot. |
| Step 3.5 | `gstack-gate-diff`: `listed=2 eligible=1 inspected=1 unread=0 tagged={}`. L'unico pezzo è la prova di `test_v2.py` (r. 235-266): toglie l'`assert` vecchio sul messaggio e ne mette uno più stretto (nome del core vero, ciclo diverso da posizione e campi). Nessuna prova allentata. `banned-terms`: nessuna lista. |
| Step 3.6 (lezioni passate) | 2 lezioni (costo della porta N1; scritture del modo veloce): nessuna tocca queste righe. Aside/web: non usati (niente da cercare fuori). |
| Step 4 (passo critico) | fatto: rilievi H1, H2, H3. Giro di lato: gli altri messaggi del C++ che dicono "core" (r. 377, 386 con `fc_testo`; r. 449, 458 con il numero c) non sono cambiati dal commit. |
| Step 4.5 specialisti (10) | **non lanciati come agenti separati.** Nella sessione non c'è lo strumento Agent, e `claude -p` risponde "Claude Code isn't signed in inside this container" (provato oggi). Le liste dei 10 specialisti le ho applicate io nello stesso filo: H1 viene dalla lista *testing* (valori di confine), H2 da *maintainability* (commenti superati). **Non è una copertura indipendente.** |
| Step 4.7 (prove) | rifatte tutte le prove della tabella del documento; guasti miei su una copia in `/tmp/rev-f3-p1g3/repo/`. Due prove registrate con `gstack-qa-evidence` in `/tmp/rev-f3-p1g3/qa/.qa-evidence/001-002`. |
| Step 4.8 audit dei casi limite | fatto in linea (stesso motivo). Codex: `not_installed`; `gstack-outside-voice` vuole Codex, quindi non disponibile. Casi guardati: `fc_testo(p, e.core)` arriva solo dopo `limite(... e.core < nc)` (r. 192) e dopo che `p.fc` è pieno (sezione `CORE`), quindi non legge fuori; `Rn = 0` salta il ramo; `R` dispari (`R/2` intero) non cambia l'esito della prova R = 24. Nessun rilievo. |
| Step 5 (correzioni) | non fatte: il compito vieta di cambiare i file. Solo rapporto. |
| Step 5.8 (registro) | `gstack-review-log`: `issues_found`, 0 critici, 3 INFORMATIONAL, `completed: false` (specialisti non indipendenti). Audit dei casi limite: `clean`, `in-host`. |

## Prove rifatte (21/12, questa macchina)

Da `lab/rtl-fpga/fase3/modello`, dopo `source /home/claude/strumenti/ambiente.sh`, con
`python` = `/home/claude/strumenti/venv/bin/python`. Tutte con uscita 0.

| Riga del documento | Comando (come scritto) | Risultato mio | Dichiarato |
|---|---|---|---|
| test_modello v1 | `python test/test_modello.py` | 27 passate | 27 |
| test_modello v2 | `FNX_ISA=2 python test/test_modello.py` | 20 passate | 20 |
| test_v2 | `python test/test_v2.py` | 26 passate | 26 |
| test_isa | `python test/test_isa.py` | 7 passate | 7 |
| test_doppio | `python test/test_doppio.py`, `FNX_ISA=2 …` | 38 e 31 | 38 e 31 |
| test_corri | `python test/test_corri.py` | passata (48 / 224 / 28) | passata |
| fuzz v2 | `python test/test_fuzz.py 3000 1` | 2710 programmi, 515 senza errore, 290 rifiutati, 0 differenze | uguale |
| fuzz v1 | `FNX_ISA=1 python test/test_fuzz.py 1000 2` | **1000 programmi, 0 rifiutati**, 0 differenze | 0 differenze |
| guasti Python | `python test/test_guasti.py` | 80 su 80 presi | 80/80 |
| guasti C++ | `python test/test_guasti_cpp.py` | **101 su 101 presi, 0 facendo cadere la libreria**, 5 min 25 s (`/tmp/rev-f3-p1g3/guasti_cpp.txt`) | 101/101, 0 cadute nel giro 3 |
| corsa completa PicoRV32 | non rifatta, come chiesto | — | — |

I 3 guasti nuovi della lista sono presi: `v2: tetto Rn < R invece di R/2 nel lettore`,
`v2: messaggio con la posizione invece del core`, `v2: messaggio con il ciclo sbagliato` (righe 84-86 del log).

## Correzioni: confermate (con prova)

| Rilievo | Correzione | Prova che risolve |
|---|---|---|
| G1 = M1 (MEDIO), comando fuzz v1 | `FNX_ISA=1 python test/test_fuzz.py 1000 2` | Il comando dà 1000 programmi e 0 rifiutati (in v2 erano 891 e 109): è la v1. 0 differenze. |
| G2 = B3 (BASSO), "core X" = posizione | `fc_testo(p, e.core)` (r. 200) | Stesso testo "(f, c)" del Python e delle r. 377 e 386. Sicuro: `e.core < nc` è controllato a r. 192, prima. **La prova nuova sul `motore.cpp` di prima fallisce** con `file .fnxm: core 1 ciclo 4: …` (`/tmp/rev-f3-p1g3/test_nuovo_motore_vecchio.txt`); sul nuovo passa. |
| B1 (BASSO), guasto `Rn < R` non preso | file con R = 24, Rn = 16 | 16 è potenza di 2, sopra R/2 = 12 e sotto R: lo ferma solo il tetto R/2 (con `< R` il revisore del giro 2 l'aveva visto caricare). Il guasto `Rn < R` della lista ora è preso. Il messaggio controllato, `parametro Rn`, esce solo da r. 148. L'altro lato del confine resta senza prova: **H1**. |
| B2 (BASSO), ciclo e core coincidono con altri numeri | core (0, 3) al secondo posto; ADD al ciclo 4, posizione 1, riga 2 delle emissioni, campo a = 5 | Righe di emissione del file della prova (mio `dump.py`): `0 0 15 1 …` (SET di (0, 0)), `3 1 15 2 …`, `4 1 0 4 5 6 …` (ADD). Ciclo 4 ≠ riga 2 ≠ a 5 ≠ posizione 1. Guasti miei sulla copia (`/tmp/rev-f3-p1g3/mut.txt`): ciclo → numero della riga `i` **preso** (il messaggio dice "ciclo 2"); più i due della lista (posizione, campo a) presi. Il Python dà lo stesso core e ciclo (`core (0, 3) ciclo 4 ADD r1792, …`). |

Due guasti miei che la prova **non** prende, e che non conto come rilievi perché non sono errori verosimili:
`fc_testo(p, nc - 1)` (il core rotto è l'ultimo della lista) e `fc_testo(p, e.a % nc)` (5 % 2 = 1). La prova resta
buona per quello che dice: posizione, campo a, numero della riga e ciclo sono tutti diversi.

## Rilievi

### H1 — BASSO: il lettore C++ può rifiutare `Rn = R/2` (permesso) senza che nessuna prova se ne accorga

- **Dove:** `lab/rtl-fpga/fase3/modello/motore.cpp` r. 148:
  `limite(p.Rn == 0 || (p.Rn >= 1 && p.Rn <= p.R / 2 && (p.Rn & (p.Rn - 1)) == 0), "parametro Rn");`.
  Il documento (r. 15) dice "potenza di 2, 1..R/2".
- **Prova:** guasto `p.Rn <= p.R / 2 &&` → `2 * p.Rn < p.R &&` (rifiuta solo `Rn = R/2`), messo nella lista di
  `test_guasti_cpp.py` di una copia (`/tmp/rev-f3-p1g3/repo/`):
  ```
  NON PRESO REV M12 tetto 2*Rn < R
  test_guasti_cpp: 1 guasti non presi: ['REV M12 tetto 2*Rn < R']
  ```
  (`qa/.qa-evidence/002`, uscita 1). Non è un guasto equivalente (`/tmp/rev-f3-p1g3/m12.py`, file valido con R = 2048,
  Rn = 1024):
  ```
  giusto carica R=2048 Rn=1024: True
  guasto carica R=2048 Rn=1024: False file .fnxm: parametro Rn fuori dai limiti
  ```
  `prova_parametro_rn` prova Rn = 1024 solo con `T.MOD.Programma`, che non passa dal lettore `.fnxm`.
- **Perché BASSO:** c'era già prima del commit (non è un errore nuovo); un C++ che rifiuta troppo si vede subito
  appena si carica un programma così; i programmi veri usano Rn = 256.
- **Correzione proposta:** in `prova_fnxm_fatto_a_mano`, lo stesso file con Rn = R/2 (per esempio R = 2048, Rn = 1024)
  che **si carica**, e il guasto qui sopra nella lista di `test_guasti_cpp.py`.

### H2 — BASSO: il commento nuovo dice "ciclo 3", la prova usa il ciclo 4

- **Dove:** `lab/rtl-fpga/fase3/modello/test/test_v2.py` r. 248: `# secondo posto nella lista del file, al ciclo 3, con
  campo a = 5 …`. Le righe 257, 258 e 266 usano il ciclo 4 (`'core (0, 3) ciclo 4: '`).
- **Prova:** nel file della prova la ADD rotta è la riga `4 1 0 4 5 6 …` (ciclo 4, posizione 1); al ciclo 3 c'è la SET
  (`3 1 15 2 …`) (`/tmp/rev-f3-p1g3/dump.py`). Il documento, r. 69, dice giusto "ciclo 4".
- **Perché BASSO:** solo un commento; la prova è giusta.
- **Correzione proposta:** "al ciclo 4".

### H3 — BASSO: "1 volta nei giri 1-2" non corrisponde ai rapporti

- **Dove:** `docs/rtl-fpga/fase3/P1-P2-modello-e-programmi-v2.md` r. 37: "a volte è preso facendo cadere la libreria:
  1 volta nei giri 1-2, 0 nel giro 3".
- **Prova:** `04-review-P1-P2.md` r. 49 (giro 1): "97 su 97 presi, 0 cadute". `05-review-P1-P2-giro2.md` r. 59-64
  (giro 2): cade nella corsa completa e "in 2 corse su 2" (codice vecchio e nuovo). `revisore-esterno-P1-P2-giro2.md`:
  "rifatto 3 volte: cade sempre". La mia corsa di oggi: 0 cadute. Quindi: 0 nel giro 1, ogni corsa (almeno 4) nel
  giro 2, 0 nel giro 3.
- **Perché BASSO:** il numero che conta (101 su 101 presi) è vero, e anche "a volte"; sbaglia solo quante volte.
- **Correzione proposta:** "a volte è preso facendo cadere la libreria (giro 1: mai; giro 2: in tutte le corse dei
  revisori; giro 3: mai). Conta comunque come preso".

## Note (non sono rilievi)

- La sezione in cima al documento parla ancora solo del giro 1 ("rilette dal giro 2"); non cita numeri superati.
- Specialisti senza rilievi provati: sicurezza (nessun ingresso nuovo; `fc_testo` su un indice già controllato),
  prestazioni (cambia solo il testo di un errore), contratto e formato `.fnxm` (invariati, versione 2; nessun altro
  file legge il testo del messaggio: `grep "ISA v2, parti"` trova solo `motore.cpp`, `test_v2.py` e il documento),
  migrazione dati, macchine a stati e design (non toccati), semplificazione (niente da togliere), trasversale (nessuno).

## Conteggio del giro

Giro 3: CRITICO 0, ALTO 0, MEDIO 0, BASSO 3 (H1, H2, H3). Esito: **PULITO**. Le correzioni di H1-H3, se fatte, vanno
rilette da un revisore nuovo. Copertura che manca, dichiarata: i 10 specialisti e l'audit dei casi limite non sono
indipendenti (stesso filo, senza strumento Agent e senza `claude -p`); Codex non è installato; la corsa completa di
PicoRV32 non è rifatta (come chiesto).
