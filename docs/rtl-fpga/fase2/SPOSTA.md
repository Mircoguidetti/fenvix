# Piano T6, voce C: calendario e spostamento di istruzioni fra core (17/12/2026, giro 4)

Voce C di COMPILATORE.md §5 ("priorità con la rete, spostamento di istruzioni fra core vicini, +1 g"). Prima di
scrivere codice si è misurato quanto può guadagnare (§1). Il risultato cambia il lavoro: sui Rocket di prova (piccolo,
grande) il calendario di oggi è già vicino al minimo, sul 64 core no. Il piano è quindi: prima due prototipi di analisi
con un criterio di stop (§3), poi il codice vero solo per quello che i prototipi dimostrano (§4).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, 17/12, `analisi/limite_calendario.py`, uscita in `risultati/limite-calendario.txt`):** per
  ogni FPGA, tre limiti sotto i quali nessun calendario può scendere con la stessa divisione e gli stessi nodi
  (`cammino`, `carico`, `core`: §1). Un `assert` controlla che il VCPL di oggi non sia mai sotto un limite (mai
  scattato). Il revisore esterno del giro 1 ha provato i limiti contro l'ottimo vero (ricerca esaustiva) su 400 grafi
  piccoli a caso: 0 violazioni.
- **Verificato (MISURATO, stessa uscita):** i numeri della tabella del §1, compreso il 64 core F 8 k 256 (corsa di
  2.359 s); `analisi/collo_core.py` per il contenuto del core collo.
- **NON verificato:** il guadagno dei due prototipi (§3 è STIMATO, lo misurano i prototipi); la causa del +43% della
  FPGA lenta del 64 core (rete o priorità: lo dice il prototipo P1).

## 1. I dati che decidono
Per ogni core, il problema "un nodo per ciclo, ogni nodo ha una testa (il primo ciclo in cui può partire, dal cammino
più lungo dalle sorgenti) e una coda (il cammino più lungo fino alla fine, con la sua durata)" ha un minimo esatto con
la regola di Jackson (a ogni ciclo il nodo libero con la coda più lunga; esatto perché ogni nodo dura un ciclo e le
teste sono intere: è il caso a durate unitarie di 1|r_j|L_max, risolto dalla schedula di Jackson). Nessun calendario
vero scende sotto il massimo di questi minimi sui core (`core`), né sotto il cammino più lungo (`cammino`), né sotto
il core con più nodi (`carico`). La rete del toro non è contata: i limiti restano validi, sono solo meno stretti.

| circuito (FPGA con il VCPL più alto) | VCPL di oggi | cammino | carico | core (Jackson) | VCPL / limite |
|---|---|---|---|---|---|
| Rocket piccolo F 1 k 64 | 1.232 | 1.164 | 342 | 1.221 | 1,01 |
| Rocket grande F 1 k 128 | 1.465 | 1.309 | 452 | 1.377 | 1,06 |
| Rocket grande F 1 k 256 | 1.421 | 1.335 | 273 | 1.369 | 1,04 |
| Rocket grande F 2 k 64 | 1.496 | 1.295 | 504 | 1.369 | 1,09 |
| Rocket grande F 8 k 8 | 2.427 | 1.543 | 1.568 | 2.271 | 1,07 |
| Rocket grande F 8 k 32 | 1.906 | | | 1.868 (limite più alto) | 1,02 |
| **64 core F 8 k 256, FPGA 3** | **3.394** | 1.655 | 1.241 | **2.373** | **1,43** |
| 64 core F 8 k 256, le altre 7 | 2.521-2.734 | 1.470-1.714 | 1.160-1.245 | 2.282-2.371 | 1,10-1,15 |

(tutto MISURATO.) Ne seguono tre cose:
1. **Rocket piccolo e grande: un calendario migliore con la stessa divisione guadagna al più l'1-9%.** Per lo
   spostamento il dato è meno netto: con il doppio dei core (grande F 1, k 128 → 256, due divisioni KaHyPar diverse,
   non uno spostamento mirato) il limite `core` resta quasi uguale (1.377 → 1.369); l'insieme critico del core collo
   è un blocco di nodi con code lunghe (k 256: 49 nodi, quasi tutti `SHL`/`SHR`/`OR`, dal ciclo 372 al 420; MISURATO,
   `collo_core.py`). Il cammino non è un tetto fisso: dipende dagli invii, quindi dalla divisione (revisore del giro
   2, MISURATO: grande con k 1 cammino 1.141, con k 128 1.309). Sui Rocket di prova la voce C viene dopo il 64 core.
2. **64 core, FPGA 3: il calendario è il 43% sopra il minimo** (3.394 contro 2.373). Qui un calendario migliore può
   guadagnare fino a 1.021 cicli su quella FPGA, e il VCPL del 64 core scenderebbe da 3.394 al massimo delle altre
   FPGA (2.734), cioè −19%. Questo è il guadagno più grande disponibile oggi sul circuito che conta.
3. **64 core, tutte le FPGA: il limite `core` (2.282-2.373) è molto sopra il cammino (1.470-1.714) e il carico
   (1.160-1.245).** Lo stesso succede sulle FPGA lente dei Rocket di prova (grande F 8 k 8, FPGA 2: `core` 2.271
   contro cammino 1.543; nelle 21 FPGA dei Rocket misurate il limite più alto è sempre `core`, in una pari con
   `carico`): il limite `core` sopra il cammino non è una cosa solo del 64 core. Spostare nodi urgenti fra core può
   abbassarlo. Più core non è la strada facile: a k 256 il compilatore si ferma per una scelta (K_MAX = 256, *deciso
   da Claude, da rivedere*, `compila.py:24-27`, cambiabile con `k_max` e `mgen.py --k-max`), e sul Rocket grande
   k 128 → 256 non ha abbassato il limite (punto 1).

## 2. Ordine
P1 (calendario della FPGA 3), poi P2 (spostamento), poi il codice vero di quello che passa il criterio. Prima P1
perché il guadagno è più grande, è misurato come limite e non cambia la divisione. *Deciso da Claude, da rivedere.*

## 3. Prototipi (analisi, non nel compilatore)
Per non ricompilare il 64 core (2.359 s) a ogni prova, una corsa sola salva su disco (`pickle`, in `/tmp`) gli
ingressi di `pianifica` (W, divisione, L, esporta) della FPGA 3 e di una FPGA normale (la 6, VCPL 2.734); i
prototipi lavorano su quelli in pochi minuti. Programma: `analisi/salva_fpga.py`.

- **P1. Perché la FPGA 3 è al +43% (2 h).** Cosa si sa già: in `risultati/attese.txt` (versione vecchia di
  `attese.py`, ma la differenza è di 1 ciclo sul Rocket grande) la perdita più grande della catena critica della
  FPGA 3 è un'attesa di 970 cicli **sullo stesso core 31** (pronto al ciclo 925, partito al 1.895), cioè il core 31
  occupato da altri nodi, non la rete; ed è proprio il core che dà il limite `core` 2.373. Il prototipo di calendario
  ripetuto (`calendario_ripetuto_prova.py`) sui Rocket guadagnava 0-0,5%, ma lì il margine era 1-9%. Varianti:
  (a) senza i vincoli della rete (collegamenti e arrivi ignorati): controllo che la rete non conti;
  (b) **avanti e indietro** (forward-backward improvement, la tecnica classica per i calendari a lista con risorse):
  un calendario all'indietro sul grafo rovesciato (stessi core, un nodo per ciclo, contributi rovesciati, almeno un
  ciclo su ogni arco come fa il calendario di oggi, testa di ogni nodo uguale alla sua durata; priorità del passo
  all'indietro: il tempo dell'ultimo calendario in avanti, prima il più tardo; deterministico) dà a ogni
  nodo l'ultimo ciclo in cui può partire tenendo conto dei core occupati **dopo** di lui; il calendario in avanti usa
  come priorità quell'ultimo ciclo (prima chi deve partire prima), si ripete qualche volta e si tiene il migliore.
  È diverso da oggi: la priorità di oggi è la coda `prio`, che ignora i core occupati (revisore del giro 2: le code
  di Jackson sono proprio `prio`, quindi una variante "con le code di Jackson" sarebbe il calendario di oggi);
  (c) il calendario ripetuto di `calendario_ripetuto_prova.py` sulla FPGA 3, per confronto.
  **Criterio:** se la variante (b) o la (c) porta la FPGA 3 almeno il 6% sotto 3.394 (al più 3.190) nel prototipo, si
  scrive nel compilatore (§4); altrimenti P1 si chiude e lo si scrive con i numeri. La (a) non conta per il criterio:
  ignora la rete, quindi il suo calendario non è valido; serve solo a sapere quanto pesa la rete.
  Dato del revisore del giro 3 (MISURATO con un suo prototipo di (b), non nel repo): Rocket grande F 8 k 8, FPGA 1
  (rapporto 1,40) 1.361 → 1.175 (−14%); piccolo 1.232 → 1.230; grande F 1 1.465 → 1.455; 0,1-1,6 s per calendario.
- **P2. Spostamento (3 h).** Sulla FPGA 6 (e sulla 3 dopo P1): a ogni giro il core con il minimo di Jackson più alto,
  il suo insieme critico, si sposta **un gruppo alla volta** (catena di riporto, gruppo di una memoria, istruzione
  sola) verso il core dei suoi lettori o produttori con il minimo di Jackson più basso, si rifà il calendario vero e
  si tiene lo spostamento solo se il VCPL scende; al più N spostamenti provati (N scelto dal tempo di un calendario,
  misurato nel prototipo). Uno alla volta invece di blocchi da 64, perché un blocco con un solo spostamento dannoso
  si butterebbe tutto (rilievo dell'outside voice).
  **Criterio:** se il VCPL della FPGA scende almeno del 3% con un tempo di compilazione in più al massimo uguale a
  quello di oggi, si scrive nel compilatore; altrimenti P2 si chiude e si passa al piano B (§6).

### Risultati dei prototipi (17/12, MISURATO, `risultati/voce-c-prototipi.txt`, rifatto dopo la review)
- **P1 (`analisi/avanti_indietro_prova.py`, ogni calendario con il controllo vero dei registri):** FPGA 3 del 64 core
  3.394 → **3.212 (−5,4%)** con avanti e indietro (fermo dal giro 4 al 16; registri al più 1.158); (a) collegamenti
  ignorati 3.392: **la contesa sui collegamenti non è la causa** (gli arrivi e il ritardo degli invii restano, quindi
  non esclude tutta la rete); (c) calendario ripetuto −1,4% in 8 giri, −5,0% in 16. FPGA 6: −2,5%. Rocket grande
  F 8 k 8: FPGA 1 −13,7%, FPGA 2 (la più lenta) 0%.
- **Cosa tiene ferma la FPGA 3 (MISURATO, `analisi/pezzi_core.py`):** il core collo 31 ha 1.067 nodi, di cui 999
  `MUX` della lettura di una coda da 128 voci (`Queue128_BundleMap_14`): **un pezzo connesso di 1.023 nodi** (1.552
  archi interni; 21 nodi hanno più di un lettore, gli altri uno solo), che riceve 525 valori da fuori, 483 dal core 15. Mille
  nodi legati in un core escono uno per ciclo: è il limite.
- **P2 (`analisi/sposta_prova.py`), un gruppo per volta:** FPGA 3 −0,1% (spostare pochi `MUX` di un albero aggiunge
  invii sui suoi cammini e peggiora); Rocket grande F 8 k 8 FPGA 2 −7,4%. Quindi sul 64 core serve spostare alberi
  interi: **modo `alberi`** (pezzo connesso più grande del core collo tagliato in sottoalberi di al più S = 128 nodi,
  ognuno nel core più scarico da cui il collo si raggiunge in al più V salti). Una versione precedente (ogni
  sottoalbero nel core che gli manda più valori, non più nel programma) mandava tutto nel core 15 e peggiorava
  (numeri non salvati); con V = 0 (fra i core che mandano valori, con un punteggio di carico) nessun passo
  tenuto. Con V = 2, 4, 8: FPGA 3 **3.394 → 2.927 (−13,8%, V = 4)**, 3.086 (V = 2), 2.985 (V = 8), in 3 passi tenuti (2 con V = 8);
  FPGA 6 2.734 → **2.467 (−9,8%)**. Dopo pochi passi il core collo cambia e il suo pezzo non si taglia più bene.
- **P2 poi P1:** FPGA 3 con la divisione di P2 e poi avanti e indietro: 2.927 → 2.868 (−2,0%); in tutto 3.394 →
  2.868 (−15,5%).
- **Il 64 core intero:** il suo VCPL è il massimo delle 8 FPGA. Con P2 la FPGA 3 va a 2.927 e le altre restano a
  2.521-2.734 (e la 6 scende a 2.467 con P2), quindi il 64 core passa da 3.394 a **2.927 (−13,8%)** con la sola P2; lo
  misura il codice vero sulla compilazione intera.
- **Criteri (§3):** **P2 passato** (−13,8% e −9,8% contro il 3% richiesto, circa 6 s a passo). **P1 non passato alla
  lettera:** da sola −5,4% (il criterio chiedeva al più 3.190, è arrivata a 3.212), dopo P2 solo −2,0%. Per la regola
  del §3 P1 si chiude per ora e non entra nel compilatore; resta il prototipo, e si rimisura dopo P2 sulle 8 FPGA del
  64 core (è piccola, circa 60 righe, e su una FPGA del Rocket grande dava −13,7%). *Deciso da Claude, da rivedere.*
- Differenze dal §3 (scritte nei programmi): P2 sposta B gruppi alla volta con B che si dimezza invece di uno solo, e
  ha il modo `alberi` nato dalla misura; la variante (a) toglie solo i collegamenti, non gli arrivi; i valori S = 128 e
  V = 4 sono *decisi da Claude, da rivedere* (misurati solo sulle FPGA 3 e 6).
- **Prossimo passo:** piano del codice vero (§4) per lo spostamento di alberi in `compilatore/sposta.py`, con una
  plan-eng-review nuova, poi la misura del 64 core intero e il modello C++.

## 4. Il codice vero (solo dopo i criteri del §3), con i vincoli già trovati
Questi punti valgono per qualunque dei due entri nel compilatore:
- **Dove:** il calendario nuovo (P1) dentro `calendario._calendario`, spegnibile (`compila(..., cal_rete=...)`); lo
  spostamento (P2) in `compilatore/sposta.py`, una funzione `sposta(W, div, L, esporta, W_core) -> (div2, info)` che
  restituisce una `Divisione` nuova con `core` e `mem_core` coerenti (`compila.py:88` usa `mem_core`); `km1` resta
  quello di KaHyPar e `info` lo dice. Teste, code e Jackson stanno in un posto solo e `limite_calendario.py` li
  importa da lì.
- **Vincoli di ogni giro dello spostamento:** gruppi interi; parole di memoria per core ≤ W_core; solo i k core già
  usati, mai una casella vuota del toro; registri ≤ 2.048 (`_registri`) e programma ≤ P_MAX = 4.096 parole NOP
  compresi (`compila.py:96`): un giro che li supera si butta.
- **Quale k (rilievo dell'outside voice):** `compila_k` non sa se il suo k è quello scelto. Regola: la scansione dei
  k resta com'è, senza spostamento; poi una compilazione finale del k scelto con lo spostamento. Con F > 1
  (`compila_fpga.tutte`) lo stesso: scansione senza, finale con.
- **Con F > 1 conta solo la FPGA più lenta:** lo spostamento si fa sulla FPGA con il VCPL più alto; se dopo un'altra
  diventa la più lenta, si passa a quella; ci si ferma quando la più lenta non scende più.
- **Spegnibile e uguale a oggi da spento:** `sposta=False` dà il programma di oggi bit per bit (test); `mgen.py
  --senza-sposta`.
- **Deterministico:** nessun numero a caso; core e gruppi visitati in ordine (`sorted`); a parità il core di numero
  più basso.

## 5. Lavori e stima da senior
| lavoro | ore | motivo |
|---|---|---|
| A. `limite_calendario.py`, `collo_core.py` e misure del §1 | 3 (fatto) | due passate sul grafo e Jackson per core; corsa del 64 core |
| B. `salva_fpga.py` e una corsa del 64 core | 1 + corsa da 40 min | salvare gli ingressi di `pianifica` |
| C. P1 | 2 | due varianti del calendario su un grafo salvato |
| D. P2 | 3 | un giro semplice, uno spostamento alla volta |
| E. review e revisore sui prototipi | 2 | |
| F. codice vero di quello che passa (per ognuno) | 8-12 | codice 3-4, prove e guasti 4, misure e modello C++ 1-2, review 2 |
Prototipi: circa 8 ore (1 giorno) più le corse. Il codice vero si stima di nuovo con i numeri dei prototipi.

## 6. Piano B (catena, dalla meno cara)
- **B. Divisione con pesi:** KaHyPar (così com'è) con peso più alto sui nodi urgenti del primo calendario; +1 g.
- **C. Voce D di COMPILATORE.md §5:** divisione con pesi sugli archi del cammino critico (meno invii sul cammino);
  è la voce che attacca il `cammino` (il cammino dipende dagli invii, §1 punto 1); serve quando il limite `core`
  è sceso vicino al cammino; +1 g.
- **D. Voce E:** copia di logica fra core, +7-14 g.
Tutte a 0 €.

## 7. Prove del codice vero (quando ci si arriva)
1. 300 circuiti a caso con la funzione accesa, uguali all'interprete; spenta, programma uguale a oggi bit per bit.
2. Divisioni a caso legali (gruppi a caso spostati rispettando gruppi e memoria) su 300 circuiti, uguali
   all'interprete: il resto del compilatore accetta qualsiasi divisione legale.
3. Il guadagno c'è davvero: su almeno un circuito di prova costruito apposta (un core con un blocco di nodi urgenti
   e core vicini liberi) il VCPL scende; "mai peggio" da solo non prova niente perché è vero per costruzione.
4. Gruppi interi, `mem_core` uguale al core delle `LLD`/`LST` di ogni memoria, parole per core ≤ W_core.
5. Deterministico; bordi: k = 1 (niente da spostare, stesso programma), circuito vuoto, giro oltre P_MAX (forzato
   con un P_MAX piccolo in prova) buttato.
6. Casi della fase 1 e `test_compila_fpga.py` accesi.
7. Guasti: gruppo spezzato, memoria oltre il limite, `mem_core` non aggiornato, divisione peggiore tenuta, giro con
   registri o P_MAX oltre il limite tenuto, casella vuota del toro: tutti presi.
8. Modello C++ (`modello/prova_rocket_cpp.py`) sul Rocket grande F 1 e F 8: uguale all'interprete per 2.000 cicli.

## Revisione del giro 1 (17/12)
- **plan-eng-review (completa):** rilievi A1 (P_MAX non controllato nel giro), A2 (`mem_core` da aggiornare), A3
  (`km1` di KaHyPar), A4 (tempo sul 64 core), C1 (Jackson in due copie), C2 (ordine deterministico): tutti presi nel
  §4. Decisioni *di Claude, da rivedere* (punti di approvazione della skill: raccomandazione scelta).
- **Outside voice della skill (Claude, nativo; Codex non installato):** 2 Critical, 3 High, 2 Medium, 1 Low.
  Presi: file dei risultati mancante (scritto ora); tetto sbagliato (sui Rocket di prova `carico` e più core
  smentiscono il guadagno: vero, MISURATO con k 256, §1 punto 1); prima un prototipo con criterio di stop (§3);
  k scelto (§4); con F > 1 conta solo la FPGA più lenta (§4); "vicini nei dati non aggiunge invii" falso (tolto);
  giri troppo grossi (uno spostamento alla volta); "mai peggio" non prova niente (prova 3 nuova). Non presa la
  conclusione "rimandare tutto": il 64 core, misurato dopo, ha un margine del 43% sulla FPGA 3 e limiti `core` molto
  sopra il cammino su tutte le FPGA (§1).
- **Revisore esterno giro 4 (nuovo, sulle correzioni del giro 3):** PULITO; 2 BASSO ("tranne una dove è
  `carico`" era un pari; "sotto 3.190" contro "almeno il 6%" differivano di un ciclo): corretti senza altra rilettura.
- **Revisore esterno giro 3 (nuovo):** PULITO; M1 MEDIO (§1 punto 3 e §6 C dicevano che sui Rocket il tetto è il
  cammino, ma anche lì il limite più alto è `core`) → riscritti; M2 MEDIO (il criterio di P1 valeva anche per (a),
  che non è un calendario valido) → criterio solo per (b) e (c); B1 BASSO (K_MAX è una scelta) → scritto; B2 BASSO
  (priorità del passo all'indietro non detta) → scritta.
- **Revisore esterno giro 2 (nuovo):** NON PULITO: A1 ALTO (la variante (b) di P1 "code di Jackson" è il
  calendario di oggi, provato: stessi tempi su un pickle di prova) → (b) ora è avanti e indietro; M1 MEDIO (il
  cammino dipende dalla divisione, k 1 1.141 contro k 128 1.309) → §1 punto 1 riscritto; M2 MEDIO (non citati
  `attese.txt` e `calendario_ripetuto_prova.py`) → citati in P1; B1 BASSO (zone senza decisione nei criteri) → un
  solo valore per criterio. Il revisore ha anche provato `salva_fpga.py`: VCPL salvato uguale a quello rifatto dai
  pickle.
- **Revisore esterno giro 1 (nuovo, solo file e domanda):** PULITO; 1 MEDIO (file dei risultati mancante: scritto), 2 BASSO
  ("non aggiunge invii" falso: tolto; "il cammino non si accorcia" falso: tolto).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | Claude subagent (nativo; Codex non installato) | Independent 2nd opinion | 1 | completed (in-host) | 2 Critical, 3 High, 2 Medium, 1 Low; presi tutti tranne "rimandare tutto" (smentito dal 64 core) |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 1 | issues_open → corretti | 6 issues (A1-A4, C1, C2), 0 critical gaps; poi 4 giri di revisore esterno nuovo: PULITO, NON PULITO (1 ALTO), PULITO, PULITO |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** outside voice di Claude nativo (Plan, entro i 5 minuti), completato; Codex non installato.
- **VERDICT:** ENG pronta per i prototipi P1 e P2 (§3); il codice vero passa da una plan-eng-review nuova con i numeri dei prototipi.

NO UNRESOLVED DECISIONS
