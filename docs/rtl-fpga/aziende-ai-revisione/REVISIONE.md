# Revisione indipendente dell'analisi "aziende di chip AI" e censimento largo (17/12/2026)

Richiesta di Mirco (17/12, 14:58 e 14:59 UTC, thread "Rivedere l'analisi delle aziende di chip AI"): giudicare tutta
l'analisi in `../aziende-ai/` (ANALISI.md, FONTI-GREZZE.md, calcoli/) e i giudizi che il coordinatore ne ha tratto;
**trovare le altre aziende che fanno chip, non solo le 13** (le 13 erano un esempio). Fatto da un'altra sessione,
che non ha scritto l'analisi. 0 €, solo fonti pubbliche, nessun contatto con aziende. Scritto solo in questa
cartella: nessun file del motore, del compilatore, dell'interprete, della fase 2 o dell'analisi originale toccato.

**Cosa vendiamo e a chi (riga di riferimento, `../PIANO-v4.md` §2):** ore di simulazione RTL più veloci di Verilator,
dentro la CI, a startup di chip (RISC-V, IA) che usano Verilator e non comprano emulatori. Ogni numero qui sotto
riguarda chi progetta chip digitali per l'IA e come li verifica; il resto non si conta.

Etichette: MISURATO (contato da me o dai miei programmi su fonti lette), DICHIARATO (lo dice l'azienda o il venditore),
RIPORTATO (lo dice una fonte terza o un file del repo), STIMATO (ragionamento o conto mio).

## 1. In breve

1. **Sono solo 13 le aziende che fanno chip per l'IA? No.** Ne ho trovate **169** con una fonte pubblica ciascuna
   (MISURATO, `dati/censimento.csv`), più 18 trovate solo nella ricerca sugli emulatori (Akeana, Snowcap,
   Upscale AI, Chain Reaction, Hygon, Black Sesame, TetraMem e altre): **circa 186 in tutto** (169 + 18, meno Sapeon, che oggi è dentro Rebellions; alcune delle 18, come Akeana e Codasip, fanno core
   RISC-V più che chip per l'IA). L'unico conteggio pubblicato è di
   Jon Peddie Research: **146 aziende indipendenti di processori IA a fine 2025**, 21 già comprate o
   fallite, 28 miliardi $ investiti (RIPORTATO, [Electronic Design 28/01/2026](https://www.electronicdesign.com/technologies/embedded/article/55353724/is-it-make-or-break-time-for-ai-processor-startups),
   frase letta da me), 135 nel primo trimestre 2026 (RIPORTATO via heise, non letto da me). Le 13 di Mirco sono
   circa il 7% del totale e quasi tutte fra le più finanziate.
2. **Chip digitali in generale:** solo in Cina **3.901 aziende di progettazione di chip nel 2025** (3.626 nel 2024,
   3.451 nel 2023; RIPORTATO, [TechNode 01/12/2025](https://technode.com/2025/12/01/chinas-chip-design-progress-in-2025-positive-signs-but-some-old-problems/);
   la pagina non dice da chi vengono le cifre). Per Stati Uniti, Europa e mondo non ho trovato un numero pubblico (SIA e GSA danno solo
   fatturati); Sifted conta 113 startup europee di chip (RIPORTATO). Dettagli in `dati/censimento-fonti.md`.
3. **Il campione di 13 è rappresentativo per l'emulatore? Abbastanza, ma esagera un po'.** Su 92 aziende cercate
   (le 13 + 79 nuove, senza le big tech), 61 hanno annunci o storie leggibili sul flusso di verifica. Di queste
   **45 su 61 (74%) nominano un emulatore**, 14 su 61 (23%) no, 2 solo prototipo FPGA (MISURATO, `calcoli/risultato_conta_emu.txt`,
   rifatto con awk). Nelle 13 è 11 su 13 (85%), nelle 79 nuove 34 su 48 (71%). La differenza non è significativa
   (Fisher p = 0,48, `calcoli/fisher.py`, rifatto con `calcoli/fisher.awk`). Attenzione: "nomina" non vuol dire "possiede". La prova che
   l'azienda usa un emulatore suo o a noleggio c'è solo per **9 su 92** (classe P).
4. **La scoperta più importante è un'altra: Verilator.** Lo nominano **2 aziende su 92** (Fractile e Tenstorrent),
   cocotb 3 su 92 (MISURATO). Delle 14 aziende che non nominano l'emulatore, solo Fractile nomina Verilator; 10 su 14
   chiedono UVM e 3 su 14 nominano un simulatore commerciale (VCS, Xcelium, Questa o "strumenti Cadence e Synopsys");
   le altre non dicono lo strumento (MISURATO, `calcoli/risultato_conta_emu.txt`). Quindi del cliente del piano
   ("usano Verilator **e** non comprano emulatori") la parte più stretta nei dati è "usano Verilator". Soluzione al
   §5, punto S1.
5. **Il giudizio del coordinatore "11 su 13 hanno già un emulatore" è scritto male**: l'analisi dice "nominano"; il
   possesso è provato solo per Etched. La sua mossa 1 ("tutte le startup ai primi anni non hanno l'emulatore") è
   **smentita per la parola "tutte"**: EnCharge AI (serie B) ha un emulatore Veloce. Il resto è un indizio, non una
   prova: fra le seed/A/B con dati 9 su 14 nominano l'emulazione negli annunci, e due aziende giovani lo **noleggiano
   nel cloud** (NeuReality, Akeana; SiMa.ai l'ha noleggiato e poi comprato). La mossa 2 (blocchi nella CI) perde sui
   test corti; la mossa 3 (tile compilata una volta) è giusta per il tempo di compilazione ma non per lo "spazio".
   Dettagli e soluzioni al §4.
6. **Non è un motivo per chiudere niente.** I clienti possibili ci sono, ma vanno trovati uno per uno: 14 aziende non
   nominano l'emulatore (§3.3; non vuol dire che non l'abbiano), più 31 di cui non si è trovato niente. Cambiano il
   concorrente probabile (simulatore commerciale ed emulatore a noleggio, non solo Verilator) e il lavoro che conta
   (il banco del cliente, UVM). Le soluzioni sono al §5, ognuna con un costo in ore e un piano B.

## 2. Quante aziende fanno chip per l'IA

File: `dati/censimento.csv` (169 righe, una per azienda, con paese, tipo, stato, fase di finanziamento, raccolto,
fonte), `dati/censimento-fonti.md` (liste usate, totali pubblicati, limiti). Conteggi rifatti da me con awk sul file
(MISURATO, stesso risultato del lavoratore che l'ha costruito).

| Tipo | Aziende | | Fase | Aziende |
| --- | --- | --- | --- | --- |
| acceleratore per datacenter | 44 | | seed | 11 |
| edge / embedded | 41 | | serie A | 16 |
| cinesi (GPU e IA) | 25 | | serie B | 16 |
| fotonica / analogico | 18 | | serie C | 17 |
| chip interni di big tech | 15 | | D e oltre | 14 |
| IP (core da licenziare) | 11 | | quotate | 29 |
| interconnessione | 6 | | comprate | 7 |
| non verificato | 9 | | non trovata | 59 |

Paesi: USA 73, Cina 42, Regno Unito 9, Corea 7, Israele 6, Giappone 5, poi altri (MISURATO).
Startup in fase iniziale (seed, A, B) con fase verificata: **43** (MISURATO); con le 59 senza fase trovata il
numero vero è più alto.

Limiti (detti, non nascosti): le cifre di raccolta vengono soprattutto da due aggregatori non ufficiali
(newmarketpitch, valueaddvc), con le contraddizioni scritte nella colonna `nota`; circa 30 righe vengono da liste
vecchie (GitHub basicmi, survey MIT LAICS) e possono essere aziende chiuse; Hygon, Black Sesame, Sophgo e
Intellifusion mancano dal censimento (sono nella ricerca sugli emulatori o da aggiungere). Il budget di ricerche web
del turno è finito prima di completarle: si completano nel prossimo turno (§7).

## 3. Chi ha un emulatore, nel campione largo

### 3.1 Metodo

Per ogni azienda: annunci di lavoro di verifica ed emulazione, storie dei venditori (Cadence, Synopsys, Siemens),
articoli. Classi: **P** prova che usa un emulatore suo o a noleggio (storia del venditore o annuncio che descrive la
loro piattaforma); **A** un annuncio chiede o nomina l'emulazione (non prova il possesso); **F** solo prototipo su
FPGA; **N** annunci di verifica letti, emulazione mai nominata; **X** niente trovato sul flusso. File:
`dati/emulatore-13.csv` (le 13, dalle schede di ANALISI.md), `dati/emulatore-usa-canada.csv` (37 + 6 big tech),
`dati/emulatore-resto-del-mondo.csv` (42). Ogni riga ha citazione e link. La fase di finanziamento mancante è presa dal censimento dove c'era (scritto "dal censimento" nella cella); quando
un'azienda ha cambiato nome e ripreso le serie (Velaura, ex Auradine) conta la fase più alta raggiunta (deciso da
Claude, da rivedere).

### 3.2 Risultati (MISURATO, `calcoli/conta_emu.py`, rifatto con `calcoli/conta_emu.awk`: stessi numeri)

| Gruppo | Aziende | P | A | F | N | X | Nominano l'emulatore, fra chi ha dati |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Le 13 di Mirco | 13 | 1 | 10 | 1 | 1 | 0 | 11 su 13 (85%) |
| Le 79 nuove (Sapeon, ora dentro Rebellions, è contata anche a parte: X, non cambia le percentuali) | 79 | 8 | 26 | 1 | 13 | 31 | 34 su 48 (71%) |
| Tutte | 92 | 9 | 36 | 2 | 14 | 31 | 45 su 61 (74%) |
| Solo seed, A, B | 23 | 1 | 8 | 1 | 4 | 9 | 9 su 14 (64%) |
| Big tech (Google, Meta, Microsoft, AWS, Tesla, OpenAI) | 6 | 0 | 6 | 0 | 0 | 0 | 6 su 6 |

- **P (9):** Etched (16 ZeBu Server 5), SiMa.ai (ZeBu Cloud, poi ZeBu in casa), Ampere (Palladium), Akeana
  (Palladium Emulation Cloud), EnCharge AI (Veloce, serie B), Rebellions (ZeBu), NeuReality (ZeBu Cloud), Enflame
  (Palladium Z1, 2020), Black Sesame (ZeBu e HAPS, 2020).
- **Il noleggio nel cloud esiste ed è usato da startup.** NeuReality: "Rather than go through the costly,
  time-consuming process of building its own semiconductor emulation infrastructure" ha scelto ZeBu Cloud (DICHIARATO
  da Synopsys, [pagina](https://synopsys.com/blogs/chip-design/ai-chip-design-cloud-eda-tools-neureality.html), letta
  da me). Akeana: "Akeana adopted Cadence's Xcelium Logic Simulator, Palladium Emulation Cloud" (DICHIARATO da
  Cadence, [pagina](https://www.cadence.com/en_US/home/resources/success-stories/akeana-case-study-ss.html), letta da
  me). Quindi "non ha comprato un emulatore" non vuol dire "non usa un emulatore".
- **Verilator: 2 su 92; cocotb: 3 su 92** (Fractile, Tenstorrent; più Olix per cocotb). Nessuno dei 79 nuovi annunci
  lo nomina.

### 3.3 Le aziende senza emulazione nominata (classe N, 14)

N vuol dire "non nominata negli annunci letti", non "non ce l'hanno": delle 5 aziende senza emulazione del vecchio
campione di `../testbench-clienti/STIMA.md`, 3 la nominano in annunci trovati oggi. Normal Computing era N al primo
giro ed è A: un secondo annuncio chiede "emulation" fra i requisiti in più (già nel file del repo
`lab/rtl-fpga/testbench-clienti/aziende.csv`, riga 17).

Fractile, Tensordyne (ex Recogni), Eliyan, Quadric, Unconventional AI (seed, 475 M$), TetraMem,
femtoAI, Syntiant, EdgeQ, DeepX, Mobilint, EdgeCortix, Preferred Networks (MN-Core), Semron. Fra queste ci sono anche aziende non giovani (DeepX e Syntiant in serie D, Preferred Networks).
Strumenti nominati: UVM 10 su 14; simulatore commerciale 3 su 14 (DeepX, EdgeCortix, Unconventional AI in modo
generico); Verilator 1 su 14 (Fractile); per le altre lo strumento non è detto (MISURATO, `calcoli/conta_emu.py`). Esempio controllato da
me: Unconventional AI chiede "UVM/SystemVerilog" e "industry standard tools from companies such as Cadence and
Synopsys", niente emulazione ([annuncio](https://jobs.a16z.com/jobs/unconventional-ai/4508721009--ai-silicon-design-verification)).

### 3.4 Limiti

- 31 aziende su 92 sono X: per molte cinesi e alcune europee la ricerca si è fermata per il budget, **non** è un no.
- "A" è un annuncio, non un acquisto: una startup può chiedere esperienza di emulazione e poi noleggiarla o non averla.
- Le 13 sono classificate da me sulle schede di ANALISI.md, con la stessa regola (Etched P, Fractile N, Olix F, le
  altre A). Positron è A: la pagina che descriveva il loro Palladium multi-rack è stata tolta e l'analisi la riporta
  in parafrasi.

## 4. Revisione: analisi originale e giudizi del coordinatore

Ogni rilievo ha voto, prova e soluzione. Voti: ALTO (cambia una conclusione), MEDIO (cambia un numero o una frase
importante), BASSO.

### 4.1 Analisi originale (`../aziende-ai/ANALISI.md`)

Cosa ho controllato ed è giusto: i 6 programmi in `calcoli/` rigirano con uscita uguale ai file salvati (MISURATO:
`conta.py`, `conta.awk`, `ore.py`, `diff` vuoto); la tabella delle 13 coincide con il CSV; 11/13 "nominano un
emulatore" e il possesso provato solo per Etched sono scritti bene; la frase Synopsys su Etched ("Etched deployed 16
units of ZeBu Server 5 for complete Sohu chip emulation") è giusta (letta da me); i rapporti Parendi sono rifatti
con N × N − 3 core; la §1 punto 3 dice chiaramente cosa non si sa sulla compilazione dell'emulatore. L'analisi ha
fatto 5 giri di gstack e di revisore esterno, l'ultimo PULITO; le correzioni del giro 5 di gstack (1 ALTO, i
core di Parendi) sono scritte in ANALISI.md come "non ancora riletti da un revisore nuovo" (riga 501): qui le ho
rilette io e i rapporti di `../aziende-ai/calcoli/risultato_conta.txt` usano già N × N − 3 core.

| # | Voto | Rilievo | Prova | Soluzione |
| --- | --- | --- | --- | --- |
| A1 | ALTO | Il campione largo citato in §1 punto 2 ("5 aziende su 19 senza emulazione né prototipi", da `../testbench-clienti/STIMA.md`) è superato: oggi d-Matrix, Axelera e Tenstorrent nominano l'emulazione | `dati/emulatore-*.csv`: d-Matrix A, Axelera A, Tenstorrent A; delle 5 restano Fractile (N) e Codasip (X) | Usare il numero nuovo: 14 su 61 con dati senza emulazione nominata (23%), su 92 aziende |
| A2 | ALTO | L'analisi non dice che la parte stretta del cliente è "usa Verilator" (2 su 13, e 2 su 92 nel campione largo), non "non ha l'emulatore" | §3.2 | Riscrivere la riga del cliente (§5 S1): per le aziende N il concorrente probabile è il simulatore commerciale (STIMATO: 10 su 14 chiedono UVM; solo 3 nominano lo strumento) |
| A3 | MEDIO | Manca l'emulazione a noleggio nel cloud (ZeBu Cloud, Palladium Cloud), usata da startup | NeuReality, Akeana, SiMa.ai (§3.2) | Metterla fra i concorrenti del segmento "startup senza emulatore", con il confronto di prezzo (§5 S3) |
| A4 | BASSO | 13 aziende scelte, non estratte: la percentuale con emulatore è un po' più alta che nel campione largo | 85% contro 71%, Fisher p = 0,48 | Dire "nel campione largo 74%" invece di 11 su 13 quando si parla del mercato |

### 4.2 Giudizi del coordinatore (messaggi del 17/12, 14:52 e 14:56 UTC)

| # | Voto | Giudizio | Verdetto | Prova | Soluzione |
| --- | --- | --- | --- | --- | --- |
| C1 | ALTO | "Le altre 11 hanno già un emulatore (MISURATO dagli annunci)" | **Scritto male.** Gli annunci dicono che 11 lo **nominano**; il possesso è provato per 1 (Etched) | ANALISI.md §1 punto 1; §3.2 qui: P 9 su 92 | Dire "11 su 13 nominano l'emulazione; nel campione largo 74%; possesso provato in 9 su 92" |
| C2 | MEDIO | "L'emulatore corre 20-70 volte più veloce di noi" | **In parte.** 21,6-50,4 volte è Palladium contro il nostro **traguardo** (27,8 kHz, non misurato), su SoC Samsung a livello di porte; 71,9 è un emulatore su FPGA | `../aziende-ai/calcoli/risultato_conta.txt` | Scrivere "21,6-50,4 volte il nostro traguardo (STIMATO)" |
| C3 | MEDIO | "Il loro chip intero non entra nelle nostre 8 FPGA" | **Plausibile, non calcolato.** L'unico dato è che Etched usa 16 ZeBu Server 5; né la capacità di uno ZeBu Server 5 né quella del nostro motore in porte sono scritte nel repo o nella pagina Synopsys (letta da me) | ANALISI.md §1 punto 4 (STIMATO) | Calcolo della capacità del motore in operazioni FNX-IR su 8 FPGA dai dati della fase 2 (`../fase2/NUMERI.md`), confrontato con i chip di cui esiste un numero pubblico. 2-4 h STIMATE, 0 € |
| C4 | BASSO | "Ci resta una fascia stretta, da misurare" | **Giusto**, e adesso c'è un bordo calcolato | `calcoli/risultato_pareggio.txt` | Vedi sotto: pareggio a 46-58 minuti di Verilator per compilazione |
| C5 | ALTO | Mossa 1: "tutte le startup ai primi anni" non hanno l'emulatore, "sono tante" | **Smentito per "tutte"**: EnCharge (serie B) ha un emulatore Veloce (provato). Il resto è un indizio: 9 su 14 seed/A/B nominano l'emulazione negli annunci (non prova il possesso); NeuReality e Akeana lo noleggiano (fase non trovata); fra le 14 seed/A/B con dati nessuna nomina Verilator (Fractile, l'unica azienda N con Verilator, è in serie C) | §3.2, §3.3 | §5 S1 e S3: cliente = aziende senza emulatore **che simulano con strumenti commerciali**; concorrente = licenze VCS/Xcelium e emulazione a noleggio |
| C6 | ALTO | Mossa 2: blocchi nella CI "a ogni modifica" | **Perde sui test corti.** La nostra compilazione misurata (2.202-2.711 s) contro circa 377 s di Verilator: per vincere servono test che su Verilator durano in tutto **46-58 minuti per compilazione** al 3× (25-44 milioni di cicli) e **91-117 minuti** all'1,5× (51-88 milioni, caso con un banco UVM); e fino a circa 6 core Rocket il metodo a molti core perde o pareggia anche in velocità (Parendi 0,49-0,52 a 1 core, 0,96-1,08 a 6 core) | `calcoli/pareggio.py`, `pareggio.awk` (STIMATO); ANALISI.md §1 punto 3 | Puntare sulle **regressioni notturne** di sottosistemi grandi (molti test su una sola compilazione, così la compilazione si paga una volta), non sul singolo commit; accorciare la compilazione con I1 |
| C7 | MEDIO | Mossa 3: con la tile compilata una volta "il chip occupa molto meno spazio" | **Non sostenuto.** I1 mette "lo stesso programma su N gruppi di core": ogni copia della tile ha ancora i suoi core e il suo stato. Risparmia tempo di compilazione (da misurare), non posto nelle FPGA | ANALISI.md §5 I1 | Togliere "spazio"; se si vuole risparmiare posto, misurare quanto della memoria di un core è programma (condivisibile fra copie) e quanto è stato (no): 2-4 h STIMATE sui programmi già compilati della fase 2, 0 €, prima di prometterlo |
| C8 | BASSO | "Un emulatore costa milioni" | **Non verificato:** nessuna fonte nel repo e il budget di ricerche del turno è finito | - | Cercarlo nel prossimo turno; in ogni caso il confronto giusto è con il **noleggio** (ZeBu Cloud, Palladium Cloud), non con l'acquisto |
| C9 | - | "8-14 ore a 0 €" per la tile compilata una volta | **Giusto**: coincide con I1 di ANALISI.md | ANALISI.md §5 I1 | - |

**Conto del pareggio (C6), STIMATO.** Tempo totale = compilazione + cicli / velocità. Dati: nostra compilazione
2.202-2.711 s (MISURATO nel repo, Rocket a 64 core, somma di corse diverse), Verilator 377 s (STIMATO, metà di
754,9 s). Le velocità sono di chip vicini ma non uguali al 64 core: Verilator migliore su lr10 (97 core) 9,27 kHz e su
lr8 (61 core) 12,52 kHz (RIPORTATO, Parendi); noi 3 volte (traguardo, non misurato) o 1,5 volte (vicino al caso UVM di
STIMA.md). Pareggio = (2.202 − 377) / (1/9.270 − 1/27.800) = 25,4 milioni di cicli; con lr8 34,3; con 2.711 s
32,5-43,8; all'1,5× 50,8-87,7 milioni. In minuti di Verilator il pareggio non dipende dal chip: 1,5 volte la
differenza di compilazione al 3× (46-58 min), 3 volte all'1,5× (91-117 min). Rifatto con la formula chiusa in
`pareggio.awk`: uguale.
Il numero vale per una compilazione: dieci test da 3 milioni di cicli sulla stessa compilazione contano 30 milioni.

## 5. Soluzioni proposte (ognuna da approvare da Mirco prima di partire)

- **S1. Riga del cliente, nuova versione (proposta, decisione di Mirco):** "startup di chip IA e RISC-V senza emulatore proprio, che fanno
  girare regressioni lunghe (decine di milioni di cicli per compilazione) su sottosistemi grandi, oggi su Verilator o
  su simulatori commerciali". Da cercare fra le 14 del §3.3 e le 31 classe X, controllando per ognuna che
  l'emulatore non ci sia. Cambia il confronto: contro VCS/Xcelium e contro il
  noleggio di ZeBu Cloud/Palladium Cloud, non solo contro Verilator. Costo: 0 h di codice, è una frase del piano.
  Piano B: se il confronto con i simulatori commerciali non si può misurare gratis (licenze), usare i confronti
  pubblicati Verilator contro simulatori commerciali, con l'etichetta RIPORTATO.
- **S2. Il banco del cliente prima della velocità pura.** 10 delle 14 aziende N chiedono UVM, che si usa
  soprattutto con simulatori commerciali (STIMATO): senza un modo di tenere il loro banco UVM sul loro simulatore e il chip sul nostro motore, non c'è
  prodotto per loro. È già stimato in `../testbench-clienti/STIMA.md` (con la velocità che scende a 1,4-2,1 volte):
  va messo prima nel piano, non dopo la fase 4. Decisione di Mirco.
- **S3. Prezzo contro il noleggio.** Cercare i prezzi pubblici di ZeBu Cloud e Palladium Cloud (se non ci sono:
  dirlo e fermarsi a "prezzo non pubblico"). 1-2 h di ricerca, 0 €.
- **S4. Capacità del motore in porte (C3) e memoria di programma condivisibile (C7).** 2-4 h ciascuna, 0 €, solo
  lettura dei risultati già salvati della fase 2.
- **S5. Completare il censimento** (righe X e fasi "n"; Hygon, Black Sesame, Sophgo, Intellifusion): 2-4 h di ricerca
  nel prossimo turno, 0 €. Piano B: se le fonti cinesi restano illeggibili, tenere X e dirlo.
- **Ordine consigliato:** S5 e S3 (ricerca, poche ore) → I1 di ANALISI.md come già proposto dal coordinatore, ma
  misurando anche S4 → S2 come decisione di piano.

## 6. Cosa ho verificato / cosa NON ho verificato

- **Verificato da me o dai revisori (letto il 17/12):** il conteggio JPR (146, Electronic Design); le citazioni di NeuReality,
  Akeana, EnCharge AI (annuncio che chiede di "Set up and maintain Siemens Veloce emulation and prototyping platforms"),
  Unconventional AI; la frase Synopsys su Etched; tutti i programmi dell'analisi originale e i miei (due modi ciascuno).
- **Raccolto da tre istanze di Claude lavoratrici, controllato a campione da me e dai revisori del giro 1 (circa 12
  citazioni; una classe sbagliata trovata e corretta, Normal Computing da N ad A, e una fase presa dalla riga sbagliata
  del censimento, Lightelligence, corretta):** le righe dei CSV in `dati/`. Le altre citazioni non le ho rilette una per una.
- **NON verificato:** il prezzo di un emulatore (C8); il numero di aziende di progettazione fuori dalla Cina; la
  capacità del nostro motore in porte (C3); le fasi di finanziamento delle 59 righe "n"; per le aziende cinesi, se le
  restrizioni USA impediscano oggi l'uso di Palladium o ZeBu (il lavoratore ha trovato solo l'Entity List e la
  licenza EDA di maggio-luglio 2025, RIPORTATO in `dati/emulatore-resto-del-mondo.csv`).
- **Stima del lavoro:** la stima non è stata scritta prima di partire, come chiede la regola del progetto; la
  durata reale è nel §7, e dal prossimo lavoro la stima si scrive prima.

## 7. Revisione gstack e revisore esterno

gstack 1.112.1.0 (commit `37b3e49df`, installato non modificato in `~/.claude/skills/gstack`), skill
`plan-ceo-review` HOLD SCOPE, seguita da un'altra istanza di Claude (rapporti in `gstack/`). Revisore esterno: a ogni
giro un'istanza di Claude nuova con solo i file e la domanda (verdetti in `gstack/revisore-esterno.md`).

| Giro | gstack `plan-ceo-review` | Revisore esterno | Correzioni |
| --- | --- | --- | --- |
| 1 | NON PULITO: 0 CRITICO, 1 ALTO (strumenti delle aziende N), 3 MEDIO (fasi di Lightelligence e Olix; pareggio 64 core contro lr10; N trattato come "senza emulatore"), 4 BASSO (SiMa.ai, Biren, Fisher senza programma, percorso `/tmp`) | NON PULITO: 0 CRITICO, 1 ALTO (lo stesso), 2 MEDIO (Normal Computing è A; C5 usa "nomina" come "ha"), 3 BASSO | tutte fatte; conteggi rifatti dai programmi |
| 2 | 0 CRITICO, 0 ALTO, 1 MEDIO (correzioni del giro 1 a metà: fase di Houmo AI, Fisher senza secondo modo, totale 187), 5 BASSO ("2 volte" invece di 3; 72% invece di 74%; Tachyum serie C; nota sul giro 5 dell'analisi; Fractile non è giovane) (`gstack/02-...`) | **PULITO**: 0 CRITICO, 0 ALTO, 1 MEDIO (72% invece di 74%), 3 BASSO ("2 volte"; 18 aziende in più sono meno, AWS e Sapeon, ma AWS era sbagliato: il giro 3 lo ha corretto, totale 186; Houmo AI) | fatte: Houmo B e Tachyum C nei dati, `fisher.awk`, fasi del §2 rifatte (B 16, C 17, iniziali 43); le fasi delle 13 sono state completate solo al giro 3 |
| 3 | 0 CRITICO, 0 ALTO, 1 MEDIO (fasi delle 13 ancora "n" e regola per Velaura non scritta: seed/A/B passa a 9 su 14), 3 BASSO (totale 186, non 185; link di Tachyum; intestazione di `fisher.py` e conteggi cocotb senza secondo modo) (`gstack/03-...`) | **PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO (totale 186) | fatte tutte: fasi delle 13 dal censimento, regola Velaura scritta, totale 186, link Tachyum, `conta_emu.awk` conta anche cocotb e Verilator fra le giovani |
| 4 | 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO ("15" invece di "14" in C5; nota AWS nel giro 2; fonte del dato vecchio di Tachyum) (`gstack/04-...`) | **PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO ("15" in C5; Sapeon contata due volte fra le 92; attribuzione di TechNode a ICCAD) | fatte tutte; rilette al giro 5 |
| 5 | 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSO (riga del giro 4 fuori tabella; nota AWS nella colonna sbagliata; "fiera ICCAD" ancora in `censimento-fonti.md`) (`gstack/05-...`) | **PULITO**: 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSO ("sotto circa 6 core": lr3 a 6 core perde ancora, 0,96; tabella del §7) | fatte, solo forma; **non rilette** da un revisore nuovo (limite di 5 giri della regola) |

**Esito:** 5 giri. Il revisore esterno è PULITO ai giri 2, 3, 4 e 5 (zero critici e zero alti); gstack non ha trovato
critici o alti dal giro 2 al giro 5 e niente di medio ai giri 4 e 5. Le ultime correzioni (giro 5) sono di forma, non
cambiano numeri, e non sono state rilette perché la regola si ferma a 5 giri.
