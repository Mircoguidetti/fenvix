# A2: meno parole scambiate fra le FPGA per i contatori del 64 core (piano v10, 22/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO oggi):**
  - il FNX-IR del 64 core rifatto oggi è identico a quello della fase 2 (sha256 `cc58e7341675cf68...`), quindi le
    misure della fase 2 su quel FNX-IR valgono ancora e non si rifanno (`fase2/risultati/a2-contatori-k96.txt`);
  - com'è fatto l'albero dei contatori (`lab/rtl-fpga/fase3a/risultati/a2-albero-64core.txt`, da `a2/albero.py`).
- **Verificato nel codice:** ogni registro scambiato occupa `ceil(larghezza / 16)` caselle da 16 bit: una casella
  per ogni (registro, parola), fatte in `fase2/compilatore/compila_fpga.py` r. 236-241 e contate in
  `info['coppie']`, r. 279-288. Il `_parole` di `dividi_fpga.py` usa la stessa regola, ma solo per i pesi di KaHyPar. Un registro da 1 bit
  costa quindi una casella intera.
- **Provato dai due revisori del giro 1 (prototipi in `/tmp`, non salvati nel repo; si rifanno nei passi 2-4):** la
  trasformazione dà lo stesso circuito su 20 cicli e 3 semi, e il compilatore della fase 2 la accetta. Con la
  divisione di prima le parole scendono da 34.865 a 20.165, cioè esattamente la stima. Il VCPL a k 96 con la stessa
  divisione è venuto 5.058 in un prototipo e 5.314 in un altro, contro 5.376 di oggi (senza spostamento). Con la
  divisione rifatta da capo le parole sono 20.220-20.252 e il VCPL 5.838-5.965 (`gstack/01*.md`, `gstack/02b*.md`).
- **Rumore del compilatore (MISURATO dal revisore del giro 2):** due FNX-IR che fanno la stessa cosa, con la stessa
  divisione e le stesse parole, danno VCPL 5.058 e 5.314 (+4,8 %; una FPGA si sposta del 35 %). Spostare tutti gli id
  di 1 non cambia niente, quindi il compilatore non va a caso: dipende da nomi o posizioni dei registri nuovi. Per
  questo il passo 4 misura il rumore anche nella divisione fissata (sez. 3).
- **Matrice vera di oggi (MISURATA dal revisore del giro 2):** il lettore più carico riceve 9.792 B per ciclo, non i
  35.840 B del caso massimo usato nella fase 3a.
- **Provato da `a2/prova_verdetto.sh` (21/12, dopo i giri 6 e 7):** la regola del verdetto come programma, con 23
  gruppi di casi a mano, e `a2/mutanti_verdetto.py` (uscita in `fase3a/risultati/a2-mutanti-verdetto.txt`). Il
  numero "per caso" del programma è STIMATO (modello dei giri 6-7): sui casi di prova viene 5,19 % senza rumore del
  seme, 9,65 % con il seme 4 volte l'ordine e 16,61 % con il rumore d'ordine solo in A2; i conti indipendenti dei
  revisori danno 5,22-5,3 %, 9,5-9,6 % e 16,7 %.
- **NON verificato:** k 80; quanto vale il rumore; t_x e margini con la matrice vera (passi 4-5); che lr10 abbia
  la stessa parte di contatori stretti del 64 core (sez. 3).

## 1. Cosa si è trovato (MISURATO)

A2 è un passo del compilatore del simulatore RTL su FPGA (piano v4): non cambia cosa vendiamo né a chi.

- I contatori `tl2axi4/count` sono 2.242 registri, quasi tutti **da 1 bit**:
  - 2.048 da 1 bit del bus `mbus`, nella FPGA 3;
  - 192 da 1 bit e 2 da 4 bit del bus `sbus`, nella FPGA 6 (fase 2).
- L'albero che li legge è fatto solo di `mux`, 2.307 in tutto.
  - I selettori sono 20, tutti `extract` da 1 bit di un indice. Dipendono da 577 registri del bus (`system_bus_xbar`,
    `broadcast`, `buffer` dei 64 tile) e da 129 letture di memoria (contate dal revisore esterno), che stanno in tutte le FPGA.
  - Il risultato arriva a 2 `and`, e da lì ai next di registri in tutte le FPGA.
  - In più ci sono 2 `eq` e 2 `ne` con una costante, sui due contatori da 4 bit.
  - Ogni contatore è letto solo da `add` (il suo next), dai `mux` come dato, da `eq` e da `ne`. Nessuno è un next
    diretto, un'uscita o una scrittura di memoria; tutti hanno valore iniziale 0 e nessuno è `interno` (revisori).
- Per questo la divisione fra FPGA copia l'albero in tutte le 8 FPGA, e ogni FPGA riceve tutti i contatori: 2.048
  parole per ogni coppia (3, x), 16 volte più del necessario, perché ogni bit viaggia in una casella da 16.

**Perché non l'idea di A2 della fase 2** (`docs/rtl-fpga/fase2/REGISTRI.md` sez. 4: l'albero solo nella FPGA dei
contatori). I selettori dipendono da registri e memorie di altre FPGA, quindi il risultato dell'albero sarebbe pronto
solo dopo che i selettori sono arrivati alla FPGA 3. Serve un secondo scambio nello stesso ciclo: il risultato che
torna alle altre FPGA. È il piano B4, il più caro.

## 2. A2, variante scelta: impacchettare i contatori da 1 bit

Si trasforma il FNX-IR **prima** della divisione, con un programma nostro, da fuori (`a2/impacchetta.py`, che usa
`fase1/fnxir/fnx.py` com'è). Nessun file del compilatore, del motore o dell'interprete cambia.
- **Gruppi:** per ogni bus, si mettono in ordine di indice **tutti** i suoi contatori: il primo si chiama `count`
  (senza numero) e vale come indice 0, poi `count_1`, `count_2`, ... Il programma si ferma se un indice manca o è
  doppio, guardando tutti i contatori del bus, anche quelli più larghi. Poi si tolgono quelli da più di 1 bit (nel
  bus `sbus` sono `count_64` e `count_65`) e i restanti si prendono a 16 per volta, nell'ordine: il bit j del
  registro n è il contatore da 1 bit numero 16 n + j **nell'elenco dei contatori da 1 bit** (quindi in `sbus` i
  registri sono 12, e dopo `count_63` viene `count_66`).
- **Padrone:** `impacchetta.py` non guarda la divisione. È `misura.py`, quando costruisce la divisione fissata (a),
  che mette il registro nuovo nella FPGA dei suoi 16 contatori e si ferma se i 16 non hanno lo stesso padrone (nel
  64 core ce l'hanno sempre: controllato dal revisore del giro 2). Nel 64 core i gruppi sono tutti pieni: 2.048 = 128 × 16 e 192 = 12 × 16. Il programma accetta anche un
  gruppo finale più corto, che diventa un registro più stretto.
- **Registro nuovo:** si chiama `<prefisso>/tl2axi4/count_pacco_<n>` e il bit j è il contatore numero 16 n + j. Il nome
  contiene `tl2axi4/count`, quindi `albero_contatori.py` lo conta ancora tra i contatori.
- **Valore iniziale e next:** valore iniziale = i 16 valori iniziali al loro bit; next = `concat` dei 16 next, con il
  bit 15 per primo.
- **Letture:** ogni lettura del vecchio contatore diventa `extract` del suo bit.
- **Controlli che fermano il programma:** nessun contatore da impacchettare è `interno` o è usato come next diretto,
  uscita o scrittura di memoria; indici completi e senza doppi. Ognuno di questi controlli ha un caso di prova che lo
  fa scattare (passo 3). L'ordine topologico (i `concat` dei next vanno dopo tutti i next) lo controlla già `fnx.py`
  quando si costruisce e si rilegge il FNX-IR nuovo.
- Si impacchettano solo i contatori da 1 bit: i due da 4 bit (`count_64`, `count_65` del bus `sbus`) restano come
  sono, senza errore.
- **Uguaglianza:** il circuito fa la stessa cosa ciclo per ciclo, perché in FNX-IR un registro ha solo valore iniziale
  e next, e il reset sta già dentro il next. Lo prova il passo 3.

**Parole attese, con la divisione di oggi** (STIMATO in `a2/stima.py`; i revisori l'hanno già misurato con un
prototipo):
- coppie (3, x): da 2.539-2.545 a 619-625;
- coppie (6, x): da 631-671 a 451-491;
- totale: da 34.865 a 20.165 parole (−42 %);
- la FPGA 3, oggi lo scrittore più carico, scrive 8,7 KB per ciclo invece di 35,6 KB (a blocchi da 64 B per coppia:
  da 35.840 a 8.960 B).

**Istruzioni in più** (STIMATO dal codice: `legalizza.py`, riletto dai revisori):
- un `extract` di 1 bit costa 2 istruzioni, un `concat` di 16 bit circa 30;
- in tutto circa il 3 % delle istruzioni nella FPGA 3 e circa l'1,6 % nelle altre;
- è un massimo, perché il passo LUT può fondere una parte degli `or`.

## 3. Come si decide (cambiato dopo il giro 1)

Il piano v1 decideva con "il VCPL non sale più dell'1 %". Era sbagliato, per due motivi:
- A2 abbassa t_x e può alzare il VCPL, quindi bisogna guardarli insieme. Si guarda il margine verso l'obiettivo
  (sotto), non il tempo per ciclo (VCPL al clock più t_x): l'obiettivo è arrivare sopra 1, e sopra 1 il margine è
  più severo del tempo per ciclo (chiede che t_x scenda di più, giro 6, 06b BASSO 2);
- il VCPL cambia di più per la divisione che per A2: con la stessa divisione alcune FPGA si spostano del 14-21 %.

**Regola nuova.** Si decide con i **margini verso l'obiettivo**: clock × (35,96 µs − t_x) / VCPL, come in
`fase3a/conto/otto.py`. Il t_x viene dalla matrice vera, il VCPL dalla compilazione.
- Il verdetto confronta oggi con A2 per il 64 core, a k 80 e a k 96, a 250 MHz, con lo spostamento. Si stampano
  anche, solo da guardare, 375 MHz, i margini senza spostamento e lr10 (byte di lr10 da quelli del 64 core come
  nella fase 3a, R5): li stampa `conto/otto.py` (passo 5), non `verdetto.py`.
- **Rumore:** per ogni caso, il campo fra il più basso e il più alto di 3 compilazioni dello stesso circuito:
  - divisione fissata (a): 3 FNX-IR uguali con i registri in ordine diverso (oggi: ordine di oggi e due ordini
    mescolati con un seme, e nei due mescolati anche i nomi dei contatori cambiati, cosa che non cambia il circuito;
    A2: lo stesso, con i nomi dei registri nuovi cambiati), perché il revisore del giro 2 ha visto che lì il VCPL
    dipende da nomi e posizioni. Così i due circuiti hanno lo stesso tipo di rumore (giro 6, aperto 1);
  - divisione rifatta (b): 3 semi di KaHyPar, sia oggi sia con A2.
- **La regola del verdetto è un programma: `lab/rtl-fpga/fase3a/a2/verdetto.py`** (provato da `a2/prova_verdetto.sh`,
  con i controesempi dei revisori dei giri 4-5). Se questo testo e il programma non sono d'accordo, vale il
  programma. In breve:
  - si usano il VCPL con lo spostamento della fase 2 e il t_x del modo PCIM diretto, scelto nella fase 3a. Caso
    leggero = lettore medio, caso pesante = lettore più carico, scrittore più carico in tutti e due, tutto a blocchi
    da 64 B per coppia;
  - margini a precisione piena, senza arrotondare; il clock non cambia nessun confronto;
  - ogni insieme ha 3 compilazioni. Oggi (b) è fatto di a0 (la compilazione di (a) con l'ordine di oggi, uguale a (b)
    con il seme 1) più i semi 2 e 3;
  - confronto di due campi: "meglio" se il minimo di A2 supera il massimo di oggi, "peggio" se il massimo di A2 sta
    sotto il minimo di oggi, "uguale" altrimenti;
  - per oggi si prende la divisione con il minimo più alto nel caso pesante; a parità, il massimo più alto; a
    parità, (a);
  - A2 passa a un k se **almeno una** delle sue due divisioni dà "meglio" nel caso pesante e non "peggio" nel caso
    leggero, contro la divisione di oggi. Basta una perché il compilatore le può usare tutte e due ((a) vuol dire
    dividere prima di impacchettare);
  - "A2 tiene" se passa a k 80 e a k 96; altrimenti piano B. Gli altri numeri (senza spostamento, 375 MHz, lr10)
    li stampa `otto.py` e non entrano nel verdetto;
  - il programma stampa anche quanto spesso A2 "passerebbe" per caso se non cambiasse niente (STIMATO, con una
    simulazione a seme fisso). Usa i rumori presi dai dati: quello dell'ordine dei registri di ogni circuito, da
    oggi (a) e da A2 (a), e quello del seme di KaHyPar, da oggi (b); A2 (a) sta sulla stessa divisione di oggi (a),
    A2 (b) su divisioni nuove (modello dei giri 6-7). Con lo stesso rumore d'ordine nei due circuiti viene dal 5 %
    circa (il seme non aggiunge rumore) al 10 % circa (il seme ne aggiunge 4 volte tanto). Se il rimescolamento non
    cambia niente in oggi (a) ma cambia in A2 (a), sale (17-23 %, giro 7): il programma lo conta già, perché usa il
    rumore d'ordine di ogni circuito, e avvisa quando un (a) ha 3 margini uguali. Un "passa" va scritto con questo
    numero accanto. Il numero è per un k; il verdetto vuole k 80 e k 96, che usano le
    stesse divisioni, quindi per il verdetto sta fra il quadrato del numero e il numero stesso (giro 6, aperto 2);
  - TX_LEGGERO e TX_PESANTE dell'ingresso sono `lo` e `hi` del modo PCIM diretto di `conto/otto.py`, con la matrice
    vera di quella compilazione: `lo` = lettore medio, K = 1,0, ΔS = 0, una L_r; `hi` = lettore più carico, K = 1,5,
    ΔS = 404 ns, due L_r; scrittore più carico in tutti e due;
  - lr10 si stampa, come intervallo (sotto), ma non entra nel verdetto, perché i suoi byte non sono misurati.
- **lr10 con A2 non è una misura:** il t_x di lr10 viene dai byte del 64 core per 3,32 (R5). Con A2 si dà quindi un
  intervallo: da "A2 non toglie niente in lr10" (byte di lr10 di oggi) a "A2 toglie la stessa parte del 64 core".
  I due capi: `otto.py --matrice <A2>` (byte e VCPL di A2) e `otto.py --matrice <oggi> --vcpl-da <A2>` (byte di
  oggi con il VCPL di A2). Quanto vale davvero si sa solo con il FNX-IR di lr10, che oggi non c'è.

## 4. Lavori, in ordine, con la stima (senior, lavoro per lavoro)

| # | Lavoro | Stima | Perché |
| --- | --- | --- | --- |
| 1 | `a2/albero.py`: com'è fatto l'albero | fatto, 0,5 h | misura, sez. 1 |
| 2 | `a2/impacchetta.py` (sez. 2), con i suoi controlli | 3 h | circa 150 righe; un prototipo dei revisori esiste, ma si riscrive nel repo, con nomi e ordine dei bit fissati |
| 3 | `a2/uguali.py`: la prova che i due FNX-IR fanno la stessa cosa | 4 h | vedi sotto |
| 4 | Misura | 4 h di lavoro, circa 5-7 h di macchina | vedi sotto |
| 5 | Conto: `fase3a/conto/otto.py` e `otto.awk` leggono la matrice vera (un'opzione nuova; senza, il conto di oggi resta com'è) e danno t_x `lo` e `hi` per ogni compilazione, e lr10. Margini del verdetto, campi del rumore e verdetto li fa solo `a2/verdetto.py`, così la regola ha un codice solo; `otto.py` stampa gli altri margini (375 MHz, senza spostamento, lr10) solo da guardare. Il passaggio: `a2/misura.py` salva per ogni compilazione la matrice (`info['coppie']`) e i VCPL della macchina con e senza spostamento (`fase3a/risultati/a2-misura/<circuito>-k<k>-<divisione>-<id>.txt`); `otto.py --matrice FILE` dà t_x `lo` e `hi`; `a2/righe.py` (circa 40 righe, dentro le 4 h) legge i due e scrive l'ingresso di `verdetto.py`, una riga per compilazione (circuito, k, divisione, id, VCPL con lo spostamento, t_x `lo`, t_x `hi`), e si ferma se ne manca una. Con la matrice vera, ogni coppia si conta a blocchi da 64 B (come i 5.120 B per coppia della fase 3a): scrittore più carico = la somma più alta di una riga, lettore più carico = la somma più alta di una colonna, lettore medio = la media delle colonne, tutto in blocchi | 4 h | senza l'opzione i numeri di oggi restano gli stessi; `prova_otto.sh` ha un caso a mano con una matrice piccola in cui scrittore più carico, lettore più carico e lettore medio sono tutti diversi, così un errore che ignora le opzioni nuove fa fallire la prova |
| 6 | `RISULTATI-A2.md` e revisioni (gstack `review` completo + revisore esterno, fino a "pulito") | 8 h | 2-3 giri, come per la fase 3a |

**Passo 3, la prova di uguaglianza:**
- **Stato a caso, reset a 0:** l'unico ingresso del chip è il reset, e un reset a caso cancella lo stato a caso.
- **Semi e cicli:** 20 semi × 20 cicli; a ogni ciclo si confrontano tutti i registri (i contatori letti dai bit del
  registro nuovo), le memorie e le uscite. I registri si leggono da `Interprete.R`, non da `stato()`, che salta i 964
  registri `interno`.
- **Velocità e memoria (misure dei revisori):** il modo `tabella` usa circa 1,2 GB e va a circa 1,5 cicli al secondo,
  cioè circa 9 min per gli 800 cicli dei due FNX-IR; il modo `generato` va a 5-14 cicli al secondo ma usa circa 8,8 GB,
  quindi due insieme superano i 15 GB della macchina. Si usa `tabella`, oppure `generato` con un processo alla volta
  che salva lo stato di ogni ciclo e poi si confronta.
- **Controllo diretto, nodo per nodo:** la simulazione da sola non basta, perché in 20 cicli cambiano 0-1 contatori
  su 2.240 e un `extract` sbagliato in una foglia dell'albero non si vede (revisore del giro 4, con un mutante). Per
  questo `uguali.py` confronta anche i due FNX-IR nodo per nodo: ogni nodo vecchio ha nel nuovo un nodo con la stessa
  operazione, la stessa larghezza e gli stessi argomenti, dove ogni lettura del contatore c è diventata `extract` del
  registro e del bit di c; e per ogni c il `concat` del next del suo registro ha al bit di c il next vecchio di c.
  Tutti gli `extract` e tutti i posti del `concat` sono controllati, non solo alcuni. Si controllano allo stesso modo
  i next di tutti gli altri registri, le scritture di memoria nel loro ordine, le uscite, gli interi delle operazioni e
  il valore iniziale di ogni registro nuovo (deve avere al bit di c il valore iniziale di c), che la simulazione con
  lo stato a caso non legge mai. Per nome si confrontano anche tutte le dichiarazioni `reg` e `mem` che non sono
  contatori: larghezza, valore iniziale, `interno`, profondità (giro 6, 06b BASSO 3).
- **Come si costruisce la corrispondenza:** si parte da quello che si vede (i next, le `memw`, le uscite) e si va
  all'indietro, con una mappa unica nodo vecchio → nodo nuovo: un nodo vecchio ha un solo nodo nuovo, raggiunto dalla
  stessa radice per la stessa strada. Non basta "esiste un nodo uguale da qualche parte", perché una copia giusta ma
  morta coprirebbe un nodo sbagliato ma usato (giro 6, 06b aperto 1). La corrispondenza contatore → (registro, bit) per il controllo si ricava dalla regola
  dei nomi della sez. 2, non dall'uscita di `impacchetta.py`.
- **Se una compilazione fallisce:** ci si ferma (`a2/corse.sh` esce alla prima che fallisce), l'errore resta nel suo
  `.log` in `fase3a/risultati/a2-misura/` e si riporta in `RISULTATI-A2.md`; non si cambiano le impostazioni senza
  scriverlo.
- **Stati scelti apposta:** al seme s, in ogni registro nuovo, il contatore al posto s mod 16 vale 1 e gli altri 0:
  con 20 semi ogni posto è provato almeno una volta, così uno spostamento di un bit si vede sempre.
- **Mutanti che devono far fallire la prova:** due bit scambiati nel `concat`; un `extract` sul bit sbagliato in una
  foglia dell'albero (lo prende il controllo nodo per nodo); il valore iniziale di un registro nuovo con un bit
  sbagliato; due `memw` scambiate di ordine; un intero cambiato in un'operazione; il next di un registro che non è un
  contatore cambiato; una copia giusta ma morta di un nodo dell'albero, con l'originale usato sbagliato; la
  profondità di una memoria cambiata (giro 6, 06b MEDIO 1 e BASSO 3); un'uscita che punta a un altro nodo;
  l'operazione e la larghezza di un nodo cambiate; larghezza, valore iniziale e `interno` di un registro che non è
  un contatore cambiati (giro 7, 07a BASSO 1).
- **Caso fatto a mano:** un FNX-IR piccolo con 17 contatori finti da 1 bit e uno da 4 bit **in mezzo** (indici 0-3 da
  1 bit con il primo che si chiama `count`, indice 4 da 4 bit, indici 5-17 da 1 bit). Si aspettano 2 registri nuovi
  (uno da 16 bit e uno da 1 bit) e il contatore da 4 bit lasciato com'è. Sul 64 core vero si controlla che i registri
  nuovi siano 128 + 12 = 140 (i prototipi dei revisori ne avevano 142).
- **Casi che devono fermare `impacchetta.py`:** un contatore `interno`, uno usato come uscita, uno come next diretto,
  uno come scrittura di memoria, un indice mancante, un indice doppio (`count` e `count_0` nello stesso bus). Caso
  che deve fermare `misura.py`: 16 contatori di un gruppo con due padroni diversi.

**Passo 4, la misura:**
- **Programma:** `a2/misura.py`, che avvolge da fuori `compila_fpga` come fa `fase2/analisi/albero_contatori.py` e
  stampa `info['coppie']` (la matrice 8 × 8, che il compilatore calcola già), il VCPL di ogni FPGA e della
  macchina (con e senza spostamento), le parole dei contatori, le parole dei registri da meno di 16 bit (per B3) e
  il tempo; matrice e VCPL vanno anche nel file per `a2/righe.py` (passo 5).
- **Due divisioni, sempre:**
  - (a) la divisione di prima, fissata: `dividi_fpga(fissa=...)` vuole la FPGA di **tutti** i pozzi. Si prende la
    divisione di oggi intera e i registri che cambiano nome (`anticipa/<id>`, dopo `catene_mux`) si abbinano per
    l'ordine delle loro `memr`, come ha fatto il revisore. Così si vede l'effetto di A2 da solo;
  - (b) la divisione rifatta da capo da KaHyPar. Così si vede l'effetto di A2 più la divisione.
- **Corse:** 2 k (80, 96) × 2 circuiti (oggi, A2) × 2 divisioni × 3 per il rumore = 24 compilazioni. La divisione
  di KaHyPar non dipende da k, quindi in (b) si fa una volta per seme e circuito e si riusa per i due k (6 divisioni
  da circa 6-7 min, misurate 345-405 s). Una compilazione intera, divisione compresa, dura circa 15-22 min
  (fase 2: 1.151-1.331 s; la differenza viene dalla divisione, non dallo spostamento) e circa 9-15 min con la
  divisione già fatta (545-923 s), una alla volta per la memoria (picco 5-6 GB). Con la
  divisione riusata sono circa 5-7 h di macchina, che girano mentre si scrive il conto. Delle 24 compilazioni, 2 sono
  la stessa (oggi (a) con l'ordine di oggi e oggi (b) con il seme 1): restano 22.
- **Spostamento:** non serve una corsa a parte. Lo spostamento della fase 2 tiene il VCPL di prima (`vcpl_prima` in
  `sposta.py`), quindi ogni corsa con lo spostamento dà tutti e due i numeri.

Totale: circa 23 h di lavoro, cioè circa 3 giorni con le revisioni, 0 €. Si usa questa macchina (4 core, 15 GB).

## 5. Piano B, dal meno caro

- **B1 è già dentro il verdetto:** se con la divisione rifatta i margini scendono, il verdetto passa con la divisione
  (a), cioè quella di prima con A2 (basta una divisione, sez. 3). Quando il verdetto nomina (a), va scritto come passo
  del compilatore: "si divide prima di impacchettare, poi si impacchetta dentro ogni FPGA" (da passare al thread del
  compilatore), che vale anche per un chip nuovo. Non è quindi un piano B a parte.
- **B2, se il VCPL sale per le istruzioni in più** (lo si vede in (a)): si cambiano i primi 4 livelli dell'albero.
  Invece di 15 `mux` per scegliere 1 bit fra 16, si usano uno spostamento e un `extract` (`shru` + `extract`), con i
  4 selettori più bassi come indice. Funziona solo se i 16 bit di un registro sono le 16 foglie di un sotto-albero:
  - nel bus `mbus` il primo livello sceglie fra `count_{2k+1}` e `count_{2k}`, quindi con l'ordine per indice del
    nome ci sono;
  - nel bus `sbus` no: le coppie dello stesso `mux` distano 64, e nei gruppi di 16 foglie ci sono anche costanti e
    un `or` (revisore del giro 2), quindi lì B2 non si fa; i contatori di `sbus` sono 192 su 2.240.
  Si prova sul FNX-IR come sopra, solo per `mbus`: +1 giorno.
- **B3, impacchettare tutti i registri stretti scambiati**, non solo i contatori: dopo la divisione, i registri da
  meno di 16 bit con lo stesso padrone e gli stessi lettori vanno nella stessa casella. Il passo 4 stampa quante
  parole sono di registri stretti, quindi si sa prima quanto vale: +1 giorno.
- **B4, l'idea della fase 2: l'albero solo nella FPGA dei contatori.** Serve un secondo scambio nello stesso ciclo
  (i selettori arrivano alla FPGA 3 con lo scambio di oggi, il risultato torna con uno scambio in più). Costa circa un
  viaggio intero in più per ciclo, 1,37 µs (MISURATO nella fase 3a). Cambia il compilatore: qui non si fa, serve un
  piano del compilatore e il sì di Mirco.
- Fermarsi è l'ultima opzione. Se nessuna variante alza i margini, si scrive con i numeri e si propone a Mirco la
  strada successiva: 375 MHz, oppure la misura di k sulla f2.48xlarge.

## 6. Cosa non si tocca e dove si scrive

- Si scrive solo in `lab/rtl-fpga/fase3a/a2/`, `lab/rtl-fpga/fase3a/risultati/`, `lab/rtl-fpga/fase3a/conto/`
  (nostri) e `docs/rtl-fpga/fase3a/a2/`.
- Non si cambiano i file del compilatore, del motore, dell'interprete (fasi 1 e 2), del core RTL, di UVM, di N5 né
  della fase 3. Si usano da fuori, come fanno già `fase2/analisi/*.py`.
- Gli strumenti vengono da `installa-rocket.sh` del repo, a versioni fissate, in `/home/claude/strumenti` (fuori dal
  repo). Nessun pacchetto di sistema.
- Se A2 funziona, metterlo nel compilatore vero è un lavoro a parte, del thread che possiede il compilatore. Qui si
  danno la trasformazione provata e i numeri.
- Il FNX-IR impacchettato serve solo alla misura: il confronto con Verilator per nome non lo vede, perché i registri
  nuovi in Verilator non esistono. Nel compilatore vero lo stato per nome si rimette insieme dai bit.

## 7. Cosa si porta a Mirco

- t_x a 8 FPGA e margini, per il 64 core e per lr10, oggi e con A2, con la matrice vera, a k 80 e k 96.
- La matrice 8 × 8 vera, che oggi manca (R4 della fase 3a): esce dalla stessa misura e non costa una corsa a parte.
