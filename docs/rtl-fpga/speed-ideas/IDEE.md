# Tre idee nuove per rendere il motore più veloce su lr10 (25/12/2026)

**Sì, due idee valgono la pena, e una terza merita mezza giornata di diagnosi.** Nessuna sostituisce A e B. Ad A si aggiungono tutte e tre; con B la 2 si somma, la 1 non è misurata e la 3 si sovrappone in parte. Sul clock a 250 MHz non ho trovato niente di nuovo.

**La prima idea non è quella con cui ero partito.** Ero partito da "dividere il chip fra le FPGA con un peso migliore". La prova gratis non l'ha confermata, e ha mostrato una cosa più utile: **quale divisione esce conta più del peso.** Quattro divisioni dello stesso chip, stesso compilatore, 5 stadi come nell'idea A, scambio stimato 1.919 cicli, tentativo 1:

| Peso della divisione | Seme della divisione | FPGA più piena | Ultimo dato, la FPGA più tarda | Solo calcolo | Ciclo contando lo scambio |
| --- | --- | --- | --- | --- | --- |
| di oggi (operazioni) | 1, quello di serie | media × 1,068 | 966 | 2.620 | 2.890 (4,33×) |
| di oggi | 2 | media × 1,054 | 710 | 2.680 | 2.679 (4,68×) |
| stima delle istruzioni | 1 | media × 1,028 | 717 | 2.392 | 2.641 (4,74×) |
| stima delle istruzioni | 2 | media × 1,051 | 1.047 | 2.576 | 2.971 (4,22×) |

- Con un tentativo, fra la più corta e la più lunga c'è il 12,5 % (2.641 e 2.971). Il peso nuovo vince con un seme e perde con l'altro: **non è il peso a decidere**.
- Il compilatore oggi fa una divisione sola, sempre con il seme 1, e su lr10 è la terza su quattro. I 6 tentativi dell'altro account cambiano il calendario, non la divisione.
- Le due divisioni con il seme 1 hanno anche tre tentativi di calendario: quella di serie dà **2.890**, l'altra **2.622 (4,78×)**: −9,3 %. Con lo scambio dell'idea 2 questa dà **2.265 (5,53×)**.
- **Non so qual è la migliore delle quattro a pari tentativi.** Le due con il seme 2 hanno un tentativo solo. Quella con il peso di oggi (2.679) è frenata dal calcolo di una FPGA, non dallo scambio (la sua strada dello scambio è 2.634), e il calcolo cambia molto fra i tentativi: con altri due potrebbe scendere.
- Il foglio della strada mette un bivio sull'ultimo dato: oltre il ciclo 700 circa "prima si misurano le scadenze" e poi "si prepara la corsia". Qui, con un tentativo, l'ultimo dato parte al 710, 717, 966 o 1.047 secondo la divisione; con tre tentativi al 698 in una divisione e al 966 in quella di serie. Due divisioni stanno intorno a quel bivio e due molto oltre, e la prima prova dell'altro account lo legge su una divisione sola. Vicino a 700 conta anche il tentativo (698, 717, 764 nella stessa divisione).

I "×" sono a 250 MHz, con i cicli come escono dal compilatore. Tre avvertenze:
- **Con lo scambio di oggi il 5,5× non c'è:** 4,78× nel caso migliore. Frena lo scambio, non il calcolo.
- **2.265 è vicino all'obiettivo, quindi buono, ma non è ancora il 5,5×.** La soglia giusta non è 2.277 ma **2.224** (`../lavori-lanciabili/STRADA-5.5x-25-12.md`), perché le parole ricevute, che il programma non conta ancora, allungano il ciclo del 2,4-7 %: 2.265 diventa 5,17-5,40×. E a 229,9 MHz, il clock più alto ottenuto finora, è 5,09× (4,75-4,97× con le parole ricevute). La distanza la devono coprire B, le istruzioni più ricche e il clock.
- **L'idea 1 lavora quasi tutta sulla strada dello scambio.** Se le scadenze dell'altro account o l'idea 2 portano lo scambio sotto il calcolo, può restarne poco: sul solo calcolo le due divisioni con tre tentativi danno 2.322 e 2.266, una differenza che non si distingue dal caso.

| # | Idea | Su quale strada agisce | Quanto può dare, contando lo scambio | Si somma ad A e B? | Giorni (stima mia) | Rischio | La prova gratis più piccola |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | **Provare più divisioni fra le FPGA e tenere la migliore** (oggi se ne fa una sola) | scambio e calcolo | con A: da 2.890 a 2.622, −9,3 % (MISURATO sulle due divisioni con tre tentativi; con un tentativo, su quattro divisioni, da 2.890 a 2.641, −8,6 %). Con più divisioni può solo migliorare, di quanto non si sa. Anche contro il 2.805 riportato per A con 6 tentativi, 2.622 è più basso | **Con A sì** (misurato a 5 stadi). **Con B non misurato:** B e le scadenze agiscono sugli stessi dati che partono tardi, quindi la distanza fra le divisioni può ridursi | 0-1: lo strumento c'è già (`weighted_split.py`), costa solo tempo di compilazione (27-55 minuti per divisione su 4 core con uno o tre tentativi, di più con sei) | basso sul costo; sul numero è una lotteria con quattro estrazioni | **fatta oggi** (§1). Resta: 4-8 divisioni nello script dell'altro account, con 6 tentativi e la corsia. Confermata se la migliore batte quella di serie di almeno il 3 %, bocciata sotto |
| 2 | **Leggere il lotto senza aspettare il campanello** (già nominata due volte nei fogli dello scambio come riserva, mai contata su lr10) | scambio | lo scambio scende al massimo di 288 cicli (una lettura, MISURATA su una F2 vera) o di 531-533 (STIMATO per otto FPGA): da 1.636-1.919 a 1.103-1.386. Con A e l'idea 1: da 2.622 a 2.265 (se il risparmio è 533) o a 2.334 (se è solo 288) | **Sì con A e B.** Con le scadenze si sovrappone: accorciano la stessa strada, ne basta una che la porti sotto il calcolo | 3-5 per circuito e prove, più una corsa su F2 | medio: cambia il circuito dello scambio, costa banda (una lettura per mittente a ogni giro), e l'ordine vero delle scritture su F2 non è noto | il conto è fatto (§3). Resta la prova nel banco con la memoria host finta: 1-2 giorni. Confermata se, riletture comprese, toglie almeno 250 cicli alla FPGA che riceve di più; bocciata sotto |
| 3 | **Capire perché in certe FPGA l'ultimo dato parte tardi**, per scegliere la divisione apposta e non a sorte (diagnosi prima) | scambio (partenza dell'ultimo dato) | nelle quattro divisioni l'ultimo dato della FPGA più tarda parte fra il ciclo 710 e il 1.047 (MISURATO). Nella divisione di serie la FPGA più tarda parte 188 cicli dopo la più tarda delle altre sei. Quanto se ne prende apposta non si sa | con A sì; con B e con le scadenze si sovrappone in parte | 0,5 la diagnosi, più una compilazione; 3-5 il rimedio | alto: può risultare che non c'è niente da prendere | scomporre il cammino dell'ultimo dato della FPGA 7 della divisione di serie: attesa del risultato, invii, salti nella rete, posto libero nel core |

**In ordine: 1, 2, 3.** La 1 non costa lavoro, non tocca né il circuito né il compilatore ed è misurata. La 2 dà di più quando è lo scambio a frenare, ma chiede circuito e una corsa su F2. La 3 serve a trasformare la sorte della 1 in una scelta.

**Cosa vendiamo e a chi:** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO oggi, gratis, nel container (4 core, 15 GB):** sette compilazioni di lr10 con memoria, 8 FPGA da 324 core, compilatore v4 al commit `2041ae2c` (lo stesso della prima prova dell'altro account), mai cambiato su disco. Il file del chip ha la stessa impronta di quello del repository (`219896a3…`). La corsa di controllo a 14 stadi, con il peso di oggi, ridà la stessa divisione e gli stessi cicli già pubblicati (2.862, `lr10-program/results/lr10-compile.txt`). Ogni programma è passato dal controllo del compilatore, che scrive il rapporto solo se gli errori sono zero (`compilatore-v4/compila4.py righe 456-466`).
- **Un file perso:** il registro (`.log`) della corsa `ops-L5` è stato sovrascritto alla fine della corsa, perché avevo corretto `run.sh` mentre girava. Il rapporto (`results/ops-L5.rapporto.json`) è intero ed è quello che conta; per quella corsa il secondo modo di lettura è `read_reports.jq` sul rapporto, e manca il terzo (dal registro). Non l'ho rifatta: sono 50 minuti per riavere le stesse righe.
- **RIPORTATO dal repository:** la lettura di una riga dalla memoria dell'host dura 288 cicli (misurata su una F2 vera, `fase3a/risultati/corsa-21-12.txt`); i cicli con la corsia (`corsia-lr10/risultati/`); lo scambio di 1.636-1.919 cicli (`lavori-lanciabili/road/road_numbers.csv`).
- **RIPORTATO da Mirco, non revisionato:** 2.805 cicli per A, 2.272 per A + B su una FPGA. La mia corsa con la divisione di serie dà 2.890 con 3 tentativi; loro ne usano 6 (script `short-wait/run.sh` dell'altro ramo, scambio di serie 1.919, una divisione sola). I loro risultati non sono ancora nel repository: non li ho potuti mettere accanto ai miei.
- **STIMATO:** il risparmio dell'idea 2 (misurata è la lettura, il risparmio è un modello ed è un massimo); il fattore 1,5 e i 101 cicli in più per otto FPGA insieme (`fase3a/conto/otto.py`); tutto quello che è in "×": il motore non ha mai girato con lr10 su 8 FPGA.
- **NON verificato:** più di quattro divisioni; le divisioni con 6 tentativi e con la corsia; quale delle quattro è la migliore a pari tentativi (due hanno un tentativo solo); la divisione salvata passata al compilatore con `--divisione` (non eseguito; dal codice sì: `compilatore-v4/fronte.py` rilegge proprio i tre campi del file salvato e controlla l'impronta del chip, e lo script dell'altro account usa già `--divisione`); che il circuito dello scambio possa davvero leggere senza campanello su F2 (ordine delle scritture, banda); il clock a 250 MHz (il più alto ottenuto è 229,9 con 64 core); i ritardi veri fra 8 FPGA.
- **Il numero "oggi 3.546" del messaggio di Mirco non l'ho trovato come numero di cicli di lr10** (cercato `3546` e `3.546` in `docs/` e `lab/` dei due rami; la cifra compare in una ventina di file con altri sensi, per esempio come ultimo invio o calcolo del Rocket a 64 core in `compilatore-v4/risultati/p7-c64-n1.txt`). Il foglio della strada dà 3.717 (un tentativo, scambio vecchio 2.288). Qui non lo uso: parto dalle compilazioni di oggi.
- **Quale stima dello scambio uso:** sempre la nuova (1.636-1.919), e nei conti il suo estremo alto, 1.919. Dove uso la vecchia (2.288) lo scrivo. Il viaggio non accelera con il clock.
- **Calcoli:** ognuno ha un programma e un secondo modo scritto a parte in `lab/rtl-fpga/speed-ideas/`; `make_results.sh` li rifà tutti e si ferma alla prima differenza. Alla fine `check_numbers.py` controlla che ogni numero di questo foglio con tre o più cifre, o con la virgola, fuori dai nomi di file, compaia in un risultato stampato o in `cited.csv` (i numeri presi da altri file, con il file). È una rete contro i numeri scritti a mano, non una prova: un numero sbagliato che compare altrove nei risultati passa. Per i conti piccoli (`no_bell`, `balance_gain`, `late_send`, `speed`) il secondo modo è la stessa formula in un'altra lingua: prende un errore di battitura, non un modello sbagliato. Per i rapporti del compilatore i modi sono tre: `read_reports.py`, `read_reports.jq` (stesso rapporto, altri campi) e `read_reports.awk` (dal registro). I confronti fra due corse sono in `results/compare.txt` (`compare.py` e `compare.jq`).

## 1. Che cosa ho misurato oggi
Tutte con lr10 con memoria, 8 FPGA da 324 core. "Calcolo" è il ciclo senza scambio, prendendo per ogni FPGA il tentativo migliore; "ciclo" conta lo scambio (per ogni FPGA: il più lungo fra il suo calcolo e "ultimo dato + stadi + scambio"). I calendari fatti contando lo scambio non sono gli stessi di quelli senza: per questo in due righe il "calcolo" è un ciclo più lungo del "ciclo". "Seme" è il seme del programma che divide il chip fra le FPGA (KaHyPar); "tentativi" sono i semi del calendario.

| Corsa | Peso | Seme | Stadi | Tentativi | Scambio | FPGA più piena, istruzioni | Parole che attraversano | Calcolo | Ultimo dato (la FPGA più tarda) | Ciclo con lo scambio |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `ops-L14` | di oggi | 1 | 14 | 1 | senza | 540.817 (media × 1,068) | 2.932 | 2.862 | | non contato |
| `words-L14` | stima | 1 | 14 | 1 | senza | 520.295 (media × 1,028) | 2.790 | 2.922 | | non contato |
| `ops-L5` | di oggi | 1 | 5 | 3 | 1.919 | 540.598 | 2.932 | 2.322 | 966 | **2.890** |
| `words-L5` | stima | 1 | 5 | 3 | 1.919 | 520.295 | 2.790 | 2.266 | 698 | **2.622** |
| `words-L5-X1386` | stima | 1 | 5 | 3 | 1.386 | 520.544 | 2.790 | 2.266 | 717 | **2.265** |
| `ops-L5-split2` | di oggi | 2 | 5 | 1 | 1.919 | 533.513 (media × 1,054) | 2.891 | 2.680 | 710 | **2.679** |
| `words-L5-split2` | stima | 2 | 5 | 1 | 1.919 | 531.903 (media × 1,051) | 2.745 | 2.576 | 1.047 | **2.971** |

- **Il peso nuovo non è confermato, e non è bocciato.** Con il seme 1 la FPGA più piena scende del 3,8 % e il ciclo da 2.890 a 2.622. Con il seme 2 la più piena resta quasi uguale (−0,3 %) e il ciclo sale da 2.679 a 2.971 (un tentativo). A 14 stadi, un tentativo, 2.922 contro 2.862. A suo favore: sul solo calcolo, tentativo 1, è meglio con tutti e due i semi (2.392 contro 2.620, 2.576 contro 2.680). Sono troppo poche corse per dire sì o no.
- **Conta la divisione.** Stesso peso, altro seme: da 2.890 a 2.679 con il peso di oggi (−211), da 2.641 a 2.971 con la stima (tentativo 1).
- **Da dove viene la differenza.** In tre divisioni su quattro il ciclo è "ultimo dato + 5 + 1.919" della FPGA più tarda, e quell'ultimo dato parte al 966, 717 o 1.047 secondo la divisione. Nella quarta (`ops-L5-split2`) l'ultimo dato parte al 710, la strada dello scambio è 2.634, e il ciclo 2.679 è il calcolo della FPGA 1 con un tentativo solo. Nella divisione di serie sono due FPGA a partire tardi: la 7 (966-1.026 nei tre tentativi) e la 0 (858-940); le altre sei stanno fra 566 e 778.
- **Nelle due divisioni con tre tentativi, i tentativi spostano poco il ciclo con lo scambio e molto il calcolo.** Divisione di serie: 2.890, 2.950, 2.923. L'altra: 2.641, 2.688, 2.622. Invece sul solo calcolo una FPGA sola cambia fino a 354 cicli fra i tentativi, e per questo sul calcolo le divisioni non si possono ordinare con così poche corse (per tentativo: 2.620, 2.322, 2.676 contro 2.392, 2.494, 2.557).
- **Che la divisione conti si era già visto in piccolo** e non era stato seguito: lr10 senza memoria, 266 core, 14 stadi, senza scambio, 3.074 con il seme 1 e 3.164 con il seme 2 (`lr10-fnxir/RISULTATI-LR10.md`, che mette "altri semi della divisione" fra le cose non provate). Di nuovo qui c'è la misura a 5 stadi con lo scambio, dove la differenza è molto più grande.
- **La corsa a 1.386 non è una misura indipendente:** i calendari senza scambio sono gli stessi di `words-L5`, cambia il conto del periodo e la scelta del tentativo. Dice che con quello scambio comanda di nuovo il calcolo.

Righe stampate e rapporti: `lab/rtl-fpga/speed-ideas/results/` (`reports.txt`, `reports-short.txt`, `compare.txt`).

## 2. Idea 1: provare più divisioni fra le FPGA e tenere la migliore
**Il difetto di oggi.** Il compilatore divide il chip fra le 8 FPGA una volta sola, con il seme 1 (`fase2/compilatore/dividi_fpga.py`), e poi prova più calendari su quella divisione. Ma su lr10 con 5 stadi, in tre divisioni su quattro, il ciclo lo decide l'ultimo dato che parte verso le altre FPGA, e quello dipende dalla divisione molto più che dal calendario.

**L'idea.** Fare più divisioni (altri semi, e anche l'altro peso), compilare ognuna e tenere quella con il ciclo più corto. Il programma che esce è un programma vero, controllato come gli altri: non c'è niente da stimare.

**Che cosa ho visto (MISURATO, §1):** quattro divisioni, ciclo con lo scambio 2.641, 2.679, 2.890, 2.971 con il tentativo 1. Quella di serie è la terza su quattro. Con tre tentativi: 2.890 la divisione di serie, 2.622 l'altra con il seme 1; le due con il seme 2 hanno un tentativo solo.

**Quanto può dare.**
- *Con A, contando lo scambio (stima nuova, 1.919):* da 4,33× a 4,78× a 250 MHz. Con più di quattro divisioni il migliore può solo scendere; di quanto non si sa, quattro estrazioni non dicono com'è fatta la sorte.
- *Con la corsia (B): non misurato.* B porta in corsia le catene critiche, e le scadenze dell'altro account fanno partire prima i dati: tutte e due lavorano su quello che qui distingue una divisione dall'altra. Può restare tutto il guadagno, o poco.
- *Quando comanda il calcolo* (per esempio dopo l'idea 2): le quattro divisioni danno 2.392-2.680 di solo calcolo con un tentativo. Anche lì scegliere aiuta, ma lì contano molto anche i tentativi del calendario.

**Il peso nuovo, che era l'idea di partenza: non confermato.** Sul ciclo con lo scambio ha vinto con un seme e perso con l'altro; non lo ritiro, lo metto fra le divisioni da provare. Resta vero che la divisione di serie lascia una FPGA al 6,8 % sopra la media, e che con la corsia togliere quel carico varrebbe fra l'1,8 e il 3,7 % (STIMATO, `results/balance-gain.txt`: 2.272 diventerebbe 2.187-2.231; con la più piena uguale alla media 2.127-2.203). Ma per prenderlo serve un peso che conti le istruzioni davvero (il repository ha `divisione-urgenti/pesi.py`), e non l'ho provato.

**Rischio: basso sul costo.** Non cambia né il circuito né il compilatore: `weighted_split.py` si mette davanti al compilatore e gli cambia solo seme e peso in memoria. Costa tempo di compilazione: 27-55 minuti per divisione su 4 core (uno o tre tentativi). Sul numero vale la lezione di `divisione-urgenti/RISULTATI.md`, "il caso pesa quanto l'idea": qui il caso lo si usa invece di subirlo, ma il guadagno di domani non è promesso.

**Che cosa serve per chiuderla:** far girare 4-8 divisioni nello script dell'altro account, con i loro 6 tentativi e con la corsia. Sono compilazioni gratis. **Regola scritta prima di misurare (decisa da Claude, da rivedere):** confermata se, a pari tentativi e con la corsia, la migliore batte quella di serie di almeno il 3 % sul ciclo con lo scambio; bocciata sotto. La divisione da 2.622 è salvata in `results/split-words.json.xz`.

## 3. Idea 2: leggere il lotto senza aspettare il campanello
**Come funziona oggi** (`scambio-pcim/PROGETTO-scambio.md` §4). Chi riceve legge dalla memoria dell'host prima una riga di "campanelli", che dice se un lotto è arrivato, e solo dopo le righe del lotto. Sono due letture in fila, e ogni lettura costa 288 cicli (MISURATO su una F2 vera: minimo 284, massimo 312).

**L'idea.** I lotti hanno posto e lunghezza fissi, e la testata porta già numero, sessione e controllo (CRC). Chi riceve può leggere direttamente le righe attese: se arriva troppo presto il controllo non torna e rilegge. Si toglie una lettura.

**Non è nuova del tutto:** `PROGETTO-scambio.md` (riga 67) la nomina come riserva ("toglie una lettura (288 cicli) e costa banda. Non si fa adesso"), e la revisione di quel progetto (`scambio-pcim/gstack/01-plan-eng-review-giro1.md`, riga 72) ne dà il costo: una lettura per mittente a ogni giro. Allora, sul Rocket a 64 core, non serviva. **Di nuovo c'è il conto su lr10,** dove lo scambio è proprio la strada che frena.

**Quanto può dare, contando lo scambio (stima nuova).** Misurata è la durata di una lettura; il risparmio è un modello, ed è un massimo (le riletture lo riducono). Per otto FPGA il conto dà 533 cicli, il banco dello scambio 531.

| | Scambio oggi | Senza campanello | Ultimo dato permesso per stare in 2.277 (5 stadi) |
| --- | --- | --- | --- |
| Ritardi di una FPGA (misurati) | 1.073-1.356 | 785-1.068 | da 916-1.199 a 1.204-1.487 |
| Ritardi di otto FPGA (STIMATI: × 1,5 + 101) | 1.636-1.919 | 1.103-1.386 | da 353-636 a 886-1.169 |

- L'ultimo dato a 5 stadi parte al 698 con la divisione da 2.622 e al 966 con quella di serie (MISURATO): **oggi non ci sta (353-636); senza campanello quello della prima ci sta (886-1.169), quello di serie solo con la stima bassa dello scambio**. Con la divisione di serie però il calcolo da solo è 2.322, sopra 2.277 in ogni caso.
- Con la divisione da 2.622: ciclo **2.265** (compilato con lo scambio a 1.386) contro 2.622. Con la divisione di serie: 2.357 contro 2.890 (CALCOLATO: 966 + 5 + 1.386).
- Se il risparmio vero fosse solo quello di una lettura (288): 2.334 con la prima, 2.602 con quella di serie.
- Con la stima vecchia dello scambio (2.288) non basta: 2.458 con la prima.

**Si somma?** Con A e B sì: accorcia il viaggio, loro accorciano il calcolo e la partenza. Con le scadenze dell'altro account **si sovrappone**: tutte e due servono a portare la strada dello scambio sotto il calcolo. Se le scadenze bastano da sole, questa diventa margine contro ritardi veri peggiori della stima.

**Rischio: medio.** È un cambio al circuito dello scambio (`fnxs_receive`, file dell'altro account): qui non l'ho toccato. Su F2 non si sa in che ordine si vedono le scritture: le riletture possono mangiare una parte del guadagno. Le FPGA che parlano con tutte le altre leggerebbero di più: la banda va contata.

**La prova gratis più piccola che resta:** nel banco con la memoria host finta (`scambio-pcim/bench`, prova "durata") far leggere le righe senza campanello e contare cicli, riletture e banda sulla FPGA che riceve di più. 1-2 giorni. **Regola scritta prima di misurare (decisa da Claude, da rivedere):** confermata se, riletture comprese, toglie almeno 250 cicli alla FPGA che riceve di più; bocciata sotto. La conferma finale è solo su F2.

## 4. Idea 3: capire perché in certe FPGA l'ultimo dato parte tardi (prima una diagnosi)
**L'indizio, MISURATO oggi.** A 5 stadi, con la divisione di serie, l'ultimo dato parte:
- nella FPGA 7 al ciclo 966, 1.026, 999 (i tre tentativi); nella FPGA 0 all'858, 885, 940;
- nelle altre sei fra il 566 e il 778.

Non dipende dal tentativo (i tre sono vicini) e non dipende da quanto lavoro urgente c'è: la FPGA 5 ne ha più del doppio (15.911 istruzioni urgenti contro 7.094 e 6.447) e parte al 590-605. Da che cosa dipende resta da capire: la mia ipotesi, non misurata, è la forma delle catene che finiscono in quelle due FPGA. Nelle altre tre divisioni la FPGA più tarda parte al 710, al 717 e al 1.047: la stessa cosa vista da fuori.

**Un secondo indizio, debole.** Nelle misure vecchie a 14 stadi (lr10 senza memoria, `compilatore-v4/risultati/batches-measure.txt`) l'ultimo dato partiva al 940-1.168. A 5 stadi l'attesa di ogni risultato è più corta del 64 %, ma con la divisione di serie l'ultimo dato parte al 966: quasi uguale. Sono corse diverse in più cose, quindi vale poco; dice solo che una buona parte di quel cammino non è attesa del risultato (`results/late-send.txt`).

**L'idea.** Se si capisce che cosa fa partire tardi una FPGA, la divisione si può scegliere apposta: dando un voto a ogni divisione prima di fare i calendari (e allora l'idea 1 costa minuti invece di ore), o dicendolo al programma che divide. E se il ritardo è fatto di invii fra core lontani e di salti nella rete, c'è anche un rimedio dentro la FPGA: oggi il lavoro urgente è sparso in parti uguali fra tutti i 324 core (`compilatore-v4/dividi4.py`), e tenerlo in pochi core vicini toglie invii e salti. Se invece è una catena lunga di calcoli, dentro la FPGA non c'è rimedio e serve la corsia (B).

**Quanto può dare:** portare le due FPGA tarde della divisione di serie al livello delle altre varrebbe 188 cicli sulla strada dello scambio (966 contro 778). Quanto se ne prende davvero non si sa prima della diagnosi. Agisce solo sulla strada dello scambio: quando comanda il calcolo non dà niente.

**La prova gratis più piccola (mezza giornata, più 50 minuti di compilazione):** rifare la corsa `ops-L5` tenendo i calendari (`run.sh` li cancella alla fine, quindi oggi non ci sono più) e scomporre il cammino che porta all'ultimo dato della FPGA 7 in quattro parti: attese del risultato, invii, salti nella rete, attesa di un posto libero nel core. **Bocciata** se invii e salti sono meno del 15 % del cammino e niente di quello che si vede distingue la FPGA 7 dalle altre. Gli strumenti ci sono (`fase2/analisi/misura_limite_rete.py`).

**Rischio: alto.** La diagnosi può dire che non c'è niente da prendere. B porta già le catene critiche nella corsia, e le scadenze dell'altro account lavorano sulla stessa partenza.

## 5. Che cosa ho guardato e non propongo
- **Clock a 250 MHz: niente di nuovo.** Non si sa quale percorso ferma il core a 229,9 MHz (`../lavori-lanciabili/SINTESI-V4-24-12.md`): senza quel dato ogni idea è al buio, e leggere il rapporto intero della sintesi è già un passo della strada.
- **Pesare la divisione con una stima delle istruzioni:** provata oggi, non confermata (§1 e §2).
- **Togliere lavoro ai core più pieni dentro una FPGA.** Guardato: a 5 stadi il programma del core più lungo è fra il 9,9 e il 25,5 % sopra la media dei core della sua FPGA (`results/compare.txt`; una parte di quelle parole sono attese). Un secondo giro della divisione fra i core, con pesi che contino anche invii e copie, potrebbe prenderne una parte: nella seconda opinione era stimato 1-3 %, senza prova. Non è fra le tre perché vale poco e tocca la divisione fra i core, dove lavorano già A e B.
- **Un altro modo di tagliare il chip.** Nella divisione di lr10 senza memoria salvata nel repository, dei 2.399 valori che attraversano, tutti tranne due da 1 bit sono registri dei canali della rete del chip (`lr10-fnxir/risultati/attraversano-10x10-senza-morti-s1.tsv.xz`): il taglio passa già nel posto giusto. Quello che cambia fra una divisione e l'altra è quali pezzi finiscono insieme (idea 1).
- **Spostare il taglio dall'altra parte di quei registri:** per ragionamento dà lo stesso limite delle scadenze (`gstack/01-office-hours.md`, riga 5 della tabella). È un ragionamento, non un conto fatto con un programma.
- **Spargere il lavoro urgente fra i core:** il compilatore lo fa già.
- **Da FPGA a FPGA senza l'host:** su F2 non esiste (`provider/CONFRONTO-PROVIDER-FPGA.md`).
- **Riscrivere le catene critiche per farle meno profonde, chiudere la distanza fra calendario e limite (con la corsia da 0,1 a 6,9 %, `results/bound-gap.txt`):** toccano le stesse attese di A e B, o valgono poco.
- **354 core, due cicli in volo, esecuzione selettiva:** sono già nel §2 del foglio della strada e non ho niente di nuovo da aggiungere.

## 6. Che cosa decide Mirco
Niente parte da solo. **Una domanda: passo all'altro account l'idea 1, perché provino 4-8 divisioni con i loro 6 tentativi e con la corsia?** Costa 0 €. Consiglio: sì. Le idee 2 e 3 restano scritte qui e non partono senza un tuo sì: la 2 tocca il circuito dello scambio, che è dell'altro account.

## 7. Revisioni
- gstack `office-hours` per scegliere le idee: `gstack/01-office-hours.md`. Seconda opinione indipendente: `gstack/02-seconda-opinione.md`. Le idee scelte lì erano tre; la prima (il peso) è cambiata dopo le prove, come scritto sopra.
- **Giro 1.** gstack `review` completa (`gstack/03-review-giro1.md`): 0 critici, 1 alto, 5 medi, 11 bassi. Revisore esterno (`gstack/04-revisore-esterno-giro1.md`): pulito, con 6 medi e 6 bassi. Il rilievo alto: il guadagno in cicli dell'idea 1 non era misurato alla pari. Corretto facendo la corsa che mancava (`ops-L5`).
- **Giro 2.** gstack `review` completa (`gstack/05-review-giro2.md`): pulito, 0 critici, 0 alti, 1 medio, 5 bassi. Revisore esterno nuovo (`gstack/06-revisore-esterno-giro2.md`): pulito, 1 medio, 5 bassi. Il medio, lo stesso per tutti e due: il guadagno sul calcolo non si distingue dal caso. Corretti tutti; metodo cambiato per i numeri scritti a mano (`check_numbers.py`), che ha trovato un numero sbagliato in più.
- **Dopo il giro 2** ho fatto le due corse con un'altra divisione, che hanno cambiato l'idea 1.
- **Giro 3**, sul foglio riscritto. gstack `review` completa (`gstack/07-review-giro3.md`): pulito, 0 critici, 0 alti, 3 medi, 5 bassi. gstack `plan-ceo-review` sul foglio (`gstack/08-plan-ceo-review-giro3.md`): pulito, 4 medi, 5 bassi. Revisore esterno nuovo (`gstack/09-revisore-esterno-giro3.md`): pulito, 1 medio, 4 bassi. Il medio comune: una delle quattro divisioni è frenata dal calcolo e non dallo scambio, quindi "la migliore delle quattro" non era provato a pari tentativi. Corretti tutti.
- **Giro 4**, sulle correzioni. gstack `review` completa, fatta girare in una copia del repository (`gstack/10-review-giro4.md`): pulito, 0 critici, 0 alti, 1 medio, 3 bassi. Revisore esterno nuovo (`gstack/11-revisore-esterno-giro4.md`): pulito, 0 medi, 1 basso. Tutti e cinque di testo o di etichetta; corretti.
- **Giro 5**, rilettura delle sole correzioni del giro 4 da un revisore esterno nuovo (`gstack/12-rilettura-giro5.md`): **pulito, zero rilievi.** Metodo cambiato: dopo due giri con soli rilievi di testo non ho rifatto un giro intero uguale, ho fatto rileggere il diff con sei controlli scritti.
- **In tutto: 5 giri.** Critici 0 in ogni giro. Alti: 1 al primo giro, poi 0. Ultimo esito: pulito.
