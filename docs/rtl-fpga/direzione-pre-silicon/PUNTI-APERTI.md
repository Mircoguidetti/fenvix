# I due punti rimasti fuori: benchmark e valore dei mesi guadagnati

27/12/2026. Completa [RISPOSTA.md](RISPOSTA.md). Conti: `lab/rtl-fpga/direzione-pre-silicon/points.py`, rifatti in `points.awk`.

**Cosa vendiamo e a chi:** ore di simulazione di chip su FPGA in affitto, ad aziende che pagano VCS; secondo bersaglio, chi non ha un emulatore o ce l'ha sempre occupato.

*Parole oltre a quelle di RISPOSTA.md. **Ciclo**: un battito dell'orologio del chip. **Blocco**: un pezzo del chip che calcola, ripetuto più volte. **ResNet50**: una rete piccola che riconosce immagini. **HBM**: la memoria veloce accanto ai chip AI.*

## Risposta: il bersaglio principale non cambia
1. **Benchmark: il motore può dare numeri utili, ma non è un vantaggio nostro.** Li danno già VCS, Verilator, gli emulatori e FireSim, che è gratis e sui chip piccoli è molto più veloce.
2. **Un mese costa molto a queste startup, da 0,2 a 1,4 milioni di dollari di soli stipendi (stima), ma non è provato che quei soldi arrivino a noi.** Nessuna fonte che ho trovato misura quanti mesi si guadagnano in media, e chi li fa guadagnare oggi ha macchine più veloci.

**Una cosa propongo di stringere:** come secondo bersaglio, solo chi non ha un emulatore, o ce l'ha sempre occupato, **e non può usare FireSim**. Per esempio, chi ha un circuito in Verilog che FireSim carica a fatica.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** i conti, in due modi con gli stessi ingressi; i modelli di memoria di FireSim, letti nel suo codice (commit 880f875).
- **Letto con uno strumento che riassume le pagine:** le altre fonti web. Molte sono di chi vende gli emulatori.
- **NON verificato:** la nostra velocità su una FPGA vera, e su chip AI fatti di più blocchi, dove non c'è nemmeno una stima; i giorni di lavoro, stime senza una misura.
- **Non trovato:** quanti mesi, in media, fa guadagnare provare il software prima del chip; il prezzo di un emulatore in affitto.

## 1. Benchmark di velocità e movimento dei dati
**Che cosa possiamo dare.** Il motore rifà il chip ciclo per ciclo. Nel modello, su lr10 (che non è un chip AI), i 40 segnali controllati (19 si muovono) sono uguali a Verilator per tutti i 491.400 cicli (MISURATO, `../lr10-v4-run/RISULTATI.md`). Quindi può dire quanti cicli dura un pezzo di modello e, leggendo lo stato del chip, dove i dati aspettano.

**Chi altro lo fa:**
| Chi | Prova |
| --- | --- |
| VCS e Verilator | rifanno anche loro il chip ciclo per ciclo. Verilator è più lento di noi sui chip grandi (stima); contro VCS non abbiamo una misura |
| Emulatori | SiMa.ai: prestazioni e consumi misurati su ZeBu "within a single-digit percentage" del chip vero (DICHIARATO, [Synopsys](https://www.synopsys.com/blogs/chip-design/sima-ai-bug-free-physical-ai-silicon.html)) |
| FireSim, gratis | i risultati di Gemmini, ResNet50 compresa, vengono da lì (RIPORTATO, [articolo](https://ar5iv.labs.arxiv.org/html/1911.09925)); un altro studio ci misura un chip con otto blocchi Gemmini 16×16 e una FPGA AWS per ogni prova (RIPORTATO, [MoCA](https://arxiv.org/pdf/2305.05843)) |
| Modelli scritti in software | su un piccolo chip AI, 69 strati su 82 entro il 10% del circuito vero (RIPORTATO, [DVCon Europe 2025](https://dvcon-proceedings.org/wp-content/uploads/DVConEU_2025_paper_129.pdf)). Costano poco e si usano prima di avere il circuito |

**Un esempio, tempo per 44 milioni di cicli.** È una immagine di ResNet50, se ogni blocco ne fa una intera; dividendola fra i blocchi i tempi calano per tutti.

| Con che cosa | 4 blocchi (1,7-2,2 milioni di porte) | 8 blocchi (3,4-4,4 milioni) |
| --- | --- | --- |
| Verilator, un thread (velocità MISURATA) | 4,2-4,6 ore | 9,9-10,4 ore |
| Verilator su una macchina da 64 thread, se va come su lr10 (STIMATO, qui non misurato) | circa 37 minuti | circa 37 minuti |
| Noi, se arriviamo a 110 mila cicli al secondo e i dati ci stanno | 7 minuti, 48 con la compilazione | uguale |
| FireSim, se il chip gli sta bene (velocità DICHIARATA, la più bassa) | circa 4 secondi, più ore di preparazione a ogni modifica | uguale |

Se arriviamo all'obiettivo, alla prima prova siamo un po' dietro al miglior Verilator (48 minuti contro 37, senza contare la sua compilazione). Dalla seconda prova sullo stesso chip siamo avanti: 55 contro 73. Però la nostra ora costa di più: 23 $ contro circa 4 € di quel server. Dove si può usare FireSim non c'è gara. **Resta spazio in due casi, non misurati:**
- circuiti che FireSim fa fatica a caricare;
- pezzi da circa 11 fino a 18-28 milioni di porte (stima), ma solo se il cliente non ha schede sue e i blocchi non sono tutti uguali. FireSim sa dividere un chip su più schede, e sa simulare molti blocchi uguali con un circuito solo (documenti di FireSim).

**I limiti:**
- **Il pezzo non è il chip intero.** Si misura un blocco o una versione ridotta. La fila per la memoria fra tutti i blocchi non si vede.
- **I numeri valgono quanto il modello della memoria esterna.** Senza, sono giusti solo per i dati che stanno dentro il chip.

**La memoria esterna, a passi (giorni STIMATI, oltre al piano):**
| Passo | Giorni | Che cosa dà |
| --- | --- | --- |
| Dati dentro: circa 40 MB in tutto, circa 5 per ogni memoria | 0, più i 3-5 per caricare i programmi. Le memorie divise in pezzi sono già nel piano | cicli giusti per i pezzi che usano solo memoria interna |
| Memoria finta, con attesa e portata fisse, dati ancora dentro | 3-5 | una prima idea di dove si blocca |
| Dati nella HBM della FPGA | 10-20 e qualche sintesi, già contati in `DETTAGLI.md` | modelli e dati più grandi |
| Tempi realistici della HBM | non stimati | numeri da benchmark, da confrontare con il modello del cliente |

- **La velocità della memoria non è il problema (STIMATO, mai provato).** Un ciclo del chip dura per noi 9,1 microsecondi; una lettura dalla memoria accanto a una FPGA circa 0,3 (RIPORTATO, [FASED](https://davidbiancolin.github.io/papers/fased-fpga19.pdf), con la memoria scarica e una FPGA AWS della generazione prima). Per imitare una pila HBM3 di un chip a 1 GHz bastano circa 90 MB al secondo.
- **Il difficile è la precisione.** FireSim ha modelli liberi per memorie DDR3 e per ritardo e banda; per HBM non ne ho trovati. E il dato deve arrivare al core giusto, anche su un'altra FPGA.

## 2. Quanto vale guadagnare mesi, e chi paga già
**Quanto costa un mese.** Sono gli stipendi, senza licenze e uffici: valgono per intero solo se tutti stanno fermi ad aspettare il software.

| Caso | Al mese | Etichetta |
| --- | --- | --- |
| 30 persone, come la prima squadra di SiMa.ai (pagina Synopsys del §1) | 0,22-0,56 M$ | STIMATO: 42,34 $ l'ora lo stipendio medio, 108,22 se fossero tutti esperti (`COSTO-CLIENTE.md`) |
| 77 persone, come Enfabrica (chip di rete, `../aziende-ai/FONTI-GREZZE.md`) | 0,57-1,44 M$ | STIMATO allo stesso modo |
| Cerebras nel 2019, spesa intera, fermi per il montaggio del chip, non per il software | circa 8 M$ | DICHIARATO dal fondatore ([TechCrunch](https://techcrunch.com/2026/05/16/60b-ai-chip-darling-cerebras-almost-died-early-on-burning-8m-a-month)) |

**Quanti mesi:** una media misurata non c'è. Chi vende gli strumenti parla di 6-12 mesi di lavoro a rischio se si aspetta il chip (DICHIARATO, [Synopsys](https://synopsys.com/blogs/chip-design/software-defined-hardware-assisted-verification.html)) e di programmi auto più veloci fino a 12 mesi (DICHIARATO, [Futurum](https://futurumgroup.com/insights/sima-ai-and-synopsys-unveil-automotive-ai-soc-blueprint-is-pre-silicon-the-new-baseline/)).

Le vendite in ritardo si aggiungono, ma per una startup non le so calcolare. Due esempi, nessuno dei due di una startup AI: un prodotto da 350 M$ l'anno con sei mesi di ritardo previsti (RIPORTATO, [McKinsey](https://www.mckinsey.com/~/media/McKinsey/McKinsey%20Solutions/Numetrics/Resources/IC-Project-planning-with-strict-TTM-window.pdf)); un costruttore di auto che ha trovato tre mesi prima del chip problemi che potevano costarne fino a sei (DICHIARATO, [Siemens](https://blogs.sw.siemens.com/hardware-assisted-verification/2025/08/27/early-software-prototyping-mitigating-risks-before-silicon/)).

**Chi usa già qualcosa per farlo, con una fonte:**
- Etched ([Synopsys](https://www.synopsys.com/success-stories/etched-ai-silicon-validation.html)) e SiMa.ai: emulatori ZeBu. SiMa.ai ha fatto girare Llama prima del chip.
- NeuReality: ZeBu in affitto, pronto in "a couple of weeks" invece dei mesi di una macchina propria (DICHIARATO, [Synopsys](https://www.synopsys.com/success-stories/neureality-accelerating-ai-chip-tape-out-with-cloud-based-emulation.html)). SimpleMachines: Veloce in affitto ([SemiWiki](https://semiwiki.com/eda/290220-emulation-as-a-service-benefits-new-ai-chip/)).
- Skymizer: un prototipo su FPGA HAPS ([Synopsys](https://www.synopsys.com/blogs/chip-design/ai-accelerator-ip-development.html)).
- **Quanto pagano:** comprare un emulatore parte da circa 1 milione di dollari (RIPORTATO, `DETTAGLI.md` §4). Il prezzo dell'affitto non è pubblico.
- **Chi nomina soltanto:** 58 delle 80 aziende AI di cui abbiamo una fonte, un emulatore o un prototipo su FPGA. Nominare non vuol dire avere, e una parte delle 80 viene da una ricerca fatta proprio sugli emulatori.

**Quanto arriverebbe a noi:** una macchina accesa sempre per sei mesi, a 23 $ l'ora, fa 101 mila dollari, di cui 31 mila dopo aver pagato AWS (STIMATO). Un mese dell'azienda costa da circa 13 a 476 volte la nostra macchina, quindi il prezzo non sarebbe l'ostacolo. Gli ostacoli sono due:
- i mesi li fa guadagnare chi può far girare il software intero. Noi reggiamo firmware e pezzi di modello; il driver solo dopo aver fatto il collegamento;
- il cliente ci confronta con FireSim, una sua scheda o un emulatore in affitto, non con il niente.

**Un'idea da provare, non un numero:** a chi non ha alternative si può chiedere un prezzo a progetto, più alto di 23 $ l'ora. Lo decide Mirco, con il prodotto in mano.

## 3. Che cosa cambia
| | Prima | Adesso |
| --- | --- | --- |
| Bersaglio principale | chi paga VCS | uguale |
| Secondo bersaglio | chi non ha un emulatore o ce l'ha occupato | proposta: lo stesso, ma solo se non può usare FireSim |
| Lavoro in più | 3-5 giorni per i test con firmware, a prodotto finito | uguale |
| Promesse da non fare | "fai girare il tuo modello AI" | anche "ti diciamo quanto andrà veloce il tuo chip" |

**Il motivo più forte contro:** un mese di queste aziende costa da circa dieci a centinaia di volte il nostro prezzo, e lasciare quel mercato può essere un errore. Per prenderlo però serve una velocità che non abbiamo.

**Il fatto che la farebbe cambiare:** è uno solo, lo stesso di RISPOSTA.md. Con il prodotto in mano, almeno 3 dei primi 10 clienti non possono usare né FireSim né un emulatore. Se il loro pezzo sta in una FPGA e chiedono velocità, si costruisce l'altro motore. Se è più grande, o chiedono solo i cicli esatti, si costruisce la memoria esterna.
