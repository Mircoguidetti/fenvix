# plan-eng-review del piano del modello C++ (T4) e della voce C

- **Skill:** gstack `plan-eng-review` versione 1.0.0 (gstack installato 1.111.7.0; l'aggiornamento a 1.112.0.0 offerto
  dal preambolo NON è stato fatto, per istruzione), letta per intero: `SKILL.md`, `sections/review-sections.md`
  (1.788 righe, tutte), `sections/checklist.md`, `sections/preamble.md`.
- **Sessione gstack:** `409-1797423106-51e02747`, 16/12/2026 circa 12:00-12:25 UTC, ramo `claude/agenti`, commit `bcc3294`.
- **Target (fisso, nominato da chi ha chiesto, eccezione 2 del Scope gate):** `docs/rtl-fpga/fase2/MODELLO-CPP.md`
  (sha256 `bc2d2c27...bd715`, 80 righe), con la decisione di rimandare la voce C.
- **Modo:** senza persona davanti. Ogni punto di approvazione della skill: scelta la raccomandazione, segnata
  *deciso da Claude, da rivedere*; niente in questa revisione rientra nei casi 1-5 di "Autorizzazione" (nessuna spesa,
  nessuna azione esterna o irreversibile, nessun lavoro nuovo fuori dal piano), tranne due voci segnate "da chiedere
  a Mirco" in fondo.
- **Prove fatte (scratch in `/tmp/per1`, niente nel repo tranne questo rapporto; il piano non è stato toccato):**
  `scorc/` (variante del modello Python con la scorciatoia della sezione 2, fuzzer, controesempi), `vel/` (velocità del
  modello Python da solo sul Rocket piccolo compilato), `ct/` (costo di `ctypes` e degli hash).

## Esito in breve

- **La scorciatoia della sezione 2 regge (VERIFICATO).** Variante del modello Python con le scritture applicate alla
  fine del ciclo di emissione (controlli invariati): 27/27 prove di `test_modello.py`; 150.000 programmi a caso
  (23.396 senza errore, 126.604 con errore, 3 Vcycle ciascuno, V/C/M di tutti i core confrontati): **0 differenze**;
  Rocket piccolo compilato (k = 32, VCPL 1.531) 60 Vcycle con reset: stato per nome e V/C/M di tutti i core uguali.
  Nessun controesempio trovato, anche con `SEND` letti all'arrivo, riporti, finestre `LLD`/`LST`, `NOP` lunghi.
  **Condizione da scrivere:** gli invii vanno applicati solo dopo che *tutti* i core hanno eseguito il ciclo t
  (rilievo 3: senza questo, 20 programmi su 20.000 danno un risultato sbagliato in silenzio).
- **Numeri del piano: giusti**, tranne la base della stima (rilievo 13).
- **Rilievi: 0 CRITICI, 0 ALTI, 8 MEDI, 6 BASSI.** Nessuno blocca il piano; i medi sono da correggere nel piano
  prima del codice.
- **Voce C rimandata: la decisione regge** (rilievo 14 è solo di testo).
- **Revisore esterno della skill: NON disponibile** in questa sessione (Codex non installato; il ripiego della skill
  vuole lo strumento Agent con un sotto-agente "Plan", che questo agente non ha). Per la regola del progetto il
  revisore esterno nuovo va lanciato da chi ha chiesto questa revisione.

## Preflight (passi della skill)

| Passo | Risultato |
|---|---|
| Scope gate | eccezione 2: target nominato, nessuna domanda |
| Preambolo `gstack-skill-start` | `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive` (trattata come senza persona per istruzione), `TELEMETRY: off`; blocco "upgrade-flow" ignorato per istruzione |
| Brain context | `brain unreachable; no cache available` (prodotto e decisioni recenti: freddi) |
| Ricerca web | Aside non c'è (`NEEDS_ASIDE: Linux`); usato WebSearch (una ricerca, sotto) |
| Design doc / piano CEO | nessuno trovato (`gstack-design-doc-find`, `gstack-ceo-plan-find` vuoti) |
| Offerta di `/office-hours` | saltata: B "revisione standard" (*deciso da Claude, da rivedere*: il piano è tecnico e discende da PROGETTO-fase2 T4, già revisionato) |
| Learnings | `CROSS_PROJECT: unset`; ricerca nel progetto: nessun learning. L'impostazione `cross_project_learnings` NON è stata cambiata (vedi "da chiedere a Mirco") |
| Storia dei file | `git log` su `MODELLO-CPP.md` e `modello_rif.py`: 6 commit, nessun revert; il modello Python ha avuto 3 giri di correzioni (tipi, macchina ferma, finestra LST) |
| TODOS.md | non esiste nel repo |

## Step 0. Scope Challenge

### A. Valutazione

**Cosa esiste già.** Il modello Python `modello_rif.py` (508 righe) fa caricamento, controlli del documento,
semantica e regole strette; `isa.py` decodifica; `test_modello.py` (27 prove) e `test_guasti.py` (67 guasti) sono la
specifica eseguibile (rieseguiti ora: `test_modello: 27 prove passate`, `test_guasti: 67 guasti, tutti presi`).
Il piano riusa giustamente il caricamento Python (un solo punto per il formato) e scrive in C++ solo l'esecuzione.
Nessuna libreria esterna serve (g++ 13.3, clang 18.1.3, `ctypes`).

**Lavoro minimo.** Il nucleo è: esportazione piatta + ciclo veloce + involucro con la stessa interfaccia + `corri`.
Rimandabile senza bloccare: niente; la voce C è già rimandata.

**Complessità (STIMATO dai nomi del piano):** file nuovi `modello/esporta.py`, `modello/motore.cpp`,
`modello/veloce.py`, `modello/corri` (sorgente), `modello/test/test_guasti_cpp.py`, la prova di equivalenza (punto 3),
la corsa Rocket (punto 4), un modo di compilare la libreria (non nominato: rilievo 7) = **8 file**; classi nuove:
`veloce.Programma`, `veloce.Macchina`, il motore C++ = 3. Il cancello B scatta (≥ 8 file e ≥ 2 classi).

**Ricerca (Search check), un modello nuovo: libreria C chiamata da `ctypes`.** WebSearch "Python ctypes shared library
call overhead bulk array copy best practice pitfalls": le fonti dicono che il costo di ogni chiamata `ctypes` è alto
e che i dati vanno passati a blocchi (buffer), non elemento per elemento ([numpy, Using Python as glue](https://numpy.org/devdocs/user/c-info.python-as-glue.html);
[python-bugs 27926, ctypes lento a convertire liste](https://www.python.org/pipermail/python-bugs-list/2016-September/309493.html);
[The hidden performance overhead of Python C extensions](https://pycoders.com/link/6235/web)). **[Layer 1]**: buffer
unico per lo stato. Misurato qui sotto (rilievo 4).

**Completezza.** Le prove in più proposte sotto costano minuti di Claude: si prendono tutte.

**Distribuzione.** La libreria si costruisce sulla macchina con g++ di sistema; nessuna pubblicazione. Il modo di
costruirla manca (rilievo 7).

**Reality rows** (`gstack-plan-reality rows --phase eng`, righe tier 1; scope tier 2 rilevati: `perf`):

Tabella delle premesse (ogni affermazione di fatto del piano):

| Premessa | Fonte | Verifica | Esito |
|---|---|---|---|
| `modello_rif.py` 508 righe | MODELLO-CPP:4 | `wc -l` = 508 | vera |
| 27 prove, 67 guasti | MODELLO-CPP:6 | rieseguite: 27 passate, 67 presi | vera |
| piccolo 300 cicli in 14,8 s, grande 100 in 12,3 s | MODELLO-CPP:6-7 | `m-gen.txt:55,67` | vera |
| circa 20 Vcycle/s sul piccolo | MODELLO-CPP:7 | MISURATO ora il modello da solo: 60 Vcycle in 2,89 s = **20,7 Vcycle/s**; l'interprete della fase 1 nello stesso giro pesa 0,04 s (1.345 cicli/s), quindi i 14,8 s di M-GEN sono quasi tutti modello | vera |
| 24.000 cicli = 20 min piccolo, 50 min grande | MODELLO-CPP:8-9 | 24.000/20 = 1.200 s; 24.000/8 = 3.000 s | vera |
| g++ 13.3, clang++, 4 core, 15 GB | MODELLO-CPP:10 | `g++ --version` 13.3.0; clang 18.1.3; `nproc` 4; `free -g` 15 | vera |
| valgrind c'è, perf no | MODELLO-CPP:77 | `valgrind --version` 3.22.0 (`/usr/bin/valgrind` è lo script di Debian); `which perf` vuoto | vera |
| 1.531/1.162 = 1,318; 1.847/1.652 = 1,118 | MODELLO-CPP:13-14 | `m-gen.txt:50,62`; 1,3176 e 1,1180 | vera |
| 369 cicli, circa 24% del VCPL | MODELLO-CPP:65-66 | 1.531 − 1.162 = 369; 369/1.531 = 24,1% | vera |
| la scorciatoia della sezione 2 è equivalente | MODELLO-CPP:39-41 | fuzzer 150.000 programmi, 0 differenze; Rocket 60 Vcycle uguali; 27 prove | vera, con la condizione del rilievo 3 |
| le prove esistenti girano su tutti e due "cambiando solo il modulo" | MODELLO-CPP:33 | `test_modello.py:322,324,326,414,420,422,644` toccano `m.V`, `m.C`, `p.core` | **falsa** (rilievo 2) |
| caselle di `XSEND` dipendono dai dati | MODELLO-CPP:42 | `#slot` è una costante dell'istruzione (ISA §7) | **falsa**, innocua (rilievo 9) |
| C5 "circa 250 righe con prove", 152 min | MODELLO-CPP:73-74 | `git diff --numstat 8c2df36 c992995 -- compilatore`: **513** righe inserite (lut.py 198, test_compila 240, guasti 36, altro 39); 152 min vero (REGISTRO riga 55) | **righe sbagliate** (rilievo 13) |
| "la catena lo mette dopo il resto" | MODELLO-CPP:67 | COMPILATORE §5 (righe 397-403) è una lista di alternative, senza ordine rispetto a T4-T10 | non scritto nella fonte (rilievo 14) |

`unverified=0` (tutte controllate), 3 false o sbagliate.

```
REALITY: premise-table finding 14 premesse, 0 non verificate, 3 false (prove esistenti, XSEND, righe di C5) docs/rtl-fpga/fase2/MODELLO-CPP.md:33,42,73
REALITY: already-done pass nessun codice del modello C++ esiste: lab/rtl-fpga/fase2/modello assente, git log origin/claude/agenti -S motore.cpp trova solo il piano lab/rtl-fpga/fase2/motore/modello_rif.py:5
REALITY: surface-check pass g++ 13.3, clang 18.1.3, valgrind 3.22 --tool=callgrind (PROGETTO-fase2:13), ctypes stdlib verificati; corri e veloce sono nuovi docs/rtl-fpga/fase2/MODELLO-CPP.md:77
REALITY: binding-decisions finding PROGETTO T5 vuole il confronto con l'interprete a ogni ciclo RTL su tutti i bit; il piano lo fa a campione ogni 1.000 cicli docs/rtl-fpga/fase2/PROGETTO-fase2.md:159
REALITY: numbers finding tutti i numeri rifatti e giusti tranne la base della stima (513 righe, non 250) docs/rtl-fpga/fase2/MODELLO-CPP.md:73
REALITY: deferred-asks pass nessuna issue collegata; PicoRV32 di PROGETTO T4 non nominato è il rilievo 11 docs/rtl-fpga/fase2/PROGETTO-fase2.md:151
REALITY: pr-count pass nessun .gstack/ship-policy.json; il progetto lavora con commit sul ramo claude/agenti, nessuna PR docs/rtl-fpga/fase2/MODELLO-CPP.md:71
REALITY: perf-table finding obiettivo 2.000 Vcycle/s senza dire come si misura (corri o veloce) e con quale stato per ciclo; misurato il tetto di ctypes e dell'hash docs/rtl-fpga/fase2/MODELLO-CPP.md:60
REALITY: units pass Vcycle/s, istruzioni/s, cicli del core, ore: unità coerenti docs/rtl-fpga/fase2/MODELLO-CPP.md:60
```

`gstack-plan-reality check`: vedi in fondo (Completion summary).

### B. Selettori di complessità (cancello scattato: 8 file, 3 classi)

- **Tagli di funzioni:** nessuno proposto (tutte servono: T5, T6, T7, T10 usano il modello).
- **Struttura (`plan-eng-review-structure`):** *Original arrangement* = analizzatore statico separato al caricamento +
  esecuzione veloce (8 file). *Smaller arrangement* = un solo esecutore C++ con due modi (Vcycle 0 "controllato" con le
  stesse regole e nello stesso ordine del Python; Vcycle dopo "veloce"), `corri` come `main` piccolo sulla stessa
  libreria; stessi file meno il codice dell'analizzatore. Stesse funzioni, stessi contratti, stesse prove.
  Pending remedies non decisi qui: R1-R14.
  **Scelta: Smaller arrangement** (*deciso da Claude, da rivedere*), motivo nella sezione "Due forme".
- Scope record: `feature answers: nessun taglio (auto); structure: B Smaller arrangement (auto, deciso da Claude, da
  rivedere); accepted scope: tutto il piano MODELLO-CPP §1-§5 con la forma a due modi; pending remedies: R1-R14`.

### C. Rilievi dello Scope Challenge
Rilievi 13 (stima) e 14 (testo della voce C), sotto nella sezione "Numeri e voce C". Risultato dello Step 0:
**scope accepted as-is** (la forma più piccola non toglie niente).

## 1. Architettura

### Due forme prima di una (design-twice)

Il piano aggiunge un modulo con una superficie pubblica (la libreria e `veloce`), quindi si fa.

- **Forma A (piano):** al caricamento il C++ calcola con un suo codice tutte le regole che non dipendono dai dati
  (letture in volo, un effetto per registro, collegamenti, porte di arrivo, effetti dopo VCPL); poi ogni Vcycle gira
  veloce e controlla solo le regole sui dati.
- **Forma B (seconda forma):**
  ```
  int  motore_carica(const char* fnxm);           // solo formato e limiti
  int  motore_vcycle(void* m);                     // Vcycle 0: modo controllato; dopo: veloce
  int  motore_stato(void* m, uint16_t* buf);       // stato per nome in un colpo
  int  motore_errore(void* m, ErroreC* e);          // codice, Vcycle, ciclo, emissione, campi
  // modo controllato = lo stesso algoritmo del Python (tabelle "in volo", collegamenti, arrivi, caselle)
  ```
  Le regole statiche si controllano *eseguendo* il Vcycle 0 come il Python; siccome non dipendono dai dati, se il
  Vcycle 0 passa, passano per tutti i Vcycle (ogni emissione si ripete uguale, ISA §2 punto 2; le tabelle "in volo"
  ripartono vuote a ogni Vcycle: `modello_rif.py:325-331`). Dopo, il modo veloce non tiene le tabelle.
- **Confronto sulla profondità:** B nasconde la stessa politica dietro la stessa interfaccia, ma con **un solo**
  algoritmo di controllo (non due: analizzatore + esecuzione) e con gli errori allo stesso punto e nello stesso ordine
  del Python *per costruzione* (rilievo 1). A ha un secondo codice da tenere allineato all'ordine dei controlli del
  Python. **Scelta: B** (*deciso da Claude, da rivedere*). Costo di B: il Vcycle 0 è più lento (una volta per corsa).

**Bandiere rosse sulla forma scelta:**
- (8) lista sincronizzata a mano: numeri delle operazioni fra `esporta.py` e `motore.cpp` → rilievo 8.
- (2) informazione duplicata: il testo degli errori vive nel Python e andrebbe rifatto nel C++ → il C++ dà codice e
  campi, `veloce.py` scrive il testo; la prova di equivalenza (rilievo 6) confronta il testo intero, così la
  differenza fa fallire le prove.
- (5) proprietà divisa: `Programma` è un oggetto Python che le prove cambiano dopo la creazione
  (`test_modello.py:322`) → esportare alla creazione della `Macchina`, non del `Programma` (rilievo 2).
- (1), (3), (4), (6), (7): nessuna (la libreria espone solo funzioni C; il sorgente non è importabile da altro).

### Rilievi di architettura (più gravi prima)

**R1 [MEDIO] (confidence 9/10) `MODELLO-CPP.md:37-38` — controlli statici al caricamento cambiano quale errore esce e
quando.** Testo: "il C++ le controlla una volta al caricamento con un suo codice" e, a riga 48-49, "stessi errori con lo
stesso testo". Il Python invece si ferma alla **prima** regola violata nell'ordine di esecuzione, mescolando regole
statiche e sui dati, e solo dentro `vcycle()` (con il prefisso "Vcycle k:"). Prova (`/tmp/per1/scorc/ordine.py`), stesso
programma (`LLD r1, r2, #0` al ciclo 0, `ADD r3, r1, r1` al ciclo 1, `r2` = ingresso):
```
ingresso 5 -> Vcycle 0: core (0, 0) ciclo 1 ADD r3, r1, r1: legge r1 del core (0, 0) al ciclo 1 con una scrittura in volo (visibile dal ciclo 3)
ingresso 100 -> Vcycle 0: core (0, 0) ciclo 0 LLD r1, r2, #0: indirizzo 100 fuori dalla memoria locale (64 parole)
```
Un controllo statico al caricamento dà sempre il primo errore, e prima di `vcycle()`: con l'ingresso 100 il testo è
diverso. Anche dentro una sola istruzione l'ordine è misto (`LLD`: lettura di `a` statica, indirizzo e finestra sui
dati, poi un effetto per registro statico: `modello_rif.py:420-429`).
**Correzione:** forma B (Vcycle 0 controllato con lo stesso ordine dei controlli del Python); in alternativa,
l'errore statico trovato al caricamento si tiene da parte e si dà quando il Vcycle 0 arriva a quella emissione, con
l'emissione fatta col percorso lento.

**R3 [MEDIO] (confidence 10/10) `MODELLO-CPP.md:39-41` — l'ordine dentro il ciclo non è scritto.** "Applicare le
scritture di un ciclo alla fine di quel ciclo" è giusto solo se tutti i core leggono il ciclo t prima che un invio del
ciclo t tocchi un altro core. Il ciclo più veloce da scrivere in C++ (un core dopo l'altro, o l'invio applicato subito)
rompe la regola "al ciclo di emissione nessun core vede l'invio" (ISA §2 punto 5), che il compilatore usa davvero
(COMPILATORE C3: "il `SEND` che aggiorna una copia è emesso non prima dell'ultima lettura della copia ... la lettura
dello stesso ciclo vede ancora il valore vecchio"). Prova (`/tmp/per1/scorc/fuzz2.py`, variante con l'invio scritto
subito nel core di arrivo):
```
programmi 20000 senza errore 3100 con errore 16900 diversi 20
DIFF seed 99 ok ok ... (stato finale diverso, nessun errore: sbagliato in silenzio)
```
La prova esistente `prova_send_al_ciclo_di_emissione` prende questo guasto (`26 passate [('prova_send_al_ciclo_di_emissione', 'AssertionError()')]`),
ma solo perché il core che manda (0) viene prima di quello che riceve (1); con i core in ordine inverso non lo
prenderebbe. **Correzione:** scrivere nel piano "ciclo per ciclo, tutti i core; le scritture locali si possono applicare
subito (un core emette una istruzione per ciclo), gli invii verso altri core in un buffer applicato a fine ciclo"; due
guasti C++ in più: "invio applicato subito" e "core visitati in ordine inverso"; una prova con l'invio dal core più
alto al più basso.

**R7 [MEDIO] (confidence 8/10) `MODELLO-CPP.md:29-31` — come si costruisce `libmotore.so` non è scritto.** Se
`veloce.py` carica una libreria vecchia dopo un cambio di `motore.cpp`, tutte le prove passano sul codice vecchio, in
silenzio. **Correzione:** `veloce.py` compila (g++ `-O2 -fPIC -shared`) in una cartella non tracciata quando la libreria
manca o il sorgente è cambiato (sha256 del sorgente scritto nella libreria e controllato al caricamento); la libreria non
entra in git; `corri` si costruisce allo stesso modo.

**R12 [BASSO] (confidence 6/10, verificare) — nessuna build con sanitizer.** Un indice fuori misura in C++ legge
memoria accanto senza errore (in Python sarebbe `IndexError`), contro la regola "mai un risultato sbagliato in
silenzio". Con i guasti C++ messi apposta (punto 2 del piano) un guasto può passare per caso. **Correzione:** le prove
del punto 1-3 girano anche con `-fsanitize=address,undefined` (gcc 13 li ha); `motore_carica` controlla limiti e
dimensioni del `.fnxm` anche se viene da `esporta.py`.

**Sicurezza:** nessun rischio concreto (nessun dato esce, nessun segreto, nessuna rete).

**Guasto realistico per ogni percorso nuovo:** in "Failure modes" sotto.

Dispositions: R1 accettato (forma B) *deciso da Claude, da rivedere*; R3 accettato; R7 accettato; R12 accettato. Tutti D-auto (sotto, registro delle decisioni).

## 2. Qualità del codice (sul piano)

**R2 [MEDIO] (confidence 10/10) `MODELLO-CPP.md:31-33` — "le prove esistenti girano su tutti e due cambiando solo il
modulo" è falso.** `test_modello.py` usa l'interno del modello Python:
```
322:    p.core[(0, 0)]['init'].append((2, 1))
324:    m.V[(0, 0)][2] = 1
326:    assert m.V[(1, 0)][1] == 5
414:    m.C[(0, 0)][1] = 1
420:    m.C[(1, 0)][1] = 1
422:    assert m.C[(1, 0)][1] == 0 and m.vcycle()['uscite']['c'] == 0
644:    assert m.V[(1, 0)][1] == 0xABCD
```
Le funzioni C del piano non scrivono un registro e non leggono né scrivono il riporto. **Correzione:** funzioni C
`leggi/scrivi registro e riporto` e in `veloce.Macchina` due viste `V` e `C` con `__getitem__`/`__setitem__` per core;
esportazione al momento di `Macchina(prog)` (non di `Programma`), così il cambio della riga 322 conta come nel Python.
In alternativa (peggiore) cambiare quelle 7 righe e scriverlo.

**R8 [BASSO] (confidence 8/10) `MODELLO-CPP.md:25-27` — formato `.fnxm` senza versione e lista delle operazioni tenuta a
mano in due posti** (`esporta.py` e `motore.cpp`). **Correzione:** intestazione con nome del formato, versione e la lista
dei nomi delle operazioni nell'ordine dei codici; il C++ la confronta con la sua e si ferma se è diversa.

**R9 [BASSO] (confidence 9/10) `MODELLO-CPP.md:42` — le caselle di `XSEND` sono messe fra le regole sui dati, ma sono
statiche** (`#slot` è una costante, ISA §7; `modello_rif.py:465-473` non legge dati per la casella). Innocuo; con la
forma B non serve distinguere.

**R10 [BASSO] (confidence 7/10) `MODELLO-CPP.md:42` — finestra `LLD`/`LST` per indirizzo.** Una tabella per indirizzo
(Rocket piccolo: 32 core × W = 16.384, MISURATO in `/tmp/per1/vel/piccolo.txt`) da azzerare a ogni Vcycle costa. Siccome
un core emette al più una istruzione per ciclo, in volo ci sono al più L − 1 `LST` per core: un anello delle ultime
L − 1 `LST` (ciclo, indirizzo) per core basta e dà lo stesso esito del Python, che guarda solo l'ultima `LST`
dell'indirizzo (`modello_rif.py:424-428`). Va provato con un guasto (finestra di una `LST` vecchia ignorata).

**R11 [BASSO] (confidence 8/10) — PicoRV32 non è nel piano.** PROGETTO T4 (`PROGETTO-fase2.md:151-156`) chiede che il
modello C++ riceva gli ingressi del ciclo dopo da una funzione del banco (PicoRV32, banco reattivo) e T6 lo mette fra i
chip delle prove. Con il piano passa da `veloce` (un Vcycle per chiamata), va bene, ma va scritto e messo nelle prove
(punto 4: PicoRV32 con il suo banco, cicli uguali al Python).

Gestione degli errori e casi limite: oltre a R1/R2, `rotta` ("va ricreata") e il prefisso "Vcycle k:" vanno rifatti in
`veloce` (le prove `prova_macchina_ferma_dopo_errore` e `prova_ingressi_e_nomi` lo vogliono); un `Ctrl-C` durante una
chiamata C lunga arriva solo al ritorno (normale con `ctypes`), da scrivere.

Riuso (rubrica del codice in comune): il caricamento Python è riusato, giusto; nessuna estrazione nuova proposta.

Dispositions: R2, R8, R9, R10, R11 accettati (*deciso da Claude, da rivedere*).

## 3. Prove

Framework: nessuna sezione "Testing" in CLAUDE.md; le prove sono script Python `test/test_*.py` lanciati a mano
(rilevato: `RUNTIME:python` non c'è, nessun pytest; `test_modello.py` esce con 1 al primo errore).

### Diagramma dei percorsi (piano + codice esistente)

```
CODE PATHS                                                   USER FLOWS (chi usa il modello)
[+] modello/esporta.py  Programma -> .fnxm                   [+] prove T3-bis / compilatore
  ├── [GAP] intestazione, versione, lista operazioni (R8)      ├── [★★★ TESTED] 27 prove su veloce (piano p.1) — servono R2
  └── [GAP] ordine delle emissioni = ordine dei core JSON      └── [GAP] circuiti a caso e fase 1 su veloce (piano p.3)
[+] motore.cpp carica                                         [+] corse lunghe (corri)
  ├── [GAP] limiti del .fnxm (R12)                             ├── [GAP] 24.000 cicli confrontati a OGNI ciclo (R5)
  └── [GAP] libreria vecchia (R7)                              └── [GAP] fotografia al ciclo N-1024 per T10
[+] motore.cpp vcycle                                         [+] PicoRV32 con banco reattivo
  ├── Vcycle 0 controllato (forma B)                           └── [GAP] nessuna prova nel piano (R11)
  │   ├── [★★★ TESTED] letture in volo, doppio effetto,       [+] errori visibili
  │   │    collegamenti, arrivi, VCPL — test_modello            ├── [★★ TESTED] testo per sottostringa (27 prove)
  │   └── [GAP] ordine misto statico/dati (R1)                 └── [GAP] testo intero e ordine su programmi con errori (R6)
  ├── modo veloce
  │   ├── [★★★ TESTED] semantica di ogni istruzione
  │   ├── [GAP] invio applicato a fine ciclo, core in ordine inverso (R3)
  │   └── [GAP] anello delle LST (R10)
  ├── regole sui dati: indirizzo >= W, LLD/LST, bit sopra w, copie [★★★ TESTED]
  └── fine Vcycle: stato per nome, caselle, scambio, copie [★★★ TESTED]
[+] veloce.py
  ├── [GAP] viste V e C, export alla Macchina (R2)
  ├── [GAP] stato in un colpo e hash definito (R4)
  └── [★★ TESTED] rotta / "va ricreata" (test_modello:502-507, 351-355)

COVERAGE (del piano scritto): 9/20 percorsi con prova (45%) | QUALITY: ★★★:7 ★★:2 | GAPS: 11
```
Legend: ★★★ comportamento + bordi + errori | ★★ caso buono | ★ fumo

### Prove da aggiungere al piano (con scheda di valore)

**R6 [MEDIO] (confidence 9/10) `MODELLO-CPP.md:53-56` — l'equivalenza sui programmi "veri" non tocca mai un errore.**
I programmi compilati sono tutti senza errore; il percorso degli errori resta coperto dalle sole 27 prove (che
confrontano una sottostringa). Un fuzzer di programmi grezzi lo copre: quello scritto per questa revisione
(`/tmp/per1/scorc/fuzz.py`, circa 90 righe: F 1-2, toro fino a 3 × 2, L 1-4, tutte le 26 operazioni, `NOP` 1-4, valori
iniziali a caso) produce l'85% di programmi con errore e il 15% senza (150.000 in 128 s) e ha trovato il guasto del
rilievo 3 in 20 programmi su 20.000. **Correzione:** aggiungere al punto 3: "programmi grezzi a caso, Python contro
`veloce`: stesso stato (V, C, M e stato per nome) a ogni Vcycle o stesso testo d'errore intero". Copertura misurata del
fuzzer (30.000 semi): `XSEND` compare in 6 programmi senza errore soltanto (la casella va scritta una volta per FPGA):
va aggiunto un generatore che scrive ogni casella una volta.

**R4 [MEDIO] (confidence 9/10) `MODELLO-CPP.md:30-35,57-61` — stato per Vcycle e hash: costo e definizione.** Misurato
(`/tmp/per1/ct/t.py`, Rocket piccolo: 876 parole di registri, 12.908 di memorie, 1 di uscita):
```
13.785 letture ctypes: 5.27 ms -> al più 190 Vcycle/s solo per leggere lo stato per nome
hash FNV byte per byte di tutto V/C/M (32 core x 20.480 parole): 1.39 ms per Vcycle -> al più 718/s
hash dello stato per nome (13.785 parole): 0.029 ms
```
Con una lettura per parola `veloce` non passa i 190 Vcycle/s; un hash di tutta la macchina limita `corri` a circa 718
Vcycle/s, sotto l'obiettivo di 2.000. E "hash dello stato" non è definito, mentre il punto 4 lo confronta col Python,
che non ha un hash. **Correzione:** una funzione C che copia lo stato per nome (ordine fisso: registri, uscite, memorie
in ordine di nome, parola 0 bassa) in un buffer; l'hash è sha256 (o FNV-64) di quel buffer, rifatto in Python con
`hashlib` dallo stato del modello Python e da quello dell'interprete; la velocità del punto 5 si misura con `corri` e
con l'hash per ciclo acceso (scritto nel numero).

**R5 [MEDIO] (confidence 9/10) `MODELLO-CPP.md:58-59` — confronto a campione contro una decisione approvata.**
PROGETTO T5 (`PROGETTO-fase2.md:159-160`): "Lo stato del modello si confronta **a ogni ciclo RTL** con l'interprete
FNX-IR, su **tutti** i bit". Il piano fa "stato completo ogni 1.000 cicli". Costo del confronto completo, MISURATO:
l'interprete della fase 1 fa 1.345 cicli/s sul Rocket piccolo (con `stato()`), cioè circa 18 s per 24.000 cicli.
**Correzione:** `corri` scrive l'hash dello stato per nome a ogni ciclo; uno script calcola lo stesso hash
dall'interprete a ogni ciclo e confronta tutti i 24.000; al primo ciclo diverso, fotografia completa da `corri` per
il nome sbagliato. Le fotografie ogni 1.000 cicli restano come prova in più.

### Value card delle prove proposte

- Value: protects=invii applicati dopo tutti i core del ciclo; fails_when=invio scritto subito o core in ordine inverso; why_new=prova_send... prende solo l'ordine 0→1; seam=none; no_claim=altri ordini dentro il ciclo
- Value: protects=stesso stato o stesso testo d'errore su programmi grezzi; fails_when=controllo saltato, ordine dei controlli diverso, testo diverso; why_new=i programmi compilati non hanno errori; seam=none; no_claim=programmi oltre 6 core e 16 registri
- Value: protects=hash per ciclo uguale all'interprete per 24.000 cicli; fails_when=divergenza anche di un ciclo; why_new=il piano confronta ogni 1.000; seam=none; no_claim=bit non stretti contro Verilator (T5)
- Value: protects=errore alla stessa emissione del Python quando statico e dati si mescolano; fails_when=controllo statico anticipato al caricamento; why_new=nessuna prova mescola i due; seam=none; no_claim=none beyond protects
- Value: protects=V e C leggibili e scrivibili da veloce; fails_when=viste mancanti o export al Programma; why_new=le righe 322-644 lo usano; seam=none; no_claim=none beyond protects
- Value: protects=libreria uguale al sorgente; fails_when=.so vecchia caricata; why_new=nessuna; seam=none; no_claim=flag di compilazione diversi
- Value: protects=finestra LST con anello di L-1; fails_when=LST vecchia dimenticata; why_new=struttura nuova del C++; seam=none; no_claim=none beyond protects
- Value: protects=PicoRV32 con banco reattivo uguale al Python; fails_when=ingressi del banco persi fra Vcycle; why_new=il piano non lo nomina; seam=none; no_claim=velocità su motore vero

**Regressione (regola di ferro):** il comportamento da tenere è quello del modello Python (riferimento), già scritto
nelle 27 prove e nei 67 guasti; il piano lo tiene (punto 1: le 27 prove su tutti e due). Nessuna prova diventa inutile.

Test Plan Artifact: scritto in `~/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-*.md`
(fuori dal repo, posto della skill).

Dispositions: R4, R5, R6 accettati (*deciso da Claude, da rivedere*).

## 4. Prestazioni

- **Obiettivo 2.000 Vcycle/s (piccolo) raggiungibile:** 17.084 emissioni non `NOP` per Vcycle (MISURATO) →
  34 M istruzioni/s, alla portata di un ciclo C++ semplice; il limite vero sono lo stato per ciclo e l'hash (R4).
- Lo stato per nome è di 13.785 parole per Vcycle sul piccolo: copiarlo costa microsecondi, rileggerlo parola per
  parola da Python millisecondi (R4).
- Memoria: 32 core × (2 × 2.048 + 16.384) parole da 16 bit ≈ 1,3 MB per il piccolo; per 64 core del Rocket a 64 core
  non misurato (STIMATO poche decine di MB): nessun rischio per i 15 GB.
- Finestre `LST` (R10). Nessuna query, nessuna cache da aggiungere.

Rilievi: R4 (sopra), R10 (sopra). Nessun altro.

## Numeri e voce C

**R13 [MEDIO] (confidence 9/10) `MODELLO-CPP.md:72-74` — base della stima sbagliata.** "C5 (circa 250 righe con prove
...) 152 min": MISURATO `git diff --numstat 8c2df36 c992995 -- lab/rtl-fpga/fase2/compilatore` = **513 righe inserite**
(lut.py 198, test_compila.py 240, test_guasti_compila.py 36, test_compila_fase1.py 14, mgen.py 12, compila.py 13).
Ritmo di C5: 513 righe in 152 min, circa 3,4 righe/min con le revisioni. Il lavoro di T4 (STIMATO dai nomi del piano:
motore.cpp circa 600, esporta.py + veloce.py + corri circa 300, prove e guasti C++ circa 250, fuzzer circa 90) è circa
1.100-1.300 righe → circa 5,5-6,5 h allo stesso ritmo, più un linguaggio nuovo per il progetto. PROGETTO-fase2 (riga
225) dava 6 h. **Correzione:** stima 6 h, fascia 3-12 h, base corretta (513 righe).

**R14 [BASSO] (confidence 8/10) `MODELLO-CPP.md:12-14,64-69` — testo della voce C.** (a) La soglia scritta in
COMPILATORE §5 (riga 399) è "più del 30% sopra **547** × L" (il cammino di M-GEN); il piano la applica al cammino di
oggi (1.162 = 83 × 14): è ragionevole ma è una lettura nuova, da scrivere come tale. (b) "la catena lo mette dopo il
resto" non è nella fonte (COMPILATORE §5 è una lista di alternative senza ordine rispetto a T4-T10). (c) A favore della
decisione, da aggiungere: 1,318 contro 1,30 è dentro la sensibilità del calendario a lista ai dettagli, "circa 15% a
k = 32" (COMPILATORE riga 66, MISURATO). **La decisione di rimandare regge:** il guadagno è al più il 24,1% del VCPL
del piccolo (369/1.531, il cammino × L è un minimo per ogni calendario), il grande non passa la soglia (1,118), T4 non
dipende dal VCPL, e i conti di T8 sono programmi che si rifanno in secondi.

Dispositions: R13 accettato; R14 accettato (solo testo). *Deciso da Claude, da rivedere.*

## Revisore esterno (Outside Voice)

```
CODEX_MODE: not_installed  (command -v codex vuoto; codex_reviews non spento: "unset")
```
Ripiego della skill (sotto-agente "Plan" con timer di 5 minuti): **non disponibile** — questo agente non ha lo
strumento Agent né TaskStop già caricato. Esito: `Outside voice unavailable: Codex non installato e sotto-agente Plan
non offerto in questo agente. Fix: lanciare un'altra istanza di Claude come revisore dal thread che ha chiesto la
revisione. (OUTSIDE_VOICE_UNAVAILABLE)`. Nessun giudizio "pulito" viene dato per conto del revisore. **Per la regola
del progetto (CLAUDE.md, sezione gstack) il revisore esterno nuovo va lanciato da chi ha chiesto questa revisione**,
con solo il piano, i file di contesto e la domanda.

## Decisioni finali

**TODOS.md:** il file non esiste; nessuna voce proposta (le correzioni entrano nel piano stesso).

## Registro delle decisioni (tutte *deciso da Claude, da rivedere*: sessione senza persona davanti)

Per brevità ogni decisione ha lo stesso formato: opzioni A) correggere il piano come detto nel rilievo; B) lasciare il
piano com'è. Raccomandazione A per tutte, scelta A.

| ID | Rilievo | Voto | Valore di oggi | Scelta (A) |
|---|---|---|---|---|
| D1 struttura | cancello B | - | analizzatore statico separato | forma B, Vcycle 0 controllato |
| R1 | errori statici al caricamento | MEDIO | testo e punto diversi dal Python | forma B o errore rimandato alla sua emissione |
| R2 | prove usano V, C, p.core | MEDIO | "cambiando solo il modulo" | viste V/C, export alla Macchina |
| R3 | ordine dentro il ciclo | MEDIO | non scritto | scritto + 2 guasti + prova inversa |
| R4 | stato e hash | MEDIO | lettura per parola, hash non definito | buffer unico, hash dello stato per nome rifatto in Python |
| R5 | confronto a campione | MEDIO | ogni 1.000 cicli | a ogni ciclo con hash, fotografie in più |
| R6 | fuzzer di programmi grezzi | MEDIO | assente | aggiunto al punto 3 |
| R7 | costruzione della libreria | MEDIO | non scritta | ricompila se il sorgente cambia, sha nella libreria |
| R8 | formato e lista operazioni | BASSO | senza versione | intestazione controllata |
| R9 | XSEND statiche | BASSO | messe fra i dati | correggere il testo |
| R10 | finestre LST | BASSO | tabella per indirizzo | anello di L − 1 per core + guasto |
| R11 | PicoRV32 | BASSO | non nominato | scritto + prova |
| R12 | sanitizer | BASSO | nessuno | build delle prove con ASan/UBSan |
| R13 | stima | MEDIO | 4 h, base 250 righe | 6 h, fascia 3-12, base 513 righe |
| R14 | testo voce C | BASSO | soglia e "dopo il resto" | scritti come lettura nuova; decisione tenuta |

State di tutte: approvate (auto), da rivedere da Mirko. Accepted scope: solo modifiche al testo del piano; nessun
codice scritto.

Approval readiness: PASS (D1, R1-R14: auto-decisioni autorizzate dalla regola del progetto per i passi già concordati).

## Required outputs

### NOT in scope
- Voce C (calendario con priorità alla rete): rimandata dopo T4-T10 (sezione 4 del piano), decisione tenuta.
- Confronto completo contro Verilator: è T5, il passo dopo.
- Programma degli scambi fra FPGA (T7): il modello dà solo `XSEND` e la consegna.
- Velocità di PicoRV32 sul motore vero: fuori dal primo numero (PROGETTO T4).
- Ottimizzazioni oltre l'obiettivo di 100 volte (voce C della catena del piano, solo se serve).

### What already exists
- `motore/modello_rif.py` (riferimento: caricamento, controlli, semantica) — riusato per il caricamento, rifatto in C++
  per l'esecuzione (deliberato: velocità).
- `motore/isa.py` (decodifica) — riusato da `esporta.py`.
- `motore/test/test_modello.py`, `test_guasti.py` — riusati (R2 per farli girare su `veloce`).
- `compilatore/test/test_compila.py` (`confronta`, righe 30-49) e `test_compila_fase1.py` — riusati per il punto 3
  (oggi chiamano `modello_rif` direttamente: serve un interruttore del modulo).
- `fase1/fnxir/interprete.py` — riferimento dei 24.000 cicli (1.345 cicli/s, abbastanza per ogni ciclo).
- `/usr/bin/valgrind` 3.22 (callgrind) per la voce C della catena del piano.

### Diagramma del flusso

```
  NOME.fnxp.json + .bin
          │  modello_rif.Programma.da_file  (controlli del documento, isa.py)
          ▼
     Programma (Python) ──► veloce.Macchina(prog)
                                │ esporta.py: .fnxm (intestazione, versione, operazioni, emissioni per ciclo
                                │             nell'ordine dei core del JSON, mappe)
                                ▼
                   libmotore.so (ricompilata se il sorgente cambia)
                                │
         ┌──────────────────────┴─────────────────────────┐
         ▼                                                │
  Vcycle 0: modo controllato                              │  host fra due Vcycle:
  per ciclo c = 0..VCPL:                                   │   consegna XSEND (C=0)
    applica effetti visibili da c                         │   poi ingressi (C=0)
    per ogni core in ordine: emetti, leggi, controlla     │
    invii -> buffer, applicati a fine ciclo               │
         │ ok                                             │
         ▼                                                │
  Vcycle >= 1: modo veloce (stesso ordine, senza tabelle  │
  "in volo"; regole sui dati sempre)                      │
         │                                                │
         ▼                                                │
  fine Vcycle: stato per nome -> buffer -> hash ──────────┘
         │                         │
   veloce: dict come modello_rif   corri: hash per ciclo, fotografie
```

### Failure modes

| Percorso nuovo | Guasto realistico | Prova | Gestione | Visibile? |
|---|---|---|---|---|
| esportazione | `.fnxm` di una versione vecchia | R8 | errore al caricamento | sì |
| libreria | `.so` vecchia dopo un cambio | R7 | ricompila / errore sul sha | sì |
| ciclo veloce | invio applicato prima che tutti i core leggano | R3 (fuzzer + guasti) | nessuna a runtime | **no, silenzioso** — coperto solo dalle prove: con R3 e R6 accettati non è un buco critico |
| Vcycle 0 controllato | errore diverso dal Python | R1, R6 | prove sul testo intero | sì |
| finestra LST | `LST` vecchia dimenticata | R10 (guasto) | errore sul dato | sì se provato |
| indice fuori misura in C++ | UB, valore sbagliato | R12 (sanitizer) | controlli al caricamento | silenzioso senza R12 |
| corse lunghe | divergenza fra due campioni | R5 | hash a ogni ciclo | sì con R5 |
| stato per nome | bit sopra la larghezza | test_modello (esistente) | errore | sì |

Critical gaps (senza prova, senza gestione e silenziosi) **nel piano com'è scritto: 1** (invio applicato
subito, R3: il piano non lo esclude e la prova esistente lo prende solo con un ordine dei core). Con R3 accettato: 0.

### Parallelizzazione
Sequential implementation, no parallelization opportunity (un modulo principale: `modello/`; le prove dipendono dalla
libreria).

## Implementation Tasks

- [ ] **T1 (P1, umano ~1h / CC ~10min)** — piano — scrivere forma B (Vcycle 0 controllato) e l'ordine "ciclo per ciclo, invii a fine ciclo" — Surfaced by: Architettura R1, R3 — Files: `docs/rtl-fpga/fase2/MODELLO-CPP.md` — Verify: rilettura del revisore esterno
- [ ] **T2 (P1, ~2h / ~15min)** — veloce — viste `V`/`C`, export alla `Macchina`, funzioni C relative — R2 — Files: `modello/veloce.py`, `modello/motore.cpp` — Verify: `test_modello.py` con `MOD = veloce`, 27 passate
- [ ] **T3 (P1, ~3h / ~15min)** — prove — fuzzer di programmi grezzi Python contro veloce, testo d'errore intero — R6 — Files: `modello/test/test_equivalenza.py` — Verify: 0 differenze su 100.000 programmi; il guasto "invio subito" preso
- [ ] **T4 (P1, ~2h / ~15min)** — stato e hash — buffer unico, hash definito, rifatto in Python — R4 — Files: `motore.cpp`, `veloce.py`, `corri` — Verify: hash Python = hash C++ su 300 Vcycle del Rocket piccolo
- [ ] **T5 (P1, ~2h / ~10min)** — corse lunghe — confronto a ogni ciclo per 24.000 cicli — R5 — Files: script della prova Rocket — Verify: 24.000 hash uguali all'interprete
- [ ] **T6 (P2, ~1h / ~5min)** — build — ricompila se il sorgente cambia, sha nella libreria, build con sanitizer per le prove — R7, R12 — Files: `veloce.py` — Verify: cambio del sorgente → ricompilazione; prove con ASan pulite
- [ ] **T7 (P2, ~1h / ~5min)** — formato — intestazione `.fnxm` con versione e lista operazioni — R8 — Verify: guasto "operazioni in altro ordine" preso
- [ ] **T8 (P2, ~1h / ~5min)** — LST — anello di L − 1 per core + guasto — R10 — Verify: guasto preso
- [ ] **T9 (P2, ~30min / ~5min)** — PicoRV32 con banco su veloce — R11 — Verify: N cicli uguali al Python
- [ ] **T10 (P3, ~15min / ~3min)** — testo — stima 6 h (base 513 righe), XSEND statiche, voce C (soglia letta su 1.162, sensibilità 15%) — R9, R13, R14 — Files: `MODELLO-CPP.md`

(Rapporto umano/CC: prove ~50x, architettura ~5x; scritto come ipotesi.)

### Unresolved decisions
Nessuna decisione resta senza scelta in questa revisione (tutte auto, da rivedere). **Da chiedere a Mirco** (fuori da
questa revisione): (1) se attivare `cross_project_learnings` di gstack (cambia una impostazione della macchina: non
fatto); (2) revisore esterno: va lanciato dal thread che ha chiesto (qui non disponibile).

### Completion summary
- Step 0: Scope Challenge — scope accepted as-is (forma più piccola senza tagli)
- Reality rows: 9/9 applicable rows emitted (`PLAN_REALITY` sotto), 0 unverified premises
- Architecture Review: 4 issues found (R1, R3, R7, R12)
- Code Quality Review: 5 issues found (R2, R8, R9, R10, R11)
- Test Review: diagram produced, 11 gaps identified (rilievi R4, R5, R6)
- Performance Review: 2 issues found (R4, R10, già contati)
- Numeri e voce C (Scope Challenge): 2 (R13, R14)
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 1 critical gap flagged (nel piano com'è scritto; 0 con R3 accettato)
- Unresolved decisions: 0 in this review (2 voci da chiedere a Mirco, fuori dalla skill)
- Outside voice: codex not_installed, ripiego Plan non disponibile → unavailable (OUTSIDE_VOICE_UNAVAILABLE)
- Parallelization: 1 lane, 0 parallel / 1 sequential
- Lake Score: 15/15 (ogni scelta ha preso l'opzione completa)
- Learnings: scorciatoia "scritture a fine ciclo" verificata con una variante del modello Python (pattern riusabile)

## Rilievi soppressi (confidenza ≤ 4)
- Il `Ctrl-C` durante una chiamata C lunga non interrompe subito (normale per `ctypes`); nessun danno provato.

## Copia del piano revisionato (invariato, sha256 bc2d2c27...bd715, commit bcc3294)
Il testo è in `docs/rtl-fpga/fase2/MODELLO-CPP.md` al commit `bcc3294`; questo rapporto non lo ha cambiato
(`git status` pulito sul piano).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (not_installed); ripiego Plan non offerto | Independent 2nd opinion | 0 | unavailable | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | ISSUES OPEN | 14 issues (8 MEDI, 6 BASSI), 1 critical gap |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; ripiego nativo non disponibile in questo agente), nessun rilievo.
- **VERDICT:** nessuna revisione CLEAR; eng review required (correzioni R1-R14 nel piano, poi revisore esterno nuovo).

NO UNRESOLVED DECISIONS

## Revisore esterno (lanciato dal thread, istanza nuova, solo piano, file e domanda)
PULITO: 0 CRITICI, 0 ALTI, 1 MEDIO (le funzioni del C++ non bastavano per le prove che scrivono `V` e `C`: uguale a R2),
1 BASSO (errori controllati al caricamento con un altro testo: uguale a R1). Ha rifatto i numeri del piano (tutti veri)
e controllato la scorciatoia riga per riga su `modello_rif.py`.

## Correzioni al piano (dal thread)
Tutti i rilievi R1-R14 e i due del revisore esterno sono accettati e scritti in `MODELLO-CPP.md` con la loro sigla;
il piano corretto va a un revisore esterno nuovo.
