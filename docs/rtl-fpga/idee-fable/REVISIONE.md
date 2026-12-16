# Revisione delle 10 "idee pazze" di Fable (16/12/2026)

Skill: gstack `plan-eng-review` (versione 1.111.7.0, commit `c2a5f2a`, installata senza modifiche; sezioni Scope
Challenge, Confidence Calibration, Reality rows e Outside Voice lette e seguite a mano). Bersaglio: la lista di Fable
incollata da Mirko nel progetto (16/12, 13:39 UTC), con la premessa e i 10 test. Sì di Mirko: "fai passare da gstack"
(16/12, 13:40 UTC). **Nessun test eseguito, nessuna spesa.** Il codice del repo è stato solo letto.
Programma dei conti: `lab/rtl-fpga/idee-fable/conti_idee.py`, uscita `conti_idee.txt` (due modi, controllati dal
programma).

## In breve

- **Nessuna delle 10 si può lanciare così com'è.** La premessa di Fable dice "se manca un dato, fermati": il primo
  dato, il "costo" di un'operazione in istruzioni del motore, nel repo non esiste come funzione (oggi ogni misura
  conta 1 per operazione FNX-IR). E 5 test su 10 (1, 2, 3, 5, 10) chiedono moduli e porte di modulo, che il nostro convertitore cancella
  appiattendo il chip. Serve prima un lavoro comune di circa 1,5 giorni (STIMATO, sotto).
- **Il nostro banco di prova falsa 3 test.** Il programma di Rocket non usa la FPU (`-march=rv64imac`); nella
  versione a più core tutti i core girano lo stesso codice sulla stessa pila; il Rocket di prova non ha uscite di
  traccia. Così i test 3 e 5 danno VIVA per finta e il test 1 dà MORTA per finta. [Corretto dopo il revisore giro 1:
  il programma **non** finisce dopo 2.000 cicli, gira per quasi tutti i 12.000; `wfi` solo in coda.]
- **Due idee sono già nei nostri memo come già fatte.** La 5 (tabella delle trasposizioni) è il brevetto Cadence
  US7979820 del 2005, scartato il 16/12 (`debug-e-luce/office-hours-idee-luce.md`). La 10 è vicina al brevetto
  US6321363 (1999), anche lui già nei memo; resta nuovo solo l'allineamento sfasato nel tempo.
- **La 9 perde anche se il test dice VIVA.** Con i nostri numeri ogni giro in più rifà tutto il calcolo: si guadagna
  solo con meno di 1,06-1,39 giri, ma i giri sono almeno 2. Con la soglia VIVA di Fable (2,5 giri) la velocità
  scende da 3,08-3,99× a 1,57-1,72× (STIMATO, `conti_idee.txt`).
- **Le migliori restano la 3 e la 2, poi la 7**, come diceva il coordinatore, ma con i test corretti. La 3 è la più
  interessante: toglie istruzioni in modo fisso, e questo il nostro motore a istruzioni fisse lo sfrutta davvero
  (il salto dinamico misurato oggi dava solo 1,08-1,44×).
- **Ordine proposto:** lavoro comune, poi 3, 2, 7, 1, 4, poi 6+8 insieme alla Parte 1 di S3. La 5 e la 9 non si fanno.
  La 10 si fa solo se Mirko vuole un prodotto "dopo la modifica" per la CI.

## Cosa può dare ogni idea, in velocità (STIMATO)

Dalla verifica del verdetto di Fable (`/mnt/project-files/verifica-fable/VERIFICA.md`, già passata dal revisore):
calcolo 25,06 µs per ciclo, Verilator 107,9 µs, scambio 2 o 10 µs; oggi 3,99× (2 µs) e 3,08× (10 µs).

| Calcolo tolto dalle FPGA | con 2 µs | con 10 µs |
|---|---|---|
| 0% (oggi) | 3,99× | 3,08× |
| 10% (soglia VIVA del test 1) | 4,39× | 3,31× |
| 15% (soglia VIVA del test 3) | 4,63× | 3,45× |
| 30% (soglia VIVA del test 2) | 5,52× | 3,92× |

Le idee 6, 8 e 9 attaccano lo scambio, che pesa il 7,4% (2 µs) o il 28,5% (10 µs) del tempo: il tetto con scambio
nullo è 4,30× (VERIFICA.md). Le idee 1, 2, 3 e 7 attaccano il calcolo, che pesa il resto: hanno più spazio.
Le soglie VIVA di Fable quindi hanno senso per 1, 2 e 3 (danno +7% / +27% fino a +38%), non per la 9 (sotto).

## Problemi comuni a tutti i test (verificati nel codice)

Formato gstack: `[gravità] (fiducia: N/10) file:riga — descrizione`.

1. `[CRITICAL] (fiducia: 9/10) lab/rtl-fpga/fase1/fnxir/fnx.py:35` — `self.nodi = {}  # id -> (op, larghezza,
   argomenti, interi)`: le operazioni non hanno nome né modulo. Il convertitore appiattisce il chip
   (`converti.py:31`, `"--hw-flatten-modules"`) e firtool ne aveva già fusi altri (74 `InlineAnnotation` su Rocket
   grande, `fase1/risultati/rocket-grande-programma.txt`). Hanno un percorso solo registri e memorie
   (`ldut/tile_prci_domain/.../core/rf`). **Test toccati:** 1 (elenco dei 20 moduli), 2 (trovare le operazioni di
   ALU e MulDiv), 3 (porte di uscita di ogni istanza), 5 (blocchi b e c), 10 (modulo M). **Rimedio:** una mappa
   operazione → istanza, scritta dal convertitore prima dell'appiattimento, in un formato nostro accanto al `.fnx`
   (CIRCT resta com'è). Per il test 3 servono anche i valori delle porte delle istanze: si tengono come operazioni
   "porta" che il compilatore poi ignora. STIMATO 1 giorno (convertitore, prove sui 34 casi della fase 1, revisione).
2. `[CRITICAL] (fiducia: 9/10) lab/rtl-fpga/esecuzione-selettiva/copia_d.py:101` — `pesi_v[s] += (100 * c /
   len(pin)) ...`: il peso di oggi è il numero di operazioni FNX-IR, non le istruzioni del motore. Il conteggio delle
   istruzioni esiste solo in totale (`fase2/compilatore/conta_legalizza.py`). **Rimedio:** contare in `legalizza`
   quante istruzioni FNX-W nascono da ogni operazione (una lista in più, spenta di default). STIMATO 2 ore.
   Attenzione: la LUT (C5) fonde più operazioni in una istruzione, quindi il costo vero si misura dopo la LUT; si
   riportano tutti e due.
3. `[CRITICAL] (fiducia: 9/10) lab/rtl-fpga/fase1/rocket/prova/compila.sh:11` — `-march=rv64imac`: il programma di
   prova non usa la FPU, che in Rocket grande c'è. Nel test 3 la FPU risulta "spenta" solo per colpa del programma
   (il test 2 è statico e non dipende dal programma: lì riportare con e senza FPU è solo prudenza). Un cliente con codice a virgola mobile la usa. **Rimedio:** riportare tutto con e senza la FPU, e
   aggiungere un secondo programma `rv64imafdc` (serve anche al passo 4 del test 3). STIMATO 2 ore.
4. `[INFORMATIONAL] (fiducia: 9/10) lab/rtl-fpga/esecuzione-selettiva/risultati/attivita_rocket.txt` — **corretto
   dopo il revisore giro 1** (prima era CRITICAL e diceva, sbagliando, che il programma finisce dopo 2.000 cicli).
   Registri cambiati ogni 1.000 cicli: piccolo `[34708, 42863, ..., 24629, 1010]`, grande `[29933, 50824, ...,
   51343, 23941, 23400, 30623]` (MISURATO). Il programma gira per quasi tutto il carico (mcycle 11.815 su Rocket
   grande); l'attesa in `wfi` è solo in coda: circa 1.290 cicli sul piccolo (mcycle 10.692 + 20 di reset), circa 165 cicli su 12.000 sul
   grande (mcycle 11.815 dopo il reset; i blocchi a metà attività sono ancora programma, corretto dopo il revisore
   giro 2). mcycle viene dalla corsa del confronto, la traccia di attività da un'altra corsa da 12.000 cicli: che
   i cicli coincidano non è verificato. **Rimedio:** nei test 3 e 4 togliere solo i cicli dopo il segno di fine, e ripetere il programma in
   ciclo per avere più cicli attivi. Il test 7 gira su PicoRV32 e non è toccato.
5. `[CRITICAL] (fiducia: 8/10) lab/rtl-fpga/fase1/rocket/FnxRocket.scala` (classe `FnxMultiProvaConfig`) — "tutti i
   core lo eseguono con la stessa pila: solo carico, nessun controllo". Con più core, i core fanno la stessa cosa
   sullo stesso indirizzo: il test 5 trova la stessa chiave in tutti i core per costruzione, il test 4 fa la media su
   core gemelli. Inoltre la velocità con 64 core è circa 0,4 cicli al secondo per i tre simulatori insieme
   (MISURATO, `rocket-64core-300cicli.txt`): 200.000 cicli (test 5) non stanno in mezza giornata. **Rimedio:**
   pile diverse e lavoro diverso per core (per esempio `mhartid` sceglie il seme), e al massimo 4-8 core.
6. `[INFORMATIONAL] (fiducia: 8/10) docs/rtl-fpga/esecuzione-selettiva/RISULTATO.md` ("Il guadagno resta basso") —
   il nostro motore esegue istruzioni fisse: il 75% di lavoro saltabile ha dato solo 1,37×, perché ogni giro aspetta
   il pezzo più lento. Le idee che decidono **durante** la corsa cosa calcolare (5, 6, e in parte 4) hanno lo
   stesso limite. Le idee che tolgono istruzioni **prima** della corsa (1, 2, 3, 7) no. I test misurano il lavoro,
   non il cammino critico (VCPL): per 2, 3 e 7 va aggiunto il VCPL del programma compilato, che il compilatore già
   calcola.
7. `[INFORMATIONAL] (fiducia: 7/10)` — strumenti: in questo container CIRCT, Verilator, KaHyPar e rocket-chip non
   sono installati (MISURATO: `which` vuoto). Si reinstallano con `installa.sh` e `installa-rocket.sh` (gratis).
   Tempo da zero non misurato: STIMATO 1-2 ore, quasi tutto attesa di rete e compilazione.

**Lavoro comune prima di qualsiasi test: circa 1,5 giorni (STIMATO: 1 g mappa istanze, 2 h costo, 2 h programma con
FPU e ripetuto in ciclo, 1-2 h strumenti), 0 €.**

## Idea per idea

Etichette di novità: **GIÀ FATTA** (trovato chi l'ha fatta nella simulazione), **PARZIALE** (fatto qualcosa di
molto vicino), **NON TROVATA** (cercata in 1-2 ricerche, non basta per dire "nuova").

### 1. Osservatori fuori dal tempo — test da rifare, altrimenti MORTA per finta

- **Novità: NON TROVATA** (1 ricerca). Il nostro piano conosce già lo scambio "in avanti" senza ritorno.
- **Il test ha un difetto che lo uccide da solo.** `[CRITICAL] (fiducia: 8/10)` passo 1: "Aggiungi un arco da ogni
  uscita top-level a ogni ingresso top-level". Con questo arco, tutto quello che arriva a un'uscita arriva anche al
  nucleo. Restano in CODA solo le operazioni che non arrivano a niente, cioè logica morta, che firtool e
  `--canonicalize` hanno già cancellato. Gli osservatori veri (traccia, `printf`, monitor) escono proprio da
  un'uscita che il banco registra e non rilegge.
- **Sul nostro Rocket il test non può dire niente.** `FnxRocketTop` ha come unica uscita `io.vivo := true.B` e come
  ingressi solo clock e reset (`FnxRocket.scala`): non ci sono uscite di traccia. CODA sarà circa 0 per
  costruzione (STIMATO, non misurato).
- **Rimedio:** archi uscita → ingresso solo per le uscite che il banco rilegge davvero; un Rocket con la porta di
  traccia (`trace`) esposta come uscita; riportare a parte la logica `dontTouch` senza lettori (145 annotazioni su
  Rocket grande). Tempo: 3 ore + 0,5 g per il Rocket con traccia (STIMATO).
- **Regola:** sensata (10% di calcolo tolto = 4,39× / 3,31×).

### 2. Scheletro di controllo più oracolo — PARZIALE, test buono dopo il lavoro comune

- **Novità: PARZIALE.** FAST (Chiou, UT Austin, 2007) divide già il simulatore in un modello funzionale su CPU e un
  modello dei tempi su FPGA, con ritorno indietro quando i due non tornano (RIPORTATO, [pagina FAST](https://users.ece.utexas.edu/~derek/FAST.html):
  "partitioning the simulation task between a functional model and a timing model"; "the functional model rolls
  back to correct its load value and all dependent instructions"). Differenza vera: FAST scrive a mano il modello dei
  tempi, qui lo scheletro si ricava in automatico dall'RTL del cliente, e il controllo differito rende il risultato
  esatto. Fable dice "non l'ho trovato": FAST è più vicino di quanto dica.
- **Limite di mercato (giudizio):** funziona solo per chip con un simulatore di istruzioni di riferimento (CPU
  RISC-V). Per gli acceleratori AI, metà dei clienti del nostro piano, non c'è un oracolo.
- **Il test:** passo 1 non si può fare senza la mappa istanze (problema comune 1). Su Rocket le istanze ci sono
  (`alu` e `div` nel core, `fpuOpt` nel tile accanto al core), ma non come confini nel nostro FNX-IR. In Rocket l'ALU dà anche l'indirizzo di
  memoria e l'esito del salto: diventano ingressi dati dall'oracolo, è corretto ma va scritto nel rapporto.
- **Rimedio:** riportare con e senza FPU (problema comune 3); aggiungere il VCPL. Tempo: 3 ore dopo il lavoro comune
  (STIMATO, come Fable).
- **Regola:** sensata (30% = 5,52× / 3,92×).

### 3. Knock-out con revisione differita — la più promettente, ma il test va corretto

- **Novità: NON TROVATA** nella forma "modulo spento in modo fisso, controllato in ritardo sull'host". Vicine:
  ESSENT e Lotus saltano durante la corsa (già misurato da noi: 1,08-1,44×); Cadence US7979820 riusa risultati.
  La differenza conta per noi: qui le istruzioni del modulo spariscono dal programma, quindi accorciano davvero il
  ciclo del motore.
- **Il test dà VIVA per finta così com'è:** FPU mai usata (problema 3); la coda in `wfi` (problema 4) pesa poco
  (corretto dopo il revisore giro 1). Le porte di
  uscita delle istanze non esistono nel nostro FNX-IR (problema 1).
- **Pezzo mancante nell'idea (giudizio):** quando il modulo "si sveglia", serve un ritorno indietro e un programma
  di riserva con il modulo dentro. Va stimato quanto spesso succede: il test lo misura solo se il passo 4 (secondo
  carico) è obbligatorio. **Rimedio:** passo 4 obbligatorio con il programma con FPU; coda in `wfi` a parte; riportare
  il VCPL. Tempo: 3 ore + 2 ore per il secondo carico, dopo il lavoro comune (STIMATO).
- **Regola:** sensata (15% = 4,63× / 3,45×).

### 4. Chip senza tick — test eseguibile, ma misura solo un tetto

- **Novità: PARZIALE** (Fable stesso: esiste nei simulatori scritti a mano; non ho trovato una versione RTL esatta in
  1 ricerca).
- **Il test:** "Rocket per ogni core" chiede Rocket a più core, con il problema 5. Su "tutto il carico" c'è anche la coda
  in `wfi` (problema 4, piccola): è proprio il caso in cui l'idea vince, quindi il numero va dato **separato** per la
  parte attiva e per l'attesa. Un ciclo SALTABILE nella traccia non vuol dire che il salto si sa calcolare: serve sapere
  in anticipo quando un contatore arriva al confronto che sveglia il chip. Il test dà un tetto, va scritto.
- Tempo: 3 ore + 1 ora per separare le finestre (STIMATO).

### 5. Letargo e tabella delle trasposizioni — GIÀ FATTA, non si fa

- **Già nei nostri memo:** candidato "HashLife", scartato il 16/12 per il brevetto Cadence US7979820 (2005):
  riusa i risultati "if an equivalent partition (or the same partition) experiences the same input stimulus"
  (RIPORTATO in `debug-e-luce/office-hours-idee-luce.md`, letto allora su Justia). "Equivalent partition" copre
  proprio la tabella condivisa fra core uguali. Prima ancora, FastSim (ASPLOS 1998) memorizza gli stati della
  microarchitettura ([PDF](https://ftp1.cs.wisc.edu/wwt/asplos98_fastsim.pdf), RIPORTATO dal titolo).
- **Il test darebbe VIVA per finta** (core gemelli sulla stessa pila, problema 5) e non sta nel tempo (200.000 cicli a
  circa 0,4 cicli al secondo con 64 core). Il guardare in tabella è una decisione durante la corsa (problema 6).
- Regola CLAUDE.md: "prima di proporre un'idea, controllare che non sia già nei memo". Qui c'era.

### 6. Contagio e riparazione locale — PARZIALE, da unire alla Parte 1 di S3

- **Novità: PARZIALE.** È il "ritorno indietro" già scartato nei memo (KAIST, DATE 2005; ASH, MICRO 2023, che usa
  Time Warp per l'RTL), con il ricalcolo solo delle parti toccate.
- **Sul nostro motore** il ricalcolo "solo dei contagiati" scelto durante la corsa non si fa (problema 6). La versione
  fissa è: calcolare prima dello scambio tutto quello che non dipende dai valori importati, dopo il resto. È la
  sovrapposizione, già prevista come Parte 1 dell'esperimento S3 (VERIFICA.md).
- **Rimedio:** aggiungere al test la frazione fissa (cono statico dei valori importati), cioè la Parte 1 di S3, e
  fare i due insieme. Tetto: lo scambio pesa 7,4-28,5%, tetto 4,30× (VERIFICA.md).
- **Numeri di Fable non verificati:** "95% di errori svaniti (IBM)" e "69% mascherati su LEON3": la ricerca ha trovato
  campagne su LEON3, ma non quelle percentuali. Restano DICHIARATI da Fable.

### 7. Il chip compilato insieme al suo programma — PARZIALE, test da correggere

- **Novità: PARZIALE.** Nei memo: "compilare al volo specializzando il chip sui valori che non cambiano" (Tango,
  DATE 2020; Mamba, DAC 2018), RIPORTATO dal titolo. La versione "più copie per gli stati frequenti e un selettore"
  non l'ho trovata in 2 ricerche. Il brevetto US 2004/0068701 toglie solo il codice mai usato da un test
  (RIPORTATO, letto su Justia): non è la stessa cosa.
- **Il test (corretto dopo il revisore giro 1).**
  - `[INFORMATIONAL] (fiducia: 5/10)` passo 2: la chiave è l'hash di **tutti** i registri con 2-256 valori. PicoRV32
    ha 142 registri (MISURATO, `picorv32-fine-firmware.txt`): se in R entrano anche registri di dati, la chiave può
    frammentarsi. Non è provato. **Rimedio a basso costo:** riportare anche la curva con pochi registri di controllo
    scelti in modo avido (più copertura per più costo tolto).
  - Passo 3: le passate esistono, nel compilatore. `legalizza.py:347` piega un'operazione quando tutti gli argomenti
    sono costanti ("L13: piega con ops.py"), con riduzioni parziali (es. `MUX` con selettore costante), e
    `togli_inutili()` (riga 477) toglie il codice morto. Lavorano già sulle istruzioni del motore. Serve solo un
    aggancio per dare i registri di R come costanti (STIMATO 2 ore). La premessa di Fable qui era giusta.
- **Limite del motore:** 64 versioni del programma non stanno nella memoria istruzioni (1-2 URAM per core, registro
  riga 51). Realistico: 2-4 versioni. Il test va riportato anche per 2, 4 e 8 chiavi.
- Tempo: 1 g + 2 h per l'aggancio (STIMATO).

### 8. Simulare con valori ignoti — PARZIALE, da unire alla 6

- **Novità: PARZIALE.** La simulazione a tre valori è classica (Bryant, anni '80; ricerca: "Ternary Simulation as
  Abstract Interpretation", Froleyks e altri, 2024). Usarla per sapere in anticipo quali valori da esportare sono
  già certi è il "lookahead" della simulazione parallela conservativa. Non ho trovato chi l'abbia misurato sull'RTL
  diviso su FPGA.
- **Il test è ben fatto** (ha il controllo di correttezza al passo 3). E_2 basso permetterebbe di nascondere lo
  scambio su più cicli: è l'unica fra 6, 8, 9 che potrebbe superare il tetto di un ciclo di sovrapposizione.
- Tempo: 1 g (STIMATO, come Fable). Ha senso dopo la Parte 1 di S3: se la sovrapposizione semplice basta, non serve.

### 9. Rilassamento a finestre — la regola VIVA è sbagliata, non si fa

- **Novità: PARZIALE** (rilassamento delle forme d'onda, RELAX2, Berkeley 1984: RIPORTATO dalla pagina; la frase
  sugli anelli di retroazione non è nel riassunto, va letta nel PDF).
- `[CRITICAL] (fiducia: 9/10)` regola: "n medio ≤ 2,5 = VIVA". Ogni giro rifà tutto il calcolo della finestra. Si
  guadagna solo se n < W(C+X)/(WC+X): 1,06-1,39 con i nostri numeri. Ma n vale almeno 2 (giro 0 più un giro che
  conferma). Con n = 2,5 la velocità scende da 3,08-3,99× a 1,57-1,72× (STIMATO, `conti_idee.txt`, due modi).
- Avrebbe senso solo per un altro prodotto: molte macchine in rete, con scambi di centinaia di µs. Non è il nostro
  piano.

### 10. Allineamento tra versioni del chip — PARZIALE, prodotto diverso

- **Novità: PARZIALE.** Nei memo: US6321363 (1999), "Incremental simulation using previous simulation results".
  Letto su Google Patents (RIPORTATO): ogni blocco passa da "compute mode" a "copy mode" quando i suoi ingressi
  tornano uguali a quelli della corsa vecchia, **allo stesso istante**. Nuovo in Fable: il ritrovo sfasato nel tempo.
- **Il test sovrastima.** `[INFORMATIONAL] (fiducia: 8/10)` passo 2-5: l'hash esclude il modulo cambiato M. Uno stato
  di RESTO uguale non basta per riusare il futuro: serve anche che le uscite di M tornino uguali. ALLINEATO è un
  tetto, va scritto. La modifica (c) non esiste: il nostro Rocket non ha UART (MISURATO: nessun nome con "uart" nei
  risultati). La (d) è un parametro Chisel (`divEarlyOut`), non una riga di Verilog: si rigenera Rocket. Il Rocket
  a 2 core ha il problema 5: meglio Rocket grande a 1 core.
- **Giudizio da CEO:** è un prodotto diverso (rifare più in fretta dopo una modifica, nella CI). Interessante per la CI,
  ma non accelera la prima corsa, che è quello che vendiamo oggi. Solo se Mirko vuole.

## Le esclusioni di Fable (4)

| Fable dice | Verificato | Esito |
|---|---|---|
| ARMOR (agosto 2026) = un bit per core nella stessa parola | arXiv 2608.08462 esiste (la sede MICRO 2026 la dice solo un post su X: non confermata); usa "bit-level data parallelism" e sottografi uguali fra istanze di modulo (RIPORTATO dal riassunto) | giusto nella sostanza |
| MDCS e brevetto US 8,156,457 = più test calcolando solo le differenze | US8156457 esiste (Synopsys, ex ZeroSoft, 2009), ma mette **un test per bit** in una parola larga; non parla di sole differenze (RIPORTATO, letti 100.000 caratteri su 120.000). Le "differenze" sono nella simulazione concorrente classica (es. US5307479) | brevetto attribuito male, esclusione giusta |
| Manticore = istruzioni fuse dal grafo | già nei nostri memo (riscrittura che toglie 2,9-17,8% di istruzioni) | giusto |
| RTeAAL Sim (2026) = RTL come algebra di tensori | arXiv 2601.18140 esiste, titolo "Using Tensor Algebra to Represent and Accelerate RTL Simulation" (RIPORTATO) | giusto |

## Ordine proposto (deciso da Claude, da rivedere)

| # | Cosa | Tempo (STIMATO) | Perché qui |
|---|---|---|---|
| 0 | Lavoro comune: costo per operazione, mappa istanze, programma con FPU, strumenti | 1,5 g | senza, nessun test è valido |
| 1 | Test 3 corretto (knock-out) | 5 h | toglie istruzioni fisse; il più vicino alla nostra forza |
| 2 | Test 2 corretto (scheletro) | 3 h | stessa mappa istanze del 3, quasi gratis dopo |
| 3 | Test 7 (aggancio alle passate esistenti, curva con chiave piccola) | 1,25 g | l'unica che non sposta lavoro sull'host |
| 4 | Test 1 corretto (archi solo per le uscite rilette, Rocket con traccia) | 1 g | senza traccia esposta il test non dice niente |
| 5 | Test 4 con finestre separate | 4 h | tetto utile per l'attesa, poco per il lavoro |
| 6 | Test 6 + Parte 1 di S3, poi 8 | 0,5 g + 1 g | stesso banco; 8 solo se la sovrapposizione non basta |
| - | 5 e 9 | - | 5 già fatta (Cadence 2005); 9 perde per costruzione |
| - | 10 | 1 g | solo se Mirko vuole il prodotto "dopo la modifica" |

Totale per 0-5: circa 4,5-5 giorni (STIMATO), 0 €. Fable diceva 11 ore per i test 1-4: mancavano il lavoro comune e le
correzioni.

**Piano B se il lavoro comune si blocca** (per esempio la mappa istanze non si ricava prima dell'appiattimento):
attribuire ogni operazione al modulo del registro o della memoria più vicino che legge il suo valore (i nomi dei
registri hanno il percorso). È un'approssimazione: vale per 1, 4, 5 e 10, non per 2 e 3, che chiedono i confini
esatti.

## Reality rows (gstack)

- `REALITY: premise-table finding` — premesse di Fable controllate: vere ARMOR, RTeAAL, Manticore, passate di piega delle
  costanti esistenti; FAST più vicino del detto; sbagliate costo per operazione esistente, moduli visibili, UART in
  Rocket, brevetto MDCS; non verificate IBM 95%, LEON3 69%; unverified=2.
- `REALITY: already-done finding` — idea 5 già scartata nei memo (`debug-e-luce/office-hours-idee-luce.md`, giro 2);
  idea 10 vicina a US6321363 già nei memo (stesso file, tabella iniziale).
- `REALITY: surface-check finding` — `fnx.py:35` nodi senza nome; `converti.py:31` appiattimento; `compila.sh:11`
  senza FPU; `FnxRocket.scala` stessa pila.
- `REALITY: binding-decisions pass` — regole del progetto rispettate: nessun test, nessuna spesa, Java non toccato.
- `REALITY: numbers pass` — ogni numero nuovo è in `conti_idee.py`, fatto in due modi.
- `REALITY: deferred-asks pass` — richiesta del coordinatore: fonti, novità, test eseguibili, regole, ordine: tutte
  coperte.
- `REALITY: pr-count n/a` — nessuna PR: documento sul ramo `claude/agenti`.

## Revisore esterno

**Giro 1: NON PULITO** (1 CRITICO, 1 ALTO, 1 MEDIO, 3 BASSI), tutti verificati da me sul repo e corretti:
- CRITICO: avevo scritto che il programma finisce dopo 2.000 cicli. Falso (`attivita_rocket.txt`, mcycle 11.815).
  Corretto il problema comune 4 e le conseguenze sui test 3 e 4; il test 7 non era toccato.
- ALTO: avevo scritto che le passate di piega delle costanti e codice morto non esistono. Esistono in
  `legalizza.py:347` e `:477`. Corretto il test 7 e la stima (−0,5 g).
- MEDIO: la critica alla chiave del test 7 usava i registri di Rocket, ma il test è su PicoRV32 (142 registri).
  Declassata a INFORMATIONAL, fiducia 5.
- BASSI: riga di `fnx.py` (35, non 37); 1,06 e non 1,07; sede MICRO di ARMOR non confermata.
Confermati dal revisore: conti, righe di codice, brevetti US7979820, US6321363, US8156457, FAST, RTeAAL, idee 5 e
10 nei memo.

**Giro 2: PULITO** (0 CRITICI, 0 ALTI, 1 MEDIO, 2 BASSI), corretti:
- MEDIO: sul Rocket grande la coda in `wfi` è circa 165 cicli, non 3 blocchi (mcycle 11.815 dopo il reset).
- BASSI: il problema della FPU tocca il test 3, non il 2 (statico); `fpuOpt` sta nel tile, non nel core.
Il revisore ha rifatto i conti (diff vuoto) e aggiunto: anche con 2 giri la 9 arriva al massimo a circa 2,15×.
Giornate contate da circa 10 ore nelle stime.

**Giro 3 (solo le correzioni del giro 2): PULITO** (0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI di testo: coda del piccolo
circa 1.290 cicli, non un blocco; mcycle e traccia vengono da due corse diverse). Corretti; non riletti da un
revisore nuovo, si rileggono con il prossimo passo.

**Riepilogo:** skill `plan-eng-review`; 3 giri di revisore esterno: giro 1 NON PULITO (1 C, 1 A, 1 M, 3 B), giro 2
PULITO (1 M, 2 B), giro 3 PULITO (2 B). Esito dell'ultimo giro: PULITO.
