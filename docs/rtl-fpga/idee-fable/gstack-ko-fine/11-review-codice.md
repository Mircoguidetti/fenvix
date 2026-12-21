# Revisione del codice del knock-out fine (gstack `review`, full review, `--all-specialists`), 21/12/2026

Bersaglio: `lab/rtl-fpga/idee-fable/ko_fine.py`, `test_ko_fine.py`, `ko_fine_conto.sh` (file nuovi, non ancora in
git: `git status` li dà `??`), contro `docs/rtl-fpga/idee-fable/PIANO-KO-FINE.md` con le correzioni del giro 5.
Moduli usati da fuori e non toccati: `knockout.py`, `risveglio.py`, `due_rocket.py`, `base_stesso_compilatore.py`.
Dati della corsa vera letti (senza toccarli) in `/home/claude/dati`.

## Come è stata seguita la skill

- Skill: gstack `review` (garrytan/gstack, commit a7273c0, copia in `/home/claude/gstack/src/review/`). Letti
  `SKILL.md`, `sections/full-workflow.md`, `sections/edge-case-audit.md`, `checklist.md`, `specialists/*`.
- **Saltati, perché gli script non sono installati** (`~/.claude/skills/gstack/bin` non esiste):
  `gstack-skill-start`, `gstack-review-log`, `gstack-gate-diff` (Gate integrity: UNAVAILABLE, nessun file di test
  o CI modificato fuori dai tre nuovi), `gstack-review-precision`, `gstack-banned-terms`, `gstack-next-version`,
  learnings, Aside. Niente diff git: i file sono nuovi, letti interi.
- Specialisti (`--all-specialists`): lo strumento Agent non c'è in questa istanza, quindi le liste di
  reliability, testing, maintainability, simplification, performance, security, api-contract, data-migration,
  state-machines, cross-cutting, targeted sono state applicate a mano in un solo passaggio. Security,
  data-migration, api-contract, state-machines, targeted: nessun oggetto pertinente (script locale, niente rete,
  segreti, database o macchine a stati).
- Revisore esterno della skill (Codex, passo 4.8): `codex` non è installato (CODEX_MODE: not_installed). Il
  revisore esterno nuovo (altra istanza di Claude) va lanciato a parte, come da CLAUDE.md: questa revisione non lo
  sostituisce.
- Nessuna corsa pesante lanciata: solo il test e script piccoli in `/tmp/rev` (con `nice -n 19`).

## Controlli fatti (con risultato)

| # | Cosa | Comando / prova | Risultato |
| --- | --- | --- | --- |
| 1 | Test | `python -I test_ko_fine.py` | passa, uscita 0 |
| 2 | La traccia salvata è giusta (passo 2) | `/tmp/rev/c3.py C4`: rifatta con un metodo diverso (cambi fra cicli consecutivi come `knockout.traccia`, via `valuta()`, non `_fn`) | 27.240 valori, **0 diversi** da `tracce/C4.json` |
| 3 | A.fnx e B.fnx hanno gli stessi numeri (le tracce di B usano la mappa di A) | `diff` delle righe non `const`; `cmp A.ist.json B.ist.json` | identici |
| 4 | Il `.fnx` compilato è quello confrontato (passo 4 rifà la variante dallo spec) | `/tmp/rev/c4.py`: `da_spec(f, m, spec)` contro ogni `varianti/*.fnx` | 13 su 13 uguali |
| 5 | Secondo conto delle operazioni (passo 6) | `bash ko_fine_conto.sh /home/claude/dati` contro `conti.operazioni_senza_const` di `varianti.json` | 13 su 13 uguali (es. F_provato_F1 26.137, intero 29.399) |
| 6 | Le radici forzate di S' (`rad0 = ingr1`) gonfiano o sgonfiano F? | `/tmp/rev/c2.py`: F_tutto_F1 e F_provato_F1 rifatti senza `rad0` | operazioni, registri, ingressi e bit **identici** |
| 7 | Prova (b) del passo 1 | `compila-corsa.txt`: `COMPILA intero M1 12 sta 3954` | VCPL 3.954 come `risveglio-base.json` |
| 8 | k - 1 (passo 5) | `/tmp/rev/k/c5.py` con `due_rocket.misura` finto (sta da k = 6) | M1 prova 5…32, M2 prova 5…40: scende finché non sta più |
| 9 | Stessa formula di velocità nei due conti | lettura: `velocita` (`base_stesso_compilatore.py` r. 55-63) e awk (`ko_fine_conto.sh` r. 133-134): `n·(266//k)/vcpl` e `n/(k·vcpl)` | uguali |
| 10 | Base dei confronti | `cmd_conto` r. 411, awk r. 140: F2 contro `intero_F2`, il resto (Sp, Sp_vecchia, F1) contro `intero` | come il piano |
| 11 | Costanti rotte da C8 | `varianti.json` → `C8` | 0 in tutte e 4 le regioni |
| 12 | Controllo "niente logica fuori da S' e W tolta" e visita uguale a `knockout.knockout` | r. 252-257, eseguiti nella corsa (nessun errore in `costruisci-corsa.txt`) | passano |
| 13 | `memr` mai a costante, banco escluso | `candidati` r. 78-81 | giusto |

## Rilievi provati

Nessun CRITICO, nessun ALTO.

### 1. MEDIO — [INFORMATIONAL] (7/10) `ko_fine.py:371-373` e `:403-412` — una divergenza su C0-C7 non ferma niente

Il piano, passo 4: "Se C0-C7 divergono: errore e ci si ferma (vuol dire codice sbagliato)". `cmd_confronta`
scrive `primo_diverso` e va avanti senza errore; `cmd_conto` non legge mai `confronti/*.json` e calcola il guadagno
anche di una variante che diverge. Il controllo c'è ed è stampato (non è silenzioso), ma il fermo chiesto dal piano
no: un guadagno di una variante sbagliata uscirebbe in `conto.json` e dal secondo conto come se fosse buono.
Oggi non cambia niente: tutte le righe finite di `confronta-corsa.txt` dicono `None`. Correzione: in `cmd_conto`,
errore se una variante ha `primo_diverso` non `None` su A, B o C0-C7, e scrivere "non regge sul carico tenuto
fuori" se diverge solo C8.

### 2. BASSO — [INFORMATIONAL] (8/10) `ko_fine.py:242-244` e `:258-259` — il `reset` della cima conta come ingresso per l'host

Prova: `/tmp/rev/c1.py` → il valore %0 (`reset`, unico ingresso della cima) è fra le `radici` di tutte le 10
varianti costruite con `costruisci_variante` (Sp, Sp_F2, F_*, B1_*) e non in `Sp_vecchia`. Sp: 215 ingressi,
1.235 bit; Sp_vecchia: 214 ingressi, 1.234 bit, con le stesse 26.741 operazioni. `ingressi_di` (`knockout.py`
r. 175-176, 190) lo esclude ("gli ingressi della cima li ha già l'host"); il piano chiede la regola di
`ingressi_di` allargata. Effetto: +1 bit per ciclo e un'uscita `__ingresso_host` in più in ogni variante (sgonfia
di pochissimo il guadagno) e il "solo cambio di regola degli ingressi" (passo 5) mostra +1 bit che non viene dalla
regola. Correzione: in r. 243 escludere `a in {i for i, _n, _w in f.ingressi}`.

### 3. BASSO — [INFORMATIONAL] (8/10) `ko_fine.py:366-367` — `intero` e `Sp_vecchia` compilati ma non confrontati

Il piano, passo 4: "ogni FNX-IR che si compila (intero, …)". `cmd_confronta` salta `intero` e `Sp_vecchia`, che
`cmd_conto` compila e usa (r. 406). Effetto oggi nullo: `intero` = `knockout(f, m, ∅, {})`, che toglie solo
operazioni che nessuna radice legge (uguale per costruzione), e `Sp_vecchia` è la stessa chiamata di
`risveglio.py` r. 324, che l'ha confrontata su tutti i carichi il 17/12; il `.fnx` di oggi è quello del 17/12
(controllo 7). Correzione: confrontarle o scrivere nel risultato perché no.

### 4. BASSO — [INFORMATIONAL] (7/10) `ko_fine.py:52` — C8 entra nel conto "svegliata da quanti carichi"

`quanti` conta le sveglie su `RV.CARICHI`, C8 compreso, mentre C8 è il carico tenuto fuori. Prova
(`risveglio.json`): l'unica istanza con C8 fra i carichi è `Queue8_BundleMap_16` (C3, C7, C8), che resta a 2 anche
senza C8; le 5 di `W_uno` sono quelle del piano. Effetto oggi nullo; con altri carichi potrebbe spostare
un'istanza in F-provato. Correzione: contare solo `ALLENAMENTO`.

## Osservazioni senza voto (testing e semplificazione, consultive)

- Il test non prova `traccia`, `cmd_compila` (k - 1), `cmd_conto` e `ko_fine_conto.sh`; nel test nessuna logica
  tolta legge `reset`, quindi il rilievo 2 non si vede. Qui sono stati provati a mano (controlli 2, 5, 8).
- `ko_fine_conto.sh` stampa i due conti, ma il confronto con `varianti.json` e `conto.json` si fa a occhio.
- Il controllo del cono per B1 (r. 229, `cono(f, cw)`) è quello scritto nel piano, ma con 11.000 costanti il cono
  copre quasi tutto il chip, quindi prende pochi errori: la garanzia vera contro la "somma fuori da S' mandata
  all'host" viene da `rad0` (S' radici) e dal controllo 6. Non è un errore.

## Esito

Pre-Landing Review: 4 issues (0 critical, 4 informational). Voti del progetto: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO.
Gate edits: none (nessun test, CI o configurazione esistente modificati; `gstack-gate-diff` non installato).
**PULITO** (zero CRITICO e ALTO provati). Il MEDIO e i BASSI si correggono o si scrivono con il motivo, e la
correzione ripassa da un revisore nuovo. Manca il revisore esterno (Codex non installato): va lanciato a parte.
