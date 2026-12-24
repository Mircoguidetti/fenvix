# Lezione: il mondo dei chip e dove sta Fenvix

Etichette dei numeri: **MISURATO** (misurato da noi), **RIPORTATO** (letto in una fonte, con link), **DICHIARATO** (scritto da un venditore su se stesso), **STIMATO** (calcolo nostro, col motivo).

## 1. Un chip, visto da uno sviluppatore web

Un chip si scrive come un programma. Il codice si chiama **RTL** e si scrive in Verilog, SystemVerilog o Chisel (Chisel è un linguaggio sopra Scala che genera Verilog, un po' come TypeScript genera JavaScript).

La differenza grande: un programma Node esegue una riga dopo l'altra. Un chip no. **Tutto il circuito lavora nello stesso istante**, a ogni battito di un orologio (il *clock*). Un *ciclo* è un battito. Un chip moderno fa circa un miliardo di cicli al secondo. Le unità: **kHz** = mille cicli al secondo, **MHz** = un milione, **GHz** = un miliardo.

Immagina migliaia di funzioni che girano tutte insieme, e a ogni tick si passano i risultati. Questo è un chip.

## 2. Come si costruisce un chip: i passi

| Passo | Cosa succede | Paragone web |
|---|---|---|
| 1. Specifica | si decide cosa fa il chip | il documento di prodotto |
| 2. RTL | si scrive il codice Verilog/Chisel | scrivere il codice dell'app |
| 3. **Verifica** | si testa il codice RTL, ciclo per ciclo | unit test, test di integrazione, CI |
| 4. Sintesi | il codice diventa porte logiche (i mattoncini del circuito: AND, OR, registri che ricordano un bit) | la compilazione / il build |
| 5. Place and route | le porte vengono messe sulla piastrina di silicio e collegate con fili | impaginare un layout, ma in miliardesimi di metro |
| 6. Tape-out | il disegno va in fabbrica (per esempio TSMC), che prepara le *maschere*: gli stampi per incidere il silicio | il deploy in produzione |
| 7. Fabbricazione | mesi di fabbrica | aspettare il rilascio |
| 8. Bring-up | si accende il chip vero e si prova | il primo giorno in produzione |

Il punto chiave per capire il nostro progetto è il **passo 6**. Nel web, se c'è un bug, fai un altro deploy in 5 minuti. Nel chip, il deploy è fisico e **non si può annullare**. Una serie di maschere costa 10-20 milioni di $ per i processi più avanzati (3-5 nm, cioè transistor di pochi miliardesimi di metro), e un tape-out completo a 7 nm può superare 30 milioni di $ (RIPORTATO, stime di [Silicon Analysts](https://siliconanalysts.com/analysis/fabless-startup-tapeout-cost-guide)). Un bug trovato dopo può voler dire rifare le maschere.

Per questo **la verifica pesa tanto**: nel 2022 i progettisti passavano in media il 49% del loro tempo a verificare, non a progettare (RIPORTATO, studio Wilson Research Group pubblicato da [Siemens](https://blogs.sw.siemens.com/verificationhorizons/?p=17927), che vende strumenti di verifica). E questo conta solo i progettisti: ci sono anche ingegneri che fanno solo verifica.

## 3. Come si testa un chip

- **Testbench**: un programma che dà gli ingressi al chip e controlla le uscite. È il tuo file di test.
- **Simulazione RTL**: un programma su CPU che calcola, ciclo per ciclo, cosa farebbe il chip. È come eseguire i test.
- **Regressione**: migliaia di test che girano a ogni modifica, di notte o in CI.
- **Forme d'onda**: la registrazione di ogni segnale in ogni ciclo. È il debugger con lo storico completo: quando un test fallisce, guardi cosa è successo prima.

### Il problema: la simulazione è lentissima

Un chip vero fa un miliardo di cicli al secondo. Verilator (il simulatore gratis più usato) su due **SoC grandi** (chip con più processori, memorie e collegamenti insieme; si chiamano sr15 e lr10, e lr10 è quello di riferimento per noi) fa da 330 a 9.270 cicli al secondo: 330 con un solo thread, 9.270 con il numero di thread migliore (RIPORTATO, [Parendi tab. 3](https://arxiv.org/pdf/2403.04714)). Cioè **da centomila a tre milioni di volte più lento** (STIMATO: 1 miliardo / 9.270 = 108.000; 1 miliardo / 330 = 3 milioni).

Esempio: avviare Linux su un processore richiede circa 700 milioni di cicli (RIPORTATO, [tesi Kim 2019](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2019/EECS-2019-57.pdf), su un processore che si chiama BOOM). Ecco quanto ci vorrebbe alle varie velocità (STIMATO, 700 milioni diviso cicli al secondo; il processore di Linux e lr10 sono chip diversi, la tabella serve solo a dare l'idea):

| Dove gira | Velocità | Tempo per 700 milioni di cicli |
|---|---|---|
| chip vero | 1 GHz | 0,7 secondi |
| prototipo FPGA | 20 MHz | 35 secondi |
| emulatore, velocità d'esempio (non una misura di prodotto) | 400 kHz | 29 minuti |
| **nostro obiettivo minimo, 3× il miglior Verilator** | 27,8 kHz | **7 ore** |
| miglior Verilator su lr10 | 9,27 kHz | 21 ore |
| Verilator più lento sui SoC grandi | 0,33 kHz | 25 giorni |

È come se la tua suite di test ci mettesse un giorno. Gli ingegneri aspettano, e i bug restano nascosti.

## 4. Gli strumenti che esistono oggi

### A. Simulatori software (Verilator, gratis; VCS di Synopsys e Xcelium di Cadence, a pagamento)

Girano su una CPU normale. Verilator traduce il Verilog in C++ e lo compila.

- **Pro**: gratis (Verilator), e vedi tutto.
- **Contro**: lento sui chip grandi. Il chip fa migliaia di cose insieme, la CPU poche alla volta. Si può usare più thread, ma su lr10 il miglior Verilator con più thread arriva a 9,27 kHz, e Parendi, che divide il lavoro su 5.888 core, fa 4,13 volte di più (RIPORTATO, Parendi).
- Paragone: Node.js su pochi core che deve simulare un intero datacenter.

### B. Emulatori (Cadence Palladium, Synopsys ZeBu, Siemens Veloce)

Armadi di hardware speciale, comprati dalle grandi aziende di chip.

- **Velocità**: le case non pubblicano numeri di prodotto confrontabili (cercato, non trovato). Un articolo scritto con Mentor (oggi Siemens) usa come *esempio* 400 kHz e 1 MHz (RIPORTATO, [techdesignforums](https://www.techdesignforums.com/practice/?p=9464)); SemiWiki scrive che gli emulatori su FPGA fatte in casa "spesso scendevano sotto un megahertz" sui progetti grandi (RIPORTATO, [SemiWiki 2026](https://semiwiki.com/eda/synopsys/368861-the-great-divide-a-tale-of-three-hardware-emulation-architectures/)). Quindi: da centinaia di kHz a circa 1 MHz, come ordine di grandezza (STIMATO).
- **Costo**: i prezzi **non sono pubblici** (cercato, non trovato). Si trovano solo prezzi per porta logica: "un paio di centesimi per porta o meno" nel 2015 (RIPORTATO, [Rizzatti 2015](https://www.electronicdesign.com/technologies/eda/article/21801171/11-myths-about-hardware-emulation)); ZeBu "sotto un centesimo per porta" nelle configurazioni grandi (RIPORTATO, [SemiWiki 2026](https://semiwiki.com/eda/synopsys/368861-the-great-divide-a-tale-of-three-hardware-emulation-architectures/)). Per un chip da un miliardo di porte, a 1-2 centesimi, fa 10-20 milioni di $ (STIMATO, solo per l'ordine di grandezza; non è un listino). Quindi "costa milioni" è plausibile, ma **il prezzo vero non l'ho verificato**.
- **Contro**: costi enormi; Palladium chiede anche un impianto di raffreddamento ad acqua (RIPORTATO, SemiWiki 2026).
- Paragone: comprare il proprio datacenter invece di usare il cloud.

**Un fatto importante sulla tua domanda "Palladium non lo fa":** Palladium **usa già un'idea simile alla nostra**. È un emulatore "a processori": grandi schiere di processori semplici che calcolano il circuito in parallelo (RIPORTATO, SemiWiki 2026; su che chip stiano questi processori la fonte non lo dice, non verificato). Noi usiamo la stessa idea di fondo, ma su FPGA in affitto invece che in armadi da comprare. ZeBu invece usa FPGA commerciali e Veloce chip programmabili fatti in casa (RIPORTATO, stessa fonte).

### C. Chip messo direttamente sulla FPGA (Synopsys HAPS; FireSim e FireAxe)

Una **FPGA** è un chip che si può riprogrammare per diventare un altro circuito. Il chip da testare viene "stampato" sulla FPGA. HAPS è un prodotto a pagamento (prototipo). FireSim e FireAxe sono software gratis delle università che fanno lo stesso su FPGA affittate su AWS, con un modello esatto ciclo per ciclo; le FPGA però si pagano a ore. FireAxe divide un chip su più FPGA: 1,6 MHz con FPGA proprie, 1 MHz su AWS (RIPORTATO, [rapporto Berkeley](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2024/EECS-2024-220.html)). Gli autori di Lotus prendono una variante a 2 FPGA di questo tipo, stimata da loro a 800 kHz e chiamata "ottimistica", come riferimento (RIPORTATO, [Lotus](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf)).

- **Pro**: velocissimo, 20-50 MHz per SoC complessi (DICHIARATO, [Synopsys](https://www.synopsys.com/blogs/chip-design/rtl-debug-fpga-prototyping-challenges.html)).
- **Contro**: ogni nuova versione del chip richiede **ore di sintesi** per la FPGA (il build) (DICHIARATO, stessa fonte). A piena velocità si vedono migliaia di segnali per FPGA, non tutti; tutto lo stato si vede solo fermando l'orologio; aggiungere punti da osservare chiede una ricompilazione parziale (DICHIARATO, [Synopsys 1](https://www.synopsys.com/blogs/chip-design/rtl-debug-fpga-prototyping-challenges.html), [Synopsys 2](https://synopsys.com/blogs/chip-design/finding-hardware-bugs-faster.html)).
- Paragone: un build di ore a ogni commit. Veloce una volta pronto, scomodo per chi cambia il codice dieci volte al giorno.

### D. La ricerca (il nostro stesso metodo)

| Progetto | Cosa fa | Numeri |
|---|---|---|
| Manticore (EPFL) | 225 piccoli core su 1 FPGA | l'articolo dichiara 2,07× contro Verilator con più thread (RIPORTATO, [arXiv 2301.09413](https://arxiv.org/pdf/2301.09413)); la nostra media sulla sua tabella 3 è 1,58× il miglior Verilator, su chip piccoli (STIMATO) |
| Parendi (EPFL) | 5.888 core su chip Graphcore (un chip per l'intelligenza artificiale con migliaia di piccoli core) | su lr10, 4,13× il miglior Verilator con più thread (RIPORTATO, [Parendi](https://arxiv.org/pdf/2403.04714)) |
| Lotus (MIT, 2026) | 2.176 core su 8 FPGA collegate con fibre ottiche | 39,4× Verilator di media, su due chip dove Verilator va particolarmente male; sistema proprio da circa 86.000 $ (RIPORTATO, [PDF](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf)) |

## 5. Il nostro metodo, spiegato semplice

```
codice del cliente: Verilog oppure Chisel
   │  strumenti aperti, non modificati: circt-verilog legge il Verilog,
   │  firtool legge FIRRTL (il formato che esce da Chisel)
   ▼
FNX-IR: lista di operazioni semplici (il nostro formato)
   │  divisore: taglia la lista in pezzi
   ▼
centinaia di piccoli processori per FPGA, migliaia in tutto, su FPGA affittate (AWS F2)
   │  a ogni ciclo: calcolano → si scambiano i risultati → ciclo dopo
   ▼
risultato del test (e, più avanti, forme d'onda attorno all'errore)
```

1. Leggiamo il codice del cliente con strumenti aperti, **senza modificarli**.
2. Lo traduciamo nel nostro formato (FNX-IR): una lista di operazioni semplici.
3. Dividiamo le operazioni in pezzi e le diamo a tanti piccoli processori (in questa lezione "core" vuol dire uno di questi processori): centinaia per FPGA, migliaia in tutto.
4. I processori stanno su FPGA affittate su AWS. **Il motore sulla FPGA è sempre lo stesso**: quando il cliente cambia il chip, cambia solo il programma dato ai processori. Niente ore di sintesi a ogni modifica (obiettivo del piano, da dimostrare).
5. A ogni ciclo i processori calcolano, poi si scambiano i risultati, poi si passa al ciclo dopo.

Paragone web: Verilator è un server con pochi thread. Noi prendiamo lo stesso lavoro e lo dividiamo su migliaia di worker, con un passaggio di messaggi a ogni ciclo. Il punto debole è proprio il passaggio di messaggi: se è lento, i worker passano il tempo ad aspettare.

## 6. Dove ci posizioniamo, e perché

**Cosa vendiamo e a chi**: ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip (RISC-V, AI) che usano Verilator e non comprano emulatori.

| | Verilator | Prototipo FPGA | Palladium / ZeBu | **Fenvix** |
|---|---|---|---|---|
| Velocità su SoC grande | 0,33-9,27 kHz (RIPORTATO) | 20-50 MHz (DICHIARATO); FireAxe 1-1,6 MHz (RIPORTATO) | da centinaia di kHz a circa 1 MHz, numeri d'esempio (STIMATO) | stima di oggi su lr10 26,7-33,9 kHz; soglia minima 27,8 kHz; tetto 47 kHz con l'efficienza media di Manticore e senza scambi (tutto STIMATO, niente ancora misurato su FPGA) |
| Tempo per provare una modifica del chip | ricompilazione software (non misurato da noi) | ore di sintesi (DICHIARATO) | per Palladium più corto delle FPGA (RIPORTATO, [SemiWiki 2026](https://semiwiki.com/eda/synopsys/368861-the-great-divide-a-tale-of-three-hardware-emulation-architectures/)) | come un compilatore software: da dimostrare |
| Prezzo | gratis | hardware proprio o cloud | non pubblico; milioni plausibili (STIMATO) | a ore su AWS |
| Dentro la CI | sì | scomodo | non verificato | sì, è il prodotto |

In una frase: **la velocità di un emulatore non la raggiungiamo; vogliamo essere varie volte più veloci di Verilator, con la stessa comodità (da dimostrare) e a un prezzo a ore.** È il buco tra lo strumento gratis e lento e quello veloce da milioni.

Cosa rinunciamo (il compromesso): siamo molto più lenti di un emulatore e di una FPGA classica. In cambio, se lo dimostriamo: niente acquisto, niente ore di sintesi e un servizio che entra nella CI.

## 7. Dove siamo oggi

- **Fase 1 chiusa** (MISURATO): quattro chip RISC-V (RISC-V è un'architettura di processore aperta; PicoRV32 è un processore piccolo, Rocket uno più grande, in versione piccola, grande e a 64 core) girano nel nostro **interprete software su CPU**, con lo stesso stato di Verilator a ogni ciclo. Niente ha ancora girato su FPGA e nessuna velocità è misurata. Il Rocket a 64 core ha girato 300 cicli, senza programma. Limite dichiarato: su Rocket il confronto stretto (solo sui bit che non dipendono da valori non inizializzati) copre il 2-4% dei bit controllati ciclo per ciclo.
- **Velocità attesa su lr10** (STIMATO): l'"alternativa D" è il disegno migliore trovato finora: ogni FPGA copia un po' di logica in più per fare un solo scambio con le altre a ogni ciclo. Con lo squilibrio di lavoro misurato su Rocket grande (lr10 non l'abbiamo ancora fatto girare) dà 3,66× Verilator se uno scambio dura 2 microsecondi, 2,88× se dura 10. Ipotesi ancora aperte: lavoro diviso alla perfezione dentro ogni FPGA, e scambio che costa uguale anche con circa 14.000 bit per ciclo. Il tempo di uno scambio su F2 non è pubblicato: lo misuriamo in fase 3.
- **Rischio più grande**: le 8 FPGA su AWS si parlano solo attraverso la memoria del server (RIPORTATO, risposta di AWS in [aws-fpga issue 819](https://github.com/aws/aws-fpga/issues/819)), più lentamente delle fibre di Lotus, 200 nanosecondi (RIPORTATO, Lotus).

## 8. Dove non sono d'accordo con l'idea di partenza (da CEO)

- **Il metodo non è nostro.** Lo usano Palladium (su chip propri), Manticore, Parendi e Lotus. Questo **non chiude l'idea**: la scommessa è il prodotto, non l'invenzione. FPGA in affitto, strumenti aperti non modificati, niente sintesi a ogni modifica, servizio a ore dentro la CI. È lo "stile Olix" (il nome che usiamo per: stesso mercato già pagato da qualcuno, attacco su costo e comodità).
- **"Gli open source sono lenti" va detto meglio.** Verilator è lento soprattutto sui chip grandi. Sui chip piccoli spesso basta, e lì abbiamo poco da vendere (STIMATO). Il nostro cliente è chi ha un chip grande e non compra un emulatore.
- **"Palladium costa milioni"** è plausibile, ma il prezzo esatto non è pubblico: non l'ho verificato.

## 9. Piccolo glossario

- **RTL**: il codice sorgente del chip.
- **Ciclo / clock**: un battito dell'orologio del chip.
- **kHz / MHz / GHz**: mille, un milione, un miliardo di cicli al secondo.
- **SoC**: chip con più parti (processori, memorie, collegamenti) insieme.
- **FPGA**: chip riprogrammabile; su AWS si affitta a ore.
- **Sintesi**: trasformare il codice in porte logiche (il build; per le FPGA dura ore).
- **Tape-out**: mandare il disegno in fabbrica.
- **Forme d'onda**: registrazione di tutti i segnali nel tempo, per il debug.
- **Verilator**: il simulatore gratis più usato, il nostro termine di confronto.
- **lr10**: il SoC Rocket grande di riferimento; i numeri di Verilator su lr10 vengono dall'articolo di Parendi, noi non l'abbiamo ancora fatto girare.
- **Core**: qui, uno dei piccoli processori del nostro motore dentro la FPGA.
- **RISC-V, PicoRV32, Rocket, BOOM**: RISC-V è un'architettura di processore aperta; gli altri sono processori RISC-V aperti, dal più piccolo al più grande.
- **circt-verilog, firtool**: strumenti aperti che leggono il codice del chip (Verilog o FIRRTL da Chisel).

## Come è stata fatta

gstack `document-generate` (passo 4 "explanation" e passo 8 "quality self-review", letti da github.com/garrytan/gstack commit `f584113` e seguiti a mano), poi revisore esterno. Giri del revisore: 1 NON PULITO (1 ALTO, 6 MEDIO, 9 BASSO, tutti corretti); giro 2 non fatto (fermato da Mirco).
