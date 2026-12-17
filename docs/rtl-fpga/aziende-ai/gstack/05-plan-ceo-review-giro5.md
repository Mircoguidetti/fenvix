# plan-ceo-review, giro 5: `docs/rtl-fpga/aziende-ai/ANALISI.md` (17/12/2026)

Skill: gstack 1.112.1.0 (`~/.claude/skills/gstack`, commit `2f35fe3fa`, non modificato), `plan-ceo-review`, letta a
mano da un'altra istanza di Claude: `SKILL.md`, `sections/preamble.md`, `sections/review-sections.md` (tutte le 1.933
righe). Modalità **HOLD SCOPE** (scelta esplicita del chiamante). Senza utente interattivo: ogni punto di
approvazione è **deciso da Claude, da rivedere**. Scrittura permessa: solo questo file (niente TODOS.md, niente file
JSONL dei compiti, niente log di gstack in `~/.gstack`: tutti **non salvati**, per scelta del chiamante). Repo al
commit `945a5953`, albero pulito.

## Risultato in breve

| Voto | Quanti | Rilievi |
| --- | --- | --- |
| CRITICO | 0 | - |
| ALTO | 1 | R1 Parendi: "srN/lrN" letti come "N core" (sono N×N−3 core) |
| MEDIO | 1 | R2 rapporto "64 core / 1 core = 12-15 volte": il tempo a 1 core somma 5 compilazioni (tutti i k) e lo spostamento, quello a 64 core una sola |
| BASSO | 3 | R3 2.359/157,3 mescola "catene sì" e "senza catene"; R4 numerazione dei punti fra `conta.py` e `parendi.awk`, e uso di `conta.py` non scritto in ANALISI.md; R5 la prova di I5 non dice N né F |

Tutto il resto controllato è giusto (elenco nel §"Cosa ho controllato ed è giusto").

---

## PRE-REVIEW SYSTEM AUDIT

- `git log`: ultimi 4 commit sono i giri 1-4 di questo lavoro (`b2fde77a`, `9ba04e41`, `713b1a14`, `945a5953`);
  `git stash list` vuoto; albero pulito (`gstack-review-read`: `DIRTY false`).
- `already-done`: `git log origin/claude/agenti --since 13:30 -- docs/rtl-fpga/aziende-ai` dà solo i 4 commit sopra:
  nessun lavoro parallelo sullo stesso file.
- Design doc: `gstack-design-doc-find` → nessuno. Offerta di `/office-hours`: saltata (deciso da Claude, da
  rivedere: il documento è un'analisi già al giro 5, non un'idea nuova; senza utente interattivo).
- TODOS.md: non esiste nel repo. Learnings: nessuno (`gstack-learnings-search` vuoto). Brain: "brain unreachable; no
  cache available". Decisioni di ramo (`gstack-decision-search`): nessuna.
- Ricerca sul web: Aside non installato; uso WebFetch/WebSearch solo per verificare le fonti citate (regola del
  chiamante). Landscape check: non serve una ricerca di mercato nuova (HOLD SCOPE su un'analisi; la domanda è la
  correttezza delle fonti), lo scrivo come scelta.
- Telemetria: il preamble chiede la domanda sulla telemetria; senza utente non la faccio e non tocco la
  configurazione (`TELEMETRY: off` resta).
- Retrospettiva: i giri 2-4 hanno corretto ogni volta numeri di confronto "noi contro emulatore/Verilator" presi da
  basi diverse (60 h di budget, compilazione di chip interi per blocchi). R1 e R2 di questo giro sono dello stesso
  tipo: **numeri giusti letti con l'unità sbagliata** (core invece di dimensione della maglia; somma di 5 compilazioni
  invece di una). È un problema ricorrente: ogni rapporto fra due misure va controllato con le impostazioni di tutte
  e due.
- UI: nessuna (Sezione 11 saltata).

## Esecuzione dei programmi in `calcoli/` (MISURATO, questa macchina)

| Comando | Confronto | Esito |
| --- | --- | --- |
| `python3 -I conta.py aziende.csv` | `diff` con `risultato_conta.txt` | uguale |
| `awk -f conta.awk aziende.csv` | `diff` con `risultato_conta_awk.txt` | uguale |
| `awk -F, -f parendi.awk ../../../../lab/rtl-fpga/dati/parendi_tab3.csv` | `diff` con `risultato_parendi_awk.txt` | uguale |
| `awk -f piccoli.awk` | `diff` con `risultato_piccoli_awk.txt` | uguale |
| `python3 -I ore.py` | `diff` con `risultato_ore.txt` | uguale (35-62) |
| `awk -f ore.awk ore.dati` | `diff` con `risultato_ore_awk.txt` | uguale (35-62) |

Nota: `python3 conta.py` senza argomento si ferma con `IndexError: list index out of range` (riga 14): l'argomento
`aziende.csv` è scritto solo nella docstring di `conta.py`, non in ANALISI.md (R4).

Somme rifatte a mano: §6 35-62 h = 1+5+5+3+5+4+4+8 / 2+7+8+7+10+6+7+15 (giusto); I1 8-14 = 5-7 + 3-7 (giusto); I3
8-14 = 4-8 + 4-6 (giusto); 0,61-0,75 h = 2.202/3.600 e 2.711,4/3.600 (giusto).

---

## Step 0

### 0A. Premessa
Problema vero: capire se le 13 aziende di chip IA sono clienti del piano (`PIANO-v4.md:37`: "startup di chip (RISC-V,
AI) che usano Verilator e non comprano emulatori") e cosa il motore può fare per loro. Il documento risolve il
problema direttamente (tabella, dolori citati, proposte provabili) e non per procura. Costo del non fare: si
resterebbe con un cliente del piano che in questo gruppo vale 1-2 aziende su 13 senza saperlo. Premessa tenuta.

### 0B. Codice esistente e righe di realtà
Riuso corretto di: misure di compilazione (`misura-core-64.txt`, `catene-mux.txt`, `limite-calendario.txt`),
`parendi_tab3.csv`, `FnxMultiProvaConfig` (`lab/rtl-fpga/fase1/rocket/FnxRocket.scala:46-49`), `dividi_fpga(fissa=)`
(`lab/rtl-fpga/fase2/compilatore/dividi_fpga.py:58-61,184-191`), knock-out (`idee-fable/`), debug A e B, stima cocotb.

Tabella delle premesse (fatti che reggono le conclusioni):

| Premessa | Affermazione | Ricevuta file:riga | Verdetto |
| --- | --- | --- | --- |
| P1 | 8/13 tile ripetute, 8/13 più chip, 11/13 emulatore, 12/13 emulatore o FPGA, 9/13 UVM richiesto | `calcoli/risultato_conta.txt` rifatto | giusto |
| P2 | Emulatore 21,6-50,4 volte il traguardo | Samsung tab. I e IV (letta), `conta.py` | giusto |
| P3 | Cadence 140 MG/h (Z1), 10 miliardi in meno di 10 h (Z2) | scheda Z1 e EE Journal (lette) | giusto |
| P4 | Nostra compilazione 0,61-0,75 h sul 64 core | `misura-core-64.txt:2,5`, `catene-mux.txt`, `limite-calendario.txt:50` | giusto |
| P5 | Parendi/Verilator 0,49-0,52 "a 2 core" … 2,10-2,13 "a 5 core" | `ANALISI.md:70-72` contro `PROGETTO-fase2.md:31-32` e Parendi sez. 6 | **sbagliato (R1)** |
| P6 | 64 core / 1 core = 12-15 volte, crescita meno che lineare | `ANALISI.md:344-348` contro `compila.py:183-205`, `fpga_lenta.py:68,84` | **non confrontabile (R2)** |
| P7 | Verilator 754,9 s per due compilazioni | `prova_rocket.py:131-137` | giusto |
| P8 | 60 h r7i.8xlarge = budget, 2,5 giorni | `PIANO-v4.md:411` | giusto |
| P9 | UVM 1,4-2,1×, cocotb 1,25-2,3× | `testbench-clienti/STIMA.md:30` | giusto |
| P10 | 5 su 19 senza emulazione né prototipi | `STIMA.md:90` (14 su 19 con) | giusto |

`unverified=0` (le premesse senza dato pubblico sono già dichiarate "NON verificato" in `ANALISI.md:21-25`).

```
REALITY: premise-table finding unverified=0; P5 sbagliata (R1), P6 non confrontabile (R2) ANALISI.md:70,344
REALITY: already-done pass nessun commit parallelo dopo 13:30 sul file (git log origin/claude/agenti) ANALISI.md:1
REALITY: surface-check finding `python3 conta.py` senza argomento -> IndexError (R4) calcoli/conta.py:14
REALITY: binding-decisions pass nessuna decisione di ramo; CLAUDE.md "Autorizzazione" rispettata (prove solo col sì) ANALISI.md:26-27
REALITY: numbers finding tutti i conti rifatti uguali; due rapporti con basi diverse (R2, R3) ANALISI.md:346-347
REALITY: deferred-asks pass nessuna issue collegata ANALISI.md:3
REALITY: pr-count n/a nessuna PR (solo analisi; .gstack/ship-policy.json assente) ANALISI.md:1
```
`gstack-plan-reality check`: non eseguito su file salvato prima della scrittura; righe complete a mano: 7/7.

### 0C. Stato ideale
```
  OGGI                              QUESTO DOCUMENTO                          12 MESI
  cliente del piano scritto  --->   13 aziende lette, cliente ristretto  ---> cliente confermato da misure:
  senza guardare chi compra         (Fractile, Olix in parte), "in mezzo"      soglia di taglia contro Verilator
  emulatori                         come ipotesi, 6 prove a 0 €                 (I1), banco cliente (I7), divisione (I5)
```
Il documento va verso l'ideale. R1 sposta la soglia di taglia che il documento usa per l'ipotesi "in mezzo".

### 0D. Alternative
Nessuna scelta di approccio necessaria: la domanda è di correttezza, la portata è tenuta.
"No new approach decision was needed."

### 0E. Modalità
`Mode: HOLD SCOPE; approved decisions: none. Applicata perché il chiamante l'ha scelta esplicitamente: si controllano
fatti, conti, fonti e prove del documento così com'è, senza proporre aggiunte.`
(Il comando `gstack-ceo-mode-handoff` non è stato eseguito: avrebbe scritto un log fuori da questo file. Riga
riportata a mano, non salvata.) Provenienza: istruzione esplicita del chiamante.

### 0G. HOLD SCOPE
1. Complessità: il documento è un file più 8 programmi piccoli; nessun eccesso.
2. Minimo per l'obiettivo: correggere R1-R5; nessun taglio di portata necessario.
3. Invarianti tenute: etichette MISURATO/DICHIARATO/RIPORTATO/STIMATO, due modi per ogni conto, prove solo col sì
   di Mirko, niente contatti. Nessun rinvio da chiedere.

### 0I. Interrogazione temporale (per chi corregge e poi per chi fa le prove)
- Ora 1: leggere `PROGETTO-fase2.md:31-32` (definizione srN/lrN) e `compila.py:174-205` (regola di k) prima di
  toccare i due paragrafi.
- Ore 2-3: rifare il paragrafo Parendi con il numero di core (lrN: N×N−3) e il rapporto 64/1 core con una sola
  compilazione per parte (o dichiararlo non confrontabile).
- Ore 4-5 (prove I1): passo 1 deve fissare k (o `--k` uguale) e `sposta` uguale a ogni N, altrimenti ripete R2.
- Ore 6+: I5 ha bisogno di N e F scritti prima della corsa.
Sforzo: correzioni ~30-45 min di Claude; nessun costo.

---

## Decision ledger

| ID e proprietario | Contratto e prova | Attuale | Proposto | Stato | Approvazione esatta |
| --- | --- | --- | --- | --- | --- |
| MODE (0E) | istruzione del chiamante | HOLD SCOPE | - | approvato | istruzione esplicita del chiamante |
| R1 (Sez. 1/10) | Parendi sez. 6, `PROGETTO-fase2.md:31-32` | "a 2/3/4/5 core" | core = N×N−3 (1, 6, 13, 22; lr10 97) e soglia rifatta | deciso da Claude, da rivedere (correggere) | regola CLAUDE.md "Revisori": rilievo provato si corregge |
| R2 (Sez. 6/7) | `compila.py:183-205`, `fpga_lenta.py:68,84`, `catene-mux.txt` | "12-15 volte, meno che lineare, risparmio 3-4 volte a N=8" | dichiarare non confrontabile; togliere "meno che lineare" e il 3-4×; I1 passo 1 a k fisso | deciso da Claude, da rivedere (correggere) | idem |
| R3 (Sez. 5) | `limite-calendario.txt:49-50`, `catene-mux.txt` (g_new --senza-catene) | 2.359/157,3 | coppie con le stesse catene | deciso da Claude, da rivedere | idem |
| R4 (Sez. 5) | `conta.py:1,9,14`, `parendi.awk:1` | numerazione e uso diversi | allineare | deciso da Claude, da rivedere | idem |
| R5 (Sez. 6) | `ANALISI.md:407-411` | N e F non scritti | scriverli | deciso da Claude, da rivedere | idem |

Approval readiness: PASS (righe MODE, R1-R5: ogni correzione è un rilievo provato, che CLAUDE.md "Quando un lavoro è
finito" chiede di correggere; nessuna rientra nei casi 1-5 di "Autorizzazione"; nessuna cambia la portata).

---

## Review Sections

**Portata attuale:** HOLD SCOPE (MODE, istruzione del chiamante). Accettato: il documento com'è. Rinviato o
rifiutato: niente. In sospeso: correzioni R1-R5 (decise da Claude, da rivedere).

### Section 1: Architecture Review (architettura dell'argomento)

```
 fonti pubbliche --> aziende.csv --> conta.py / conta.awk --> §2 tabella --> §1 punti 1-2 (cliente)
 fonti repo (misure) ----------------------------------------------> §1 punto 3 (posto "in mezzo")
     |  parendi_tab3.csv --[R1: N letto come core]--> "soglia di taglia"  ---+
     |  catene-mux.txt / limite-calendario --[R2: 5 k contro 1 k]--> I1 3-4× --+--> §6 ordine delle prove
 §3 dolori citati --> §4 schede --> §5 idee I1..I7 --> §6 proposte a Mirco
```

**R1 — ALTO. Parendi: "srN/lrN" letti come numero di core.**
- Testo: `ANALISI.md:70-72`: "Parendi diviso il miglior Verilator vale 0,49-0,52 sui Rocket a 2 core, 0,96-1,08 a 3
  core, 1,31-1,55 a 4 core, 2,10-2,13 a 5 core, fino a 4,13 su lr10".
- Prova 1 (repo): `docs/rtl-fpga/fase2/PROGETTO-fase2.md:31-32`: "lrN = rete a maglia Constellation N × N con N × N − 3
  core Rocket grandi ... lr10 quindi ha 97 core Rocket".
- Prova 2 (fonte, letta il 17/12 con WebFetch su `arxiv.org/pdf/2403.04714`): "srN is a N × N Constellation mesh NoC
  consisting of N × N − 3 small Rocket cores (64-bit, no FPU, no VM)", "lrN is similar to srN, but we use large cores
  with an FPU and VM".
- Conto: lr2/sr2 = 1 core, lr3/sr3 = 6, lr4/sr4 = 13, lr5/sr5 = 22. Con i rapporti di `risultato_conta.txt`
  (rifatti uguali): Parendi pareggia Verilator verso **6 core** (0,96-1,08), passa 2× verso **22 core** (2,10-2,13),
  passa 3× solo da lr8 (61 core, 3,12) o sr7 (46 core piccoli, 3,14). Il testo dice 3 e 5 core.
- Perché ALTO: è il dato che il §1 punto 3 usa per dire "il posto in mezzo esiste solo per blocchi abbastanza grandi
  da battere Verilator". La soglia scritta è sbagliata di un fattore 2-4 in numero di core (6 invece di 3 per il
  pareggio, 22 invece di 5 per 2×). Con il traguardo nostro a 3× (sotto Parendi), i blocchi che servono sono di
  decine di core Rocket, non 4-5: il posto "in mezzo" è più stretto di come lo legge Mirco. Non cambia la
  raccomandazione del §6 (tenere il cliente del piano, "in mezzo" solo ipotesi), ma cambia il numero su cui si
  giudicherà I1 e l'offerta "a livello di tile" del §1 punto 4.
- Correzione proposta: scrivere i core (1, 6, 13, 22, …, 97) accanto a srN/lrN in `ANALISI.md:70-72` e, se serve, in
  `conta.py` punto 5 (una colonna `core = N*N-3`), rifatto anche in `parendi.awk`.

Altri punti della sezione: nessun accoppiamento nuovo; punto singolo di rottura = un solo file di misure per ogni
numero (già dichiarato "corse diverse"). Valore dell'artefatto: chiesto da Mirco (provenienza `ANALISI.md:3`), cambia
l'ordine delle prove (§6); si ritira quando le prove I1/I5/I7 danno i numeri veri.

### Section 2: Error & Rescue Map (capacità, profondità strategica)

```
  CAPACITÀ / CONFINE          | COSA PUÒ ANDARE STORTO                         | CLASSE
  ----------------------------|------------------------------------------------|-------------------------
  Conteggi §2 (CSV)           | cella sbagliata o fonte sparita                | errore di lettura fonte
  Confronti di velocità §1.3  | unità diverse (kHz chip intero vs blocco)      | base non confrontabile
  Soglia di taglia (Parendi)  | N letto come core                              | unità sbagliata (R1)
  Rapporto compilazione I1    | 5 compilazioni contro 1                        | base non confrontabile (R2)
  Prove I1-I7                 | il motore non accetta il chip (clock, X)        | fuori supporto v0
  ----------------------------|------------------------------------------------|-------------------------
  CLASSE                      | PRESA? | AZIONE                                | COSA VEDE MIRKO
  errore di lettura fonte     | S      | FONTI-GREZZE + schede con link        | fonte citata
  base non confrontabile      | N<-GAP | (R2) dichiararlo                      | un 3-4× che sembra misurato
  unità sbagliata (R1)        | N<-GAP | (R1) correggere                       | soglia di 3-5 core sbagliata
  fuori supporto v0           | S      | piani B scritti (I1, I5, I7)          | ore in più dichiarate
```
Proprietario delle due GAP: chi corregge ANALISI.md (Claude), verifica = revisore nuovo.

### Section 3: Security & Threat Model
Danni concreti cercati: pubblicazione di dati non pubblici (il repo è pubblico da 15/12, CLAUDE.md): il documento
usa solo fonti pubbliche e non nomina clienti contattati; nessun segreto; nessun contatto con terzi (§6 punto 3).
No issues found.

### Section 4: Data Flow & Interaction Edge Cases
```
 fonte web -> lettura (17/12) -> cella CSV (1/0/n) -> conta.py & conta.awk -> tabella §2 -> frasi §1
   shadow: fonte tolta (Positron 24/04/2026, Cerebras 15/03/2025: scritto "tolto il") ; 'n' non conta come 1 (scritto) ;
           "potentially" Taalas = 1 (scritto, 10/13 senza) ; Positron DV non letto = n (scritto)
 misura repo -> rapporto -> stima
   shadow: impostazioni diverse fra le due misure -> R2, R3 (non dichiarato in modo giusto)
```
Casi limite trovati: R2 e R3 (stessi della Sez. 6/5). Nessuna interazione utente.

### Section 5: Code Quality Review (programmi in `calcoli/`)
- I due modi danno gli stessi numeri (tabella sopra).
- **R3 — BASSO.** `ANALISI.md:346-347` "2.359/157,3 = 15,0": 2.359 s è "catene sì"
  (`lab/rtl-fpga/fase2/risultati/limite-calendario.txt:49-50`: "F 8, k 256 per FPGA, catene sì ... 2359 s"), 157,3 s
  è "g_new --senza-catene" (`catene-mux.txt`, blocco "== g_new --senza-catene ... in tutto 157.3 s"). Con le stesse
  catene: 2.004/168,1 = 11,9 e 2.359/168,1 = 14,0 (non 15,0). Assorbito da R2 se il rapporto si toglie.
- **R4 — BASSO.** `parendi.awk:1` dice "Secondo modo per il punto 4 di conta.py: rapporto Parendi", ma in
  `conta.py:9` il punto 4 sono i conti piccoli e Parendi è il punto 5. In più ANALISI.md:6-8 cita `calcoli/conta.py`
  senza l'argomento: `python3 conta.py` → `IndexError: list index out of range` (eseguito, `conta.py:14`). Uso giusto
  solo nella docstring (`python3 -I conta.py aziende.csv`).

### Section 6: Test Review (le prove I1-I7 come test)

| Prova | Asserzione | Cosa respinge | no_claim |
| --- | --- | --- | --- |
| I1 passo 2 | tile + rete ≤ 1/3 del chip a N=8, VCPL ≤ +5% | risparmio piccolo | velocità sui chip dei clienti |
| I2 | ≥ 50% istruzioni tolte a N=8 | guadagno che non cresce | costo dei risvegli veri |
| I3 | ingresso ≤ +10% VCPL rispetto a costante | scelta come ingresso costosa | difetti veri di FuriosaAI/Cerebras |
| I5 | (b) ≥ 30% bit in meno di (a), VCPL ≤ +5% | confine inutile | interfacce di die reali (UCIe) |
| I6 | tempo al primo ciclo diverso ÷ 5 | debug non più veloce | guasti post-silicio veri |
| I7 passo 1 | uguale a Verilator a ogni ciclo | conversione sbagliata | velocità sulla parte di calcolo |

**R2 — MEDIO. Il rapporto "64 core / 1 core = 12-15 volte" e la "crescita meno che lineare" non sono confrontabili.**
- Testo: `ANALISI.md:344-348` ("con il compilatore di oggi il Rocket grande a 1 core fa 157,3-168,1 s ... circa 12-15
  volte il tempo per 64 volte i core ... La crescita sembra meno che lineare") e `ANALISI.md:356-357` ("a N = 8 ci si
  aspetta un risparmio di circa 3-4 volte (STIMATO)").
- Prova: i 157,3-168,1 s sono di `mgen.py` senza `--k` (`catene-mux.txt`: "VCPL dei k provati {16: 3052, 32: 2231,
  64: 1764, 128: 1465, 256: 1421} ... in tutto 168.1 s"); con `k=None` `compila.py:183-205` fa `compila_k` per **ogni**
  k (16, 32, 64, 128, 256) e poi `compila_spostando` sul k scelto. I 2.004 s del 64 core sono di
  `analisi/fpga_lenta.py` con `--k` predefinito 256 (`fpga_lenta.py:68`) e `sposta=False` (`fpga_lenta.py:84`): **una**
  compilazione. Anche i 107 s di `COMPILATORE.md:62` sono con la regola di k ("compila tutti i k fino a 256").
- Conseguenza (dimostrata): il tempo di una compilazione a 1 core è strettamente minore di 168,1 s (le altre 4
  compilazioni e lo spostamento hanno durata > 0), quindi il rapporto vero per una compilazione è **maggiore** di
  12-15; quanto, non si sa senza rifare la misura. "Meno che lineare" e "3-4 volte a N = 8" non sono sostenuti dai
  dati; vanno nella direzione prudente (il risparmio di I1 potrebbe essere più grande, non più piccolo), quindi non è
  ALTO, ma è un numero STIMATO costruito su una base sbagliata e oggi orienta come Mirco legge I1.
- Correzione proposta: dire che le due misure non sono confrontabili (5 k + spostamento contro 1 k senza
  spostamento), togliere "meno che lineare" e il 3-4×, e scrivere nel passo 1 di I1 "k fisso (stesso `--k`) e stesso
  `sposta` a ogni N".

**R5 — BASSO. La prova di I5 non dice N né F.** `ANALISI.md:407-411`: "il Rocket a N core ... confrontare i bit
scambiati per ciclo e il VCPL fra (a) KaHyPar ... e (b) divisione fissata sul confine delle tile", con criterio "≥ 30%
in meno". Né N né il numero di FPGA sono scritti; il risultato e il criterio dipendono da tutti e due. Correzione:
scrivere i valori (per esempio N = 8 con F = 2, 4, 8) prima della corsa.

Prova da 2 di notte: I7 passo 1 (uguale a Verilator a ogni ciclo) è la più solida. Prova ostile: I1 a N=1 con la
regola di k e a N=8 con k fisso (ripete R2). Flakiness: KaHyPar ha un seme (`dividi_fpga(seme=1)`): I5 deve fissarlo.

### Section 7: Performance Review
Le ore delle prove: somme giuste (35-62 h). I1 passo 1 conta "4 compilazioni" per Rocket N = 1, 2, 4, 8, ma la prova
dice anche "e Gemmini piccolo" (`ANALISI.md:349-352`): le compilazioni di Gemmini non sono contate nelle 3-5 h. Non lo
porto a rilievo: non ho un numero che mostri che le 3-5 h non bastano. Memoria: N=8 è sotto il 64 core già misurato
(9,69 GB di picco su 15 GB, `misura-core-64.txt`). No other issues.

### Section 8: Observability & Debuggability Review
Ogni numero ha etichetta e file; ogni conto ha il programma e il risultato salvato; la cronologia dei giri è nel §7.
Mancanza: i rapporti fra misure non dicono le impostazioni delle due parti (origine di R2 e R3). Rimedio dentro R2.

### Section 9: Deployment & Rollout Review
Non si rilascia codice. "Rollback": il documento è in git; le correzioni sono testo. No issues found.

### Section 10: Long-Term Trajectory Review
Reversibilità 5/5. Debito: R1 e R2 resterebbero come numeri "di riferimento" per le prove I1 e per l'offerta "a
livello di tile"; correggerli ora evita che il prossimo piano li erediti. Un nuovo lettore fra 12 mesi capisce il
documento (etichette, fonti, programmi). 

### Section 11: Design & UX Review
SKIPPED (no UI scope).

---

## Cosa ho controllato ed è giusto (con prova)

- **Repo:** `misura-core-64.txt` (54 s, 144 s, 298,4 s, Verilator 754,9 s); `prova_rocket.py:131-137` (due
  compilazioni, `x_assign` 0 e 1); `catene-mux.txt` (2.004 s, 157,3 e 168,1 s); `limite-calendario.txt:50` (2.359 s);
  `PIANO-v4.md:37,40-41,178,411`; `STIMA.md:30,90,201`; `FNX-IR.md` §1 e §5 (un clock; `$readmemh` fuori supporto);
  `RISULTATI-TEST3-DUE-ROCKET.md:19-22` (16%, 1,19); `RISULTATI-RISVEGLIO.md:25` (1,095);
  `FnxRocket.scala:46-49`; `dividi_fpga.py:58-61,184-191` (`fissa`); `HANDOFF.md:42-44`; `PIANO-GEMMINI.md:18` (8×8,
  solo WS); `rtl-fpga-verifica-14-12.md:166` (WaferSim 11,2 e 29,4); `DEBUG-B.md` §9; vecchio
  `testbench-clienti/aziende.csv` (7 aziende in comune; Olix emulazione = 1). Tabella §2 = `aziende.csv` cella per
  cella; liste "Per chi" di I1 (8) e I5 (8) = colonne del CSV.
- **Fonti web lette oggi (WebFetch):** Samsung DVCon India 2024 tab. I (FPGA 24 h/2.000 kHz, ASIC 18 h/600 kHz), II
  (42:36 RTL, 4:57 explicit flow), IV (12/8 h a 1.100/1.400 kHz; 18/13 h a 780/1.050 kHz), Palladium Z2 nominato;
  scheda Palladium Z1 ("Up to 140 million gates per hour with a single workstation for RTL"); EE Journal Z2 ("10
  billion gates in under 10 hours"); Synopsys/Etched (16 ZeBu Server 5, 48 server = 16 + 32 "model build", 6 → 2
  minuti, 40 sviluppatori, più di 30 corse all'ora, Llama 8B, confronto bit-exact col modello C); Etched HAPS (4
  citazioni testuali); SambaNova emulazione (5 citazioni testuali); Fractile (citazione testuale, nessun emulatore);
  `tt-oca-harness` (Apache 2.0; `smc_sim_cfg.toml`: `default_framework = "cocotb"`, `default_tool = "verilator"`,
  `[frameworks.uvm] tools = ["vcs", "verilator"]`); The Register/Positron (512×512 a 2 GHz, Armv9, 864 GB-2,3 TB,
  400 W, Titan 4 chip, 16 Tbps, 2027); Chips and Cheese/FuriosaAI (48 GB HBM3 in 2 pile, 1,5 TB/s, 150 W, 5 nm, 64
  fette + 1 di riserva, 512 KB, 256 MB); Lightmatter M1000 (8 tile, 114 Tbps, 256 fibre); Antmicro (la pagina non dice
  che le copie si compilano una volta: la frase di ANALISI.md è giusta).
- **Non verificato da me (non porto rilievi):** le altre fonti (Cerebras, Groq ISCA, Taalas, Olix, Celestial,
  Enfabrica, TechCrunch, TNW): già controllate dal revisore esterno ai giri 1-3 (`gstack/revisore-esterno.md`).

## Outside Voice

`CODEX_MODE: not_installed`. Ripiego nativo della skill (agente `Plan` in background con timer di 5 minuti): in
questa istanza non ho lo strumento Agent né TaskStop, quindi non parte.
"Outside voice unavailable: Codex non installato; Agent/Plan e TaskStop non offerti in questa istanza. Fix: il
revisore esterno nuovo lo lancia la sessione principale (regola CLAUDE.md). Continuing to planning decisions and
Approval readiness. (OUTSIDE_VOICE_UNAVAILABLE)". Nessun credito di revisione pulita. Log non salvato (scrittura
consentita solo su questo file): campi `{"skill":"codex-plan-review","status":"unavailable","source":"none",
"host":"claude","outside_provider":"codex","outside_status":"unavailable","phase":"plan-review",
"unavailable_reason":"codex not installed; Plan agent and TaskStop not offered","commit":"945a5953"}` **non salvati**.

## Resolve remaining TODO choices
Nessun TODO in HOLD SCOPE: R1-R5 sono correzioni dentro la portata. TODOS.md non esiste e non lo creo.

---

## Required Outputs

### NOT in scope
- Nuova ricerca di mercato o nuove aziende oltre le 13 (HOLD SCOPE, istruzione del chiamante).
- Rifare la misura a 1 core con k fisso (servirebbe a dare un numero a R2; è una prova sul compilatore, va con il sì
  di Mirko come le altre del §5).

### What already exists
Programmi `calcoli/*` (riusati, giusti); misure di compilazione in `lab/rtl-fpga/fase1|fase2/risultati/`;
`parendi_tab3.csv`; definizione srN/lrN già nel repo (`PROGETTO-fase2.md:31-32`) ma non usata da ANALISI.md (R1).

### Dream state delta
Con R1-R5 corretti il documento è al livello "ipotesi chiara con le misure che mancano"; mancano solo le prove.

### Error & Rescue Registry
Vedi Sezione 2: 5 righe di capacità, 2 GAP (R1, R2), proprietario Claude, verifica revisore nuovo.

### Failure Modes Registry
```
  CAPACITÀ              | MODO DI ROTTURA                 | PRESO? | TEST?          | MIRKO VEDE?            | SCRITTO?
  ----------------------|---------------------------------|--------|----------------|------------------------|---------
  soglia di taglia      | N letto come core (R1)          | N      | revisore giro5 | numero sbagliato       | sì (qui)
  rapporto compilazione | basi diverse (R2, R3)           | N      | revisore giro5 | stima 3-4× sbagliata   | sì (qui)
  conteggi CSV          | cella sbagliata                 | S      | 2 programmi    | -                      | sì
  conti velocità        | unità diverse                   | S      | giri 1-4       | -                      | sì
  prove I1-I7           | fuori supporto v0               | S      | piani B        | ore in più             | sì
```
Nessuna riga con PRESO=N, TEST=N e "silenziosa" insieme: 0 CRITICAL GAP.

### Diagrams
1. Architettura dell'argomento (Sezione 1). 2. Flusso dei dati con percorsi d'ombra (Sezione 4). 3. Stati: n/a
(nessun oggetto con stato). 4. Flusso degli errori (Sezione 2). 5. Rilascio: n/a. 6. Rollback: n/a (git).

### Stale Diagram Audit
ANALISI.md non contiene diagrammi ASCII. Nessuno vecchio.

## Implementation Tasks
`gstack-tasks prior --phase ceo-review` non eseguito (scrive/legge stato fuori da questo file); file JSONL **non
salvato**.

- [ ] **T1 (P1, umano ~30 min / CC ~5 min)** — ANALISI.md §1 punto 3 — Parendi con i core (N×N−3)
  - Surfaced by: Sezione 1 — R1, `ANALISI.md:70-72`
  - Files: `docs/rtl-fpga/aziende-ai/ANALISI.md`, `calcoli/conta.py`, `calcoli/parendi.awk`, risultati
  - Verify: `python3 -I conta.py aziende.csv` e `awk` danno core 1/6/13/22/…/97 accanto ai rapporti; revisore nuovo.
- [ ] **T2 (P1, umano ~30 min / CC ~5 min)** — ANALISI.md I1 — rapporto 64/1 core non confrontabile
  - Surfaced by: Sezione 6 — R2 (e R3), `ANALISI.md:344-348,356-357`
  - Files: `ANALISI.md`, `calcoli/conta.py` punto 4, `calcoli/piccoli.awk`, risultati
  - Verify: testo senza "meno che lineare" e senza 3-4×; passo 1 con `--k` fisso e stesso `sposta`; revisore nuovo.
- [ ] **T3 (P2, umano ~10 min / CC ~2 min)** — calcoli — numerazione e uso
  - Surfaced by: Sezione 5 — R4
  - Files: `calcoli/parendi.awk:1`, `ANALISI.md:6-8`
  - Verify: il comando scritto in ANALISI.md gira senza errori.
- [ ] **T4 (P2, umano ~10 min / CC ~2 min)** — ANALISI.md I5 — N, F e seme
  - Surfaced by: Sezione 6 — R5, `ANALISI.md:407-411`
  - Files: `ANALISI.md`
  - Verify: la prova dice N, F e seme di KaHyPar.

_No new tasks from Sections 3, 4, 7, 8, 9, 10._

### Completion Summary
```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE (istruzione del chiamante)       |
  | System Audit         | albero pulito, 4 commit del lavoro; R1/R2   |
  |                      | stesso tipo dei giri 2-4 (basi diverse)     |
  | Step 0               | HOLD; nessuna scelta di approccio           |
  | Section 1  (Arch)    | 1 issue (R1, ALTO)                          |
  | Section 2  (Errors)  | 5 capacità mappate, 2 GAPS (R1, R2)         |
  | Section 3  (Security)| 0 issues, 0 High                            |
  | Section 4  (Data/UX) | 4 casi limite mappati, 0 non gestiti oltre  |
  |                      | R2/R3                                       |
  | Section 5  (Quality) | 2 issues (R3, R4 BASSO)                     |
  | Section 6  (Tests)   | tabella prodotta, 2 gaps (R2 MEDIO, R5)     |
  | Section 7  (Perf)    | 0 issues                                    |
  | Section 8  (Observ)  | 1 gap (dentro R2)                           |
  | Section 9  (Deploy)  | 0 risks                                     |
  | Section 10 (Future)  | Reversibility: 5/5, debt items: 2 (R1, R2)  |
  | Section 11 (Design)  | SKIPPED (no UI scope)                       |
  +--------------------------------------------------------------------+
  | NOT in scope         | written (2 items)                           |
  | What already exists  | written                                     |
  | Dream state delta    | written                                     |
  | Error/rescue registry| 5 rows, 0 CRITICAL GAPS                     |
  | Failure modes        | 5 total, 0 CRITICAL GAPS                    |
  | TODOS.md updates     | 0 items proposed                            |
  | Scope proposals      | 0 proposed, 0 accepted (HOLD)               |
  | CEO plan             | skipped by mode                             |
  | Outside voice        | codex: unavailable (not installed; native   |
  |                      | fallback non disponibile in questa istanza) |
  | Lake Score           | N/A                                         |
  | Diagrams produced    | 3 (architettura, flusso dati, errori)       |
  | Stale diagrams found | 0                                           |
  | Unresolved decisions | 5 (R1-R5: decise da Claude, da rivedere)    |
  | Reality rows         | 7/7 rows, 0 unverified                      |
  +====================================================================+
```

Rilievi per voto in questo giro: **0 CRITICO, 1 ALTO (R1), 1 MEDIO (R2), 3 BASSO (R3, R4, R5)**. Esito per la regola
di CLAUDE.md: **NON PULITO** (1 ALTO provato).

### Review Log (non salvato)
Campi che `gstack-review-log` avrebbe scritto (scrittura fuori da questo file non consentita dal chiamante):
`{"skill":"plan-ceo-review","status":"issues_open","unresolved":5,"critical_gaps":0,"mode":"HOLD_SCOPE",
"scope_proposed":0,"scope_accepted":0,"scope_deferred":0,"commit":"945a5953"}` e decisione `"CEO review (HOLD_SCOPE):
held scope"` — **non salvati**. `gstack-review-read` eseguito: nessuna revisione registrata (`NO_REVIEWS`).

```
+====================================================================+
|                    REVIEW READINESS DASHBOARD                       |
+====================================================================+
| Review          | Runs | Last Run            | Status    | Required |
|-----------------|------|---------------------|-----------|----------|
| Eng Review      |  0   | —                   | —         | YES      |
| CEO Review      |  0   | — (questo giro non salvato) | ISSUES OPEN (not persisted) | no |
| Design Review   |  0   | —                   | —         | no       |
| Adversarial     |  0   | —                   | —         | no       |
| Outside Voice   |  0   | —                   | unavailable | no     |
+--------------------------------------------------------------------+
| VERDICT: NOT CLEARED — nessuna Eng Review registrata                |
+====================================================================+
```
Next steps: `/plan-eng-review` sarebbe il passo dopo per un piano tecnico; qui il documento è un'analisi e CLAUDE.md
prevede per questo tipo `plan-ceo-review` + revisore esterno: lo segnalo e non lo lancio (deciso da Claude, da
rivedere). Learnings: un apprendimento utile (i rapporti fra misure del compilatore vanno fatti a k fisso: `mgen.py`
senza `--k` compila tutti i k) — **non salvato** (scrittura non consentita). Brain write-back: saltato (gate non
attivo). Telemetria: spenta, non eseguita.

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 (questo giro, non salvato nello storico) | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; 0 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSO |
| Outside Review | codex (non installato), ripiego nativo non disponibile | Independent 2nd opinion | 1 | unavailable | no completed external review |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; Agent/Plan e TaskStop non offerti in questa
  istanza); nessuna revisione esterna completata. Il revisore esterno nuovo resta a carico della sessione principale.
- **VERDICT:** nessuna revisione CLEAR; CEO review con rilievi aperti (1 ALTO). eng review required.

**UNRESOLVED DECISIONS:**
- R1 (ALTO): correggere Parendi srN/lrN = N×N−3 core in `ANALISI.md:70-72` — deciso da Claude, da rivedere
- R2 (MEDIO): togliere il rapporto 12-15 volte, "meno che lineare" e il 3-4× (`ANALISI.md:344-348,356-357`); I1 passo 1 a k fisso — deciso da Claude, da rivedere
- R3 (BASSO): 2.359/157,3 mescola catene sì e no — deciso da Claude, da rivedere
- R4 (BASSO): `parendi.awk:1` "punto 4" invece di 5; uso di `conta.py` senza argomento in ANALISI.md — deciso da Claude, da rivedere
- R5 (BASSO): I5 senza N, F e seme (`ANALISI.md:407-411`) — deciso da Claude, da rivedere
