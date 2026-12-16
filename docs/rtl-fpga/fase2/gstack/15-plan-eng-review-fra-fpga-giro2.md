# Revisione del piano FRA-FPGA (T7), giro 2 — plan-eng-review

- **Skill:** gstack `plan-eng-review` 1.0.0 (gstack 1.111.7.0; l'aggiornamento a 1.112.0.0 è stato offerto e ignorato, come chiesto). Letti per intero: SKILL.md, sections/preamble.md, sections/review-sections.md (1.788 righe), sections/checklist.md, sections/manifest.json.
- **Target:** `docs/rtl-fpga/fase2/FRA-FPGA.md`, repo `/home/claude/fenvix`, ramo `claude/agenti`, commit `458397e` (albero pulito). Giro 1: `docs/rtl-fpga/fase2/gstack/14-plan-eng-review-fra-fpga.md`.
- **Modo:** nessuna persona davanti. A ogni punto di approvazione ho scelto la raccomandazione: **deciso da Claude, da rivedere**. Nessun file del repo cambiato, niente commit né push. Prove solo in `/tmp/per7b/` con `ulimit -v 4000000`. Un `git fetch origin claude/agenti` ha aggiornato solo il riferimento remoto in `.git` (per il controllo already-done); albero e ramo locale non sono cambiati.
- **Revisore esterno:** lo lancia la sessione principale (vedi "Voce esterna").

## Esito in breve

- **Le correzioni del giro 1 sono giuste.** Ho rifatto tutti i numeri della tabella in cima con i programmi del repo: uguali cifra per cifra (`/tmp/per7b/misura_rifatta.txt`). Il gruppo di memorie legate misura 4.428 operazioni (4 memorie) sul piccolo e 12.847 (8 memorie) sul grande, come scritto.
- **Sono quasi complete.** Mancano due pezzi accettati nel giro 1: (a) nel confronto `A* < profondità` la larghezza deve contenere anche la profondità (rilievo 1); (b) la prova "due corse danno la stessa divisione" (rilievo 4).
- **Il numero che il piano lasciava aperto ora è misurato: sul Rocket a 64 core le copie sono poche.** Con una forma compatta di X2 (la stessa regola del piano; sul Rocket grande dà esattamente i numeri del repo):
  - F = 4: operazioni nelle FPGA 1,124 volte il chip; FPGA più carica 442.031 (ideale 379.428); 15.452 parole scambiate per ciclo.
  - F = 8: 1,169 volte; FPGA più carica 229.629 (ideale 189.714); 35.351 parole scambiate per ciclo, la coppia più carica 2.919.
  - Il vertice più grande, memorie comprese, è di 39.525 operazioni, contro 206.979 per FPGA a F = 8: il limite del gruppo lì non morde.
  - Memoria: 2,76 GB di picco, X1 compreso. KaHyPar ci mette circa 5 minuti per ogni F.
- **Rilievi nuovi: 0 CRITICI, 0 ALTI, 0 MEDI, 6 BASSI.** Tutti hanno una prova. Nessuno cambia la forma del piano: sono frasi da completare e due casi limite. Dal mio lato il piano è **pulito** (zero critici e zero alti provati).

## Rilievi

### 1. BASSO — X1: il confronto `A* < profondità` non dice che la costante deve avere i bit della profondità
- **Dove:** FRA-FPGA.md righe 60-63: "`dato = mux(en_p & (ind_p == A*) & (A* < profondità), dato_p, dato)`, con `ind_p` e `A*` estesi con zeri alla larghezza più grande se sono diversi".
- **Fatto:** `ult` vuole due argomenti della stessa larghezza (`fnx.py:124-126`). `const` taglia il valore alla sua larghezza senza errore (`fnx.py:109-110`: `interi = [interi[0] & ((1 << w) - 1)]`). Il caso normale è una profondità 2^w con indirizzo largo w bit. Lì una costante larga come `A*` vale 0, quindi `A* < 0` è sempre falso e il bypass non scatta mai. Il giro 1 lo aveva scritto ("estensione con zeri fino a max(larghezze, bit della profondità)", rilievo 2), ma nel piano è entrata solo la parte su `ind_p` e `A*`.
- **Prova (MISURATO, `/tmp/per7b/anticipa.py` con il guasto `ult_stretto`, cioè la costante larga come `A*`):** 140 circuiti diversi su 1.500 (`prova_anticipa.py 1500 ult_stretto`). Rocket piccolo: "STATO DIVERSO 13" (`rocket_x1.py ... 400 ult_stretto`). Senza il guasto: 0 su 1.500 e 400 cicli uguali.
- **Perché è BASSO:** le prove 1 e 3 del piano lo prendono subito, quindi l'errore non passa in silenzio. Basta completare la frase.
- **Correzione:** "e il confronto con la profondità si fa sulla larghezza max(larghezza di `A*`, bit della profondità)". Nella lista 4 aggiungere il guasto "costante della profondità tagliata".

### 2. BASSO — X2 non dice cosa fare con un ipergrafo senza iperarchi: KaHyPar 1.3.7 va in segmentation fault
- **Dove:** FRA-FPGA.md riga 82 ("KaHyPar 1.3.7 non modificato …") e prova 2 (circuiti a caso).
- **Prova (MISURATO):** `kh0.py 10 2 0`, cioè 10 vertici e nessun iperarco, finisce con "Segmentation fault", rc=139: il processo muore, non c'è un'eccezione da prendere. Con un iperarco va bene. Sul generatore di circuiti a caso del giro 1, dopo X1 e con la regola di X2, **11 circuiti su 1.500** non hanno iperarchi (`ipergrafo_casi.py 1500`), e 1.112 su 1.500 hanno al più 8 vertici. Il divisore di oggi ha già la guardia per questo caso (`dividi.py:196-203`: "KaHyPar 1.3.7 si ferma (segmentation fault) senza iperarchi: a mano", più `nv <= k`).
- **Perché è BASSO:** si vede alla prima corsa della prova 2. Però blocca tutta la prova, non solo un caso.
- **Correzione:** in X2, "come `dividi.py`: senza iperarchi si divide a mano per peso; con vertici ≤ F un vertice per FPGA". La prova 2 deve avere un caso senza iperarchi.

### 3. BASSO — X2 usa numpy, ma il Python con KaHyPar non ha numpy
- **Dove:** FRA-FPGA.md riga 85: "un array di marcature (numpy)".
- **Prova:** `/home/claude/strumenti/venv/bin/python -c "import numpy"` dà `ModuleNotFoundError`. Nel venv `pip list` mostra solo kahypar 1.3.7, pip e z3-solver. Il `python3` di sistema ha numpy 2.5.3 ma non kahypar. Infatti la mia misura sul 64 core gira in due processi: `ipergrafo64_scrivi.py` con python3 e `ipergrafo64_dividi.py` con il venv.
- **Correzione:** scrivere nel piano "numpy con versione fissata nel venv, solo pacchetto già compilato" (gratis e annullabile, regola di CLAUDE.md), oppure usare `array`/`bytearray` della libreria standard.

### 4. BASSO — La prova "due corse uguali" (ordine fisso), accettata nel giro 1 (D8), non è nel piano
- **Dove:** FRA-FPGA.md riga 83 vuole l'ordine fisso, ma la sezione 3 (prove 1-5) non lo prova. `grep -n "due corse\|stessa divisione\|ripetib"` trova solo la riga 83.
- **Prova:** il registro del giro 1, D8: "… prova dell'ordine fisso". Il guasto è reale: il primo prototipo cambiava fra le corse (3.324, 3.347 e 3.397 copie, giro 1).
- **Correzione:** nella prova 2: "X2 due volte sullo stesso FNX dà gli stessi blocchi".

### 5. BASSO — X3 nomina `compila_k` come se facesse legalizzazione, LUT e bilanciamento: non li fa
- **Dove:** FRA-FPGA.md righe 92-93: "Si compila con `compila.compila_k` come oggi (legalizzazione, LUT, bilanciamento, divisione fra core, calendario, registri)".
- **Fatto:** `compila_k` (`compila.py:77-136`) fa soltanto `dividi`, `pianifica` e `_programma`. La LUT la fa `compila()` prima di `compila_k` (`compila.py:147-148`, `LUT.fondi`). Legalizzazione e bilanciamento li fa chi chiama: `mgen.py:54` (`legalizza.legalizza(f)`) e `mgen.py:58` (`bilancia.bilancia(W)`).
- **Effetto:** chi segue la frase alla lettera (`compila_k` su un FNX-W non fuso) ottiene un programma giusto ma senza LUT (−14,7% di istruzioni, COMPILATORE.md C5). Nelle misure della prova 5 il confronto con F = 1, che usa `compila()`, darebbe a F > 1 un VCPL peggiore per un motivo che non c'entra con lo scambio. Le prove di correttezza non lo vedono.
- **Correzione:** "`legalizza` → `bilancia` → `compila(W, k=k, esporta=...)` (che fa LUT e poi `compila_k`)", con `esporta` passato fino a `compila_k`.

### 6. BASSO — Nell'intestazione restano frasi della versione vecchia
- **Dove e prova:**
  - Riga 36: "NON verificato: che la copia resti **così bassa** sul Rocket a 64 core". La tabella nuova dice 1,56 volte a F = 8 sui chip piccoli, quindi "così bassa" non vale più. Ora c'è anche la misura sul 64 core: 1,124 volte a F = 4 e 1,169 a F = 8 (sopra).
  - Righe 29-31: "MemoryError sotto `ulimit -v` 8 GB". La riga che lo provava c'era in `copia-fpga.txt` al commit 9120769 ("# Rocket a 64 core …: MemoryError …") ed è stata tolta in 458397e (`git show 9120769:lab/rtl-fpga/fase2/risultati/copia-fpga.txt`). Ora la frase non ha una fonte nel repo.
  - Riga 17: "il vertice unito con le memorie lo misura il passo". Ora è misurato: 39.525 operazioni (`gruppo_tutti.py`).
- **Correzione:** aggiornare le tre frasi. Se si vogliono citare i numeri del 64 core, portare nel repo i programmi `ipergrafo64_scrivi.py` e `ipergrafo64_dividi.py` con la loro uscita (regola: risultati nel file dei risultati).

### Correzione a un'affermazione del giro 1 (nessuna azione)
Il giro 1 diceva che il guasto "senza fuori misura" esce **solo** con profondità che non sono potenze di 2. Non è vero. Con sole profondità potenze di 2 e indirizzi più larghi esce in 32 circuiti su 1.500 (`prova_pot2.py 1500 senza_misura`), contro 25 con il generatore del giro 1. La frase del piano ("indirizzi fuori misura") basta, e infatti non chiede profondità strane.

## Cosa ho verificato e come (prove eseguite in /tmp/per7b)

| Domanda | Prova | Risultato |
|---|---|---|
| Tabella in cima giusta? | `misura_copia_fpga.py` del repo, Rocket piccolo e grande, F = 2, 4, 8 | uguale cifra per cifra a `copia-fpga.txt` (`misura_rifatta.txt`) |
| Gruppo di memorie 4.428 / 12.847, con 4 e 8 memorie | `gruppo.py` | (4428, 4 memorie, 10 pozzi) e (12847, 8, 21): giusto |
| 64 core: vertice più grande, memorie comprese | `gruppo_tutti.py` su `/tmp/misura_core/64/rocket.fnx` | 1.517.711 → 1.655.839 operazioni dopo X1 (+9,1%, giusto); cono più grande 39.525; 495 gruppi con memorie, il più grande 39.525 (1 memoria); 206.979 per FPGA a F = 8 |
| 64 core: copie e scambi con X1 + X2 | `ipergrafo64_scrivi.py` (python3, numpy) + `ipergrafo64_dividi.py` (venv, KaHyPar), validati sul grande: 44.826 / 13.931 / 2.065 a F = 4 e 50.632 / 12.915 / 3.490 a F = 8, uguali al repo | 78.669 vertici, 89.231 iperarchi di copia, 78.149 di scambio, 4,56 milioni di pin; F = 4: 1,124 volte, più carica 442.031, 15.452 parole, KaHyPar 303 s; F = 8: 1,169 volte, più carica 229.629, 35.351 parole, coppia max 2.919, KaHyPar 322 s; picco 2,76 GB |
| X1 giusto (rifatto) | `prova_anticipa.py 1500` | 0 differenze, 3.699 letture anticipate |
| Guasto troncato (giro 1) | `prova_anticipa.py 1500 tronca` | 91 su 1.500, giusto |
| Costante della profondità troppo stretta | guasto `ult_stretto` | 140 su 1.500; Rocket piccolo diverso al ciclo 13 (rilievo 1) |
| Senza fuori misura con profondità potenze di 2 | `prova_pot2.py` | 32 su 1.500 (sopra) |
| KaHyPar senza iperarchi | `kh0.py` | segmentation fault, rc 139 (rilievo 2) |
| Letture anticipabili sul PicoRV32 (prova 3) | `pico_ant.py /tmp/prova_pico/pico.fnx` | 2 letture, 2 anticipabili: X1 vale anche lì (`letture-anticipate.txt` non copre Pico, ma la frase del piano resta vera) |
| Peso in istruzioni invece che in operazioni (`costo.py` del ramo remoto) | `peso_istr.py` sul grande | non migliora: la FPGA più carica ha 22.706 istruzioni (peso in operazioni) contro 22.648 (peso in istruzioni) a F = 8, il gruppo di memorie domina. Non è un rilievo |

Istruzioni per core sul 64 core (STIMATO con 1,536 istruzioni per operazione meno il 14,7% della LUT, cioè circa 1,31): a F = 8, 229.629 × 1,31 / 128 ≈ 2.350, quindi k = 128 sta sotto P = 4.096. A F = 4, 442.031 × 1,31 / 256 ≈ 2.260, quindi ci vuole k = 256. Le caselle per FPGA sono al più 35.351 < 65.536: entrano nel campo `#slot` da 16 bit (`ISA.md` §7).

## Step 0 — Scope Challenge

**A. Valutazione**
- Cosa esiste già: `compila.compila`/`compila_k`/`scegli_k` (`compila.py:77,139,145`); `modello_rif` con F, `scambi`, padrone e copie (`modello_rif.py:120-160`); il C++ con XSEND (`motore.cpp:31,246-256`); `dividi.py` con la guardia per KaHyPar senza iperarchi (`dividi.py:196`); i prototipi nel repo `anticipa_prototipo.py` e `misura_copia_fpga.py`.
- Lavoro minimo: X1-X4 servono tutti. X5 riusa `scegli_k`; X6 è un conto.
- Complessità: 3 file nuovi (`anticipa.py`, `dividi_fpga.py`, `compila_fpga.py`), 2 cambiati (`compila.py`, `calendario.py`) e 2 prove nuove: 7 file e 3 moduli nuovi (STIMATO dal piano). La soglia della skill (2 moduli nuovi) scatta, come nel giro 1.
- Ricerca sul web: Aside assente (`NEEDS_ASIDE: Linux`). Il piano non introduce schemi nuovi rispetto al giro 1 (RepCut e Manticore sono già citati nel progetto). Search unavailable — proceeding with in-distribution knowledge only.
- TODOS.md: non c'è nel repo. Distribuzione: niente da pubblicare.
- Learnings applicati: *Prior learning applied: anticipata-serve-A-stella (confidence 9/10, from 2026-12-16)*. Il piano corretto la segue: il vertice della memoria contiene A*, e i numeri sono rifatti con X1. *Prior learning applied: verifica-scorciatoia-con-variante-python (confidence 8/10, from 2026-12-16)*: i guasti li ho provati con una variante del prototipo.

**Reality rows**
- premise-table: 14 affermazioni controllate. Vere con prova: la tabella (`copia-fpga.txt:2-8`, rifatta); gruppo 4.428/12.847 con 4/8 memorie (`gruppo.py`); 64 core +9,1% e cono 39.525 (`gruppo_tutti.py`); −3,4% e −8,0% (giro 1, `14-plan…:42`); FNX-IR §1 e ISA §5-6 (`ISA.md:129-157`); C++ con XSEND (`motore.cpp:256`); nessuna lettura con un ingresso nell'indirizzo (anche Pico, `pico_ant.py`); 65.536 caselle (`ISA.md:168`); W per FPGA (`compila.py:71-74`). Incompleta: `compila_k` "con legalizzazione, LUT, bilanciamento" (`compila.py:77-136`, rilievo 5). Senza fonte nel repo: MemoryError (rilievo 6). Superata dai numeri: "così bassa" (rilievo 6). unverified=1 (la somma dei coni 16,3 e 27,5 viene da `/tmp/t7/coni.py`, che non ho rifatto; con la regola di X2 dopo X1 il mio programma dà 25,6 sul grande e 51,8 sul 64 core, ma sono un'altra misura: dopo X1 e a vertici uniti).
- already-done: `origin/claude/agenti` ha 5 commit dopo 458397e. Nessuno tocca i file del piano. Aggiungono `costo.py` e `W.da_dove` in `legalizza.py` (lavoro comune): ne ho provato l'uso come peso, senza guadagno. `anticipa.py`, `dividi_fpga.py` e `compila_fpga.py` non esistono.
- surface-check: `compila_k(W, k, L, tab, disposizione)` esiste ma non fa LUT, legalizzazione né bilanciamento (rilievo 5); in KaHyPar `Hypergraph`, `Context` e `partition` esistono (usati); numpy manca nel venv (rilievo 3).
- binding-decisions: D5 della ISA (padrone e copie dopo lo scambio) è rispettata (X4, righe 104-106). La decisione del giro 1 ("misurare X1+X2") è fatta.
- numbers: tutti rifatti (sopra). La stima resta [estimated].
- deferred-asks: nessuna issue collegata: pass. PROGETTO T7: piano B a 32 core presente (riga 142).
- pr-count: niente `.gstack/ship-policy.json`; un ramo, nessuna PR.

```
REALITY: premise-table finding 14 affermazioni, 1 incompleta (compila_k), 1 senza fonte, 1 superata, unverified=1 docs/rtl-fpga/fase2/FRA-FPGA.md:92
REALITY: already-done pass nessun codice X1-X4 su origin; costo.py nuovo provato come peso senza guadagno lab/rtl-fpga/fase2/compilatore/compila.py:77
REALITY: surface-check finding compila_k senza LUT/legalizza/bilancia, numpy assente nel venv lab/rtl-fpga/fase2/compilatore/compila.py:147
REALITY: binding-decisions pass D5 padrone e copie dopo lo scambio rispettata docs/rtl-fpga/fase2/FRA-FPGA.md:104
REALITY: numbers pass tabella rifatta uguale, 64 core misurato ora lab/rtl-fpga/fase2/risultati/copia-fpga.txt:2
REALITY: deferred-asks pass nessuna issue, piano B 32 core presente docs/rtl-fpga/fase2/FRA-FPGA.md:142
REALITY: pr-count pass un ramo claude/agenti, nessuna PR docs/rtl-fpga/fase2/FRA-FPGA.md:1
```

**B. Selettori di complessità** (decisi da Claude, da rivedere)
- Tagli di funzioni: nessuno.
- Struttura (`plan-eng-review-structure`): A) disposizione originale (3 moduli) / B) più piccola (X1 dentro `dividi_fpga.py`). **A, deciso da Claude, da rivedere.** X1 è FNX-IR → FNX-IR e ha una prova sua. Pending remedies not decided here: R1-R6.
- Registro: `feature answers: nessun taglio (Claude); structure: A (Claude); accepted scope: X1-X6 come nel piano; pending remedies: R1-R6`.

**C. Rilievi dello scope:** i rilievi 1-6 sopra. Esito: **scope accepted as-is**.

## 1. Architettura
- Flusso (uguale al giro 1, con le correzioni):
```
FNX-IR --X1 anticipa (solo F>1)--> FNX-IR' (D, memr M A*, bypass; A* condiviso; ult largo quanto la profondità)
   |                                   |
   | F=1: compila di oggi              +--X2 dividi_fpga: pozzi -> vertici (uniti per memr) -> [0 iperarchi? a mano | KaHyPar km1]
   v                                              | blocco per vertice
 legalizza -> bilancia -> compila                 v
                     X3: per FPGA g: FNX_g (coni + copie, x:NOME, ingressi letti; ingressi non letti -> FPGA 0)
                         legalizza -> bilancia -> compila(k, esporta) -> doc_g, prog_g (+ xinvio/XSEND)
                                                  |
                                                  v
                     X4 unione: NX, NY dello stesso k, W = max, VCPL = max, scambi, registri, init R_0
                                                  |
                                                  v
                     modello_rif / C++: stato per nome == interprete(FNX-IR originale)
```
- **Due forme (design-twice):** A (piano): X1, X2, X3-X4 come passi separati, compilatore di oggi per ogni FPGA. B: un livello `fpga` dentro `dividi` e `calendario`. **Scelta A** (come nel giro 1): riusa il compilatore senza toccarlo, tranne `esporta`. Una sola osservazione sui segnali rossi: n. 4, *pass-through*. Se `esporta` entra in `compila_k`, deve passare anche da `compila()` (rilievo 5). Un parametro che attraversa due funzioni va bene. Le altre flag sono come nel giro 1 (`x:NOME` creato e riconosciuto da una sola funzione in `compila_fpga.py`).
- Guasto realistico in produzione per ogni percorso nuovo: KaHyPar che muore senza iperarchi (rilievo 2); memoria sul 64 core, che ora è misurata a 2,76 GB e quindi resta sotto il tetto.
- Sicurezza: niente rete, niente segreti.
- Rilievi della sezione: 2, 3, 5 (BASSI). Esiti: accettati come correzioni (D2-D4).

## 2. Qualità del codice
- X1: rilievo 1 (frase incompleta).
- Codice comune: la guardia di KaHyPar esiste in `dividi.py:196-203`. Si può riusare: una funzione `_kahypar_sicuro` usata da `dividi.py` e da `dividi_fpga.py` (2 chiamanti veri, lo stesso contratto: ipergrafo → blocchi). La decisione la prende chi scrive il codice; il piano deve almeno nominare il caso (rilievo 2).
- Esito: rilievo 1 accettato (D1).

## 3. Prove
Framework: CLAUDE.md non ha una sezione Testing. Le prove sono script Python `test_*.py` in `compilatore/test/`, `motore/test/` e `modello/test/`.
```
PERCORSI DEL CODICE                                        FLUSSI
[+] anticipa.py (X1)                                       [+] compila con F > 1
  ├── anticipabile / catena   [★★★ PROTOTIPO] prova 1        ├── [GAP→prova 3] Rocket F=2,4,8 nel C++
  ├── bypass in ordine        [★★★] guasto in lista 4        ├── [GAP→prova 3] PicoRV32 F=2 banco reattivo
  ├── eq con larghezze diverse[★★★] guasto in lista 4        └── [★★ MISURATO ora] 64 core F=4,8 (copie, parole)
  └── ult con la profondità   [GAP] guasto non in lista 4 (rilievo 1; preso comunque da prova 1 e 3)
[+] dividi_fpga.py (X2)
  ├── 0 iperarchi / vertici<=F [GAP] segmentation fault (rilievo 2)
  ├── ordine fisso             [GAP] nessuna prova (rilievo 4)
  └── forma compatta 64 core   [★★ MISURATO ora] 2,76 GB, 165 s + 5 min KaHyPar per F
[+] compila(esporta) + xinvio (X3)  [GAP→prova 2] tempo t+L ≤ VCPL; LUT presente (rilievo 5: nessuna prova lo vede)
[+] compila_fpga.py unione (X4)     [★★★ PROTOTIPO giro 1] scambi, caselle, init, ingressi non letti, W
```
Prove da aggiungere (con il loro valore):
- Lista 4: guasto "costante della profondità tagliata". Value: protects=bypass con profondità 2^w; fails_when=const alla larghezza di A*; why_new=non è nella lista 4; seam=none; no_claim=nessuno oltre protects.
- Prova 2: un circuito senza iperarchi e uno con vertici ≤ F. Value: protects=X2 non muore; fails_when=KaHyPar chiamato senza iperarchi; why_new=11/1.500 circuiti; seam=none; no_claim=qualità della divisione.
- Prova 2: X2 due volte, stessi blocchi. Value: protects=ripetibilità; fails_when=insiemi Python nell'ordine; why_new=D8 del giro 1; seam=none; no_claim=qualità.
- Prova 5: numero di istruzioni per FPGA con F > 1 uguale a quello che dà `compila()` sullo stesso FNX_g (LUT presente). Value: protects=numeri di T8; fails_when=compila_k chiamato senza LUT; why_new=la correttezza non lo vede; seam=none; no_claim=qualità della LUT.
Regola di regressione: F = 1 non cambia (piano §6): la prova c'è già.
Test Plan: `/root/.gstack/projects/Mircoguidetti-fenvix/root-claude-agenti-eng-review-test-plan-20261216-174601.md`.
Esito: prove accettate (D5, deciso da Claude, da rivedere).

## 4. Prestazioni
- 64 core (MISURATO): X1 107 s; i coni con la forma compatta (hash per operazione) 58 s; KaHyPar 303 s a F = 4 e 322 s a F = 8; picco 2,76 GB. Nella stima del piano le misure sono 1,5 h: per X2 basta. Le 4-8 compilazioni per FPGA (circa 200.000-440.000 operazioni l'una) non le ho misurate.
- Banda dello scambio (STIMATO dai numeri misurati): a F = 8, 35.351 parole per ciclo, cioè 70,7 KB per ciclo RTL, circa 2 GB/s in tutto a 35,96 µs per ciclo. La coppia più carica ha 2.919 parole (5,8 KB per ciclo). È un dato per T8 e per la fase 3a; non contraddice "pesa poco" per la banda, ma la frase di alfa non ha numeri. Non è un rilievo: alfa è già "deciso da Claude, da rivedere" e il passo misura alfa = 0,25 e 4.
- Rilievi: nessuno nuovo.

## Voce esterna — Independent Plan Challenge
- Preflight: `codex_reviews` non impostato, quindi attivo; `codex` non installato (`CODEX_MODE: not_installed`).
- Riserva della skill: servono l'agente di tipo Plan in background e TaskStop. Questo sotto-agente non li ha. **Outside voice unavailable: Plan agent type not offered in this subagent. Fix: la sessione principale lancia il revisore. (OUTSIDE_VOICE_UNAVAILABLE)**
- Come chiesto, il revisore esterno lo lancia la sessione principale; io non l'ho lanciato. Tensione fra modelli: nessuna (nessun revisore completato qui).

## Decisioni (tutte "deciso da Claude, da rivedere"; nessuna rientra nei casi 1-5 di "Autorizzazione": sono correzioni di un piano già concordato)
- D0 prerequisito `/office-hours` (nessun design doc): B, saltato.
- D0b learnings fra progetti (`cross_project_learnings` non impostato): non cambiato, perché toccherebbe la configurazione della macchina; ricerca solo nel progetto.
- D-struttura: A, disposizione originale.
- D1 (R1): A, completare la frase su `ult` e aggiungere il guasto.
- D2 (R2): A, guardia per 0 iperarchi e vertici ≤ F, come `dividi.py`.
- D3 (R3): A, numpy fissato nel venv (o `array`).
- D4 (R5): A, catena `legalizza → bilancia → compila(k, esporta)` scritta.
- D5 (R4 e prove): A, prove aggiunte (sezione 3).
- D6 (R6): A, intestazione aggiornata, con i numeri del 64 core se i programmi vanno nel repo.
- TODOS.md: nessuna voce nuova (non esiste il file; niente da rimandare).
- Approval readiness: PASS per D0-D6 (decise da Claude per conto di Mirko, da rivedere).

## NOT in scope
- Scrivere X1-X6: si fa dopo il sì sul piano.
- Il tempo di scambio t_x: lo misura la fase 3a.
- Le compilazioni per FPGA del 64 core (tempo e memoria del calendario): le misura la prova 5.
- Mettere nel repo i miei programmi del 64 core: lo decide la sessione principale (rilievo 6).

## What already exists
- `dividi.py:196-203`: la guardia per KaHyPar (riuso proposto, rilievo 2).
- `compila()`: legalizzazione fuori, LUT dentro, poi `compila_k` (rilievo 5).
- `misura_copia_fpga.py` e `anticipa_prototipo.py` nel repo: danno i numeri della tabella, rifatti.
- Miei programmi (scratch, `/tmp/per7b`): `gruppo.py`, `gruppo_tutti.py`, `ipergrafo64_scrivi.py`, `ipergrafo64_dividi.py`, `ipergrafo_casi.py`, `kh0.py`, `peso_istr.py`, `pico_ant.py`, `prova_pot2.py`, `anticipa.py` (prototipo del repo con il guasto `ult_stretto`).

## Modi di guasto
| Percorso | Guasto realistico | Prova | Visibile? |
|---|---|---|---|
| X1 ult | costante della profondità tagliata | prova 1 (140/1.500), prova 3 (Rocket al ciclo 13) | visibile |
| X2 KaHyPar | 0 iperarchi → segmentation fault | da aggiungere (rilievo 2) | visibile (il processo muore) |
| X2 ordine | divisione diversa fra corse | da aggiungere (rilievo 4) | silenzioso nei numeri, non nella correttezza |
| X3 LUT | `compila_k` senza LUT | da aggiungere (prova 5) | silenzioso nei numeri di T8 |
| X2 64 core | memoria | misurata: 2,76 GB | — |
Lacune critiche (nessuna prova, nessun controllo, silenziose sulla correttezza): **0**.

## Parallelizzazione
Come nel giro 1: corsia A X1 → X2, corsia B X3, poi X4. In pratica lavora un solo Claude, quindi si va in fila.

## Implementation Tasks
- [ ] **T1 (P2, umano ~15 min / CC ~3 min)**: piano, X1. Completare la larghezza di `ult` e aggiungere il guasto. Da: rilievo 1.
- [ ] **T2 (P2, ~20 min / ~3 min)**: piano, X2. Guardia per 0 iperarchi e vertici ≤ F, più le prove. Da: rilievo 2.
- [ ] **T3 (P3, ~10 min / ~2 min)**: piano, X2. numpy nel venv o `array`. Da: rilievo 3.
- [ ] **T4 (P3, ~10 min / ~2 min)**: piano, prova 2. Due corse uguali. Da: rilievo 4.
- [ ] **T5 (P2, ~15 min / ~3 min)**: piano, X3. Catena `legalizza → bilancia → compila(k, esporta)` e prova delle istruzioni. Da: rilievo 5.
- [ ] **T6 (P3, ~20 min / ~5 min)**: piano, intestazione. Tre frasi, e i numeri del 64 core se i programmi entrano nel repo. Da: rilievo 6.

## Completion summary
- Step 0: Scope Challenge — scope accepted as-is
- Reality rows: 7/7 applicable rows emitted (PLAN_REALITY sotto), 1 unverified premise
- Architecture Review: 3 issues found
- Code Quality Review: 1 issue found
- Test Review: diagram produced, 4 gaps identified (2 di questi sono gli stessi rilievi 2 e 4)
- Performance Review: 0 issues found
- NOT in scope: written
- What already exists: written
- TODOS.md updates: 0 items proposed to user
- Failure modes: 0 critical gaps flagged
- Unresolved decisions: 0 in this review (D0-D6 decise da Claude, da rivedere)
- Outside voice: codex not_installed; Plan subagent non offerto → unavailable qui; il revisore esterno lo lancia la sessione principale
- Parallelization: 2 lanes, 2 parallel / 2 sequential
- Lake Score: 6/6

## Appendice: copia invariata del piano (commit 458397e, sha256 bb4c4fac2b569625)

````markdown
# Piano del livello fra FPGA del compilatore e del programma degli scambi (PROGETTO-fase2 T2, T3 passo 3, T7) (16/12/2026)

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, 16/12, `fase2/analisi/misura_copia_fpga.py` con `anticipa_prototipo.py`, uscita in
  `fase2/risultati/copia-fpga.txt`; programmi scritti dal revisore della plan-eng-review, giro 1):** X1 + X2 come
  scritti sotto, sui Rocket piccolo e grande. Operazioni totali nelle FPGA (copie e letture anticipate comprese) e
  FPGA più carica, contro il chip originale:
  | chip | F = 2 | F = 4 | F = 8 |
  |---|---|---|---|
  | Rocket piccolo (12.477 operazioni; 13.545 dopo X1) | 1,13 volte; più carica 7.231 (ideale 6.238); 177 parole | 1,30; 4.928 (3.119); 682 | 1,57; 4.691 (1.560); 1.253 |
  | Rocket grande (32.565; 35.532 dopo X1) | 1,16; 19.604 (16.282); 863 | 1,38; 13.931 (8.141); 2.065 | 1,56; 12.915 (4.071); 3.490 |
  **Il limite è il gruppo di memorie legate**, che non si divide: 4.428 operazioni sul piccolo, 12.847 sul grande (i
  coni delle scritture e degli indirizzi `A*`, cioè i `next` dei registri degli indirizzi, di 4 e 8 memorie in
  catena). Nessuna FPGA può portare meno di questo, qualunque divisione faccia KaHyPar. **Questi due chip stanno in
  una FPGA sola**: per loro F > 1 serve solo a provare che il compilatore fra FPGA è giusto, non a guadagnare tempo.
  I chip per cui servono più FPGA sono il Rocket a 64 core (T6) e lr10: sul 64 core il cono più grande è 39.525
  operazioni contro circa 207.000 per FPGA a F = 8 (MISURATO dal revisore, giro 1; il vertice unito con le memorie lo misura il passo), quindi lì il
  limite non morde, e X1 aggiunge il 9,1% (da 1.517.711 a 1.655.839 operazioni, MISURATO dal revisore).
  Il primo prototipo (prima della revisione) non faceva X1 e dava numeri troppo bassi (sul grande a F = 8 copie
  14,1%, FPGA più carica 5.333): era sbagliato, corretto qui (rilievo 1 dei due revisori).
- **Verificato (MISURATO dal revisore della plan-eng-review, prototipi in `/tmp/per7`):** X1 è giusto: 1.500 circuiti a
  caso (catene, più scritture, profondità non potenze di 2, letture non anticipabili), 3.699 letture anticipate, 0
  differenze con l'interprete; Rocket piccolo 2.000 cicli e grande 300 uguali; 6 guasti presi. X3 + X4 con i pozzi
  divisi a caso fra 2-4 FPGA: 300 circuiti, 1.078 registri scambiati, 0 differenze; guasti presi. Il revisore esterno
  ha rifatto X1 da solo: Rocket piccolo 2.000 cicli e grande 1.000 uguali.
- **Verificato (MISURATO):** i coni dei pozzi si sovrappongono molto: la somma delle loro grandezze è 16,3 volte le
  operazioni sul Rocket piccolo e 27,5 sul grande (`/tmp/t7/coni.py`, scratch). Per questo la copia va contata, non
  supposta piccola.
- **Verificato (MISURATO):** sul Rocket a 64 core (62 MB di FNX-IR) il prototipo finisce la memoria (MemoryError sotto
  `ulimit -v` 8 GB) perché tiene i coni come insiemi Python: il codice vero usa una forma compatta (X2), e c'è il piano
  B del progetto (Rocket a 32 core).
- **Verificato (lettura dei contratti):** FNX-IR §1: le memorie partono a 0, una lettura fuori misura dà 0, una
  scrittura fuori misura si ignora, le scritture si applicano nell'ordine del testo. ISA §5-6: `XSEND`, tabella degli
  scambi, padrone e copie fra FPGA esistono già, e i due modelli (Python e C++) li eseguono e li provano (prove di
  `test_modello.py` con F = 2; `test_fuzz.py` del C++ con 2-6 caselle). Il compilatore oggi fa solo F = 1.
- **NON verificato:** che la copia resti così bassa sul Rocket a 64 core (lo misura il passo); il tempo dello scambio
  t_x (lo misura la fase 3a); la qualità del calendario quando i registri arrivano dallo scambio (lo misura il passo).

**Revisioni del piano:** giro 1: plan-eng-review completa (`gstack/14-plan-eng-review-fra-fpga.md`: 0 critici, 1 alto,
2 medi, 4 bassi) e revisore esterno nuovo (NON PULITO, 1 alto: lo stesso rilievo 1). Tutti corretti qui.

## 1. Cosa fa
Compila un chip per F FPGA (F = 2, 4, 8; F = 1 resta il compilatore di oggi, senza nessun cambio): divide il chip fra
le FPGA con la copia della logica che serve a più FPGA, compila ogni FPGA con il compilatore di oggi, aggiunge gli
`XSEND` dei registri che servono ad altre FPGA, unisce tutto in un solo programma (`F` > 1, tabella `scambi`), e conta
le parole scambiate per ogni coppia di FPGA. Lo stato per nome deve restare uguale all'interprete della fase 1 a ogni
ciclo, come per F = 1.

## 2. Le scelte

**X1. Letture anticipate come trasformazione del FNX-IR (`compilatore/anticipa.py`).** Prima della legalizzazione, solo
con F > 1. Per ogni lettura `d = memr M A` il cui indirizzo non dipende da un ingresso del chip:
- un registro nuovo `D` (interno, largo come M, valore iniziale 0: al ciclo 0 tutte le memorie valgono 0, FNX-IR §1,
  quindi la lettura del ciclo 0 dà 0 anche fuori misura);
- `next(D)` = il dato che la lettura avrà al ciclo dopo: `memr M A*`, dove `A*` è il cono dell'indirizzo copiato con
  ogni registro sostituito dal suo `next` e ogni lettura anticipata sostituita dal `next` del suo `D` (così le catene
  di memorie del T2 funzionano da sole); la copia di ogni operazione si fa **una volta sola** e serve a tutte le
  letture (meno 3,4% di operazioni sul piccolo e 8,0% sul grande rispetto a una copia per lettura, MISURATO dal
  revisore, rilievo 3); poi, per ogni scrittura di M **nell'ordine del testo**,
  `dato = mux(en_p & (ind_p == A*) & (A* < profondità), dato_p, dato)`, con `ind_p` e `A*` estesi con zeri alla
  larghezza più grande se sono diversi (FNX-IR lo permette, `eq` vuole la stessa larghezza; tagliare alla più piccola
  sbaglia in 91 circuiti su 1.500, MISURATO dal revisore, rilievo 2) (le scritture del ciclo vanno prima della lettura
  del ciclo dopo; una scrittura fuori misura si ignora, quindi non deve passare);
- ogni uso di `d` diventa un uso di `D`.
Una lettura con un ingresso nell'indirizzo non si anticipa: chi la legge resta nella FPGA della memoria (X2). Sui chip
delle prove non ce ne sono (MISURATO, `letture-anticipate.txt`). Si anticipa ogni lettura anticipabile, non solo quelle
tagliate dalla divisione (più semplice e provabile da sola; il costo si misura; anticipare solo le tagliate è la voce B).
Prova da sola: il FNX-IR trasformato, nell'interprete della fase 1, dà gli stessi registri, memorie e uscite
dell'originale a ogni ciclo, e ogni `D` vale la lettura originale.

**X2. Divisione fra FPGA con copia (`compilatore/dividi_fpga.py`), come RepCut.** Sul FNX-IR dopo X1:
- **vertici** = pozzi: ogni registro (con il cono del suo `next`), ogni memoria (con i coni delle sue scritture e
  degli indirizzi `A*` delle sue letture anticipate), ogni uscita (con il suo cono). I coni si fermano ai registri e
  agli ingressi. Un pozzo il cui cono contiene una lettura di M non anticipata si unisce al vertice di M;
- **peso** di un vertice = somma, sulle operazioni del suo cono, di 1 / (numero di coni che la contengono): la somma
  dei pesi è il numero delle operazioni, e una FPGA porta il suo peso più le copie;
- **iperarchi:** (a) per ogni insieme di pozzi che condividono operazioni, un iperarco con peso = numero di quelle
  operazioni (tagliarlo vuol dire copiarle); (b) per ogni registro letto da altri pozzi, un iperarco fra il suo pozzo
  e i lettori, con peso = alfa × parole di 16 bit (tagliarlo vuol dire scambiarlo). Alfa = 1 (*deciso da Claude, da
  rivedere*: una copia costa cicli del core in ogni Vcycle, una parola scambiata costa banda dell'host, che sul ciclo
  di 35,96 µs pesa poco; il passo misura anche alfa = 0,25 e 4);
- KaHyPar 1.3.7 non modificato, stessa configurazione della fase 1 (km1, `km1_kKaHyPar_sea20.ini`), epsilon 3%, seme 1;
  ordine fisso di vertici e iperarchi (niente insiemi Python nell'ordine: il prototipo cambiava fra due corse);
- **forma compatta** per i chip grandi: per ogni operazione la lista dei pozzi che la contengono si calcola una volta
  per pozzo con un array di marcature (numpy), e gli iperarchi (a) si raggruppano per insieme di pozzi con un
  dizionario di tuple; la memoria si misura sul Rocket a 64 core prima di andare avanti.
Ogni registro ha un padrone: la FPGA del suo pozzo (ISA §6). Ogni ingresso del chip va a tutte le FPGA che lo leggono; un ingresso che nessuna FPGA legge va nella FPGA 0 (ISA §6
vuole un posto per ogni parola; rilievo 4).

**X3. Una FPGA = un FNX-IR suo, compilato dal compilatore di oggi.** Per ogni FPGA g si scrive un FNX-IR con le
operazioni dei suoi coni (le copie comprese), i suoi registri, memorie e uscite; ogni registro letto in g ma con il
padrone altrove diventa un ingresso `x:NOME` della stessa larghezza. Si compila con `compila.compila_k` come oggi
(legalizzazione, LUT, bilanciamento, divisione fra core, calendario, registri), con due aggiunte piccole:
- `compila_k(..., esporta={parola di stato: casella})`: per ogni parola esportata, un nodo `xinvio` nel core del padrone
  che legge il `next` della parola e la manda con `XSEND #casella` (stesse regole di tempo di un `copia`: `t + L` ≤
  VCPL);
- gli ingressi `x:NOME` sono posti scritti dallo scambio, non dall'host: nell'unione (X4) diventano destinazioni della
  tabella `scambi` e posti copia del registro, con il valore iniziale del registro in `init` (lo scambio arriva solo fra
  due Vcycle: prima del primo la copia deve già valere R_0).

**X4. Unione (`compilatore/compila_fpga.py`).** Gli F programmi diventano uno: stessi NX, NY (lo stesso k per tutte
le FPGA, perché l'ISA ha un solo NX × NY), VCPL = il più grande, W = la più grande (oggi W dipende dalla memoria più grande del pezzo, `compila.py`
`parole_per_core`), core con il campo `fpga`; `scambi` = per (FPGA del
padrone, casella) la lista dei posti di `x:NOME` (parola giusta) in ogni altra FPGA; `registri`: padrone nella sua FPGA,
copie = quelle dentro la sua FPGA più una copia per ogni core che tiene `x:NOME` altrove (completata con i posti del
padrone per le parole che quel core non legge, come per F = 1); `ingressi`, `uscite`, `memorie` con la loro FPGA.
Caselle numerate da 0 per FPGA (al più 65.536, campo `#slot`). Il controllo è il caricamento di `modello_rif`
(tutti i controlli dell'ISA), poi l'esecuzione.

**X5. Scelta di k.** Per F dato: k della serie 1, 2, 4, ... fino a 256 per tutte le FPGA, e il più piccolo con VCPL al
più 1,05 volte il migliore (la regola di C5a).

**X6. Conti dello scambio (per T8).** Per ogni coppia (da, a): parole di 16 bit per Vcycle; totale; il massimo che entra
ed esce da una FPGA. Il tempo di scambio t_x resta un parametro di T8 (0, 2, 5, 10 µs) finché la fase 3a non lo misura.

## 3. Prove (regola: nessuna prova senza un errore che prenderebbe)
1. `test_anticipa.py`: i 27 casi di `test_memorie.py` della fase 1 e circuiti a caso con memorie (letture in catena,
   più porte di scrittura sullo stesso indirizzo, indirizzi fuori misura, letture che non si anticipano), trasformati
   con X1 e confrontati con l'originale nell'interprete a ogni ciclo (registri, memorie, uscite, e `D` = lettura
   originale); Rocket piccolo 2.000 cicli. Fra i circuiti a caso anche indirizzi di lettura e scrittura di
   larghezze diverse.
2. `test_compila_fpga.py`: i 35 casi della fase 1 compilati con F = 2, 4, 8 (dove hanno abbastanza pozzi) ed eseguiti
   in `modello_rif` e nel modello C++ (`DOPPIO`), stato per nome uguale all'interprete a ogni ciclo; in più circuiti a
   caso con valori iniziali dei registri diversi da 0 (i Rocket non ne hanno: senza questi il guasto "copia senza
   `init`" non si vede, rilievo 5) e una divisione dei pozzi anche a caso; nessun registro con
   padrone in due FPGA; caselle scritte una volta.
3. Rocket piccolo e grande con F = 2, 4, 8 nel modello C++ (`corri`): 24.000 e 26.000 cicli, sha256 dello stato per
   nome uguale all'interprete a ogni ciclo, programma di prova giusto (0xC0FFEE01). PicoRV32 con F = 2 col banco reattivo.
4. Guasti (ognuno deve far fallire una prova): `D` con valore iniziale 1; indirizzi tagliati alla larghezza più
   piccola; scritture del bypass in ordine inverso;
   bypass senza il controllo "fuori misura"; registro dell'indirizzo letto al posto del suo `next`; catena di letture
   non sostituita; `XSEND` tolto; casella sbagliata; copia senza `init`; peso di copia ignorato (una FPGA vuota);
   lettura non anticipabile lasciata in un'altra FPGA; una parola di un ingresso del chip non mandata a una FPGA che la
   legge.
5. Misure (`risultati/fra-fpga.txt`): per Rocket piccolo e grande F = 1, 2, 4, 8; per il Rocket a 64 core F = 4 e 8
   (con F = 1 e 2 sono circa 2 milioni di istruzioni, più di 4.096 per core anche a k = 256: STIMATO dal revisore,
   rilievo 6; si prova comunque F = 2 e si scrive perché non sta); operazioni prima e dopo
   X1, copie, k scelto, VCPL, parole scambiate per coppia, tempo del compilatore, memoria di picco.

## 4. Rischi e catena (tutte a 0 €)
- **Memoria sul Rocket a 64 core** (in fase 1 k = 8 superava 10,7 GB): forma compatta di X2 e una FPGA compilata alla
  volta. B: Rocket a 32 core per i numeri a 8 FPGA (piano B di PROGETTO T7).
- **Gruppo di memorie che non si divide** (limite sui chip piccoli, sopra): non tocca il 64 core e lr10. Se un chip
  grande avesse un gruppo più grande di una FPGA divisa per F: B: per ogni lettura scegliere fra anticiparla (il cono
  `A*` va con la memoria) e tenere con la memoria chi legge il dato (va con la memoria il cono di chi legge), il più
  piccolo dei due; C: scritture ritardate di un ciclo con il loro bypass (dato, indirizzo e abilitazione come registri
  dello scambio).
- **Troppe copie** (1,56 volte a F = 8 sui Rocket piccoli; sul 64 core da misurare): B: alfa ed epsilon diversi,
  misurati; C: anticipare solo le letture tagliate (meno operazioni); D: vertici più grossi (pozzi uniti per modulo
  RTL prima di KaHyPar); E: la voce D del progetto (copia anche fra core).
- **VCPL peggiore perché i registri dallo scambio arrivano solo a inizio Vcycle:** atteso piccolo (sono valori del
  ciclo prima, pronti dal ciclo 0); si misura contro F = 1 con lo stesso k.
- **Un chip che non si anticipa** (ingresso nell'indirizzo): la memoria tira con sé chi legge; resta corretto, solo
  meno bilanciato.

## 5. Stima (da senior, lavoro per lavoro, STIMATO)
Base: i passi già fatti della fase 2 (MISURATO, `REGISTRO-GSTACK.md`): C5a 1 h stimata, 125 min veri con le
revisioni; C5 1,5 h, 152 min; T4 6 h stimate, 44 min di codice più 3 h 35 min di revisioni. Le stime del codice erano
troppo alte, quelle delle revisioni troppo basse: qui le separo.
| Lavoro | Stima | Motivo |
|---|---|---|
| X1 `anticipa.py` + prova 1 | 1 h | trasformazione di un grafo già noto, prova con l'interprete esistente |
| X2 `dividi_fpga.py` (forma compatta) | 1 h | il prototipo c'è; la forma compatta e l'ordine fisso sono il lavoro nuovo |
| X3-X4 sotto-circuiti, `xinvio`, unione | 1,5 h | tocca il calendario e il formato del programma: la parte che si rompe |
| Prove 2-4 e guasti | 1 h | riuso di `test_compila_fase1`, `prova_rocket_cpp` e `test_guasti` |
| Misure (prova 5) | 1,5 h | corse lunghe sui Rocket (circa 2 min l'una nel C++); sul 64 core solo X1 prende 91 s e
2,7 GB (MISURATO dal revisore), e la divisione e 4-8 compilazioni di circa 200.000 operazioni l'una sono di più |
| Revisioni (review completa e revisore esterno, 3-5 giri) | 3 h | come T4 |
| **Totale** | **9 h** (codice 6 h, revisioni 3 h) | fascia mezza-doppia: 4,5-18 h |
Se il tempo vero esce dalla fascia, il codice si rivede da capo (regola del progetto).

## 6. Cosa non cambia
F = 1: nessun cambio di comportamento (X1 non si applica; `esporta` vuoto). Tutte le prove di oggi devono restare uguali.
````

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | codex (not installed) / native fallback | Independent 2nd opinion | 3 | unavailable | nessun revisore completato in questa skill (lo lancia la sessione principale) |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 3 | issues_open | 6 issues (0 CRITICI, 0 ALTI, 0 MEDI, 6 BASSI), 0 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable (non installato; agente Plan non offerto al sotto-agente). Il revisore esterno indipendente lo lancia la sessione principale.
- **VERDICT:** NOT CLEARED — eng review required (issues_open: 6 rilievi bassi da correggere; per la regola del progetto il giro è pulito, perché ci sono zero critici e zero alti provati).

NO UNRESOLVED DECISIONS

## Revisore esterno (giro 2) e correzioni
- Revisore esterno nuovo lanciato dalla sessione principale (solo file e domanda): **PULITO**, 0 critici, 0 alti, 0
  medi, 2 bassi. Ha rifatto tutti i numeri della tabella (uguali a ogni corsa), `A*` condiviso (−3,4% e −8,0% esatti),
  X1 da solo su 800 circuiti suoi (0 differenze, 5 guasti presi), 0 letture non anticipabili sui FNX dei Rocket.
  Rilievi: (1) sul piccolo il limite è una lettura sola (4.365 su 4.428; grande 9.144): scritto nel piano, voce B e C
  corrette; (2) la descrizione del modo `x0` di `misura_copia_fpga.py` era sbagliata: corretta.
- Rilievi 1-6 di questa plan-eng-review: tutti corretti nel piano. Misura del 64 core rifatta dalla sessione principale
  con i programmi portati nel repo: stessi numeri (`risultati/copia-fpga.txt`).
