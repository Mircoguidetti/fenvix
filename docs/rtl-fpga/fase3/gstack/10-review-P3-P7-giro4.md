# gstack `review` completa su P3-P7, giro 4 (correzione del giro 3), 21/12/2026

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, Verilator 5.054, 4 core, 21/12, log e programmi in `/tmp/gstack-p8-giro4/`):**
  - lettura riga per riga del commit `b83e8d1e` rispetto a `278adc52` sui file del bersaglio (su `lab/rtl-fpga/fase3`
    e `docs/rtl-fpga/fase3` il commit tocca solo `banco.cpp`, `rtl.py`, `test_guasti_rtl.py`, `test_n1.py`,
    `CL-bozza.md`, `P3-P7-core-rtl.md` e i due rapporti del giro 3; `git diff b83e8d1e HEAD` su quelle cartelle è
    vuoto), e lo stato finale di `fnx_macchina.sv` (porta dell'host per intero), `banco.cpp` (porta, `corri_rtl`,
    `br_comando_in_corsa`, `confronta_stato`), `rtl.py`, `test_n1.py`, `test_guasti_rtl.py`, contro `CL-bozza.md`;
  - tutte le prove su una copia del commit (`git archive b83e8d1e` in `/tmp/gstack-p8-giro4/repo`, librerie costruite
    lì, non in `banco/costruito/`): `test_n1.py` (**9 prove passate**, due volte), `test_dirette.py` (**25 passate,
    19 saltate**, log identico a quello dell'autore `/tmp/giro4/n1_dirette.log`), `test_caso.py --L 6` (riga del
    risultato **identica** a `/tmp/giro4/caso_L6.log` tolto il tempo), `test_guasti_rtl.py` intero in 3 parti
    (**75/75 presi**, stessi nomi dei log dell'autore, nessuno preso per `RuntimeError`, più `bit_coda_vuota`
    0b10000), PicoRV32 intero e Rocket piccolo (sezione "Chip");
  - i 6 guasti nuovi presi **per il motivo giusto** (asserzione e valori, tabella della domanda 1) e i valori attesi
    della prova nuova rifatti a mano dai tempi della porta;
  - 6 guasti miei nuovi sulla porta (`prog/guasti_miei.py`, stesso meccanismo di `test_guasti_rtl.py`) e, per i 5 non
    presi, una prova piccola che sul commit passa e sul guasto no (`prog/prova_buchi.py`).
- **NON verificato:** `test_caso.py --L 8` e `--L 14` non li ho rifatti (il commit non tocca RTL, `genera.py` né
  `test_caso.py`; in `banco.cpp` cambia solo il 4 scritto come costante `NPREP`, e `--L 6` dà la stessa riga: ho letto
  i log dell'autore `/tmp/giro4/caso_L8.log` e `caso_L14.log`, uguali al documento); sintesi e FPGA vera (nessuno può,
  oggi).

## Skill e revisore

- Skill: gstack `review` (`~/.claude/skills/gstack/review/SKILL.md` **v1.0.0**, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`, letta ed eseguita per intero: SKILL.md, preambolo, `plan-completion.md`,
  `full-workflow.md`, `checklist.md`, `references/blocker-gate.md`, `references/secondary-flows.md`,
  `references/specialist-dispatch.md`, `review-army.md`, `edge-case-audit.md`, `shared-code-reuse.md`,
  `greptile-triage.md` (inizio, poi `REVIEW_BOTS: skip`), le liste dei 10 specialisti (`design-checklist.md`:
  intestazione, `SCOPE_FRONTEND=false`), `qa/sections/exploratory.md`, `scope.md`, `system-functional.md`,
  `templates/functional-report-template.md`.
- Chi: un'istanza di Claude (Opus 5.5) che ha ricevuto i file e le domande del compito. Nessun file del repo cambiato
  tranne questo rapporto; niente commit né push.
- **Specialisti non lanciati come agenti separati:** in questa sessione non c'è lo strumento Agent. La skill dice
  "Dispatching 10 specialists: security, data-migration, api-contract, design, performance, state-machines, testing,
  maintainability, simplification, cross-cutting."; li ho eseguiti io, uno per uno, nello stesso filo (tabella in
  fondo). **Non è una copertura indipendente.** Lo stesso per l'edge-case audit (fatto in linea). Codex:
  `CODEX_MODE: not_installed` (copertura esterna della skill mancante).

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO** provati.

La correzione chiude il rilievo del giro 3 (i 6 comportamenti sono provati, i 6 guasti sono presi per il motivo
giusto) e non rompe niente. Resta un BASSO dello stesso tipo: `CL-bozza.md` dice ancora verificato "tutto" il
comportamento della porta, e 4 comportamenti scritti lì non li guarda nessuna prova (5 guasti miei non presi).

## Domanda 1: la correzione chiude il rilievo del giro 3? Sì (confermato); le note sono sistemate

I 6 guasti nuovi, nella mia corsa (`guasti-0/1/2.log`), presi tutti da `prova_registri_della_macchina_in_corsa` e
dall'asserzione giusta:

| Guasto | Comportamento di `CL-bozza.md` | Preso da (messaggio) |
| --- | --- | --- |
| scrittura dei registri della macchina in corsa senza errore | scrittura nei registri della macchina in corsa: bit 0 | `('VCPL in corsa', 32, 32, 0, 32)`: valore giusto, bit 0 spento |
| lettura di un core in corsa senza errore | lettura di un core in corsa: bit 0 | `('lettura di un core in corsa', 0)` |
| VCPL scritto anche in corsa | la scrittura in corsa non fa niente | `('VCPL in corsa', 39, 39, 1, 32)`: VCPL diventato V + 7 |
| errori spenti anche in corsa | idem per il registro degli errori | `errori ... 0b00001, attesi 0b00011`: bit 1 spento |
| ciclo letto male | registro 4 = ciclo nel Vcycle | `('ciclo in corsa', [(3, 32, 0), (6, 32, 0), (17, 32, 0)])` |
| stato 1 anche in corsa | registro 2 = 0 / 1 / 2 | `('stato in corsa', 1, 0, 0)` |

Note del giro 3:

| Nota | Stato | Prova |
| --- | --- | --- |
| 6,3% di Rocket (esterno e gstack) | sistemata | "circa il 6-7%"; dal log `/tmp/giro3/rocket.log` (73 Vcycle/s, 7,0 s): 3 × 7,0 / (24.000 / 73) = 6,4% |
| guasti dell'autore corsi con il banco di prima del cambio del messaggio (esterno e gstack) | sistemata | i log `/tmp/giro4/guasti_*.log` hanno il messaggio finale ("VCPL + NPREP"); la mia corsa intera sul commit: 75/75 |
| il 4 di NPREP scritto a mano in `banco.cpp` (gstack) | sistemata | `constexpr long NPREP = 4` (r. 45), usato a r. 215 e 217; `rtl.py` non passa `-GNPREP` (r. 90-92); guasto "preparazione corta" (NPREP 2) preso: "26 cicli di corsa e 28 in tutto" |
| import ripetuti in `test_n1.py` (gstack) | sistemata | `import test_modello` solo in `_test_modello()` (r. 190-194), usata da tutte e 5 le prove |
| buffer degli XSEND con lo stesso valore in tutte le voci; traccia confrontata a fine Vcycle (esterno) | non toccate | erano note senza errore, non chiedevano un cambio |
| "senza scontro" con un `assert` che il banco fa già; attribuzione di casella 6/8 (gstack) | non toccate | erano note senza errore (vedi Note) |

## Domanda 2: la correzione ha rotto qualcosa? No (provato)

- **Comando in corsa di sola lettura:** la firma C (`banco.cpp` r. 460-461: `int quando, int solo_lettura, long long
  *in_corsa, ...`) e gli `argtypes` di `rtl.py` (r. 121-122: `c_int, c_int, LL, LL, LL`) sono nello stesso ordine; la
  chiamata passa `int(solo_lettura)` (r. 217). Non ci sono altri chiamanti (`grep comando_in_corsa`: solo `rtl.py` e
  `test_n1.py`). Con `solo_lettura` falso il comportamento è quello di prima (`if (!solo_lettura) b->scrivi(...)`),
  e `prova_comando_in_corsa` passa come prima.
- **Valori attesi della prova nuova, giusti per il motivo giusto (rifatti a mano):** `scrivi(A_AVVIO)` è il fronte 0
  (FERMO → PREP, `pcnt` 0); `quando` cicli dopo, `leggi` fa la richiesta al fronte `quando + 1` e `q_reg` prende lo
  stato **dopo** il fronte `quando` (`fnx_macchina.sv` r. 131-140). Preparazione dopo i fronti 0-3, corsa da dopo il
  fronte 4 con ciclo 0, quindi: `quando` 1 → stato 1; `quando` 8 → stato 2; ciclo = `quando` − 4 = 2, 5, 16 per 6, 9,
  20; a motore fermo il ciclo resta VCPL − 1 (r. 80: all'ultimo ciclo `ciclo` non cresce) = 31 con V = 32. Lo
  scontro x del programma 3 × 1 cade al ciclo L + 1 = 7 della corsa (fronte 11), lo spegnimento al fronte 31
  (ciclo 26 < VCPL 40): bit 1 acceso prima, bit 0 dalla scrittura vietata, quindi 0b00011 solo se la scrittura è
  davvero in corsa (fuori corsa verrebbe 0b00000). Sono i valori della prova, e i guasti escono dall'asserzione che
  li guarda (tabella sopra).
- **Guasti nuovi che provano quello che dicono:** sì, ognuno cambia solo la riga del comportamento che nomina
  (`testo.count(vecchio) == 1` controllato da `prepara`) e il messaggio è quello del comportamento (tabella sopra).
- **Costante NPREP:** stessa condizione di prima con NPREP = 4 (`guardia + 1 != vcpl + NPREP`); `test_caso --L 6` dà
  la stessa riga dell'autore, e i guasti di durata ("Vcycle un ciclo più lungo": "27 cicli di corsa e 31 in tutto";
  "preparazione corta": "28 in tutto") sono presi.
- **Programmi validi accettati come prima:** `test_caso --L 6` riga identica (209 programmi, 627 Vcycle, LLD dopo
  LST 1.004, "NOP n ≥ 256" 24, "programma > 2.048 parole" 17); `test_dirette` log identico (25 + 19).
- **Cambi dei controlli ("gate"):** `gstack-gate-diff 278adc52`: nel bersaglio 1 pezzo elencato in
  `test_guasti_rtl.py` (aggiunge 6 guasti) e 3 pezzi letti in `test_n1.py` senza etichetta (docstring; le tre righe
  dell'import spostate in `_test_modello()`, stesso effetto; la prova nuova). Nessuno allenta un controllo. I 6 RH-13
  sono fuori dal bersaglio (fase3a, luce-giro5-ia).

## Domanda 3: i numeri e le frasi dei documenti sono veri? Sì, tranne la frase del rilievo BASSO 1

| Voce | Documento | Mio |
| --- | --- | --- |
| `test_caso --L 6` | 209 programmi, 627 Vcycle, 12 configurazioni, LLD dopo LST 1.004, 24, 17; 237 s | riga identica tolto il tempo (170 s con la macchina libera); 237 s è il log dell'autore |
| `test_caso --L 8 / 14` | 180 / 167 programmi, 540 / 501 Vcycle, 1.002 / 1.005; 250 / 251 s | uguali ai log dell'autore `/tmp/giro4/caso_L8.log`, `caso_L14.log` (non rifatti) |
| `test_dirette` | 25 passate, 19 saltate (15 con L 1-2, 4 con isa 1 o R ≠ 2.048) | log identico a quello dell'autore |
| `test_n1` | 9 prove (elenco della riga N1) | 9 prove passate; le 9 funzioni `prova_` corrispondono all'elenco |
| guasti | 75 guasti, 75 presi, 1.100 + 1.205 + 1.299 s | 75 voci in `GUASTI` (contate con `ast`); 25 + 25 + 25 presi, 0 non presi; i tempi sono quelli dei log dell'autore (i miei 2.226 + 2.314 + 2.418 s, con la macchina carica) |
| 6 guasti nuovi (elenco) | scrittura dei registri della macchina senza errore, lettura di un core senza errore, VCPL scritto in corsa, errori spenti in corsa, ciclo letto male, stato 1 in corsa | uguale alle 6 voci nuove di `GUASTI` |
| chip, Vcycle/s e tempi delle letture "della corsa in `/tmp/giro3/`" | PicoRV32 814 Vcycle/s, ultima lettura 0,1 s, circa 2%; Rocket 73 Vcycle/s, 7,0 s, circa 6-7% | `/tmp/giro3/pico.log` 814 e 0.1 s, `rocket.log` 73 e 7.0 s; 126 × 0,1 / 764 s = 1,7%; 3 × 7,0 / 329 s = 6,4% |
| chip in `/tmp/giro4/` "stessi cicli RTL" | 406.420.983 e 36.972.627 | uguali nei log dell'autore; corse mie nella sezione "Chip" |
| giro 3 nella tabella | 0/0/0/0 e 0/0/0/1, PULITO | uguale ai due rapporti del giro 3 |
| `CL-bozza.md` r. 9-11 | "tutto quello che è scritto qui sotto ... verificato", 9 prove | **non vero per 4 comportamenti**: BASSO 1 |

### Chip

Corse mie sulla copia del commit, da `fase3` (`programmi/prova_v2.py ... --rtl`), macchina quasi libera:

- PicoRV32 intero (`/tmp/prova_pico/pico.fnx --rtl --pico .../firmware.bin`): FNX-IR sha256 42c73f1085104117; "core
  RTL: effetti uguali al modello a ogni ciclo e stato intero uguale a ogni Vcycle (621533 Vcycle, 406420983 cicli
  RTL); letture complete ...: 126 ..., l'ultima in 0.1 s"; firmware "ok", fine 3331305460, uguale alla fase 1;
  1.052 Vcycle/s (`pico.log`, 13 min 29 s).
- Rocket piccolo (`/tmp/prova_rocket_p/rocket.fnx --rtl --cicli-rif 24000 --ogni-n1 12000`): sha256
  4041872d83d8be5f; "24000 Vcycle, 36972627 cicli RTL"; 3 letture complete, l'ultima in 7.1 s; 72 Vcycle/s
  (`rocket.log`, 8 min 21 s). Con questi numeri il costo di N1 viene 3 × 7,1 / (24.000 / 72) = 6,4%: dentro "circa
  il 6-7%".

## Rilievi (provati)

### BASSO 1. `CL-bozza.md` dice ancora verificato "tutto" il comportamento della porta: 4 comportamenti scritti lì non li guarda nessuna prova (5 guasti non presi)

- Dove: `docs/rtl-fpga/fase3/CL-bozza.md` r. 9: "Verificato (MISURATO ...): tutto quello che è scritto qui sotto come
  comportamento della porta, con le prove di `test_n1.py` (9 prove ...)". Sotto: r. 40 (errori: "i bit scritti a 1 si
  spengono"), r. 41 (registro 5, Vcycle fatti) con r. 44-47 (regola 1: "Lo stesso per una scrittura nei registri
  della macchina. Una lettura dei registri della macchina vale sempre"), r. 55 (regola 5: "Un core costruito senza
  memoria locale (O8) legge 0 e non scrive").
- Prova 1 (guasti): `prog/guasti_miei.py`, stesso meccanismo di `test_guasti_rtl.py` (copie in una cartella
  temporanea, librerie costruite da capo, `prove()` del commit: 40 programmi 3 × 3, i 4 larghi, tutte le 9 prove di
  `test_n1.py`; prima riga "senza guasti: tutte le prove passano"). Log `/tmp/gstack-p8-giro4/miei.log`:

  | Guasto (riga cambiata) | Comportamento di `CL-bozza.md` | Esito |
  | --- | --- | --- |
  | `fnx_macchina.sv` r. 86 `? h_wd[4:0]` → `? 5'b11111` (ogni scrittura spegne tutti i bit) | r. 40: si spengono i bit scritti a 1 | NON PRESO |
  | `fnx_core.sv` r. 278 `if (MEM)` → `if (1'b1)` (il core senza memoria ha la memoria) | r. 55: legge 0 e non scrive | NON PRESO |
  | `fnx_core.sv` r. 284 `mem_q = 16'd0` → `16'hFFFF` | r. 55: legge 0 | NON PRESO |
  | `fnx_macchina.sv` r. 57: scrittura di `avvio` in corsa senza bit 0 | regola 1: scrittura nei registri della macchina in corsa → bit 0 | NON PRESO |
  | `fnx_macchina.sv` r. 140 `nvc` → `nvc + (stato != FERMO)` (registro 5 sbagliato solo in corsa) | regola 1: una lettura dei registri della macchina vale sempre | NON PRESO |
  | `fnx_macchina.sv` r. 57 `cmd_vietato = h_req && occupato` (anche le letture della macchina accendono il bit 0) | regola 1 | preso |

- Prova 2 (i guasti non presi cambiano davvero il comportamento): `prog/prova_buchi.py`, 4 prove di 3-6 righe, sul
  commit e su ogni guasto (log `buchi.log`, rifatto come cattura `qa/.qa-evidence/002`):

  ```text
  commit  errori: ogni scrittura spegne tutti i bit: 2 (atteso 2) OK
  commit  core senza memoria: memoria vera (host la scrive e la legge): 0 (atteso 0) OK
  commit  core senza memoria: lettura 0xFFFF: 0 (atteso 0) OK
  commit  avvio scritto in corsa senza errore: 1 (atteso 1) OK
  commit  Vcycle fatti letto male in corsa: 0 (atteso 0) OK
  guasto  errori: ogni scrittura spegne tutti i bit: 0 (atteso 2) DIVERSO: la prova lo prende
  guasto  core senza memoria: memoria vera (host la scrive e la legge): 85 (atteso 0) DIVERSO: la prova lo prende
  guasto  core senza memoria: lettura 0xFFFF: 65535 (atteso 0) DIVERSO: la prova lo prende
  guasto  avvio scritto in corsa senza errore: 0 (atteso 1) DIVERSO: la prova lo prende
  guasto  Vcycle fatti letto male in corsa: 1 (atteso 0) DIVERSO: la prova lo prende
  ```

  Le prove: (a) scontro x (bit 1), una scrittura vietata in corsa (bit 0), poi l'host scrive 0b00001: deve restare
  0b00010; (b) core 1 costruito senza memoria (`senza_mem=(1,)`), l'host scrive 0x55 nella parola 5 e la rilegge:
  deve dare 0; (c) `comando_in_corsa(A_AVVIO, 1, 8)`: errori 1; (d) `comando_in_corsa(A_NVC, solo_lettura, 8)`: 0.
- Perché nessuna prova li guarda (codice): ogni scrittura del registro degli errori nelle prove spegne tutti i bit
  accesi (`test_n1.py` r. 112, 153, 215, 219, 229 scrivono esattamente i bit accesi o 0b11111); per i core senza
  memoria `confronta_stato` salta la lettura con la porta (`banco.cpp` r. 326 `n1 && mem_c(c) && ...`) e
  `prova_core_senza_memoria` non usa la porta su quel core; in corsa le prove scrivono solo VCPL e errori, e leggono
  solo stato, ciclo, VCPL e un registro di core (`test_n1.py` r. 204-227).
- Il RTL in sé è giusto (letto: r. 86 spegne solo `h_wd[4:0]`; `g_senza` dà 0 e non ha memoria; `cmd_vietato`
  copre ogni scrittura in corsa; il registro 5 legge `nvc`). Manca la prova, e il testo dice che c'è.
- Perché solo BASSO: è la bozza del contratto della porta, non l'esecuzione dell'ISA; nessun programma valido dà un
  risultato diverso; è lo stesso tipo del BASSO del giro 3 (e dei B1/B3 del giro 1). La correzione del giro 3 ha
  chiuso esattamente i 6 casi elencati, non la frase "tutto".
- Come si sistema: le 4 prove sopra in `test_n1.py` (sono già scritte in `prova_buchi.py`, 25 righe) e i 5 guasti
  nella lista; oppure scrivere in `CL-bozza.md` r. 9 che la frase vale per le righe provate, con l'elenco di quelle
  non provate.

## Note (non rilievi: nessun errore provato)

- `banco.cpp` r. 456-458 dice che dopo `br_comando_in_corsa` "la macchina non serve più"; la prova nuova lo chiama 6
  volte sulla stessa macchina. Va bene (dopo la prima corsa il modello non serve più, il RTL sì, e le prove guardano
  solo i registri della macchina), ma il commento si può leggere al contrario ([ADVISORY]).
- `prova_registri_della_macchina_in_corsa` dipende da V = 32 del seme 10 (serve V > 16 per leggere il ciclo 16 in
  corsa): se un giorno il generatore desse un V piccolo la prova fallirebbe, non passerebbe per sbaglio.
- `test_n1.py` r. 104 e 208 ripetono "NPREP = 4" nei commenti e nei valori attesi (2, 5, 16): un NPREP diverso fa
  fallire la prova (forte), non la fa passare per sbaglio.
- `test_guasti_rtl.py` r. 198-201 conta come preso anche un `RuntimeError` che non viene da Verilator o dal
  compilatore (non nel diff; già così prima). Nella mia corsa e nei log dell'autore nessun guasto è preso così, quindi
  la frase del documento ("conta come preso solo una differenza col modello o una prova fallita") è vera per questi 75.
- "I 9 guasti dei campi tagliati li prendono i programmi larghi e le prove dirette aggiunte" (`P3-P7-core-rtl.md`
  r. 61): casella 6 e 8 bit e registro d'arrivo 6 bit li prende già il primo programma 3 × 3 (log: ciclo visibile 16
  e 13, gli stessi di altri guasti presi dai programmi 3 × 3), che però è del generatore allargato al giro 1; la frase
  si può leggere così. Già detto ai giri 2 e 3, non cambiato.

## Come è girata la skill

| Passo | Cosa è successo |
| --- | --- |
| Preambolo | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, nessun blocco di istruzioni. |
| Step 0-1 | Ramo `claude/agenti`. Base = `278adc52` (dal compito; `BASE_REFRESH: stale`, base non su `origin`). `gstack-review-log --start review` e `--start edge-case-audit` fatti. `gstack-review-precision select --all-specialists`: lo strumento confronta con HEAD, che contiene anche lavori di altri thread entrati con i merge (8.360 righe, `multi-agent`, 10 specialisti); nel bersaglio il commit tocca i file elencati in cima, letti per intero. `contributor-mode`: spento (autore non classificabile). |
| Step 1.5 | Piano = i due rapporti del giro 3 (rilievo e note) e il messaggio del commit. Voce per voce nella domanda 1: tutte fatte. Scope Check: CLEAN (`Diff read: full` sui 6 file del bersaglio; gli altri file del range sono di altri thread). Cambi non dichiarati: nessuno (il parametro `solo_lettura` è dichiarato). |
| Step 2 / 2.5 | `checklist.md` (PR type: mixed, tutte le categorie), `blocker-gate.md`, `secondary-flows.md` letti. `REVIEW_BOTS: skip (gh not logged in)`. |
| Step 3.5 | `GATE_SUMMARY: listed=10 eligible=9 inspected=9 unread=0 tagged={RH-13:6}`; nel bersaglio 4 pezzi, letti (domanda 2): nessuno allenta un controllo. `banned-terms`: nessuna lista. `approval-classes`: non leggibile (base non su `origin`), nessuna classe dichiarata. |
| Step 3.6 | 2 lezioni (costo di N1 per k; scritture del modo veloce): nessuna contraddice il documento. Aside non c'è; ricerche web non servivano (nessuna correzione con librerie da scegliere). |
| Step 4 | Passo critico (Pass 1 e 2): nessun CRITICO. Valori speciali (`quando` fuori dalla corsa: le asserzioni fallirebbero, non passerebbero), effetti globali (`FNX_ISA` messo a 2 da `_test_modello`, come prima), ordine delle chiamate (in `br_comando_in_corsa` la lettura segue la scrittura come prima), condizioni allargate: nessuna. Il BASSO 1 è "completeness gap" (Pass 2). |
| Step 4.5 specialisti (nello stesso filo) | *testing*: prova nuova con la sua prova del rosso (6 guasti presi dall'asserzione giusta); buco: BASSO 1 (con le prove già scritte); *api-contract*: firma di `br_comando_in_corsa` e `argtypes` uguali, un solo chiamante: NO FINDINGS; *security*: nessuna rete, segreto o permesso, `subprocess` con liste: NO FINDINGS; *data-migration*: niente schemi: NO FINDINGS; *design*: `SCOPE_FRONTEND=false`, non si applica; *performance*: la prova nuova aggiunge 7 Vcycle corti: NO FINDINGS; *state-machines*: `SCOPE_STATE_MACHINE=false`, FERMO/PREP/CORSA non cambiata: NO FINDINGS; *maintainability*, *simplification*: solo la nota [ADVISORY] sul commento; *cross-cutting*: nessun buco fra le categorie oltre al BASSO 1. |
| Step 4.7 prove | Superficie funzionale (prove a riga di comando). `gstack-qa-evidence`: cattura 001 `test_n1.py` (`complete`, uscita 0, "test_n1: 9 prove passate"), cattura 002 `prova_buchi.py` (`complete`, i 5 guasti DIVERSI), `materialize` fatto (`qa/`). |
| Step 4.8 casi limite | In linea (niente strumento Agent). `CODEX_MODE: not_installed`: copertura esterna mancante. EDGE-CASE AUDIT (inline): NO FINDINGS oltre al BASSO 1 (provati: letture a ogni fase del Vcycle, scrittura vietata a corsa avanzata, spegnimento parziale degli errori, core senza memoria). |
| Step 5 | Nessuna correzione (il compito vieta di cambiare i file): solo rapporto. |
| Step 5.8 | `gstack-review-log --finish` per `review` (`issues_found`, 0 critici, 1 informativo, `completed: true`) e per `edge-case-audit` (`in-host`, `clean`). |

Pre-Landing Review: 1 issues (0 critical, 1 informational)
- [INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/fase3/CL-bozza.md:9 — "verificato tutto" il comportamento della porta, ma 4 comportamenti (r. 40, 41/44-47, 55) senza prova: 5 guasti non presi.

Gate edits: none detected (10 listed, 9 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: cpp; nel bersaglio 4 pezzi, letti).

Giro 4: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1. Esito: **PULITO**.
