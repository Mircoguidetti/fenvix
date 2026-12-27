# Direzione "software prima del chip": fonti, conti e limiti

27/12/2026. La risposta è in [RISPOSTA.md](RISPOSTA.md). Conti: `lab/rtl-fpga/direzione-pre-silicon/` (`calc.py`, rifatto in `calc.awk`; `compare.sh` controlla che le uscite siano uguali).

**Cosa vendiamo e a chi:** ore di simulazione di chip su FPGA in affitto, ad aziende che oggi pagano un simulatore (VCS) per test lunghi.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i conti, in due modi; i conteggi sui file del repository (aziende, test di OpenTitan); la documentazione di FireSim, letta nel suo repository (commit 880f875).
- **Letto con uno strumento che riassume le pagine:** le altre fonti web.
- **NON verificato:** la nostra velocità su una FPGA vera; la nostra velocità su OpenTitan (non abbiamo nemmeno una stima, il chip non è ancora passato dal traduttore); i giorni di lavoro, che sono stime mie senza una misura; se un cliente paga per questi test.
- **Non trovato:** il prezzo all'ora di un emulatore in cloud, il prezzo di HAPS, Protium e VCS.
- **"Nominano" non vuol dire "possiedono":** il conteggio delle aziende viene da annunci di lavoro e pagine pubbliche. Delle altre 70 aziende AI su 150 non c'è nessuna fonte, e una parte delle 80 viene da una ricerca fatta proprio sugli emulatori.

## 1. Cicli
| Lavoro | Cicli | Fonte |
| --- | --- | --- |
| Moltiplicazione di matrici piccola su Gemmini | 12.453 | MISURATO, nostro |
| I 26 test più lunghi di OpenTitan | 1,8-8,3 milioni | RIPORTATO: `lab/rtl-fpga/obiettivo-uvm/vcs_public.csv`, millisecondi simulati a 100 MHz |
| Programma CSRNG di OpenTitan | 20.555.994 | MISURATO: `../opentitan/RISULTATI-O1a.md` |
| ResNet50, una immagine, Gemmini 16×16 | 43,9 milioni | RIPORTATO: [Gemmini](https://ar5iv.org/abs/1911.09925), 22,8 immagini al secondo a 1 GHz |
| Accensione di Linux su un Rocket | 3.840.921.346 | RIPORTATO: [FireAxe](https://par.nsf.gov//servlets/purl/10520473) |
| Modello da 8 miliardi di pesi, una parola | 0,98-3,9 milioni | STIMATO: 8 miliardi di moltiplicazioni diviso 8.192 moltiplicatori (32 copie di Gemmini 16×16, il massimo che stimiamo in 8 FPGA), occupati al 100% o al 25% |

- **Velocità usate:** 109,8 kHz è l'obiettivo, 5,5 volte Verilator su lr10 con 8 FPGA; sulla carta siamo a 6,1 volte (STIMATO). Su un chip piccolo in una FPGA siamo a circa 74 kHz (STIMATO, Gemmini, compilatore vecchio): 1,5-1,7 volte Verilator a un thread. ResNet50 dura 6,7 minuti all'obiettivo, con 8 FPGA. Su una sola sarebbero 9,9, ma lì la memoria è un ottavo, circa 5 MB, e i pesi non ci starebbero. Emulatori 600-1.400 kHz (RIPORTATO, Palladium Z2, `../aziende-ai/ANALISI.md`).
- **Driver:** se il driver gira sul computer e tocca solo i registri del chip bastano pochi milioni di cicli (STIMATO, senza un conto: non conta l'attesa di ogni accesso fra computer e FPGA) e il caso regge, ma serve il collegamento del §3. Con Linux sul chip no: 9,7 ore a 109,8 kHz.
- **La memoria dei pesi:** 8 miliardi di pesi da un byte sono 8.000 MB, uno strato solo 250 MB, la nostra memoria interna circa 40 MB con 8 FPGA e circa 5 per ogni singola memoria (STIMATO: nei programmi di lr10 che danno la nostra velocità un core su 4 ha la memoria grande, `../big-memories/PIANO.md`; vanno tolte le memorie del chip). Con la memoria grande in tutti i core sarebbero 140, ma in una FPGA insieme al resto non ci sta (`../lane-circuit/RISULTATI.md`). Nemmeno uno strato ci sta. I 25 MB circa di ResNet50 (un byte per peso, dato noto) ci starebbero solo divisi in più memorie.
- **La compilazione conta.** Per lr10 dura 2.495 secondi (MISURATO), cioè 42 minuti: per un test da 16 secondi pesa quasi tutto. Conviene quando con lo stesso chip si provano molti programmi. I 26 test di OpenTitan messi in fila: 63,7 ore di VCS; 14 minuti a 109,8 kHz, più 42 di compilazione, cioè 56; il miglior Verilator (24,6 kHz, MISURATO) ne farebbe 62, più la sua compilazione, di pochi minuti. È un conto teorico: non tutti i 26 girano su Verilator. È un esempio di che cosa vorrebbe dire quella velocità, non una stima per OpenTitan. VCS inoltre può farli girare insieme, con più licenze.

## 2. L'altro motore
- **Quanto grande:** S2C dichiara 100 milioni di porte per una scheda con una VP1902 ([S8-100](https://riscv.org/blog/s2c-launches-prodigy-s8-100-series-100m-gate-fpga-prototyping-for-ai-and-hpc/)), da 18,5 milioni di celle; la FPGA di AWS ne ha 2,85 (DICHIARATO, `../concorrenti/VERIFIRE.md`). In proporzione 15,4 milioni di porte; circa 10,8 togliendo il 30% per la parte di AWS e i collegamenti (ipotesi). STIMATO.
- **Più FPGA:** su F2 le FPGA non si parlano direttamente ([AWS re:Post](https://repost.aws/questions/QUxDMcF1IKRTq5haqCzEUlsA/f2-pcie-peer-to-peer-fpga-fpga-connectivity)). FireAxe riporta 1,6 MHz con cavi, 1 MHz con il collegamento diretto di F1 e 26,4 kHz passando dal computer. Quest'ultimo è su F1, non su F2: con il nostro scambio (791-2.240 cicli del motore a 250 MHz, in simulazione) il tetto sarebbe 112-316 kHz (STIMATO, uno scambio per ciclo del chip). Resta scartata: è vicino al nostro obiettivo, vuole ore di sintesi a ogni modifica e lo scambio vero non è misurato.
- **Il nostro motore tiene meno chip:** 1,5-4,4 milioni di porte su una FPGA, 18-28 di tetto su 8 (STIMATO, `../capacita/CAPACITA.md`). In simulazione gira lr10 intero su 8 (`../lr10-v4-run/RISULTATI.md`), che chi l'ha scritto dà per 20 milioni di porte. Più di una sola FPGA dell'altro motore; su 8 FPGA l'altro ne terrebbe fino a circa 86 (tetto teorico). FireSim su più FPGA F2 non c'è ancora (`../concorrenti/VERIFIRE.md`), quindi lì il motivo del no non è FireSim: sono le ore di sintesi a ogni modifica, lo scambio mai misurato e il lavoro di dividere il chip, che non è nei 25-45 giorni. Il miliardo di porte è di chip Samsung per auto e telefoni (RIPORTATO): di un chip AI non c'è un numero pubblico.
- **FireSim 1.21** aggiunge il supporto "iniziale" ad AWS F2, dalla compilazione alla simulazione di un nodo solo (`CHANGELOG.md`). Dichiara "10s to 100s of MHz". Licenza libera, anche per uso commerciale. Limiti letti nei documenti: il Verilog entra solo come scatola dentro un progetto Chisel, con orologi che si possano fermare; ogni modifica al chip chiede alcune ore di costruzione.
- **Chi lo vende già:** VeriFire, un dipendente, su FPGA AWS (`../concorrenti/VERIFIRE.md`).

| Lavoro per farlo noi (STIMATO) | Giorni |
| --- | --- |
| Far entrare il SystemVerilog del cliente e fermare i suoi orologi | 8-14 |
| Memoria esterna, che ferma il chip quando aspetta | 6-10 |
| Collegamento con il computer, riusando il nostro programma | 3-5 |
| Costruzione con Vivado e chiusura dei tempi | 5-10 |
| Confronto con Verilator | 3-6 |
| **Totale** | **25-45** |

Soldi: 30-60 sintesi da 9-20 € (è il costo del nostro motore: per il chip di un cliente non è stimato), cioè 270-1.200 €; 100-200 ore di una FPGA a 1,98 $, cioè 198-396 $. Poi, per ogni cliente, l'adattamento del suo chip.

## 3. Che cosa manca al motore di oggi
| Pezzo | Giorni (STIMATO) | Serve per i test con firmware? |
| --- | --- | --- |
| Caricare un programma, lanciarlo, raccogliere il registro, confrontare con il modello del cliente | 3-5 | sì |
| Collegamento fra driver sul computer e bus del chip | 5-8 | no |
| Memoria esterna nella HBM della FPGA, con il motore che aspetta | 10-20, più qualche sintesi | no, se programma e dati stanno in circa 40 MB, tolte le memorie del chip |
| Più orologi, memorie da file, foto dello stato | già nel piano o fatti | sì |

Totale della direzione intera: 18-33 giorni. Un milione di cicli al secondo con questo motore non si raggiunge: su 8 FPGA lo impedisce lo scambio, su una i circa 3.400 cicli del motore per ogni ciclo del chip. I 3-5 giorni valgono a prodotto finito: oggi OpenTitan non è ancora passato dal traduttore, per memoria, e una FPGA vera non è mai stata usata. Un programma caricato e lanciato da un test UVM ha già girato, nel modello, su un chip piccolo (`../uvm-memory-write/RISULTATI.md`).

## 4. Soldi
| Dato | Valore | Fonte |
| --- | --- | --- |
| Emulatore, configurazione di partenza | circa 1 M$ | RIPORTATO, Arteris 2020, `../mercato/` |
| Emulatore per un miliardo di porte | da 2,5 a 50 M$, le fonti non sono d'accordo | STIMATO, `../mercato/emulatori/EMULATORI.md` §2 |
| Programmi per un Palladium | 2-5 M$ l'anno | RIPORTATO, `../mercato/` |
| Mercato dell'emulazione | oltre 1,5 miliardi di $ | RIPORTATO, SemiAnalysis |
| 100 licenze di simulatore sempre accese | 0,3-2,2 M$ l'anno | STIMATO, `../obiettivo-uvm/COSTO-CLIENTE.md` |
| Aziende AI fuori dalla Cina | 150, di cui 80 con una fonte | CONTATO, `gruppi-per-azienda.csv` |
| di queste 80 | 58 emulatore o prototipo FPGA; 61 UVM o simulatore a pagamento; 43 tutti e due | CONTATO |

- **Esempi:** Etched usa 16 ZeBu Server 5, con 40 sviluppatori software. SimpleMachines, piccola, ha affittato un Veloce a blocchi per provare il compilatore ([SemiWiki](https://semiwiki.com/eda/290220-emulation-as-a-service-benefits-new-ai-chip/)). L'affitto quindi esiste già, e lo fanno i grandi. Il suo caso non è nel conto delle 80.
- **Per lo stesso test l'emulatore costa circa 0,01-0,16 volte noi** (STIMATO: test della taglia di lr10 su un emulatore pieno di altri lavori; è lo 0,002-0,04 di `../mercato/emulatori/EMULATORI.md`, riportato da 27,8 a 109,8 kHz).
- **Contro VCS non è misurato:** su Gemmini i rapporti pubblici ci danno da 0,28 a 7,3 volte il simulatore a pagamento (`../obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md`).
- **Quanto resta a noi:** a 23 $ l'ora meno 15,84 di AWS restano 7,16 $. Per un milione di dollari l'anno servono circa 140 mila ore vendute, cioè 16 macchine accese giorno e notte. Vale per tutte e due le direzioni: il prezzo non è ancora deciso.

## 5. Il criterio sui test, e le direzioni scartate
**Criterio: fra i test del piano, da 4 a 8 ore con VCS, prima quelli in cui sul chip gira un programma e il banco lavora poco.** `COSTO-CLIENTE.md` §5 lo consigliava già. Non tocca le condizioni di lancio (5,5 volte Verilator il motore; 4 volte Verilator e 5 volte VCS con il banco).

Risparmio su un test che qualcuno aspetta, 8 FPGA, una compilazione per test, contro il simulatore a pagamento di oggi con il banco di oggi. STIMATO, stesso modello e stessi prezzi di `COSTO-CLIENTE.md`, rifatto in due modi. Suppone un motore 5,5 volte il simulatore del cliente: 5,5 è l'obiettivo contro Verilator, contro VCS non è misurato.

| Test da 8 ore | Volte, tutto compreso | Lancio alle 9 | In media sulla giornata |
| --- | --- | --- | --- |
| Banco quasi nullo | 5,5 | 47-49% in meno | 10-18% in meno |
| Banco al 20%, com'è | 2,9 | 7-11% in meno | 37-51% in più |
| Banco al 20%, alleggerito 4 volte | 5,1 | 43-46% in meno | 5-14% in meno |
| Banco al 50%, com'è | 1,7 | 45-52% in più | 113-135% in più |
| Banco al 50%, alleggerito 4 volte | 4,6 | 38-41% in meno | da 7% in meno a 3% in più |

- Con il banco quasi nullo, un test da 4 ore dà 38-41% e 25-30%; uno da 2,25 ore 24-28% e 18-23%.
- **Condizione di lancio.** `COSTO-CLIENTE.md` confronta con un simulatore che usa gli stessi pacchetti nostri: lì 5,1 e 4,6 diventano circa 4 e 2,8. Per vendere sul chip grande servono almeno 5 volte VCS: con quella regola passa solo il banco quasi nullo.
- **Alleggerire di 4 volte è un'ipotesi.** Il primo dato misurato va da 10-20 volte a 1,6 con la regola prudente (`COSTO-CLIENTE.md` §5). Con un banco che risponde a ogni ciclo dal computer si scende a 1,4-1,8 volte Verilator, e 131 dei 204 piloti pubblici contati dipendono dal ciclo prima (`../reactive-bench/RISULTATI.md`).
- **Test da 2 ore: non sono i nostri.** Per risparmiare un terzo servono 6,3-7,0 volte su 8 FPGA e 3,1-3,4 su una (`../obiettivo-uvm/VELOCITA-SIMULATORI-A-PAGAMENTO.md`).
- **Più programmi sullo stesso chip aiutano solo se l'ingegnere li prova uno alla volta e aspetta.** Con dieci programmi per compilazione, a 2,25 ore e 5,5 volte, il risparmio arriva a circa metà (53-55% se ogni lancio parte alle 9). Lanciati insieme alle 9 costano di più con noi: 291-300 $, contro 225-273 $ con una licenza VCS e 70-118 $ con dieci.
- **Se il chip sta in una FPGA** (2,25 ore, 4 volte): 39-41% alle 9, 34-37% in media. Ma con il nostro motore vuol dire 1,5-4,4 milioni di porte, e lì contro VCS le stime vanno da 0,28 a 7,3 volte.

**OpenTitan** dice che i test più lunghi di un chip possono essere programmi, non che ci siano clienti per noi:
- 24 dei 26 test più lunghi sono programmi; 12 su 26 hanno il banco semplice, che carica e aspetta la fine (`../opentitan/PIANO.md` §5).
- I due programmi misurati, compilati per Verilator, durano 3 e 14 minuti: meno della nostra compilazione, lì perdiamo a qualunque velocità (`../opentitan/PIANO.md` §6). Non vuol dire che Verilator batte VCS: le ore di VCS comprendono il banco UVM e la copertura (`../opentitan/RISULTATI-O1a.md`). Per gli altri non c'è una misura: con i cicli di VCS sarebbero 1-6 minuti, ma lo stesso programma in Verilator ne ha fatti da 1,4 a 5,5 volte tanti.
- 178 programmi su 221 dichiarano di girare anche su Verilator. La scheda FPGA del progetto va a 24 MHz ([documenti](https://opentitan.org/book/sw/device/tests/index.html), [codice](https://opentitan.org/gen/doxy/device__fpga__cw310_8c_source.html)). Perché li tengano anche in VCS la pagina non lo dice.
- **Due test stanno nella finestra di 4-8 ore,** e in tutti e due gira un programma: `chip_sw_uart_tx_rx_bootstrap` (5,8 ore, il banco comanda la UART) e `chip_sw_inject_scramble_seed` (4,2 ore). Il secondo è dichiarato solo per l'ambiente UVM (`sw/device/tests/sim_dv/BUILD` di OpenTitan, commit 9f20940d): è il candidato migliore da pesare, ma ha una sequenza sua: non è fra i 12 con il banco semplice. "Non preparato per Verilator" non vuol dire "impossibile con Verilator".
- **Manca la prova che conta:** un test da almeno 4 ore, con un programma sul chip e un banco leggero misurato, che Verilator non può fare. Samsung parla di tratti da 2-10 ore, senza dire se sono programmi (`COSTO-CLIENTE.md` §3).

| Scartata | Perché |
| --- | --- |
| Prove notturne di compilatori e pezzi di modello | di notte nessuno aspetta: sotto 5,55 volte si perde anche a prezzo zero (`COSTO-CLIENTE.md`). Per i compilatori molti usano un modello funzionale, non il circuito: Tenstorrent ha `ttsim` |
| Prove di guasto, copiando il chip con difetti diversi | esistono simulatori di guasti che ne provano molti insieme; non ho un numero che dica che vinciamo |
| Simulazione dopo la sintesi, a livello di porte | le operazioni si moltiplicano e servono i valori sconosciuti, che il motore non ha |

## 6. Le frasi di ChatGPT, controllate
| Frase | Esito |
| --- | --- |
| Verifica del circuito, prova del software e prova insieme sono lavori diversi | **vera:** Synopsys e Cadence vendono macchine diverse |
| Le startup AI hanno bisogno di provare il software prima del chip | **vera:** Etched, [Skymizer](https://www.synopsys.com/blogs/chip-design/ai-accelerator-ip-development.html), SimpleMachines |
| Il concorrente può essere la FPGA interna del cliente, Protium o HAPS | **vera:** 24 delle 80 nominano un prototipo su FPGA |
| Synopsys dice che il compilatore AI va riprovato a ogni modifica dell'hardware | **non trovata** nelle pagine Synopsys lette ([una](https://www.synopsys.com/blogs/chip-design/bumblebee-moment-ai-silicon.html), [due](https://synopsys.com/blogs/chip-design/software-defined-hardware-assisted-verification.html) e altre due sull'emulazione); può stare altrove |
| "Non può provare compilatore e software prima del chip" è il problema migliore per noi | **non dimostrata, e i dati sono contro:** 58 su 80 nominano già uno strumento, e per quel lavoro servono circa 10 volte la nostra velocità |
| Chiedere a 10 responsabili prima di scrivere altro codice | buon consiglio, ma va contro la regola di Mirco (dai clienti solo con il prodotto in mano). Per questo il fatto che cambia la scelta si raccoglie dopo |

## 7. Revisioni
gstack: `gstack/01-plan-ceo-review.md`. Revisori esterni: `gstack/02-revisore-esterno.md`.
