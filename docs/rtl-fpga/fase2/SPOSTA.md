# Piano T6, voce C: calendario e spostamento di istruzioni fra core (17/12/2026, giro 7)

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
- **Verificato (MISURATO, 17/12, codice vero, §4 "Risultati del codice vero"):** 64 core F 8 da 3.394 a 2.927 con il
  modello C++ uguale all'interprete per 300 cicli; Rocket grande: nulla a F 1 e F 2, −0,8% a F 8 con k 32 (il k della
  scansione), −14,2% a F 8 con k 8; Rocket piccolo: nulla a F 1, −1,2% a F 2, −6,4% a F 8.
- **Verificato (MISURATO, §3 risultati, `risultati/voce-c-prototipi.txt`, `analisi/pezzi_core.py`):** i prototipi
  (P1 −5,4%, P2 −13,8% sulla FPGA 3 del 64 core); la causa del +43%: il core 31 tiene un albero di 999 MUX (non la
  rete: ignorando i collegamenti il VCPL resta 3.392).
- **NON verificato:** il tempo di `LUT.fondi` + `dividi` per FPGA spostata da solo (si è misurato solo il tempo totale
  della compilazione); perché sul Rocket grande F 8 k 32 lo spostamento guadagna poco (non si è analizzato il suo core
  collo); se il calo di Vcycle/s del modello C++ sul 64 core (6,0 → 5,2) è rumore (una corsa sola).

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
  2.521-2.734 (e la 6 scende a 2.467 con P2, solo nel prototipo: il codice vero sposta solo la FPGA più lenta, e la 6
  resta a 2.734), quindi il 64 core passa da 3.394 a **2.927 (−13,8%)** con la sola P2; misurato poi con il codice
  vero sulla compilazione intera (§4, "Risultati del codice vero").
- **Criteri (§3):** **P2 passato** (−13,8% e −9,8% contro il 3% richiesto, circa 6 s a passo). **P1 non passato alla
  lettera:** da sola −5,4% (il criterio chiedeva al più 3.190, è arrivata a 3.212), dopo P2 solo −2,0%. Per la regola
  del §3 P1 si chiude per ora e non entra nel compilatore; resta il prototipo, e si rimisura dopo P2 sulle 8 FPGA del
  64 core (è piccola, circa 60 righe, e su una FPGA del Rocket grande dava −13,7%). *Deciso da Claude, da rivedere.*
- Differenze dal §3 (scritte nei programmi): P2 sposta B gruppi alla volta con B che si dimezza invece di uno solo, e
  ha il modo `alberi` nato dalla misura; la variante (a) toglie solo i collegamenti, non gli arrivi; i valori S = 128 e
  V = 4 sono *decisi da Claude, da rivedere* (misurati solo sulle FPGA 3 e 6).
- **Prossimo passo (aggiornato 17/12):** codice vero scritto, rivisto e misurato (§4, "Risultati del codice vero").
  Dopo: rimisurare P1 dopo P2 sulla FPGA 3 del 64 core (ora 2.927) e guardare il nuovo collo.

## 4. Il codice vero: lo spostamento di alberi (P2) nel compilatore (piano del 17/12, giro 5, corretto dopo outside voice e revisore)
P1 non entra (§3, risultati). Entra P2 nel modo `alberi` (S = 128, V = 4), che è quello misurato. Sul Rocket grande
F 8 k 8, FPGA 2, il modo `alberi` (prima misurato solo nel modo "un gruppo per volta") dà 2.427 → 2.083 (−14,2%,
MISURATO 17/12, `risultati/sposta-g8_2-alberi.txt`, 4 passi tenuti); sulla FPGA 1 1.361 → 1.350 (−0,8%, MISURATO dal
revisore del giro 5).

**Forma.**
- `compilatore/sposta.py`, una funzione pubblica `sposta(W, div, L, esporta, prova, S=128, V=4, passi=8) ->
  (div2, info)`. `prova(div)` è la compilazione vera della divisione data e restituisce `(vcpl, piano)`: il Piano
  serve al passo dopo (Jackson e `taglia` lavorano su `piano.nodi`) e alla regola per tenere un passo; così un passo
  tenuto non rifà il calendario (outside voice 1, revisore B4). Se la divisione non sta (registri, P_MAX, memoria)
  `prova` solleva `ErroreCompila`/`ErroreCalendario` e il passo si butta.
- Ogni prova lavora su una `Divisione` nuova con una copia di `core` (il prototipo cambiava `div.core` sul posto):
  `div` di partenza non si tocca. `sposta` restituisce `core` cambiato, `mem_core` uguale (le memorie non si spostano
  mai); `km1` resta quello di KaHyPar e si segna `info['sposta']['km1_kahypar'] = True` (non descrive più la divisione
  compilata; outside voice 9).
- **Regola di un passo** (quella del prototipo, scritta qui): un passo si tiene se il VCPL scende, oppure resta uguale e
  scende il minimo di Jackson più alto. **Ci si ferma al primo passo buttato**, o quando non c'è nessun sottoalbero, o
  dopo `passi` passi. Il prototipo dimezzava S dopo un passo buttato: nelle corse misurate con V > 0 (FPGA 3 con V 2, 4, 8;
  FPGA 6 con V 4; Rocket FPGA 2 con V 2 e 4; FPGA 1 con V 2, 4, 8) nessun passo è stato tenuto dopo un passo buttato, quindi il dimezzamento e
  `S_MIN` non entrano (outside voice 4: stesso risultato, circa 60% di prove in meno). Con V = 0 la regola
  non regge: su g8_2 il passo 5 viene tenuto dopo 4 buttati (revisori dei giri 6 e 7); il codice usa V = 4.
- Dentro: `jackson(nodi)` (teste, code, minimo per core, insieme critico, come in `analisi/sposta_prova.py`) e
  `taglia(...)` (il modo `alberi` del prototipo, con le correzioni della review: gruppi interi, un gruppo mosso da un
  solo sottoalbero, memorie mai, core di arrivo solo fra i core già usati, nessun core a V salti → il sottoalbero
  resta). `analisi/limite_calendario.py` **non** cambia: la sua `limiti()` è un'altra funzione (restituisce cammino,
  carico e core, `fine` da 0, altri pareggi) e unirle obbligherebbe a rifare le misure del §1 (outside voice 8,
  revisore). Due funzioni con scopi diversi restano due.
- `compila.compila_k` si divide in due: `dividi` + `_compila_divisione(W, div, L, tab, esporta, con_piano=False)`
  (calendario, controllo della memoria, programma, P_MAX, documento), che è il codice di oggi spostato senza cambiarlo;
  con `con_piano=True` mette il Piano in `info['piano']`. `compila_k` mette la divisione in `info['div']` (non
  `info['divisione']`, che in `compila_fpga` è già il nome del metodo, una stringa: `compila_fpga.py:255`,
  `test_compila_fpga.py:121` e `:146`; outside voice 2c). `prova` = `_compila_divisione(..., con_piano=True)`, quindi
  ogni passo è controllato esattamente come la compilazione finale (registri, P_MAX con i NOP, memoria per core).
- `compila_k(..., sposta=False)`: con `True` fa `dividi`, poi `sposta`, poi `_compila_divisione` sulla divisione
  spostata (o tiene quella di partenza se nessun passo è stato tenuto).
- **F = 1** (`compila.compila`): la scansione dei k chiama `compila_k(..., sposta=False)`; poi il k scelto si sposta
  partendo da `info['div']` con il W già fuso che `compila` ha in mano (`compila.py:152`): KaHyPar non si rifà.
  `compila_fpga` con F = 1 passa da `compila.compila` e lo eredita.
- **F > 1** (`compila_fpga`): `tutte(kk)` chiama sempre `compila.compila(..., sposta=False)`, quindi la scansione dei k
  resta com'è (outside voice 2a, revisore M2). Con il k scelto: si prende la FPGA più lenta p e la si ricompila con
  `compila.compila(W_p, k=k, ..., sposta=True)` (stesso W non fuso di oggi, `compila` rifà `LUT.fondi` e `dividi`, che
  sono deterministici: il revisore del giro 5 lo ha controllato su `p_new.fnx`, True e True; una prova lo tiene
  controllato: `compila_k(sposta=True)` salva il `core` uscito da `dividi`, prima dello spostamento, in
  `info['sposta']['core_dividi']`, e la prova confronta quello e `km1` con il risultato senza spostamento (revisore del
  giro 6, M1); outside voice 2b,
  revisore M1). Se il VCPL di p scende si tiene; si passa alla nuova FPGA più lenta; ci si ferma quando la più lenta è
  già stata spostata o non scende. Al più F FPGA spostate, ognuna con un `LUT.fondi` + `dividi`, una `prova` iniziale (la
  scansione non tiene il Piano), al più `passi` = 8 prove e la compilazione finale (revisore B3, revisore del giro 6).
- `compila(..., sposta=True)` e `compila_fpga(..., sposta=True)` di serie; `sposta=False` dà il compilatore di oggi
  bit per bit; `mgen.py --senza-sposta` (solo F = 1, come oggi `mgen.py`); `analisi/misura_fra_fpga.py` prende
  `--senza-sposta` per le misure con F 2 e F 8 (outside voice 5). `info['sposta']` con i numeri.

**Forma scritta nel codice (17/12, dopo il codice):** `sposta(W, div, prova, S, V, passi, errori) -> (div2,
risultato, info)`, con `prova(div) -> (doc, prog, info)` e il Piano in `info['piano']`: `L` ed `esporta` stanno dentro
`prova`, e la compilazione della divisione tenuta torna in `risultato`, così `compila_k` non la rifà (una compilazione
in meno per FPGA spostata; deterministica, quindi lo stesso programma). `info['sposta']['applicato']` dice se il
risultato spostato è quello compilato.

**Tempo:** un passo circa 8 s su una FPGA del 64 core (calendario 4,4-4,8 s + `_programma` 1,9 s, MISURATO dal
revisore del giro 6 su f64_3, + Jackson); due calendari in più per FPGA spostata (prova iniziale e compilazione finale); un passo
tenuto non rifà il calendario, perché `prova` restituisce il Piano. Il programma pesa meno del calendario (1,9 s contro 4,4-4,8 s), quindi `prova` lo scrive davvero (plan-eng-review A3, chiusa). Con F > 1 si aggiunge un `LUT.fondi` + `dividi` per FPGA spostata (non misurato da solo: la prima corsa del 64 core dà solo il totale, 2.440 s contro 2.058 s della
corsa di confronto in `risultati/catene-mux.txt`). Al più 8 passi per FPGA e al più F FPGA: sul 64 core qualche minuto contro i 2.359 s di oggi.

**Prove** (in `test/test_sposta.py`, nuovo, e nei test di oggi):
1. 300 circuiti a caso compilati con `sposta=True` uguali all'interprete (F = 1, e 60 con F 2/4/8 in
   `test_compila_fpga.py`); con `sposta=False` programma uguale a oggi bit per bit. La prova conta i circuiti con
   almeno un passo tenuto e chiede che siano almeno 30 (se sono meno, si costruiscono circuiti con un albero di `MUX`
   grande in un core; outside voice 7).
2. Divisioni legali a caso (sottoalberi e gruppi spostati a caso fra i core usati) su 300 circuiti, uguali
   all'interprete: il resto del compilatore accetta qualsiasi divisione legale.
3. Il guadagno c'è: un circuito costruito apposta (un albero di 255 `MUX` in un core, core vicini liberi) scende di
   VCPL. **Regressione veloce** prima della corsa intera: `sposta()` sui pickle salvati `f64_3.pkl` e `g8_2.pkl` deve
   dare 2.927 e 2.083 (i valori del prototipo; outside voice 6). I pickle non sono nel repo (stanno in `/tmp/sposta/`,
   13 MB): la prova si salta con un messaggio esplicito se mancano, e il suo esito si scrive nel file dei risultati. Il pickle salva il W fuso così come `pianifica` lo
   riceve, quindi è lo stesso W del codice vero.
4. Gruppi interi, memorie e `mem_core` uguali, core solo fra quelli usati, `div` di partenza non toccata.
5. Deterministico (due compilazioni, stesso programma); bordi: k = 1, circuito senza nodi `op`, nessun sottoalbero,
   un passo con `ErroreCalendario` (registri) e uno oltre P_MAX (P_MAX piccolo in prova) buttati.
6. Casi della fase 1 (`test_compila_fase1.py`) con lo spostamento acceso.
7. Guasti in `test/test_guasti_sposta.py` (scritto così dopo il piano): gruppo spezzato, memoria spostata, passo peggiore tenuto, passo con errore
   tenuto, core fuori da quelli usati, `div` di partenza modificata, F > 1 che sposta una FPGA che non è la più lenta
   e tiene un peggioramento, scansione dei k con F > 1 che sposta (si contano le chiamate a `sposta`: devono essere al
   più F), divisione rifatta diversa da quella del risultato senza spostamento: tutti presi.
8. Misure: Rocket piccolo e grande F 1 (`mgen.py` con e senza) e F 2/8 (`misura_fra_fpga.py` con e senza), 64 core F 8
   intero (corsa di circa 40 minuti) e modello C++ (`prova_rocket_cpp.py`) sul Rocket grande F 8 e sul 64 core (300
   cicli) uguali all'interprete.

### Risultati del codice vero (17/12, MISURATO)
| circuito | senza spostamento | con spostamento | file |
|---|---|---|---|
| 64 core, F 8, k 256 (FPGA 3 la più lenta) | 3.394 (`risultati/catene-mux.txt`, stesso ingresso sha cc58e7341675cf68, stessi comandi) | **2.927 (−13,8%)**; le altre FPGA uguali | `risultati/sposta-64core-cpp.txt` |
| Rocket grande, F 8 (k 32, dalla scansione dei k senza spostamento) | 1.906 | 1.891 (−0,8%) | `risultati/sposta-rocket-fx.txt` |
| Rocket grande, F 8, k 8 dato | 2.427 | **2.083 (−14,2%)**, FPGA 2 e 3 spostate | `risultati/sposta-rocket-f8-k8.txt` |
| Rocket grande, F 2 (k 128) | 1.393 | 1.393 (non applicato: nessun guadagno di VCPL) | `risultati/sposta-rocket-fx.txt` |
| Rocket piccolo, F 8 (k 4, dalla scansione) | 1.839 | **1.721 (−6,4%)**, FPGA 4 e 5 spostate | `risultati/sposta-rocket-piccolo-fx.txt` |
| Rocket piccolo, F 2 (k 32) | 1.261 | 1.246 (−1,2%) | `risultati/sposta-rocket-piccolo-fx.txt` |
| Rocket piccolo, F 1 (k 64) | 1.232 | 1.232 (primo passo buttato) | `risultati/sposta-rocket-f1.txt` |
| Rocket grande, F 1 (k 128) | 1.465 | 1.465 (primo passo buttato) | `risultati/sposta-rocket-f1.txt` |
| FPGA salvate (regressione) | 3.394 e 2.427 | 2.927 e 2.083, come il prototipo | `risultati/sposta-regressione.txt` |

- Il 64 core F 8 compilato con lo spostamento gira nel modello C++ per 300 cicli con stato uguale all'interprete della
  fase 1 a ogni ciclo (hash finale c43068a106cc65de, lo stesso della corsa senza spostamento); compilazione 2.440 s
  contro 2.058 s della corsa di confronto (`risultati/catene-mux.txt`; +382 s, +19%; un'altra corsa senza spostamento
  aveva dato 2.359 s, `risultati/limite-calendario.txt`: i tempi cambiano di qualche centinaio di secondi fra corse);
  5,2 Vcycle/s con l'hash e 8,0 senza, contro 6,0 e 9,1 della corsa di confronto, con istruzioni per Vcycle quasi
  uguali (2.213.087 contro 2.212.748): il calo è misurato su una corsa sola e la causa non è spiegata (NON verificato
  se è rumore). Il VCPL più corto non rende il modello C++ più veloce: il modello esegue le istruzioni, non i cicli. Il Rocket grande F 8 con lo spostamento: 300 cicli uguali all'interprete nel
  modello C++ (`risultati/sposta-rocket-f8-cpp.txt`).
- Il guadagno c'è dove il prototipo lo aveva visto: un core collo con un albero di MUX grande (64 core). Sui Rocket a
  F 1 il VCPL è già a 1,33 e 1,29 volte il cammino critico (`sposta-rocket-f1.txt`) e il primo passo è buttato; a F 2
  (grande) 1.393 contro il cammino del chip a F 1 di 1.134 (`sposta-rocket-f1.txt`), 1,23 volte; lo spostamento non cambia nulla, come deve (è al più
  uguale per costruzione). Sul Rocket grande F 8 la scansione sceglie k 32: −0,8% sul chip intero. A k 8 dato il
  codice vero porta il chip da 2.427 a **2.083 (−14,2%)**: sposta la FPGA 2 (2.427 → 2.083), poi la nuova più lenta,
  la FPGA 3 (2.375 → 1.993), poi la più lenta è di nuovo la 2, già spostata, e si ferma
  (`risultati/sposta-rocket-f8-k8.txt`). Con lo spostamento k 32 (1.891) resta migliore di k 8 (2.083); gli altri k con
  lo spostamento non sono stati misurati. Perché a k 32 guadagna poco: NON verificato (il core
  collo non è stato analizzato).
- Prossimo collo del 64 core: dopo lo spostamento la più lenta resta la FPGA 3 (2.927), poi le altre a 2.521-2.734.

## 5. Lavori e stima da senior
| lavoro | ore | motivo |
|---|---|---|
| A. `limite_calendario.py`, `collo_core.py` e misure del §1 | 3 (fatto) | due passate sul grafo e Jackson per core; corsa del 64 core |
| B. `salva_fpga.py` e una corsa del 64 core | 1 + corsa da 40 min | salvare gli ingressi di `pianifica` |
| C. P1 | 2 | due varianti del calendario su un grafo salvato |
| D. P2 | 3 | un giro semplice, uno spostamento alla volta |
| E. review e revisore sui prototipi | 2 | |
| F. codice vero di quello che passa (per ognuno) | 8-12 (prima stima; per P2 rifatta: 16,5, sotto) | codice 3-4, prove e guasti 4, misure e modello C++ 1-2, review 2 |
Prototipi: circa 8 ore (1 giorno) più le corse. Fatti in circa 6 ore più le corse (17/12).

**Stima del codice vero (giro 5, rifatta dopo outside voice e revisore, lavoro per lavoro):** `sposta.py` dal
prototipo 2 h (il prototipo c'è, si pulisce, `prova` con il Piano, copia della divisione, regola di fermata più
semplice); `compila_k` in due e F = 1 1,5 h (`con_piano`, `info['div']`); F > 1 in `compila_fpga` 2 h (ricompilare la
più lenta, controllo della divisione rifatta); `mgen.py` e `misura_fra_fpga.py` 0,5 h; prove 1-7 con la regressione
sui pickle 5 h; misure e modello C++ 1,5 h più le corse (64 core circa 40 minuti, modello C++ sul 64 core circa 40
minuti); review e revisori 3 h; margine per una seconda corsa del 64 core se non riproduce 2.927 (la regressione sui
pickle lo rende poco probabile) 1 h. Totale circa 16,5 ore, cioè poco più di 2 giorni. (L'outside voice stimava 16-18 h.)

## 6. Piano B (catena, dalla meno cara)
- **B. Divisione con pesi:** KaHyPar (così com'è) con peso più alto sui nodi urgenti del primo calendario; +1 g.
- **C. Voce D di COMPILATORE.md §5:** divisione con pesi sugli archi del cammino critico (meno invii sul cammino);
  è la voce che attacca il `cammino` (il cammino dipende dagli invii, §1 punto 1); serve quando il limite `core`
  è sceso vicino al cammino; +1 g.
- **D. Voce E:** copia di logica fra core, +7-14 g.
Tutte a 0 €.

## 7. Prove del codice vero (prima versione, superata dalle prove del §4)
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

## Revisione del giro 5 (17/12, piano del codice vero, §4)
- plan-eng-review (gstack, completa): A1 KaHyPar non si rifà con F = 1 (`info['div']`); A3 tempo di `_programma` per
  passo da misurare; struttura: 8+ file toccati, tenuta la disposizione originale (deciso da Claude, da rivedere).
- Outside voice (Plan agent): 3 High, 3 Medium, 3 Low. High: `prova` deve dare anche il Piano; F > 1 non scrivibile
  come descritto (scansione che sposta, W fuso mancante, nome `info['divisione']` già usato); prova 3 sul Rocket senza
  misura del modo `alberi`. Tutti corretti nel §4; la misura del Rocket ora c'è (−14,2%).
- Revisore esterno (nuovo, solo file e domanda): **PULITO**, 2 MEDIO (W fuso per F > 1; scansione con F > 1 che
  sposta) e 2 BASSO ("al più F compilazioni" sbagliato; doppio calendario con `prova` che dà solo il VCPL). Corretti.
- Giro 6, revisore nuovo: **PULITO**, 1 MEDIO (il controllo della divisione rifatta confrontava il `core` dopo lo
  spostamento: ora si salva `core_dividi`) e 3 BASSO (calendari in più per FPGA spostata e passo da 8 s; regola di
  fermata misurata solo con V > 0; pickle fuori dal repo). Corretti.
- Giro 7, revisore nuovo: **PULITO**, 4 BASSO (frase sulle 6 corse con V = 0; frase vecchia su `_programma`;
  intestazioni e report non aggiornati; riga F della tabella). Corretti in questo stesso commit (solo testo).

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 0 | — | — |
| Outside Review | Claude subagent (nativo; Codex non installato) | Independent 2nd opinion | 2 | completed (in-host) | giro 1: 2 Critical, 3 High, 2 Medium, 1 Low, presi tutti tranne "rimandare tutto" (smentito dal 64 core); giro 2 (§4): 3 High, 3 Medium, 3 Low, tutti corretti |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 2 | clean | giro 1 (prototipi): 6 issues (A1-A4, C1, C2), 0 critical gaps; giro 2 (codice vero, §4): A1, A3 e struttura; revisori esterni nuovi in 7 giri: PULITO, NON PULITO (1 ALTO), PULITO, PULITO, PULITO (2 MEDIO), PULITO (1 MEDIO), PULITO (4 BASSO) |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** outside voice di Claude nativo (Plan, entro i 5 minuti), completato; Codex non installato.
- **VERDICT:** ENG CLEARED per il codice vero di P2 (§4), dopo i prototipi (§3).

NO UNRESOLVED DECISIONS
