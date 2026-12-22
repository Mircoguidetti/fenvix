# gstack `review` completa su P3-P7, giro 2 (correzioni del giro 1), 21/12/2026

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, questa macchina, Verilator 5.054, 4 core, 21/12, log in `/tmp/gstack-p8-giro2/`):**
  - lettura riga per riga del diff `dd33b9a7..89006eda` su `lab/rtl-fpga/fase3` e sui due documenti (545 righe), e
    dello stato finale di `fnx_core.sv`, `fnx_nodo.sv`, `fnx_macchina.sv` (errori), `genera.py`, `test_caso.py`,
    `test_guasti_rtl.py`, `test_n1.py`, `rtl.py`, `banco.cpp` (parti cambiate), contro ISA.md §3, §4, §6, §7 e `isa.csv`;
  - rifatte sul codice del commit: `test_guasti_rtl.py` intero in 3 parti (**65/65 presi**, più `bit_coda_vuota`),
    `test_caso.py --L 6`, `--L 8`, `--L 14` (riga di risultato **identica** al log dell'autore, tranne i secondi),
    `test_dirette.py` (25 passate, 19 saltate), `test_n1.py` (6 prove passate);
  - ricontata sul modello (tracce del modello C++, stessi semi di `test_caso.py`) la voce "LLD a t+L dopo LST" e i valori
    massimi dei campi;
  - 8 guasti miei nuovi (sotto) e 2 prove sulle prove (il bit 4 e i programmi di scontro).
- **NON verificato:** le corse dei chip (PicoRV32, Rocket): solo letti i log `/tmp/giro2/pico.log` e `rocket.log` e rifatti
  i conti; l'orario d'inizio del primo giro del codice (vedi Aperti); `CL-bozza.md` sulla FPGA vera (nessuno può, oggi).

## Skill e revisore

- Skill: gstack `review` (`~/.claude/skills/gstack/review/SKILL.md` **v1.0.0**, preambolo `45dd687aefbf`), modalità
  "full review" con `--all-specialists`, letta ed eseguita per intero (SKILL.md, preambolo, `plan-completion.md`,
  `full-workflow.md`, `checklist.md`, `blocker-gate.md`, `secondary-flows.md`, `review-army.md`, `edge-case-audit.md`,
  `shared-code-reuse.md`, le liste degli specialisti, `qa/sections/exploratory.md`, `scope.md`, `system-functional.md`).
- Chi: un'istanza di Claude (Opus 5.5) che ha ricevuto solo i file e le domande. Nessun file del repo cambiato tranne
  questo rapporto; niente commit né push. Guasti e prove su copie in cartelle temporanee (il meccanismo di
  `test_guasti_rtl.py`), librerie in `/tmp/gstack-p8-giro2/costruito` (non in `banco/costruito/`).
- **Specialisti non lanciati come agenti separati:** in questa sessione non c'è lo strumento Agent. Li ho eseguiti io,
  uno per uno, nello stesso filo (tabella in fondo). **Non è una copertura indipendente.** Codex: `not_installed`.

## Esito

**PULITO: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO** (provato sotto).

Le correzioni chiudono tutti i rilievi del giro 1, e non ho trovato niente che si sia rotto.

## Domanda 1: le correzioni chiudono i rilievi del giro 1? Sì, tutti (confermati)

| Rilievo del giro 1 | Prova mia | Esito |
| --- | --- | --- |
| M1: "LLD a t+L dopo LST" contava LST che non scrivono | `conta.py` rifà i programmi di `test_caso.py` e cerca nella traccia del modello l'effetto `m` della LST proprio al ciclo della LLD. LLD dopo una LST con predicato `PRED_1` (r1740, valore 1, mai scritto): **1.042 / 1.039 / 1.038** (L 6 / 8 / 14), e tutte scrivono davvero **in tutti e 3 i Vcycle** (generatore: 1.004 / 1.002 / 1.005, conta per difetto). Guasto mio "la LST scrive la memoria 2 cicli dopo, traccia giusta": **preso** (ciclo visibile 31). Con 1 ciclo: non preso, ed è giusto (il RTL legge la memoria della LLD alla fine di t+1, quindi è uguale per ogni programma valido). | chiuso |
| M2 + B2: campi larghi mai provati | massimi raggiunti (dal programma, stessi semi): parole per core 3.554 / 3.488 / **3.582**, NOP fino a 483 / **497** / 497, base fino a **32.767**, casella fino a **65.535**, registro d'arrivo fino a **2.039**, core d'arrivo fino a **63**: uguali al documento. I 7 guasti di larghezza: **7/7 presi** (rifatti con `--solo "campo:"`). Guasti miei più stretti, tutti **presi**: casella a 15 bit, base a 14 bit, registro d'arrivo a 7 bit, core d'arrivo a 5 bit. NOP a 9 bit **non preso**, come atteso: le prove arrivano a 497 e il documento lo scrive ("NOP fino a 497 cicli"). | chiuso |
| B1 (bit 1-4 degli errori) | `--solo "non segnalat"`: i 3 guasti nuovi (scontro x, scontro y, due arrivi) **presi**, con l'errore atteso esatto (0b0010, 0b0100, 0b1000). I tre programmi di scontro li rifiuta davvero il modello (lo dice `CL-bozza.md`): provato con `veloce.Macchina` ("collisione al ciclo 7 sul collegamento x/y", "due arrivi al core 1 al ciclo 7"). Bit 4: `bit_coda_vuota` passa sul codice vero (errori 0b10000) e **fallisce** se nel RTL il bit è spento (`assign e_vuota = 1'b0`, `coda_spenta.py`): la prova prende il guasto per il motivo giusto. | chiuso |
| B (revisore esterno) regola 2 di `CL-bozza.md` | la regola ora dice "legge per nome i registri RTL, le memorie RTL e le uscite (ISA §6: a fine Vcycle, dai posti padroni, prima dello scambio)" prima degli XSEND: uguale a ISA.md §6 ("Il valore si legge a fine Vcycle (... prima dello scambio)"). | chiuso |
| Nota: guasti contati presi anche su errore del modello | `except (rtl.DifferenzaRTL, AssertionError)`; `ErroreModello` e `ValueError` ora fermano la corsa (`ErroreModello(Exception)` in `modello_rif.py` r. 28, non è sottoclasse delle due). Resta preso un `RuntimeError` che non sia di costruzione: nel codice l'unico altro è `veloce.py` r. 55 (libreria vecchia), che non dipende dal guasto. | chiuso |
| Nota: campi delle viste non usati, `public_flat_rw` inutili | tolti; `grep` in `lab/rtl-fpga`: nessun altro li usa. Le prove passano. | chiuso |

## Domanda 2: le correzioni hanno rotto qualcosa? No (provato)

- **Programmi validi:** in tutte le corse rifatte (`test_caso` a L 6, 8, 14: 209, 180, 167 programmi) il modello accetta
  ogni programma e il RTL è uguale a ogni ciclo. `PRED_1`/`PRED_0` (r1740, r1741) non sono mai destinazioni:
  `LAVORO_P` è 0-47, 1.024, 1.500, 1.790, 1.791; host, scambi e ingressi usano 1.716-1.739 e 2.040-2.047.
- **Copertura contata bene:** le voci larghe si contano su istruzioni accettate (SEND, XSEND, LST), salvo `base ≥ 64`
  e la voce LLD, che si contano un attimo prima dell'ultimo controllo (destinazione libera) e quindi possono contare
  una LLD poi scartata. Effetto misurato: nessuno, perché i casi veri (1.038-1.042) sono più dei contati.
- **Le prove dei guasti:** il controllo dei campi larghi in `prove()` (`assert not manca`) gira anche senza guasti, quindi
  se i programmi larghi smettessero di coprire una voce la corsa senza guasti si fermerebbe. `--parte K/N` copre tutti
  i guasti (`scelti[K::N]`, K = 0 .. N−1); `bit_coda_vuota` gira solo nella parte 0 e senza `--solo`.
- **Nessun cambio dei controlli ("gate"):** `gstack-gate-diff dd33b9a7`: nei file del bersaglio 10 pezzi letti, nessuno
  allenta un controllo (il tetto `--massimo` da 400 a 600 programmi non cambia l'esito: le corse si fermano a 167-209
  perché la copertura è raggiunta; il resto aggiunge prove o restringe le eccezioni).

## Domanda 3: i numeri e le frasi dei documenti sono veri? Sì, tranne una frase (B1 sotto)

Rifatti e uguali: tabella delle prove (programmi, Vcycle, configurazioni, voci di copertura, "NOP n ≥ 256" 24,
"programma > 2.048 parole" 17); 65 guasti, 65 presi; N1 6 prove; dirette 25 + 19; valori massimi dei campi; i conti dei
chip dai log: PicoRV32 400.827.186 + 9 × 621.533 = **406.420.983** cicli, 621.533 / 1.037 = 599 s (≈ 10 min),
126 × 0,1 s / 599 s = 2,1%; Rocket 35.436.627 + 64 × 24.000 = **36.972.627**, 24.000 / 72 = 333 s (≈ 5 min 30 s),
3 × 7,2 s / 333 s = 6,5%. `CL-bozza.md`: bit degli errori (bit 1 = `e_x`, 2 = `e_y`, 3 = `e_arr`, 4 = `e_vuota`,
`fnx_macchina.sv` r. 87) uguali alla tabella; regola 2 uguale a ISA §6.

## Rilievi

### B1 — BASSO: "Toro più grande di 8 × 8 e più di 2 FPGA: provati solo con Rocket (8 × 8, F = 1)" non è vero

- **Dove:** `docs/rtl-fpga/fase3/P3-P7-core-rtl.md` r. 17.
- **Prova:** Rocket gira su un toro 8 × 8 con una FPGA (`/tmp/giro2/rocket.log`: "k = 64 (toro 8 x 8)"; il documento
  stesso: "64, 8 × 8, 1.232", "F = 1"); le prove a caso arrivano a 8 × 8 e a F = 2 (`test_caso.py`, `TORI`). Quindi un
  toro più grande di 8 × 8 e più di 2 FPGA non li prova **nessuna** corsa; la frase dice che li prova Rocket.
- **Peso:** solo testo, nella sezione "Cosa ha verificato" (dà per provato un caso che non lo è). Non cambia nessun
  risultato.
- **Come si sistema:** "Toro più grande di 8 × 8 e più di 2 FPGA: non provati (il più grande è 8 × 8, nelle prove a
  caso e con Rocket)".

## Aperti e note (non rilievi)

- **Orario del primo giro del codice:** il documento scrive "scritto in meno di un'ora (MISURATO dagli orari di git:
  fra f61eb465 alle 14:04 e dd33b9a7 alle 15:02)". I due orari sono veri (`git log`); che il lavoro sia cominciato dopo
  14:04 non si può né provare né smentire (la versione di `dd33b9a7` diceva "primo file RTL verso le 13:50"; i file
  hanno oggi data di nascita fra 14:22 e 15:55, ma un'intera riscrittura la cambia). Lo stesso documento dice "un orario
  d'inizio più preciso non c'è".
- **La corsa dei guasti dell'autore** (`/tmp/giro2/guasti_0.log`: finita alle 16:15:53 dopo 750 s, quindi partita verso le
  16:03) è partita prima dell'ultimo cambio di `test_guasti_rtl.py` (16:14:28). Non è un errore di numeri: l'ho rifatta
  sul file del commit e dà lo stesso 65/65.
- Commento di `genera.py` (sopra il predicato delle LST): "predicato C[c] bit 0"; l'ISA dice "il bit 0 di c" (il valore
  V, non il riporto C). Il codice è giusto (r1740 vale V = 1; il RTL usa `Cv[0]`, il valore).
- Dei 3.126 Vcycle con una LLD a t+L dopo una LST con `PRED_1` (L 6), la LST cambia davvero il valore della memoria in
  658 (21%): negli altri la LST riscrive lo stesso valore e un errore di tempi non si vedrebbe. Basta comunque: il guasto
  "memoria scritta 2 cicli dopo" è preso.
- `prova_errori_della_rete` prova "senza scontro nessun errore" solo per il collegamento x, non per y e per gli arrivi
  (gli errori a 0 li controlla comunque il banco a ogni Vcycle di ogni prova a caso).
- Due dei 7 guasti di larghezza (casella a 6 e 8 bit) li prendono già i programmi 3 × 3 normali, perché ora il
  generatore usa caselle larghe ovunque; il documento li attribuisce ai "programmi larghi aggiunti". Non cambia niente.

## Come è girata la skill

| Passo | Cosa è successo |
| --- | --- |
| Preambolo | `gstack-skill-start`: `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off`, nessun blocco di istruzioni. |
| Step 0-1 | Ramo `claude/agenti`. Base = `dd33b9a7` (dal compito; il bersaglio è `89006eda`, e su questi file `git diff 89006eda HEAD` è vuoto, anche per il banco N4). `gstack-review-log --start review` e `--start edge-case-audit` fatti. `gstack-review-precision select --all-specialists`: lo strumento confronta con HEAD, che contiene altri lavori (19.954 righe, `multi-agent`, 10 specialisti); ho guardato solo il bersaglio (545 righe). `contributor-mode`: spento (autore non classificabile). |
| Step 1.5 | Piano = il rapporto del giro 1 (rilievi da chiudere) e i commit; confronto voce per voce nella tabella della domanda 1: tutte le voci fatte. Scope Check: CLEAN (diff letto per intero: 10 file, del bersaglio). Cambi non dichiarati: nessuno. |
| Step 2 / 2.5 | `checklist.md`, `blocker-gate.md`, `secondary-flows.md` letti. `PR type: mixed`. Nessuna PR, nessun commento di bot. |
| Step 3.5 | `gstack-gate-diff dd33b9a7`: `listed=22 eligible=18 inspected=18 unread=0 tagged={RH-13:5,RH-14:2}`; i taggati sono tutti fuori dal bersaglio (idee-fable, n5-clock). Nel bersaglio 10 pezzi senza etichetta, letti: nessuno allenta un controllo. `banned-terms`: nessuna lista. `approval-classes`: non leggibile (base non su `origin`), nessuna classe dichiarata nel repo. |
| Step 3.6 | 2 lezioni (costo di N1 per k; scritture del modo veloce): nessuna contraddice il documento (il 6,5% è tempo di corsa, scritto STIMATO). Ricerche web: nessuna, non servivano. |
| Step 4 | Passo critico e giro di lato sui campi (sopra): nessun CRITICO. |
| Step 4.5 specialisti (nello stesso filo) | *testing*: le prove nuove falliscono davvero quando devono (guasti miei, `coda_spenta.py`): nessun rilievo; *api-contract*: `CL-bozza.md` contro `fnx_macchina.sv`/`fnx_core.sv`: B1 è di P3-P7, non della bozza; nessun altro; *state-machines*: nessuna macchina di proposte o approvazioni (FERMO/PREP/CORSA non cambiata): NO FINDINGS; *security, data-migration, design, performance*: niente di loro (nessuna rete, segreto, schema, interfaccia; `subprocess` con liste); *maintainability, simplification*: solo note; *cross-cutting*: nessun buco fra le categorie. |
| Step 4.7 prove | Superficie funzionale (prove a riga di comando). Corse sopra; `test_n1.py` registrata con `gstack-qa-evidence` (`/tmp/gstack-p8-giro2/qa/.qa-evidence/001`, uscita 0, "6 prove passate"). |
| Step 4.8 casi limite | In linea. `CODEX_MODE: not_installed`: copertura esterna mancante. Casi provati: campi al massimo (guasti miei), tempi della memoria (guasto a 2 cicli), bit di errore spento. Nessun rilievo nuovo. |
| Step 5 | Nessuna correzione (il compito vieta di cambiare i file): solo rapporto. |
| Step 5.8 | `gstack-review-log --finish` per `review` (`issues_found`, 0 critici, 1 informativo, `completed: true`) e per `edge-case-audit` (`in-host`, `clean`). |

Pre-Landing Review: 1 issue (0 critical, 1 informational).
Gate edits: none detected (10 listed nel bersaglio, 10 read; patterns: RH-1,RH-3,RH-4,RH-12,RH-13,RH-14,RH-15,RH-16; unlisted idioms: c, cpp).

Giro 2: CRITICO 0, ALTO 0, MEDIO 0, BASSO 1 (B1). Esito: **PULITO**.
