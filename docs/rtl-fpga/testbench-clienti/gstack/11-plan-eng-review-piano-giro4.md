# 11. gstack `plan-eng-review`, giro 4, sulle correzioni del giro 3 a PIANO-v4 (comando "corri da solo", cocotb, UVM) — 17/12/2026

Bersaglio nominato (eccezione 2 dello scope gate): il diff `24fb692..73c1120` sul ramo `claude/agenti`, cioè le
correzioni a `docs/rtl-fpga/PIANO-v4.md` (tabella 3 r. 70-71, sezione 5 r. 119, tabella della fase 2 r. 261, fase 3
r. 377-379 e 394-401, fase 5 r. 455 e 459-465, fase 5b r. 488) e il calcolo nuovo
`lab/rtl-fpga/testbench-clienti/calendario_tre_passi.py` / `.awk` / `.dati` / `risultato_calendario_tre_passi.txt`,
dopo il giro 3 (`10-plan-eng-review-piano-giro3.md`, G3-R1..R5) e un revisore esterno (1 medio, 3 bassi).
Contesto letto: `CLAUDE.md`; `PIANO-v4.md` r. 1-130, 240-323, 349-505, 514-575 (HEAD `73c1120`, 614 righe);
`10-...giro3.md` per intero; `contratti/ISA.md` §2 e §5-§6 (r. 44-70, 125-157) e ogni riga con "host";
`STIMA.md` righe su G3 e U3 (grep); `costi_v4.py` r. 1-60; `lavori.csv` (fasi 3-6); `risultato_calendario.txt`;
`risultato_velocita.txt`.
Skill: `plan-eng-review` v1.0.0 (gstack 1.111.7.0; aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto),
letta per intero: `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (righe 1-1788),
`sections/checklist.md`. Modo non interattivo: a ogni domanda ho preso la raccomandazione, segnata **"deciso da
Claude, da rivedere"**. Prove solo in `/tmp/pe11/` (`py.txt`, `awk.txt`, `costi.txt`, `float.py`). Nessun file del
repo toccato tranne questo rapporto; le correzioni **non** sono applicate al piano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove:**
  - `calendario_tre_passi.py` rieseguito: uscita uguale a `risultato_calendario_tre_passi.txt` (`diff` vuoto); la
    versione awk sui `.dati` dà la stessa uscita (`diff` vuoto);
  - cifre del piano contro quell'uscita: 5,25-8,4 g; margine che resta 5,12-8,25 g ("5-8"); 21-34 g; 24-43 h;
    3-5,4 g; 12-22 g: tutte giuste **come conti**; il dato d'ingresso "parte 1 sul cammino critico" no (G4-R1);
  - margini dal calendario (`/tmp/pe11/float.py`, rifatto in awk): F4.1 (runtime host) ha 10 g di margine verso la fine
    (F4.2 parte al 47, F4.1 finisce al 44; F4.3 parte al 56,5, F4.2 finisce al 49,5); la fase 5 ha 13,5 g (F5.2 finisce
    al 59, F5.3 parte al 72,5); S5 dipende da F4.1 (`lavori.csv`);
  - `costi_v4.py` rieseguito: uscita uguale a `risultato_costi_v4.txt`; il diff non tocca `lab/rtl-fpga/piano-v4/`;
    +31,90 € (2 sintesi × 16 h × 0,8064 $/h, cambio 1,0855, IVA 22%, +10%) giusto;
  - velocità del diff contro `risultato_velocita.txt`: cocotb a ogni ciclo senza il banco solo clock 1,25-2,28
    ("1,25-2,3"); banco solo clock 2,22-2,77 ("2,2-2,8"); UVM 1,40-2,14 ("1,4-2,1"): giuste;
  - ISA: "un ingresso non scritto per un ciclo è un errore" (r. 142), "un posto padrone (sotto) non è mai scritto
    dall'host" (r. 144-145), definizione di padrone solo per i registri "usati in più FPGA" (r. 154-157);
  - tabelle (`pandoc -f gfm`): righe della fase 3 rese come righe intere; tabella 3 e tabella della fase 2 con 4 `|`
    in ogni riga;
  - stato di ogni rilievo del giro 3 e del revisore esterno (tabella sotto);
  - `git fetch origin claude/agenti`: niente di nuovo sul remoto; `cc057aa`..`73c1120` non ancora spinti.
- **NON verificato:** la frase "Mirco ha detto nel progetto (17/12/2026) che conta l'ordine dei passi, non la data"
  (r. 378-379): nel repo c'è solo in PIANO-v4 (`grep -rn "ordine dei passi\|non la data"`) e nella parte della chat
  del progetto che ho letto (le prime 40 voci, del 14/12) non c'è; è una decisione riportata, da confermare. La durata
  vera dei lavori (tutte STIMATE). Se la CL permette di leggere il segnale con lo scambio (manca `CL.md`).

## Preambolo e avvio

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (**non fatto**), `BRANCH:
  claude/agenti`, `SESSION_KIND: interactive` (trattato come non interattivo per ordine del chiamante), `TELEMETRY:
  off`, `LEARNINGS: 0`, `GSTACK_PLAN_MODE: inactive`, `SESSION_ID: 409-1797512424-cf28424a`, `TEL_START: 1797512424`.
- Blocchi di istruzioni: upgrade-flow (**non fatto**); telemetry-prompt (**non chiesto e non cambiato**: configurazione
  persistente, vietata dal chiamante).
- Brain: "brain unreachable; no cache available". Aside: `NEEDS_ASIDE` (non installato); nessuna ricerca web serviva
  (nessuno schema nuovo).
- Design doc check: "No design doc found", "No CEO plan found". Offerta di `/office-hours`: saltata (B, deciso da
  Claude, da rivedere: il bersaglio è un diff di correzioni a un piano approvato).
- Learnings: `cross_project_learnings` non impostato, **non cambiato**; ricerca: 0 voci.
- Retrospettiva: `git log` sui file del diff: 12 commit recenti, nessun revert. Nessun `TODOS.md`.
- Decisioni vincolanti (`gstack-decision-search`): due; quella del giro 3 dice "piano B parte 2 nella riserva come le
  voci C-E della fase 3": il diff fa un'altra cosa (G4-R3).
- Compiti di prima: `PRIOR_TASKS: none`.

## Stato dei rilievi del giro 3 e del revisore esterno

| Rilievo | Correzione in `73c1120` | Esito |
| --- | --- | --- |
| G3-R1 BASSO riga Parte 1 spezzata | riga unita (r. 394) | **corretto** (pandoc) |
| G3-R2 BASSO piano B oltre il tetto della fase 3 | "voce a parte con il suo sì, non contata nella riserva" (r. 401) | **corretto a metà**: nessuna delle due strade di G3-R2 (tutte e due mettevano la voce nella riserva); il tetto totale non è più il massimo (G4-R3) |
| G3-R3 BASSO padrone del modello dopo la fase 2 | "la fase 2 finché è aperta; ... il lavoro dello scambio sovrapposto" (r. 395) | **corretto**; resta un buco di date (G4-R4) |
| G3-R4 BASSO lavori fuori dalle tabelle | riga nella tabella della fase 2 (r. 261), "5b" in r. 119, due righe nella tabella 3 (r. 70-71) | **corretto** |
| G3-R5 BASSO calendario incompleto, senza programma | programma + awk + dati salvati; lavori sul cammino critico nominati; "sposterebbero la fine" | **corretto** nel metodo; un dato d'ingresso sbagliato (G4-R1) |
| Revisore esterno MEDIO: G3 e U3 su FPGA contro ISA §6 | C6 (r. 455): su FPGA vale il piano B di G3; U3 (r. 488): deposito fermato su FPGA | **corretto** nella sostanza; il motivo citato copre solo i registri su più FPGA (G4-R2) |
| Revisore esterno BASSO: C6 sul cammino critico non detto | nominato in r. 464 | **corretto** |
| Revisore esterno BASSO: margine della fase 5 vecchio | "scende a 5-8 giorni (sezione 4 non aggiornata)" | **corretto a metà**: manca la parte 1 (3,9-7,5 g, G4-R1) |
| Revisore esterno BASSO: cocotb 1,25-2,3 senza dire del banco solo clock | "senza il banco che dà solo il clock, che resta a 2,2-2,8×" (r. 377-378) | **corretto** |

Niente altro si è rotto: ISA (il diff non tocca `contratti/`; le due righe nuove citano §6 giusto), costi
(`costi_v4.py` invariato, uscita uguale; sezione 7 invariata), regola dei contratti (sezione 5: la fase 2 resta
padrone dell'ISA, il modello sta nelle sue cartelle), calendario (`risultato_calendario.txt` invariato, "sezione 4 non
aggiornata" dichiarato), velocità (tutte presenti in `risultato_velocita.txt`).

## Step 0. Scope Challenge

### A. Valutazione

- **Cosa esiste già:** `calendario.py` (+ awk) e `lavori.csv` con le dipendenze (S5 dipende da F4.1): bastano a
  contare la parte 1 nel margine giusto; `costi_v4.py` con la lista delle voci di riserva.
- **Cambi minimi:** tutte le correzioni sotto sono testo del piano e una riga del file `.dati` (G4-R1).
- **Complessità:** 5 file cambiati nel diff (piano + 4 del calcolo), 0 classi o servizi nuovi: sotto la soglia. B
  saltato.
- **Search check:** nessuno schema nuovo. **TODOS:** nessun `TODOS.md`. **Distribuzione:** nessun artefatto.

**Tabella delle premesse:**

| Premessa | Affermazione nel diff | Ricevuta | Esito |
| --- | --- | --- | --- |
| P1 | parte 1 (6-10 h) sta sul cammino critico | `risultato_calendario.txt`: F4.1 non è nel `cammino_critico`; margine 10 g | **falso** (G4-R1) |
| P2 | margine della fase 5 scende a 5-8 g | `lavori.csv`: S5 dipende da F4.1, quindi anche la parte 1 lo consuma | **incompleto**: 3,9-7,5 g (G4-R1) |
| P3 | "G1-K2 (42-67 h)" | tabella della fase 5: G1..K2 = 36-57 h; G0..K2 = 42-67 h | etichetta sbagliata, numero giusto (G0 sta anche lui prima di F5.3) |
| P4 | su FPGA l'host non scrive un posto padrone (ISA §6) | ISA r. 144-145, 154-157 | vero, ma copre solo i registri su più FPGA (G4-R2) |
| P5 | cocotb 1,25-2,3, solo clock 2,2-2,8, UVM 1,4-2,1 | `risultato_velocita.txt` | vero |
| P6 | +31,90 € oltre il tetto nel caso peggiore | `costi_v4.py` + conto in `/tmp/pe11` | vero |
| P7 | padrone del modello dopo la fase 2: lavoro dello scambio sovrapposto | PIANO-v4 r. 286-295, 307 | vero dal giorno 33 al 53; dopo, nessuno (G4-R4) |
| P8 | Mirco: "conta l'ordine dei passi, non la data" (17/12) | nessun file | NON VERIFICATO (decisione riportata) |
| P9 | tabella 3: parte 1 aspetta la regola ISA; 5b aspetta guscio, fase 4, più clock | ISA r. 142; PIANO r. 478-483 | vero |
| P10 | programma del calendario rifatto in awk con lo stesso risultato | `diff` vuoto | vero |

`unverified=1` (P8).

REALITY: premise-table finding 10 premesse, 1 falsa (P1), 3 incomplete (P2, P4, P7), unverified=1 docs/rtl-fpga/PIANO-v4.md:463
REALITY: already-done pass git fetch origin claude/agenti: niente di nuovo; HEAD 73c1120 avanti di 4 commit docs/rtl-fpga/PIANO-v4.md:1
REALITY: surface-check pass file e comandi citati esistono e girano (calendario_tre_passi.py, .awk, velocita.py, costi_v4.py, ISA.md) docs/rtl-fpga/PIANO-v4.md:460
REALITY: binding-decisions finding la decisione del giro 3 (piano B nella riserva) non è seguita né sostituita per scritto docs/rtl-fpga/PIANO-v4.md:401
REALITY: numbers finding conti rifatti uguali (Python e awk); dato d'ingresso "parte 1 critica" falso; margine fase 5 3,9-7,5 g, non 5-8 docs/rtl-fpga/PIANO-v4.md:461
REALITY: deferred-asks pass nessuna issue collegata; 5 rilievi del giro 3 e 4 del revisore esterno tutti con risposta (3 a metà) docs/rtl-fpga/PIANO-v4.md:394
REALITY: pr-count pass nessuna PR: commit diretti sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:1

### B. Selettori di complessità

Saltato: 5 file, 0 servizi nuovi.

### C. Rilievi dello Step 0

Nessun rilievo di ambito. Risultato: **scope accepted as-is**.

## 1. Architettura

`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:455, 488 — G4-R2`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:395 — G4-R4`

**Due forme (design-twice):** il diff non aggiunge moduli o confini nuovi (corregge padroni e citazioni delle forme
scelte nei giri 1-3). Bandiere rosse: (5) proprietà del modello C++ senza padrone fra il giorno 53 e la fine della fase
3 (G4-R4); (8) lista tenuta a mano: la parte 1 è scritta nella tabella della fase 3, della fase 4 e ora nel file
`.dati`, dove sta nella categoria sbagliata (G4-R1). Le altre 6 non si applicano a un testo di piano.

Dispositions: G4-R2, G4-R4 accettati (D2, D4), deciso da Claude, da rivedere; correzioni **non applicate**.

## 2. Qualità (somme, euro, coerenza, forma)

`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:461-465; lab/rtl-fpga/testbench-clienti/calendario_tre_passi.dati:4 — G4-R1`
`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:401 — G4-R3`

Somme ed euro del diff: giuste come conti (sopra). Codice condiviso: nessuna estrazione da proporre (il calcolo è di
10 righe e usa dati suoi).

Dispositions: G4-R1, G4-R3 accettati (D1, D3), deciso da Claude, da rivedere.

## 3. Test

Framework: nessuna sezione `## Testing` in CLAUDE.md; il bersaglio è un piano più un calcolo: il calcolo ha la sua
prova (secondo modo in awk, uscite uguali); le prove del piano sono proposte.

```
PERCORSI                                                  FLUSSI DEL CLIENTE
[+] calendario_tre_passi.py / .awk                        [+] Banco cocotb sul guscio su FPGA
  ├── [★★ PROVATO] stessa uscita Python e awk (diff vuoto)  ├── [★★ PROPOSTO] uscite solo al fronte (piano B di G3)
  └── [GAP] dato d'ingresso: parte 1 nel margine sbagliato  └── [★★ PROPOSTO] test che legge prima del fronte: fermato
[+] Parte 1 (runtime host): prove già scritte nel piano  [+] Banco UVM (5b) su FPGA
  └── [★★★ PROPOSTO] fuori dal giro ingresso non scritto     └── [★★ PROPOSTO] uvm_hdl_deposit fermato con messaggio
[+] Ripristino su 1 FPGA: [GAP] motivo ISA da precisare (G4-R2)
COPERTURA (proposta): 6/8 percorsi con prova scritta | GAP: 2 (G4-R1, G4-R2), 0 E2E browser, 0 eval
```

Nessun rilievo di prova nuovo oltre a G4-R1 e G4-R2 (già sopra). Regola di regressione: la regola stretta dell'ISA resta
provata fuori dal giro. Artefatto del Test Plan:
`/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261217-130412.md`.

Dispositions: nessun rilievo nuovo.

## 4. Prestazioni

Nessun rilievo. Velocità ricontrollate (P5).

## Rilievi (voto, prova, correzione)

Scala del CLAUDE.md. Ogni rilievo ha la prova. Nessun CRITICO, nessun ALTO, nessun MEDIO.

**G4-R1 — BASSO. La parte 1 è messa sul cammino critico, ma il suo lavoro (F4.1, runtime host) ha 10 giorni di
margine; consuma invece il margine della fase 5, che il piano non toglie.**
- Prova. PIANO-v4:463-465: "Sul cammino critico stanno invece regola ISA (2-3 h), parte 2 (...), parte 1 (6-10 h) e
  C6"; `calendario_tre_passi.dati` r. 4: `critico;parte 1 nel runtime host (fase 4);6;10`. La parte 1 sta "dentro il
  runtime host della fase 4" (r. 394), cioè F4.1. `risultato_calendario.txt`: F4.1 non è nella riga `cammino_critico`;
  F4.1 finisce al 44, F4.2 parte al 47, F4.2 finisce al 49,5 e F4.3 parte al 56,5: 10 g di margine (uguale a
  `margine_S4_g,10.0`). In `lavori.csv` S5 dipende da F4.1: le stesse 6-10 h spostano l'inizio della fase 5 e
  consumano i suoi 13,5 g insieme a G0-K2. Conto (`/tmp/pe11/float.py`, rifatto in awk): margine della fase 5 che resta
  con 8 h/g = 13,5 − (42..67 + 6..10)/8 = **3,9-7,5 g**, non "5-8"; lavori davvero sul cammino critico 18-33 h =
  **2,25-4,1 g** con 8 h/g e **9,1-16,75 g** con il ritmo della fase 2, non "3-5,4" e "12-22". Le conclusioni non
  cambiano verso (a 8 h/g sta nel margine; con il ritmo della fase 2 no), quindi è basso.
- Correzione: nel `.dati` la parte 1 come `margine` (non `critico`), con il programma che somma i lavori nel margine;
  nel piano "margine che scende a 3,9-7,5 giorni (G0-K2 e parte 1)" e "regola ISA, parte 2 e C6: 18-33 h, fino a
  2,25-4,1 giorni con 8 h al giorno, fino a 9-17 giorni con il ritmo della fase 2". Già che ci si è: "G1-K2 (42-67 h)"
  → "G0-K2 (42-67 h)" (G1-K2 da solo è 36-57 h; il numero giusto è 42-67 perché anche G0 sta prima di F5.3).

**G4-R2 — BASSO. Il motivo ISA dato per G3 e U3 su FPGA copre solo i registri usati in più FPGA: su 1 FPGA non c'è
nessun posto padrone, eppure il ripristino resta impossibile, per un'altra regola.**
- Prova. PIANO-v4:455 (C6, "prove su 1 FPGA (PicoRV32, Rocket, SoC medi)"): "l'host non scrive mai un posto padrone
  (ISA §6)"; r. 488 (U3): "su FPGA l'host non scrive i posti padrone (ISA §6)". ISA r. 154-155: "Un registro RTL usato
  in più FPGA ha un posto **padrone** ... e posti **copia** nelle altre". Su 1 FPGA (e, su 8 FPGA, per ogni registro che
  sta in una sola FPGA) non ci sono posti padrone, quindi la regola citata non vieta niente. Il divieto vero è un
  altro: ISA r. 56-57 (fra due Vcycle l'host consegna gli `XSEND` e scrive gli ingressi, e basta) e r. 143 ("ogni
  registro scritto dall'host (una parola di un ingresso o una destinazione di uno scambio)"). La conclusione del piano
  resta giusta, anzi più forte; chi legge solo la citazione può pensare che su 1 FPGA il ripristino si possa fare.
- Correzione: in r. 455 e r. 488 "l'host scrive solo ingressi e scambi (ISA §2 punto 4, §6 'Posti dell'host'), mai lo
  stato dei registri RTL".

**G4-R3 — BASSO. Il piano B della parte 2 è diventato "una voce a parte, non contata nella riserva": non è nessuna
delle due strade del giro 3, e il "tetto bloccato" del piano smette di essere il massimo.**
- Prova. PIANO-v4:401: "allora è una voce a parte con il suo sì, non contata nella riserva della sezione 7". G3-R2
  proponeva o la riserva (`costi_v4.py`) o "se no, voce della riserva con il sì di Mirco": tutte e due nella riserva; la
  decisione registrata (`gstack-decision-search`) dice "piano B parte 2 nella riserva come le voci C-E della fase 3".
  PIANO-v4:20 e sezione 7: "tetto bloccato 3.818,16 €"; nel caso peggiore con il piano B la spesa possibile è
  3.818,16 + 31,90 = 3.850,06 €, e la sezione 9 voce 7 chiede un sì a parte solo per "ogni voce a pagamento della
  riserva". Somma piccola e dichiarata nel testo della fase 3, quindi basso.
- Correzione (deciso da Claude, da rivedere): la riga "fase3 piano B comando 2 sintesi x 16 h" in `costi_v4.py` e
  `costi_v4_awk.sh` (riserva 965,12 €, tetto totale 3.847,16 €, conto del giro 3), aggiornando r. 20 e la sezione 7;
  oppure scrivere nella sezione 7 che il tetto vale senza questa voce.

**G4-R4 — BASSO. Il padrone del modello per il piano B della parte 2 esiste solo fino al giorno 53; il piano B può
arrivare fino al 56,5.**
- Prova. PIANO-v4:395: il modello lo scrive "la fase 2 finché è aperta; se la parte 2 arriva dopo (piano B qui sotto),
  il lavoro dello scambio sovrapposto". Quel lavoro "parte al giorno 33" (r. 307) e dura 20 g installazione compresa
  (tabella r. 286-295): chiude al giorno 53. Il piano B vale "dopo le sintesi della fase 3" (r. 400), cioè dopo il 47, e
  la fase 3 resta aperta fino al 56,5 (F3.5 prove su 1 FPGA 47-54, F3.6 54-56,5, `risultato_calendario.txt`).
  Controesempio: le prove su 1 FPGA mostrano al giorno 54 che serve la parte 2: la fase 2 ha chiuso (33), il lavoro
  dello scambio sovrapposto ha chiuso (53), e la regola dei contratti della sezione 5 (r. 126-131) copre i tre file di
  contratto, non il modello.
- Correzione: "...poi chi ha bisogno di cambiarlo, con la stessa regola (opzione spenta per difetto, avviso ai thread
  che lo usano)", cioè la regola della sezione 5 estesa al modello.

**Note che non sono rilievi:**
- Il file `.dati` e il `.py` hanno gli stessi numeri scritti due volte (il `.py` non legge il `.dati`): oggi sono
  uguali; il secondo modo è indipendente nel calcolo, non nei dati.
- L'uscita della versione awk non è salvata in un file (le altre prove del piano salvano `risultato_*_awk.txt`).
- La frase di Mirco sul calendario (r. 378-379) non è nei file: da confermare con lui, non è un errore provato.

## NOT in scope

- Ricalcolare la sezione 4: il piano dice che Mirco ha scelto di non farlo; qui si chiede solo che il conto metta ogni
  lavoro nel margine giusto (G4-R1).
- Scrivere la regola ISA per la scrittura dello stato su FPGA: il piano la dichiara "da stimare".
- Dividere le 5 h di f2.48xlarge della prova finale fra DPI e test cocotb: lavoro della fase 5.

## What already exists

- `lavori.csv` + `calendario.py` (+ awk): già dicono che F4.1 ha 10 g di margine e che S5 dipende da F4.1 (G4-R1).
- `costi_v4.py` (+ awk) con la lista della riserva: posto della voce del piano B (G4-R3).
- Regola dei contratti della sezione 5 (r. 126-131): forma da estendere al modello (G4-R4).

## Diagrammi

```
Dove cadono le ore nuove (calendario di risultato_calendario.txt):
F2.3..F2.7 (critico) <- regola ISA 2-3 h                          -> sposta la fine
F3.1 (0,5 g di margine) <- parte 2 RTL 6-10 h                     -> oltre 4 h sposta la fine
F4.1 (10 g di margine) <- parte 1 6-10 h --S5--> fase 5 (13,5 g)  -> NON sposta la fine; consuma il margine della fase 5 (G4-R1)
F5.0..F5.2 <- G0-K2 42-67 h                                       -> consuma il margine della fase 5
F5.3 (critico) <- C6 10-20 h                                      -> sposta la fine
Padrone del modello: fase 2 (fino al 33) -> scambio sovrapposto (33-53) -> ? (53-56,5, G4-R4)
```

## Failure modes

| Percorso nuovo | Guasto realistico | Prova o gestione nel piano | Visibile? |
| --- | --- | --- | --- |
| margine della fase 5 | G0-K2 e parte 1 insieme lo superano prima del previsto | conto senza la parte 1 (G4-R1) | visibile (data della fase 5) |
| ripristino su 1 FPGA | si prova a scrivere lo stato dall'host | il piano B di G3 lo ferma su FPGA; motivo da precisare (G4-R2) | visibile (messaggio) |
| piano B della parte 2 nel caso peggiore | spesa oltre il tetto bloccato | voce a parte con un sì (G4-R3) | visibile (protezioni di spesa) |
| modello dopo il giorno 53 | nessuno può scriverlo | nessuna (G4-R4) | visibile (regola delle cartelle) |

Gap critici: 0 (nessun guasto silenzioso senza prova).

## Worktree parallelization strategy

Sequential implementation, no parallelization opportunity (un file di piano e due file del calcolo; più `costi_v4.py`
se si sceglie la riserva in G4-R3).

## Implementation Tasks

Earlier lists: `PRIOR_TASKS: none` (le liste dei giri 1-3 sono nei rapporti 08-10).

- [ ] **T1 (P3, human: ~20min / CC: ~5min)** — calendario — parte 1 nel margine della fase 5, non sul cammino critico
  - Surfaced by: Qualità — G4-R1
  - Files: `lab/rtl-fpga/testbench-clienti/calendario_tre_passi.{dati,py,awk}`, `risultato_calendario_tre_passi.txt`, `docs/rtl-fpga/PIANO-v4.md:461-465`
  - Verify: due uscite uguali; margine 3,9-7,5 g; critici 18-33 h, 2,25-4,1 g, 9,1-16,75 g
- [ ] **T2 (P3, human: ~5min / CC: ~1min)** — PIANO-v4 fasi 5 e 5b — motivo ISA giusto
  - Surfaced by: Architettura — G4-R2
  - Files: `docs/rtl-fpga/PIANO-v4.md:455, 488`
  - Verify: confronto con ISA r. 56-57 e 143
- [ ] **T3 (P3, human: ~20min / CC: ~5min)** — costi — piano B della parte 2 nella riserva (o nota nella sezione 7)
  - Surfaced by: Qualità — G4-R3
  - Files: `docs/rtl-fpga/PIANO-v4.md:20, 401, sezione 7`; `lab/rtl-fpga/piano-v4/costi_v4.py`, `costi_v4_awk.sh`
  - Verify: due uscite uguali (riserva 965,12 €, tetto 3.847,16 €)
- [ ] **T4 (P3, human: ~5min / CC: ~1min)** — PIANO-v4 fase 3 — padrone del modello dopo il giorno 53
  - Surfaced by: Architettura — G4-R4
  - Files: `docs/rtl-fpga/PIANO-v4.md:395`
  - Verify: confronto con r. 126-131 e r. 307

Stima degli sforzi: testo e calcoli, rapporto umano/CC circa 3-5×. JSONL per `/autoplan`: non scritto (andrebbe in
`.gstack/tmp` nel repo; il chiamante vieta file nel repo oltre al rapporto) — **not persisted**.

## Outside Voice

Preflight: `codex_reviews` non impostato (non disabilitato), `codex` non installato → `CODEX_MODE: not_installed`.
Native fallback: richiede il tipo di agente Plan, TaskStop e i compiti in sottofondo; **questa sessione non offre lo
strumento Agent**. "Outside voice unavailable: codex not_installed; Plan agent type not offered. Fix: install Codex or
run where the Agent tool is offered. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)"
Registrato con `gstack-review-log` come `unavailable`. **Per la regola del CLAUDE.md il revisore esterno (un'altra
istanza di Claude con solo i file e la domanda) va lanciato dal chiamante:** questo rapporto non lo sostituisce.

## TODOS.md

Nessun `TODOS.md`; nessun TODO proposto (tutte le correzioni sono testo e conti: T1-T4).

## Decision ledger

Modo non interattivo: ogni domanda preparata con la raccomandazione e decisa così, **"deciso da Claude, da rivedere"**.
Per ogni D: A) correggere come scritto nel rilievo; B) lasciare il testo; raccomandazione A perché il rilievo ha la
prova. Griglia: una riga per scelta indipendente, valore attuale = testo di `73c1120`.

| ID | Rilievo | Plan baseline | Scelta | Accepted scope |
| --- | --- | --- | --- | --- |
| D1 | G4-R1 BASSO | parte 1 "critica", margine 5-8 g | A (deciso da Claude, da rivedere) | parte 1 nel margine della fase 5; cifre nuove; G0-K2 |
| D2 | G4-R2 BASSO | motivo "posto padrone" | A | motivo §2 punto 4 e §6 "Posti dell'host" |
| D3 | G4-R3 BASSO | voce a parte fuori dalla riserva | A: riserva (deciso da Claude, da rivedere) | voce in `costi_v4.py` + awk, o nota nella sezione 7 |
| D4 | G4-R4 BASSO | padrone del modello fino al 53 | A | regola della sezione 5 estesa al modello |

Approval readiness: PASS (D1-D4, risposte: decisioni automatiche autorizzate dal chiamante, "deciso da Claude, da
rivedere"; nessuna correzione applicata in questo passo).

## Unresolved decisions

Nessuna di questa revisione (tutte decise da Claude, da rivedere). Restano 14 decisioni aperte della CEO review di
STIMA (registro gstack), non di questo bersaglio.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY` sotto), 1 unverified premise
- Architecture Review: 2 issues found (G4-R2, G4-R4, BASSI)
- Code Quality Review: 2 issues found (G4-R1, G4-R3, BASSI)
- Test Review: diagram produced, 2 gaps identified (gli stessi G4-R1 e G4-R2)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (not installed; Plan agent type not offered) — revisore esterno da lanciare dal chiamante
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)

**In breve: 0 CRITICI, 0 ALTI, 0 MEDI, 4 BASSI (G4-R1..R4). Esito per la regola del CLAUDE.md: PULITO (zero critici
o alti provati); i 4 bassi vanno corretti o scritti con il motivo, e la correzione ripassa da un revisore nuovo.** Del
giro 3: G3-R1, R3 (con un buco di date, G4-R4), R4, R5 (con un dato d'ingresso sbagliato, G4-R1) corretti; G3-R2
corretto a metà (G4-R3). Del revisore esterno: il medio corretto nella sostanza (motivo da precisare, G4-R2); dei tre
bassi due corretti e uno a metà (margine, G4-R1). ISA, costi della sezione 7, regola dei contratti, calendario e
velocità: niente rotto.

`gstack-plan-reality check --phase eng` su questo file: `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=1 verdict=complete`.
Review log: `plan-eng-review` issues_open (4 issues, 0 critical gaps), `codex-plan-review` unavailable, commit `73c1120`.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | issues_open (su STIMA, non su questo diff) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | codex via `/plan-eng-review` | Independent 2nd opinion | 5 | unavailable | codex not_installed; Plan agent type not offered |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 4 | ISSUES OPEN | 4 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not installed; Plan agent type not offered); nessun reperto.
  Il revisore esterno del CLAUDE.md va lanciato dal chiamante.
- **VERDICT:** nessuna revisione CLEAR per gstack (4 rilievi BASSI aperti); eng review required. Per la regola del
  CLAUDE.md: 0 critici e 0 alti, quindi pulito con 4 bassi da correggere o motivare.

**UNRESOLVED DECISIONS:**
- nessuna di questa revisione (D1-D4 decise da Claude, da rivedere)
- + 14 unresolved from prior reviews
