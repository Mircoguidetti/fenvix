# 12. gstack `plan-eng-review`, giro 5, sulle correzioni del giro 4 a PIANO-v4 (comando "corri da solo", cocotb, UVM) — 17/12/2026

Bersaglio nominato (eccezione 2 dello scope gate): il diff `73c1120..987b851` sul ramo `claude/agenti`, cioè le
correzioni a `docs/rtl-fpga/PIANO-v4.md` (sezione 4 r. 112-113, fase 3 r. 396 e 402-403, fase 5 r. 456 e 461-467,
fase 5b r. 490) e a `lab/rtl-fpga/testbench-clienti/calendario_tre_passi.py` / `.awk` / `.dati` /
`risultato_calendario_tre_passi.txt`, dopo il giro 4 (`11-plan-eng-review-piano-giro4.md`, G4-R1..R4) e un revisore
esterno (2 bassi: parte 1 non sul cammino critico ma nel margine della fase 5; "G1-K2 (42-67 h)" è G0-K2).
Contesto letto: `CLAUDE.md`; `PIANO-v4.md` r. 1-40, 83-150, 247-325, 350-478, 516-600 (HEAD `987b851`, 616 righe);
`11-...giro4.md` per intero; `contratti/ISA.md` §2 (r. 44-70) e §5-§6 (r. 129-157); `costi_v4.py` per intero;
`lavori.csv`; `risultato_calendario.txt`; i tre file del calcolo dei tre passi.
Skill: `plan-eng-review` v1.0.0 (gstack 1.111.7.0; aggiornamento 1.112.1.0 disponibile e **non** fatto, come chiesto),
letta per intero: `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (righe 1-1788). Modo non
interattivo: a ogni domanda ho preso la raccomandazione, segnata **"deciso da Claude, da rivedere"**. Prove solo in
`/tmp/pe12/` (`py.txt`, `awk.txt`, `costi.txt`, cartelle `c3`, `c5.08`, `c10`, `c10.5`, `c_*` con `lavori.csv`
modificato). Nessun file del repo toccato tranne questo rapporto; le correzioni **non** sono applicate al piano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove:**
  - `calendario_tre_passi.py` rieseguito: uscita uguale a `risultato_calendario_tre_passi.txt` (`diff` vuoto); la
    versione awk sui `.dati` dà la stessa uscita (`diff` vuoto);
  - cifre del piano contro quell'uscita: 48-77 h nel margine → 6-9,6 g con 8 h/g, margine che resta 3,88-7,50 g
    ("3,9-7,5"), 24,36-39,08 g col ritmo della fase 2 ("24-39"); critici 18-33 h → 2,25-4,12 g ("2,25-4,1") e
    9,14-16,75 g ("9-17"): giuste;
  - G0..K2 nella tabella della fase 5: 6+11+10+6+9 = 42, 10+17+15+10+15 = 67: "G0-K2 (42-67 h)" giusto;
  - calendario vero rifatto con `calendario.py` e `lavori.csv` modificato (in `/tmp/pe12`): F4.1 allungato di 3, 5,08 e
    10 g → fine sempre 86,5 g; di 10,5 g → 87,0 g. Quindi F4.1 ha **10 g** di margine sulla fine (3 g solo prima di
    spostare F4.2). F4.1 +1,25 g e F5.1 +8,375 g (massimi a 8 h/g) → fine 86,5; F4.1 +5,08 e F5.1 +34,01 (massimi col
    ritmo della fase 2) → fine 112,1 = 86,5 + 39,08 − 13,5: la somma "nel margine della fase 5" è giusta;
  - `costi_v4.py` rieseguito: uscita uguale a `risultato_costi_v4.txt`; il diff non tocca `lab/rtl-fpga/piano-v4/`;
    sezione 7 invariata; 2 sintesi × 16 h × 0,8064 $/h (listino, m7i.4xlarge) = 29,00 € con la regola delle voci della
    riserva, 31,90 € con il +10% dei tetti di fase;
  - ISA: §2 punto 4 (r. 56-57) e §6 "Posti dell'host" (r. 143-145) dicono quello che il piano ora cita;
  - tabelle: le righe cambiate (r. 396, 456, 490) hanno 4 `|`; `pandoc -f gfm` le rende;
  - `git fetch origin claude/agenti`: niente di nuovo sul remoto; HEAD avanti di 5 commit non spinti.
- **NON verificato:** la durata vera dei lavori (tutte STIMATE); se l'host possa ripristinare lo stato ricaricando il
  programma (ISA §2 punto 1, "Caricamento (una volta)": l'ISA non lo prevede a metà corsa, quindi non è un rilievo).

## Preambolo e avvio

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (**non fatto**), `BRANCH:
  claude/agenti`, `SESSION_KIND: interactive` (trattato come non interattivo per ordine del chiamante), `TELEMETRY:
  off`, `LEARNINGS: 0`, `GSTACK_PLAN_MODE: inactive`, `SESSION_ID: 409-1797512878-11a7761b`, `TEL_START: 1797512878`.
- Blocchi di istruzioni: upgrade-flow (**non fatto**); telemetry-prompt (**non chiesto e non cambiato**: configurazione
  persistente, vietata dal chiamante).
- Brain: "brain unreachable; no cache available". Aside: `NEEDS_ASIDE`; nessuna ricerca web serviva.
- Design doc check: "No design doc found", "No CEO plan found". Offerta di `/office-hours`: saltata (B, deciso da
  Claude, da rivedere: bersaglio = correzioni a un piano approvato).
- Learnings: `cross_project_learnings` non impostato, **non cambiato**; ricerca: 0 voci.
- Retrospettiva: `git log` sui file del diff: 8 commit recenti, nessun revert. Nessun `TODOS.md`. `PRIOR_TASKS: none`.
- Decisioni vincolanti (`gstack-decision-search`): giro 4 "parte 1 nel margine della fase 5; piano B parte 2 nella
  riserva": il diff segue la prima; la seconda a parole sì, nei conti no (G5-R2).

## Stato dei rilievi del giro 4 e del revisore esterno

| Rilievo | Correzione in `987b851` | Esito |
| --- | --- | --- |
| G4-R1 BASSO parte 1 sul cammino critico | parte 1 sommata a G0-K2 nel margine della fase 5 (`.dati` r. 1, `.py` r. 9, piano r. 461-467); critici 18-33 h | **corretto** nei conti; il margine di F4.1 è scritto 3 g invece di 10 g (G5-R1) |
| G4-R2 BASSO motivo ISA solo per registri su più FPGA | "l'host scrive solo le parole degli ingressi e le destinazioni degli scambi (ISA §2 punto 4 e §6, 'Posti dell'host')" (r. 456, 490) | **corretto** (ISA r. 56-57, 143-145) |
| G4-R3 BASSO piano B parte 2 fuori dalla riserva | "voce della riserva con il suo sì (sezione 9, voce 7). Non è ancora sommata ... salirebbe a 3.850,06 €" (r. 403) | **corretto a metà**: voce nella riserva a parole; numero nuovo senza programma e con un'altra regola; sezioni 1 e 7 non dicono niente (G5-R2) |
| G4-R4 BASSO padrone del modello fino al giorno 53 | "se anche quel lavoro ha chiuso (giorno 53), la fase 3 stessa, ... come eccezione dichiarata" (r. 396) | **corretto** (stessa forma dell'eccezione del lavoro dello scambio, r. 299-305; giorno 53 = 33 + 20 g, r. 295 e 307) |
| Revisore esterno BASSO: parte 1 non critica, consuma il margine della fase 5 | come G4-R1 | **corretto** (stesso resto: G5-R1) |
| Revisore esterno BASSO: "G1-K2 (42-67 h)" è G0-K2 | "G0-K2 (42-67 h)" (r. 461) | **corretto** (somma rifatta: 42-67) |

Niente altro si è rotto: ISA (il diff non tocca `contratti/`; le citazioni nuove sono giuste), costi (`costi_v4.py`
invariato, uscita uguale; sezione 7 invariata), sezione 9 (voce 7 "ogni voce a pagamento della riserva" esiste e copre
il piano B), regola dei contratti della sezione 5 (l'eccezione nuova segue la forma di quella già scritta per il lavoro
dello scambio), calendario (`risultato_calendario.txt` e `lavori.csv` invariati; la riga nuova della sezione 4 rimanda
alla fase 5, dove il conto c'è). Nessun altro file del repo cita più i numeri vecchi (`grep` di "24-43 h", "G1-K2 (42",
"5-8 giorni" fuori da `gstack/`: niente).

## Step 0. Scope Challenge

### A. Valutazione

- **Cosa esiste già:** `calendario.py` + `lavori.csv` (danno il margine vero di F4.1, 10 g); `costi_v4.py` con la
  lista `catene` della riserva (posto della voce del piano B).
- **Cambi minimi:** testo del piano (r. 462, r. 403, sezione 7, r. 20) e una riga del calcolo (G5-R1, G5-R2).
- **Complessità:** 5 file nel diff (piano + 4 del calcolo; il rapporto 11 è un allegato di revisione), 0 classi o
  servizi nuovi: sotto la soglia. B saltato.
- **Search check:** nessuno schema nuovo. **TODOS:** nessun `TODOS.md`. **Distribuzione:** nessun artefatto.

**Tabella delle premesse:**

| Premessa | Affermazione nel diff | Ricevuta | Esito |
| --- | --- | --- | --- |
| P1 | parte 1 nel margine della fase 5 insieme a G0-K2 | `lavori.csv`: S5 dipende da F4.1; calendario rifatto: fine 112,1 = 86,5 + 39,08 − 13,5 | vero |
| P2 | "F4.1 ha 3 g di margine" | calendario rifatto: fine ferma fino a +10 g, +0,5 a +10,5 | **falso** con la definizione di margine della sezione 4 (G5-R1) |
| P3 | 6-9,6 g; 3,9-7,5 g; 24-39 g; 18-33 h; 2,25-4,1 g; 9-17 g | `py.txt` = `awk.txt` = risultato | vero |
| P4 | G0-K2 = 42-67 h | somma della tabella della fase 5 | vero |
| P5 | l'host scrive solo ingressi e scambi (ISA §2.4, §6) | ISA r. 56-57, 143-145 | vero fra due Vcycle (al caricamento scrive anche lo stato iniziale, §2.1, una volta) |
| P6 | tetto bloccato salirebbe a 3.850,06 € | nessun programma lo calcola; con la regola della riserva 3.847,16 € | **non da programma, regola diversa** (G5-R2) |
| P7 | sezione 9 voce 7 copre il piano B | PIANO r. 567-568 | vero |
| P8 | lavoro dello scambio chiude al giorno 53 | PIANO r. 295 (20 g), r. 307 (parte al 33) | vero |
| P9 | eccezione dichiarata alla regola delle cartelle | PIANO r. 299-305 (stessa forma per il lavoro dello scambio) | vero |
| P10 | sezione 4 rimanda alla fase 5 | PIANO r. 112-113 e r. 459-467 | vero |

`unverified=0`.

REALITY: premise-table finding 10 premesse, 1 falsa (P2), 1 senza programma (P6), unverified=0 docs/rtl-fpga/PIANO-v4.md:462
REALITY: already-done pass git fetch origin claude/agenti: niente di nuovo; HEAD 987b851 avanti di 5 commit docs/rtl-fpga/PIANO-v4.md:1
REALITY: surface-check pass file e comandi citati esistono e girano (calendario_tre_passi.py, .awk, calendario.py, costi_v4.py, ISA.md) docs/rtl-fpga/PIANO-v4.md:460
REALITY: binding-decisions finding decisione del giro 4 "piano B nella riserva": a parole sì, non sommato nella tabella della sezione 7 docs/rtl-fpga/PIANO-v4.md:403
REALITY: numbers finding conti dei tre passi rifatti uguali; margine di F4.1 3 g invece di 10 g; 3.850,06 € senza programma docs/rtl-fpga/PIANO-v4.md:462
REALITY: deferred-asks pass nessuna issue collegata; 4 rilievi del giro 4 e 2 del revisore esterno tutti con risposta (1 a metà) docs/rtl-fpga/PIANO-v4.md:396
REALITY: pr-count pass nessuna PR: commit diretti sul ramo claude/agenti docs/rtl-fpga/PIANO-v4.md:1

### B. Selettori di complessità

Saltato: 5 file, 0 servizi nuovi.

### C. Rilievi dello Step 0

Nessun rilievo di ambito. Risultato: **scope accepted as-is**.

## 1. Architettura

Nessun rilievo. **Due forme (design-twice):** il diff non aggiunge moduli o confini (corregge padroni e citazioni).
Bandiere rosse: (5) proprietà del modello C++ dopo il giorno 53: ora ha un padrone dichiarato (G4-R4 chiuso); (8)
lista tenuta a mano: la riserva della sezione 7 è "somma delle voci a pagamento" ma una voce della riserva sta solo nel
testo della fase 3 (G5-R2, contato sotto Qualità). Le altre 6 non si applicano a un testo di piano.

Dispositions: nessun rilievo.

## 2. Qualità (somme, euro, coerenza, forma)

`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:462; lab/rtl-fpga/testbench-clienti/risultato_calendario_tre_passi.txt:7 — G5-R1`
`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:403, 20, 529-537 — G5-R2`

Codice condiviso: nessuna estrazione da proporre.

Dispositions: G5-R1, G5-R2 accettati (D1, D2), deciso da Claude, da rivedere; correzioni **non applicate**.

## 3. Test

Framework: nessuna sezione `## Testing` in CLAUDE.md; il bersaglio è un piano più un calcolo con il suo secondo modo
(awk). Le prove del piano sono proposte.

```
PERCORSI                                                    FLUSSI DEL CLIENTE
[+] calendario_tre_passi.py / .awk                          [+] Banco cocotb sul guscio su FPGA
  ├── [★★ PROVATO] stessa uscita Python e awk (diff vuoto)    ├── [★★ PROPOSTO] uscite solo al fronte (piano B di G3)
  ├── [★★ PROVATO] somma nel margine F5 = calendario vero     └── [★★ PROPOSTO] test che legge prima del fronte: fermato
  └── [GAP] riga "oltre i 3 g": margine libero, non sulla fine (G5-R1)
[+] costi_v4.py                                             [+] Banco UVM (5b) su FPGA
  ├── [★★ PROVATO] uscita uguale al risultato salvato          └── [★★ PROPOSTO] uvm_hdl_deposit fermato con messaggio
  └── [GAP] voce del piano B fuori dalla lista catene (G5-R2)
COPERTURA: 5/7 percorsi con prova | GAP: 2 (G5-R1, G5-R2), 0 E2E browser, 0 eval
```

Regola di regressione: nessun comportamento esistente a rischio (il diff non tocca `costi_v4.py` né `calendario.py`).
Artefatto del Test Plan:
`/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261217-131041.md`.

Dispositions: nessun rilievo nuovo oltre G5-R1 e G5-R2.

## 4. Prestazioni

Nessun rilievo (il diff non tocca le velocità).

## Rilievi (voto, prova, correzione)

Scala del CLAUDE.md. Ogni rilievo ha la prova. Nessun CRITICO, nessun ALTO, nessun MEDIO.

**G5-R1 — BASSO. "F4.1 ha 3 g di margine": con la definizione di margine del piano (giorni in più senza spostare la
fine) sono 10 g; 3 g sono solo il tempo prima di spostare F4.2. La riga nuova del risultato conta giorni "oltre i 3 g"
che non spostano niente.**
- Prova. PIANO-v4:462: "la parte 1 nel runtime host (6-10 h, F4.1 ha 3 g di margine e la fase 5 la aspetta)";
  PIANO-v4:109: "Margini (STIMATI, giorni che un'attesa può durare in più senza spostare la fine)".
  `risultato_calendario_tre_passi.txt` r. 7: "parte 1 oltre i 3 g di margine di F4.1 | 8 h/g: 0.00-0.00 g | ritmo fase
  2: 0.05-2.08 g". Calendario rifatto con `calendario.py` e `lavori.csv` modificato (`/tmp/pe12/c*`): F4.1 +5,08 g
  (parte 1 col ritmo della fase 2) → F4.2 49,1-51,6, `fine_progetto_g,86.5`; F4.1 +10 g → 86,5; F4.1 +10,5 g → 87,0.
  Quindi i "0,05-2,08 g" oltre i 3 g spostano solo F4.2 (che ha 7 g suoi prima di F4.3), non la fine; è lo stesso 10
  g di `margine_S4_g,10.0` e del giro 4. Le conclusioni del piano non cambiano (il vincolo che conta è il margine della
  fase 5, giusto), quindi è basso.
- Correzione: r. 462 "F4.1 ha 10 g di margine (3 g prima di spostare F4.2) e la fase 5 la aspetta"; nel `.py`/`.awk`
  la riga diventa "parte 1 oltre i 3 g di F4.1: sposta F4.2, non la fine (F4.1 ha 10 g sulla fine)" o si toglie.

**G5-R2 — BASSO. Il piano B della parte 2 è "una voce della riserva", ma il numero nuovo 3.850,06 € non esce da
nessun programma salvato e usa la regola dei tetti di fase (+10%) invece di quella della riserva (29,00 €, cioè
3.847,16 €); le sezioni 1 e 7 continuano a dare 3.818,16 € come tetto e la riserva come "somma delle voci a
pagamento".**
- Prova. PIANO-v4:403: "allora è una voce della riserva con il suo sì (sezione 9, voce 7). Non è ancora sommata nella
  tabella della sezione 7: con tutte le voci usate il tetto bloccato salirebbe da 3.818,16 € a 3.850,06 €". La stessa
  frase, due righe sopra, dà alla voce 14,50-29 € (1-2 sintesi). `costi_v4.py` conta le voci della riserva senza +10%
  (`ris = sum(eur(p[i]*h) ...)`, es. "fase3 C 5 sintesi x 16 h" = 72,51 €); conto in `/tmp/pe12`: 2 × 16 × 0,8064 $/h
  → 29,00 € → 3.847,16 €; 3.850,06 € = 3.818,16 + 29,00 × 1,10. `grep -rn "3850\|3.850\|31.90\|31,90"` nei `.py`,
  `.sh`, `.awk`, `.txt` di `lab/`: nessun risultato, contro la regola del CLAUDE.md ("Ogni calcolo: ... fatto da un
  programma salvato con i dati, rifatto in un secondo modo indipendente"). PIANO-v4:20 ("tetto bloccato 3.818,16 €") e
  la tabella della sezione 7 (r. 529-537, "Riserva per le catene (somma delle voci a pagamento ...) 936,12") non
  rimandano alla fase 3. Differenza di 2,90 € e voce dichiarata nel testo, quindi basso.
- Correzione (deciso da Claude, da rivedere): la riga `("fase3 piano B parte 2: 2 sintesi x 16 h", "m7i.4xlarge", 32)`
  in `catene` di `costi_v4.py` e in `costi_v4_awk.sh`, rieseguiti (riserva 965,12 €, tetto 3.847,16 €), e i numeri
  nuovi in r. 20, sezione 7 e r. 403; oppure, se si vuole tenere il caso peggiore con il +10%, scriverlo nel
  programma e una riga sotto la tabella della sezione 7 che dice che il tetto è senza questa voce.

**Note che non sono rilievi:**
- P5: "l'host scrive solo ingressi e scambi" vale fra due Vcycle; al caricamento (ISA §2 punto 1, una volta) scrive
  anche lo stato iniziale. L'ISA non prevede un nuovo caricamento a metà corsa, quindi la conclusione (niente
  ripristino su FPGA) resta giusta.
- Il `.py` e il `.dati` hanno ancora gli stessi numeri scritti due volte (nota del giro 4, invariata).
- Dal giorno 53 al 56,5 possono cambiare il modello sia la fase 3 (eccezione nuova) sia la fase 5 (primitive, fino al
  59): il testo dice "avvisando i thread aperti"; nessun guasto provato.

## NOT in scope

- Ricalcolare la sezione 4 con le aggiunte del 17/12: il piano dice che non si fa ora.
- Regola ISA per la scrittura dello stato su FPGA: il piano la dichiara "da stimare".
- La riga dei giri del lavoro testbench nella sezione 10 del piano: non toccata dal diff.

## What already exists

- `calendario.py` + `lavori.csv`: danno il margine vero di F4.1 (10 g) e provano la somma del margine della fase 5.
- `costi_v4.py` + `costi_v4_awk.sh` con la lista `catene`: posto della voce del piano B (G5-R2).

## Diagrammi

```
Dove cadono le ore nuove (calendario di risultato_calendario.txt, rifatto in /tmp/pe12):
F4.1 (fine 44) --3 g--> F4.2 (47-49,5) --7 g--> F4.3 (56,5, critico)   => F4.1: 10 g sulla fine (G5-R1)
F4.1 --S5--> F5.0..F5.2 (fine 59) --13,5 g--> F5.3 (72,5, critico)      => parte 1 + G0-K2 <= 13,5 g (giusto)
F2.x, F3.1, F5.3 (critici) <- regola ISA, parte 2, C6: 18-33 h           => spostano la fine (giusto)
Riserva (sezione 7): catene in costi_v4.py  -X-  piano B parte 2 (solo testo fase 3)   (G5-R2)
```

## Failure modes

| Percorso | Guasto realistico | Prova o gestione nel piano | Visibile? |
| --- | --- | --- | --- |
| margine di F4.1 | si legge 3 g e si crede che la parte 1 lunga sposti la fine | calendario.py dice 10 g (G5-R1) | visibile (calendario) |
| tetto della sezione 7 | piano B usato, spesa oltre 3.818,16 € | sì a parte (sezione 9 voce 7); protezioni di spesa | visibile |

Gap critici: 0.

## Worktree parallelization strategy

Sequential implementation, no parallelization opportunity.

## Implementation Tasks

Earlier lists: `PRIOR_TASKS: none` (le liste dei giri 1-4 sono nei rapporti 08-11).

- [ ] **T1 (P3, human: ~10min / CC: ~3min)** — PIANO-v4 fase 5 e calcolo — margine di F4.1 10 g (3 g prima di F4.2)
  - Surfaced by: Qualità — G5-R1
  - Files: `docs/rtl-fpga/PIANO-v4.md:462`; `lab/rtl-fpga/testbench-clienti/calendario_tre_passi.{py,awk}`, `risultato_calendario_tre_passi.txt`
  - Verify: due uscite uguali; `calendario.py` con F4.1 +10 g dà fine 86,5
- [ ] **T2 (P3, human: ~20min / CC: ~5min)** — costi — piano B della parte 2 in `catene`
  - Surfaced by: Qualità — G5-R2
  - Files: `lab/rtl-fpga/piano-v4/costi_v4.py`, `costi_v4_awk.sh`, risultati; `docs/rtl-fpga/PIANO-v4.md:20, 403, sezione 7`
  - Verify: due uscite uguali (riserva 965,12 €, tetto 3.847,16 €)

Stima: testo e calcoli, rapporto umano/CC circa 3-5×. JSONL per `/autoplan`: non scritto (andrebbe in `.gstack/tmp`
nel repo; il chiamante vieta file nel repo oltre al rapporto) — **not persisted**.

## Outside Voice

Preflight: `codex_reviews` = enabled, `codex` non installato → `CODEX_MODE: not_installed`. Native fallback: richiede
il tipo di agente Plan, TaskStop e i compiti in sottofondo; **questa sessione non offre lo strumento Agent**. "Outside
voice unavailable: codex not_installed; Plan agent type not offered. Fix: install Codex or run where the Agent tool is
offered. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)". Registrato con
`gstack-review-log` come `unavailable`. **Per la regola del CLAUDE.md il revisore esterno (un'altra istanza di Claude
con solo i file e la domanda) va lanciato dal chiamante:** questo rapporto non lo sostituisce.

## TODOS.md

Nessun `TODOS.md`; nessun TODO proposto (T1-T2 sono testo e conti).

## Decision ledger

Modo non interattivo: ogni domanda preparata con la raccomandazione e decisa così, **"deciso da Claude, da rivedere"**.
Per ogni D: A) correggere come scritto nel rilievo; B) lasciare il testo; raccomandazione A perché il rilievo ha la
prova. Griglia: una riga per scelta indipendente, valore attuale = testo di `987b851`.

| ID | Rilievo | Plan baseline | Scelta | Accepted scope |
| --- | --- | --- | --- | --- |
| D1 | G5-R1 BASSO | "F4.1 ha 3 g di margine"; riga "oltre i 3 g" | A (deciso da Claude, da rivedere) | 10 g sulla fine (3 g prima di F4.2); riga del risultato chiarita o tolta |
| D2 | G5-R2 BASSO | voce della riserva solo nel testo, 3.850,06 € | A: voce in `catene` (deciso da Claude, da rivedere) | `costi_v4.py` + awk, 965,12 € / 3.847,16 €, r. 20, sezione 7, r. 403 |

Approval readiness: PASS (D1-D2, risposte: decisioni automatiche autorizzate dal chiamante, "deciso da Claude, da
rivedere"; nessuna correzione applicata in questo passo).

## Unresolved decisions

Nessuna di questa revisione (tutte decise da Claude, da rivedere). Restano 14 decisioni aperte della CEO review di
STIMA (registro gstack), non di questo bersaglio.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY` sotto), 0 unverified premises
- Architecture Review: 0 issues found
- Code Quality Review: 2 issues found (G5-R1, G5-R2, BASSI)
- Test Review: diagram produced, 2 gaps identified (gli stessi G5-R1 e G5-R2)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (not installed; Plan agent type not offered) — revisore esterno da lanciare dal chiamante
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)

**In breve: 0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI (G5-R1, G5-R2). Esito per la regola del CLAUDE.md: PULITO (zero
critici o alti provati); i 2 bassi vanno corretti o scritti con il motivo, e la correzione ripassa da un revisore
nuovo.** Del giro 4: G4-R1, R2, R4 corretti; G4-R3 corretto a metà (G5-R2). Del revisore esterno: tutti e due i bassi
corretti (sul primo resta l'etichetta del margine, G5-R1). ISA, costi della sezione 7, sezione 9, regola dei contratti
della sezione 5 e calendario: niente rotto.

`gstack-plan-reality check --phase eng` su questo file: `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=0 verdict=complete`.
Review log: `plan-eng-review` issues_open (2 issues, 0 critical gaps), `codex-plan-review` unavailable, commit `987b851`.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | issues_open (su STIMA, non su questo diff) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | codex via `/plan-eng-review` | Independent 2nd opinion | 6 | unavailable | codex not_installed; Plan agent type not offered |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 5 | ISSUES OPEN | 2 issues, 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not installed; Plan agent type not offered); nessun reperto.
  Il revisore esterno del CLAUDE.md va lanciato dal chiamante.
- **VERDICT:** nessuna revisione CLEAR per gstack (2 rilievi BASSI aperti); eng review required. Per la regola del
  CLAUDE.md: 0 critici e 0 alti, quindi pulito con 2 bassi da correggere o motivare.

**UNRESOLVED DECISIONS:**
- nessuna di questa revisione (D1-D2 decise da Claude, da rivedere)
- + 14 unresolved from prior reviews
