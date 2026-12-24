# Quanto costa oggi un test UVM al cliente, e quanto dobbiamo essere veloci (24/12/2026)

**Questo è il documento che vale.** Chi rifà la domanda legge qui e non rifà la ricerca. I numeri sono bloccati al 24/12/2026: cambiano solo con uno dei fatti nuovi del §7.

**Cosa vendiamo e a chi:** ore di simulazione di chip su FPGA in affitto, ad aziende con test UVM lunghi che un ingegnere aspetta.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i conti, fatti da due programmi con gli stessi ingressi (`lab/rtl-fpga/obiettivo-uvm/customer_cost.py` e `.awk`, uscite uguali); le ricerche già nel repository, su tutti i rami e nel commit `1060073e`; il tempo della nostra compilazione di lr10, ora MISURATO.
- **Letto con uno strumento che riassume le pagine:** le fonti web del §3. Le frasi fra virgolette sono quelle che lo strumento dà come testo esatto.
- **NON verificato, e non trovato in modo utilizzabile:** il prezzo vero di una licenza VCS, Xcelium o Questa; quanto lavoro perde un ingegnere che aspetta; se un'azienda compra a questi numeri.
- **NON misurato:** la nostra velocità su FPGA; la nostra velocità contro un simulatore a pagamento (serve una licenza); sui chip piccoli e medi c'è solo una stima, contro Verilator (§1).

## 1. Risposta
UVM è gratis. Il cliente paga il programma che lo fa girare (VCS, Xcelium, Questa, oppure Verilator che è gratis), la macchina e soprattutto l'ingegnere che aspetta.

**Un test che qualcuno aspetta, con il simulatore a pagamento.** STIMATO. "Con noi" vuol dire a 4× la velocità di quello che il cliente usa oggi, compilazione compresa, a 23 $/h. In media = lanci a ogni ora dalle 9 alle 16, dal lunedì al venerdì.

| Chip | Lancio alle 9: oggi, poi con noi | In media: oggi, poi con noi | Aspetta oggi, poi con noi |
| --- | --- | --- | --- |
| Piccolo, un blocco, 1 FPGA, test da 10 minuti (**contro Verilator 4× non lo raggiungiamo**, stima) | 5,1-5,4 $, poi 2,5-2,6 $ | – | 11 minuti, poi 5 |
| Medio, sta in 1 FPGA, test da 4 ore (**4× contro Verilator: stima, solo nel caso migliore del motore da solo**) | 111-120 $, poi 53-55 $ | 90-99 $, poi 51-53 $ | 4 ore, poi 1 ora e 42 minuti |
| Grande, come lr10, 8 FPGA, test da 8 ore | 219-236 $, poi 153-157 $ | 125-142 $, poi **145-149 $: perde** | 8 ore, poi 2 ore e 42 minuti |

Con Verilator al posto del simulatore a pagamento: piccolo da 5,5 a 2,5 $ alle 9; medio da 124 a 53 $ alle 9 e da 102 a 50 $ in media; grande da 240 a 153 $ alle 9 e da 145 a 144 $ in media.

**Sul chip grande a 4× il risparmio c'è la mattina, non a ogni ora.** Lanciando di pomeriggio, Verilator lavora di notte quando nessuno aspetta. Il cliente però tiene il suo simulatore: se usa noi solo quando conviene, cioè in 15-20 lanci su 40, in media risparmia il 12-16%. **A 2,45×, con la stessa scelta, risparmia zero.**

**La velocità minima, banco UVM compreso:**

| Chip | Contro Verilator | Contro un simulatore a pagamento |
| --- | --- | --- |
| Piccolo, 1 FPGA, test da 10 minuti | 2,2× | 2,4-2,5× |
| Medio, 1 FPGA, test da 4 ore | 2,1× | 2,3-2,4× |
| **Grande, 8 FPGA, test da 8 ore** | **4× (3,98)** | 4,3-4,8×, cioè 5× per stare sicuri |

**Su una FPGA sola bastano circa 2,5×, su otto ne servono 4 o 5:** la macchina costa un ottavo.
- **Piccolo: contro Verilator oggi non conviene.** Sui Rocket a un core siamo stimati fra 0,4× e 1,9× (`../fase2/NUMERI.md` §2; cicli più nuovi in `../lane-compiler/RISULTATI.md` e `../riporti-corsia/RIMISURA.md`, a 250 MHz), e ne servono 2,2. Contro un simulatore a pagamento non si sa. In più molti test di blocco durano secondi, meno della nostra compilazione (108-144 s). Proposta: non partire da qui.
- **Medio: in bilico, da misurare.** La stima migliore, sullo stesso chip, è sul Rocket a 6 core in una FPGA, a 250 MHz (STIMATO): 64 kHz, 135 con la corsia (`../riporti-corsia/RIMISURA.md` §2), contro 34-61 kHz del miglior Verilator (`lab/rtl-fpga/dati/parendi_tab3.csv`, riga lr3). Fa 1,1-1,9×, o 2,2-4,0× con la corsia, per il motore da solo; con un banco al 20% 0,9-1,8× e 1,6-3,4×, con uno al 50% 0,9-1,6× e 1,5-2,5× (pacchetti che lo alleggeriscono 4 volte). Ne servono 2,1. Senza la corsia (pochi core veloci per le istruzioni che frenano il chip) non ci si arriva, e la corsia nel motore non c'è ancora: il circuito è da fare, dopo il sì di Mirco. Su Gemmini 16×16 siamo stimati a 1,5-1,7× Verilator **a un thread**: Verilator è MISURATO, la nostra velocità è STIMATA a 250 MHz (`VELOCITA-SIMULATORI-A-PAGAMENTO.md`). È sotto la soglia di 2,1. Contro Verilator a più thread non è misurato: se scalasse come in GEM (3,9-4,2 volte con 8 thread) saremmo a 0,35-0,43×, cioè più lenti. Il "circa 7×" di `gstack/13-rilettura-costo-cliente-giro4.md` non si usa: confrontava i nostri kHz con quelli di GEM, ma a un thread il nostro Verilator va 17-21 volte quello di GEM, quindi le due prove non sono confrontabili. Contro un simulatore a pagamento non si sa.

**Aggiornamento, 24/12 sera:** Mirco ha deciso che il concorrente è VCS. Ha detto sì alla condizione 5× contro VCS, in due passaggi: `VELOCITA-SIMULATORI-A-PAGAMENTO.md`. Il 4× qui sotto resta il primo dei due passaggi. I numeri di questo documento non cambiano.

**Proposta di partenza, da cui viene la decisione qui sopra:**


1. **Condizione di lancio: 4× contro Verilator, banco UVM compreso,** sul chip grande, test da 8 ore, una corsa per compilazione, a 23 $/h. Sostituisce il 2,45×.
2. **A chi paga VCS, Xcelium o Questa si vende solo sopra la soglia della sua taglia (circa 2,5× su una FPGA, 5× su otto) contro il suo simulatore.** Niente gara dal vivo: prima ci dà i suoi tempi e noi stimiamo in casa, poi confronta in privato (`VELOCITA-SIMULATORI-A-PAGAMENTO.md`). Prima del lancio non lo possiamo misurare senza una licenza. Il 4× contro Verilator non lo dimostra: secondo le fonti di `../mercato/MERCATO.md` può valere molto di più o molto di meno.

**Il 4× vale per:** chip grande su 8 FPGA, ingegneri senior, test che qualcuno aspetta, da circa 5 a 8 ore. Da 2 a 5 ore a 4× in media il cliente non perde contro Verilator, ma la mattina risparmia meno di un terzo. Sopra le 8 ore perde in media. Con il motore a 5,5× ci si arriva solo se il banco è leggero (§5).

## 2. La regola e le ipotesi bloccate
**Regola (decisa da Claude, da rivedere): conviene comprarci se valgono tutte e due.**
1. Lanciando il test alle 9 il cliente spende almeno un terzo in meno.
2. In media sulle ore di lancio, dalle 9 alle 16 dal lunedì al venerdì, non spende di più.

Il "terzo" è una scelta nostra: ho cercato una soglia pubblica oltre la quale le aziende cambiano simulatore e non si trova. L'ho fissata dopo aver visto i primi conti. Sul chip grande però decide la seconda condizione, che da sola dà 3,98×; la prima dà 3,79×.
La seconda è severa: suppone che il cliente usi noi a ogni lancio, anche quando non gli conviene.

| Ipotesi | Valore | Etichetta |
| --- | --- | --- |
| 8 FPGA; 1 FPGA | 15,84 $/h; 1,98 $/h | RIPORTATO, listino AWS |
| Nostro prezzo | 23 $/h per 8 FPGA; 2,875 $/h per una (un ottavo) | STIMATO. Il prezzo non è deciso; nel conto resta fermo a ogni velocità |
| Macchina di Verilator | 2,856 $/h, 32 core | RIPORTATO |
| Macchina del simulatore a pagamento | un core, 0,09 $/h | RIPORTATO, un trentaduesimo |
| Licenza | da 0,27 a 2,40 $/h | §3 |
| Ingegnere | 108,22 $/h, un senior; un quarto dell'attesa è lavoro perso, solo dalle 9 alle 17 | STIMATO (`studi/prezzi/PREZZI.md` §3) |
| Compilazione | noi 2.495 s; Verilator 544 s; a pagamento 180 s; una corsa per compilazione | noi MISURATO su lr10 (4 CPU, un tentativo per FPGA; con più tentativi il programma è più veloce e la compilazione può essere più lunga, §6); Verilator STIMATO da misure; a pagamento RIPORTATO su un altro chip |

Con il simulatore a pagamento la sua licenza resta accesa anche mentre usa noi (Piano B): è contata. Per il chip medio si usa la compilazione di lr10, che è più lunga: scelta prudente. Per il piccolo si usano 144 s, MISURATI su un Rocket a un core con il compilatore della fase 2 (129,3 s in `lab/rtl-fpga/fase2/risultati/m-gen.txt`, 14,7 s in `lab/rtl-fpga/fase1/risultati/rocket-grande-programma.txt`), e 60 s per l'altro simulatore, STIMATI.

**Contro chi si misura al lancio:** Verilator, il più veloce fra quello con il banco di oggi e quello con gli stessi pacchetti nostri. È l'unico che possiamo misurare senza una licenza.

## 3. Inventario: che cosa si sa, e quale numero vale

### Licenza del simulatore
| Dato | Fonte e data | Vale? |
| --- | --- | --- |
| "typically cost 3–5× or more than the underlying compute" | [AWS, 19/05/2026](https://builder.aws.com/content/3Doi7coovAgolsB3F56I7BiOOpl/eda-licensing-on-aws-vendor-models-and-license-aware-scheduling), già nel repo | **sì, estremo basso:** 3 × 0,09 = 0,27 $/h |
| 0,04 $ al minuto per simulazione, server compreso: 2,40 $/h, 21.024 $ l'anno sempre accesa | [Metrics su deepchip, 2018](https://www.deepchip.com/items/0580-02.html), già nel repo | **sì, estremo alto.** È l'unico prezzo pubblico con un'unità chiara, ma di un concorrente più piccolo, più lento del 30-40% |
| Con Verilator "~ 10x more simulations per dollar"; nel 2013 "2-10x" | [Snyder 2010](https://veripool.org/papers/Verilator_Fast_Free_Me_DVClub10_pres.pdf), [2013](https://www.veripool.org/papers/Verilator_Open_Simulation_DVClub13_pres.pdf), nuovo | dentro l'intervallo: 9 volte il core fa 0,80 $/h (STIMATO). L'autore è quello di Verilator |
| 28.000 $ l'anno, contratto mediano con Synopsys, 47 acquisti | Vendr, già nel repo | no: tutti i prodotti insieme, non una licenza. Diviso 2.000 ore darebbe 14 $/h, usato solo come prova al §6 |
| VCS da 8.000 a 150.000 $, Xcelium da 10.000 a 200.000 $ | [ITQlick](https://www.itqlick.com/modelsim/pricing), nuovo | no: stime del sito, senza fonte e senza unità |
| "10-12 different licenses" per un SoC, "with an average cost $25 each" | DVCon Samsung India, citata sotto, nuovo | no: la fonte non dice se 25 $ sono all'ora, a corsa o altro, né se è il simulatore. Al §6 che cosa cambierebbe |
| 6 licenze Synopsys per 4,5 M CNY in tutto | bando dell'Accademia cinese, 2021, già in `PREZZI.md` §2.2 | no: nessun prezzo singolo né durata |
| Bandi: [NIST per QuestaSim, 2025](https://www.cleat.ai/government/contracts/questasim-software-license-acn8); [esercito USA per Synopsys, 2022](https://govtribe.com/opportunity/federal-contract-opportunity/notice-of-intent-to-sole-source-synopsys-inc-dot-for-seven-7-licenses-for-synopsys-electronic-design-automation-tools-w911qx22q0106); [C-DAC, India](https://www.cdac.in/index.aspx?id=tenders_viewpdf&dynamicId=NjM2NTQxOTM%3D), con VCS anche a pacchi da 250 | nuovo | nessuno mostra il prezzo di una licenza. I contratti Synopsys su USAspending non si leggono da qui |

**Il prezzo di una licenza VCS, Xcelium o Questa, con la sua unità, non si trova.** Cercato: listini, bandi USA, India e Cina, università, forum, deepchip, Synopsys Cloud, articoli DVCon. L'intervallo 0,27-2,40 $/h è STIMATO.

### Quante licenze e quanti test
| Dato | Fonte |
| --- | --- |
| Un SoC di Samsung: 100 licenze in parallelo, da 2.500 a 6.000 test per regressione, prima corsa in 6-7 giorni; risparmiati circa 1,5 M$ di licenze | [DVCon, Samsung India](https://dvcon-proceedings.org/wp-content/uploads/centralized-regression-optimisation-toolkit-crot-for-expediting-regression-closure-with-simulator-performance-optimisation-paper.pdf), nuovo |
| 500 licenze VCS e 400 Xcelium, come esempio di configurazione | AWS 2026, citata sopra |
| "Poche" all'inizio di un progetto, centinaia nella verifica pesante | Metrics 2018, citata sopra |

Cento licenze sempre accese, con i loro core, costano da 0,3 a 2,2 M$ l'anno (STIMATO). Quante ne abbia un'azienda secondo la sua taglia non si trova: ci sono solo questi esempi.

### Quanto dura un test
| Dato | Fonte | Usato per |
| --- | --- | --- |
| Lavori sotto i 10 secondi in regressioni di migliaia | [DVCon, Crutchfield](https://dvcon-proceedings.org/wp-content/uploads/1109-What-I-Wish-My-Regression-Run-Managers-Vendor-Knew.pdf), nuovo | piccolo. I 10 minuti sono una nostra scelta |
| "mean run time of about 4hours with RTL" su un SoC con oltre 6.000 test | Samsung, citata sopra | la durata del medio, non la taglia: è un SoC intero |
| "SoCs with average 6000 test cases each running with an average of 24hrs", scesi a 12 dopo il loro lavoro | la stessa fonte | non usato: contraddice le 4 ore, e la fonte non spiega. Per 24 ore vedi §6 |
| Le parti lunghe di un test: "2-10 hours", in regressioni da 4.000-6.000 test | [DVCon, Samsung](https://dvcon-proceedings.org/wp-content/uploads/accelerating-soc-verification-signoff-using-save--restartdynamic-test-reload-enhanced-regression-flow.pdf), nuovo | grande |
| 11 progetti RTL: da 25 minuti a 8,5 ore | [DVCon, Mentor](https://dvcon-proceedings.org/wp-content/uploads/the-need-for-speed-understanding-design-factors-that-make-multi-core-parallel-simulations-efficient.pdf), nuovo | grande: 8 ore |
| Nove chip da mezz'ora a 151 ore, tre sopra le 50 | `OBIETTIVO.md` §5 | esistono anche test di giorni |

Nessuna fonte lega la durata del test al numero di porte del chip: l'abbinamento medio = 4 ore e grande = 8 ore è STIMATO. Quasi tutte queste durate vengono da regressioni: **quanti di questi test li aspetti davvero qualcuno non si trova**, ed è STIMATO che esistano.

### Quanto pesa il banco UVM
| Dato | Fonte |
| --- | --- |
| 44,9% in un progetto, oltre il 60% in un altro | DVCon Mentor, citata sopra, nuovo |
| "more than 50%", a volte più del 90% | EDN 2017, `OBIETTIVO.md` §1 |
| 20% con circa 4 agenti, 28-30% con 8 | MISURATO su PicoRV32 e portato su lr10 (STIMATO), `lab/rtl-fpga/g0-u0/agenti/RISULTATI.md` |

Non sono in contraddizione: dipende dal banco. Ma i casi pubblici stanno intorno al 50% o sopra, non al 20%.

### Velocità del simulatore a pagamento contro Verilator
Le fonti si contraddicono di oltre 10 volte (`../mercato/MERCATO.md` §4): GEM dice 3,20 volte più veloce di Verilator a un thread, ESSENT e Snyder dicono più lento. Non ne vale nessuna finché non si misura. **È un buco:** "5×" è quanto serve, non quanto facciamo.

## 4. Da dove venivano i numeri diversi
| Numero | Che cosa era | Perché non basta |
| --- | --- | --- |
| **2,45×** | il punto di **pareggio** nel caso migliore: 8 ore, lancio alle 9, tre corse per compilazione (`OBIETTIVO.md` §3, 22/12) | a 2,45× il cliente risparmia il 2% alle 9 e **perde il 49%** in media. Lo stesso documento diceva già 3,8-4,1× in media |
| **4×** del coordinatore | conto veloce: contava l'attesa a ogni ora, anche di notte, e nessuna compilazione | il numero è giusto; il risparmio del 45% no: con il conto completo è il 36% alle 9, zero in media, 16% usando noi solo quando conviene |
| **5,5×** | la condizione del motore da solo, decisa da Mirco | è coerente, §5 |

## 5. Con il motore a 5,5× ci si arriva?
**Sì se il banco è leggero, no se è pesante.** I pochi casi pubblici (§3) sono pesanti. STIMATO, con i pacchetti UVM che rendono il banco 4 volte più leggero (ipotesi), contro Verilator con gli stessi pacchetti. **Primo dato misurato (24/12 sera, `../uvm-packets/RISULTATI.md`):** con 22 agenti il banco di oggi, corretto, costa 17,1 µs per ciclo; con i pacchetti il lavoro di UVM costa 0,8-1,8 µs (da circa 10 a 20 volte meno), o 10,5 con la regola prudente (1,6 volte meno). Con il motore a 5,5× il 4× contro Verilator si raggiunge nel primo caso, non è provato nel secondo. Il banco è misurato in Verilator e portato su lr10 come stima, senza il motore vero.

| Motore | Banco al 20% | Banco al 50% | 4× si raggiunge con un banco fino al |
| --- | --- | --- | --- |
| 5,5× | 3,97-4,35× | 2,75-2,89× | 19-27% |
| 7,8× (stima di oggi, bassa) | 4,97-5,57× | 3,11-3,31× | 34-39% |
| 10,5× (stima di oggi, alta) | 5,87-6,74× | 3,39-3,62× | 41-45% |

Le stime di 7,8-10,5× valgono se passa la revisione il programma che manda i dati prima; senza, sono 5,2-6,9× (`../tabella-di-marcia/SINTESI.md`).

**Il 5,5× del motore è coerente con lo stesso conto.** Un motore da 5,5× è quello che serve per dare 4× con un banco al 20%. Da solo, senza banco, fa risparmiare il 51% alle 9 e il 23% in media.

**Se il banco pesa il 50%** non basta nemmeno il motore a 10,5×. Che cosa cambiare, in ordine di costo:
1. **Tipo di test:** vendere prima i test con il banco leggero, cioè quelli lunghi in cui gira software sul chip e il banco guarda poche porte. Costa niente.
2. **Prezzo:** a 11 $/h invece di 23 la soglia scende da 4× a 3,15×: con il motore a 7,8× ci si arriva quasi, con 10,5× sì.
3. **Pacchetti più forti:** con il banco al 50% e il motore a 5,5× dovrebbero alleggerirlo 11-17 volte, invece di 4. Difficile.

**I chip medi, che riempiono quasi una FPGA, vanno misurati** (§1): la soglia è 2,1-2,4×.

## 6. Quanto si muove il numero se un'ipotesi è sbagliata
Chip grande, 8 ore, soglia di partenza 3,98× (contro Verilator).

| Se cambia | Soglia |
| --- | --- |
| nostro prezzo 11 $/h; 35 $/h | 3,15×; 4,79× |
| attesa persa metà; un decimo, invece di un quarto | 2,90×; 6,23× |
| nostra compilazione 1 ora e mezza | 4,69× |
| FPGA al prezzo di Francoforte, 19,80 $/h, il resto uguale | 4,25× |
| ingegnere medio, 42,34 $/h (Payscale, `PREZZI.md` §3.1) | 6,31× |
| tre corse per compilazione | 3,66× |
| test da 2 ore; 4; 5; 6; 7; 10; 24 | 5,95×; 4,25×; 4,02×; 3,88×; 3,78×; 4,75×; 9,18× |

Contro il simulatore a pagamento si parte da 4,26-4,82×. Con una licenza da 6,25 $/h (25 $ per una corsa da 4 ore) scende a 3,67×; da 14 $/h a 3,22×; da 25 $/h a 2,82×.

**Dove non vendiamo:** di notte, quando nessuno aspetta. Un test da 8 ore costa 3-23 $ oggi e circa 80 $ con noi a 4×. E i test di giorni, che di notte girano pagando 8 FPGA.

## 7. Solo questi fatti possono cambiare le soglie
Una domanda fatta di nuovo non le cambia. Le cambiano:
1. **Il prezzo o la regola del §2,** se Mirco li cambia.
2. **I dati veri di un cliente,** nel primo pilot: quanto durano i test che qualcuno aspetta, quante corse fa per compilazione, quanto lavoro perde chi aspetta, quanto costa quell'ingegnere.
3. **La nostra compilazione** misurata sul server vero, con i tentativi che servono a dare la velocità promessa.
4. **Il preventivo di una licenza** di un cliente vero: cambia solo la soglia contro il simulatore a pagamento.
5. **I prezzi di AWS,** o una regione diversa dalla Virginia.

Dicono invece solo se ci arriviamo, senza cambiare le soglie: la velocità del motore su FPGA (tappa 6), il peso del banco e la resa dei pacchetti (tappa 7), la misura di Verilator su un server di oggi, una prova con VCS, Xcelium o Questa (P3).

## 8. Come rifare i conti
`python3 customer_cost.py` e `awk -f customer_cost.awk customer_inputs.txt` in `lab/rtl-fpga/obiettivo-uvm/`. Le uscite salvate sono `customer_cost.txt` e `customer_cost_awk.txt`.

## 9. Revisione
| Giro | gstack `plan-ceo-review` | Revisore esterno | Che cosa è cambiato |
| --- | --- | --- | --- |
| 1 | NON PULITO: 0 critici, 2 alti, 5 medi, 2 bassi (`gstack/09-plan-ceo-review-costo-cliente.md`) | NON PULITO: 0 critici, 3 alti, 4 medi, 3 bassi (`gstack/10-revisore-esterno-costo-cliente.md`) | aggiunti la colonna della media, la condizione separata per chi paga il simulatore, la finestra di durate, l'ingegnere medio, i 25 $ e le 24 ore di Samsung; corretto il §7 |
| 2 | – | revisore nuovo, NON PULITO: 0 critici, 1 alto, 0 medi, 2 bassi (`gstack/11-rilettura-costo-cliente.md`) | il chip piccolo usava per sbaglio la compilazione di lr10: rifatto con quella misurata su un chip piccolo; aggiunti i prezzi AWS e il conto dei pacchetti nei programmi |
| 3 | – | revisore nuovo, NON PULITO: 0 critici, 1 alto, 0 medi, 3 bassi (`gstack/12-rilettura-costo-cliente-giro3.md`) | sul chip piccolo una stima della nostra velocità c'era già: siamo sotto la soglia, contro Verilator; il numero del chip grande non è cambiato in nessun giro |
| 4 | – | revisore nuovo, NON PULITO: 0 critici, 1 alto, 1 medio, 2 bassi (`gstack/13-rilettura-costo-cliente-giro4.md`) | c'era già una stima anche per il chip medio: aggiunta. Tre giri di fila avevano trovato lo stesso tipo di errore, quindi in questo giro ogni "non stimato" è stato cercato in tutto il repository |
| 5 | – | revisore nuovo, **PULITO**: 0 critici, 0 alti, 1 medio, 3 bassi (`gstack/14-rilettura-costo-cliente-giro5.md`) | corretti tutti con il testo proposto dal revisore; il chip medio ora è nei due programmi, che danno gli stessi numeri |
| dopo il 5 | `gstack/15-plan-ceo-review-velocita-a-pagamento.md` | `gstack/16-…`, `17-…`, `18-…` (l'ultimo PULITO) | la frase su Gemmini e il punto 2 della proposta: vedi `VELOCITA-SIMULATORI-A-PAGAMENTO.md` |

Le stime di `../tabella-di-marcia/TABELLA-DI-MARCIA.md` §3 non cambiano: sono gli stessi numeri del §5, arrotondati. Le soglie lì sono quelle nuove del 24/12.
`../PIANO-v4.md` §2 esclude i blocchi piccoli per la compilazione: per i test di secondi quel motivo resta giusto; per quelli da 10 minuti il motivo è la velocità, e vale solo contro Verilator.
