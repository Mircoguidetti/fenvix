# Direzione valutata da zero: fonti, conti e limiti

27/12/2026. La risposta è in [RISPOSTA.md](RISPOSTA.md). Conti: `lab/rtl-fpga/direzione-da-zero/` (`calc.py`, rifatto in `calc.awk`; `compare.sh` controlla che siano uguali). Le ricerche di prima sono in `../direzione-pre-silicon/` e `../mercato/`: qui c'è solo il nuovo.

**Cosa si venderebbe e a chi:** l'uso a tempo del chip del cliente su FPGA nel cloud, ad aziende di chip AI che devono provare il software prima di produrlo.

**Regola di Mirco:** il nostro motore non conta né a favore né contro. Entra solo nel §6 e nelle date per riguardarla. Dove un vantaggio di VCS dipende dal tipo di motore, è scritto.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i conti, in due modi; i conteggi sui file del repository.
- **Letto con uno strumento che riassume le pagine:** tutte le fonti web. I documenti di S2C per la borsa sono in cinese e letti solo in parte.
- **NON verificato:** quanti chip ci stanno davvero in una FPGA (stima da un solo tipo di circuito, Gemmini); i giorni di lavoro; lo stato di tutte le aziende. Tolte quelle che il censimento del progetto segna come comprate, chiuse o passate ad altri, più otto aggiunte in `gone.txt`: LeapMind, GrAI Matter Labs, Perceive, GreenWaves (in liquidazione), Ventana, Kinara, NeuroBlade e SimpleMachines. Non ho controllato le altre una per una: i conteggi sono "circa". Per alcune piccole, come Gyrfalcon, Eta Compute e AlphaICs, non ho trovato una notizia chiara.
- **Non trovato:** un'azienda che spieghi perché non usa FireSim; clienti, prezzi e taglia massima di Oboe e Zero ASIC; il prezzo di un emulatore in affitto; un'azienda che dica quanto pagherebbe.

## 1. Quanto è grande un chip AI, in FPGA
- **Il passaggio:** Gemmini 16×16 con il suo processore ha 256 moltiplicatori e 0,46-0,60 milioni di porte (STIMATO, `../capacita/CAPACITA.md`). A 1 GHz sono 0,51 TOPS. Una FPGA di AWS tiene circa 10,8 milioni di porte (STIMATO, `../direzione-pre-silicon/DETTAGLI.md` §2): 9,2-12,0 TOPS.
- **Il minimo provato da altri:** otto Gemmini su una FPGA AWS della generazione prima, cioè 4,1 TOPS (RIPORTATO, [MoCA](https://arxiv.org/pdf/2305.05843)). Con questo numero in una FPGA starebbero 2 aziende, in otto 5 e in più di otto 3. Con il limite di 9,2 TOPS sono 3, 6 e 1; con 12,0 sono 4, 5 e 1. Da qui i "da... a" di RISPOSTA.
- **Otto FPGA:** 74-96 TOPS è il conto per otto, senza perdere niente nel dividere il chip. È un tetto. Su AWS le FPGA non si parlano direttamente, e questo rallenta molto.
- **Non contati:** la memoria del chip, i numeri "sparsi" di alcuni venditori, un orologio diverso da 1 GHz.
- **I chip di domani saranno più grandi.** Questi sono già usciti (Expedera vende progetti in licenza, non chip).

| Azienda | Chip | TOPS dichiarati | Dove sta | Nella scheda da 100 milioni? |
| --- | --- | --- | --- | --- |
| Kneron | KL520 | 0,35 | una | sì |
| Expedera | Origin E1 (progetto in licenza) | 1 | una | sì |
| MemryX | MX3 | 5, in virgola mobile: occupa più spazio, posto incerto | una | sì |
| Mobilint | REGULUS; ARIES | 10; 80 | una; otto | sì |
| Hailo (comprata da Microchip) | 8L; 8 | 13; 26 | otto | sì |
| Blaize | 1600 | 16 | otto | sì |
| DeepX | DX-M1 | 25 | otto | sì |
| SiMa.ai | Modalix | 50 | otto | sì |
| EdgeCortix | SAKURA-II | 60 | otto | sì |
| Axelera AI | Metis, 4 blocchi | 214 | più di otto; un blocco solo in otto | no; un blocco solo sì |

TOPS DICHIARATI dai produttori. La fonte di ogni riga è in `chips.txt`: [awesome-npu](https://pleahmacaka.github.io/awesome-npu/), [Expedera](https://www.expedera.com/products-overview/) e, per REGULUS, [LibreYOLO](https://www.libreyolo.com/articles/edge-ai-npu-companies-computer-vision). Nel conto per azienda vale il chip più piccolo. Con la scheda da 100 milioni di porte: 86-111 TOPS.

**Chip per data center:** il primo Groq ha 26,8 miliardi di transistor; tolta la memoria sono circa 3,9 miliardi di porte, 364 FPGA (STIMATO). Etched ha usato 16 emulatori ZeBu. Queste aziende possono provare un pezzo, non il chip intero.

**Le aziende (CONTATO, `calc.txt`):** 150 aziende AI fuori dalla Cina; 108 senza grandi gruppi e senza quelle comprate o chiuse; di queste 28 fanno chip per dispositivi o progetti in licenza, cioè "chip piccoli". Lo stesso filtro vale per le due strade:

| | Con una fonte | Nominano emulatore o FPGA | Nominano UVM o un simulatore a pagamento | di cui il simulatore per nome |
| --- | --- | --- | --- | --- |
| Indipendenti, 108 | 53 | 35 | 44 | 11 |
| Chip piccoli, 28 | 13 | 6 | 10 | 3 |

UVM è un metodo di prova, non un prodotto: che chi lo usa abbia quasi sempre un simulatore a pagamento è un'ipotesi (`../mercato/MERCATO.md` §3). Contando solo i nomi, il confronto si rovescia: 35 contro 11.

Limite delle etichette: qualche azienda piccola è segnata in altro modo (Mosaic SoC, Acrab, Articron, femtoAI) e non è fra le 28; fra le 108 ci sono anche aziende solo in parte AI (Codasip, Akeana, Bitfury, Chain Reaction).

Nominare non vuol dire avere, e non nominare non vuol dire non avere: Quadric non nomina FPGA negli annunci, ma ne usa una (§2), e BrainChip pure: con loro sarebbero 37 e 8. La colonna dei simulatori non è stata completata allo stesso modo. Una parte delle fonti viene da una ricerca fatta proprio sugli emulatori.

## 2. Che cosa usano e quanto spendono

| Strada | Prezzo | Fonte |
| --- | --- | --- |
| Scheda S2C con una VP1902, licenza Vivado e programmi (uno dei quali per un anno solo) | 88.500 $ negli Stati Uniti, 84.500 altrove, offerta a tempo | DICHIARATO, [S2C](https://www.s2cinc.com/asic-to-fpga-turnkey-prototyping-bundle--limited-time-84.5k-usd!.html); 100 milioni di porte per FPGA, [S2C](https://riscv.org/blog/s2c-launches-prodigy-s8-100-series-100m-gate-fpga-prototyping-for-ai-and-hpc/) |
| Sistemi di prototipi in Cina | alcune centinaia di migliaia di yuan, pochi sopra un milione | DICHIARATO, [S2C, risposte alla borsa](http://qxb-pdf-osscache.qixin.com/AnBaseinfo/48087d254374266a8cdeec3ed4f3a2c9.pdf) |
| Scheda fatta in casa | 6-9 mesi di lavoro | DICHIARATO da chi vende l'alternativa, [Siemens](https://blogs.sw.siemens.com/hardware-assisted-verification/2025/03/14/fpga-based-prototyping-to-build-or-to-buy-that-is-the-question/) |
| Emulatore | da circa 1 milione di $ | RIPORTATO, `../mercato/emulatori/EMULATORI.md` |
| Emulatore in affitto | non pubblico. Synopsys scrive "90% cost savings" per NeuReality, senza dire rispetto a che cosa: non usato | |
| Modello scritto in software | non trovato; 69 strati su 82 entro il 10% del circuito vero | RIPORTATO, `../direzione-pre-silicon/PUNTI-APERTI.md` §1 |
| FPGA di AWS in affitto | 1,98 $ l'ora una, 15,84 otto | RIPORTATO |
| FireSim | gratis, più le FPGA | |

- **Startup che hanno già pagato un servizio così, la prova migliore a favore:** SiMa.ai ha iniziato con l'emulatore in affitto e poi se n'è presa uno ([Synopsys](https://www.synopsys.com/blogs/chip-design/cloud-ai-chip-emulation.html)); NeuReality era pronta in "a couple of weeks" ([Synopsys](https://www.synopsys.com/success-stories/neureality-accelerating-ai-chip-tape-out-with-cloud-based-emulation.html)); SimpleMachines ha mostrato il modello a un possibile cliente e questo ha aiutato a trovare i fondi, prima di chiudere nel 2021 ([il fondatore](https://karu.sites.cs.wisc.edu/wiki/index.php/Main/SimpleMachinesWikiPage)), con 1-2 mesi per portarci il chip contro circa 6 per un prototipo su FPGA ([Tech Design Forums, 2020](https://www.techdesignforums.com/?p=9940)). Tutto DICHIARATO da chi vende. Il limite: hanno scelto venditori grandi, e i chip di NeuReality e SimpleMachines non sono piccoli.
- **Il punto a favore dell'affitto di FPGA:** con 88.500 $ si pagano ad AWS 5.587 ore di otto FPGA, o 44.697 di una. Chi ha un chip piccolo e lo prova per pochi mesi spende molto meno.
- **Il punto contro:** quella scheda regge circa nove volte una FPGA di AWS e non divide il chip. Skymizer usa HAPS di Synopsys, un altro prodotto con la stessa FPGA, e ci fa stare tutto il suo chip "without partitioning" (DICHIARATO, [Synopsys](https://www.synopsys.com/blogs/chip-design/ai-accelerator-ip-development.html)).
- **Chi fa da solo:** Apex Compute misura il suo motore su una FPGA piccola e sta mandando il chip in fabbrica ("in tape-out") ([sito](https://apexcompute.com/)); Quadric ha fatto girare un modello intero "on an FPGA prototype" (30/11/2026, [sito](https://quadric.ai/)); BrainChip fa provare Akida ai clienti in remoto ([Akida Cloud](https://www.nasdaq.com/press-release/brainchip-launches-akida-cloud-instant-access-latest-akida-neuromorphic-technology), [Pico, 02/2026](https://investor.brainchip.com/brainchip-announces-immediate-availability-of-akida-pico-for-remote-evaluation-via-fpga-cloud/)), con prova gratis e poi prezzo a consumo. Tutto DICHIARATO.
- **Di che cosa si lamentano:** dividere un chip su più FPGA a mano è "very hard to do" ([SemiEngineering, 2017](https://semiengineering.com/prototyping-partitioning-problems)); portare il progetto così com'è sulla FPGA dà errori di tempi e memorie da rifare ([S2C](https://www.s2cinc.com/fpga-prototyping-that-creates-useful-pre-silicon-evidence.pdf)). Sono parole di venditori, non di startup AI.
- **Chi usa FireSim in pubblico:** quattro aziende nominate nel 2023, Esperanto, Intensivate, SiFive e Galois, più oltre 20 istituzioni con articoli e circa 850 copie scaricate a settimana ([FireSim](https://fires.im/workshop-2023-pdf/01_workshop_intro.pdf)): è un dato contro l'idea che sia troppo scomodo. Quanti lo usino in silenzio non si sa.
- **Perché gli altri no, solo indizi:** il Verilog entra come scatola dentro un progetto Chisel, ogni modifica chiede ore, sulle FPGA nuove di AWS c'è solo da giugno 2026 (`../direzione-pre-silicon/DETTAGLI.md` §2), e la memoria esterna simulata è DDR3 ([studio](https://arxiv.org/html/2509.18472v1)).

## 3. Chi vende già qualcosa di simile

| Chi | Che cosa promette | Che cosa si sa |
| --- | --- | --- |
| **Oboe** | emulatore su FPGA "as simple, cheap, and collaborative as possible", dentro la CI, per misurare software vero ([SemiEngineering](https://semiengineering.com/eda-startups-at-dac-2025)); dal progetto al prototipo in minuti ([SemiWiki](https://semiwiki.com/eda/370115-whats-new-at-the-2026-dac-exhibits/)) | nata nel 2023, 7 persone, 4 M$ (RIPORTATO, [PitchBook](https://pitchbook.com/profiles/company/589379-50)). Clienti: non trovati |
| VeriFire | chip su FPGA AWS | 1 dipendente, `../concorrenti/VERIFIRE.md` |
| Correva | da 1 a 128 FPGA | solo nominata (SemiWiki) |
| **Zero ASIC** | chip composti da blocchi pronti, provati su FPGA nel cloud, dal browser, prima di ordinarli ([D&R, 11/2023](https://www.design-reuse.com/news/55143/zero-asic-chipmaker-platform.html)) | se si possa caricare un progetto proprio la pagina non lo dice |
| Palladium e Protium Cloud (Cadence) | emulatori e prototipi su FPGA in affitto, da 16 milioni di porte, anche a clienti nuovi ([Cadence](https://www.cadence.com/en_US/home/solutions/cadence-cloud/palladium-cloud.html)) | prezzo non pubblico. Sotto i 16 milioni non dichiara niente: può essere uno spazio per noi, da verificare |
| Veloce Cloud (Siemens) | capacità in abbonamento | `../concorrenti/VERIFIRE.md` §5 |
| ZeBu Cloud (Synopsys) | emulatore in affitto, anche a startup | SiMa.ai ha iniziato così ([Synopsys](https://www.synopsys.com/blogs/chip-design/cloud-ai-chip-emulation.html)) |
| Siemens con AWS | prove di progetti fatti in C++ su FPGA AWS | un corso a DVCon 2026 ([DVCon](https://dvcon.org/workshop/high-level-synthesis-meets-fpga-prototyping-in-the-cloud)) |

## 4. La prima versione
Il chip in Verilog del cliente entra, viene adattato e messo su una FPGA; chi ha il permesso lo usa dal browser con il suo software. Resta fuori: più FPGA, memoria HBM realistica, Linux.

| Lavoro (STIMATO) | Giorni |
| --- | --- |
| Motore con il chip direttamente sulla FPGA (`../direzione-pre-silicon/DETTAGLI.md` §2) | 25-45 |
| Programma sul computer, da zero invece che riusato | 5-10 |
| Caricamento, coda, accessi, registri | 5-10 |
| **Totale** | **35-65** |

Soldi: 270-1.200 € di sintesi e 198-396 $ di FPGA (stessa fonte). Il costo di una sintesi è quello del nostro motore: per il chip di un cliente non è stimato. Per ogni cliente c'è poi il lavoro di adattare il suo chip, non stimato: può essere la parte più lunga, e venduta così somiglia a un servizio più che a un prodotto.

**Il cliente più preciso che si può descrivere:** chi vende progetti di chip AI in licenza e deve farli provare prima che esista il chip. Prove che il bisogno esiste: BrainChip e Quadric l'hanno risolto da sole. Prove che pagherebbero un altro: nessuna.

## 5. Il confronto con VCS

**Mercato mondiale, tutti i chip**

| | Quanto | Fonte |
| --- | --- | --- |
| Emulatori | oltre 1.500 M$ | RIPORTATO, [SemiAnalysis](https://newsletter.semianalysis.com/p/eda-market-primer) |
| Prototipi su FPGA | 216 M$ nel 2020: Synopsys 82%, S2C 8,9%, cioè 19 M$; a tutti tranne Synopsys circa 39 M$ | RIPORTATO, [NetEase](http://www.163.com/dy/article/GJ52DT9V0550WHYR.html) dai documenti di S2C per la borsa |
| Simulazione | poco meno di 140 M$ a trimestre "historically", cioè circa 560 l'anno prima del 2021, oggi non lo so; VCS 45-50%, Xcelium 40-45%; agli altri 28-84 M$ | RIPORTATO, [SemiEngineering 2021](https://semiengineering.com/pushing-the-limits-of-hardware-assisted-verification) e SemiAnalysis |

- **La stessa fonte del 2021 dice cose a favore di questa idea:** la spesa per emulatori e FPGA aveva già superato la simulazione alla fine del 2018 e cresceva del 14-15% l'anno, mentre la crescita della simulazione si era appiattita.
- **Quanta parte raggiungiamo non lo so, in nessuna delle due.** Qui il grosso sono macchine per chip grandi. Lì ci servono solo i test lunghi.
- **Se tutte le 28 aziende di chip piccoli** affittassero una macchina per 2.000 ore a 23 $ (prezzo provvisorio, per otto FPGA) farebbero 1,2 M$ l'anno; se comprassero tutte la scheda, 2,5 M$ una volta sola. Sono tetti, non previsioni.

**La differenza, con due tipi di motore**

| Come si accelera un test di oggi, da zero | Attesa a ogni modifica | Stato |
| --- | --- | --- |
| Il chip messo direttamente sulla FPGA | ore, come per questa idea | si sa fare |
| Il chip tradotto in un programma per un motore fisso | minuti | difficile, da dimostrare |

Quindi "niente ore di attesa" non è un vantaggio di VCS in sé: vale solo con il secondo tipo. **E gli emulatori lo danno già:** Palladium dichiara accelerazione dei test UVM, passaggio dalla simulazione "without re-compilation" e fino a 140 milioni di porte compilate all'ora ([Cadence](https://newstaging.cadence.com/content/dam/cadence-www/global/en_US/documents/tools/system-design-verification/palladium-z1-ds.pdf)). Rispetto a comprarli resterebbe il prezzo per iniziare; rispetto ad affittarli non lo so, il prezzo non è pubblico.

**Le prove contro VCS che il progetto ha già:**
- con un motore 5,5 volte il simulatore del cliente e il banco a metà del tempo, il cliente spende circa la metà in più; i pochi casi pubblici stanno lì (`../direzione-pre-silicon/RISPOSTA.md` §5). Alleggerendo il banco di 4 volte, che è un'ipotesi, spende il 38-41% in meno;
- di test pubblici da almeno 4 ore, con un programma sul chip e che Verilator non fa, ce n'è uno solo che si avvicina (stesso file);
- contro il simulatore a pagamento le stime vanno da 0,28 a 7,3 volte (`../direzione-pre-silicon/DETTAGLI.md` §4);
- ci sono anche GEM, gratuito, su schede grafiche ([codice](https://github.com/NVlabs/GEM)), e Verilator.

**Tempi:** il motore per VCS ha un calendario di circa 3-4 mesi (dal 14/12 al 9/03, 20/04 con intoppi). È il nostro progetto, quindi vale solo come esempio. Con il chip messo direttamente sulla FPGA il tempo sarebbe simile a questa idea, più il collegamento ai test, non stimato.

**Perché allora non cambiare:** il primo dubbio di questa idea, se qualcuno pagherebbe noi, non si toglie costruendo. Per VCS una parte dei dubbi ha già una data. È un giudizio, non una misura.

## 6. Che cosa si riusa
Come in `../direzione-pre-silicon/RISPOSTA.md` §2. Il traduttore da SystemVerilog si riusa solo in parte: Vivado legge già il SystemVerilog, ma serve sapere dove sono memorie e orologi.

## 7. Revisioni
gstack: `gstack/01-office-hours.md`, `gstack/02-plan-ceo-review.md`. Revisore esterno, tutti i giri: `gstack/03-revisore-esterno.md`.
