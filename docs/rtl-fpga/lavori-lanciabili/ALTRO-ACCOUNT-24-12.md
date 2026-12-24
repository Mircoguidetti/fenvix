# Lavori per un altro account Claude, fino a domani mattina (24/12/2026)

**Sì, tre lavori reggono, più uno corto.** Ordine: prima il lavoro 1; se i crediti bastano per più sessioni insieme, anche 2, 3 e 4: non si toccano fra loro.
Vale se è un account Claude con Claude Code sul web o sul computer. Se è un altro tipo di credito, questi testi non servono.

| | Lavoro | Perché | Se si ferma a metà |
| --- | --- | --- | --- |
| 1 | Caccia agli errori silenziosi del traduttore | è la prima condizione per vendere: zero risultati sbagliati senza avviso | ogni errore trovato vale da solo |
| 2 | Prova matematica dello scambio fra FPGA | un metodo mai usato qui; trova i blocchi che le prove a caso non vedono, prima delle sintesi a pagamento | ogni modulo provato vale da solo |
| 3 | Tutti i 97 core di lr10 al lavoro nel motore | già pronto e rivisto alle 14:19, aspettava solo un sì | le prove sono in fila, ognuna dà un numero |
| 4 | Come proteggere motore e licenza | il repository è pubblico e non ha una licenza; decisione di Mirco | è un documento, corto |

**Scartati:**
- **Banchi UVM pubblici:** i 25 banchi del lavoro e dell'esame si scelgono da quell'elenco a gennaio. Aprirli adesso, e soprattutto passarli nel convertitore, può bruciare quelli dell'esame.
- **E2 (scambio nel circuito):** è il lavoro più urgente del piano, ma va fatto qui e non là: domani mattina resterebbe a metà, lontano dagli altri.
- **Compilatore, UVM, 25 chip:** ci stanno lavorando i thread.

**Prima di incollare:** meglio se l'altro account ha GitHub collegato. Senza non può salvare sul repository, e i testi gli chiedono di dare tutto in un file nella chat. Incollare un testo vale come sì di Mirco a quel lavoro e a salvarlo, in pubblico, su un ramo nuovo del repository (il testo 4 non salva niente lì). Dentro è scritto anche che gstack si usa solo all'inizio e alla fine, non a ogni passo: le ore sono poche. Nessuno dei quattro usa le macchine di GitHub Actions, che servono ai thread.

## Testo 1: traduttore
```
Repository pubblico: https://github.com/Mircoguidetti/fenvix. Questo testo è il mio sì al lavoro: non fermarti a chiedere permessi, vai avanti da solo fino a quando finiscono i crediti (domani mattina).

CLAUDE.md: leggi quello del commit indicato qui sotto; quello del ramo predefinito è vecchio (parla di Java) e non vale. In tre cose vale questo testo e non CLAUDE.md: il mio sì copre tutto il lavoro, quindi non ti fermi dopo ogni passo; il push sul tuo ramo è autorizzato anche se il repository è pubblico, dopo aver controllato che nel diff non ci siano chiavi; gstack si usa due volte sole, sul piano corto e sulla consegna, seguendo a mano le skill plan-eng-review e review di https://github.com/garrytan/gstack (clonato fuori dal repository). Nel tuo ambiente temporaneo puoi installare i pacchetti gratuiti che mancano (autoconf bison clang lld llvm python3-venv make g++ perl).

OBIETTIVO: trovare errori silenziosi del nostro traduttore di Verilog, cioè circuiti in cui la traduzione dà un risultato diverso da Verilator senza nessun avviso. Un circuito che si ferma con un messaggio non è un errore silenzioso. Solo trovare e spiegare, non correggere: un'altra sessione sta correggendo quel codice.

PARTENZA: crea il ramo claude/extra-translator-hunt dal commit 1502b58d0709d0d2c44f4b0ca0e68bfcac6cde10 (sta sul ramo claude/project-thread-onealv). Se il tuo ambiente ti obbliga a un altro nome di ramo usa quello, ma parti da quel commit (se manca nella tua copia: git fetch origin e l'impronta intera). Leggi CLAUDE.md, lab/rtl-fpga/traduttore-radice/LEGGIMI.md e in docs/rtl-fpga/traduttore-radice/ i file PIANO.md, CONSEGNA.md e gstack/21, 22, 23, 24: lì ci sono gli errori già noti, da non ripetere.
Strumenti: bash lab/rtl-fpga/installa.sh, poi source /home/claude/strumenti/ambiente.sh (se cambi cartella: variabile DEST). Un circuito si prova da lab/rtl-fpga/traduttore-radice/front con: python3 -I check.py FILE.sv TOP RESET CLOCK. Esempi per RESET CLOCK: "- clk=2" senza reset, "rst_n clk=2" con reset, "- clk=2,clk2=6@1" con due clock. Sono errori silenziosi gli esiti DIFFERENZA e DUE RISPOSTE SENZA AVVISO. Non lo sono VERILATOR HA DUE RISPOSTE, FERMATO e SENZA RIFERIMENTO. "0 differenze" con NOT COMPARED si conta a parte: è provato solo in parte.

COME: non rifare i generatori a caso che ci sono già. Vai per argomenti del linguaggio: segni e larghezze nelle espressioni, assegnamenti parziali, struct e union, array a più dimensioni, funzioni e task, generate e parametri, case con ? e z, reset asincroni, più clock, latch, memorie, valori iniziali, interfacce e package. Per ognuno scrivi circuiti piccoli e difficili, e tieni una tabella argomento, casi provati, uguali, fermati, diversi. Per ogni "diverso": riducilo al minimo, verifica a mano chi ha ragione secondo lo standard, scrivi file, comando, le due risposte e la causa probabile (file e riga).

LIMITI: usa SOLO circuiti scritti da te. Non scaricare e non aprire raccolte di chip pubblici, in particolare ChiBench: servono per un esame e devono restare mai viste. Scrivi solo in lab/rtl-fpga/extra-translator-hunt/ e docs/rtl-fpga/extra-translator-hunt/. Tutto il resto si legge e basta.

REGOLE: niente spese, niente server, niente GitHub Actions, niente cancellazioni, mai --force, nessuna pull request, nessun altro ramo toccato. Il repository è pubblico: mai chiavi o dati personali. Codice e commit in inglese. Fai commit e push almeno ogni 30 minuti e dopo ogni errore trovato. Se il push non è permesso, dammi in chat un file zip con le due cartelle. Prima di chiamare "errore" un caso, fallo rifare a un subagente nuovo che riceve solo il file e il comando.

CONSEGNA: docs/rtl-fpga/extra-translator-hunt/RISULTATI.md in italiano semplice, aggiornato a ogni push: sì o no all'inizio, tabella degli errori dal più grave, che cosa è stato verificato e che cosa no. Alla fine scrivimi in chat ramo, ultimo commit e i 3 errori più gravi.
```

## Testo 2: scambio
```
Repository pubblico: https://github.com/Mircoguidetti/fenvix. Questo testo è il mio sì al lavoro: non fermarti a chiedere permessi, vai avanti da solo fino a quando finiscono i crediti (domani mattina).

CLAUDE.md: leggi quello del commit indicato qui sotto; quello del ramo predefinito è vecchio (parla di Java) e non vale. In tre cose vale questo testo e non CLAUDE.md: il mio sì copre tutto il lavoro, quindi non ti fermi dopo ogni passo; il push sul tuo ramo è autorizzato anche se il repository è pubblico, dopo aver controllato che nel diff non ci siano chiavi; gstack si usa due volte sole, sul piano corto e sulla consegna, seguendo a mano le skill plan-eng-review e review di https://github.com/garrytan/gstack (clonato fuori dal repository). Nel tuo ambiente temporaneo puoi installare i pacchetti gratuiti che mancano (autoconf bison clang lld llvm python3-venv make g++ perl).

OBIETTIVO: provare con la verifica formale (SymbiYosys) che lo scambio di dati fra le nostre FPGA non perde, non ripete e non mescola dati, non si blocca, e rispetta le regole del bus AXI4. Finora è stato provato solo in simulazione, con prove a caso e guasti. Solo trovare e spiegare, non correggere i file originali.

PARTENZA: crea il ramo claude/extra-exchange-formal dal commit 4865571607451b7b687f17bd899cbb7a1a4c9705 del ramo claude/agenti. Se il tuo ambiente ti obbliga a un altro nome di ramo usa quello, ma parti da quel commit (se manca nella tua copia: git fetch origin e l'impronta intera). Leggi CLAUDE.md, docs/rtl-fpga/scambio-pcim/SCAMBIO.md (il contratto: comanda lui), PROGETTO-scambio.md e RISULTATI-scambio.md nella stessa cartella, docs/rtl-fpga/exchange-shell/RISULTATI.md.
Strumenti: per Verilator e z3 bash lab/rtl-fpga/installa.sh. Per la verifica formale preferisci OSS CAD Suite dalle release GitHub di YosysHQ, scaricata fuori dal repository. Se non si scarica: in un ambiente Python a parte pip install --only-binary :all: yowasp-yosys==0.72.0.0.post1310, poi export YOSYS=yowasp-yosys SMTBMC=yowasp-yosys-smtbmc WITNESS=yowasp-yosys-witness PATH="$PATH:/home/claude/strumenti/venv/bin", e nel file .sby il motore "smtbmc z3" (yices e abc lì non ci sono). read_verilog -sv legge i file dei passi 1-4 e fnx4_passo; per fnx4_raccolta e fnx4_consegna usa read_slang --threads 1. Prima di tutto fai girare una prova minima su exchange_skid.

COME, un modulo alla volta e in quest'ordine: (1) lab/rtl-fpga/exchange-shell/rtl/exchange_skid.sv e exchange_ocl_tap.sv; (2) lab/rtl-fpga/scambio-pcim/rtl/fnxs_send.sv; (3) fnxs_receive.sv; (4) fnxs_exchange.sv; (5) solo se resta tempo, lab/rtl-fpga/core-v4/rtl/fnx4_raccolta.sv, fnx4_consegna.sv e fnx4_passo.sv, con il contratto docs/rtl-fpga/isa-v4/ISA-v4.md. Rimpicciolisci con i parametri dei moduli e con l'ingresso ring_a. Altre code sono localparam, i dati sono a 512 bit con CRC e i campanelli si ripetono ogni 512 cicli: se la prova non finisce, fai nella tua cartella una copia con code più corte o CRC semplificato, scrivi ogni differenza e di' chiaramente che la prova vale per la copia. Per ogni modulo: le proprietà in un file a parte, prima bmc, poi cover (per essere sicuro che la prova non sia vuota), poi prove se riesce. Scrivi sempre la profondità in cicli e le ipotesi sull'ambiente: una prova fino a N cicli non è una prova per sempre. Metti anche un guasto apposta per proprietà: la prova lo deve vedere.
Ogni violazione va rifatta in Verilator sul file originale prima di chiamarla errore: spesso è un'ipotesi sbagliata sull'ambiente.

LIMITI: scrivi solo in lab/rtl-fpga/extra-exchange-formal/ e docs/rtl-fpga/extra-exchange-formal/. Tutto il resto si legge e basta.

REGOLE: niente spese, niente server, niente GitHub Actions, niente cancellazioni, mai --force, nessuna pull request, nessun altro ramo toccato. Il repository è pubblico: mai chiavi o dati personali. Codice e commit in inglese. Fai commit e push almeno ogni 30 minuti e dopo ogni modulo. Se il push non è permesso, dammi in chat un file zip con le due cartelle. Ogni errore lo fa rifare un subagente nuovo che riceve solo il file e il comando.

CONSEGNA: docs/rtl-fpga/extra-exchange-formal/RISULTATI.md in italiano semplice, aggiornato a ogni push: sì o no all'inizio, tabella modulo, proprietà, esito, profondità, ipotesi; errori dal più grave; che cosa non è provato. Alla fine scrivimi in chat ramo, ultimo commit e gli errori veri.
```

## Testo 3: lr10
```
Repository pubblico: https://github.com/Mircoguidetti/fenvix. Questo testo è il mio sì al lavoro: non fermarti a chiedere permessi, vai avanti da solo fino a quando finiscono i crediti (domani mattina).

CLAUDE.md: leggi quello del commit indicato qui sotto; quello del ramo predefinito è vecchio (parla di Java) e non vale. In tre cose vale questo testo e non CLAUDE.md: il mio sì copre tutto il lavoro, quindi non ti fermi dopo ogni passo; il push sul tuo ramo è autorizzato anche se il repository è pubblico, dopo aver controllato che nel diff non ci siano chiavi; gstack si usa due volte sole, sul piano corto e sulla consegna, seguendo a mano le skill plan-eng-review e review di https://github.com/garrytan/gstack (clonato fuori dal repository). Nel tuo ambiente temporaneo puoi installare i pacchetti gratuiti che mancano (autoconf bison clang lld llvm python3-venv make g++ perl).

OBIETTIVO: far lavorare tutti i 97 core del chip lr10 dentro il modello del nostro motore, con risultati uguali a Verilator a ogni ciclo, e misurare se la velocità di Verilator cambia quando lavorano tutti i core.

PARTENZA: crea il ramo claude/extra-lr10-all-cores dal commit c0278b0bfdab9e69d0264563f051394f37624aae del ramo claude/agenti. Se il tuo ambiente ti obbliga a un altro nome di ramo usa quello, ma parti da quel commit (se manca nella tua copia: git fetch origin e l'impronta intera). Leggi CLAUDE.md e docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-lr10-kit.md: contiene ingressi, commit da leggere, trappole e le 7 prove nell'ordine da seguire. Dove parla di GitHub Actions o del coordinatore, valgono invece le regole qui sotto. Poi lab/rtl-fpga/lr10-program/README.md. Primo comando: bash lab/rtl-fpga/installa.sh.

COME: segui le prove 1-6 in ordine, una alla volta, e salva il risultato di ognuna prima della successiva. La compilazione di lr10 vuole circa 2 ore e 10,4 GB di memoria: non lanciare altro insieme. Se la macchina ha meno di 14 GB liberi, fai solo le prove sul chip piccolo 3x3 e scrivilo. I passi oltre 30 minuti vanno in sottofondo, con il tempo massimo alzato a 2 ore e un registro su file: non chiudere il turno finché girano. Per le corse del modello usa pezzi che si riprendono, come fa lab/rtl-fpga/lr10-program/run_long.sh. La prova 2 (velocità) si fa senza altri programmi accesi; se la macchina è condivisa e i tempi ballano, scrivi quanto ballano.

LIMITI: scrivi solo in lab/rtl-fpga/lr10-all-cores/ e docs/rtl-fpga/lr10-all-cores/. Tutto il resto si legge e basta. Chip scaricati, chip convertiti, programmi compilati e tracce restano fuori dal repository: solo script, registri di testo e impronte.

REGOLE: niente spese, niente server, niente GitHub Actions, niente cancellazioni, mai --force, nessuna pull request, nessun altro ramo toccato. Il repository è pubblico: mai chiavi o dati personali. Codice e commit in inglese. Fai commit e push dopo ogni prova e almeno ogni ora. Se il push non è permesso, dammi in chat un file zip con le due cartelle. Prima della consegna fai rileggere codice e risultati a un subagente nuovo che riceve solo i file e la domanda.

CONSEGNA: docs/rtl-fpga/lr10-all-cores/RISULTATI.md in italiano semplice, aggiornato a ogni prova: sì o no all'inizio, una riga per prova con il numero misurato, che cosa non è verificato. Alla fine scrivimi in chat ramo, ultimo commit e il rapporto di velocità di Verilator.
```

## Testo 4: protezione
```
Repository pubblico: https://github.com/Mircoguidetti/fenvix, ramo claude/agenti. Questo testo è il mio sì al lavoro: non fermarti a chiedere permessi. Leggi il CLAUDE.md del ramo claude/agenti: quello del ramo predefinito è vecchio (parla di Java) e non vale. gstack si usa una volta, sulla consegna, seguendo a mano la skill plan-ceo-review di https://github.com/garrytan/gstack.

OBIETTIVO: dirmi come proteggere il nostro prodotto (un motore su FPGA che simula chip, con il suo compilatore), dato che tutto il codice è in un repository pubblico senza licenza. Voglio poterlo vendere senza farmelo copiare, ma tenere i minuti gratis di GitHub Actions che i repository pubblici hanno.

LEGGI: CLAUDE.md, docs/rtl-fpga/HANDOFF.md, docs/rtl-fpga/vendita/COME-VENDERE.md (c'è già molto: non rifarlo), docs/rtl-fpga/CONCORRENTI-16-12.md.

RISPONDI, con le fonti ufficiali e la data in cui le hai lette:
1. che cosa può fare per legge oggi chi trova il repository senza licenza (condizioni di GitHub, diritto d'autore in Italia e in Europa), e che cosa no;
2. che cosa cambia mettendo una licenza, e quale va bene per chi vuole vendere (confronta almeno: nessuna licenza, licenza proprietaria, BSL, AGPL con doppia licenza);
3. brevetti: che cosa si perde avendo già pubblicato, in Europa e negli Stati Uniti, con quali scadenze; quanto costa provarci;
4. le strade pratiche: tutto pubblico, tutto privato, motore e compilatore privati con le prove pubbliche. Per ognuna: minuti di GitHub Actions che restano e prezzo di oggi, che cosa si rompe nelle prove automatiche, quanto lavoro è, che cosa resta comunque già visibile;
5. le licenze dei pezzi di altri che usiamo (cerca nel codice e in installa.sh): qualcuna ci obbliga a pubblicare?
6. se nella storia di git ci sono chiavi o password (per esempio con gitleaks). Se ne trovi, dimmi solo in chat file e commit, mai il valore, e mai nel repository.
La regola "niente licenze" di CLAUDE.md riguarda come ci facciamo pagare, non la licenza del codice: confronta tutte le strade. Per il punto 6 scarica tutta la storia e tutti i rami; se non ci riesci, scrivi quanta ne hai controllata.
Finisci con una raccomandazione sola, il primo passo, e che cosa va chiesto a un avvocato.

REGOLE: sola lettura. Non cambiare niente nel repository e non fare push, nemmeno del documento: parla dei nostri punti deboli e il repository è pubblico. Non cambiare la visibilità, non creare repository, niente spese, niente messaggi a nessuno. Quello che non riesci a verificare scrivilo come "non verificato". Fai rileggere il documento a un subagente nuovo.

CONSEGNA: un documento in italiano semplice, al massimo 2 pagine, sì o no all'inizio, dato qui in chat come file.
```

## Revisione
Revisore esterno nuovo, solo file e domanda: 0 critici / 2 alti / 3 medi / 2 bassi. Corretti tutti: `CLAUDE.md` che poteva fermare il lavoro, strumenti formali che non partivano come scritto, esiti di `check.py`, code che non si rimpiccioliscono con i parametri, passi lunghi, impronte intere. Le correzioni non le ha rilette nessuno.
