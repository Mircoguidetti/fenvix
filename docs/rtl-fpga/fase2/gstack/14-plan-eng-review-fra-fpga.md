# Revisione del piano FRA-FPGA (T7) — plan-eng-review

- **Skill:** gstack `plan-eng-review` 1.0.0 (gstack 1.111.7.0; aggiornamento a 1.112.0.0 offerto e ignorato come chiesto), letta per intero: SKILL.md, sections/preamble.md, sections/review-sections.md (1.788 righe), sections/checklist.md.
- **Target:** `docs/rtl-fpga/fase2/FRA-FPGA.md`, repo `/home/claude/fenvix`, ramo `claude/agenti`, commit `9120769` (albero pulito).
- **Modo:** senza persona davanti. A ogni punto di approvazione ho scelto la raccomandazione: **deciso da Claude, da rivedere**. Nessun file del repo cambiato, niente commit né push. Prove solo in `/tmp/per7/` con `ulimit -v 4000000`.
- **Codex:** non installato. **Revisore esterno: NON disponibile** (vedi "Voce esterna"): manca.

## Esito in breve

- **X1 (letture anticipate) è giusta.** Ho scritto un prototipo e l'ho confrontato con l'interprete della fase 1 su 1.500 circuiti a caso con memorie: 3.699 letture anticipate, nessuna differenza. 6 guasti messi apposta, tutti presi. Rocket piccolo (2.000 cicli) e grande (300 cicli) restano uguali dopo X1. Il valore iniziale 0, l'ordine delle scritture, la regola "fuori misura" e le catene sono giusti. Una sola cosa manca nel testo: cosa fare quando gli indirizzi hanno larghezze diverse (rilievo 2).
- **X4 (unione) è giusta rispetto a `modello_rif`.** Prototipo di X3 + X4 su 300 circuiti a caso, F = 2-4, divisione a caso, 1.078 registri scambiati: lo stato è uguale all'interprete a ogni ciclo. 3 guasti presi (init mancante, casella sbagliata, `XSEND` mancante). Serve una regola in più per gli ingressi che nessuna FPGA legge (rilievo 4).
- **I numeri "Verificato" in cima al piano non misurano quello che il piano costruisce (ALTO).** Il prototipo mette nel vertice della memoria il cono dell'indirizzo del ciclo k (A), non quello del ciclo dopo (A*), e non conta le operazioni che X1 aggiunge. Con la regola scritta nel piano (X1 e poi X2), a F = 8 la FPGA più carica ha 4.691 operazioni sul Rocket piccolo (il piano dice 2.458) e 12.915 sul grande (il piano dice 5.333). Sul Rocket a 64 core, il chip che conta per le 8 FPGA, questo limite non morde: il vertice più grande ha 39.525 operazioni, contro circa 207.000 per FPGA.
- **La stima regge per il codice** (5 h; i miei prototipi di X1 e dell'unione sono stati molto più veloci). Non coprono il tempo: le misure sul 64 core (0,5 h è poco) e il lavoro della catena sulle copie, che il rilievo 1 rende probabile.
- **Rilievi: 0 CRITICI, 1 ALTO, 2 MEDI, 4 BASSI.** Il piano non è da buttare: la base è giusta. Va corretta l'intestazione e vanno aggiunte alcune regole e prove.

## Rilievi

### 1. ALTO — I numeri "Verificato" (copie e FPGA più carica) sono di un modello diverso da X1 + X2
- **Dove:** FRA-FPGA.md righe 4-13 (tabella 2,5% … 26,8%; "5.333 operazioni contro 4.071"), righe 116-117 (rischio "troppe copie a F = 8 (26,8%)").
- **Cosa fa il prototipo:** `misura_copia_fpga.py:18` `if ops[x][0]=='memr': letti.add(('d',x)); continue` (il dato letto diventa una foglia gratis) e `:28` `rad=[...]+[ops[l][2][1] for l in lett[m]]` (il vertice della memoria prende il cono dell'**indirizzo A di questo ciclo**). Il piano invece (X1 riga 40, X2 righe 53-54) mette nel vertice di M "gli indirizzi `A*` delle sue letture anticipate", cioè i coni dei `next` dei registri dell'indirizzo. Senza A* il modello del prototipo non si può eseguire: il dato del ciclo k arriverebbe solo al ciclo k+1.
- **Prova (MISURATO, `/tmp/per7/x2_dopo_x1.py` e `x2_cse.py`, stessa configurazione KaHyPar, seme 1, ε 3%, alfa 1):** X1 applicato, poi X2 come scritto nel piano (i pozzi con una lettura di M si uniscono a M).

  | chip, F | piano (prototipo) FPGA più carica | X1+X2 del piano, FPGA più carica | operazioni totali nelle FPGA / originale | vertice più grande |
  |---|---|---|---|---|
  | piccolo, F = 4 | 3.610 | 4.928 (5.143 senza la condivisione del rilievo 3) | 1,30 | 4.428 |
  | piccolo, F = 8 | 2.458 | 4.691 (4.874) | 1,57 | 4.428 |
  | grande, F = 4 | 8.860 | 13.931 (16.345) | 1,38 | 12.847 |
  | grande, F = 8 | 5.333 | 12.915 (15.829) | 1,55 | 12.847 |

  Il prototipo del piano, rifatto oggi, dà ancora 3.610 e 2.458 (e a F = 8 3.397 copie: cambia fra le corse, come dice il piano). Il vertice del gruppo di memorie legate non si divide, quindi la FPGA più carica non scende sotto la sua grandezza. È lo stesso numero di PROGETTO-fase2 T2 ("4.266 … 12.051 … 39.646 operazioni"): il piano non lo porta fra i rischi del livello fra FPGA.
- **Rocket a 64 core (MISURATO, `/tmp/per7/coni64.py`):** dopo X1 le operazioni passano da 1.517.711 a 1.655.839 (+9,1%). Il cono più grande è di 39.525 operazioni, molto sotto 1/8 del totale: lì il limite non morde. La somma dei coni è 55,2 volte le operazioni (il piano scrive 16,3 e 27,5 per i chip piccoli). Quindi la percentuale di copie a 64 core resta da misurare: quella dei chip piccoli non la dice.
- **Correzione proposta:** riscrivere l'intestazione con i numeri di X1 + X2 (o dire che il prototipo misura un'altra cosa). Aggiungere fra i rischi il "vertice del gruppo di memorie" e un'alternativa che lo attacca davvero. Le voci B-E di oggi non lo riducono: alfa ed ε non toccano un vertice che non si divide, e i vertici più grossi lo peggiorano. Un esempio da provare (non l'ho verificato): copiare la memoria in ogni FPGA che la legge, con il cono delle scritture, così la lettura si fa sul posto senza A*. Prima di usare i numeri in T8, misurare X1 + X2 sul 64 core (prova 5 lo prevede già).

### 2. MEDIO — X1 non dice cosa fare quando gli indirizzi hanno larghezze diverse
- **Dove:** FRA-FPGA.md riga 43: `dato = mux(en_p & (ind_p == A*) & (A* < profondità), dato_p, dato)`.
- **Fatto:** FNX-IR non obbliga indirizzo di lettura e di scrittura ad avere la stessa larghezza (`fnx.py`, `op('memr')` e `scrivi()` controllano solo la larghezza del dato e dell'abilitazione). Invece `eq` vuole argomenti uguali (`fnx.py` `_controlla_larghezze`: `if w != 1 or ws[0] != ws[1]`). Chi scrive il codice deve quindi allargare o tagliare. Tagliare alla larghezza minore è sbagliato.
- **Prova:** nel mio prototipo il guasto `tronca` (confronto sulla larghezza minore) dà **91 circuiti diversi su 1.500**. L'estensione con zeri fino a max(larghezze, bit della profondità) ne dà 0. Sui Rocket le coppie lettura/scrittura con larghezze diverse sono **0** (piccolo e grande, `rocket_x1.py`): la prova 3 non lo vedrebbe.
- **Correzione:** scrivere nel piano "estensione con zeri alla larghezza più grande, compresa quella della profondità". Aggiungere il guasto "confronto troncato" alla lista 4. Il generatore della prova 1 deve variare le larghezze degli indirizzi e usare profondità che non sono potenze di 2: il guasto "senza fuori misura" esce in 25 circuiti su 1.500 solo grazie a queste profondità.

### 3. MEDIO — Il cono A* si copia una volta per ogni lettura: condividerlo costa meno, misurato
- **Dove:** FRA-FPGA.md riga 40: "`A*` è il cono dell'indirizzo copiato".
- **Prova (MISURATO):** con una copia per lettura le operazioni dopo X1 sono 14.021 (piccolo) e 38.635 (grande). Con una sola tabella di copia per tutte le letture sono 13.545 e 35.532 (−3,4% e −8,0%). Il vertice più grande scende da 4.827 a 4.428 e da 15.829 a 12.847, e la FPGA più carica a F = 8 sul grande da 15.829 a 12.915. La correttezza resta: 500 circuiti a caso, 0 differenze (`prova_cse.py`).
- **Correzione:** scrivere che la copia dei coni A* è condivisa fra le letture (stessa tabella "valore → copia").

### 4. BASSO — Un ingresso del chip che nessuna FPGA legge resta senza posto
- **Dove:** FRA-FPGA.md riga 68: "Ogni ingresso del chip va a tutte le FPGA che lo leggono."
- **Prova:** nel prototipo dell'unione, senza una regola apposta, `modello_rif` si ferma con "ingresso sconosciuto i0" in 17 circuiti su 60. Con F = 1 il compilatore lo mette comunque nel core c0 (`calendario.py:158`, "ingresso che nessuno legge: un posto comunque (ISA §6)"); con la regola "a FPGA 0" i fermi sono 0 su 300.
- **Correzione:** in X4, un ingresso che nessuno legge va nella FPGA 0.

### 5. BASSO — Il guasto "copia senza init" si vede solo con registri che partono da un valore diverso da 0, e i Rocket non ne hanno
- **Dove:** FRA-FPGA.md righe 77-79 (init) e riga 106 (guasto "copia senza `init`").
- **Prova:** `awk` sui FNX: Rocket piccolo 0 registri su 719 con valore iniziale diverso da 0, grande 0 su 1.917. Nel prototipo, con circuiti a caso e divisione a caso, togliere l'init dà **74 circuiti diversi su 120**.
- **Correzione:** la prova 2 usi anche circuiti a caso con valori iniziali diversi da 0 e una divisione a caso dei pozzi, non solo i 35 casi della fase 1 (che hanno pochi pozzi).

### 6. BASSO — Prova 5: il 64 core a F = 1 e F = 2 quasi certamente non sta con k ≤ 256, e 0,5 h per le misure è poco
- **Calcolo (STIMATO, da numeri misurati):** sul Rocket grande le istruzioni sono 50.020 per 32.565 operazioni, cioè 1,536 istruzioni per operazione (COMPILATORE.md, "C5 fatto"). Al 64 core sono 1.517.711 × 1,536 ≈ 2,33 milioni, circa 1,99 milioni dopo il −14,7% della LUT. A F = 1 fanno 7.800 per core a k = 256, più di P = 4.096: `compila` li scarta subito (`compila.py:156`). A F = 2, con il +9,1% di X1 e le copie, sono più di 4.096 per core: anche questo è probabilmente fuori. Solo X1 sul 64 core ha preso 91 s e 2,7 GB di picco nel mio prototipo (MISURATO). Le compilazioni per FPGA (circa 6 volte il Rocket grande, che ci mette circa 26 s per ogni k) non le ho misurate.
- **Correzione:** nella prova 5 scrivere che per il 64 core contano F = 4 e 8 e che F = 1 e 2 si aspettano "non sta". Portare le misure a 1-2 h nella stima.

### 7. BASSO — X4 non dice quanta memoria locale (W) ha il programma unito
- **Dove:** FRA-FPGA.md righe 81-86 (dice NX, NY, VCPL, ma non W).
- **Fatto:** `compila.py:71-74` (`parole_per_core`) sceglie W per ogni FPGA in base alla memoria più grande di quella FPGA, quindi 16.384 o 32.768 parole a seconda della FPGA. Il programma ha un solo W (`modello_rif.py:65`).
- **Correzione:** "W = il più grande". Nel prototipo ho fatto così e funziona.

## Cosa ho verificato e come (prove eseguite)

| Domanda | Prova | Risultato |
|---|---|---|
| X1 giusta? | `/tmp/per7/anticipa.py` + `prova_anticipa.py`: 1.500 circuiti a caso (1-3 ingressi, 2-6 registri con init 0-3, 1-3 memorie con profondità 1-16 anche non potenze di 2, 0-3 scritture per memoria, letture in catena, letture con ingresso nell'indirizzo), 40 cicli, confronto con l'interprete di registri, memorie e uscite, e D = lettura originale | 0 differenze; 5.691 letture, di cui 1.992 non anticipabili, 1.336 in catena, 3.498 con indirizzo che può uscire; 1.467 memorie con più scritture |
| I guasti di X1 si vedono? | stessi 1.500 circuiti | init 1: 1.279 diversi; scritture in ordine inverso: 107; senza "fuori misura": 25; registro invece del suo `next`: 239; catena non sostituita: 34; confronto troncato: 91 |
| X1 su chip veri | `rocket_x1.py` | piccolo: 12.477 → 14.021 operazioni, 43 letture anticipate, 2.000 cicli uguali (246 nomi di stato cambiano dopo il reset); grande: 32.565 → 38.635, 95 letture, 300 cicli uguali |
| X4 giusta rispetto a `modello_rif`? | `/tmp/per7/unione.py`: X1, pozzi divisi a caso fra F = 2-4, ogni FPGA un FNX suo con `x:NOME`, compilata da `compila.compila` (k = 1, 2, 4; L = 1, 2, 3, 14), `XSEND` in coda, unione con padrone, copie, `scambi`, `init` sulle destinazioni, W massimo, VCPL massimo | 300 circuiti, 1.078 registri esportati, 30 cicli ciascuno: 0 differenze, 0 fermi del modello |
| I guasti di X4 si vedono? | stesso prototipo, 120 circuiti | senza init: 74 diversi; casella sbagliata: 89 fermati dal modello ("già scritto dall'host"); `XSEND` mancante: 114 fermati ("caselle non scritte") |
| Numeri dell'intestazione | `misura_copia_fpga.py` rifatto, poi `x2_dopo_x1.py`/`x2_cse.py` | rilievo 1 |
| 64 core | `coni64.py` | 1.517.711 → 1.655.839 operazioni dopo X1, 80.576 pozzi, somma dei coni 55,2 volte le operazioni, cono più grande 39.525, picco 2,7 GB |

Limiti delle mie prove: X3 l'ho simulato con un'uscita `xo:NOME` e un `XSEND` aggiunto in coda, non con il nodo `xinvio` dentro il calendario: il tempo dell'`xinvio` nel calendario resta da provare (prova 2 del piano). Il C++ (`DOPPIO`) non l'ho usato.

## Step 0 — Scope Challenge

**A. Valutazione**
- Cosa esiste già: `compila.compila_k` (`compila.py:77`), `modello_rif` con F, `scambi`, `XSEND`, padrone e copie (`modello_rif.py:127-145, 463-497`), le prove `test_modello.py` con F = 2 (righe 197, 314-336, 641) e `test_doppio.py:56-60` del C++. KaHyPar e la sua configurazione (`/home/claude/strumenti/dl/km1_kKaHyPar_sea20.ini`, usata dal prototipo).
- Lavoro minimo: X1, X2, X3-X4 servono tutti. X6 (conti) è piccolo. X5 riusa `scegli_k`.
- Complessità: file nuovi 3 (`anticipa.py`, `dividi_fpga.py`, `compila_fpga.py`), cambiati 2 (`compila.py` per `esporta`, `calendario.py` per `xinvio`), prove nuove 2 (`test_anticipa.py`, `test_compila_fpga.py`) più i guasti: 7-8 file e 3 moduli nuovi (STIMATO dal piano). La soglia della skill (8 file o 2 moduli nuovi) scatta.
- Ricerca sul web: Aside assente (`NEEDS_ASIDE: Linux`). Non ho cercato: il piano non usa schemi nuovi di infrastruttura o concorrenza. "Search unavailable — proceeding with in-distribution knowledge only." RepCut e Manticore sono già citati nel progetto.
- TODOS.md: non c'è nel repo.
- Distribuzione: nessun artefatto da pubblicare (codice Python del laboratorio).

**Reality rows**
- premise-table: 9 affermazioni controllate. Vere: FNX-IR §1 (`FNX-IR.md:24-28`); ISA §5-6 su `XSEND` e padrone (`ISA.md:129-157`); le prove F = 2 (`test_modello.py:197,314`); nessuna lettura con ingresso nell'indirizzo (`letture-anticipate.txt`); KaHyPar sotto 2 s (`copia-fpga.txt`); MemoryError sul 64 core (`copia-fpga.txt:9`); somma dei coni 16,3 e 27,5 (lo script è in /tmp/t7, non rifatto; la misura a 64 core dà 55,2). Falsa come "X2": la tabella delle copie (rilievo 1). unverified=1 (lo script `/tmp/t7/coni.py`).
- already-done: `git log origin/claude/agenti` sui file del piano: l'ultimo commit è 9120769, il piano stesso; `anticipa.py`, `dividi_fpga.py` e `compila_fpga.py` non esistono.
- surface-check: `compila.compila_k(W, k, L, tab, disposizione)` esiste (`compila.py:77`), ma senza `esporta`, che è il cambio proposto; `scegli_k` esiste (`compila.py:139`); il campo `#slot` è di 16 bit (`ISA.md:168`); `kahypar.Hypergraph` e `Context` sono usati dal prototipo.
- binding-decisions: decisione D5 della ISA (`gstack-decision-search`: "padrone e copie dopo lo scambio") rispettata dal piano (X4 riga 83).
- numbers: le ho rifatte. La tabella delle copie è vera per il prototipo ma non per X2 (rilievo 1). La stima è [estimated]. 1,31 = 5.333 / 4.071 è giusto per il prototipo.
- deferred-asks: nessuna richiesta collegata (issue): pass. Di PROGETTO T7, il piano B (Rocket a 32 core) c'è.
- pr-count: niente `.gstack/ship-policy.json`; il lavoro va sul ramo `claude/agenti` senza PR (regola del progetto): 1 ramo, nessuna PR.

```
REALITY: premise-table finding 9 affermazioni, 1 falsa come X2, unverified=1 docs/rtl-fpga/fase2/FRA-FPGA.md:4
REALITY: already-done pass nessun codice esistente per X1-X4 docs/rtl-fpga/fase2/FRA-FPGA.md:36
REALITY: surface-check pass compila_k e scegli_k esistono, esporta è il cambio proposto lab/rtl-fpga/fase2/compilatore/compila.py:77
REALITY: binding-decisions pass D5 padrone e copie dopo lo scambio rispettata docs/rtl-fpga/fase2/FRA-FPGA.md:83
REALITY: numbers finding tabella delle copie non di X2 docs/rtl-fpga/fase2/FRA-FPGA.md:7
REALITY: deferred-asks pass nessuna issue collegata, piano B di T7 presente docs/rtl-fpga/fase2/FRA-FPGA.md:114
REALITY: pr-count pass 1 ramo claude/agenti, nessuna PR docs/rtl-fpga/fase2/FRA-FPGA.md:1
```
`gstack-plan-reality check --phase eng`: `PLAN_REALITY: phase=eng rows=7/7 missing=none unverified=1 verdict=complete` (al secondo tentativo, dopo aver scritto i percorsi interi dei file).

**B. Selettori di complessità** (decisi da Claude, da rivedere)
- Tagli di funzioni: nessuno proposto (X1-X6 servono tutti).
- Struttura (`plan-eng-review-structure`): A) disposizione originale (3 moduli) / B) più piccola (X1 dentro `dividi_fpga.py`). **Scelta A, deciso da Claude, da rivedere:** X1 ha una prova sua (prova 1) e un confine pulito, cioè FNX-IR → FNX-IR. Unirlo non toglie lavoro.
- Registro: `feature answers: nessun taglio (Claude); structure: A (Claude); accepted scope: X1-X6 come nel piano; pending remedies: R1-R7 (rilievi 1-7)`.

**C. Rilievi dello scope:** i rilievi 1-7 sopra. Esito: **scope accepted as-is** (nessun taglio).

## 1. Architettura
- Flusso:
```
FNX-IR ──X1 anticipa──> FNX-IR' (D registri, memr M A*, bypass)
   │                          │
   │ (F=1: niente)            └─X2 dividi_fpga: pozzi -> vertici (uniti per memoria) -> KaHyPar km1
   v                                     │ blocco per vertice
compila (oggi)                           v
                         X3: per FPGA g un FNX_g (coni + copie, x:NOME per registri di altri,
                             ingressi del chip letti) --compila_k(esporta)--> doc_g, prog_g (+ xinvio/XSEND)
                                         │
                                         v
                         X4 unione: F, NX, NY, W=max, VCPL=max, core[fpga], scambi (padrone,casella)->posti x:NOME,
                             registri (padrone + copie interne + copie x:NOME), init R_0 sulle destinazioni,
                             ingressi (anche non letti -> FPGA 0), uscite, memorie[fpga]
                                         │
                                         v
                         modello_rif / C++ : stato per nome == interprete(FNX-IR originale)
```
- **Due forme (design-twice), perché il piano aggiunge moduli e confini.** Forma A (piano): X1 come passo FNX-IR → FNX-IR, divisione fra FPGA a parte, compilatore di oggi per ogni FPGA, unione. Forma B: un solo `compila` con un livello `fpga` dentro `dividi` e `calendario`, con `F` come parametro. Interfacce: A = `anticipa(f) -> f'`, `dividi_fpga(f', F) -> blocchi`, `compila_fpga(f, F) -> (doc, prog)`; B = `compila(W, k, F)`. B nasconde di più dietro meno, ma tocca il calendario e i registri, già fragili (il calendario a lista è sensibile a dettagli, COMPILATORE.md "C5a fatto"). **Scelta A**, perché riusa `compila_k` senza toccarlo, tranne `esporta`.
- **Segnali rossi:**
  - n. 2 e n. 8, informazione ripetuta e lista tenuta a mano: il prefisso `x:NOME` è un patto fra X3 (che scrive gli ingressi) e X4 (che li riconosce). Correzione: un solo modulo (`compila_fpga.py`) crea il nome e lo riconosce, con una funzione sola.
  - n. 5, due padroni dello stesso stato: l'`init` delle destinazioni la mette X4, mentre `compila_k` mette quella dei registri. Va bene così, purché la prova 2 lo copra (rilievo 5).
  - Nessun altro segnale.
- Sicurezza: niente rete, niente segreti, niente invii fuori.
- Guasto realistico per ogni percorso: vedi "Modi di guasto".

Rilievi della sezione: 1 (ALTO), 3 (MEDIO), 4 (BASSO), 7 (BASSO). Esiti: tutti accettati come correzioni del piano (deciso da Claude, da rivedere: D3-D6).

## 2. Qualità del codice
- X1 com'è scritto ha bisogno di due precisazioni: larghezze (rilievo 2) e copia condivisa (rilievo 3).
- Ordine fisso di vertici e iperarchi in X2: giusto. Il prototipo cambia fra le corse (MISURATO oggi: 3.397 copie contro 3.324 e 3.347).
- Codice comune: `cono()` c'è già, scritto in modo simile, in `misura_copia_fpga.py`, in `letture_anticipate.py` e nel divisore della fase 1. Il piano prevede un `dividi_fpga.py` nuovo. Non propongo di estrarre una funzione comune: le regole di arresto sono diverse (memr foglia, memr attraversata), quindi il contratto non è lo stesso.
- Esito: rilievo 2 (MEDIO) accettato (D7).

## 3. Prove
Framework: niente sezione Testing in CLAUDE.md. Le prove sono script Python (`test_*.py`, eseguiti con il Python del venv), in `compilatore/test/`, `motore/test/` e `modello/test/`.

```
PERCORSI DEL CODICE                                        FLUSSI
[+] anticipa.py (X1)                                       [+] compila con F > 1
  ├── lettura anticipabile? (ingresso / catena)              ├── [GAP] Rocket piccolo e grande F=2,4,8 nel C++ (prova 3)
  │   ├── [★★★ PROTOTIPO] sì / no / catena — prova_anticipa  └── [GAP] 64 core F=4,8 misure (prova 5)
  ├── D init 0          [★★★ PROTOTIPO] guasto init1
  ├── bypass in ordine  [★★★ PROTOTIPO] guasto ordine_inverso
  ├── fuori misura      [★★ PROTOTIPO] guasto senza_misura (25/1500: servono profondità non potenze di 2)
  └── larghezze diverse [GAP nel piano] guasto tronca 91/1500, non nella lista 4
[+] dividi_fpga.py (X2)
  ├── unione dei pozzi con le memorie      [GAP] guasto "lettura non anticipabile in un'altra FPGA" (c'è nella lista 4)
  ├── ordine fisso                         [GAP] due corse uguali (da aggiungere)
  └── forma compatta / memoria 64 core     [GAP] misura (prova 5)
[+] compila_k(esporta) + xinvio (X3)       [GAP] tempo dell'xinvio t+L ≤ VCPL (prova 2 e guasto "XSEND tolto")
[+] compila_fpga.py unione (X4)
  ├── scambi / caselle      [★★★ PROTOTIPO] guasti casella sbagliata, XSEND mancante
  ├── init destinazioni     [★★ PROTOTIPO] solo con init ≠ 0 (Rocket: 0) → rilievo 5
  ├── ingressi non letti    [GAP nel piano] rilievo 4
  └── W, VCPL massimi       [GAP nel piano] rilievo 7
COPERTURA DEL PIANO: tutti i percorsi hanno una prova proposta, tranne larghezze diverse, ingressi non letti, ordine fisso
```
Prove da aggiungere al piano (con il loro valore):
- Prova 1: generatore con larghezze d'indirizzo diverse e profondità non potenze di 2; guasto "confronto troncato". Value: protects=bypass con larghezze diverse; fails_when=confronto troncato; why_new=Rocket ha 0 coppie così; seam=none; no_claim=nessuno oltre protects.
- Prova 2: circuiti a caso (come i 1.500 di `test_compila`) con init ≠ 0 e divisione a caso dei pozzi, oltre ai 35 casi. Value: protects=init e caselle dell'unione; fails_when=copia senza init; why_new=i Rocket hanno init tutti 0; seam=none; no_claim=qualità di KaHyPar.
- Prova 2: un caso con un ingresso che nessuno legge. Value: protects=ISA §6, un posto per ogni ingresso; fails_when=ingresso non letto senza posto; why_new=F=1 lo copre in `calendario.py:158`, F>1 no; seam=none; no_claim=nessuno oltre protects.
- X2: due corse danno la stessa divisione. Value: protects=risultati ripetibili; fails_when=insiemi Python nell'ordine; why_new=il prototipo cambiava; seam=none; no_claim=qualità.
Regola di regressione: F = 1 non deve cambiare (piano §6). La prova c'è (tutte le prove di oggi restano uguali): approvata come già scritta.
Test Plan: `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261216-171146.md`.
Esito: le prove proposte sono accettate (D8, deciso da Claude, da rivedere).

## 4. Prestazioni
- Memoria di X2 sul 64 core: 91,5 milioni di voci "operazione → pozzo" (MISURATO, somma dei coni). In array int32 sono circa 366 MB; in liste Python circa 0,7-1 GB più i dizionari (STIMATO). Il piano dice già di misurare prima di andare avanti: va bene.
- X1 sul 64 core con il mio prototipo: 91 s e 2,7 GB. Il mio ordinamento delle letture ricalcola `list(f.nodi)` per ogni lettura; il codice vero deve usare un indice.
- Tempi di compilazione per FPGA sul 64 core: non misurati (rilievo 6).
- Esito: rilievo 6 (BASSO) accettato (D9).

## Voce esterna — Independent Plan Challenge
- Preflight: `codex_reviews` = enabled; `codex` non installato → `CODEX_MODE: not_installed`.
- Riserva della skill: serve lo strumento Agent con il tipo Plan in background, più TaskStop. In questa sessione (sono un sotto-agente) non ci sono → **Outside voice unavailable: Plan agent type not offered, background agent dispatch not available in this subagent. Fix: lanciare il revisore dalla sessione principale. (OUTSIDE_VOICE_UNAVAILABLE)**
- Regola di CLAUDE.md (un'altra istanza di Claude comunque): ho provato `claude -p` con il solo prompt, cioè il piano, i file e le domande, senza le mie conclusioni (`/tmp/per7/rev/prompt.txt`). Risposta: "Authentication error · Claude Code isn't signed in inside this container". **Il revisore esterno manca.** Per la regola del progetto il passo non è finito: la sessione principale deve lanciare un revisore indipendente con `/tmp/per7/rev/prompt.txt`, che contiene solo i file e la domanda.
- Tensione fra modelli: nessuna (nessun revisore completato).

## Decisioni finali
- TODOS.md: non esiste nel repo e non posso scriverlo (sola lettura). Una proposta, **non salvata**: "alternativa alla catena delle copie: copia della memoria nelle FPGA che la leggono". What: provare a copiare le memorie piccole invece di anticipare. Why: toglie A* dal vertice della memoria (rilievo 1). Pros: niente `next` copiati. Cons: le scritture vanno copiate e la memoria occupa più URAM. Context: misura con `x2_dopo_x1.py`. Depends on: X1 + X2 misurati sul 64 core. Scelta A (aggiungere), deciso da Claude, da rivedere: va nel piano come voce della catena.

## Registro delle decisioni (tutte "deciso da Claude, da rivedere")
- D1, prerequisito `/office-hours` (non c'è un design doc): B, saltato. Il piano esiste e il passo è già concordato.
- D2, learnings fra progetti (`cross_project_learnings` non impostato): la raccomandazione era A, attivare, ma vuol dire cambiare la configurazione di gstack sulla macchina. Non l'ho applicata: nel dubbio vale il punto 4 di "Autorizzazione" di CLAUDE.md. Lasciato com'è; ricerca solo nel progetto (1 learning trovato: "verifica-scorciatoia-con-variante-python", applicato: *Prior learning applied: verifica-scorciatoia-con-variante-python (confidence 8/10, from 2026-12-16)*, cioè prototipo Python e confronto con un generatore a caso).
- D-struttura (`plan-eng-review-structure`): A, disposizione originale.
- D3 (R1): A, riscrivere l'intestazione con i numeri di X1 + X2, aggiungere il rischio del vertice del gruppo di memorie e un'alternativa nella catena.
- D4 (R3): A, copia di A* condivisa fra le letture.
- D5 (R4): A, ingresso non letto nella FPGA 0.
- D6 (R7): A, W = il più grande.
- D7 (R2): A, estensione con zeri scritta e guasto "confronto troncato".
- D8 (R5 e prove): A, circuiti a caso con init ≠ 0 e divisione a caso nella prova 2; profondità non potenze di 2 nella prova 1; prova dell'ordine fisso.
- D9 (R6): A, prova 5 per il 64 core solo F = 4 e 8, misure 1-2 h nella stima.
- Approval readiness: PASS per D1-D9 (decisioni prese da Claude per conto di Mirko, da rivedere; nessuna rientra nei casi 1-5 di "Autorizzazione": sono correzioni di un piano già concordato).

## NOT in scope
- Scrivere il codice di X1-X6: si fa dopo il sì sul piano.
- Il tempo di scambio t_x: lo misura la fase 3a (il piano lo dice).
- L'alternativa "copia della memoria": solo proposta, non provata.
- Il modello C++ nelle mie prove: non usato (il piano lo prevede nelle prove 2-3).

## What already exists
- `compila.compila_k` / `scegli_k`: riusati come sono, più `esporta`.
- `modello_rif`: tutte le regole F > 1 (scambi, padrone, copie, posti dell'host) già scritte e provate (`test_modello.py`).
- `misura_copia_fpga.py`: utile come base della forma compatta, ma misura un modello senza A* (rilievo 1).
- `letture_anticipate.py`: la regola "anticipabile" e i gruppi di memorie.
- Prototipi di questa revisione: `/tmp/per7/anticipa.py`, `anticipa_cse.py`, `prova_anticipa.py`, `unione.py`, `x2_dopo_x1.py`, `x2_cse.py`, `coni64.py`, `rocket_x1.py` (scratch, non nel repo).

## Modi di guasto
| Percorso | Guasto realistico | Prova | Visibile? |
|---|---|---|---|
| X1 bypass | confronto troncato con larghezze diverse | da aggiungere (rilievo 2) | stato diverso: visibile solo con la prova a caso |
| X1 fuori misura | profondità potenza di 2 in tutte le prove | da aggiungere (profondità strane) | **silenzioso sui Rocket**: c'è la prova a caso, quindi non è critico |
| X2 | memoria finita sul 64 core | misura (prova 5), piano B 32 core | MemoryError visibile |
| X2 | vertice del gruppo troppo grande | nessuna nel piano (rilievo 1) | numeri T8 peggiori, visibili solo se misurati |
| X3 xinvio | `t + L > VCPL` | `modello_rif` si ferma | visibile |
| X4 | init mancante | prova a caso (rilievo 5) | stato diverso; sui Rocket silenzioso (init tutti 0) |
| X4 | ingresso non letto | da aggiungere (rilievo 4) | `modello_rif` si ferma: visibile |
Lacune critiche (nessuna prova, nessun controllo, silenziose): **0**, se si aggiungono le prove a caso di D7-D8.

## Parallelizzazione
| Passo | Moduli | Dipende da |
|---|---|---|
| X1 anticipa | compilatore/ (nuovo file) | — |
| X2 dividi_fpga | compilatore/ (nuovo file) | X1 (forma del FNX) |
| X3 esporta/xinvio | compilatore/ (compila, calendario) | — |
| X4 unione | compilatore/ (nuovo file) | X2, X3 |
Corsia A: X1 → X2. Corsia B: X3. Poi X4. 2 corsie, 2 in parallelo, 2 in fila. In pratica lavora un solo Claude: si va in fila.

## Implementation Tasks
- [ ] **T1 (P1, umano ~1 h / CC ~10 min)**: piano. Riscrivere "Verificato" con i numeri di X1 + X2 e aggiungere il rischio del vertice del gruppo. Da: rilievo 1. File: `docs/rtl-fpga/fase2/FRA-FPGA.md`. Verifica: `x2_dopo_x1.py` rifatto nel repo.
- [ ] **T2 (P1, ~30 min / ~5 min)**: X1, estensione con zeri e guasto "troncato". Da: rilievo 2. File: FRA-FPGA.md, poi `anticipa.py` e `test_anticipa.py`.
- [ ] **T3 (P2, ~30 min / ~5 min)**: X1, copia di A* condivisa. Da: rilievo 3.
- [ ] **T4 (P2, ~20 min / ~3 min)**: X4, ingresso non letto nella FPGA 0 e W massimo. Da: rilievi 4 e 7.
- [ ] **T5 (P2, ~1 h / ~10 min)**: prova 2 con circuiti a caso, init ≠ 0 e divisione a caso. Da: rilievo 5.
- [ ] **T6 (P3, ~15 min / ~3 min)**: prova 5 e stima delle misure. Da: rilievo 6.

## Completion summary
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 righe applicabili scritte, 1 premessa non verificata
- Architecture Review: 4 issues found
- Code Quality Review: 1 issue found
- Test Review: diagram produced, 5 gaps identified
- Performance Review: 1 issue found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 1 item proposed (not persisted)
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review (D1-D9 decise da Claude, da rivedere)
- Outside voice: codex not_installed; native Plan subagent unavailable; `claude -p` authentication error → **unavailable**
- Parallelization: 2 lanes, 2 parallel / 2 sequential
- Lake Score: 9/9

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (not installed) / native fallback | Independent 2nd opinion | 1 | unavailable | nessun revisore completato |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 (questa salvata nel log) | issues_open | 11 issues, 0 critical gaps (1 ALTO, 2 MEDI, 4 BASSI) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agente Plan non offerto al sotto-agente; `claude -p` non autenticato). Nessun rilievo esterno.
- **VERDICT:** NOT CLEARED — eng review required (issues_open; revisore esterno mancante).

NO UNRESOLVED DECISIONS

## Revisore esterno (giro 1) e correzioni
- La skill non ha potuto lanciare il suo revisore (`claude -p` senza accesso nel contenitore): il revisore esterno è
  stato lanciato dalla sessione principale come istanza nuova di Claude, con solo i file e la domanda.
- Esito: **NON PULITO**, 0 critici, 1 alto (lo stesso rilievo 1: i numeri del prototipo non facevano X1; rifatti da lui
  in modo indipendente, `/tmp/est7p/x1.py`, `x2.py`, `gruppo.py`: gruppo di 8 memorie del grande 15.712 operazioni con
  una copia di `A*` per lettura; X1 giusto sul Rocket piccolo 2.000 cicli e grande 1.000; nessuna violazione di ISA §5-6
  in X3-X4).
- Correzioni nel piano (`FRA-FPGA.md`): numeri rifatti con X1 (programmi tenuti in `fase2/analisi/`), limite del gruppo
  di memorie scritto con il motivo per cui non tocca i chip da 8 FPGA, voci B e C della catena per quel limite;
  rilievi 2-7 tutti accettati (larghezze estese con zeri, `A*` condiviso, ingresso non letto nella FPGA 0, prove con
  `init` diversi da 0, 64 core a F = 4 e 8, W = la più grande). Le correzioni vanno a revisori nuovi (giro 2).
