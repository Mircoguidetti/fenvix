# Contratto ISA del motore, versione 4: due Vcycle in volo (22/12/2026)

Stato: **proposta scritta e provata su un modello, non ancora adottata**. Il core, il modello C++ e il compilatore di
oggi seguono la versione 2 (`contratti/ISA.md`), che resta valida e non è stata toccata. Lavoro del piano:
`PIANO-v4.md` r. 302 (ISA v4) e decisione D4 (r. 759: core subito, v4 scritta in parallelo).

- Parte dalla versione 2: tutto quello che qui non è scritto resta com'è là (semantica delle istruzioni, rete, forma
  dei valori, banco diviso).
- Tabella delle istruzioni: `isa-v4.csv`, qui accanto (stesso formato di `contratti/isa.csv`).
- Modello di riferimento, compilatore di prova, prove e guasti: `lab/rtl-fpga/isa-v4/`.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (MISURATO, 22/12, `lab/rtl-fpga/isa-v4/`, uscite in `risultati/`):**
  - 810 programmi a caso (373 con un Vcycle in volo, 437 con due; da 1 a 3 FPGA, tori fino a 4 × 3), 17.386
    Vcycle: registri, copie, cassette, memorie e uscite uguali a un interprete RTL scritto a parte, a ogni fermata, con
    ritardi dello scambio e pause a caso. Tutti i 437 programmi con due Vcycle hanno istruzioni nei due stadi;
  - 38 guasti messi apposta (uno per regola), 38 presi; 59 programmi sbagliati fatti a mano, tutti rifiutati con
    l'errore giusto; tolto uno alla volta ognuno dei 51 controlli del modello, 47 fanno fallire una prova (gli altri 4
    scattano solo se è rotto il modello stesso);
  - la durata minima di una pausa (§5.3) è quella giusta: con un ciclo in meno due messaggi si scontrano;
  - la codifica: ogni parola della v2 ha gli stessi bit in v4, con `u` = 0; le operazioni danno gli stessi valori del
    modello v2 della fase 3.
- **NON verificato:**
  - su chip veri: i circuiti di prova sono piccoli (parole da 16 bit, 5-26 operazioni). Serve il compilatore vero
    (righe dopo del piano: schedule modulare 5 g, doppia copia 2 g, scambi 4 g);
  - quanto si guadagna davvero: i numeri di §9 sono un limite alto STIMATO;
  - quanti registri in più servono con due Vcycle in volo, e se 256 registri della rete bastano ancora;
  - il circuito: niente RTL, niente sintesi. I costi di §10 sono STIMATI.
- Il compilatore di prova non sa fare 50 programmi su 860: due registri singoli che si scambiano il valore nello
  stesso Vcycle chiedono un temporaneo che lui non mette. È un limite suo, non del contratto.

## 1. Macchina: cosa si aggiunge alla v2

| Nome | Cosa | Valore proposto |
| --- | --- | --- |
| V (`voli`) | Vcycle in volo nello stesso momento: 1 o 2 | lo sceglie il programma |
| Rd | registri della **zona doppia** della pipeline, per core: 0 ... Rd − 1 | multiplo di 32 (il modello accetta ogni numero pari) |
| Rnd | registri della zona doppia della rete, uguale per tutti: R − Rn ... R − Rn + Rnd − 1 | multiplo di 32 |
| Cp | posti della **cassetta** di ogni core; ogni posto ha due copie da 16 bit | 256 (STIMATO, §9), tetto 2.048 |
| X | cicli che il compilatore conta per uno scambio | t_x misurato × clock |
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
  - `LUT` può stare in tutti e due, ma non ha un bit libero per dirlo: per le regole qui sotto conta come stadio 0;
  - `NOP` non fa niente.
- Gli effetti di un'istruzione dell'ultimo stadio (di ogni istruzione, se V = 1) devono arrivare entro la fine del
  periodo, come in v2: t + L ≤ VCPL, o t + L + h + 1 ≤ VCPL per un `SEND`.
- Gli effetti dello stadio 0 con V = 2 possono arrivare nel periodo dopo. Le regole strette della v2 (letture con una
  scrittura in volo, due effetti sullo stesso registro, `LLD` con una `LST` in volo, scontri sulla rete) valgono sul
  tempo logico anche a cavallo di due periodi.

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
- Un posto **doppio** ha nella mappa un nome pari b. S(k) e O(k) stanno nel registro fisico b + (k mod 2).
- Quindi chi scrive un posto doppio usa questo nome:

  | | stadio 0 | ultimo stadio, V = 2 |
  | --- | --- | --- |
  | stato, S(k+1) scritto dal Vcycle k | b + 1 | b |
  | uscita, O(k) scritta dal Vcycle k | b | b + 1 |

  Con V = 1 vale la colonna "stadio 0".

### 2.5 Cosa si può buttare
Con V = 2, quando il motore si ferma, un Vcycle è a metà: ha fatto lo stadio 0 e basta. Il motore lo **butta** e lo
rifarà da capo. Per poterlo fare:
- lo stadio 0 non scrive mai un posto singolo, né la copia di un posto doppio che serve ancora, né la memoria (`LST`
  sta nell'ultimo stadio);
- un valore che passa da un Vcycle al successivo passa solo da un posto di architettura, dalla memoria o dalla cassetta;
- una **costante** (un registro con un valore iniziale che non è un posto di architettura) non si scrive mai.

A motore fermo tutti gli altri registri non hanno un valore che conta.

### 2.6 La corsa
L'host non avvia più un Vcycle alla volta: avvia una **corsa** di N Vcycle, N ≥ 1.
1. Nel primo periodo di una corsa, con V = 2, le istruzioni dell'ultimo stadio (`u` = 1 e `LST`) non fanno niente:
   lavorerebbero per un Vcycle che è già finito.
2. Alla fine di ogni periodo si chiude un Vcycle: j con V = 1, j − 1 con V = 2 (non nel primo periodo).
3. La corsa finisce quando ha chiuso N Vcycle, o prima se scatta la **fermata**: una parola di 16 condizioni,
   calcolata dal programma a ogni Vcycle, messa in AND con una maschera che l'host sceglie a ogni corsa. Se il
   risultato non è 0, la corsa finisce con quel Vcycle. Per "un segnale cambia" il compilatore mette nella condizione il
   confronto con il valore del Vcycle prima.
4. Il motore è **fermo** quando in tutte le FPGA non c'è più niente in volo e, con V = 1, sono arrivati tutti i lotti di
   stato dell'ultimo Vcycle.
5. Da fermo il numero j è quello del prossimo Vcycle, uguale in tutte le FPGA. Lo stato è esattamente S(j) e O(j − 1):
   **la fermata arriva al ciclo giusto, non a quello dopo**.

Costo: una corsa di N Vcycle dura N + V − 1 periodi. Con V = 2 un solo Vcycle costa due periodi.

## 3. Istruzioni
Una sola istruzione nuova. Tutte le altre sono quelle della v2 con in più il bit `u`.

| Istruzione | Effetto |
| --- | --- |
| `XRCV rd, #posto` | V[rd] = la copia (j mod 2) del posto della cassetta, C[rd] = 0, al ciclo t + L. Il lotto che riempie quel posto dev'essere già arrivato (§5.2) |
| `XSEND #slot, a` | come in v2, ma la casella vale per il Vcycle dell'istruzione, e il suo lotto parte appena è completo. Ogni casella si scrive una volta per Vcycle |

## 4. Rete dentro la FPGA
Come in v2. Due messaggi non devono scontrarsi nemmeno se partono in due periodi diversi: i cicli dei collegamenti e
degli arrivi si contano modulo VCPL.

## 5. Consegne: i lotti

### 5.1 Il lotto
Un **lotto** è un gruppo di parole che viaggia insieme. Prende il posto dello scambio in un blocco solo a fine Vcycle.
Più lotti piccoli fra le stesse due FPGA fanno partire prima i valori pronti prima.

| Tipo | Da | A | Il lotto del Vcycle k porta |
| --- | --- | --- | --- |
| `stato` | FPGA | un'altra FPGA | S(k+1), va nella copia (k + 1) mod 2 |
| `ingresso` | host | FPGA | gli ingressi di k, vanno nella copia k mod 2 |
| `uscita` | FPGA | host | O(k) |
| `fermata` | FPGA | ogni FPGA, anche la sua | la parola della fermata di k |

- Il lotto parte quando tutte le sue caselle sono state scritte per quel Vcycle.
- Ogni lotto porta il numero del Vcycle e il numero della corsa. I lotti con lo stesso indice arrivano nell'ordine in cui
  sono partiti.
- Il contratto non dice chi sposta i dati: le FPGA da sole attraverso la memoria dell'host (il modo PCIM della fase 3a) o
  l'host. Le regole sono le stesse.

### 5.2 Apertura e scadenza
- **Apertura:** un lotto entra solo quando la copia che riempie non serve più. Uno `stato` di k entra quando chi riceve è
  almeno al periodo k; un `ingresso` di k dal periodo k − 1; una `fermata` di k dal periodo k + V − 2. Prima di allora
  aspetta nel trasporto.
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

Vale anche fermare tutto il clock dei core, come fa Manticore (RIPORTATO, [arXiv 2301.09413](https://arxiv.org/abs/2301.09413)):
lì la pausa può durare anche un ciclo. Un buco fra due periodi (per esempio i 4 cicli di preparazione del core di oggi)
è una pausa e segue la stessa regola: o non c'è, o dura almeno hmax.

### 5.4 Perché non si blocca
Il compilatore conta lo scambio lungo X ≥ 1 cicli. Con s il ciclo di emissione dell'ultimo `XSEND` del lotto, contato
dall'inizio del suo Vcycle:
- lotto di stato: s + L + X ≤ VCPL + scadenza;
- lotto di fermata: s + L + X ≤ V · VCPL.

Se lo scambio vero è più lento di X, il motore va solo più piano. Non può bloccarsi: la FPGA più indietro nel tempo
logico aspetta lotti partiti, sul tempo logico, prima del punto in cui è lei; le altre sono più avanti, quindi li hanno
già mandati. Se il trasporto ha già Q lotti uguali non ancora entrati, chi manda va in pausa prima del prossimo `XSEND`
di quel lotto. Anche questo non blocca: chi manda è più avanti di chi riceve.

### 5.5 L'host
- **Ingressi a flusso:** l'host manda un gruppo per Vcycle. Con V = 2 manda un gruppo in più, quello del Vcycle che si
  butta: può avere qualunque valore che stia nella larghezza. Alla corsa dopo manda quello vero.
- **Ingressi fermi:** prima della corsa l'host scrive lo stesso valore nelle due copie e il motore non aspetta
  ingressi. È la regola del "corri da solo" che il piano teneva per la versione 3: se si adotta la v4, la v3 non serve
  come versione a sé.
- **Host reattivo** (gli ingressi di k + 1 dipendono dalle uscite di k, come in un banco di prova vero): va solo se
  l'ultimo `XSEND` delle uscite, più L + X, viene entro VCPL + la prima scadenza degli ingressi. Il caricatore lo
  calcola dal programma. Se non vale, la corsa si bloccherebbe: l'host fa corse da N = 1 (con il gruppo in più a caso) o
  usa un programma con V = 1.
- L'host butta le uscite con numero ≥ j dopo la fermata: sono del Vcycle buttato.

### 5.6 Fra una corsa e l'altra
Un lotto con il numero di una corsa vecchia si butta. L'host avvia una corsa solo quando tutte le FPGA sono ferme. Due
lotti con lo stesso indice non si sorpassano mai, nemmeno fra due corse: se no, quello vecchio coprirebbe quello nuovo.

## 6. Lettura e scrittura dello stato dall'host (N1)
Sostituisce il testo proposto in `fase3/CL-bozza.md` ("Testo proposto per l'ISA"), che con la doppia copia non basta.

1. A motore fermo l'host legge e scrive ogni registro fisico ({C, V}), ogni parola della memoria locale, della cassetta
   (le due copie), del programma e della tabella delle funzioni, e il numero j. A motore non fermo un comando non ha
   effetto e la macchina lo segnala.
2. **Per nome:** S(j) sta nel posto singolo, o nel fisico b + (j mod 2) del posto doppio; O(j − 1) in
   b + ((j − 1) mod 2). L'altra copia non ha un valore che conta.
3. **Deposito** (scrivere un registro RTL): si scrivono il padrone, tutte le copie e tutti i posti di cassetta di quel
   registro nelle altre FPGA, sempre nella copia di j, con C = 0. La mappa dei nomi li elenca tutti.
4. **Fotografia:** j, i registri RTL per nome e le memorie. I temporanei non servono (provato riempiendoli di valori a
   caso prima di ripartire). Il ripristino carica il programma con le sue costanti, poi fa un deposito per ogni registro
   e scrive le memorie.

## 7. Codifica
- `u` è il bit 0, tranne in `LLD` (bit 15: lì il bit 0 è di `#base`). In v2 quei bit valevano sempre 0.
- `XRCV`: codice 25, `rd` 58-48, `#posto` 47-37. Restano liberi i codici 26-29.
- `LUT` usa tutti i 64 bit: per questo non ha `u`.

## 8. File del programma
Come in v2, con questi cambi nel JSON:
- `isa` = 4; `voli`, `Rnd`, `Cp`, `X`, `Q`; per ogni core `Rd` e `cassetta` (posto, valore di S(0));
- `scambi` diventa `lotti`: lista di {`tipo`, `da`, `a`, `scadenza` (solo stato e ingresso), `voci`}, l'indice nella lista
  è il numero del lotto. Una voce ha la `casella` che la riempie (per un ingresso, nome e parola), i `posti` (core,
  posto) dove va, e per un'uscita nome e parola;
- `ingressi`: solo la larghezza, i posti stanno nei lotti; `registri`: in più `cassette`, l'elenco dei posti di cassetta
  che tengono quel registro.

Un file v2 non gira come v4: ingressi e scambi vanno ricompilati. Le parole delle istruzioni invece sono le stesse.

## 9. Conti
Numeri del Rocket a 64 core a k 96, 250 MHz, 8 FPGA, dopo A2 (`fase3a/a2/RISULTATI-A2.md` sez. 2: VCPL 4.450-5.040
MISURATO, t_x 3,56-7,51 µs STIMATO). Programma `lab/rtl-fpga/isa-v4/conti_v4.py`, rifatto in awk: stesse righe. Tutto
quello che segue è STIMATO; per lr10 non c'è ancora un numero.

- **Guadagno massimo: da 1,18 a 1,42 volte**, se lo scambio si nasconde tutto e VCPL non cresce (da 36,1-46,8 a
  49,6-56,2 kHz). È un limite alto: dipende dal compilatore, che non c'è ancora.
- **Costo delle `XRCV`:** almeno 29 per core per Vcycle, lo 0,6 % del periodo. Un valore che serve a più core può
  entrare in uno solo e girare con i `SEND`: per questo 256 posti di cassetta sembrano larghi. Da contare sul programma
  vero.
- **Un Vcycle alla volta con V = 2:** da 1,41 a 1,70 volte il tempo della v2. Un banco di prova che interviene a ogni
  ciclo va servito con un programma reattivo (§5.5) o con V = 1.
- **V = 1 con i lotti:** nasconde lo scambio se le operazioni che servono ad altre FPGA finiscono nel primo 57-82 % del
  periodo; nel resto si fanno quelle locali. È la voce B della catena del piano, usa le stesse regole e chiede meno al
  compilatore. **Consiglio di cominciare da lì** e passare a V = 2 se non basta.

## 10. Quanto costa passare alla v4 (per la decisione D4)
Giorni da senior, STIMATI. Il core v2 era stimato 17 g in tutto (`fase3/PROGETTO-fase3.md` §3).

| Core e macchina | g | Motivo | Piano B |
| --- | --- | --- | --- |
| Periodi attaccati: la coda del programma riparte da capo senza buchi | 1 | oggi fra due Vcycle ci sono 4 cicli di preparazione | una pausa di hmax a ogni periodo: 18 cicli su un toro 12 × 8, lo 0,4 % |
| Zone doppie: un confronto e uno XOR su ogni indirizzo di registro | 0,5 | si decide all'emissione, prima del banco | zone di misura fissa, senza confronto con Rd |
| Bit `u`, contatore N, fermata, scolo, numero di corsa | 1 | tutto nel controllo della macchina | la fermata la controlla l'host, con corse corte |
| Scadenze e pausa | 1,5 | tabella dei lotti per FPGA; il segnale deve arrivare a tutti i core nello stesso ciclo | fermare il clock (come Manticore) |
| Cassetta e `XRCV` | 1 | memoria piccola a due porte (mezza BRAM per core), una via in più verso il banco | cassetta in LUTRAM |
| Lotti: raccolta degli `XSEND`, consegna alle cassette | 2,5 | la parte nuova più grossa; il DMA non è qui, è già nell'integrazione con la shell | un lotto solo per coppia di FPGA |
| Porta N1 con cassetta e j | 0,5 | la porta c'è già | — |
| Banco Verilator: RTL contro modello v4, generatore a caso, guasti | 3 | come P4 e P7 della fase 3 (4 g), si riusa il banco | confronto con il modello Python di qui, più lento |
| gstack e revisore | 1,5 | | — |
| **Totale core** | **12,5** | 0 € | |

| Runtime host (fase 4) | g | Motivo |
| --- | --- | --- |
| Ingressi e uscite a lotti, con numero di Vcycle e di corsa | 1,5 | due code nella memoria dell'host |
| Corsa, fermata e ripartenza su 8 FPGA | 1 | sostituisce il "corri da solo" parte 1 e parte 2 del piano (12-20 h) |
| N1 per nome, deposito, fotografia e ripristino (N2, G3) | 1 | §6 |
| Prove sul modello, gstack e revisore | 2 | |
| **Totale runtime** | **5,5** | 0 €; una parte è già nei 10,5 g del runtime v2: quanta non l'ho stimata |

**L'altro numero di D4, le sintesi in più:** 9,97 € l'una a 11 h, 14,50 € a 16 h; rifarle tutte e 30 costa 299 € (435 €
a 16 h) e altri 14 g del piano.

**Raccomandazione (decide Mirco prima delle sintesi):** non fare tutte e 30 le sintesi sul core v2. Le prime poche
servono comunque, perché ALU, banco dei registri e rete sono gli stessi nella v4; le altre si fanno sul core v4. Il
motivo: 12,5 g di lavoro gratis contro 299 € e 14 g.

## 11. Cosa si chiude dei punti che il piano lasciava alla v4

| Punto aperto | Risposta |
| --- | --- |
| "La fermata arriva al ciclo k+1, il runtime deve tornare al ciclo k" (`PIANO-v4.md` r. 409) | non serve tornare indietro: il motore si ferma con lo stato giusto (§2.5, §2.6) |
| Regola N1 da riscrivere (`CONTROLLO.md` §N1) | §6 |
| Fotografia G3 da rifare sulla doppia copia (`PIANO-v4.md` r. 585) | per nome, senza temporanei (§6.4); costo dentro N1 del runtime |
| Costo del core e del runtime (`PIANO-v4.md` r. 296-297) | §10 |
| Regola degli ingressi fermi, `isa` = 3 (`PIANO-v4.md` r. 406) | compresa (§5.5) |

## 12. Scelte (decise da Claude, da rivedere)
1. **Cassetta e `XRCV` invece di scrivere nei registri.** Una scrittura che arriva quando vuole si scontrerebbe con i
   `SEND` sulla porta della rete. Costo: lo 0,6 % di istruzioni.
2. **Bit che alterna invece di due programmi** (uno pari, uno dispari): il programma non raddoppia. Anche Lotus tiene due
   versioni, per i cicli pari e dispari (RIPORTATO, [ISCA 2026](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf)).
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
| Quante parole di una riga da 64 B può prendere un core insieme | il disegno della consegna, prima dell'RTL: se è una sola, il compilatore ordina le parole nel lotto |
| Se la pausa arriva a 96 core nello stesso ciclo | la sintesi |

## 14. Revisione
