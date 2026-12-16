# Verifica del verdetto di Fable sulla velocità (16/12/2026)

Skill: gstack `plan-ceo-review` (versione 1.111.7.0, commit `c2a5f2a`, sezioni lette e seguite a mano), modo HOLD SCOPE,
profondità "solo strategia": si verifica, non si progetta. Bersaglio: il verdetto di Fable incollato da Mirko nel
progetto (S1, S2, S3, sovrapposizione, F2, P1-P4). Sì di Mirko: "va tutto portato a thread con revisore niente passa
ancora" (16/12, 13:15 UTC). Nessun esperimento avviato, nessuna spesa.

Programma dei conti: `lab/rtl-fpga/verifica-fable/conti_fable.py`, uscita `conti_fable.txt`, due modi indipendenti
(dai nostri dati misurati e, come Fable, dai soli due numeri 3,99× e 3,08×).

## In breve

- **I conti di base di Fable sono giusti.** Dai nostri dati: calcolo 25,06 µs per ciclo, Verilator 107,9 µs; Fable
  trova 25,1 e 108 partendo solo da 3,99× e 3,08× (tutti STIMATI, come nel rapporto; i due conti
  coincidono, controllato dal programma).
  Lo scambio pesa il 7,4% a 2 µs e il 28,5% a 10 µs; tetto con scambio nullo 4,30× (STIMATO).
- **Un errore nei conti di Fable, che gonfia S3.** Fable conta due volte la stessa cosa: "copia 15,7%" e "squilibrio
  1,178 fino al 15%". Nel nostro rapporto q = 1,178 è quasi tutto copia: il lavoro con le copie è 1,1773 volte quello
  senza, lo squilibrio vero fra le 8 FPGA è 1,0005 (carichi 5.085-5.090, MISURATO,
  `lab/rtl-fpga/esecuzione-selettiva/risultati/ribilancia_d_rocket_grande.txt`). Con lo squilibrio 1,05 che usa Fable, il tetto di S3 scende da 5,19× a
  **4,43× con 2 µs** (+11%, non +30%), 3,34× con 10 µs, 4,83× con lo scambio nascosto. Con lo squilibrio misurato
  oggi (1,0005) il tetto è 4,63× con 2 µs (+16%), 3,45× con 10 µs, 5,07× nascosto (STIMATO; ottimista, perché senza
  copie il lavoro va bilanciato prima e dopo lo scambio, non solo in totale).
- **Il 5,5× non regge.** Si rifà con "scambio nascosto + S3 a metà + S2 con f = 10%": 5,46× con il conto di Fable.
  Con S3 corretto (squilibrio 1,05) esce **5,06×** (STIMATO). Ed è un tetto: suppone lo scambio tutto nascosto e
  f = 10%, che Fable stesso dà al 40%.
- **L'"allarme F2" non è una notizia.** Che le FPGA di F2 si parlino solo dalla RAM dell'host è già nel nostro piano
  dal v3 (`PIANO-v3.md` r. 51-58, issue 819 di aws-fpga), ed è il motivo del passo 3a. Fable lo conferma con un'altra
  fonte (re:Post, risposta accettata di AWS: "F2 does not support peer to peer PCIe traffic directly between FPGAs").
- **FireAxe 26,4 kHz non è F2.** L'articolo (ISCA 2024) non nomina F2; le sue prove girano su un gruppo di Alveo U250
  locali, e non dice su quale macchina è misurato il 26,4 kHz. Il limite è "software driver overhead and
  FPGA-to-host-CPU PCIe latency" (RIPORTATO): la prima metà la togliamo con S1, la seconda resta anche per noi.
  Il coordinatore ha scritto "FireAxe su F2": è sbagliato.
- **La sovrapposizione è la cosa più utile, ma 4,31× è un tetto, non una stima.** Lotus la fa davvero (RIPORTATO
  dall'articolo: due versioni per cicli pari e dispari, etichette di ciclo, archi dello stesso ciclo vietati fra
  FPGA, collegamenti da 200 ns). Da noi quanto scambio si nasconde dipende dai cammini registro → registro che
  attraversano le FPGA: se un cammino lungo quanto il ciclo va e torna fra due FPGA, non si nasconde niente. Lo misura
  la Parte 1 dell'esperimento S3, gratis. Prima di quella misura il guadagno va da +0% a +40% a 10 µs (STIMATO).
- **Novità.** S1: FireSim usa già PCIM verso l'host dal 14/10/2026, come dice Fable; la PR aperta #1921 fa le
  letture PCIM su richiesta dell'host (RIPORTATO dal revisore, codice della PR non letto da me), quindi non sembra il
  giro FPGA → RAM → FPGA senza host. Sulla novità di S1 non do un numero: il 55% è DICHIARATO da Fable, e né io né
  il revisore abbiamo fatto una ricerca esaustiva. Utile in ogni caso come disegno del
  passo 3a. S2 e S3 hanno precedenti verificati per i pezzi; la combinazione
  non l'ho trovata nemmeno io, ma non ho fatto una ricerca esaustiva. Nessuna delle tre va venduta come "nostra" oggi.

## Tabella delle affermazioni (premise table)

Verdetto: REGGE = verificato su fonte o con i nostri dati; PARZIALE = fonte vera ma usata male; NON REGGE = smentito;
NON VERIFICATO = cercato e non trovato.

| # | Affermazione di Fable | Prova | Verdetto |
|---|---|---|---|
| 1 | C ≈ 25,1 µs, T_V ≈ 108 µs, 9,3 kHz | `conti_fable.txt`: modo 1 25,06 / 107,87; modo 2 25,08 / 108,04 | REGGE |
| 2 | Scambio 7% a 2 µs, 29% a 10 µs; tetto 4,31× | `conti_fable.txt`: 7,4%, 28,5%, 4,30-4,31× | REGGE |
| 3 | "Copia 15,7% del lavoro" e "squilibrio 1,178 costa fino al 15%" come due costi | q = 1,1773 (copia) × 1,0005 (squilibrio), `conti_fable.txt` r. 1 | NON REGGE (contati due volte) |
| 4 | Tetto S3 5,19× | 4,43× corretto con L = 2 in coda, `conti_fable.txt` | NON REGGE |
| 5 | Somma circa 5,5× | rifatta: 5,46× col conto di Fable; 5,06× corretto | NON REGGE (gonfiata dalla riga 4) |
| 6 | F2: niente collegamento diretto né peer-to-peer fra FPGA | [re:Post](https://repost.aws/questions/QUxDMcF1IKRTq5haqCzEUlsA/f2-pcie-peer-to-peer-fpga-fpga-connectivity), risposta accettata; già in `PIANO-v3.md` r. 51-53 | REGGE (già noto) |
| 7 | FireAxe 26,4 kHz via host contro 1 MHz peer-to-peer su F1 | [FireAxe ISCA 2024](https://joonho3020.github.io/assets/ISCA2024-FireAxe.pdf): "limited to 26.4 KHz due to software driver overhead and FPGA-to-host-CPU PCIe latency", passando dalla CPU host; macchina della misura non detta (prove su Alveo U250 locali); F2 non citato; [rapporto tecnico](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2024/EECS-2024-220.html): 1 MHz F1, 1,6 MHz cavi | REGGE come lo scrive Fable; sbagliato leggerlo come "su F2" |
| 8 | 38 µs a ciclo darebbero 1,71× | `conti_fable.txt`: 1,71× | REGGE il conto; il caso vale solo se lo scambio passa dal software |
| 9 | PCIe circa 1 µs andata e ritorno a 128 byte | [Neugebauer 2018, slide](https://www.cl.cam.ac.uk/research/srg/netos/projects/pcie-bench/neugebauer2018understanding-slides.pdf): lettura DMA 64 B, mediana 547 ns su un server, 1.213 ns su un altro con 99° percentile 5,7 µs | REGGE nell'ordine di grandezza; 128 B non letto |
| 10 | DPDK + FPGA 3,4-4,6 µs | [KEM+21, TU Darmstadt](https://www.kom.tu-darmstadt.de/papers/KEM+21.pdf): 3,37 e 4,56 µs sono la FPGA con porta Ethernet propria (scavalca l'host), non il percorso DPDK | NON REGGE (fonte citata male) |
| 11 | PCIM: la FPGA scrive e legge la RAM dell'istanza | [Shell F2](https://awsdocs-fpga-f2.readthedocs-hosted.com/latest/hdk/docs/AWS-Shell-Interface-Specification.html): AXI-4 512 bit, la logica è master; indirizzi fisici, niente attraversamento dei 4 KB, 8 µs entro cui la logica deve rispondere su ogni canale | REGGE (con vincoli che Fable non dice) |
| 12 | Modifica a FireSim di ottobre 2026 per FPGA → host | [FireSim PR #1894](https://github.com/firesim/firesim/pull/1894), unita il 14/10/2026: "Use PCIM for higher bandwidth FPGA managed stream", "only works for FPGA->host"; c'è anche la PR #1921 "F2 bidirctional pcim ctc" (aperta il 03/11/2026, trovata dal revisore, letture "requested" dall'host con descrittori PCIS, RIPORTATO dal revisore giro 2, non letto da me) | REGGE; #1921 non è il giro senza host |
| 13 | GSIM (DAC 2025) scommette sul reset | [arXiv 2508.02236](https://arxiv.org/html/2508.02236v1): "speculatively assumes reset does not happen"; sede DAC non confermata | REGGE il contenuto; sede NON VERIFICATA |
| 14 | IODINE, GoldMine: invarianti per asserzioni | [IODINE, DAC 2005](https://dblp1.uni-trier.de/rec/conf/dac/HangalCNC05.html); [GoldMine](https://www.ideals.illinois.edu/items/25103) | REGGE |
| 15 | Brevetto US 5,551,013, invii nello stesso ciclo con passi di schedule | [Google Patents](https://patents.google.com/patent/US5551013): IBM 1996, "an additional step to transfer the signal" fra processori | REGGE |
| 16 | Lotus: cicli consecutivi sovrapposti, archi dello stesso ciclo vietati fra FPGA, 200 ns e ingressi in doppia copia | [Lotus ISCA 2026](https://people.csail.mit.edu/sanchez/papers/2026.lotus.isca.pdf): "two versions, for even and odd cycles"; "separate memories to store odd- and even-cycle inputs" (RIPORTATO dal revisore giro 3 e riletto dal giro 4, non letto da me); "same-cycle edge must be placed on the same FPGA"; "200ns FPGA-to-FPGA" | REGGE |
| 17 | BatchSim: RocketChip da 0,90× a 1,24× con 4 thread | [BatchSim ISVLSI 2024](https://tsung-wei-huang.github.io/papers/2024-ISVLSI-BatchSim.pdf) | REGGE |
| 18 | FoldSim: istanze uguali piegate, stato in HBM, una Alveo V80, novembre 2026 | [arXiv 2611.26472](https://arxiv.org/pdf/2611.26472): una V80, stato in HBM; nessun confronto con Verilator | REGGE |
| 19 | MULTES: simulazione a fette di tempo | cercato, non trovato | NON VERIFICATO |
| 20 | WaferSim 18,5× su Verilator, da sei giorni | [arXiv 2612.14096](https://arxiv.org/pdf/2612.14096): 18,5× su "montecarlo", ma **simulato** ("did not have access to WSE-2 hardware"); già nel nostro `HANDOFF.md` del 14/12 | PARZIALE (manca che è simulato; non è nuovo per noi) |
| 21 | US 6,321,363 e US 9,183,329 coprono P1; LiveSim 2020 | [US6321363](https://patents.google.com/patent/US6321363) "Incremental simulation using previous simulation results"; [US9183329](https://patents.google.com/patent/US9183329) "Debugging simulation with partial design replay"; [LiveSim ISPASS 2020](https://masc.soe.ucsc.edu/docs/ispass20.pdf) | REGGE (titoli; testo dei brevetti non letto) |
| 22 | Cascade (VMware, ASPLOS 2019) | [VMware Research](https://research.vmware.com/publications/just-in-time-compilation-for-verilog-a-new-technique-for-improving-the-fpga-programming-experience) | REGGE |
| 23 | 16 GB di HBM per scheda, fino a 460 GB/s | [pagina F2](https://aws.amazon.com/ec2/instance-types/f2/): 16 GB per FPGA; pagina AMD Virtex UltraScale+ HBM: "up to 16 GB … at 460 GB/s" (dato di famiglia, RIPORTATO dal revisore, non letto da me) | REGGE |
| 24 | Verilator crea tabelle con tetto 1 MB | `src/V3Table.cpp` r. 43 di Verilator (ramo master): `TABLE_MAX_BYTES = 1 * 1024 * 1024` | REGGE |

unverified=2 (riga 13 sede, riga 19). Fonti in contraddizione: nessuna.

## Le tre tecniche, una per una

**Sovrapposizione (stile Lotus).** Regge come idea, è già fatta da Lotus e ASH, quindi non è nostra. Il punto da non
perdere: Lotus ha collegamenti da 200 ns e un motore a compiti dinamico; noi abbiamo 2-10 µs e un calendario statico.
Il guadagno vero lo decide il cammino più lungo che va e torna fra FPGA dentro un giro di registri. La Parte 1 di S3
(RecMII) è il modo giusto di misurarlo, gratis, sul nostro compilatore. Va nel piano come misura, non come numero.

**S1, casella postale in RAM host.** Utile: è il disegno da provare nel passo 3a, perché toglie il programma host dal
percorso (metà del problema di FireAxe).
FireSim usa già PCIM verso l'host (PR #1894). La PR aperta #1921 ("bidirctional pcim") usa "PCIS descriptors to
request H2C PCIM reads" (RIPORTATO dal revisore giro 2, non letto da me): le letture partono dall'host, quindi non è S1. La novità del
giro senza host resta non verificata in modo esaustivo. Due vincoli che Fable non dice e che entrano nel disegno: gli 8 µs entro cui la nostra logica
deve rispondere sui canali PCIM (W dopo AW, RREADY dopo RVALID, BREADY dopo BVALID; altrimenti "the PCIM bus will no
longer be functional") e il divieto di attraversare i 4 KB.
Il carico è piccolo: 17.885 bit per ciclo in tutto, circa 2,2 KB (MISURATO); a 4-9 GB/s sono 0,25-0,56 µs (STIMATO).
La regola di Fable "L > 5 µs" quasi certamente non scatta. Novità bassa: io non la venderei come idea nostra.

**S2, invarianti probabili con guardia.** Regge come idea. Con S3 è una delle due che tagliano il calcolo, che
pesa il 71-93% del ciclo; S2 taglia la logica del chip, S3 solo la copia. Il rischio è quello che dice Fable: Chisel e firtool tolgono già molte costanti. L'esperimento serve due carichi
di prova: oggi ne abbiamo uno (il programma di prova a 64 bit di Rocket grande, `S8j`): prima di partire va scritto
il secondo. Corretto il nome: GSIM la fa sul solo reset.

**S3, invii nello stesso ciclo al posto della copia.** Regge come idea, ma il guadagno massimo è più piccolo di
quanto scrive Fable: +11% a 2 µs con il suo squilibrio 1,05, +16% con quello misurato oggi, invece di +30%. Con la
condizione di Fable (ogni cammino registro → registro attraversa il confine al massimo una volta) basta uno scambio
per ciclo anche senza sovrapposizione: prima ogni FPGA calcola ciò che dipende solo dai suoi registri, poi un solo
scambio, poi il resto. Il costo vero è lo squilibrio prima e dopo lo scambio, che va misurato (Parte 2). Dove un
cammino attraversa due volte, lì la copia resta.

**Idee pazze.** P3 e P4 le lascerei stare (Fable stesso 8% e 3%). P1 e P2 cambiano il prodotto; P1 ha due brevetti
verificati per titolo. Sono fuori dal lavoro del motore: le tengo da parte.

## Esperimenti gratuiti che propongo (da fare solo con il sì di Mirko)

Ordine per valore e costo, con le correzioni sopra:

1. **S3 Parte 0 e Parte 1: quanto scambio nasconde la sovrapposizione** (RecMII sul grafo di D ribilanciato). È la
   misura che decide fra 3,08× e 4,31× a 10 µs. Stima: 1,5 giorni di lavoro più revisioni (STIMATO: grafo e schedule
   esistono già in `copia_d.py` e nel compilatore; il pezzo nuovo è la ricerca dei cicli a peso massimo con la prova
   su PicoRV32). Correzione al testo di Fable: nella Parte 0 il controllo è "q ≈ 1,178 = copia × squilibrio", non
   "squilibrio 1,178".
2. **S1, solo il conto del carico** (mezza giornata): matrice 8×8 dei byte da `ribilancia_d.py`, con i vincoli dei
   4 KB e degli 8 µs. Prepara il disegno del passo 3a, che resta l'unico numero a pagamento.
3. **S2** (2-3 giorni): prima si scrive il secondo carico di prova, poi la misura di f e q.
4. **S3 Parte 2** (senza copie, 1-2 giorni): misura quanta copia si toglie e lo squilibrio prima e dopo lo scambio.
   Non dipende dalla Parte 1; la metto dopo solo perché vale meno (+16% al massimo a 2 µs).

La misura su F2 (passo 3a) resta come nel piano: a pagamento, chiesta a parte e solo dopo questi risultati.

## Revisione CEO (HOLD SCOPE, solo strategia)

- **0A Premessa.** Il problema vero: il 3× a 10 µs regge per circa 9% di margine (STIMATO, `RISULTATO.md`). Fable non cambia la
  premessa; dà due leve vere (sovrapposizione, S2) e una mezza (S3). Costo di non fare niente: si arriva al passo 3a
  senza sapere se un 10 µs misurato basta.
- **0B Cosa esiste già.** Il grafo, i coni e i carichi sono in `copia_d.py` e `ribilancia_d.py`; l'interprete
  verificato è della fase 1. Nessun esperimento chiede codice da rifare.
- **0C Dove porta.** Oggi: 3,08-3,99× stimati con lo scambio in coda. Dopo gli esperimenti: un tetto misurato con la
  sovrapposizione e un f misurato per S2. Ideale a 12 mesi: numero vero su F2, sopra 3× con margine.
- **0E Modo.** HOLD SCOPE: non si allarga il piano oltre le misure gratuite; P1-P4 fuori.
- **Rischi (sezioni 1-10 applicate alla strategia).** (1) Prendere il 4,31× come obiettivo: lo blocca la Parte 1.
  (2) Vendere S1-S3 come novità: nessuna lo è con certezza. (3) Fonti di Fable con errori (righe 10, 20; la riga 7 è stata letta male dal coordinatore): ogni
  numero esterno passa dalla tabella sopra prima di entrare nel piano. (4) S2 con un solo carico: imparare e
  verificare sullo stesso programma darebbe un q falso.

REALITY: premise-table finding 4 affermazioni non reggono, 1 parziale, unverified=2 docs/rtl-fpga/verifica-fable/VERIFICA.md:51
REALITY: already-done finding le FPGA via RAM host già nel piano docs/rtl-fpga/PIANO-v3.md:51
REALITY: surface-check n/a nessun comando o interfaccia nuova; PCIM verificato sulla documentazione AWS docs/rtl-fpga/verifica-fable/VERIFICA.md:61
REALITY: binding-decisions pass regole di Mirko: niente esperimenti né spese senza sì; Java non toccato CLAUDE.md:36
REALITY: numbers pass ogni numero rifatto in due modi (modo 3 a frequenze in serie per S3 e per la somma, aggiunto dopo il giro 5) lab/rtl-fpga/verifica-fable/conti_fable.txt:1
REALITY: deferred-asks pass nessuna issue collegata docs/rtl-fpga/verifica-fable/VERIFICA.md:1
REALITY: pr-count pass nessuna PR: solo documenti sul ramo di lavoro docs/rtl-fpga/verifica-fable/VERIFICA.md:1

## Revisore esterno

Codex non è installato: revisore = un'altra istanza di Claude con solo i file e la domanda.

- **Giro 1: NON PULITO** (2 ALTI, 2 MEDI, 3 BASSI, tutti con prova). ALTO 1: "S3 senza sovrapposizione costa due
  scambi" è falso con la condizione di Fable (controesempio a 2 FPGA): corretto. ALTO 2: il 5,5× di Fable si rifà
  (5,46×) e il valore corretto è 5,06×, non 4,8×: corretto. MEDIO: riga 12 ha una fonte (FireSim PR #1894, verificata
  da me): corretta; FireAxe citato a metà e "è F1" senza prova: corretto. BASSI: righe 23 e 24 verificabili (riga 24
  verificata da me nel codice di Verilator); tetto di S3 con lo squilibrio misurato (4,63×) aggiunto; conteggi della
  riga REALITY corretti. Le correzioni passano a un revisore nuovo.
- **Giro 2: PULITO** (0 CRITICI, 0 ALTI, 1 MEDIO, 4 BASSI). MEDIO: la frase "novità più bassa per la PR #1921" non
  era provata (la PR fa leggere su richiesta dell'host): corretta. BASSI: S3 taglia anche il calcolo (corretto);
  vincolo degli 8 µs descritto meglio (corretto); "doppia copia degli ingressi" di Lotus non nel PDF (scritto, poi
  smentito dal giro 3);
  i "due modi" di `conti_fable.py` controllano gli ingressi, non le formule di S3 e della somma: il revisore le ha
  rifatte con le frequenze in serie e coincidono (scritto qui, codice non cambiato).
- **Giro 3: PULITO** (0 CRITICI, 0 ALTI, 1 MEDIO, 3 BASSI). MEDIO: la doppia copia degli ingressi di Lotus c'è nel
  PDF ("separate memories to store odd- and even-cycle inputs"): riserva tolta, Fable aveva ragione. BASSI: riga 7 tolta
  dalle "fonti di Fable con errori"; rimandi delle righe REALITY; percorso completo del file dei carichi. Tutti
  corretti. Nota del revisore: "ctc" nel titolo della PR #1921 potrebbe voler dire chip-to-chip; prima di dare un
  numero sulla novità di S1 va letto il codice della PR (oggi il documento non ne dà).
- **Giro 4: PULITO** (0 CRITICI, 0 ALTI, 0 MEDI, 1 BASSO: "MISURATO leggendo l'articolo" per Lotus diventa
  RIPORTATO, corretto).
- **Giro 5** (solo etichette e coerenza): **NON PULITO** (1 ALTO, 2 MEDI, 3 BASSI). ALTO: "MISURATO il confronto" su
  3,99× e 3,08×, che sono STIMATI: corretto. MEDI: il 55% di novità di S1 è DICHIARATO da Fable, e il documento non
  deve darne uno: tolto. BASSI: fonti lette solo dal revisore ora marcate "non letto da me"; secondo modo per S3 e
  per la somma aggiunto a `conti_fable.py` (modo 3, frequenze in serie: stessi numeri); etichette STIMATO aggiunte.
  Le correzioni del giro 5 non sono state rilette: è il quinto giro, quindi per la regola di CLAUDE.md mi fermo e lo
  dico a Mirko.
- **Giro 6: PULITO** (0 CRITICI, 0 ALTI, 1 MEDIO, 5 BASSI). Mirko ha scelto "solo giro 6, poi mi fermo": i rilievi sono
  scritti qui e **non ancora corretti** (motivo: stop chiesto da Mirko; nessuno cambia una conclusione, il revisore
  ha rifatto i valori e sono giusti).
  - MEDIO: +11%, +16%, +0/+40%, 71-93% e 0,25-0,56 µs non sono nel programma (rifatti a mano dal revisore: giusti); la
    riga REALITY "ogni numero rifatto in due modi" è troppo forte; il modo 3 non copre 5,46× "di Fable", S2 e FireAxe.
  - BASSI: Verilator 9,27 kHz è RIPORTATO, non STIMATO; banda 4-9 GB/s e probabilità di Fable (40%, 8%, 3%) sono
    DICHIARATE; "novità bassa" di S1 va scritto "non verificata"; il 9% di margine è sul tempo dello scambio
    (10,9 µs contro 10), sulla velocità è +2,7% (3,08 / 3).

