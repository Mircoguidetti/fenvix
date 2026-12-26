# Contratto ISA del motore, versione 4 (revisione 4.3): due Vcycle in volo (24/12/2026)

Stato: **proposta scritta e provata su un modello e, per V = 1, su un core RTL in simulazione; non ancora adottata** (revisione: §14; cambi: §15). Il core e il modello C++ di oggi seguono la
versione 2 (`contratti/ISA.md`), che resta valida e non è stata toccata; il compilatore vero scrive ancora la versione 1
(`compila.py` r. 173). Lavoro del piano:
`PIANO-v4.md`, tabella dell'ISA v4 (fase 2), e §11, decisione D4 (core subito, v4 scritta in parallelo).

- Parte dalla versione 2: tutto quello che qui non è scritto resta com'è là (semantica delle istruzioni, rete, forma
  dei valori, banco diviso).
- Tabella delle istruzioni: `isa-v4.csv`, qui accanto (stesso formato di `contratti/isa.csv`).
- Modello di riferimento, compilatore di prova, prove e guasti: `lab/rtl-fpga/isa-v4/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, 22/12, `lab/rtl-fpga/isa-v4/`, uscite in `risultati/`):**
  - 856 programmi a caso (398 con un Vcycle in volo, 458 con due; da 1 a 3 FPGA, tori fino a 4 × 3), 19.075 Vcycle:
    registri, copie, cassette, memorie e uscite uguali a un interprete RTL scritto a parte, a ogni fermata. Sono a caso
    i ritardi dello scambio e del credito, le pause, le partenze e la misura delle zone doppie; 242 programmi hanno
    letture di memoria anticipate, 172 aspettano a clock fermo invece che con la pausa (§5.3). Dei 458 programmi con due
    Vcycle, 457 hanno istruzioni nei due stadi;
  - un banco di prova con memoria, che risponde alle uscite: 321 programmi, 142 fermate prima di N, depositi. Non vede mai
    un Vcycle che poi si butta (§5.5);
  - 179 guasti messi apposta su regole del contratto, 179 presi; 190 usi sbagliati fatti a mano, tutti rifiutati con
    l'errore giusto; tolto uno alla volta ognuno dei 102 controlli del modello, 93 fanno fallire una prova e per 2 la
    prova non finisce più (gli altri 7 sono controlli del modello su sé stesso: nessun programma accettato li ha fatti
    scattare);
  - le regole che evitano i blocchi (§5.1, §5.5) servono davvero: senza, la macchina si blocca; con le regole, mai;
  - la durata minima di una pausa (§5.3) è quella giusta: con un ciclo in meno due messaggi si scontrano (tori 3 × 2
    e 4 × 3);
  - la codifica: ogni parola della v2 ha gli stessi bit in v4, con `u` = 0; le operazioni danno gli stessi valori del
    modello v2 della fase 3.
- **Una regola che il modello non può controllare del tutto:** lo stadio di una `LUT` non è scritto da nessuna parte
  (§2.2). Se una `LUT` legge un temporaneo del Vcycle accanto, o un'altra istruzione legge il risultato di una `LUT` del
  Vcycle accanto, il modello non dà errore: lo vede solo il confronto con l'RTL.
- **NON verificato:**
  - su chip veri: i circuiti di prova sono piccoli (parole da 16 bit, da 7 a 38 operazioni, fino a 94 con le letture
    anticipate). Serve il compilatore vero (righe dopo del piano: schedule modulare 5 g, doppia copia 2 g, scambi 4 g);
  - quanto si guadagna davvero: i numeri di §9 sono STIMATI, e il guadagno pieno è un limite alto;
  - quanti registri in più servono con due Vcycle in volo; con V = 1, dividendo le `XRCV` fra i core, il più carico ne vuole
    fino a 384 e non 256 (§9);
  - il circuito: per V = 1 c'è l'RTL, provato in Verilator (`docs/rtl-fpga/core-v4/RISULTATI-core-v4.md`); niente RTL per V = 2, niente
    sintesi. I costi di §10 sono STIMATI.
- Il compilatore di prova non sa fare 4 programmi su 860 (due circuiti, ognuno con V = 1 e V = 2): registri singoli che si
  scambiano il valore in cerchio nello stesso Vcycle chiedono un temporaneo che lui non mette. È un limite suo, non del
  contratto.

## 1. Macchina: cosa si aggiunge alla v2

| Nome | Cosa | Valore proposto |
| --- | --- | --- |
| V (`voli`) | Vcycle in volo nello stesso momento: 1 o 2 | lo sceglie il programma |
| Rd | registri della **zona doppia** della pipeline, per core: 0 ... Rd − 1 | multiplo di 32 (il modello accetta ogni numero pari) |
| Rnd | registri della zona doppia della rete, uguale per tutti: R − Rn ... R − Rn + Rnd − 1 (R − Rn pari) | multiplo di 32 |
| Cp | posti della **cassetta** di ogni core; ogni posto ha due copie da 16 bit | 256 (STIMATO, §9), tetto 2.048 |
| X | cicli che il compilatore conta per uno scambio: dall'`XSEND` arrivato nella sua coda al lotto pronto nelle cassette di chi riceve e visto dal suo motore | t_x × clock (il trasporto) + scambio dentro la macchina + decisione del motore. Nel core v4 un limite alto per ogni programma lo dà il caricatore (`scambio_massimo`); numeri in §9 |
| Q | lotti uguali che il trasporto sa tenere prima di fermare chi manda, almeno 1 | 2 |

La **cassetta** è una memoria piccola dentro ogni core dove arrivano i valori da fuori: dalle altre FPGA e dall'host.
Si legge con l'istruzione nuova `XRCV`. In v2 l'host scriveva questi valori nei registri, fra un Vcycle e l'altro. In v4
i valori arrivano mentre il core lavora, e il banco dei registri non ha una porta di scrittura libera (v2 §4: una
per la pipeline, una per la rete).

## 2. Esecuzione

### 2.1 Il tempo
- Il programma di un core si ripete ogni **periodo** di VCPL cicli, un periodo attaccato all'altro. Ogni periodo dà un
  Vcycle finito: la velocità è clock / VCPL.
- Il **tempo logico** di una FPGA è (j, t): periodo j, ciclo t da 0 a VCPL − 1. Avanza di 1 quando i core emettono. Fra
  due cicli logici può passare qualsiasi tempo vero (pausa, §5.3) e il risultato non cambia. Ogni FPGA ha il suo tempo
  logico: le FPGA si aspettano solo con i lotti (§5).
- Il numero j è anche il numero del Vcycle che comincia in quel periodo, e continua fra una corsa e l'altra.

### 2.2 Gli stadi
- V = 1: nel periodo j ogni istruzione lavora per il Vcycle j.
- V = 2: ogni istruzione sta in uno **stadio**. Lo stadio 0 lavora per il Vcycle j, lo stadio 1 (l'**ultimo**) per il
  Vcycle j − 1. Un Vcycle dura quindi 2 · VCPL cicli, ma ne finisce uno ogni VCPL.
- Il bit `u` dell'istruzione vale 1 se sta nell'ultimo stadio di un programma con V = 2. Con V = 1 vale sempre 0.
  Quattro istruzioni non hanno `u`:
  - `LST` sta sempre nell'ultimo stadio;
  - `XRCV` sta sempre nello stadio 0;
  - `LUT` può stare in tutti e due, ma non ha un bit libero per dirlo. Per i **controlli** e per il primo periodo di una
    corsa (§2.4, §2.5, §2.6) conta come stadio 0: quindi dall'ultimo stadio non può scrivere un posto di architettura, e
    nel primo periodo lavora a vuoto su un temporaneo. Per i **nomi** (§2.3) vale lo stadio vero, che il compilatore sa;
  - `NOP` non fa niente.
- Gli effetti di un'istruzione dell'ultimo stadio (di ogni istruzione, se V = 1) devono arrivare entro la fine del
  periodo, come in v2: t + L ≤ VCPL, o t + L + h + 1 ≤ VCPL per un `SEND`. In ogni programma L ≤ VCPL.
- Gli effetti dello stadio 0 con V = 2 possono arrivare nel periodo dopo, ma non oltre: t + L + h + 1 ≤ 2 · VCPL per un
  `SEND` (per gli altri basta L ≤ VCPL). Le regole strette della v2 (letture con una scrittura in volo, due effetti
  sullo stesso registro, `LLD` con una `LST` in volo, scontri sulla rete) valgono sul tempo logico anche a cavallo di
  due periodi.

### 2.3 La doppia copia nei registri
- Un registro della zona doppia ha un **nome** e un registro **fisico**: fisico = nome XOR (j mod 2), solo sul bit
  basso. Fuori dalle zone doppie il fisico è il nome.
- Il fisico si decide all'emissione, con il j di quel momento. Per un `SEND` lo decide chi manda: per questo Rnd è
  uguale per tutti.
- Serve ai valori che vivono più di VCPL cicli: con due Vcycle in volo il valore nuovo arriva prima dell'ultima lettura
  di quello vecchio. Una vita più lunga di 2 · VCPL non è permessa.
- Regola per il compilatore: un valore scritto con il nome n nello stadio s si legge, nello stesso Vcycle, con il nome
  n XOR s XOR s', dove s' è lo stadio di chi legge.

### 2.4 I posti di architettura
Sono i registri nominati nella mappa dei nomi: padrone e copie di ogni registro RTL, e le uscite. S(k) è lo stato con
cui comincia il Vcycle k, O(k) le uscite del Vcycle k.
- Un posto **singolo** ha un registro solo, fuori dalle zone doppie.
- Un posto **doppio** ha nella mappa un nome pari b. S(k) e O(k) stanno nel registro fisico b + (k mod 2). Il programma lo
  riscrive a **ogni** Vcycle, anche se il valore non cambia: se no un Vcycle su due legge la copia vecchia.
- Un posto di **stato** si scrive **una volta sola** per Vcycle: con due scritture, il Vcycle dopo potrebbe leggere il
  valore provvisorio. Il registro di un'uscita può fare prima da temporaneo, come fa il compilatore di oggi: conta
  l'ultima scrittura. Chi scrive il padrone di una parola scrive anche tutte le sue copie, nello stesso Vcycle.
- Quindi chi scrive un posto doppio usa questo nome:

  | | stadio 0 | ultimo stadio, V = 2 |
  | --- | --- | --- |
  | stato, S(k+1) scritto dal Vcycle k | b + 1 | b |
  | uscita, O(k) scritta dal Vcycle k | b | b + 1 |

  Con V = 1 vale la colonna "stadio 0".

**Quando si legge.** Il Vcycle k legge S(k) solo dopo che il Vcycle k − 1 l'ha scritto, oppure S(k + 1) dopo averlo
scritto lui. Lo stesso per la memoria: una `LLD` del Vcycle k viene dopo tutte le `LST` di k − 1 e prima di quelle di k
su quella parola. Se no il risultato dipende da come l'host divide le corse. Il modello lo controlla.

### 2.5 Cosa si può buttare
Con V = 2, quando il motore si ferma, un Vcycle è a metà: ha fatto lo stadio 0 e basta. Il motore lo **butta** e lo
rifarà da capo. Per poterlo fare:
- lo stadio 0 non scrive mai un posto singolo, né la copia di un posto doppio che serve ancora, né la memoria (`LST`
  sta nell'ultimo stadio);
- un valore che passa da un Vcycle al successivo passa solo da un posto di **stato**, da una memoria RTL o dalla cassetta. Da
  un'uscita no: nel programma non si rilegge nel Vcycle dopo;
- una `LST` con il predicato a 1 scrive solo parole di una memoria con un nome (§8): la fotografia salva solo quelle. Una
  `LLD` può leggere qualunque parola, ma quelle senza nome non hanno un valore che conta;
- passa solo il valore V: il **riporto** C di un posto di stato si legge solo nello stesso Vcycle che l'ha
  scritto, perché il deposito e la fotografia (§6) non lo conservano;
- una **costante** (un registro con un valore iniziale che non è un posto di architettura) sta fuori dalle zone doppie e
  non si scrive mai. Sta sempre in `init`, **anche se vale 0**: il compilatore di oggi gli zeri non li scrive
  (`compila.py` r. 149-155), e in v4 un registro fuori da `init` è un temporaneo;
- un'uscita che non cambia mai è una costante, con il suo valore in `init`. Le altre uscite non hanno un valore iniziale.

A motore fermo tutti gli altri registri non hanno un valore che conta.

### 2.6 La corsa
L'host non avvia più un Vcycle alla volta: avvia una **corsa** di N Vcycle, N ≥ 1. A ogni FPGA dà quattro cose: N, la
maschera della fermata, il numero della corsa e se gli ingressi sono fermi (§5.5), uguali per tutte. Le FPGA possono
partire in momenti diversi. **All'avvio ogni FPGA dimentica quello che resta del Vcycle buttato:**
- le raccolte a metà dei lotti che manda (§5.1);
- quali lotti sono arrivati: gli ingressi di j e dei Vcycle dopo si aspettano di nuovo, e così gli `stato` e le
  `fermata` da j in poi. Per lo stato di j − 1 non si aspetta niente: S(j) è già nella cassetta;
- le due parole della fermata.

Senza questo, il Vcycle rifatto userebbe in silenzio i valori di quello buttato.

1. Nel primo periodo di una corsa, con V = 2, le istruzioni dell'ultimo stadio (`u` = 1 e `LST`) non fanno niente:
   lavorerebbero per un Vcycle che è già finito.
2. Alla fine di ogni periodo si chiude un Vcycle: j con V = 1, j − 1 con V = 2 (non nel primo periodo).
3. La corsa finisce quando ha chiuso N Vcycle, o prima se scatta la **fermata**: una parola di 16 condizioni, calcolata
   dal programma a ogni Vcycle, messa in AND con una maschera che l'host sceglie a ogni corsa (0 se il programma non ha
   la fermata). Se il risultato non è 0, la corsa finisce con quel Vcycle. La parola arriva anche all'host (§5.1):
   quella dell'ultimo Vcycle chiuso dice **quali** condizioni sono scattate, anche se la corsa è finita per N. Una
   condizione del Vcycle k guarda i segnali **durante** k: S(k), gli ingressi di k e quello che se ne calcola. Da fermo
   l'host legge già S(k + 1): con la condizione "r = 5" il contatore r si legge 6. Chi vuole fermarsi con r = 5 nel
   registro chiede la condizione sul `next` di r. Per "un segnale cambia" il compilatore tiene il valore del Vcycle
   prima in un registro di stato in più.
4. Una FPGA è **ferma** quando non ha più niente in volo e, con V = 1, le sono arrivati tutti i lotti di stato
   dell'ultimo Vcycle. Il motore è fermo quando lo sono tutte.
5. Da fermo il numero j è quello del prossimo Vcycle, uguale in tutte le FPGA. Lo stato è esattamente S(j) e O(j − 1):
   **la fermata arriva al ciclo giusto, non a quello dopo**.

**Finire prima di N.** N sta in 32 bit e, una volta partita la corsa, non si cambia. Se a decidere è il banco di prova (fine
del test, un deposito scelto guardando O(k)), ci sono due modi:
- un ingresso da 1 bit in più, `basta`, che il compilatore mette in una condizione della fermata. L'host lo manda a 1 nel
  gruppo dell'ultimo Vcycle che vuole, e il motore si ferma lì, con lo stato giusto (provato con N = 2^32 − 1).
  Con V = 2 manda ancora un gruppo, qualunque. Un banco che
  decide guardando O(k) può fermarsi al più presto con il Vcycle k + 1;
- corse corte. È l'unico modo con gli ingressi fermi, perché durante la corsa l'host non manda niente.

L'host non smette di mandare gruppi finché il motore non si ferma: se smette, il motore lo aspetta, e riparte giusto quando
arriva il gruppo che manca. Se l'host ha perso il conto dei Vcycle, si ricaricano le FPGA.

Costo: una corsa di N Vcycle dura N + V − 1 periodi. Con V = 2 un solo Vcycle costa due periodi.

## 3. Istruzioni
Una sola istruzione nuova. Tutte le altre sono quelle della v2 con in più il bit `u`.

| Istruzione | Effetto |
| --- | --- |
| `XRCV rd, #posto` | V[rd] = la copia (j mod 2) del posto della cassetta, C[rd] = 0, al ciclo t + L. Il lotto che riempie quel posto dev'essere già arrivato (§5.2) |
| `XSEND #slot, a` | come in v2, ma la casella vale per il Vcycle dell'istruzione, e il suo lotto parte appena è completo. Ogni casella si scrive una volta per Vcycle |

## 4. Rete dentro la FPGA
Come in v2. Due messaggi non devono scontrarsi nemmeno se partono in due periodi diversi: i cicli dei collegamenti e
degli arrivi si contano modulo VCPL. Lo controlla il caricatore, perché durante una corsa una pausa può nascondere lo
scontro.

## 5. Consegne: i lotti

### 5.1 Il lotto
Un **lotto** è un gruppo di parole che viaggia insieme. Prende il posto dello scambio in un blocco solo a fine Vcycle.
Più lotti piccoli fra le stesse due FPGA fanno partire prima i valori pronti prima.

| Tipo | Da | A | Il lotto del Vcycle k porta |
| --- | --- | --- | --- |
| `stato` | FPGA | un'altra FPGA | S(k+1), va nella copia (k + 1) mod 2 |
| `ingresso` | host | FPGA | gli ingressi di k, vanno nella copia k mod 2 |
| `uscita` | FPGA | host | O(k) |
| `fermata` | FPGA | ogni FPGA, anche la sua, **e l'host** | la parola della fermata di k |

- Il lotto parte quando tutte le sue caselle sono state scritte per quel Vcycle. Con V = 2 le caselle di un lotto
  possono stare nei due stadi: servono **due raccolte** per lotto, scelte da k mod 2. Si azzerano all'avvio di una
  corsa, perché il Vcycle buttato può averne lasciata una a metà.
- Una casella può stare in più lotti (la fermata ci sta sempre), ma una volta sola in ognuno.
- Le 16 condizioni della fermata nascono **tutte nella stessa casella** di una sola FPGA. Una condizione su registri di
  altre FPGA si calcola lì, sullo stato che arriva con i lotti: costa parole di scambio e istruzioni in più, che il
  compilatore deve contare.
- Ogni lotto porta il numero del Vcycle (32 bit, i bassi di j) e il numero della corsa (16 bit). Si confrontano per
  differenza, modulo 2^32 e 2^16: un lotto è sempre a pochi Vcycle da chi lo riceve, quindi il giro non confonde. Porta
  anche il numero del lotto (l'indice in `lotti`, §8), tranne dove c'è una coda per ogni lotto.
- Le parole viaggiano nell'ordine di `voci` (§8), una da 16 bit per voce.
- L'uscita mandata all'host è quella che resta nel suo registro alla fine del Vcycle (§2.4): se il registro prima fa da
  temporaneo, l'`XSEND` viene dopo l'ultima scrittura.
- **Ordine e code:** i lotti dallo stesso mittente allo stesso destinatario arrivano nell'ordine in cui sono partiti; il
  mittente può essere l'host, che manda in ordine di Vcycle. Un lotto che aspetta l'apertura (§5.2) può fermare solo
  lotti dello **stesso mittente**. Quindi va bene una coda per ogni mittente, una per ogni coppia o una per ogni lotto
  (provate tutte e tre). Con una coda di arrivo unica per tutti i mittenti la macchina si blocca (MISURATO: 17
  programmi su 86).
- Il contratto non dice chi sposta i dati: le FPGA da sole attraverso la memoria dell'host (il modo PCIM della fase 3a) o
  l'host. Le regole sono le stesse.

### 5.2 Apertura e scadenza
- **Apertura:** un lotto entra solo quando la copia che riempie non serve più. Uno `stato` di k entra quando chi riceve è
  almeno al periodo k; un `ingresso` di k dal periodo k − 1; una `fermata` di k dal periodo k + V − 2. Prima di allora
  aspetta nel trasporto. Per la fermata servono due posti, scelti da k mod 2: quella di k può entrare quando quella di
  k − 1 non è ancora stata usata.
- **FPGA ferma:** nella cassetta non entra **nessun** lotto. Se no un ingresso in ritardo della corsa prima coprirebbe gli
  ingressi fermi appena scritti dall'host. Un lotto della corsa finita, o di una più vecchia, si **butta** subito:
  non serve più a nessuno, e se restasse lì fermerebbe quelli dietro. Uno della corsa dopo aspetta che la FPGA parta.
- **Scadenza:** ogni lotto di stato o di ingresso ha un ciclo, non più tardi del primo `XRCV` che lo legge. Se a quel
  ciclo del periodo j il lotto che serve al Vcycle j non è arrivato per intero, la FPGA va in pausa. La fermata scade
  alla fine del periodo.
- Nel primo periodo di una corsa lo stato è già nella cassetta: si aspettano solo gli ingressi.

### 5.3 La pausa
In pausa **tutti i core della FPGA smettono di emettere nello stesso ciclo**, per almeno **hmax = NX + NY − 2** cicli (e
almeno 1); quello che è già partito va avanti e arriva. Non serve fermare il clock.

Perché il risultato non cambia: durante la pausa gli effetti arrivano prima del previsto, ma nessuno se ne può accorgere,
perché leggere o riscrivere un registro con un effetto in volo è vietato. Sulla rete due messaggi, uno partito prima e
uno dopo la pausa, si allontanano: possono toccarsi solo se la differenza fra i loro salti, al più hmax, è almeno la
distanza fra le due partenze, che dopo la pausa è almeno hmax + 1.

Vale anche fermare tutto il clock dei core, come fa Manticore (RIPORTATO,
[arXiv 2301.09413](https://arxiv.org/abs/2301.09413)): lì la pausa può durare anche un ciclo. Le regole di §5.4 e §5.5 vanno
bene per tutte e due le strade. Un buco fra due periodi (per esempio i 4 cicli di preparazione del core di oggi) è una
pausa e segue la stessa regola: o non c'è, o dura almeno hmax.

### 5.4 Perché non si blocca
Il compilatore conta lo scambio lungo X ≥ 1 cicli. Con s il ciclo di emissione dell'ultimo `XSEND` del lotto, contato
dall'inizio del suo Vcycle:
- lotto di stato: s + L + X ≤ VCPL + scadenza;
- lotto di fermata: s + L + X ≤ V · VCPL.

Se lo scambio vero è più lento di X, il motore va solo più piano. **Credito:** se il trasporto ha già Q lotti uguali non
ancora entrati, chi manda va in pausa prima del prossimo `XSEND` di quel lotto. Contano anche quelli della corsa prima.
L'host fa lo stesso con i suoi ingressi: manda il gruppo dopo solo quando ogni lotto di ingresso ha meno di Q copie in
viaggio. Chi riceve rimanda indietro, per ogni lotto, quante copie ha preso o buttato; la notizia può arrivare in
ritardo di qualsiasi tempo, e chi manda si ferma solo un po' di più (provato con ritardi a caso). Chi manda non rallenta
se in Q periodi stanno insieme: la distanza fra il primo e l'ultimo `XSEND` del lotto, L, la consegna (attesa
dell'apertura compresa) e il ritorno.

Non può bloccarsi, se valgono le regole di §5.1 (code) e §5.5 (host). Si guarda la FPGA più indietro nel tempo logico, al
periodo j:
- i lotti che aspetta sono partiti, sul tempo logico, prima del punto in cui è lei; le altre sono più avanti, quindi li
  hanno già mandati;
- davanti a quei lotti, nella coda dello stesso mittente e per qualunque destinatario, non può essercene uno ancora
  chiuso: chi lo riceve è almeno al periodo j, quindi un lotto chiuso è di un Vcycle k > j ed è partito dal periodo k in
  poi, dopo quelli che servono al periodo j;
- il credito non la ferma: i lotti che ha mandato sono di Vcycle ≤ j, e chi li riceve è almeno al periodo j, quindi sono
  aperti. Se chi riceve è già fermo, li butta e il credito torna.

### 5.5 L'host
- **Ingressi a flusso:** l'host manda un gruppo per Vcycle. Con V = 2 manda un gruppo in più, quello del Vcycle che si
  butta: può avere qualunque valore che stia nella larghezza. Alla corsa dopo manda quello vero.
- **Ingressi fermi:** prima della corsa l'host scrive lo stesso valore nelle due copie e il motore non aspetta
  ingressi. Valgono anche per le corse ferme dopo; si riscrivono dopo una corsa a flusso, un caricamento o un ripristino.
  È la regola del "corri da solo" che il piano teneva per la versione 3: se si adotta la v4, la v3 non serve come versione
  a sé.
- **Uscite e parole della fermata:** l'host le svuota sempre tutte e due, anche mentre aspetta di mandare gli ingressi e
  anche con la maschera a 0. Se prima manda tutto e poi legge, la macchina si blocca (MISURATO: 116 programmi su 116); se
  lascia lì solo le parole della fermata, anche (118 su 118).
- **Host reattivo** (gli ingressi di k + 1 dipendono dalle uscite di k, come in un banco di prova vero): la corsa non si
  blocca se **s + L ≤ VCPL + la prima scadenza degli ingressi**, con s il ciclo dell'ultimo `XSEND` delle uscite, contato
  dall'inizio del suo Vcycle. Il caricatore lo calcola dal programma (MISURATO: 96 programmi che la rispettano, nessuno si
  blocca, né con la pausa né a clock fermo; dei 22 che non la rispettano si bloccano tutti a clock fermo, 20 con la
  pausa). Se non vale, l'host fa corse da N = 1 (con il gruppo in più a caso) o usa un programma con V = 1. Per
  non rallentare serve di più: fra i due punti devono starci L e due scambi, l'uscita che va e l'ingresso che torna.
  Con V = 2 e una maschera diversa da 0 conta anche la fermata (qui sotto): s_f + L + due scambi < 2 · VCPL + la prima
  scadenza degli ingressi, con s_f il ciclo del suo `XSEND`. Una fermata calcolata tardi può costare fino a (VCPL + scambio) /
  VCPL: fino a 1,8 volte con i numeri di §9, cioè tutto il guadagno (il fatto è MISURATO sul modello, `gstack/11` B3). Il compilatore la
  mette presto.
- **Quando un'uscita è buona.** Una corsa che parte da j0 con V = 2 fa anche un pezzo del Vcycle j0 + N: le sue uscite,
  se arrivano, non si danno mai al banco. Con una maschera diversa da 0 c'è di più: le uscite di k possono partire prima
  che si sappia se k − 1 ha fermato il motore, e un banco di prova non torna indietro. Quindi l'host dà O(k) al banco
  solo quando:
  - k è il primo Vcycle della corsa, oppure
  - ha la parola della fermata di k − 1, e in AND con la maschera vale 0.

  Se non vale 0, O(k) non si dà a nessuno e non parte nessun gruppo **dopo quello di k**. Il gruppo di k invece **deve
  partire lo stesso**, anche se la parola arriva prima di O(k − 1): il periodo k, che chiude il Vcycle k − 1, lo aspetta.
  Quando O(k − 1) arriva, l'host lo calcola come sempre e lo manda. Il motore si ferma con j = k, e quel gruppo è già quello
  giusto per la corsa dopo.

  Non può bloccarsi: il gruppo di k non dipende dalla parola di k − 1, e quello di k + 1 serve solo se il motore va avanti.
  In quel caso la fermata di k − 1 è partita almeno X cicli prima della fine del periodo k (§5.4), e gli ingressi di k + 1
  servono dopo. Senza questa regola il banco vede un Vcycle che non c'è stato (MISURATO, `gstack/07b`: 28 fermate su 57).
  Con V = 1 non c'è niente da aspettare: O(k) parte solo se k − 1 non ha fermato il motore.
- **Gruppi già calcolati.** Con V = 1 e con V = 2, quando il motore si ferma l'host può avere già gruppi del Vcycle j e dei
  Vcycle dopo. Li tiene **tutti** e li rimanda uguali nella corsa dopo: al banco un gruppo si chiede una volta sola, perché
  chi genera gli stimoli può avere una memoria (numeri a caso, una coda). Fa eccezione un gruppo mandato con un valore
  qualunque (quello in più): il gruppo vero di quel Vcycle si calcola nella corsa dopo.
- **Alla fine di ogni corsa**, per la fermata o per N, l'host butta le uscite **e le parole della fermata** con numero
  ≥ j, anche quelle già arrivate: sono del Vcycle buttato. Una parola vecchia tenuta per buona fa vedere al banco un Vcycle
  buttato nella corsa dopo.

### 5.6 Fra una corsa e l'altra
- L'host avvia una corsa solo quando tutte le FPGA sono ferme **e** ha ricevuto tutte le uscite e le parole della fermata
  dei Vcycle fino a j − 1.
  Una FPGA ferma può avere ancora uscite buone in viaggio: con la corsa nuova avrebbero il numero vecchio.
- Il numero di corsa lo dà l'host e va sempre avanti, anche dopo un ripristino. **Caricamento e ripristino scrivono in
  ogni FPGA** il numero dell'ultima corsa dell'host (0 la prima volta): una FPGA non ancora partita lo confronta con
  quello dei lotti, e con un numero qualunque butterebbe quelli buoni.
- Il **caricamento** di un programma scrive istruzioni e tabelle, tutti i registri (0, tranne quelli di `init`), le
  cassette (S(0) nella copia 0), le memorie a 0 (poi le immagini, §6 punto 5), j = 0 e il numero di corsa. Prima l'host aspetta che il trasporto sia
  vuoto: per ogni lotto le copie partite sono tante quante quelle di cui è tornato il credito. Il conto lo legge in ogni
  FPGA (§6.1).
- Un lotto con il numero di una corsa vecchia si butta. Uno con il numero di una corsa più nuova di quella di chi riceve
  aspetta che la FPGA parta: chi è partito prima può averglielo già mandato. (Regola della FPGA ferma: §5.2.)
- Lo stesso ordine di §5.1 vale anche fra due corse: se no, un lotto vecchio coprirebbe quello nuovo.

## 6. Lettura e scrittura dello stato dall'host (N1)
Sostituisce il testo proposto in `fase3/CL-bozza.md` ("Testo proposto per l'ISA"), che con la doppia copia non basta.

1. A motore fermo l'host legge e scrive ogni registro fisico ({C, V}), ogni parola della memoria locale, della cassetta
   (le due copie), del programma e della tabella delle funzioni, il numero j e il numero di corsa. I conti
   del credito li legge soltanto. A motore non fermo un comando non ha effetto e la macchina lo segnala.
2. **Per nome:** S(j) sta nel posto singolo, o nel fisico b + (j mod 2) del posto doppio; O(j − 1) in
   b + ((j − 1) mod 2). L'altra copia non ha un valore che conta.
3. **Deposito** (scrivere un registro RTL o una parola di una memoria RTL):
   - registro: si scrivono il padrone, tutte le copie e tutti i posti di cassetta di quel registro nelle altre FPGA,
     sempre nella copia di j, con C = 0. Li elencano la mappa dei nomi e le voci dei lotti di stato (§8);
   - memoria: la voce i sta nelle parole base + i · `parole_per_voce` e seguenti, come in v2; se è divisa fra più core (`pezzi`), come in `ISA.md` §6;
   - **pezzo** di un registro impacchettato (come i contatori di A2, `fase3a/a2/impacchetta.py`): l'host legge il
     registro, cambia solo i suoi bit e lo riscrive;
   - **registri derivati:** il compilatore può tenere in un registro una lettura di memoria già fatta per il Vcycle dopo
     (`fase2/compilatore/anticipa.py`). Dopo un gruppo di depositi l'host li rifà **tutti**, nell'ordine del file: calcola
     l'indirizzo dai registri letti per nome, legge quella parola e la deposita (0 se l'indirizzo è fuori dalla memoria).
     Senza, il circuito riparte con il valore vecchio. Lo fa il programma dell'host: il core non cambia.
   - **quali memorie:** solo quelle in `loadable` (§8). Le altre si rifiutano: un valore calcolato dal loro contenuto potrebbe non essere
     in `derivati`, e nessuno se ne accorgerebbe. I registri si depositano come prima.
4. **Fotografia:** j, i registri RTL e le uscite O(j − 1) per nome, e le memorie. I temporanei non servono (provato
   riempiendoli di valori a caso prima di ripartire). Il **ripristino**, in quest'ordine: carica il programma con le sue
   costanti, scrive j e il numero di corsa in ogni FPGA, poi i registri (derivati compresi: hanno un nome anche loro), le
   uscite nella copia di j − 1 e le memorie. Prima j, perché decide la copia.
   La fotografia non ha quello che sta nell'host: la memoria del banco di prova, i gruppi di ingressi già calcolati e il
   valore degli ingressi fermi, che vanno riscritti (§5.5).
   Si rimette solo una fotografia intera: se manca un registro ci si ferma. Con le immagini (`isa` = 104) il ripristino vuole anche una
   fotografia vera dello stesso programma, non cambiata a mano. Un programma senza immagini non porta i dati per accorgersene: limite noto.
5. **Immagine** (il contenuto iniziale di una memoria, `ISA.md` §8.1): dopo il caricamento e prima del ciclo 0 l'host scrive le parole di
   `immagini`. Una data da fuori prende il posto di tutto il contenuto, vuole il nome in `loadable`, e poi rifà tutti i `derivati`.

## 7. Codifica
- `u` è il bit 0, tranne in `LLD` (bit 15: lì il bit 0 è di `#base`). In v2 quei bit valevano sempre 0.
- `XRCV`: codice 25, `rd` 58-48, `#posto` 47-37. Restano liberi i codici 26-29.
- `LUT` usa tutti i 64 bit: per questo non ha `u`.

## 8. File del programma
Come in v2, con questi cambi nel JSON:
- `isa` = 4; `voli`, `Rnd`, `Cp`, `X`, `Q`; per ogni core `Rd` e `cassetta` (posto, valore di S(0));
- `scambi` diventa `lotti` (l'host in `da` e `a` si scrive `"host"`): lista di {`tipo`, `da`, `a`, `scadenza` (solo stato e ingresso), `voci`}; l'indice nella lista
  è il numero del lotto. Una voce ha:
  - `casella`: chi la riempie (non per un ingresso);
  - `stato`, `ingresso` o `uscita`, secondo il tipo: [nome, parola], che cosa porta. La fermata non ce l'ha;
  - `posti`: lista di [core, posto] della cassetta dove va (solo stato e ingresso), per esempio [[0, 3], [5, 0]];
- `condizioni`: fino a 16 nomi; il nome i è il bit i della parola della fermata. L'host ci costruisce la maschera;
- le parole di un'uscita stanno nei lotti tutte, una volta ognuna, o nessuna: un'uscita senza lotto si legge solo a motore
  fermo (§6). Una parola di ingresso senza voci vuol dire che il circuito non la usa: non è un errore, ma il caricatore la
  dice all'host;
- `ingressi`: solo la larghezza. I posti di cassetta di un registro o di un ingresso si ricavano dalle voci dei lotti:
  stanno scritti una volta sola;
- `pacchi`: per ogni registro RTL messo dentro un altro, {`registro`, `bit`, `w`}: dov'è il suo bit più basso e quanto è
  largo. Due pezzi non si sovrappongono;
- `derivati`: lista di {`registro`, `memoria`, `nodi`, `indirizzo`}, in ordine di dipendenza: un indirizzo non legge un
  derivato che viene dopo, né sé stesso. `nodi` è il cono dell'indirizzo, che `anticipa.py` ha già in mano: una lista di
  [operazione FNX-IR, larghezza, argomenti, interi], in ordine. Un argomento, e `indirizzo`, è ["r", nome del registro],
  ["k", costante] o ["n", indice in `nodi`]. (Il modello usa le operazioni dell'ISA invece di quelle FNX-IR, perché i
  suoi circuiti di prova sono scritti così. **Da `isa` = 104 valgono solo le operazioni FNX-IR**, anche nel modello.);
- `loadable`: i nomi delle memorie che si possono riscrivere, da un deposito o con un'immagine. Chi scrive il programma garantisce che ogni valore calcolato
  prima della corsa dal loro contenuto è in `derivati`. Con `isa` = 4 può mancare, e allora non se ne può riscrivere nessuna. Una lista
  `derivati` vuota non basta: può voler dire solo che chi ha scritto il programma non la riempie;
- `isa` = 104: il programma ha delle immagini, con le chiavi di `ISA.md` §8.1.

**Posti in comune.** Due uscite possono stare nello stesso posto, e la copia di un registro largo può usare parole del suo
padrone: il compilatore di oggi fa tutte e due le cose. Un posto di stato non può essere anche di un altro registro né di
un'uscita.

**Esempio** (una prova lo carica e lo fa girare; `tabella` ha 32 voci, qui è accorciata):

```json
{"isa": 4, "voli": 1, "F": 1, "NX": 1, "NY": 1, "R": 2048, "Rn": 256, "Rnd": 0, "W": 16384, "P": 4096, "L": 14,
 "Cp": 256, "X": 900, "Q": 2, "vcpl": 2000,
 "core": [{"fpga": 0, "core": 0, "Rd": 0, "init": [[10, 5]], "cassetta": [], "tabella": [0]}],
 "registri": {"q": {"w": 16, "padrone": [[0, 0, 10]], "copie": []}},
 "uscite": {"o": {"w": 16, "parole": [[0, 0, 11]]}},
 "ingressi": {"i": {"w": 16}},
 "memorie": {"m": {"fpga": 0, "core": 0, "base": 0, "w": 32, "parole_per_voce": 2, "profondita": 8}},
 "pacchi": {"q_basso": {"registro": "q", "bit": 0, "w": 1}},
 "derivati": [], "condizioni": [],
 "lotti": [{"tipo": "ingresso", "da": "host", "a": 0, "scadenza": 0, "voci": [{"ingresso": ["i", 0], "posti": [[0, 0]]}]},
           {"tipo": "uscita", "da": 0, "a": "host", "voci": [{"casella": 0, "uscita": ["o", 0]}]}]}
```

Un posto è [FPGA, core, registro]. `copie` è una lista di copie, ognuna con tutte le parole. `registri`, `uscite`,
`ingressi`, `memorie` e `pacchi` hanno per chiave il nome. Come in v2, ogni core ha anche `inizio` e `lunghezza`, e il
documento `bin_sha256`.

Un file v2 non gira come v4: ingressi e scambi vanno ricompilati. Le parole delle istruzioni invece sono le stesse.

## 9. Conti
Numeri del Rocket a 64 core a k 96, 250 MHz, 8 FPGA, dopo A2 (`fase3a/a2/RISULTATI-A2.md` sez. 2: VCPL 4.450-5.040
MISURATO, 4.610-5.144 con le `XRCV`; t_x 3,56-7,51 µs STIMATO). Programma `docs/rtl-fpga/core-v4/conti-d4/conti_d4.py`, rifatto in awk: stesse righe. Tutto quello che segue è STIMATO, tranne dove è scritto.

- **Quanto vale X:** trasporto 890-1.878 cicli, più lo scambio dentro la macchina 896-1.802 (MISURATO sull'RTL v4 con tre
  programmi del Rocket a 96 core per FPGA e i loro core di arrivo veri, `XSEND` dove li mette il compilatore o tutti entro il 40 % del calcolo; `docs/rtl-fpga/core-v4/conti-d4/scambio_vero.txt`: più i valori partono presto, più fanno fila), più 17 della decisione e dell'agenda:
  **1.803-3.697 cicli**. Il conto prudente del caricatore dà **2.275-4.144**: con quello non ci sono pause dopo il primo periodo di una corsa, con il primo ce ne può essere qualcuna. La somma è prudente: le
  righe da 64 B passano sia nel trasporto sia nella macchina, quindi fino a 262-402 cicli sono contati due volte.
- **Guadagno massimo sulla v2 che scambia in coda al calcolo: da 1,33 a 1,66 volte** (1,28-1,58 senza contare due volte le righe), se lo scambio si
  nasconde tutto e VCPL cresce solo delle `XRCV` (da 31,9-38,2 a 48,6-54,2 kHz). **Gran parte non viene dalla v4:** anche la v2 può mandare i valori
  durante il calcolo e consegnarli a motore fermo. Contro quella, a pari compilatore, la v4 vale 0,97-1,07 volte con scadenze a 0 e 1,05-1,36 con
  scadenze al 20-40 % del calcolo (STIMATO, `docs/rtl-fpga/core-v4/conti-d4/risultato.txt`). Con i calendari completi del 23/12 è 1,06-1,09 (v4 MISURATA a parte il trasporto, l'altra STIMATA, `docs/rtl-fpga/core-v4/CONFRONTO-D4.md` §3).
- **Costo delle `XRCV`: VCPL cresce dell'1,7-3,6 %** (MISURATO, Rocket a 64 core con A2, sei programmi, `docs/rtl-fpga/core-v4/conti-d4/xrcv.txt`; nei calendari completi con la divisione nuova da −0,9 a +7,0 %, `docs/rtl-fpga/quota-scambio/RISULTATI.md` §1), se il compilatore divide i valori:
  **di uno stesso lotto un core ne riceve al più 16**, gli altri entrano da un altro core e arrivano con un `SEND`. Senza dividerli il core più carico ne ha 548, più dei 256 posti, VCPL
  cresce del 6,9 % e lo scambio con i valori mandati entro il 40 % del calcolo sale da 1.485 a 1.841 cicli (un programma), perché un core prende un valore per ciclo. I registri della rete vivi insieme arrivano a 384 in
  qualche core: il compilatore manda quei `SEND` più tardi, o il banco della rete diventa da 512 (Rn è un parametro; 0 BRAM e 536 LUT in più per core, `n4-memoria/BANCO-DIVISO.md`; il core costruito oggi ha 256 fisso).
- **Un Vcycle alla volta con V = 2:** almeno da 1,20 a 1,51 volte il tempo della v2, senza contare i viaggi con l'host.
  Un banco di prova che interviene a ogni ciclo va servito con un programma reattivo (§5.5) o con V = 1.
- **V = 1 con i lotti:** con scadenze a 0 nasconde tutto lo scambio se le operazioni che servono ad altre FPGA finiscono nel primo 21-55 % del
  calcolo (VCPL; 12-46 % con l'X del caricatore); nel resto si fanno quelle locali. Una scadenza più tardi sposta il limite della stessa quantità (§5.4).
  In che punto finiscono davvero è misurato sul Rocket a 64 core (`docs/rtl-fpga/quota-scambio/RISULTATI.md` §2), su lr10 no; quando servono i valori ricevuti lì non ha un numero. È la voce B della catena del piano, usa le stesse regole e chiede meno al
  compilatore. **Consiglio di cominciare da lì** e passare a V = 2 se non basta. Nemmeno V = 2 scende sotto L + X più il calcolo
  fra un valore ricevuto e quello mandato che ne dipende (§5.4): V = 2 toglie l'obbligo di mandare presto, non lo scambio.

## 10. Quanto costa passare alla v4 (per la decisione D4)
**Superato in parte:** il core della prima tabella (V = 1) è fatto; cosa manca oggi e la raccomandazione aggiornata sono in
`docs/rtl-fpga/core-v4/CONFRONTO-D4.md`.

Giorni da senior, STIMATI. Il core v2 era stimato 17 g in tutto (`fase3/PROGETTO-fase3.md` §3).

| Core e macchina | g | Motivo | Piano B |
| --- | --- | --- | --- |
| Periodi attaccati: la coda del programma riparte da capo senza buchi | 1 | oggi fra due Vcycle ci sono 4 cicli di preparazione | una pausa di hmax a ogni periodo: 18 cicli su un toro 12 × 8, lo 0,4 % |
| Zone doppie: un confronto e uno XOR su ogni indirizzo di registro | 0,5 | si decide all'emissione, prima del banco | zone di misura fissa, senza confronto con Rd |
| Bit `u`, contatore N, fermata (due parole), scolo, numero di corsa | 1 | tutto nel controllo della macchina | la fermata la controlla l'host, con corse corte |
| Scadenze e pausa | 1,5 | tabella dei lotti per FPGA; il segnale deve arrivare a tutti i core nello stesso ciclo | fermare il clock (come Manticore) |
| Cassetta e `XRCV` | 1 | memoria piccola a due porte (mezza BRAM per core), una via in più verso il banco | cassetta in LUTRAM |
| Lotti: due raccolte degli `XSEND` per lotto, una coda per mittente, ritorno del credito, consegna alle cassette | 3 | la parte nuova più grossa; il DMA non è qui, è già nell'integrazione con la shell | un lotto solo per coppia di FPGA |
| Porta N1 con cassetta e j | 0,5 | la porta c'è già | — |
| Banco Verilator: RTL contro modello v4, generatore a caso, guasti | 3 | come P4 e P7 della fase 3 (4 g), si riusa il banco | confronto con il modello Python di qui, più lento |
| gstack e revisore | 1,5 | | — |
| **Totale core** | **13** | 0 € | |

| Runtime host (fase 4) | g | Motivo |
| --- | --- | --- |
| Ingressi e uscite a lotti, con numero di Vcycle e di corsa | 1,5 | due code nella memoria dell'host |
| Corsa, fermata e ripartenza su 8 FPGA | 1 | sostituisce il "corri da solo" parte 1 e parte 2 del piano (12-20 h) |
| N1 per nome, deposito con pezzi e derivati, fotografia e ripristino (N2, G3) | 1,5 | §6; mezzo giorno è il calcolo degli indirizzi dei derivati |
| Prove sul modello, gstack e revisore | 2 | |
| **Totale runtime** | **6** | 0 €; una parte è già nei 10,5 g del runtime v2: quanta non l'ho stimata |

**L'altro numero di D4, le sintesi in più:** 9,97 € l'una a 11 h, 14,50 € a 16 h; rifarle tutte e 30 costa 299 € (435 €
a 16 h) e altri 14 g del piano.

**Raccomandazione (decide Mirco prima delle sintesi):** non fare tutte e 30 le sintesi sul core v2. Le prime poche
servono comunque, perché ALU, banco dei registri e rete sono gli stessi nella v4; le altre si fanno sul core v4. Il
motivo: 13 g di lavoro gratis contro 299 € e 14 g.

## 11. Cosa si chiude dei punti che il piano lasciava alla v4

| Punto aperto | Risposta |
| --- | --- |
| "La fermata arriva al ciclo k+1, il runtime deve tornare al ciclo k" (`PIANO-v4.md` r. 409) | non serve tornare indietro: il motore si ferma con lo stato giusto (§2.5, §2.6), e il banco non vede il Vcycle buttato (§5.5) |
| Regola N1 da riscrivere (`CONTROLLO.md` §N1) | §6 |
| Fotografia G3 da rifare sulla doppia copia (`PIANO-v4.md` r. 585) | per nome, senza temporanei (§6.4); costo dentro N1 del runtime |
| Costo del core e del runtime (`PIANO-v4.md` r. 296-297) | §10 |
| Regola degli ingressi fermi, `isa` = 3 (`PIANO-v4.md` r. 406) | compresa (§5.5) |

## 12. Scelte (decise da Claude, da rivedere)
1. **Cassetta e `XRCV` invece di scrivere nei registri.** Una scrittura che arriva quando vuole si scontrerebbe con i
   `SEND` sulla porta della rete. Costo: 1,7-3,6 % di VCPL (§9).
2. **Bit che alterna invece di due programmi** (uno pari, uno dispari): il programma non raddoppia. Anche Lotus tiene
   due versioni, per i cicli pari e dispari (RIPORTATO,
   [ISCA 2026](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf)).
3. **Zone doppie, non tutti i registri doppi:** costanti e stato che vive meno di un periodo restano singoli.
4. **Il Vcycle a metà si butta e si rifà**, invece di finirlo: così la fermata è esatta e basta un bit per istruzione.
   Costo: `LST` e scritture singole solo nell'ultimo stadio, un vincolo in più per il compilatore.
5. **Pausa dell'emissione invece del clock fermo:** meno rischio sul clock. Il clock fermo resta il piano B.
6. **Al più due Vcycle in volo:** con tre servirebbero tre copie.

## 13. Cosa resta aperto, e come si chiude

| Aperto | Si chiude con |
| --- | --- |
| Quanti registri e posti di cassetta servono su un chip vero | il conto nel compilatore, prima dello schedule modulare |
| Se VCPL cresce con i vincoli di §2.5 | lo schedule modulare sul Rocket a 64 core, con e senza il vincolo |
| Quante parole di una riga da 64 B può prendere un core insieme | **chiuso:** una per passo; l'ordine dei passi lo sceglie il caricatore (`docs/rtl-fpga/core-v4/PROGETTO-core-v4.md` §2.4) |
| Se la pausa arriva a 96 core nello stesso ciclo | la sintesi |

## 14. Revisione
**Esito: PULITO.** Nove giri. Nell'ultimo le due skill e il revisore esterno danno 0 critici, 0 alti, 0 medi e 4 bassi. I 4 bassi
sono corretti; le correzioni sono provate con `prove_v4.py` e `guasti_v4.py` interi e non le ha rilette un revisore (regola del
22/12: con soli bassi si chiude così). La revisione 4.1 (solo numeri e testo) è rivista insieme a
`docs/rtl-fpga/core-v4/CONFRONTO-D4-stime.md`: giri e voti sono là, §7.

Un giro = skill gstack 1.113.1.0 `plan-eng-review` sul contratto, skill `review` completa (`--all-specialists`) su modello e
prove, e un revisore esterno: un'altra istanza di Claude (Codex non è installato), nuova a ogni giro, che riceve solo i file e
la domanda. Rapporti in `gstack/`. Voti: critici / alti / medi / bassi, solo rilievi con la prova.

| Giro | `plan-eng-review` | `review` codice | Revisore esterno | Dopo |
| --- | --- | --- | --- | --- |
| 1 | 0 / 4 / 5 / 5 | 0 / 2 / 4 / 4 | 0 / 4 / 6 / 4 | corretto |
| 2 | 0 / 2 / 1 / 4 | 0 / 1 / 5 / 6 | 0 / 1 / 3 / 1 | corretto |
| 3 | 0 / 0 / 2 / 3 PULITO | 0 / 0 / 5 / 4 PULITO | 0 / 1 / 2 / 2 | corretto |
| 4 | 0 / 0 / 1 / 3 PULITO | 0 / 0 / 2 / 3 PULITO | 0 / 1 / 1 / 3 | corretto |
| 5 | 0 / 0 / 2 / 1 PULITO | 0 / 0 / 2 / 3 PULITO | **0 / 1 / 2 / 1 NON PULITO** | corretto (10 punti distinti) |
| 6 | 0 / 0 / 1 / 4 PULITO | 0 / 0 / 1 / 2 PULITO | 0 / 0 / 0 / 1 PULITO | corretto; il medio è lo stesso nelle due skill |
| 7 | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 1 / 1 PULITO | 0 / 0 / 1 / 0 PULITO | corretto |
| 8 | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 1 / 1 PULITO | 0 / 0 / 0 / 1 PULITO | corretto |
| 9 | 0 / 0 / 0 / 1 PULITO | 0 / 0 / 0 / 2 PULITO | 0 / 0 / 0 / 1 PULITO | corretto, chiuso |

**Tempo:** stima del piano 2,5 giorni; vero circa 5 ore e mezza (22/12, dalle 07:00 alle 12:30 UTC). È molto sotto la stima, quindi
vale la regola del codice "da junior": si rivede da capo. È quello che è stato fatto: a ogni giro le due skill e il revisore
esterno hanno riletto tutto il contratto e tutto il codice, non solo le correzioni, e nei giri 7, 8 e 9 i revisori hanno
scritto interpreti loro, che danno gli stessi risultati del modello (tranne il buco della `LUT` dichiarato in cima).

## 15. Cambi
| Revisione | Quando | Cosa |
| --- | --- | --- |
| 4 | 22/12/2026 | prima versione, nove giri di revisione (§14) |
| 4.1 | 22/12/2026 | **solo numeri e testo, nessuna regola**: X comprende lo scambio dentro la macchina, misurato sul core v4 (§1, §9); guadagno, quota del periodo e costo di una fermata tardi rifatti con quel numero (§5.5, §9); costo delle `XRCV` misurato, 1,7-3,6 % invece di 0,6 %, con la regola di dividere i valori fra i core (§9, §12); lo scambio dentro la macchina è quello con i core di arrivo veri, non i 381-788 cicli di `scambio-a2.txt`, che li mette a caso (§9); rimando al confronto D4 (§10). Il campo `isa` resta 4 e i programmi già scritti valgono uguale. Chiuso un punto di §13. Chi lo usa: `lab/rtl-fpga/isa-v4/` e `lab/rtl-fpga/core-v4/`, dove nessun programma cambia comportamento; `conti_v4.py` in `lab/rtl-fpga/isa-v4/` conta ancora solo il trasporto e la media delle `XRCV`, quindi per §9 non vale più (anche dove il suo `LEGGIMI.md` dice "i conti di §9"). Avviso: nessun altro lavoro usa questo contratto oggi (lo dice il coordinatore, 22/12); il cambio gli arriva con la consegna |
| 4.2 | 23/12/2026 | **solo testo, nessuna regola** (§9): dove finiscono gli invii è misurato sul Rocket a 64 core; aggiunto il guadagno sulla v2 che manda durante il calcolo con i calendari completi; il confronto con i numeri stimati si chiama ora `CONFRONTO-D4-stime.md`. Il campo `isa` resta 4 |
| 4.3 | 24/12/2026 | **memorie riempite da file** (§6 punti 3, 4 e 5, §8): campo `loadable`, senza il quale una memoria non si può depositare; `isa` = 104 per i programmi con immagini; il ripristino vuole tutti i registri. Un programma senza immagini resta `isa` = 4 e gira come prima; per depositare in una memoria va riscritto con `loadable` |
