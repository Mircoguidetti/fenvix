# 08. gstack `plan-eng-review` delle aggiunte a PIANO-v4 (comando "corri da solo", cocotb, UVM) — 17/12/2026

Bersaglio nominato (eccezione 2 dello scope gate): il diff del commit `cc057aa` sul ramo `claude/agenti`, cioè le 67
righe aggiunte a `docs/rtl-fpga/PIANO-v4.md` (fase 3 righe 370-385: comando "corri da solo"; fase 5 righe 423-447:
cocotb con il guscio; fase 5b righe 449-471: UVM). Base delle aggiunte: `docs/rtl-fpga/testbench-clienti/STIMA.md`
(7 giri, ultimo PULITO) con `lab/rtl-fpga/testbench-clienti/`.
Contesto letto: `CLAUDE.md`, `PIANO-v4.md` per intero (584 righe), `STIMA.md` per intero, `contratti/ISA.md` per intero,
`contratti/FNX-IR.md` §1 (via STIMA), `fase2/NUMERI.md` (righe 18-50), `fase2/PROGETTO-fase2.md` (righe 225-233),
`lab/rtl-fpga/piano-v4/costi_v4.py` e `lavori.csv`, `lab/rtl-fpga/testbench-clienti/velocita.py`,
`lab/rtl-fpga/fase2/modello/` (elenco file, `veloce.py:156`).
Skill: `plan-eng-review` v1.0.0 (gstack 1.111.7.0, commit c2a5f2a; aggiornamento 1.112.1.0 disponibile e **non** fatto,
come chiesto), letta per intero: `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (righe 1-1788),
`sections/checklist.md`, `sections/manifest.json`. Modo non interattivo: a ogni domanda ho preso la raccomandazione,
segnata **"deciso da Claude, da rivedere"**. Prove solo in `/tmp/pe08/`; nessun file del repo toccato tranne questo
rapporto. Le correzioni proposte qui **non** sono applicate al piano.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato con prove (comandi e risultati nel testo):**
  - tutte le somme delle tre tabelle nuove, in due modi (`/tmp/pe08/conti.py` e una riga `awk`, stesso risultato):
    fase 5 52-87 h, 42-67 h senza C6, G1-G2 11-17, K1-K2 9-15 (giusti); fase 5b 26-43 h senza la riga FPGA, 26-47 con
    (R4); 1-2 sintesi = 14,50-29,00 € (giusto); C6 = 11,13-22,25 € (giusto, "11-22 €");
  - `velocita.py` rieseguito: uscita uguale a `risultato_velocita.txt` (`diff` vuoto); ogni velocità citata nelle
    aggiunte esiste nella tabella di STIMA §2 (1,25-2,3; 1,4-2,1; 2,9-3,0 con 2,89 arrotondato; 2,35-2,84);
  - le etichette e i numeri presi da STIMA (2 su 19, 15 su 19, ore riga per riga, piani B, U3 senza `UVM_NO_DPI`, 40-80 h,
    80-160 h, +2-4 h, +30-45 h): uguali a STIMA, tranne il totale di 5b (R4) e "33,5 g" (R7);
  - il contratto ISA v1 (`ISA.md` righe 54-57, 129-136, 140-142) e il vincolo F2 (`PIANO-v4.md:42`), contro il
    meccanismo della fase 3 (R1);
  - le regole di PIANO-v4 sezione 5 (righe 124-129), lo scambio sovrapposto (righe 269-312), i costi (righe 416, 495-505
    e `costi_v4.py` righe 25 e 37-42), la tabella 3 (righe 51-72), la lista dei thread (riga 117), la sezione 9.
- **NON verificato:** che il core possa leggere un segnale di un altro core o di un'altra FPGA nello stesso Vcycle
  (dipende dal compilatore, non scritto); che l'host possa scrivere gli ingressi "in blocco" agganciandoli al DMA dello
  scambio (CL non ancora scritta: `contratti/` non ha `CL.md`); quanto costa davvero il comando in ore (nessun codice
  esiste). Sono domande per chi scrive il progetto del core, non errori provati.

## Preambolo e avvio

- `gstack-skill-start`: `SKILL_START_PROTO: 1`, `UPGRADE_AVAILABLE 1.111.7.0 1.112.1.0` (**non fatto**), `BRANCH:
  claude/agenti`, `SESSION_KIND: interactive` (trattato come non interattivo per ordine del chiamante), `STATE_ROOT:
  /root/.gstack durable=yes`, `TELEMETRY: off`, `LEARNINGS: 0`, `GSTACK_PLAN_MODE: inactive`, `SESSION_ID:
  409-1797510773-baedc51c`, `TEL_START: 1797510773`.
- Blocchi di istruzioni: upgrade-flow (**non fatto**, come chiesto); telemetry-prompt (**non chiesto e non cambiato**:
  è una configurazione persistente, vietata dal chiamante; resta `off`).
- Brain: "brain unreachable; no cache available" (freddo). Aside: non installato; nessuna ricerca web serviva (il
  bersaglio si controlla contro file del repo).
- Design doc check: "No design doc found", "No CEO plan found". Offerta di `/office-hours`: saltata (B, deciso da
  Claude, da rivedere: il bersaglio è un diff già approvato da Mirco).
- Learnings: `CROSS_PROJECT` non impostato; la domanda raccomanda di attivarlo, ma è una configurazione persistente:
  **non cambiata** (vietato dal chiamante). Ricerca: 0 voci.
- Retrospettiva: `git log -- docs/rtl-fpga/PIANO-v4.md`: 6 commit, nessun revert. `git fetch origin claude/agenti`:
  nessun commit nuovo oltre `cc057aa`; `git status` pulito. Nessun `TODOS.md` nel repo.
- Decisioni vincolanti (`gstack-decision-search`): una sola, CEO review HOLD SCOPE su STIMA; nessun contrasto.

## Step 0. Scope Challenge

### A. Valutazione

- **Cosa esiste già:** STIMA §2-§5 (ore, velocità, piani B); `velocita.py`; `libmotore.so` e `veloce.py` (fase 2,
  `lab/rtl-fpga/fase2/modello/`); la voce D della fase 5 (stesso meccanismo del guscio, PIANO-v4:419); la regola dei
  contratti (PIANO-v4:124-129).
- **Cambi minimi:** le tre aggiunte sono testo; l'unico lavoro che tocca il cammino critico è il comando in fase 3.
- **Complessità:** 1 file cambiato, 0 classi o servizi nuovi nel diff (il piano propone 1 modulo nuovo, il guscio):
  sotto la soglia (8 file / 2 servizi). B saltato.
- **Search check:** nessun nuovo schema architetturale da cercare in rete: guscio DPI e cocotb con Verilator sono già
  cercati e citati in STIMA (fonti lette dal rapporto 01). "Search unavailable" non serve.
- **TODOS:** nessun `TODOS.md`.
- **Completezza e distribuzione:** nessun artefatto da distribuire nel diff.

**Tabella delle premesse** (ogni affermazione con ricevuta):

| Premessa | Affermazione nel diff | Ricevuta | Esito |
| --- | --- | --- | --- |
| P1 | cocotb per ciclo 1,25-2,3×, UVM 1,4-2,1×, ogni 100 cicli 2,9-3,0× | `risultato_velocita.txt` righe 8-19; STIMA:24-27 | vero |
| P2 | il comando "passa nelle 30 sintesi già in piano" | PIANO-v4:358 (30 sintesi), F3.1 prima di F3.4 in `lavori.csv:33-36` | vero |
| P3 | il core "corre da solo per N cicli" e "si ferma solo lì" anche su lr10 (8 FPGA) | ISA.md:54-57, 134-135, 140-142; PIANO-v4:42 | **falso per F > 1 con l'ISA v1** (R1) |
| P4 | il cambio dell'ISA segue la regola dei contratti | PIANO-v4:124-129; ISA.md:3-6 | vero, ma il modello C++ è nelle cartelle della fase 2 (R2) |
| P5 | piano B: 2,35-2,84× | `risultato_velocita.txt` riga "senza comando a blocchi", banco 0 | vero, ma è lo scenario senza banco (R10) |
| P6 | 1-2 sintesi 14,50-29 € | 72,51/5 = 14,50 (`conti.py`) | vero |
| P7 | fase 5: 52-87 h, 11-22 € | `conti.py` + awk | vero |
| P8 | "fase 2: 33,5 g per circa 66 h" | PIANO-v4:93 e 244 (26 g); PROGETTO-fase2:231 (26 g + 7,5 g di memo) | **falso** (R7) |
| P9 | 5b: 26-47 h | STIMA:192 (26-43, senza U7) | **diverso da STIMA** (R4) |
| P10 | 2 su 19 cocotb, 15 su 19 UVM | STIMA:77-78 | vero |
| P11 | guscio "dentro D", non contato due volte | STIMA:217-218 | vero |

`unverified=0` (tutte con ricevuta).

REALITY: premise-table finding 11 premesse, 3 false o diverse da STIMA (P3, P8, P9), unverified=0 docs/rtl-fpga/PIANO-v4.md:374
REALITY: already-done pass git fetch origin claude/agenti: nessun commit dopo cc057aa sui file nominati docs/rtl-fpga/PIANO-v4.md:370
REALITY: surface-check pass nessun comando o flag nuovo da provare; nomi di file citati esistono (velocita.py, PROGETTO-fase2.md, veloce.py) lab/rtl-fpga/testbench-clienti/velocita.py:1
REALITY: binding-decisions pass una decisione (CEO HOLD SCOPE su STIMA), il diff la rispetta; sì di Mirco del 17/12 riportato docs/rtl-fpga/PIANO-v4.md:370
REALITY: numbers finding somme rifatte in due modi: giuste; 26-47 diverso da STIMA 26-43; 33,5 g sbagliato docs/rtl-fpga/PIANO-v4.md:464
REALITY: deferred-asks pass nessuna issue collegata; le tre aggiunte chieste dal chiamante ci sono tutte, con ore, motivo e piano B docs/rtl-fpga/PIANO-v4.md:383
REALITY: pr-count pass nessuna PR: commit diretto sul ramo claude/agenti, una sola unità docs/rtl-fpga/PIANO-v4.md:1

`gstack-plan-reality check --phase eng` eseguito su questo file: vedi riepilogo in fondo.

### B. Selettori di complessità

Saltato: 1 file, 0 servizi nuovi.

### C. Rilievi dello Step 0

Nessun rilievo di ambito: le tre aggiunte sono quelle chieste da Mirco. Risultato: **scope accepted as-is**.

## 1. Architettura

`[CRITICAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:374 — R1`
`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:380-381 — R2`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:370-385 — R3`
`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:449-455 — R6`

(testo completo e prove nella sezione "Rilievi")

**Due forme (design-twice).** Il piano propone un modulo nuovo, il guscio, e un'interfaccia nuova, il comando.
- Forma 1 (del diff): il comando vive nel **core** e nell'ISA; il core conta i cicli e confronta il segnale.
- Forma 2: il comando vive nel **runtime host in C** (fase 4): `corri(n, segnale, valore)` ripete il giro di ogni
  Vcycle che l'host fa già (consegna degli `XSEND`, ingressi tenuti fermi, lettura di una parola) senza tornare al
  banco. Il core non cambia; l'ISA cambia solo nella regola "un ingresso non scritto per un ciclo è un errore"
  (ISA.md:142), che diventa "l'ingresso tiene il valore".
- Scelta raccomandata: **forma 2 per F > 1, forma 1 solo come ottimizzazione per F = 1**. Motivo di profondità:
  la forma 2 nasconde tutto dietro una funzione del runtime, che è già il padrone del giro per Vcycle; la forma 1
  spezza la stessa decisione (quando fermarsi) fra core, CL e runtime (bandiera rossa 2, informazione spezzata).
- Bandiere rosse: (2) informazione spezzata nella forma 1 (fermata decisa nel core, ingressi e scambi nell'host);
  (5) proprietà divisa: il modello C++ è della fase 2 ma il diff lo fa cambiare alla fase 3 (R2); (8) lista tenuta a
  mano: il comando dovrà esistere in ISA v1 e in ISA v2 (R3). Le altre 5 non si applicano a un testo di piano.

Dispositions: R1 accettato (D1), R2 accettato (D2), R3 accettato (D3), R6 accettato (D6) — tutti "deciso da Claude, da
rivedere"; correzioni **non applicate** (divieto di toccare il piano).

## 2. Qualità (fedeltà a STIMA e coerenza interna)

`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:464 — R4`
`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:438-439, 385 — R5`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:423-447 — R8`
`[INFORMATIONAL] (confidence: 9/10) docs/rtl-fpga/PIANO-v4.md:442 — R7`
`[INFORMATIONAL] (confidence: 7/10) docs/rtl-fpga/PIANO-v4.md:371-374 — R9`
`[INFORMATIONAL] (confidence: 8/10) docs/rtl-fpga/PIANO-v4.md:383-384 — R10`

Codice condiviso: il guscio è già detto comune a cocotb, UVM e voce D (PIANO-v4:426-427), come in STIMA; nessuna
estrazione nuova da proporre.

Dispositions: R4, R5, R7, R8, R9, R10 accettati (D4, D5, D7, D8, D9, D10), deciso da Claude, da rivedere.

## 3. Test

Framework: nessuna sezione `## Testing` in CLAUDE.md; il repo ha prove Python (`lab/rtl-fpga/fase2/motore/test/`,
citato in ISA.md:13). Il bersaglio è un piano: le prove sono proposte, non codice.

```
PERCORSI PROPOSTI                                       FLUSSI DEL CLIENTE
[+] Comando "corri da solo" (fase 3)                    [+] Banco cocotb sul guscio
  ├── [GAP] N cicli, nessun cambio                        ├── [★★ PROPOSTO] K2: attese di fronte/tempo/ReadOnly
  ├── [GAP] segnale cambia al ciclo k < N                 ├── [GAP] banco che aspetta N cicli → comando su FPGA (C6)
  ├── [GAP] segnale già diverso al ciclo 0                └── [GAP] test che legge un'uscita nello stesso ciclo
  ├── [GAP] N = 0 e N oltre il contatore                          (piano B di G3: deve fermarsi con messaggio)
  ├── [GAP] segnale su un'altra FPGA (copia/padrone)    [+] Banco UVM sul guscio (5b)
  └── [GAP] ingressi tenuti fermi durante il blocco       ├── [★★ PROPOSTO] U5: stesso esito e copertura
[+] Guscio (fase 5)                                       ├── [GAP] backdoor U3 su un registro tolto dal compilatore
  ├── [★★★ PROPOSTO] G4: hash per ciclo sui 3 chip        └── [GAP] force/release: fermata con messaggio
  └── [★★ PROPOSTO] G3: fotografia, vcycle, ripristino
COPERTURA (proposta): 4/14 percorsi con prova scritta nel piano | GAP: 10 (0 E2E browser, 0 eval)
```

Rilievo di test: **R11** (BASSO), sotto. La regola di regressione: il comando cambia l'ISA v1 già usata dal
compilatore e dai modelli della fase 2; la prova di non regressione è "stessi hash dei 3 chip con il comando spento",
da scrivere nella riga del piano (parte di D11).

Artefatto del Test Plan: scritto in `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261217-123639.md`.

Dispositions: R11 accettato (D11), deciso da Claude, da rivedere.

## 4. Prestazioni

No issues found oltre a R1 e R10 (le velocità sono già il tema di quei rilievi). Scala: un Vcycle su lr10 = 35,96 µs
(NUMERI.md:32), il viaggio del banco 0-10 µs (STIMATO in STIMA).

## Rilievi (voto, prova)

Scala del CLAUDE.md. Ogni rilievo ha la prova; nessuno è "potrebbe".

**R1 — ALTO. Il comando nel core non può "correre da solo" su più FPGA con l'ISA v1, e le ore 4-6 h non contano il
lavoro vero.**
- Prova. PIANO-v4:374-375: "il core deve poter correre da solo per N cicli ... e fermarsi solo lì". ISA.md:56-57:
  "Fra due Vcycle (nell'ordine): l'host consegna i valori degli `XSEND` (§5); poi scrive gli ingressi del chip del
  ciclo dopo". ISA.md:135: "L'host consegna tutti i valori fra due Vcycle". ISA.md:142: "Un ingresso non scritto per un
  ciclo è un errore." PIANO-v4:42: "le 8 FPGA si parlano solo tramite la memoria dell'host". NUMERI.md:32: il traguardo
  di lr10 è "VCPL ≤ f × (35,96 µs − t_x)", cioè lo scambio passa dall'host **a ogni Vcycle** ed è già dentro il 3×.
  Quindi su lr10 (8 FPGA, dove valgono tutti i numeri 1,25-3,0×) il core non può fare N cicli senza l'host: l'host deve
  consegnare gli scambi e scrivere tutti gli ingressi a ogni Vcycle. Il giro "senza banco" deve stare nel runtime host
  (fase 4), non solo nel core.
- Conseguenze sul testo: la riga 4-6 h ("logica piccola: un contatore e un confronto") non conta: il cambio della
  regola ISA.md:142 (ingressi tenuti), l'interfaccia host-CL per avviare e fermare il blocco (contratto `CL.md` della
  fase 3, PIANO-v4:126), la fermata di tutti i core e di tutte le FPGA quando il segnale cambia in un core solo, la
  parte nel runtime della fase 4. Le ore nuove 4-6 h e 6-10 h hanno un motivo, ma il motivo copre solo il caso F = 1.
- Correzione: scrivere che il comando ha due parti: (a) nel runtime host in C (fase 4): ripete il giro per Vcycle senza
  tornare al banco, con ingressi tenuti fermi e confronto del segnale letto a fine Vcycle; (b) nel core, solo come
  ottimizzazione per F = 1. Cambio dell'ISA: la regola degli ingressi (ISA.md:142), con la regola dei contratti. Ore:
  rifare la stima con le righe CL e runtime, o dichiararle "da stimare con la CL". Il piano B attuale (runtime in C,
  +4-6 h) diventa in buona parte la strada principale per F > 1.

**R2 — MEDIO. Chi scrive il comando nell'ISA e nel modello C++ non rispetta la regola dei padroni.**
- Prova. PIANO-v4:380-381: la fase 3 cambia "il progetto del core e l'ISA" e "il modello C++". PIANO-v4:124-126: "Ogni
  fase scrive solo nelle sue cartelle ... `ISA.md` (fase 2)". Il modello C++ è in `lab/rtl-fpga/fase2/modello/`
  (`motore.cpp`, `veloce.py`, elenco del repo). La fase 3 lavora al core dal giorno 17 (PIANO-v4:10, 62), la fase 2
  finisce il 17/01/2027, giorno 33 (PIANO-v4:93): nei giorni 17-33 la fase 2 è aperta e padrona di ISA e modello.
  L'eccezione dichiarata per lo scambio sovrapposto (PIANO-v4:297-299) "vale solo perché il thread della fase 2 ha
  chiuso". ISA.md:5: dal primo utilizzatore (fase 3) ogni cambio alza la versione.
- Correzione: scrivere che il comando entra nell'ISA v1 **chiesto dalla fase 3 al thread della fase 2** (padrone), che
  lo scrive nell'ISA e nel modello C++ e alza la versione; oppure, meglio, che la fase 2 lo aggiunge prima del giorno 17,
  quando l'ISA v1 è ancora "aperta" (ISA.md:3-4), così non serve una versione nuova.

**R3 — MEDIO. Il comando non è coordinato con lo scambio sovrapposto (ISA v2, due cicli in volo).**
- Prova. PIANO-v4:270-273: "il compilatore deve tenere due cicli RTL in volo ... con lo stato in doppia copia";
  PIANO-v4:279-281: il cambio "tocca anche il core della fase 3 ... quei due costi non sono in questa tabella". Con due
  Vcycle in volo, quando il segnale cambia al ciclo k il ciclo k+1 è già partito: "fermarsi solo lì" (PIANO-v4:374)
  vuol dire disfare mezzo ciclo o fermarsi a k+1. Anche G3 ("fotografia, `vcycle`, ripristino", PIANO-v4:435) dipende
  dallo stato, che con l'ISA v2 è in doppia copia. Il diff non nomina l'ISA v2.
- Correzione: una riga nell'aggiunta della fase 3: "con l'ISA v2 (scambio sovrapposto) il comando si ferma al primo
  confine di ciclo dopo il cambio e lo dice (ciclo k+1), oppure si spegne la sovrapposizione durante i blocchi; il costo
  entra nella stima del core v2 (PIANO-v4:281)". E in fase 5: "G3 si scrive sullo stato dell'ISA in vigore; con l'ISA v2
  la fotografia copia le due copie".

**R4 — MEDIO. Il totale di 5b (26-47 h, "0 € con Verilator") non è quello di STIMA (26-43 h).**
- Prova. STIMA:192 "Totale UVM sopra cocotb | 26-43"; STIMA:194 U7 "0-4" è **fuori** dal totale. PIANO-v4:463-464 mette
  la riga FPGA 0-4 h dentro il totale: 26-47 (`conti.py`: 26-43 senza, 26-47 con). Quella riga è "Su FPGA", quindi
  "0 € con Verilator" nella stessa riga del totale è incoerente.
- Correzione: totale "26-43 h di lavoro, 0 € con Verilator (come STIMA §4)", e la riga FPGA fuori dal totale: "0-4 h,
  ore di FPGA dentro quelle della fase 5".

**R5 — MEDIO. I soldi nuovi non sono nella sezione 7 né in `costi_v4.py`.**
- Prova. PIANO-v4:439 "**52-87 h di lavoro, 11-22 €**" (C6: 5-10 h di f2.6xlarge). La fase 5 conta 40 h di f2.6xlarge e
  5 di f2.48xlarge (`costi_v4.py:25`, PIANO-v4:414) e costa 178,03 € (PIANO-v4:416, 501); il totale 1.752,40 € (riga 505)
  non cambia. Il testo di C6 dice "dentro la prova finale" ma il totale lo somma come spesa in più: non si capisce se le
  5-10 h sono dentro le 40 h o in più. Il piano B della fase 3 (1-2 sintesi, 14,50-29 €, PIANO-v4:385) non è nella lista
  della riserva (`costi_v4.py:37-42`), che conta solo le voci C, D, E della fase 3. Regola del CLAUDE.md: ogni calcolo
  fatto da un programma salvato e rifatto in un secondo modo. Ricaduta: la fase 5 con C6 in più fa 189,16-200,28 €,
  sotto il tetto di 293,74 € (`conti.py`): nessun tetto superato.
- Correzione: dire "le 5-10 h di C6 stanno dentro le 40 h di f2.6xlarge della F5.3" (se vero), oppure aggiungerle a
  `costi_v4.py` e `costi_v4_awk.sh` e aggiornare le righe 20 e 495-505; aggiungere "fase3 piano B comando 2 sintesi × 16 h"
  alla riserva (stesso programma) o scrivere che si paga dal tetto della fase 3 con il sì di Mirco.

**R6 — MEDIO. La fase 5b non è nel meccanismo del piano (dipendenze, thread, sì di Mirco).**
- Prova. PIANO-v4:117: "Un thread per fase: fase 0, 1, 2, 3a, 3, 4, 5, 6" (5b manca); tabella 3 (righe 51-72) senza 5b
  né il prerequisito "più clock" (U6); sezione 9 (righe 524-541) senza il sì per partire con 5b; PIANO-v4:449 dice
  "facoltativa" senza dire chi decide. CLAUDE.md, Autorizzazione punto 5: un lavoro nuovo parte solo dopo il sì di Mirco.
  Il lavoro "più clock nel motore" non ha fase né padrone (tocca FNX-IR, padrone fase 1, PIANO-v4:126).
- Correzione: in 5b una riga "parte solo con un sì di Mirco dopo i numeri della fase 4; thread suo; prima si stima il
  lavoro sui più clock (cambio di FNX-IR con la regola dei contratti) e si chiede il sì"; una riga in tabella 3 (5b aspetta
  fine fase 4, fine fase 5 per il guscio, più clock) e una voce nella sezione 9.

**R7 — BASSO. "fase 2: 33,5 g per circa 66 h" contraddice lo stesso piano.**
- Prova. PIANO-v4:442. Il piano dà alla fase 2 26 g (righe 93 e 244). PROGETTO-fase2.md:231: "**26 g + 7,5 g** | circa
  66 h": i 7,5 g sono di un memo (riga 229, "7,5 g (memo)"). È lo stesso errore corretto in STIMA al giro 4 (STIMA:254-255).
- Correzione: "(fase 2: 26 g del piano più 7,5 g di un memo, circa 66 h, `fase2/PROGETTO-fase2.md` r. 231)".

**R8 — MEDIO. L'aggiunta della fase 5 non dice l'ordine dei passi, che è la regola data da Mirco.**
- Prova. PIANO-v4:370: "il calendario della sezione 4 non cambia, conta l'ordine dei passi" (solo nella fase 3). La fase
  5 aggiunge 42-67 h a 0 € (PIANO-v4:439) senza dire dove stanno rispetto a F5.1-F5.3; tabella 3 riga 72: "un thread fa
  un lavoro alla volta", quindi "in parallelo alle primitive" di STIMA:223 non si può fare nello stesso thread. Solo C6 ha
  un posto ("dentro la prova finale").
- Correzione: scrivere l'ordine, per esempio "G0 subito dopo l'installazione (toglie il rischio), G1-G4 e K1-K2 dopo
  F5.2 e prima di F5.3, C6 dentro F5.3; il calendario non cambia (decisione di Mirco del 17/12)".

**R9 — BASSO. La frase sul perché del comando mescola due casi, e cita C/DPI senza numeri.**
- Prova. PIANO-v4:371-374: dà i numeri "a ogni ciclo" (1,25-2,3×) e poi "Per questo il core deve poter correre da
  solo". Il comando non cambia il caso "a ogni ciclo" (in `velocita.py` N = 1 resta 1,25-2,28 con o senza comando): serve
  al caso "ogni N cicli", dove tiene 2,9-3,0×. "cocotb, UVM o C/DPI": `velocita.py` non ha scenari C/DPI.
- Correzione: "Se il banco tocca il chip a ogni ciclo, la velocità scende a ... e il comando non la cambia; se il banco
  aspetta N cicli o un segnale, con il comando resta 2,9-3,0×. Per questo ...". Togliere "C/DPI" o dire "nessun numero".

**R10 — BASSO. Il piano B (2,35-2,84×) è lo scenario senza banco, e non lo dice.**
- Prova. `velocita.py`, ultima riga del conto: "senza comando a blocchi ... banco 0, RT 2 / 10 us → 2,84 / 2,35".
  PIANO-v4:383-384 lo presenta come rimedio al caso del banco senza dire che il banco vale 0 (test lungo). E per R1 il
  viaggio per Vcycle su 8 FPGA c'è già (NUMERI.md:32), quindi il conto "+RT per ciclo" è prudente: NON VERIFICATO quanto.
- Correzione: "(STIMATO, test lungo senza banco, viaggio 2-10 µs in più per ciclo)".

**R11 — BASSO. Le prove del comando non hanno i casi.**
- Prova. PIANO-v4:381: "con prove contro il modello", senza casi; il diagramma sopra ne ha 6 senza prova (N cicli
  senza cambio, cambio al ciclo k, segnale già diverso, N = 0 o oltre il contatore, segnale su un'altra FPGA, ingressi
  tenuti) più la non regressione (hash dei 3 chip con comando spento).
- Correzione: aggiungere alla riga i casi e la non regressione (nessuna ora in più: stanno nelle 6-10 h).

**Note che non sono rilievi:**
- 5b piano B "si valuta dopo la fase 6": STIMA dice "dopo la fase 6" nel §5 (riga 227) e "dopo la fase 4" nel §4 (riga
  210); il piano segue il §5. Nessun errore provato nel diff.
- Le ore delle aggiunte sono in ore, le fasi in giorni: il diff lo dice (riga 441-442) e la decisione di Mirco tiene il
  calendario. Va bene così; è anche il motivo di R8.
- U1, U2 mancano nella numerazione, come in STIMA: si legge lo stesso.

## NOT in scope

- Riscrivere il calendario o `calendario.py`: Mirco ha deciso che il calendario non cambia.
- Stimare il lavoro "più clock nel motore": STIMA lo lascia fuori (U6); qui si chiede solo di dargli un posto (R6).
- Stimare la strada "a transazioni" di UVM: dopo la fase 6, come scritto.
- Provare il guscio o cocotb su questa macchina: è G0, lavoro della fase 5.

## What already exists

- STIMA §2-§5 e i programmi `velocita.py`/`velocita.awk` (riusati, non rifatti).
- `libmotore.so`, `veloce.py`, `motore.cpp` (fase 2): base di G1-G2.
- Voce D della fase 5 (PIANO-v4:419): stesso meccanismo del guscio, già detto nel diff.
- Regola dei contratti (PIANO-v4:124-129) ed eccezione dello scambio sovrapposto (297-302): da riusare per R2.

## Diagrammi

```
Forma 2 raccomandata (R1), su F FPGA:
banco (cocotb/UVM, CPU) --corri(N, segnale)--> runtime host in C (fase 4)
     ^                                            | per ogni Vcycle:
     |                                            |  consegna XSEND (già oggi, ISA §5)
     |                                            |  ingressi tenuti (cambio ISA §6 r.142)
     |                                            |  avvia Vcycle su F FPGA (CL)
     |                                            |  legge la parola del segnale
     +------ fermata: k cicli fatti, motivo <-----+  se cambiata o k = N: stop
(F = 1: lo stesso giro può stare nel core: forma 1, ottimizzazione)
```

## Failure modes

| Percorso nuovo | Guasto realistico | Prova o gestione nel piano | Visibile? |
| --- | --- | --- | --- |
| comando su 8 FPGA | il core prosegue senza scambi/ingressi | nessuna (R1) | il modello di riferimento si ferma con errore (ISA.md:58-59): visibile, non silenzioso |
| comando con ISA v2 | fermata un ciclo dopo il cambio | nessuna (R3) | **silenzioso** se il ciclo di fermata non è detto al banco |
| guscio, uscite dello stesso ciclo | valore vecchio letto dal banco | G3, K2, piano B con messaggio | visibile (piano B) |
| U3 backdoor | registro tolto dal compilatore | piano B "dal davanti" + elenco | visibile |

Gap critici: 1 (ISA v2: fermata a k+1 senza prova, senza gestione, silenziosa) → coperto dalla correzione di R3.

## Worktree parallelization strategy

Sequential implementation, no parallelization opportunity (un solo file di piano da correggere).

## Implementation Tasks

Earlier lists: `PRIOR_TASKS: none`.

- [ ] **T1 (P1, human: ~2h / CC: ~20min)** — PIANO-v4 fase 3 — dividere il comando in runtime host (F > 1) e core (F = 1), cambio della regola ISA degli ingressi, ore rifatte o "da stimare con la CL"
  - Surfaced by: Architettura — R1
  - Files: `docs/rtl-fpga/PIANO-v4.md` (righe 370-385)
  - Verify: rilettura contro ISA.md:54-57, 135, 142
- [ ] **T2 (P2, human: ~30min / CC: ~5min)** — PIANO-v4 fase 3 — padrone dell'ISA e del modello C++ (fase 2), o comando nell'ISA v1 prima del giorno 17
  - Surfaced by: Architettura — R2
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: confronto con righe 124-129, 297-299
- [ ] **T3 (P2, human: ~30min / CC: ~5min)** — PIANO-v4 fase 3 e 5 — regola di fermata con l'ISA v2 e G3 sullo stato doppio
  - Surfaced by: Architettura — R3
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: confronto con righe 270-281
- [ ] **T4 (P2, human: ~10min / CC: ~2min)** — PIANO-v4 5b — totale 26-43 h, riga FPGA fuori
  - Surfaced by: Qualità — R4
  - Files: `docs/rtl-fpga/PIANO-v4.md:463-464`
  - Verify: `python3 /tmp/pe08/conti.py`
- [ ] **T5 (P2, human: ~1h / CC: ~15min)** — costi — C6 dentro o fuori le 40 h; piano B della fase 3 nella riserva; due programmi
  - Surfaced by: Qualità — R5
  - Files: `docs/rtl-fpga/PIANO-v4.md`, `lab/rtl-fpga/piano-v4/costi_v4.py`, `costi_v4_awk.sh`
  - Verify: le due uscite uguali
- [ ] **T6 (P2, human: ~20min / CC: ~5min)** — PIANO-v4 5b — sì di Mirco, thread, tabella 3, sezione 9, più clock
  - Surfaced by: Architettura — R6
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: rilettura righe 51-72, 117, 524-541
- [ ] **T7 (P3, human: ~5min / CC: ~1min)** — PIANO-v4 fase 5 — "26 g più 7,5 g di un memo"
  - Surfaced by: Qualità — R7
  - Files: `docs/rtl-fpga/PIANO-v4.md:442`
  - Verify: PROGETTO-fase2.md:231
- [ ] **T8 (P2, human: ~15min / CC: ~3min)** — PIANO-v4 fase 5 — ordine di G0-K2 e C6
  - Surfaced by: Qualità — R8
  - Files: `docs/rtl-fpga/PIANO-v4.md`
  - Verify: tabella 3 riga 72
- [ ] **T9 (P3, human: ~10min / CC: ~2min)** — PIANO-v4 fase 3 — frase del perché e piano B etichettati
  - Surfaced by: Qualità — R9, R10
  - Files: `docs/rtl-fpga/PIANO-v4.md:371-374, 383-384`
  - Verify: `risultato_velocita.txt`
- [ ] **T10 (P3, human: ~10min / CC: ~2min)** — PIANO-v4 fase 3 — casi di prova del comando e non regressione
  - Surfaced by: Test — R11
  - Files: `docs/rtl-fpga/PIANO-v4.md:381`
  - Verify: diagramma della sezione 3

Stima degli sforzi: lavoro di testo e di calcolo, rapporto umano/CC circa 6×. JSONL per `/autoplan`: non scritto
(scriverebbe in `.gstack/tmp` nel repo; il chiamante vieta file nel repo oltre al rapporto) — **not persisted**.

## Outside Voice

Preflight: `codex_reviews` non impostato (non disabilitato), `codex` non installato → `CODEX_MODE: not_installed`.
Native fallback: richiede il tipo di agente Plan, TaskStop e i compiti in sottofondo; **questa sessione non offre lo
strumento Agent**. "Outside voice unavailable: codex not_installed; Plan agent type not offered. Fix: install Codex or
run where the Agent tool is offered. Continuing to planning decisions and Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)"
Registrato con `gstack-review-log` come `unavailable`. **Per la regola del CLAUDE.md il revisore esterno (un'altra
istanza di Claude con solo i file e la domanda) va lanciato dal chiamante:** questo rapporto non lo sostituisce.

## TODOS.md

Nessun `TODOS.md` nel repo; nessun TODO proposto (tutte le correzioni sono testo del piano: T1-T10).

## Decision ledger

Modo non interattivo: ogni domanda è stata preparata con la raccomandazione e decisa così, **"deciso da Claude, da
rivedere"**. Per ogni D: opzioni A) correggere il piano come scritto nel rilievo; B) lasciare il testo; raccomandazione A
perché il rilievo ha la prova. Griglia: una sola riga per decisione (scelta indipendente), valore attuale = testo di
`cc057aa`, A = correzione del rilievo, B = testo invariato.

| ID | Rilievo | Plan baseline | Scelta | Accepted scope |
| --- | --- | --- | --- | --- |
| D1 | R1 ALTO | comando nel core | A (deciso da Claude, da rivedere) | correzione R1, da applicare dal chiamante |
| D2 | R2 MEDIO | fase 3 scrive ISA e modello | A | correzione R2 |
| D3 | R3 MEDIO | nessuna parola sull'ISA v2 | A | correzione R3 |
| D4 | R4 MEDIO | 26-47 h | A | correzione R4 |
| D5 | R5 MEDIO | costi fuori da sezione 7 | A | correzione R5 |
| D6 | R6 MEDIO | 5b senza thread/sì | A | correzione R6 |
| D7 | R7 BASSO | 33,5 g | A | correzione R7 |
| D8 | R8 MEDIO | ordine non scritto | A | correzione R8 |
| D9 | R9 BASSO | frase del perché | A | correzione R9 |
| D10 | R10 BASSO | piano B senza scenario | A | correzione R10 |
| D11 | R11 BASSO | prove senza casi | A | correzione R11 |

Approval readiness: PASS (D1-D11, risposte: decisioni automatiche autorizzate dal chiamante, "deciso da Claude, da
rivedere"; nessuna correzione applicata in questo passo).

## Unresolved decisions

Nessuna di questa revisione (tutte decise da Claude, da rivedere). Restano 14 decisioni aperte della CEO review di
STIMA (registro gstack, 17/12), non di questo bersaglio.

## Completion summary

- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (`PLAN_REALITY` sotto), 0 unverified premises
- Architecture Review: 4 issues found (R1 ALTO, R2, R3, R6 MEDI)
- Code Quality Review: 6 issues found (R4, R5, R8 MEDI; R7, R9, R10 BASSI)
- Test Review: diagram produced, 10 gaps identified (1 rilievo, R11 BASSO)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 1 critical gap flagged (ISA v2, coperto da R3)
- Unresolved decisions: 0 in this review
- Outside voice: codex, unavailable (not installed; Plan agent type not offered) — revisore esterno da lanciare dal chiamante
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: N/A (nessuna risposta con punteggio di completezza)

**In breve: 0 CRITICI, 1 ALTO (R1), 6 MEDI (R2, R3, R4, R5, R6, R8), 4 BASSI (R7, R9, R10, R11). Esito: NON PULITO
(1 alto).** Fedeltà a STIMA: numeri, somme ed etichette giusti, tranne il totale di 5b (R4) e "33,5 g" (R7). Ore nuove
della fase 3: hanno un motivo, ma valgono solo per una FPGA (R1). Piani B: ci sono in tutte e tre le aggiunte.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | issues_open (su STIMA, non su questo diff) | mode: HOLD_SCOPE, 0 critical gaps |
| Outside Review | codex via `/plan-eng-review` | Independent 2nd opinion | 2 | unavailable | codex not_installed; Plan agent type not offered |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 11 issues, 1 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (not installed; Plan agent type not offered); nessun reperto.
  Il revisore esterno del CLAUDE.md va lanciato dal chiamante.
- **VERDICT:** nessuna revisione CLEAR; eng review required (1 ALTO, 6 MEDI, 4 BASSI da correggere e far rileggere).

**UNRESOLVED DECISIONS:**
- nessuna di questa revisione (D1-D11 decise da Claude, da rivedere)
- + 14 unresolved from prior reviews
