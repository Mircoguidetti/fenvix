# Piano di costruzione: simulatore di chip "spaziale" su FPGA affittate (14/12/2026)

## Cosa ha verificato / cosa NON ha verificato

- **Verificato** (memo `docs/memos/rtl-fpga-verifica-14-12.md`, 5 giri di revisore esterno): velocità di Manticore,
  Parendi e WaferSim dalle tabelle degli articoli; prezzi AWS F2 dal listino pubblico; tetti della fase 2
  (`lab/rtl-fpga/script/tetti_fase2.py`, rifatto in awk); il kit AWS per F2 supporta Vivado 2024.1-2025.2 e l'AMI per
  sviluppatori FPGA è "free-to-use" [fonte: awsdocs-fpga-f2]; nell'f2.48xlarge ogni socket CPU è collegato a 4 FPGA
  [fonte: guida AWS F2].
- **NON verificato:** se le 8 FPGA di f2.48xlarge si parlano direttamente o solo passando dalla CPU (la guida AWS non
  lo dice; da misurare in fase 3); prezzi degli emulatori e quanto pagherebbe un cliente (non pubblici); le durate
  delle fasi (stime mie, sezione 5); il clock e le risorse che la shell AWS lascia al nostro circuito; se Vivado sull'AMI ha licenza per la VU47P senza costi (l'AMI è gratuita, la
  licenza non è scritta).

## 0. Regola di Mirko sulle spese (14/12/2026, sopra a tutto il resto)

Tutto quello che si può fare gratis non si fa su AWS. AWS (o qualsiasi spesa) si usa solo quando un passo è
dimostrato impossibile gratis, e ogni richiesta di spesa dice perché non si può fare gratis (cosa è stato provato e
cosa non ha funzionato). Prima di ogni spesa si controllano i crediti gratuiti (per esempio AWS Activate per
startup) e si chiede il sì di Mirko.

## 1. Cosa vendiamo e a chi

Un servizio a ore che fa girare la simulazione RTL di un chip (Verilog/SystemVerilog) molto più veloce di Verilator,
dentro la CI di chi progetta chip. Cliente: startup di chip (RISC-V, AI, auto) da 10 a 200 ingegneri che oggi usano
Verilator e non comprano emulatori. Chi decide: il responsabile della verifica.

## 2. Il criterio di successo (corretto rispetto al memo di verifica)

Il memo misurava "costare meno di Verilator su CPU". Il coordinatore propone "il cliente compra velocità". Sono
d'accordo **a metà**, e il piano usa due misure:
1. **Test lungo (un test alla volta, per esempio far partire Linux sul chip):** conta il tempo. Verilator qui non si
   può accelerare all'infinito comprando più CPU: un test usa al massimo i core di una macchina (Parendi lr10: 20,6×
   con 28 thread sul server migliore). Misura: **velocità contro il miglior Verilator multithread**, sullo stesso SoC.
2. **Regressione (migliaia di test corti):** qui il cliente può già comprare velocità con più CPU in cloud, quindi il
   prezzo per test conta. Misura: **costo per test contro Verilator su CPU in cloud**. Obiettivo: non oltre 2 volte la
   CPU (il cliente paga un po' di più perché i risultati arrivano prima); il pareggio del memo (1 volta) è il caso
   migliore, non la soglia.
Il prezzo contro un emulatore commerciale è il tetto di prezzo che il cliente accetta, ma i prezzi degli emulatori
non sono pubblici: **NON VERIFICATO**, si usa solo come argomento di vendita, non come soglia.

Obiettivo del prodotto da mostrare: sul SoC grande di riferimento, **almeno 3× il miglior Verilator multithread** nel
test lungo (Parendi su IPU fa 4,13× il miglior multithread su lr10: 38,24 contro 9,27 kHz) e costo per test non oltre
2× la CPU nella regressione. Su lr10 il 3× vuol dire 27,8 kHz: il tetto stimato su 8 FPGA è 47 kHz con l'efficienza
media, quindi l'obiettivo regge se la comunicazione tra FPGA e le altre perdite si mangiano meno del 41%.
[deciso da Claude, da rivedere]

## 3. Cosa costruiamo (architettura)

```
 progetto del cliente (SystemVerilog)
        |
        v
 [1 frontend]  base A: Parendi (Verilator modificato, LGPL-3.0: legge già i SoC Rocket grandi e li divide
        |                in migliaia di pezzi per i core dell'IPU)
        |      base B, di riserva: circt-verilog (slang) -> IR di CIRCT (WaferSim usa il suo Arcilator)
        v
 [2 compilatore nostro]  prende i pezzi, li assegna ai core della FPGA, genera le istruzioni del nostro core,
        |                 programma gli scambi tra core (stile Manticore: tutto deciso prima, niente attese)
        v
 [3 motore]  griglia di piccoli processori nostri su FPGA VU47P, 1 o 8 FPGA (f2.6xlarge / f2.48xlarge)
        |     istruzioni nella memoria interna (BRAM+URAM 42,6 MB per FPGA), resto dalla HBM
        v
 [4 runtime]  programma sulla CPU dell'istanza: carica, avvia, legge i risultati, gestisce $display e test
        |
        v
 [5 servizio]  riga di comando + azione per GitHub/GitLab CI, conteggio delle ore
```

Perché la base A: Parendi ha già risolto la parte che a Manticore mancava (leggere e dividere SoC grandi: lr10 e sr15
in 5.888 pezzi). La licenza è LGPL-3.0, non AGPL: non ha la clausola sui servizi in rete, quindi un servizio che non
distribuisce il programma non deve pubblicare il codice (lettura mia della licenza, non di un legale).
Va sostituita solo la parte che genera codice per l'IPU. Rischio: si compila con l'SDK Graphcore Poplar 3.3; se non è
più scaricabile o non serve per la sola parte di divisione, si passa alla base B (fase 1 lo verifica).
[deciso da Claude, da rivedere]

Prima del motore vero su FPGA c'è un **modello software del motore** (simulatore ciclo per ciclo della griglia di
processori, in C++), che dà i primi numeri gratis e controlla che il risultato sia identico a Verilator.

## 4. Fasi, traguardi e soglie di stop

| Fase | Cosa | Traguardo misurabile | Soglia di stop | Durata stimata | Costo |
|---|---|---|---|---|---|
| 0 | Piano e passaggio (questo file) | piano approvato | - | 1 giorno | 0 |
| 1 | Banco di prova **a 0 €, su questa macchina** (4 core, 15 GB): chip RISC-V piccoli e medi (PicoRV32, Rocket piccolo, il SoC Rocket più grande che ci sta), simulati con Verilator; Parendi capace di dividerli (base A; l'SDK Poplar 3.3 vuole Ubuntu 20.04: serve un container, ma Docker qui è installato e spento, e avviarlo chiede il sì di Mirko), altrimenti circt-verilog (base B). Strumenti compilati da sorgente in una cartella del progetto, senza pacchetti di sistema; se serve un pacchetto di sistema, si chiede il sì. Il SoC grande (fino a 55 GiB per Parendi e 1.043 GiB per Verilator, Parendi tab. 2) non è in fase 1 | i design piccoli e medi divisi in pezzi da almeno una base, con lo stesso risultato di Verilator | se nessuna base legge nemmeno i SoC medi: decisione di Mirko | 2 settimane | 0 € |
| 2 | Compilatore + modello software del motore, **a 0 €** su questa macchina | stesso risultato di Verilator ciclo per ciclo; **primo numero** sui SoC piccoli e medi: cicli-motore per ciclo RTL e velocità stimata a 250-475 MHz; per il SoC grande si usano i numeri di Verilator già pubblicati da Parendi | se la stima su 8 FPGA sta sotto 3× il miglior Verilator multithread: stop e decisione di Mirko | 4-6 settimane | 0 €. Un SoC grande (fino a 1.043 GiB per Verilator) solo se la stima sui medi non basta: allora si chiede, con il motivo |
| 3 | Core del motore in RTL, sintesi per VU47P, prova su 1 FPGA | motore su f2.6xlarge, PicoRV32 e Rocket piccolo con lo stesso risultato di Verilator, frequenza misurata | core × MHz per FPGA sotto il valore che serve per il 3×, ricavato dall'efficienza misurata in fase 2: core × MHz ≥ 3 × (miglior Verilator MT in kHz) × (istruzioni per ciclo RTL in milioni) / 8. Esempio lr10 con l'efficienza media: ≥ 112.000 (per esempio 300 core a 375 MHz). Sotto: rivedere il core prima di spendere per la fase 4 | 5-7 settimane | 264 $ (da approvare) |
| 4 | 8 FPGA e SoC grande | SoC grande su f2.48xlarge, misura della comunicazione tra FPGA, **numero vero** contro Verilator | sotto 3× il miglior Verilator multithread: stop e decisione di Mirko | 4-6 settimane | 604 $ (da approvare) |
| 5 | Test veri: supporto ai testbench (driver in Verilog, $display, $finish, memorie da file, un primo sottoinsieme di DPI) | riscv-tests e un benchmark che girano sul SoC grande da riga di comando | - | 3-4 settimane | 158 $ |
| 6 | Prodotto da mostrare: servizio con riga di comando, azione CI, pagina con i numeri | un estraneo carica un design pubblico e ottiene il risultato e il tempo | - | 3 settimane | 158 $ + dominio |

**Totale: circa 5-6 mesi** dal sì sul piano al prodotto da mostrare ai clienti (fasi 1-6: 21-28 settimane).
**Primo numero (fase 2): circa 6-8 settimane, a 0 €.**
**Spesa AWS stimata: circa 1.185 $** (900-1.600 $), solo nelle fasi 3-6 e solo per i passi che non si possono fare
gratis; prima si cercano i crediti gratuiti (sezione 0 e 6).

## 5. Perché queste durate (responsabilità della stima)

- Il pezzo più lungo è il compilatore (fase 2): Manticore ha impiegato un dottorato, ma il frontend (CIRCT) e il
  partizionamento (algoritmi pubblici, KaHyPar in Parendi) esistono già. Stima 4-6 settimane per un compilatore che
  funziona sui 3 design, non per uno completo.
- Il core in RTL (fase 3) è piccolo (Manticore: 545 LUT per core, app. A.7), ma la chiusura dei tempi su una FPGA
  grande è lenta: ogni sintesi dura ore. Le 5-7 settimane sono soprattutto attese di sintesi e prove.
- Le stime valgono per un lavoro fatto da Claude con Mirko che approva i passi; se i giri di revisione sono 3-5 per
  passo (come nella verifica), le durate vanno verso il valore alto.
- Rischio di sottostima più grande: il supporto ai testbench reali (fase 5) e il DPI. Lì le aziende grandi hanno
  messo anni; noi ne facciamo un sottoinsieme.

## 6. Costi (stime, ogni spesa con il sì di Mirko)

Prezzi dal listino AWS (USA, letto il 14/12/2026): sintesi Vivado su m7i.4xlarge (16 vCPU, 64 GiB) 0,8064 $/h;
f2.6xlarge 1,98 $/h; f2.48xlarge 15,84 $/h. Le ore sono stime mie. `lab/rtl-fpga/script/costi_piano.py`, rifatto in
`lab/rtl-fpga/script/costi_piano_awk.sh`.

| Fase | Uso stimato | Costo |
|---|---|---|
| 1-2 | niente: tutto su questa macchina. Solo se un SoC grande si dimostra indispensabile: r7i.8xlarge (256 GiB, 2,1168 $/h), 60 h = 127,01 $, da chiedere con il motivo | 0 $ |
| 3 | 30 sintesi da 6 h + 60 h di f2.6xlarge | 263,95 $ |
| 4 | 20 sintesi da 8 h + 30 h di f2.48xlarge | 604,22 $ |
| 5 | 40 h di f2.6xlarge + 5 h di f2.48xlarge | 158,40 $ |
| 6 | 10 h di f2.48xlarge per demo e prove | 158,40 $ |
| **Totale** | | **1.184,98 $** fasi 3-6 (diciamo 900-1.600 $), meno i crediti gratuiti che si ottengono |

Perché le fasi 3-6 non si possono fare gratis: servono una FPGA VU47P vera (solo su F2, nessuna offerta gratuita
trovata finora) e la sintesi Vivado per quella FPGA. Prima di spendere, in fase 3: (1) il core si prova gratis in
simulazione con Verilator su questa macchina; (2) si controlla se la sintesi gira su una macchina gratuita; (3) si
chiedono i crediti gratuiti. AWS solo per quello che resta.

Lo storage del progetto Claude è pieno: immagini FPGA e risultati grossi vanno su S3 (costo a parte, piccolo) o
fuori dal repo; nel repo solo file piccoli.

## 7. Rischi principali

1. **Comunicazione tra le 8 FPGA** (fase 4): se passa solo dalla CPU, un ciclo RTL costa almeno un viaggio PCIe e il
   tetto di 47 kHz scende molto. NON VERIFICATO. Ripiego: SoC che stanno in 1 FPGA (memoria interna 42,6 MB = circa
   5,3 M istruzioni da 8 byte) e più FPGA usate per test diversi in parallelo. Il ripiego **non raggiunge l'obiettivo
   su lr10**: su 1 FPGA il tetto è 16,84 kHz (1,82× il miglior multithread) con l'efficienza migliore e 2,14 kHz con
   quella media; vale solo per SoC medi.
2. **Efficienza del compilatore:** da 1,71 a 6,29 cicli per istruzione x86 nei benchmark di Manticore; decide se un
   SoC grande sta o no. Si misura in fase 2, prima di spendere.
3. **Testbench dei clienti** in C++/DPI (il flusso normale di Chipyard usa molto il DPI): senza, il prodotto vale solo
   per test sintetizzabili. Fase 5 ne copre un sottoinsieme.
4. **Concorrenza:** VeriFire (FPGA su AWS, chip messo direttamente sulla FPGA), FireSim gratuito, GEM/Jacquard su
   GPU (5-40× dichiarati, Apache-2.0, nessuna sintesi FPGA). GEM è l'alternativa più pericolosa: stesso cliente,
   hardware più comune. Il nostro vantaggio da dimostrare: compilazione in minuti invece di ore e chip più grandi di
   una FPGA. In fase 4 il nostro numero va messo accanto a quello pubblicato da GEM sugli stessi tipi di design.
5. **Nessun cliente sentito prima di 5-6 mesi di lavoro:** è la scelta di Mirko (parla con i clienti con il prodotto in
   mano). Il rischio è costruire per un bisogno sbagliato; lo riducono le soglie di stop sui numeri, non sulla domanda.
6. **Clock della shell AWS:** la shell dà al nostro circuito un clock di 250 MHz [fonte: specifica della shell AWS,
   letta dal revisore, non da me]; frequenze più alte richiedono un clock generato da noi. I tetti usano 475 MHz e
   tutta la VU47P: sono ottimisti.
7. **Licenza Vivado per VU47P** sull'AMI: da verificare in fase 3 prima di spendere.
8. **Durata:** stima mia; se una fase supera la durata alta del 50%, lo dico a Mirko con il motivo.

## 8. Cosa NON fa questo piano

- Non contatta clienti né aziende (Mirko parla con i clienti solo con il prodotto in mano, fase 6).
- Non copre SystemVerilog completo, UVM, timing, più domini di clock (dopo la fase 6).
- Non sceglie il prezzo di vendita (decisione di Mirko, dopo i numeri della fase 4).

## 9. Revisione

Vedi `docs/rtl-fpga/PIANO-revisione.md`.
