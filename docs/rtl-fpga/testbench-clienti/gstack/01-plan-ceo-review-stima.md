# 01. gstack `plan-ceo-review` della stima cocotb/UVM e della mappa delle aziende — 17/12/2026

Bersaglio nominato (eccezione dello scope gate): `docs/rtl-fpga/testbench-clienti/STIMA.md` (200 righe, file non ancora
in un commit; ramo `claude/agenti`, ultimo commit `dd28282`), con dati e programmi in
`lab/rtl-fpga/testbench-clienti/` (`aziende.csv`, `progetti.csv`, `mappa.py`, `mappa.awk`, `velocita.py`,
`velocita.awk`, `risultato_*.txt`).
Contesto letto: `CLAUDE.md`, `docs/rtl-fpga/HANDOFF.md`, `PIANO.md`, **`PIANO-v4.md` §Fase 5** (trovato durante la
revisione: è il piano in vigore), `fase2/NUMERI.md`, `fase2/MODELLO-CPP.md`, `contratti/FNX-IR.md` §1,
`lab/rtl-fpga/fase2/modello/veloce.py`, `lab/rtl-fpga/fase2/modello/motore.cpp` (interfaccia C), `concorrenti/VERIFIRE.md`,
`docs/memos/rtl-fpga-verifica-14-12.md` (DPI e Chipyard).
Skill: `plan-ceo-review` v1.0.0 (gstack 1.111.7.0, commit c2a5f2a; aggiornamento 1.112.1.0 disponibile e **non** fatto,
come chiesto), letta per intero (`SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` righe 1-1933,
`sections/checklist.md`). Modo non interattivo: a ogni domanda della skill ho preso la raccomandazione, segnata
**"deciso da Claude, da rivedere"**. Modalità: **HOLD SCOPE** (deciso da Claude, da rivedere).
Prove fatte solo in `/tmp/ceo/` (`verifica.py` + `verifica.awk`, uscita `verifica.txt`); nessun file del repo toccato
tranne questo rapporto. Nessun contatto con aziende; ricerche web senza nomi del progetto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove (comandi e risultati sotto):**
  - i 4 programmi rieseguiti danno esattamente le uscite salvate (`diff` vuoto per tutti e 4);
  - il CSV ha 19 righe da 10 campi, nessun nome doppio;
  - le somme delle ore: cocotb C0-C5 45-68 (giusto), UVM U0-U5 47-73 (giusto); **"In breve" dice 55-90 per UVM, che
    non torna** (R5);
  - **il modello UVM di `velocita.py` non è coerente con quello cocotb dello stesso programma** (R1), rifatto in due modi;
  - le fonti principali, lette in rete: coreblocks PR 1110 (5,116 s è il tempo **totale** della corsa cocotb, non solo
    Python; la stessa prova con cxxsim fa 0,886 s); cocotb discussione 3579 (17 s Verilator con involucro C++ contro
    circa 580 s con cocotb che dà solo il clock; i 1,2·10^8 cicli sono un conto del documento, 10 s a 12 MHz, non un
    numero riportato); Antmicro ottobre 2025 (UVM 2017 si elabora, covergroup solo letti, UVM 2020 no, "full UVM
    support" è l'obiettivo, non lo stato; l'esempio usa `+define+UVM_NO_DPI`); DVCon van der Schoot e Yehia (80% chip /
    20% banco → 5×; tab. I 60-491×, contro la simulazione pura); semiengineering (UVM "mid- to upper-70 percent",
    numeri solo in figura); Lars Asplund (27% Python, "only 11% use a Python-based methodology"); cocotb 2.0.1
    "custom flows" (per Verilator cocotb dà un `verilator.cpp` come main e linka `libcocotbvpi_verilator`);
  - 2 annunci su 19 riletti: Tenstorrent (UVM, C/C++: come nel CSV); Fractile (cocotb, Verilator, C++ come nel CSV,
    **ma nomina anche UVM**, come esperienza accettata: R11);
  - l'interfaccia C di `libmotore.so` (`motore.cpp:610-652`): solo accessi per (core, registro) e copia di tutto lo
    stato; i nomi stanno nel livello Python (`veloce.py:156-175`) (R10).
- **NON verificato:** gli altri 17 annunci (link non riaperti); che la libreria VPI di cocotb si carichi in un nostro
  programma (né io né il documento l'abbiamo provato; cocotb e Verilator non sono installati su questa macchina:
  `pip show cocotb` = non trovato, nessun binario `verilator` trovato); il simulatore usato nella corsa cocotb di
  coreblocks (la PR non lo dice); quanto è veloce un simulatore commerciale rispetto a Verilator MT sullo stesso SoC
  (non pubblico); il progetto `cxxrtl-vpi` (VPI sopra CXXRTL, visto solo in un indice, pagina non aperta).

## Preambolo e avvio

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (**non fatto**), `BRANCH:
  claude/agenti`, `PROACTIVE: core`, `REPO_MODE: collaborative`, `SESSION_KIND: interactive`, `STATE_ROOT: /root/.gstack
  durable=yes`, `TELEMETRY: off`, `LEARNINGS: 0`, `MODEL_OVERLAY: claude`, `GSTACK_PLAN_MODE: inactive`,
  `SESSION_ID: 530-1797506313-0f7c02ce`, `TEL_START: 1797506313`.
- Blocchi di istruzioni: upgrade-flow (non fatto, come chiesto); feature-overlay e lake-intro (marcatori `touch` fatti,
  niente link aperti); first-run-tip ("Pick one: /office-hours, /qa, or /review": solo annotato).
- Aside: non installato → ricerche con WebSearch/WebFetch. Design doc: "No design doc found"; offerta di
  `/office-hours`: saltata (raccomandazione B, deciso da Claude, da rivedere: il bersaglio è un documento già scritto).
- Learnings: `CROSS_PROJECT` non impostato; la domanda della skill raccomanda di attivarlo, ma è una configurazione
  persistente: **non l'ho cambiata** (resta una domanda per Mirko). Ricerca: 0 voci. Brain: nessun digest.
- Base: `origin/claude/agenti`; `git status`: solo le due cartelle del bersaglio non tracciate; nessuno stash; nessun
  `TODOS.md` nel repo.

## Step 0

### 0A. Premesse (tabella delle premesse)

| Premessa del documento | Dove | Prova | Esito |
| --- | --- | --- | --- |
| P1 "UVM domina: 16 su 19" | STIMA:12, 57 | `mappa.py` = `mappa.awk` = 16; Fractile nomina UVM (R11) | conteggio giusto con la regola "usa", non con la regola scritta "nomina" |
| P2 "la porta del mercato è UVM" | STIMA:28-29, 188 | il prodotto si misura sul "test lungo" (PIANO-v4/PIANO §2); i test lunghi di SoC si fanno con software sul core e C/DPI (memo verifica: Chipyard "heavily uses DPI"; Electronic Design: il banco a vincoli casuali "does not scale up to full-SoC verification") | **non provata** (R4) |
| P3 il confronto giusto è "contro Verilator MT" anche per chi usa UVM | STIMA:88-96 | 1 su 19 nomina Verilator; chi usa UVM lo fa girare su VCS/Xcelium/Questa (5 su 19 li nominano, OpenTitan e CORE-V-VERIF lo confermano) | **sbagliata per i 16 UVM** (R2) |
| P4 UVM a segnali 1,1-1,8× | STIMA:22, 95-96 | modello incoerente con T_VER misurato senza banco (R1) | sbagliata: 1,3-2,1× |
| P5 "Python di cocotb 114 µs per ciclo" | STIMA:91, 99 | coreblocks: 5,116 s è il totale della corsa | etichetta sbagliata (R9) |
| P6 il piano di riferimento è PIANO.md | STIMA:186 | PIANO-v4 sostituisce v3; fase 5 v4 ha già la voce D (C++/DPI sulla CPU come i bridge di FireSim) | **sbagliata** (R3) |
| P7 "il motore ha già lo stato per nome" | STIMA:118 | `motore.cpp:644-649` posizionale; nomi in `veloce.py` | vera solo in Python (R10) |
| P8 lo stesso t_x di NUMERI | STIMA:43 | t_x = scambio fra FPGA, già dentro i 35,96 µs (NUMERI:32, PIANO-v4:58, 186) | analogo, non lo stesso (R12) |

`unverified=0` (ogni premessa ha una prova sopra o è dichiarata non verificabile).
Problema vero: Mirko chiede "quanto costa supportare UVM e cocotb". Il documento risponde in ore (giusto) ma la
raccomandazione CEO (fase 5b UVM) poggia su P2-P4, che non reggono come scritte. Costo del non fare nulla: basso, perché
PIANO-v4 fase 5 ha già la catena B-E per i banchi C++/DPI.

### 0B. Cosa c'è già (codice e piani riusabili)

- `veloce.Macchina` (`veloce.py:132-210`): banco Python a ciclo, base di C1-C2.
- `libmotore.so` (`motore.cpp:610-652`): carica, Vcycle, leggi/scrivi (core, registro), stato intero.
- PIANO-v4 fase 5: primitive ($display, $finish), riscv-tests, DPI con catena B (solo sintetizzabile), C (traduttore DPI
  semplici, +14 g), **D (parte C++/DPI sulla CPU che parla con le FPGA come i bridge di FireSim, 100,14 €, +21 g)**:
  è lo stesso meccanismo del guscio U1/U2/B1 e del comando "a blocchi" C6/U7. Il documento non la riusa.
- cocotb stesso porta un main C++ per Verilator (`verilator.cpp`) e `libcocotbvpi_verilator`: modello pronto per C0/C4.

### Righe di realtà

```
REALITY: premise-table finding 8 premesse, 5 sbagliate o non provate (P2,P3,P4,P5,P6), unverified=0 docs/rtl-fpga/testbench-clienti/STIMA.md:12-29
REALITY: already-done pass nessun commit su testbench-clienti né con cocotb/uvm nel log (git log --all -i --grep) docs/rtl-fpga/testbench-clienti/STIMA.md:1
REALITY: surface-check finding interfaccia C di libmotore.so senza accesso per nome lab/rtl-fpga/fase2/modello/motore.cpp:644
REALITY: binding-decisions finding PIANO-v4 sostituisce PIANO.md; fase 5 v4 voce D non citata docs/rtl-fpga/PIANO-v4.md:390
REALITY: numbers finding 4 programmi riprodotti; modello UVM incoerente; 55-90 h non torna lab/rtl-fpga/testbench-clienti/velocita.py:28
REALITY: deferred-asks pass nessuna issue collegata; domanda di Mirko coperta (costo cocotb e UVM, mappa) docs/rtl-fpga/testbench-clienti/STIMA.md:3
REALITY: pr-count pass nessuna ship-policy (.gstack/ship-policy.json assente): default un PR per onda; documento di sola ricerca, nessun PR docs/rtl-fpga/testbench-clienti/STIMA.md:1
PLAN_REALITY: phase=ceo rows=7/7 missing=none unverified=0 verdict=complete
```

### 0C. Stato ideale

```
  OGGI                         QUESTO DOCUMENTO                  IDEALE A 12 MESI
  banco Python a ciclo   --->  ore stimate per cocotb (45-68)  -->  un solo "ponte CPU<->motore" (guscio DPI +
  (veloce.py), niente          e UVM a segnali (47-73), mappa      corse a blocchi) che serve C++/DPI, cocotb e
  cocotb/UVM, fase 5 v4        19 aziende                          UVM; vendita sul test lungo con numeri veri
  con catena DPI B-E                                               contro il simulatore che il cliente usa davvero
```
Il documento va verso l'ideale ma con due strade separate (VPI nostra per cocotb, guscio per UVM) dove ne basta una (R6).

### 0D. Alternative

Nessuna scelta di strada da decidere qui (revisione di un documento di ricerca, HOLD SCOPE). Le alternative trovate
sono rilievi da correggere nel documento (R6, R7), non decisioni di questa skill. "No new approach decision was needed."

### 0E. Modalità

`Mode: HOLD SCOPE; approved decisions: none.` (uscita di `gstack-ceo-mode-handoff`). Motivo: il bersaglio è una stima
già scritta da rendere corretta; HOLD controlla premesse, conti e piani B senza proporre lavoro nuovo, mentre
SELECTIVE aprirebbe aggiunte che Mirko non ha chiesto. Deciso da Claude, da rivedere.

### 0G. Analisi HOLD SCOPE

1. Complessità: il documento propone 2 meccanismi (VPI nostra + guscio DPI) e una terza strada (transazioni) rimandata.
   Con meno parti si ottiene lo stesso: guscio DPI unico per cocotb e UVM (R6).
2. Minimo per la domanda di Mirko: tabella ore cocotb e UVM con motivi, mappa, velocità coerente, posto nel piano v4.
3. Invarianti: 0 €, nessun contatto, ogni numero con etichetta e due modi. Rispettati tranne il secondo modo del conto
   UVM, che ripete la stessa formula (R1).

### 0I. Interrogazione nel tempo (per chi farà C0/U0)

- Ora 1: serve sapere che PIANO-v4 è il piano in vigore e che la voce D esiste (R3); che cocotb/Verilator non sono qui.
- Ore 2-3: ambiguità su quando si leggono le uscite (C3/U2, R7) e su quali nomi sono visibili (R10).
- Ore 4-5: sorpresa: i chip veri hanno più clock (R8); il banco di coreblocks non misura solo Python (R9).
- Ore 6+: si vorrà una misura propria del costo del banco su questa macchina (C0 la prevede: bene).
Sforzo: le correzioni al documento sono circa 2-3 h di Claude (CC) / 1-2 giorni di una persona.

## Sezioni della skill

### 1. Architettura
Scope: HOLD, nessuna aggiunta accettata. Diagramma (come lo propone il documento, con il punto di R6):
```
 banco cocotb (Python)      banco UVM (SV)          banco C++/DPI (PIANO-v4 voce D)
        |  VPI                   | DPI-C                     | DPI
        v                        v                           v
 [VPI nostra C1-C2]   [guscio SV in un simulatore]   [bridge CPU<->FPGA]     <- 3 ponti per la stessa cosa
        \_______________________ | __________________________/
                                 v
                 libmotore.so (modello C++) / runtime host + FPGA
                 comando "corri N cicli o finché il segnale cambia" (C6/U7)
```
Rilievi: tre ponti dove ne basta uno (R6); il comando "a blocchi" è giusto e va nel progetto del core (il documento lo
dice, STIMA:104-107), ma manca il suo piano B (R14). Punto unico di rottura: la semantica di lettura delle uscite
nello stesso ciclo (C3/U2, R7). Rollback: è un documento, si corregge.

### 2. Mappa errori e recupero (a livello di capacità)
```
 CAPACITÀ                 | COSA PUÒ ANDARE STORTO                        | CLASSE
 libreria VPI cocotb      | non si carica nel nostro programma            | rischio C0 (piano B1/B2: c'è)
 fasi cocotb (C2)         | ReadWrite/ReadOnly sbagliati in silenzio      | semantica (prova C5: c'è)
 uscite nello stesso ciclo| test che legge prima del fronte               | fermato con messaggio (C3): copertura persa (R7)
 guscio UVM (U1-U2)       | regioni SV, uscite combinatorie               | semantica (prova U5: c'è)
 backdoor (U3)            | nome non trovato (fili interni, nomi persi)   | NON MAPPATO: chi lo vede? (R10, R14)
 chip del cliente         | più clock / reset asincroni                   | fuori stima (U6): blocca tutto (R8)
 velocità                 | banco più pesante del previsto                | piano B "solo test lungo": c'è
 comando a blocchi (C6)   | il core non lo regge in tempo                 | NESSUN piano B (R14)
```
GAP: U3 nome non trovato e C6 senza piano B. Ogni gap ha il suo rilievo.

### 3. Sicurezza
Nessuna superficie nuova (documento di ricerca). Un punto concreto: U8 "licenza del cliente nel nostro cloud" va letto
con `vendita/COME-VENDERE.md` (vendita nel conto AWS del cliente: lì la licenza è già sua). Probabilità bassa, impatto
medio, non mitigato nel testo: rientra in R3 (allineare al piano in vigore). Nessun altro rilievo.

### 4. Flussi di dati e casi limite
```
 annuncio -> lettura -> codifica 0/1 (regola "nomina") -> aziende.csv -> mappa.py / mappa.awk -> %
     |            |              |
  scaduto      citazione      UVM citato come "esperienza accettata" (Fractile) -> regola ambigua (R11)
  (link morto) parziale       ricerca con "UVM cocotb" -> campione spinto (detto nel documento: ok)
```
Casi limite del conto velocità: N=1 con banco pesante (R9, sensibilità 1,25-2,21× per 20-200 µs); T_VER usato in due
significati diversi (R1).

### 5. Qualità
- Duplicazione: il guscio compare due volte (B1 12-18 h, U1 8-12 h) e una terza in PIANO-v4 voce D (R3, R6).
- Incoerenze di testo: 55-90 h (R5); "UVM subito dopo la fase 6 o come fase 5b" (STIMA:27) contro "fase 5b" (§5);
  $ contro € del piano v4; riga "cosa vendiamo" senza "che usano Verilator" (HANDOFF:28) (R13).

### 6. Test (cosa prova cosa)
| Cosa | Prova nel documento | Errore che prende | Mancante |
| --- | --- | --- | --- |
| conteggi | `mappa.py` = `mappa.awk` | errore di somma | nessuno (regola di codifica: R11) |
| velocità cocotb | `velocita.py` = `velocita.awk` | errore aritmetico | sensibilità al banco (R9) |
| velocità UVM | stessa formula in awk (riga 15) | solo aritmetica | **un secondo modo che derivi il modello da capo** (R1) |
| ore | somme a mano | — | ok (rifatte: 45-68, 47-73) |
| C5/U5 | hash per ciclo contro Verilator | semantica C2/U2 | caso "uscita combinatoria nello stesso ciclo" (R7) |

### 7. Prestazioni
Il conto centrale del documento è prestazionale ed è il punto più forte: con il banco che interviene ogni 20 cicli si
tiene il 90% del 3× (2,72/2,69×, `verifica.txt` §5). Problemi: modello UVM (R1), etichetta e unicità del banco cocotb
(R9), t_x (R12).

### 8. Osservabilità
Per un futuro ponte: il numero che dice se funziona è "quota del tempo nel banco" per corsa; il documento non chiede di
misurarla nel prodotto. Non è un rilievo a parte (HOLD SCOPE): è dentro C0 (misura del costo di cocotb) e va tenuto.

### 9. Rilascio
Nessun rilascio. Ordine giusto: C0/U0 (prove a 0 €) prima di ogni ora di FPGA: rispettato.

### 10. Traiettoria
Reversibilità 5/5 (documento). Debito: due ponti invece di uno (R6). Dipendenza di percorso: proporre la fase 5b UVM
prima dei più clock (PIANO §8: "dopo la fase 6") inverte l'ordine (R8).

### 11. Design
SKIPPED (no UI scope).

## Outside Voice
`CODEX_MODE: not_installed` (codex assente). Ripiego nativo: richiede un agente "Plan" in background con TaskStop; in
questa istanza non c'è lo strumento Agent. **Outside voice unavailable: Plan agent type not offered. Fix: lanciare il
revisore esterno del progetto (altra istanza di Claude con solo i file). (OUTSIDE_VOICE_UNAVAILABLE)**
Regola di `CLAUDE.md` (sezione gstack): quando il revisore della skill manca si lancia comunque un'altra istanza di
Claude con solo i file e la domanda. Questa istanza non può lanciarla: **il giro non è finito** finché chi ha chiesto
la revisione non lancia il revisore esterno nuovo su `STIMA.md` e i file di `lab/rtl-fpga/testbench-clienti/`.

## Decision ledger
| ID e padrone | Contratto e prova | Attuale | Proposto | Stato | Approvazione |
| --- | --- | --- | --- | --- | --- |
| MODE (skill) | HOLD SCOPE | HOLD | — | approved | deciso da Claude, da rivedere (compito) |
| R1-R14 (chi scrive STIMA.md) | rilievi sotto | testo attuale | correzioni sotto | unresolved | serve il sì di Mirko |

Approval readiness: PASS (MODE: compito del chiamante; R1-R14 restano proposte non applicate).

## Rilievi (voto, prova)

1. **ALTO — il modello UVM sottostima la velocità (STIMA:22, 95-96; `velocita.py:28-33`, `velocita.awk:15`).** Il conto
   cocotb usa T_VER = 107,87 µs come tempo del **solo chip** (il banco si aggiunge sopra), quello UVM lo usa come
   **chip + banco** (`dut_ver = (1-s)*T_VER`), ma il nostro chip resta T_NOI = T_VER/3: così il chip da solo va 2,40×
   (s=20%) e 1,50× (s=50%) invece del 3× del traguardo. Prova (`python3 -I /tmp/ceo/verifica.py` e
   `awk -f /tmp/ceo/verifica.awk`, uguali): banco = s/(1−s)·T_VER → s=20%: **2,08 / 1,85** (doc 1,81 / 1,60);
   s=50%: **1,48 / 1,40** (doc 1,17 / 1,08); altro modo coerente (T_VER totale, nostro chip = (1−s)·T_VER/3): 2,06 /
   1,79 e 1,46 / 1,32. Il fatto che l'awk dia lo stesso numero non prova il modello: la riga 15 è la stessa formula
   semplificata. **Correzione:** banco = s/(1−s)·T_VER in `velocita.py`, secondo modo che parte dalla frase DVCon (80%
   chip, 20% banco del tempo totale) scritto da capo; UVM a segnali **circa 1,3-2,1×**, non 1,1-1,8×.
2. **ALTO — per chi usa UVM il confronto non è Verilator MT (STIMA:88-96, 188).** Solo 1 azienda su 19 nomina Verilator
   (Fractile, `verifica.txt` §7); chi scrive UVM lo fa girare su un simulatore commerciale (5 su 19 lo nominano;
   OpenTitan: VCS per la firma, "Verilator non per UVM"; CORE-V-VERIF: UVM su xrun/vcs/vsim, Verilator solo banco core)
   e 11 su 19 hanno emulazione o prototipi. Il cliente del piano è "chi usa Verilator e non compra emulatori"
   (HANDOFF:28, PIANO §1). Quindi "16 su 19" e "1,1-1,8× contro Verilator MT" misurano due cose diverse, e il
   campione è in gran parte fuori dal cliente del piano: il documento non lo dice. **Correzione:** scrivere che per i
   16 UVM la base è il simulatore commerciale (velocità NON VERIFICATA, non pubblica) e l'emulatore; dire chiaramente
   la tensione con la riga "cosa vendiamo"; non usare "16 su 19" come mercato del prodotto senza questa nota.
3. **ALTO — piano di riferimento sbagliato (STIMA:186-188, §5).** Il documento si appoggia a `PIANO.md` (v1: "fase 5
   solo banchi Verilog", §8, settimane). `CLAUDE.md` nomina come piano `PIANO-v3.md`; `PIANO-v4.md` (15/12) dice di
   sostituirlo (riga 3). In tutti e due la fase 5 ha la catena B-E con la stessa **voce D** (v3:180, "+3 settimane";
   v4:400-403, 21,5 g di fase); in v4 la **voce D** ("la parte C++/DPI gira sulla CPU e parla con le FPGA come i bridge di FireSim",
   100,14 €, +21 g, righe 400-403) è lo stesso meccanismo di B1/U1/U2 e del comando a blocchi C6/U7. Rischio: ore
   contate due volte e due progetti per lo stesso pezzo. **Correzione:** rifare §5 su PIANO-v4, in giorni e €, con il
   guscio e il ponte CPU-FPGA come parte della voce D, e solo il lavoro in più (VPI, fasi cocotb, backdoor UVM) come
   aggiunta.
4. **ALTO — "la porta è UVM" non è provato per il prodotto (STIMA:27-30, 188).** Gli annunci DV misurano chi si assume,
   soprattutto per banchi di blocco; il prodotto vale sul test lungo (PIANO §2: far partire Linux), che il documento
   stesso dice essere il caso in cui il 3× resta. Per i test lunghi di SoC la prassi è software sul core più C/DPI
   (memo verifica 14-12:154-155, Chipyard "heavily uses DPI"; Electronic Design: il banco a vincoli casuali "does not
   scale up to full-SoC verification", RIPORTATO). E con UVM a ogni ciclo la velocità scende comunque a 1,3-2,1× (R1).
   **Correzione:** scrivere la conclusione come "UVM è lo strumento più chiesto nei banchi; per il test lungo, che è
   dove vendiamo, la strada è C/DPI (già in PIANO-v4 fase 5)", contare a parte chi nomina test C/C++ (6 su 19) ed
   emulazione (11 su 19), e mettere la fase 5b UVM come opzione con questi numeri, non come conseguenza di 16 su 19.
   (Non è un motivo per chiudere UVM: resta la strada per i banchi corti, con prove C0/U0 a 0 €.)
5. **MEDIO — "UVM 55-90 ore" non torna (STIMA:18).** Somme rifatte (`verifica.txt` §1): U0-U5 47-73, con U7 51-81.
   cocotb invece torna (45-68, con C6 55-88). **Correzione:** "circa 47-73 ore sul modello, 51-81 con il FPGA".
6. **MEDIO — alternativa più semplice: un solo guscio DPI per cocotb e UVM (STIMA §3-4).** cocotb gira già con Verilator
   (main `verilator.cpp` e `libcocotbvpi_verilator`, docs cocotb 2.0.1 "custom flows"); se il chip nel guscio è il nostro
   motore via DPI, la semantica delle fasi cocotb (C2, 10-14 h, "dove si sbaglia in silenzio") la fa Verilator e la
   VPI nostra (C1, 14-20 h) non serve in v1. Il documento ha già questo come piano B1 (12-18 h, "lo stesso guscio che
   serve per UVM"). Conto: C1+C2 = 24-34 h contro B1 = 12-18 h, cioè **circa 12-16 h in meno** e un solo meccanismo da
   provare (STIMATO). Costo: solo porte, niente segnali interni (che oggi il motore dà solo per registri e memorie).
   **Correzione:** proporre B1 come strada A di cocotb (deciso da Claude, da rivedere) e la VPI nostra come v2 quando
   servono i segnali interni; restano C0 ridotto, C4, C5.
7. **MEDIO — C3/U2 in v1 tolgono molti test veri, ma sul modello C++ c'è una via economica (STIMA:120, 152).** Leggere
   un'uscita combinatoria dopo aver scritto un ingresso nello stesso ciclo (per esempio `ready` che dipende da `valid`,
   letto dopo `ReadOnly`) è uno schema comune nei banchi; fermarlo con un messaggio vuol dire non supportare quei test.
   Sul modello C++ si può calcolare senza fronte con fotografia e ripristino dello stato (`fnxm_stato` esiste; manca
   la scrittura di ritorno), senza cambiare il motore. **Correzione:** aggiungere a C3 il piano B "fotografia, Vcycle,
   lettura, ripristino" con ore stimate (STIMATO 3-5 h, NON VERIFICATO) e dire quanto costa sul FPGA (due passaggi per
   ciclo).
8. **MEDIO — più clock e reset asincroni fuori stima, ma bloccano i "16 su 19" (STIMA:156).** FNX-IR §1: "un solo
   clock"; PIANO §8 mette i più domini di clock dopo la fase 6. Una fase 5b UVM prima di quel lavoro serve chip che il
   motore non può ancora far girare. **Correzione:** scrivere U6 come prerequisito di tutta la mappa (cocotb e UVM), con
   il rimando al piano, e mettere 5b dopo i più clock o dire che vale solo per chip a un clock.
9. **MEDIO — il "Python di cocotb 114 µs per ciclo" è il tempo totale della corsa (STIMA:91, 99).** coreblocks PR 1110:
   "5,116 total" per la corsa cocotb di ExceptionsSm-00 (36.167 cicli), contro 0,886 s con cxxsim; il simulatore non è
   nominato; quindi 114 µs comprende simulatore e chip piccolo, non solo Python, ed è un solo banco. I 1,2·10^8 cicli
   di #3579 sono un conto del documento (10 s a 12 MHz), non un numero riportato. Sensibilità (`verifica.txt` §4), N=1:
   20 µs → 2,21/1,94; 50 → 1,79/1,65; 114 → 1,46/1,39; 200 → 1,29/1,25. **Correzione:** chiamarlo "costo di una corsa
   cocotb per ciclo, un banco (coreblocks)", scrivere che i cicli di #3579 sono calcolati, aggiungere la fascia di
   sensibilità e la misura di C0 come numero che la sostituisce.
10. **BASSO — "il motore ha già lo stato per nome" vale solo in Python (STIMA:118, 151).** `motore.cpp:644-649`:
    `fnxm_leggi_v/scrivi_v(core, r)` e `fnxm_stato` (tutto lo stato); i nomi e le posizioni stanno in `veloce.py:162-175`
    (`self.p.ingressi[n]['parole']`, `self.indice`). Le mappe sono nel `.fnxm` (MODELLO-CPP §2), ma non c'è una funzione
    C per nome; i fili interni non ci sono. **Correzione:** scrivere in C1/U1/U3 che serve una ricerca per nome in C++
    (dentro le ore o con le sue ore) e che i fili combinatori interni non sono visibili.
11. **BASSO — la regola di conteggio dice "nomina", la codifica dice "usa" (STIMA:53; `aziende.csv:11`).** L'annuncio
    Fractile nomina UVM ("Candidates with a UVM or a strong software background are encouraged to apply") ma ha uvm=0.
    Con la regola scritta sarebbe 17 su 19 (89,5%). **Correzione:** cambiare la regola in "chiede o usa lo strumento" e
    lasciare 16; oppure scrivere i due numeri.
12. **BASSO — t_x non è il viaggio del banco (STIMA:43, `velocita.py:10`).** In NUMERI:32 e PIANO-v4:58 e 186 t_x è lo
    scambio fra FPGA (giro FPGA → memoria host → FPGA) ed è già dentro i 35,96 µs del ciclo; il documento lo somma una
    seconda volta come viaggio del banco. È un analogo ragionevole, non lo stesso numero; se gli scambi passano già
    dall'host, gli ingressi del banco possono viaggiare con loro (rt vicino a 0). **Correzione:** "stimato come t_x",
    non "lo stesso t_x", e una riga con rt = 0.
13. **BASSO — incoerenze di testo.** STIMA:27 "UVM subito dopo la fase 6 o come fase 5b" contro §5 "fase 5b"; costi FPGA
    in $ mentre PIANO-v4 usa €; la riga "cosa vendiamo" (STIMA:7-8) toglie "che usano Verilator" rispetto a HANDOFF:28;
    SiFive e OpenAI nel campione non sono startup. **Correzione:** allineare.
14. **BASSO — mancano due piani B (STIMA:104-107, 124, 153).** Il comando "corri finché il segnale cambia" (C6/U7) non
    ha ripiego se non entra nel core in tempo (per esempio: host che interroga ogni N cicli, con il costo dal conto di
    velocità); U3 non dice cosa succede a un nome che il compilatore ha tolto o fuso. **Correzione:** aggiungere i due
    ripieghi con le ore.

Rilievi cercati e non trovati (con prova): errori nei 4 programmi (`diff` vuoti); somme cocotb (45-68 giusto); conti
dei percentuali (16/19 = 84,2%, 2/19 = 10,5%, 6/19 = 31,6%, 1/19 = 5,3%, 5/19 = 26,3%, 11/19 = 57,9%: giusti);
citazioni Wilson, Asplund, Antmicro, DVCon (dicono quello che il documento riporta); campione spinto dalla ricerca
"UVM cocotb" (già dichiarato dal documento, STIMA:72-75); ore senza motivo (ogni riga C0-C6 e U0-U8 ha il suo).

## NOT in scope
- Lavoro nuovo (VPI, guscio, prove C0/U0): non chiesto; serve il sì di Mirko a ogni passo.
- Strada B a transazioni: il documento la rimanda giustamente dopo la fase 4.
- Nessuna voce in TODOS.md (non esiste, HOLD SCOPE, nessun rinvio approvato).

## What already exists
`veloce.Macchina`, `libmotore.so`, PIANO-v4 fase 5 voce D (riusabile per guscio e ponte, non riusata dal documento),
main cocotb per Verilator.

## Dream state delta
Dopo le correzioni il documento risponde a Mirko con ore giuste e un posto nel piano v4; resta lontano dall'ideale
finché non c'è un ponte unico e una misura del costo del banco su questa macchina (C0).

## Error & Rescue Registry / Failure Modes Registry
```
 CAPACITÀ           | GUASTO                      | RECUPERO? | PROVA? | CHI LO VEDE        | REGISTRATO?
 VPI cocotb         | non si carica               | sì (B1/B2)| C0     | messaggio           | sì (C0)
 fasi cocotb        | semantica sbagliata         | no        | C5     | hash diverso        | sì
 uscite stesso ciclo| lettura prima del fronte    | stop      | no     | messaggio           | sì
 backdoor UVM       | nome assente                | ignoto    | no     | ignoto              | ignoto (R10/R14)
 più clock          | chip non supportato         | no        | no     | errore compilatore  | sì (FNX-IR)
 comando a blocchi  | non pronto in fase 3        | no        | no     | velocità persa      | no (R14)
```
6 righe, 0 CRITICAL GAP (nessuna riga è insieme senza recupero, senza prova e silenziosa: il backdoor è ignoto, non
silenzioso; il comando a blocchi si vede nella velocità).

## Diagrammi
Prodotti: architettura (§1), flusso dati con rami d'ombra (§4), errori (§2). Stato, rilascio e rollback: non applicabili
(documento di ricerca). Stale Diagram Audit: STIMA.md non ha diagrammi; nessuno da aggiornare.

## Implementation Tasks
`gstack-tasks prior --phase ceo-review`: `PRIOR_TASKS: none`.
- [ ] **T1 (P1, persona: ~2h / CC: ~20min)** — STIMA §2 — correggere il modello UVM (R1) e rifarlo in un secondo modo
  scritto da capo. Verifica: s=20%, rt 2 µs → 2,08.
- [ ] **T2 (P1, persona: ~3h / CC: ~30min)** — STIMA §5 — riscrivere su PIANO-v4 e voce D (R3). Verifica: ogni riga cita
  PIANO-v4 con riga.
- [ ] **T3 (P1, persona: ~2h / CC: ~20min)** — STIMA "In breve" e §1 — base di confronto per UVM e premessa "porta" (R2,
  R4). Verifica: rilettura del revisore esterno.
- [ ] **T4 (P2, persona: ~2h / CC: ~20min)** — STIMA §3-4 — R5-R10, R14. Verifica: somme e righe citate.
- [ ] **T5 (P3, persona: ~30min / CC: ~5min)** — R11-R13. Verifica: rilettura.
JSONL non scritto: la regola del compito vieta file nel repo oltre questo rapporto (not persisted).

## Completion Summary
```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE (deciso da Claude, da rivedere)  |
  | System Audit         | PIANO-v4 in vigore, non citato; voce D      |
  | Step 0               | HOLD; 8 premesse, 5 sbagliate/non provate   |
  | Section 1  (Arch)    | 2 issues (tre ponti, piano B a blocchi)     |
  | Section 2  (Errors)  | 8 error paths mapped, 2 GAPS                |
  | Section 3  (Security)| 0 issues propri (U8 dentro R3), 0 High      |
  | Section 4  (Data/UX) | 4 edge cases mapped, 2 unhandled (R9, R11)  |
  | Section 5  (Quality) | 2 issues                                    |
  | Section 6  (Tests)   | Diagram produced, 2 gaps (R1, R7)           |
  | Section 7  (Perf)    | 3 issues (R1, R9, R12)                      |
  | Section 8  (Observ)  | 0 gaps (misura in C0)                       |
  | Section 9  (Deploy)  | 0 risks                                     |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2           |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (3 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 8 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 6 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex not_installed; native unavailable     |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (architettura, flusso dati, errori)       |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 14 (R1-R14, correzioni da approvare)        |
  | Reality rows         | 7/7 rows, 0 unverified                      |
  +====================================================================+
```

## Esito
Durata della skill: 8 min 13 s (da `gstack-skill-start` alle 11:18:33 UTC a `gstack-skill-end`, `duration_s=493`).
Log: `gstack-review-log` scritto per plan-ceo-review (issues_open, 14 aperti, 0 critical gaps) e per
codex-plan-review (unavailable); `gstack-decision-log` scritto; `gstack-review-read` eseguito.
Rilievi: CRITICO 0, ALTO 4, MEDIO 5, BASSO 5. **NON PULITO.** Il lavoro è buono nella parte che conta di più
(conteggi riproducibili, ore motivate riga per riga, piani B per cocotb e UVM, l'idea del motore "a blocchi" che tiene il
3× sui test lunghi: con un intervento ogni 20 cicli si resta a 2,7×). Le correzioni cambiano la raccomandazione CEO, non
chiudono nulla: UVM a segnali va meglio di quanto scritto (1,3-2,1×), ma il suo posto nel piano va deciso su PIANO-v4,
dopo i più clock e con la base di confronto giusta.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; 14 rilievi (4 ALTO) |
| Outside Review | codex (non installato); ripiego nativo non disponibile | Independent 2nd opinion | 0 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not_installed; agente Plan non offerto); nessuna revisione
  esterna completata.
- **VERDICT:** nessuna revisione CLEAR; eng review required.

**UNRESOLVED DECISIONS:**
- R1: modello UVM coerente (1,3-2,1×) e secondo modo da capo
- R2: base di confronto per chi usa UVM (simulatore commerciale), tensione col cliente del piano
- R3: §5 rifatto su PIANO-v4 con la voce D
- R4: conclusione "porta UVM" riscritta per il test lungo
- R5: UVM 47-73 h (51-81 con FPGA), non 55-90
- R6: guscio DPI unico come strada A di cocotb
- R7: piano B "fotografia e ripristino" per C3/U2
- R8: più clock come prerequisito della mappa
- R9: etichetta e sensibilità del costo cocotb per ciclo
- R10: ricerca per nome in C++ e fili interni
- R11: regola di conteggio "chiede o usa"
- R12: t_x come analogo, caso rt = 0
- R13: incoerenze di testo
- R14: piani B per il comando a blocchi e per U3
