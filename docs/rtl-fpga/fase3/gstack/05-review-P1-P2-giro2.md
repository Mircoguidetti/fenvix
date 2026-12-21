# gstack `review` completa su P1-P2, giro 2 (rilettura delle correzioni del commit `0d5084c4`)

- **Chi:** un'istanza di Claude (Opus 5.5) che esegue la skill gstack `review` (`~/.claude/skills/gstack/review/SKILL.md`
  v1.0.0, preambolo `45dd687aefbf`), modalità "full review" con `--all-specialists`. Ho ricevuto solo i file e la
  domanda. Non ho cambiato file del repo tranne questo rapporto; niente commit né push.
- **Bersaglio:** commit `0d5084c4` sul ramo `claude/agenti` (genitore `7d2cfc47`), file `lab/rtl-fpga/fase3/modello/motore.cpp`,
  `test/test_v2.py`, `test/test_guasti_cpp.py`, `lab/rtl-fpga/fase3/programmi/compila_v2.py`, `prova_v2.py`,
  `docs/rtl-fpga/fase3/PROGETTO-fase3.md`, `docs/rtl-fpga/fase3/P1-P2-modello-e-programmi-v2.md`. Su questi file
  `git diff --stat 0d5084c4 HEAD` è vuoto (HEAD = `aab2f030`). Rilievi di partenza: `04-review-P1-P2.md` (R1-R4) e
  `revisore-esterno-P1-P2-giro1.md` (B1-B3).
- **Domanda:** ogni correzione risolve il suo rilievo senza errori nuovi? Numeri e comandi del documento sono veri?
  Il nuovo messaggio d'errore del C++ è giusto e provato?

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO** (tutti e due provati, sotto).

Le 6 correzioni (7 rilievi, R3 = B2) risolvono il loro rilievo. Le ho provate con un comando, e dove c'era una prova
nuova l'ho fatta girare anche sul codice di prima, dove fallisce. I numeri della tabella sono veri. Restano due
cose aperte:
- **G1 (MEDIO):** il comando della riga "fuzz v1" non fa girare la v1. È lo stesso tipo di errore di R1, rimasto in
  una riga che la correzione di R1 non ha toccato.
- **G2 (BASSO):** il messaggio nuovo del C++ chiama il core con la sua posizione nel file `.fnxm`, non con il nome
  "(f, c)" che usano il Python e il resto del C++.

## Come è girata la skill, e cosa ha saltato

| Passo della skill | Cosa è successo |
|---|---|
| Preambolo (`gstack-skill-start`) | fatto (`SKILL_START_PROTO: 1`). La skill ha chiesto il consenso alla telemetria: **no**, `telemetry off` (il compito lo dice). |
| Step 1 (base, `gstack-review-log --start`, `gstack-review-precision select --all-specialists`) | fatto, con base = `7d2cfc47` (genitore del bersaglio). Lo strumento confronta con HEAD, che contiene anche commit di altri lavori (fase3a, verilator-veloce): `DIFF_LINES: 1465`, 10 specialisti, `multi-agent`. Il commit bersaglio è di 343 righe, di cui circa 20 di codice. Ho guardato solo i file del bersaglio. |
| Step 1.5 (piano) | il piano sono i rilievi di giro 1. Ogni correzione è controllata contro il suo rilievo (tabella sotto). |
| Step 2 / 2.5 | lista `ACTIVE_CHECKLIST` (confini e contratti, guardie allargate, chiamanti di lato, stato) applicata alle righe cambiate. Non c'è una PR, quindi non ci sono commenti di bot. |
| Step 3.5 (`gstack-gate-diff 7d2cfc47`) | `listed=5 eligible=3 inspected=3 unread=0`. I 3 pezzi sono RH-14 (`[skip ci]`) in commit di verilator-veloce, fuori dal bersaglio. Nel bersaglio le prove cambiano solo **aggiungendo** controlli (1 guasto e 2 casi in `test_v2`), nessuna è allentata. `banned-terms`: nessuna lista. `approval-classes`: non letto (base senza `origin/`). |
| Step 3.6 (lezioni passate) | 2 lezioni, nessuna tocca queste righe. La skill chiedeva se usare anche le lezioni degli altri progetti: scelta la raccomandazione, **sì** (`cross_project_learnings true`, *deciso da Claude, da rivedere*). |
| Step 4 (passo critico) | fatto, rilievi G1 e G2. |
| Step 4.5 specialisti (10) | **non lanciati come agenti separati**. Nella sessione non c'è lo strumento Agent, e `claude -p` risponde "Claude Code isn't signed in inside this container" (provato). Le liste di sicurezza, prestazioni, contratto API e formato, migrazione dati, macchine a stati, testing, manutenibilità, semplificazione e trasversale le ho applicate io nello stesso filo. **Non è una copertura indipendente.** |
| Step 4.7 (prove) | rifatte tutte le prove della tabella del documento. Prove mie in `/tmp/rev-f3-p1g2/`, 3 registrate con `gstack-qa-evidence` in `/tmp/rev-f3-p1g2/qa/.qa-evidence/001-003`. |
| Step 4.8 audit dei casi limite | fatto in linea (stesso motivo). Codex: `not_installed`. Il revisore esterno della skill (`gstack-outside-voice`) vuole un modello di un'altra famiglia, quindi qui non è disponibile. |
| Step 5 (correzioni) | non fatte: il compito vieta di cambiare i file. Solo rapporto. |
| Step 5.8 (registro) | `gstack-review-log` scritto con `issues_found`, 2 INFORMATIONAL, `completed: false` (specialisti non indipendenti). Audit dei casi limite: `clean`, `in-host`. |

## Prove rifatte (21/12, questa macchina)

Comandi lanciati da `lab/rtl-fpga/fase3/modello`, dopo `source /home/claude/strumenti/ambiente.sh`, con
`python` = `/home/claude/strumenti/venv/bin/python`.

| Riga del documento | Comando (come scritto) | Risultato mio | Dichiarato |
|---|---|---|---|
| test_modello v1 | `python test/test_modello.py` | 27 passate, uscita 0 | 27 |
| test_modello v2 | `FNX_ISA=2 python test/test_modello.py` | 20 passate | 20 |
| test_v2 | `python test/test_v2.py` | 26 passate | 26 |
| test_isa | `python test/test_isa.py` | 7 passate | 7 |
| test_doppio | `python test/test_doppio.py`, `FNX_ISA=2 …` | 38 e 31 | 38 e 31 |
| test_corri | `python test/test_corri.py` | passata (48 / 224 / 28) | passata |
| fuzz v2 | `python test/test_fuzz.py 3000 1` | 2710 programmi, 515 senza errore, 0 differenze | uguale |
| fuzz v1 | `python test/test_fuzz.py 1000 2` | **891 programmi v2**, 109 rifiutati, 0 differenze (vedi G1) | "0 differenze" (v1) |
| guasti Python | `python test/test_guasti.py` | 80 su 80 presi | 80/80 |
| guasti C++ | `python test/test_guasti_cpp.py` | **98 su 98 presi, 1 facendo cadere la libreria** (`casella fuori tabella non controllata`, segnale 11), 5 min 10 s | uguale |
| corsa completa PicoRV32 | (non rifatta, come chiesto) | log dell'autore `/tmp/p2_pico.log`: 621.533 cicli uguali, firmware `ok`, fine 3331305460, 8.148 Vcycle/s | uguale ("circa 8.100") |

Sulla caduta della libreria: il documento di prima diceva "0 crash", e il giro 1 aveva scritto "0 cadute". Ho fatto
girare lo stesso guasto anche sul codice di **prima** del commit (`git archive 51380658`, in
`/tmp/rev-f3-p1g2/vecchio/`): anche lì la libreria cade (segnale 11), in 2 corse su 2, e così anche sul codice nuovo.
Quindi il "1 facendo cadere la libreria" di adesso è vero, e lo "0 crash" di prima era sbagliato. Il guasto conta
comunque come preso, come vuole `test_guasti_cpp`: nessuna prova passa.

## Correzioni: confermate (con prova)

| Rilievo | Correzione | Prova che risolve |
|---|---|---|
| R1 (MEDIO), comandi `pytest` | tabella con `python test/NOME.py` | Le righe di R1 sono giuste: test_modello, test_v2, test_isa, test_corri (tabella sopra). Una riga che R1 non citava ha ancora lo stesso difetto: vedi **G1**. |
| R2 (BASSO), `prova_v2` esce con 0 | `if not uguale: raise SystemExit(1)` (r. 126) | `prova_v2.py /tmp/prova_pico/pico.fnx --pico …/firmware.bin --cicli 50` stampa "DIVERSO" ed esce con **1**. Il giro 1 aveva misurato 0 (`/tmp/rev-f3-p1g2/prova_v2_cicli50.txt`). Adesso fa come l'originale `fase2/modello/prova_pico_cpp.py`. Senza `--pico` non cambia niente. |
| R3 = B2 (BASSO), tetto Rn ≤ R/2 nel C++ senza prova | in `prova_fnxm_fatto_a_mano` un file con Rn = R; guasto nuovo | Il guasto `v2: tetto Rn <= R/2 tolto nel lettore` è **preso** con le prove nuove. Con il `test_v2.py` di prima (copia in `vecchio/`) è **NON PRESO** (`guasto_R3_con_test_vecchi.txt`). Con R = 2.048, Rn = R è l'unica potenza di 2 in (R/2, R]: il caso basta. |
| R4 (BASSO), il C++ non dice core e ciclo | `throw` con "core X ciclo Y" (r. 199-201) | La condizione è la stessa di prima: `limite(ok, …)` lancia quando `!ok`, cioè esattamente `if (!(…)) throw`. Quindi la guardia non è allargata. La prova nuova passa sul codice nuovo e **fallisce** sul `motore.cpp` di prima (`R4_test_nuovo_motore_vecchio.txt`). Core e ciclo ci sono, ma il core ha un nome diverso da quello del resto del modello: vedi **G2**. |
| B1 (BASSO), commento di `ErroreParti` | commento riscritto | Il commento è giusto per il caso misurato: `registri.ripara` (r. 69-100) conta con `pianifica(…, solo_conto=True)` → `_conta_registri` v1. Se il conto v1 sta in 2.048 esce dal ciclo al primo giro senza spostare niente, e la ricompilazione dà di nuovo `ErroreParti`. Nota sotto. |
| B3 (BASSO), riga citata in PROGETTO §2 | percorso dell'originale r. 7-9 e della copia r. 12-14 | `sed -n 7,9p fase2/modello/motore.cpp` e `sed -n 12,14p fase3/modello/motore.cpp` danno la stessa frase ("le scritture di un ciclo si applicano quando tutti i core hanno eseguito quel ciclo"). |

Altre righe nuove del documento, controllate: le intestazioni dei rilievi di giro 1 (1 MEDIO + 3 BASSO; 3 BASSO)
sono uguali ai due rapporti. P2: k 8, toro 3×3, VCPL 587, al massimo 163 registri, pipeline fino a r118, SEND fino a
r1835 (rifatto con la corsa da 50 cicli). Corsa completa: uguale al log.

## Rilievi

### G1 — MEDIO: il comando della riga "fuzz v1" fa girare la v2

- **Dove:** `docs/rtl-fpga/fase3/P1-P2-modello-e-programmi-v2.md` r. 35:
  `| fuzz v1 | \`python test/test_fuzz.py 1000 2\` | 0 differenze |`.
- **Prova:** `test/test_fuzz.py` r. 29: `VERSIONE = int(os.environ.get('FNX_ISA', '2'))`. Senza `FNX_ISA` la prova
  è quindi v2. Il comando scritto (cattura `qa/.qa-evidence/002`):
  ```
  $ python test/test_fuzz.py 1000 2
  test_fuzz (seme 2): {'programmi': 891, ..., 'rifiutati': 109}, nessuna differenza fra i due modelli
  ```
  I 109 rifiutati sono la regola delle parti, che esiste solo in v2. La v1 vera:
  ```
  $ FNX_ISA=1 python test/test_fuzz.py 1000 2
  test_fuzz (seme 2): {'programmi': 1000, ..., 'rifiutati': 0}, nessuna differenza fra i due modelli
  ```
  (`/tmp/rev-f3-p1g2/fuzz_v1_senza_env.txt`, `fuzz_v1_FNX_ISA1.txt`). La riga c'è dal commit `51380658`, e la
  correzione di R1 non l'ha toccata.
- **Perché MEDIO:** è lo stesso motivo di R1. Chi rifà la prova seguendo il documento crede di aver ricontrollato la
  v1, e invece rifà un pezzo della v2, con il risultato verde. Non è ALTO perché il numero dichiarato è vero: la v1,
  fatta girare bene, dà 0 differenze.
- **Correzione proposta:** `FNX_ISA=1 python test/test_fuzz.py 1000 2`, con esito "1000 programmi, 0 differenze".

### G2 — BASSO: nel messaggio nuovo del C++ "core X" è la posizione nel file, non il nome del core

- **Dove:** `lab/rtl-fpga/fase3/modello/motore.cpp` r. 200:
  `throw Errore{"file .fnxm: core " + std::to_string(e.core) + " ciclo " + ...`. Qui `e.core` è la posizione del core
  nella lista `CORE` del file (`esporta.py` r. 25: "indice del core = posizione nel documento").
- **Prova (controesempio):** `/tmp/rev-f3-p1g2/messaggio_core.py` (cattura `qa/.qa-evidence/003`) prende un programma
  v2 con due core, (0, 0) e (0, 3), in un toro 2×2. Poi mette a mano, nel `.fnxm`, un `SET` del core (0, 3) nella parte
  della rete:
  ```
  C++   : file .fnxm: core 1 ciclo 1: registro di un'emissione (ISA v2, parti) fuori dai limiti
  Python: core (0, 3) ciclo 1 SET r1792, #7: la pipeline scrive solo nella parte della pipeline (registri 0-1791, ISA v2)
  ```
  "core 1" è un altro core del toro. Il resto del C++ dice "(f, c)" con `fc_testo(p, core)` (r. 104-106, usato alle
  r. 377 e 386; il commento a r. 51 dice "come modello_rif"), oppure il numero c (r. 449, 458). La prova nuova
  (`test_v2.py` r. 238-243) usa un solo core, in posizione 0 = (0, 0): così non distingue i due nomi.
- **Perché BASSO:** il file viene comunque rifiutato. Il messaggio esce solo con un `.fnxm` fatto a mano, perché
  `esporta` scrive solo programmi già controllati da `modello_rif`. Ma indica il core sbagliato, e la riga 16 del
  documento ("Errore con core e ciclo, nel Python e nel C++") fa pensare allo stesso nome del Python.
- **Correzione proposta:** `"file .fnxm: core " + fc_testo(p, e.core) + " ciclo " + …`. È sicuro: `p.fc` è già pieno
  e `e.core < nc` è controllato a r. 192. Nella prova serve un core che non sia in posizione 0, per esempio il
  programma del controesempio, con il controllo `'core (0, 3) ciclo 1:' in msg`.

## Note (non sono rilievi)

- **B1, commento:** "non sposta niente" vale quando il conto v1 sta in 2.048 registri, cioè nel caso misurato. Se
  anche il conto v1 superasse 2.048, `ripara` sposterebbe alberi per la v1. Il programma uscito passerebbe comunque
  da `alloca_v2` e da `modello_rif`, quindi "mai un programma sbagliato" resta vero. Questo caso non l'ho provato.
- La riga della corsa completa non scrive `--uscita /tmp/pico_v2`, che c'è nel log dell'autore (righe "scritto …").
  Non cambia i numeri.
- Specialisti senza rilievi provati:
  - sicurezza: nessun ingresso nuovo; `std::to_string` su interi già controllati;
  - prestazioni: la condizione e il ramo sono gli stessi, solo il testo dell'errore cambia;
  - formato `.fnxm`: invariato, versione 2. L'unico che legge il testo è `test_v2` r. 231 (`'ISA v2, parti'`), che c'è ancora;
  - macchine a stati: nessun cambio;
  - test: le prove nuove passano dal rosso al verde (sopra), nessuna è allentata.

## Conteggio del giro

Giro 2: CRITICO 0, ALTO 0, MEDIO 1 (G1), BASSO 1 (G2). Esito: **PULITO**. Le correzioni di G1 e G2, se fatte, vanno
rilette da un revisore nuovo. Copertura che manca, dichiarata: i 10 specialisti e l'audit dei casi limite non sono
indipendenti (stesso filo, senza strumento Agent e senza `claude -p`); Codex non è installato; la corsa completa di
PicoRV32 non è rifatta (come chiesto).
