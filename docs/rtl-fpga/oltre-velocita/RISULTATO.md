# Due idee oltre la velocità: "chi ha rotto il test" e "saltare l'avvio" (22/12/2026)

Richiesta di Mirco (22/12, 13:57 e 13:59 UTC): c'è qualcosa da offrire oltre alla velocità? Controllo delle due idee del
coordinatore. Solo ricerca e conti, 0 €. Nessun file del motore, del compilatore o del piano è stato toccato.

**Cosa vendiamo e a chi:** ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip che usano
Verilator e non comprano emulatori (`PIANO-v4.md` §2).

Etichette: MISURATO, STIMATO, DICHIARATO (lo dice un venditore di sé), RIPORTATO (lo dice una fonte). Le pagine web sono
state lette con uno strumento che le riassume: i numeri vengono da lì, non da una lettura parola per parola del PDF.

## 1. Risposta breve

**No, nessuna delle due ci rende unici.** Esistono tutte e due da anni.

| | Chi ha rotto il test (idea 2) | Saltare l'avvio (idea 3) |
|---|---|---|
| Chi la fa già | Cadence (Verisium PinDown, ex Verifyter); `git bisect`, gratis | Cadence Xcelium, Siemens Questa, emulatori; Verilator con `--savable`, gratis ma con limiti |
| Cosa resta nostro | una fascia di test di lunghezza media (da circa 17-33 a 83-339 milioni di cicli se arriviamo a 3 volte; da 23-45 a 54-219 a 1,94 volte) | niente di esclusivo; toglie lavoro vero al cliente |
| Dove ci fa male | ogni passo chiede una compilazione nuova, e lì siamo 6-7 volte più lenti di Verilator | non copre lo stato di un banco in C/C++ o UVM |
| Costo in più (STIMATO) | 5-8 h la minima, 13-19 h la completa, 0 € | 11-16 h sopra il ripristino dell'ISA v4 (senza v4 1,5 giorni del piano in più); 0 € su 1 FPGA, circa 17,80 € per provarla su 8 |
| Giudizio | **dopo** N8, e solo se N8 dà un numero buono | **sì**, subito dopo N2 (fase 5b) |

**La preferenza del coordinatore per l'idea 2 non regge.** Era motivata con "noi non rifacciamo la sintesi". È vero
contro FireSim e VeriFire, ma il nostro cliente usa Verilator, che la sintesi non la fa nemmeno lui. L'ordine giusto è
prima la 3, poi forse la 2. È un ordine di importanza, non di date: N8 è in fase 4 e l'idea 3 in 5b, quindi la decisione
sulla 2 arriva prima.

## 2. Cosa c'era già nel repository

Cercato in `docs/rtl-fpga`, `lab/rtl-fpga`, `docs/memos`, `docs/mercato`, `docs/mappa-repo`, `studi` e nei messaggi dei
commit, con: bisect, bisezione, PinDown, Verifyter, culprit, chi ha rotto, avvio comune, setup phase, savable,
checkpoint, fotografia, ripristino.

- **Idea 3: già scartata come novità il 16/12** (`debug-e-luce/office-hours-idee-luce.md`, tabella "già provate nel
  nostro campo"), ma sul solo titolo dell'articolo. Qui l'articolo è letto e c'è il costo. Mancava il costo.
- **Idea 2: mai studiata.** Le vicine sono "cache della CI" (giudicata già fatta, `office-hours-idee-luce-giro2.md`) e
  "trovare la causa da solo, confrontare con il commit precedente", lasciata aperta come alternativa C in
  `office-hours-copiare-o-distinguere.md`.
- **I pezzi che servono all'idea 3 in parte ci sono:** l'host legge e scrive tutto lo stato, e una fotografia rimessa in
  una macchina nuova dà una corsa uguale (MISURATO in Verilator sull'RTL della v2, `fase3/P3-P7-core-rtl.md`, riga N1).
  Fotografie periodiche sul modello C++: MISURATO, `fase2/DEBUG-B.md`; una fotografia del Rocket piccolo è 27.570 byte
  (`lab/rtl-fpga/fase2/risultati/debug-b.txt`). Sulla FPGA vera ancora niente: leggere le fotografie è
  N2; la porta per riscrivere lo stato è in N1, ma il ripristino nel programma host non è in nessun lavoro del piano
  sull'ISA di oggi.

## 3. Idea 2: trovare la modifica che ha rotto il test

### Chi la fa già
- **PinDown di Verifyter: sì, il ricordo del coordinatore era giusto.** Rilancia il test rotto su versioni vecchie
  finché trova la modifica: prova 10 versioni alla volta in parallelo, poi restringe, anche fino alle righe (DICHIARATO,
  [DVCon, Hansson e Granath](https://dvcon-proceedings.org/wp-content/uploads/automatic-debug-down-to-the-line-of-code.pdf)).
  "Only takes 1 – 4 reruns of the failing test to find culprit" (DICHIARATO, [Verifyter 2015](https://dvcon-proceedings.org/wp-content/uploads/standard-regression-testing-does-not-work-presentation.pdf)).
- **Oggi è di Cadence:** Verifyter comprata nel 2022 (RIPORTATO, [SemiEngineering](https://semiengineering.com/entities/verifyter-ab)),
  venduta come Verisium PinDown. Cadence dice anche che prevede la modifica colpevole con un modello, prima di
  rilanciare i test (DICHIARATO, [Cadence 02/08/2024](https://community.cadence.com/cadence_blogs_8/b/fv/posts/root-cause-your-regression-failures-faster-with-verisium-pindown)).
- **PinDown di oggi fa pochi giri:** colpevole trovato in un giro nel 51% dei casi di un cliente, se no 2-7 (DICHIARATO,
  [slide Cadence](https://dvcon-proceedings.org/wp-content/uploads/2A_Cadence_Debug_AI_ML.pdf), lette dal revisore). I 4 passi in
  fila qui sotto descrivono `git bisect`.
- **Gratis:** `git bisect run` fa la stessa ricerca con qualsiasi comando, quindi anche con Verilator (la ricerca a metà
  è spiegata nella [guida del kernel Linux](https://docs.kernel.org/6.12/admin-guide/bug-bisect.html)).
- **"Niente sintesi" non è solo nostro.** Anche Palladium usa processori e non sintesi: "50-70M gates per hour on a
  single workstation" già nel 2012 (oggi di più: `aziende-ai/ANALISI.md` §1), sei o più versioni al giorno (DICHIARATO, [Cadence 2012](https://community.cadence.com/cadence_blogs_8/b/fv/posts/changing-the-game-with-processor-based-emulation)).

### Cosa resta di nostro (STIMATO)
In una regressione una compilazione serve a molti test. Qui ogni passo compila una versione nuova per rifare **un solo**
test: è il caso peggiore per noi. La nostra compilazione è 2.202-2.711 s (MISURATO sul Rocket a 64 core, somma di corse
diverse), Verilator circa 377 s (STIMATO), `aziende-ai/ANALISI.md` §1.

Ricerca intera fra 16 versioni (4 passi in fila), al nostro traguardo di 3 volte, compilazione 2.711 s:

| Lunghezza del test rotto | Noi | Verilator | Sintesi su FPGA (3 h a passo, corsa contata 0) |
|---|---|---|---|
| 10 milioni di cicli | 3,4 h | **1,6 h** | almeno 12 h |
| 30 milioni | 4,2 h | **4,0 h** | almeno 12 h |
| 100 milioni | **7,0 h** | 12,4 h | almeno 12 h |
| 300 milioni | 15,0 h | 36,4 h | **almeno 12 h** |

- **Sotto 25-33 milioni di cicli** (46-58 minuti di Verilator) vince Verilator, gratis. Se restiamo a 1,94 volte (il
  basso della stima in `studi/prezzi/PREZZI.md`) il confine sale a 35-45 milioni. È lo stesso conto già fatto in
  `aziende-ai-revisione/REVISIONE.md` (C6), applicato a questa idea.
- **Con la riprova dei due estremi** (due corse in più, sensata contro i test ballerini) e gli estremi già compilati dalla
  CI, il confine scende a 17-22 milioni (23-30 a 1,94 volte): a 30 milioni noi 4,8 h, Verilator 5,8 h. A 10 milioni
  vince ancora Verilator, 2,2 contro 3,6 h.
- **Sopra 125-339 milioni** vince chi mette il chip sulla FPGA, se il chip ci entra e con una sintesi di 2-4 h (FireSim
  dice "a few hours" per 4 core, DICHIARATO, [documentazione](https://firesim.readthedocs.io/en/main/Getting-Started-Guides/AWS-EC2-F1-Getting-Started/Building-a-FireSim-AFI.html);
  2-4 h è la mia lettura). A 1,94 volte: sopra 81-219 milioni. Con le due corse di riprova questi confini si riducono di
  un terzo (83-226 milioni al 3 volte).
- **In mezzo vinciamo noi**, ma è una fascia, non un prodotto. Il confronto con Palladium non l'ho calcolato: manca la
  taglia di lr10 in porte.
- Limite del conto: compilazione del 64 core, velocità di lr10 (97 core) e un traguardo che non abbiamo ancora misurato.
  La compilazione di lr10 non è misurata e sarà probabilmente più lunga.

### Brevetti
Verifyter ha US 9,032,371 (domanda 17/11/2011, concesso 12/05/2015) e US 10,509,693 (domanda 04/03/2015, concesso
17/12/2019) (RIPORTATO, [scheda](https://uspto.report/patent/grant/9,032,371), [elenco](https://patents.justia.com/assignee/verifyter-ab)).
La prima rivendicazione del primo descrive un metodo preciso: con almeno due test rotti sceglie il più veloce come
"pilota", trova la versione, poi rilancia gli altri sulle due versioni vicine e scrive il rapporto con i dati della modifica. Il secondo toglie la
modifica sospetta dall'ultima versione e, se il test fallisce ancora, ne cerca una seconda (letto dal revisore).
**Soluzione:** la nostra versione cerca un test alla volta con `git bisect` usato così com'è, senza test pilota e senza
provare a togliere la modifica. Che questo basti è una mia lettura, NON
VERIFICATO da un legale.

### Quanto costa (STIMATO, ore di lavoro di Claude)
| Lavoro | Ore | Motivo |
|---|---|---|
| Comando `cerca-colpevole`: compila, lancia un test, risponde giusto/rotto/non provabile a `git bisect run` | 2-3 | git fa già la ricerca |
| Riprova dei due estremi, per non accusare una modifica quando il test è ballerino | 1-2 | due corse in più e un confronto |
| Prove su un chip piccolo con la modifica colpevole messa apposta, più una versione che non compila | 2-3 | modello C++, 0 € |
| **Minima** | **5-8** | |
| Più versioni insieme | 3-4 | serve il lanciatore di lavori della fase 6 |
| Rapporto dentro la CI | 2-3 | commento con versione, autore, test |
| gstack e revisore | 3-4 | |
| **Completa** | **13-19** | 0 €; le ore di FPGA le paga il cliente quando la usa |

**Quando:** non prima di N8 ("da modifica dell'RTL a test finito", fase 4, già nel piano). **Soglia proposta:** si fa la
minima se il confine calcolato con i numeri veri di lr10 (le due compilazioni e la nostra velocità) sta sotto 30 milioni di
cicli, contando la riprova dei due estremi (4 compilazioni e 6 corse, perché la minima la comprende). 30 milioni sono
54 minuti di Verilator su lr10: un'attesa di un'ora è il minimo per cui ha senso cambiare strumento (giudizio
mio, non una misura). Con i numeri di oggi il confine è 17-30 milioni, quindi sotto la soglia, ma a 1,94
volte per un soffio: la nostra compilazione può superare quella di Verilator al più di 2.352 s (3.236 s a 3 volte) e oggi la
supera fino a 2.334 s. Il chip di oggi è il 64 core e lr10 è più grande: per questo si aspetta N8. N8 oggi registra solo la nostra compilazione: bisogna aggiungere quella di Verilator su lr10, sulla stessa macchina
r7i della fase 4 (circa mezz'ora di lavoro; il tempo macchina non è stimato, va dentro le 60 h o si chiede). Piano B se no: si scrive nella guida come usare `git bisect run` con il nostro comando, 1 h.

## 4. Idea 3: saltare l'avvio

### Chi la fa già
- **Simulatori a pagamento: sì, il ricordo del coordinatore era giusto.** Questa cosa si chiama "save and restore".
  Siemens Questa: 1.000 test da 10 h con 2 h di avvio, 20 macchine, da 500 a circa 402 h (DICHIARATO,
  [DVCon, Mentor](https://dvcon-proceedings.org/wp-content/uploads/want-a-boost-in-your-regression-throughput-simulate-common-setup-phase-only-once.pdf)).
  Samsung con Cadence: l'avvio è il 50-70% della simulazione, regressione centrale 3-4 volte più corta (DICHIARATO,
  [DVCon](https://dvcon-proceedings.org/wp-content/uploads/accelerating-soc-verification-signoff-using-save--restartdynamic-test-reload-enhanced-regression-flow.pdf)).
  Xcelium salva da solo anche la memoria del codice C/C++ (DICHIARATO, [Cadence 2017](https://community.cadence.com/cadence_blogs_8/b/fv/posts/not-your-uncle-39-s-save-amp-restore-what-xcelium-simulator-brings-to-the-table)).
- **Emulatori: sì.** Mentor: avvio del sistema operativo circa 1 h, ripristino circa 5 minuti, 40 lavori da 40 a 22,9 h
  (DICHIARATO, [DVCon US 2018](https://www.ccs.neu.edu/home/gene/papers/dvcon-us-18.pdf)). AMD, 2016: si avvia una volta
  e "everyone else restores the save point and runs their own tests" (RIPORTATO, [blog Cadence](https://community.cadence.com/cadence_blogs_8/b/breakfast-bytes/posts/practical-emulation)).
- **Gratis, ma con limiti:** Verilator ha `--savable` (RIPORTATO, [manuale](https://manpages.ubuntu.com/manpages/jammy/man1/verilator.1.html)).
  Rifiuta però `--timing`, `--coverage` e i banchi con classi SystemVerilog, quindi UVM; con 4 thread è accettato (MISURATO,
  Verilator 5.054, `lab/rtl-fpga/oltre-velocita/savable.sh`).
  Chipyard fa partire l'RTL da uno stato preparato con Spike, solo per un core (RIPORTATO, [Chipyard](https://chipyard.readthedocs.io/en/main/advanced-concepts/architectural-checkpoints/)).

### Cosa resta di nostro (STIMATO)
**Niente di esclusivo.** Il lavoro tolto dipende da quanto pesa l'avvio, ed è uguale per chiunque lo faccia:

| Quota di avvio nel test | 10 test | 100 test |
|---|---|---|
| 20% | 1,22 volte meno lavoro | 1,25 |
| 50% | 1,82 | 1,98 |
| 80% | 3,57 | 4,81 |
| 90% | 5,26 | 9,17 |

Il ripristino è contato 0 secondi. Controllo: con i numeri di Mentor lo stesso conto dà 400 h, loro ne dichiarano circa 402.

- **Perché farla lo stesso:** se il cliente oggi rifà l'avvio ogni volta, da noi guadagna due volte: velocità e avvio
  tolto. Nell'esempio qui sotto 10,6 volte in tutto, 6,7 se ripartire costa 60 secondi a test (STIMATO, al traguardo di 3
  volte). Chi ha un banco in C++ semplice può averla gratis da Verilator. Chi usa `--timing` no, ma
  che da noi la avrebbe è NON VERIFICATO: vale solo se il suo banco non ha stato da salvare. La copertura dell'RTL sul
  nostro motore non è nel piano, quindi lì non diamo niente in più. Quanti clienti Verilator la usino già: non trovato.
- **Non si può vendere come vantaggio di velocità in generale.** Se la fanno tutti e due
  il nostro margine **scende**, perché la compilazione pesa di più: 100 test da 10 milioni di cicli con avvio all'80%, da
  30,1 contro 10,7 h (2,8 volte) a 6,3 contro 2,8 h (2,2 volte). Se ripartire costa
  60 secondi a test, 8,0 contro 4,5 h (1,8 volte). Quanto costi su lr10 N2 non lo misura (prova
  solo 1 FPGA e non riparte): lo misura la prova su 8 FPGA, circa 17,80 € con il sì di Mirco. Senza, resta non misurato.
- **Serve a chi aspetta, non di notte:** a 3 volte le regressioni notturne non si vendono come risparmio
  (`studi/prezzi/PREZZI.md`). Vale per l'ingegnere che prova più test dallo stesso punto. Lo stesso vale per l'idea 2.
- **Vendiamo ore, e questa ne fa comprare meno:** nell'esempio qui sopra da 10,7 a 2,8. È giusto per il cliente, ma va
  contato quando si decide il prezzo (`PIANO-v4.md` §9 voce 8).
- **Lo stato vale per una sola versione del chip.** A ogni modifica l'avvio si rifà (lo dice anche AMD nel blog sopra).
  Quindi serve quando molti test girano sulla stessa versione e non aiuta l'idea 2.
- **Non copre i banchi in C/C++, DPI e UVM:** il loro stato sta nel programma sull'host, non nel motore (Mentor dice
  una cosa simile per SystemC e C/C++). **Soluzione:** prima versione per test che sono software caricato nella memoria del chip, il
  "test lungo" del piano. Per gli altri, dopo, salvare anche il programma host con DMTCP usato così com'è, come ha fatto
  Mentor nel 2018: non stimato.

### Brevetti
US 11,719,749 di Cadence, concesso l'08/08/2023 (RIPORTATO, [Google Patents](https://patents.google.com/patent/US11719749B1/en),
letto in riassunto). La prima rivendicazione: si esegue un primo test, si salva la fotografia del chip **e del banco**, si
**compila** la parte "chip" del secondo test dentro la fotografia, si ripristinano tutti e due e si esegue il secondo.
**Soluzione:** la nostra prima versione scrive il programma del test in memoria, non compila niente dentro la fotografia e
non salva il banco: a mia lettura sta fuori, NON VERIFICATO da un legale. Salvare anche il banco con DMTCP ci si
avvicina: prima di farlo si rilegge il testo intero.

### Quanto costa, sopra N1 e N2 (STIMATO, ore di lavoro di Claude)
| Lavoro | Ore | Motivo |
|---|---|---|
| Fotografia su file: stato del motore (N2), memoria del chip che sta nell'host, ingressi fermi, impronta del programma e del file; se una non torna si ferma con un messaggio. Il file contiene il chip e il software del cliente: resta sulla sua macchina | 2-3 | l'ISA v4 §6 dice cosa manca nella fotografia: solo quello che sta nell'host |
| Comandi "salva al ciclo N o quando cambia questo segnale" e "parti da" | 1-2 | la fermata su un segnale è già nel piano ("corri da solo", fase 4, o ISA v4) |
| Dopo il ripristino, caricare un programma di test diverso nella memoria del chip | 2-3 | la porta è in N1; il deposito per nome è nel runtime della v4 (sotto) |
| Prove sul modello C++: PicoRV32 e Rocket piccolo, 3 test da uno stato uguali ai 3 test da 0, uno con la zona del programma già in cache, più i guasti | 3-4 | si riusa il banco di `debug_b.py` |
| gstack e revisore | 3-4 | |
| **Totale** | **11-16** | 0 €; la prova su 1 FPGA va nelle 2-4 h già previste per N2 (fino a 8,90 €, da chiedere allora) |

**Cosa non è dentro queste ore.** N2 legge la fotografia dalla FPGA ma rigioca in software: non riparte sulla FPGA. Il
ripristino e il deposito per nome nel programma host stanno nel runtime dell'ISA v4 (`isa-v4/ISA-v4.md` §10, 1,5 giorni del piano). Se la v4 non si
sceglie, quel pezzo si aggiunge qui (al più gli stessi 1,5 giorni, STIMATO). La prova su 8 FPGA non è in N2: circa 1 h di
f2.48xlarge, 17,80 € (STIMATO, prezzo di `PIANO-v4.md`), solo con il sì di Mirco. Senza, si dice che è provata su 1.

**Quando:** fase 5b, subito dopo N2. **Piano B** se il ripristino sulla FPGA non va: si rifà l'avvio una volta per
macchina e si tengono i test in fila sulla stessa macchina a motore acceso, riscrivendo solo la memoria: funziona solo
per i test che si lasciano riavviare via software.

## 5. Cosa consiglio
1. **Idea 3: metterla nella 5b dopo N2**, 11-16 h, 0 € su 1 FPGA. Non come motivo per comprare, ma perché chi vende
   simulatori ce l'ha e i pezzi più difficili sono già nel piano. *Deciso da Claude, da rivedere; `PIANO-v4.md` non è stato toccato.*
2. **Idea 2: aspettare N8** (fase 4), aggiungendo a N8 la compilazione di Verilator su lr10. Con la compilazione di oggi perdiamo contro uno strumento gratis sui test corti.
3. **Quello che ci distingue resta la velocità sui test lunghi.** Queste due non cambiano la risposta.

## 6. Cosa NON ho verificato
- Se le nostre versioni stanno davvero fuori dai tre brevetti: è la lettura di un riassunto, non di un legale.
- Se PinDown rilancia i test anche su emulatori: le slide Cadence nominano l'emulazione solo come fonte dei test rotti.
- Quanti clienti Verilator usano già `--savable` o `git bisect`, e se pagherebbero: non si chiede finché il prodotto non è
  pronto.
- Quanto costa ripartire da una fotografia su lr10: lo dice solo la prova su 8 FPGA (circa 17,80 €, da approvare).
- La compilazione di lr10 e la nostra velocità vera: arrivano in fase 4.

Conti: `lab/rtl-fpga/oltre-velocita/conti.py` e, in un secondo modo (bisezione e simulazione passo per passo invece delle
formule), `conti.awk`; uscite salvate accanto, stessi numeri.

## 7. Revisione
gstack 1.113.1.0 (`7a96b7f`), `plan-ceo-review`: pulito, 2 medi e 1 basso corretti. Revisore esterno, 6 giri con un'istanza
nuova ogni volta: critici/alti/medi/bassi 0/1/6/6, 0/0/2/3, 0/0/1/1, 0/0/1/0, 0/0/1/1, 0/0/0/1. Tutti corretti; l'ordine consigliato non è
mai cambiato. Rapporti in `gstack/`.
