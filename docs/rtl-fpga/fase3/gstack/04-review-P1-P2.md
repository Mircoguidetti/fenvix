# gstack `review` completa su P1-P2 (modello v2 e programmi v2), giro 1

- **Chi:** un'istanza di Claude (Opus 5.5) che esegue la skill gstack `review` (gstack in `~/.claude/skills/gstack`,
  `review/SKILL.md` v1.0.0, preambolo `45dd687aefbf`), modalità "full review" con `--all-specialists`. Ho ricevuto
  solo i file e la domanda.
- **Bersaglio:** commit `51380658` sul ramo `claude/agenti` (nessun cambio dopo il commit su questi file:
  `git diff --stat 51380658 HEAD` vuoto). File: `lab/rtl-fpga/fase3/modello/` (`modello_rif.py`, `isa.py`,
  `motore.cpp`, `veloce.py`, `esporta.py`, `corri.cpp`, `test/*`), `lab/rtl-fpga/fase3/programmi/compila_v2.py` e
  `prova_v2.py`, `docs/rtl-fpga/fase3/P1-P2-modello-e-programmi-v2.md`. Copie confrontate con gli originali di
  `fase2/` con `diff -u` (file in `/tmp/rev-f3-p1/d_*.diff`).
- **Contratto usato:** `docs/rtl-fpga/contratti/ISA.md` v2 (§1, §2 punto 5, §4, §8, §9), `PROGETTO-fase3.md` §2 e §3
  (P1, P2), `n4-memoria/BANCO-DIVISO.md` (solo per Rn = 256).

## Come è girata la skill, e cosa ha saltato

| Passo della skill | Cosa è successo |
|---|---|
| Preambolo (`gstack-skill-start`) | fatto. Ha chiesto il consenso alla telemetria: **no, non attivata** (manderebbe dati fuori dalla macchina; *deciso da Claude, da rivedere*). |
| Step 1 (ramo, base, `gstack-review-precision select --all-specialists`) | fatto, base = `51380658^`. Modo scelto dallo strumento: `multi-agent`, 10 specialisti + audit dei casi limite come sotto-agente. |
| Step 1.5 (piano) | il piano è `PROGETTO-fase3.md` P1 e P2: controllato punto per punto (sotto, "Confermati"). |
| Step 2 / 2.5 | checklist letta e applicata (passo 1 e 2). Nessuna PR, quindi niente commenti di bot. |
| Step 3.5 (`gstack-gate-diff`) | fatto: `listed=12 eligible=12 inspected=12 unread=0`, tutti file nuovi (RH-13/RH-14). Le modifiche alle prove rispetto agli originali le ho lette a mano (sotto). |
| Step 3.6 (lezioni passate) | 2 lezioni; applicata `modello-cpp-veloce-scrive-subito` (la traccia del modo veloce deve calcolare il ciclo visibile): verificata, vedi C3. |
| Step 4.5 specialisti (10) | **SALTATO come sotto-agenti indipendenti:** in questa sessione non c'è lo strumento Agent e `claude -p` risponde "Claude Code isn't signed in inside this container". Ho applicato io, nello stesso filo, le liste di testing, sicurezza, prestazioni, contratto API/formato, macchine a stati, manutenibilità e semplificazione. **Non è copertura indipendente**: va data dal revisore esterno. |
| Step 4.7 (prove) | rifatte tutte le prove dichiarate più prove mie (sotto). |
| Step 4.8 audit dei casi limite | fatto in linea (non come sotto-agente, stesso motivo). Codex: `CODEX_MODE: not_installed`. |
| Step 5 (correzioni) | non fatte: il compito vieta di cambiare file del repo. Solo rapporto. |
| Registro gstack | `gstack-review-log` scritto con `completed: false` (specialisti non indipendenti). |

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSO** (tutti provati, sotto). Il porting alla v2 e la traccia per ciclo
sono corretti rispetto al contratto e uguali fra Python e C++; le prove dichiarate reggono (i numeri sì, i comandi
`pytest` del documento no: R1); `compila_v2` rispetta le due parti e lascia intatto il compilatore originale.

## Prove rifatte (21/12, questa macchina; da `lab/rtl-fpga/fase3/modello`)

| Prova | Comando | Risultato mio | Dichiarato |
|---|---|---|---|
| test_modello v1 | `python test/test_modello.py` | 27 passate | 27 |
| test_modello v2 | `FNX_ISA=2 python test/test_modello.py` | 20 passate | 20 |
| test_v2 | `python test/test_v2.py` | 26 passate | 26 |
| test_isa | `python test/test_isa.py` | 7 passate | 7 |
| test_doppio v1 / v2 | `python test/test_doppio.py`, con `FNX_ISA=2` | 38 / 31 | 38 / 31 |
| test_corri | `python test/test_corri.py` | passata (48 senza errore, 224 con errore, 28 rifiutati) | passata |
| fuzz v2 | `python test/test_fuzz.py 3000 1` | 2710 programmi, 515 senza errore, 0 differenze | uguale |
| fuzz v1 | `FNX_ISA=1 python test/test_fuzz.py 1000 2` | 1000 programmi, 0 differenze | 0 differenze |
| guasti Python | `python test/test_guasti.py` | 80 su 80 presi | 80/80 |
| guasti C++ | `python test/test_guasti_cpp.py` | 97 su 97 presi, 0 cadute (4 min 54 s) | 97/97 |
| P2 PicoRV32 | `prova_v2.py /tmp/prova_pico/pico.fnx --cicli-rif 300` | sha256 42c73f1085104117, v1 k 8 toro 3×3 VCPL 587 max 163 registri; v2 stesso k, VCPL, istruzioni; pipeline fino a r118, SEND fino a r1835; 300 cicli uguali all'interprete | uguale (3000 cicli) |

`python` = `/home/claude/strumenti/venv/bin/python`. Prove mie in più (in `/tmp/rev-f3-p1/`):
- `controlla_parti.py`: decodifica il `.fnxp.bin` v2 di PicoRV32 con l'`isa.py` **originale** della fase 2 (senza
  `modello_rif`) e controlla la regola v2 istruzione per istruzione: 2.447 istruzioni, 263 `SEND`, **0 violazioni**,
  `rd` della pipeline al più 118, `#rd` dei `SEND` almeno 1.792. Il mio file e quello dell'autore
  (`/tmp/pico_v2.fnxp.bin`) sono identici (`cmp`).
- `conta_traccia.py`: nel fuzz v2 il confronto Python/C++ della traccia ha coperto, nel primo Vcycle (controllato)
  4.680 'p', 574 'n', 118 'm', 69 'x'; nei Vcycle veloci 12.582 'p', 1.531 'n', 265 'm', 135 'x'.
- `guasti_extra.py`: 8 guasti miei nel C++, con lo stesso giro di prove di `test_guasti_cpp`: 7 presi, 1 non preso (R3).
- Il log della corsa completa dell'autore (`/tmp/p2_pico.log`) dice 621.533 cicli uguali all'interprete e firmware
  `ok` come in fase 1 (RIPORTATO: non l'ho rifatta, il compito dice di non rifare la corsa completa).

## Confermati (con prova)

- **C1. Regola v2 nel Python** (`modello_rif.py` r. 72-83 e 126-133): `isa` 1 o 2; v2 vuole `Rn` intero, potenza di 2,
  1 ≤ Rn ≤ R/2; v1 rifiuta `Rn`. `SEND` con `#rd` < R − Rn: errore; ogni istruzione che scrive `rd` (tutte tranne
  `SEND`, `XSEND`, `LST`, `NOP`, `SENZA_RD` r. 36) con `rd` ≥ R − Rn: errore, con core, ciclo e istruzione. L'host
  scrive in tutte e due le parti (prova `prova_letture_e_host_in_tutte_e_due_le_parti`). Uguale a ISA §1, §2 punto 5,
  §8. `test_v2` controlla che le istruzioni con `rd` siano 22 (tutte quelle di `isa.csv` tranne le quattro).
- **C2. Regola v2 nel C++** (`motore.cpp` r. 147-148 e 197-200): stesso controllo al caricamento, quindi vale nei due
  modi; `esporta.py` scrive `Rn` (0 per v1) e il formato `.fnxm` passa alla versione 2. Guasti presi, più il mio M5
  (confine `<` → `<=`).
- **C3. Traccia uguale al contratto del banco** (PROGETTO §2): 'p' (pipeline e `LLD`) e 'm' (`LST` con predicato 1) e
  'x' visibili a t + L, 'n' (arrivo di `SEND`, sul core di arrivo) a t + L + h + 1. Nel modo veloce il C++ calcola il
  ciclo dal programma (`e.arrivo` = t + L + h, r. 267-269, stessa formula del toro di ISA §4) e non lo prende dal
  momento in cui scrive: è la lezione passata applicata. Python e C++ (due modi) uguali nel fuzz (numeri sopra),
  in `prova_traccia_cicli` (toro 3×2, h = 3 e h = 0, primo e secondo Vcycle) e in `prova_traccia_xsend`. Guasti miei
  presi: M1 valore di `XSEND` (primo Vcycle), M2 ciclo di `LST` (primo Vcycle), M3 core di partenza al posto di quello
  di arrivo, M4 indirizzo di `LST`, M6 indice della casella al posto del numero, M8 h senza giro del toro.
- **C4. Le prove v1 riscritte per la v2** (`test_v2.py`, le 7 di `V1_SOLO`): confrontate con gli originali funzione per
  funzione; cambiano solo i registri dei `SEND` (+1.792) e, dove la v2 rende impossibile il caso (un `SEND` e la
  pipeline sullo stesso registro), il caso è sostituito da due `SEND`. In modo v1 le prove originali girano ancora
  (27 passate). Unica riduzione: in `prova_rete_collisioni` v2 manca il secondo caso "non è nel programma" (core 1);
  la regola resta presa dal guasto Python `SEND verso un core non nel programma`. Non è un rilievo.
- **C5. `compila_v2` rispetta le due parti** (`compila_v2.py` r. 60-100): pipeline (valori `op`, padroni, costanti,
  ingressi) in 0..R − Rn − 1, rete (arrivi `invio` e copie) in R − Rn..R − 1, con la stessa scansione lineare
  dell'originale (`calendario._alloca` r. 278-320) dentro ogni parte; un valore in tutte e due le parti ferma la
  compilazione. Provato da `controlla_parti.py` (0 violazioni) e dal modello v2 che accetta il programma.
- **C6. Il compilatore originale resta intatto:** `git status` pulito in `fase2/`, ultimo commit su
  `fase2/compilatore`, `motore`, `modello` del 18/12 (`924dc4a9`); il commit `51380658` non tocca `fase2/`.
  `calendario._registri` è rimesso a posto anche dopo un errore (prova: `compila(None)` → `AttributeError`, poi
  `CAL._registri is ORIGINALE` → `True`). `calendario.pianifica` cerca `_registri` nel modulo, quindi la sostituzione
  vale solo dentro la chiamata.
- **C7. P2, stesso calendario:** `prova_v2.py` compila v1 e v2 nello stesso processo, sullo stesso FNX-IR (sha256
  scritto), v2 con il k della v1; controlla k, toro, VCPL e la sequenza (ciclo, istruzione, campi che non sono
  registri) core per core. Rifatto: uguale.

## Rilievi

### R1 — MEDIO: i comandi `pytest` del documento non fanno girare nessuna prova

- **Dove:** `docs/rtl-fpga/fase3/P1-P2-modello-e-programmi-v2.md` r. 24-27 e 29.
- **Prova:** le prove sono funzioni `prova_*` con un `__main__` proprio, e pytest cerca `test_*`:
  ```
  $ python3 -m pytest -q -p no:cacheprovider test/test_modello.py
  no tests ran in 0.04s
  exit pytest: 5
  ```
  Uguale per `test_v2.py`, `test_isa.py`, `test_corri.py`. Nel venv del progetto pytest non c'è nemmeno
  (`/home/claude/strumenti/venv/bin/python: No module named pytest`). I numeri della tabella sono giusti, ma si
  ottengono solo con `python test/NOME.py` (tabella "Prove rifatte" sopra).
- **Perché MEDIO:** chi rifà le prove seguendo il documento ottiene "nessuna prova" invece di 27, 20, 26, 7 e
  "passata": il documento dei risultati non si può ricontrollare così com'è.
- **Correzione proposta:** nella tabella scrivere `python test/test_modello.py`, `FNX_ISA=2 python test/test_modello.py`,
  `python test/test_v2.py`, `python test/test_isa.py`, `python test/test_corri.py`.

### R2 — BASSO: `prova_v2.py` esce con 0 quando il firmware è DIVERSO e la corsa arriva al tetto dei cicli

- **Dove:** `lab/rtl-fpga/fase3/programmi/prova_v2.py` r. 126: `if not uguale and cicli < a.cicli: raise SystemExit(1)`.
  L'originale (`fase2/modello/prova_pico_cpp.py` r. 102-103) esce con 1 a ogni differenza.
- **Prova:**
  ```
  $ python fase3/programmi/prova_v2.py /tmp/prova_pico/pico.fnx --pico /tmp/prova_pico/fw/firmware.bin --cicli 50
  ...
  firmware: {'testo': '', 'fine': None, 'cicli': 50}; fase 1: {...'cicli': 621533}: DIVERSO
  EXIT=0
  ```
  È lo stesso ramo del caso vero: con il tetto predefinito (1.000.000 > 621.533), se il firmware non arriva mai a
  "ok", `cicli` = `a.cicli` e il programma esce con 0 scrivendo "DIVERSO".
- **Perché BASSO:** uno stato diverso dall'interprete ferma già la corsa con un errore a ogni ciclo (r. 112-113), quindi
  resta scoperto solo un firmware che non finisce con stato uguale all'interprete; e "DIVERSO" è stampato.
- **Correzione proposta:** uscire con 1 quando il firmware è diverso e la corsa non è stata accorciata apposta (per
  esempio solo se `--cicli` non è stato dato, o con un'opzione `--parziale`).

### R3 — BASSO: il tetto Rn ≤ R/2 nel lettore C++ non ha una prova che lo prenda

- **Dove:** `lab/rtl-fpga/fase3/modello/motore.cpp` r. 148 (`p.Rn <= p.R / 2`).
- **Prova:** guasto mio M7 (`p.Rn <= p.R / 2` → `p.Rn <= p.R`) con lo stesso giro di prove di `test_guasti_cpp`
  (`test_doppio`, `test_v2`, fuzz 3000 semi 11 e 12): `NON PRESO M7 Rn C++ fino a R` (`/tmp/rev-f3-p1/guasti_extra.txt`).
  `prova_fnxm_fatto_a_mano` prova solo Rn = 3 (non potenza di 2), e il guasto `v2: Rn non controllato nel lettore`
  toglie solo quella parte.
- **Perché BASSO:** il caricamento normale passa prima da `modello_rif.Programma`, che il tetto lo controlla (guasto
  Python `v2: Rn oltre R / 2 accettato` preso); il controllo C++ serve solo per un `.fnxm` fatto a mano (anche `corri`).
  Va contro la regola del progetto "nessun controllo senza una prova che lo prende".
- **Correzione proposta:** in `prova_fnxm_fatto_a_mano` aggiungere un file con Rn = 2.048 (o R) e controllare che non
  si carichi con `parametro Rn` nel testo.

### R4 — BASSO: "Errore con core e ciclo" vale per il Python, non per il C++

- **Dove:** `docs/rtl-fpga/fase3/P1-P2-modello-e-programmi-v2.md` r. 15; `motore.cpp` r. 199 e r. 136-137.
- **Prova:** nel C++ la regola passa da `limite(...)`, che scrive solo
  `file .fnxm: registro di un'emissione (ISA v2, parti) fuori dai limiti` (r. 137), senza core né ciclo;
  `prova_fnxm_fatto_a_mano` controlla proprio questo testo (`'ISA v2, parti' in ...`). Il Python scrive core, ciclo e
  istruzione (prova `'core (0, 0) ciclo 2 ADD r1792'`).
- **Correzione proposta:** nel documento "errore con core e ciclo nel Python; nel C++ errore del lettore (solo per un
  file fatto a mano)", oppure aggiungere core e ciclo al messaggio del C++.

## Note (non sono rilievi: niente da correggere per questo giro, o fuori dal bersaglio)

- Il documento dice "Corsa completa del firmware: in corso" e "3000 cicli"; il log dell'autore `/tmp/p2_pico.log`
  dice già 621.533 cicli uguali e firmware `ok` (RIPORTATO, non rifatto). Va aggiornato con la corsa, come scritto.
- `compila_v2.py` non ha prove automatiche né guasti: è provato solo da `prova_v2.py` (un minuto di compilazione di
  PicoRV32) e dal modello v2 che ricontrolla il programma. *Consiglio*, non difetto.
- `compila_v2` sostituisce `_registri` ma non `_conta_registri` (r. 175 di `calendario.py`): se una parte non bastasse
  (`ErroreParti`), il riparto dei registri del compilatore conterebbe con la regola v1. Oggi su PicoRV32 non
  succede (registro più alto r118 nella pipeline, r1835 nella rete, entro le due parti); se succedesse, fallirebbe
  con un errore, non in silenzio. Il ramo `ferma=False` di `alloca_v2` non è
  usato. *Consiglio*.
- `ISA.md` (intestazione) indica ancora come codice di riferimento i file della fase 2 (v1); per la v2 il modello è la
  copia in `fase3/`. Il contratto ha un padrone diverso e questo thread non lo deve cambiare (PROGETTO §1): da passare
  al padrone, non da correggere qui.
- Specialisti senza rilievi provati: sicurezza (nessun `shell=True`; `g++` con lista di argomenti; scrittura
  atomica con `os.replace`), prestazioni (con la traccia spenta solo un `if` per istruzione; 7.576-8.649 Vcycle/s su
  PicoRV32 nelle mie corse), formato (`.fnxm` versione 2 rifiutata dal C++ della fase 2 e viceversa, con errore),
  macchine a stati (nessun cambio alla macchina "rotta dopo un errore").

## Conteggio del giro

Giro 1: CRITICO 0, ALTO 0, MEDIO 1 (R1), BASSO 3 (R2, R3, R4). Esito del giro: **PULITO**. Le correzioni di R1-R4,
se fatte, vanno rilette da un revisore nuovo (regola di `CLAUDE.md`). Copertura mancante dichiarata: specialisti
e audit dei casi limite non indipendenti (stesso filo), Codex non installato.
