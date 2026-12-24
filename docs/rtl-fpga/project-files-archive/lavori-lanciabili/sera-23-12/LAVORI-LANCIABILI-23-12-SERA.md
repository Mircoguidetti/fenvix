# Quali lavori possono partire adesso

**Ora del controllo: 24/12/2026, 05:31 UTC (06:31 in Italia). Ramo `claude/agenti` al commit 1589bf58.** Giro breve: ho riguardato solo quello che è cambiato dalle 01:05 UTC. I giri prima sono in `GIRO-1-ore-2146.md`, `GIRO-2-ore-2333.md` e `GIRO-3-ore-0041.md`: **chi arriva qui da `exchange-shell/PIANO.md` ("punto 3"), da C2 o dalla traduzione di `runtime-host` legga il primo**.

**In breve: la corsia nel compilatore ha chiuso, ma non fa partire nessun lavoro nuovo sul motore. Senza un sì può partire solo un aggiornamento piccolo del piano, che fa il coordinatore. Quattro lavori hanno i file liberi e aspettano il sì di Mirco: traduzione dello scambio, soglie per 5,5x, Dhrystone e CoreMark, e da adesso la traduzione della corsia. Nessuno ha fretta, nessuno accorcia la fine, e gli ultimi tre li sconsiglio adesso.**

**Che cosa è cambiato.** C2, C4 e C5a sono chiusi (commit 1589bf58, `lane-compiler/RISULTATI.md`).
- **C5b non può partire.** Il piano (r. 127) chiede tre cose: C1-C5a, la scelta fra v4 e B, il compilatore per 8 FPGA. C'è solo la prima.
- **Trovato un pezzo che il piano non conta:** `lane-compiler` fa una FPGA sola e con di più si ferma (`compile_lane.py` r. 54). lr10 sta su 8. Prima di C5b serve quindi la corsia con più FPGA: lotti, scadenze e ciclo da cui un `XRCV` può partire (`lane-compiler/RISULTATI.md` §4). Il piano di C2 lo dava per compreso nella seconda parte del compilatore, ma quella esclude la corsia (`PIANO-compilatore-v4.md` r. 141), e non ho trovato giorni per questo né nel piano né nel documento del weekend. Aspetta i lotti del compilatore e la sintesi: lotti e scadenze vanno in `emit_v5.py` e `graph.py`, e con la strada B quella parte si butta; la modifica al calendario invece resta.
- **ISA-v4 resta ferma:** vedi la tabella dei NO.

È solo un controllo: niente lanciato, misurato o messo sul ramo. Etichette: MISURATO, STIMATO, DICHIARATO (dai thread), RIPORTATO. "g" = giorni da senior del piano. Righe del piano = `docs/rtl-fpga/PIANO-v4.md`.

**Regola usata.** Un lavoro parte solo se: gli ingressi sono sul ramo; nessuno cambia i file che scrive; quelli che legge sono fermi o a un commit fissato; non è già fatto; non chiede spese o scelte aperte. Un lavoro nuovo, non scritto nel piano del weekend, vuole anche un sì chiaro di Mirco. Nel dubbio aspetta.

## Chi sta lavorando adesso (DICHIARATO dai thread, ultimi stati fra 05:11 e 05:24 UTC)

| Lavoro | File che cambia | A che punto è |
| --- | --- | --- |
| Compilatore v4 | `compilatore-v4/` | prima parte: giro 8 corretto, poi giro 9. Seconda parte (lotti e invii): codice scritto in una copia a parte, da rivedere |
| UVM G1-G2 | `g1-g2/` | giro 30 corretto, prove in corso, poi giro 31 |
| Traduttore | `traduttore-radice/` | terza corsa su GitHub, poi un altro giro di revisione |

Finiti: corsia nel compilatore (C2, C4, C5a), collegamento diretto fra FPGA, correzioni ai testi, traduzione di `runtime-host`, `riscv-tests-pico`, `cocotb-k0`. Nessuno dei tre in corso scrive i file dei lavori qui sotto.

## SÌ, SENZA CHIEDERE

### 6. Scrivere nel piano che la prova gratis della corsia è fatta fino a C5a: SÌ, lo fa il coordinatore
- **Perché non serve un sì nuovo:** è la chiusura di C2, C4 e C5a, che stanno nel piano del weekend. Non cambia decisioni, soglie, totali o date. `PIANO-v4.md` lo cambia solo il coordinatore (`CONTROLLO-WEEKEND.md` r. 47), o un thread su suo incarico.
- **Perché serve:** il piano dice ancora che le istruzioni codificate mancano (r. 502), e a C5b manca il pezzo con più FPGA (r. 127 e 506). Chi lo legge può lanciare C5b troppo presto. In più `lane-compiler/RISULTATI.md` §4 dice che il compilatore è "pronto da provare così com'è su lr10": non è vero, si ferma.
- **Scrive:** `PIANO-v4.md`, `docs/rtl-fpga/lane-compiler/` (`RISULTATI.md`, una nota in `PIANO.md`) e la copia dei due file nei file del progetto. **Nessuno li sta cambiando** (il thread di C2 ha chiuso). Non insieme al lavoro 3, che scrive lo stesso piano.
- **Dove gira:** contenitore di Claude. **Stima:** meno di 1 ora con la revisione (STIMATO). **Fretta:** nessuna.

Il lavoro 1 (tre correzioni ai testi) è fatto dal 23/12. I numeri degli altri restano quelli di prima.

## FILE LIBERI, MA SERVE UN SÌ DI MIRCO

### 2. Traduzione in inglese di `scambio-pcim`: file liberi, manca il sì di Mirco
- **Perché adesso si può:** il collegamento fra FPGA ha chiuso e nessuno tocca più `scambio-pcim/` e `exchange-shell/` fino all'innesto, che aspetta la sintesi. Fuori da quelle due cartelle li nominano solo il workflow `exchange-shell.yml`, `PIANO-v4.md`, `CONFRONTO-D4.md` e una riga di `compilatore-v4/PIANO-lotti-invii.md`, che non va toccata (grep su tutto il ramo).
- **Il testo di incarico di prima non bastava:** sul codice finale ci sono otto punti in cui una traduzione fatta bene cambia i numeri, o spegne una prova senza che si veda (cinque trovati da me, tre dai revisori). Sono nel testo nuovo, in fondo.
- **Scrive:** `scambio-pcim/`, `exchange-shell/` (già in inglese: solo i nomi presi da `scambio-pcim`), i loro documenti e, se serve, `exchange-shell.yml`. **Legge:** `core-v4/`, `core-v4-shell/rtl/`, `isa-v4/`, `fase3/`, `n4-memoria/`, `fase3a/` e `lr10-fnxir/` (risultati), senza cambiarli.
- **Grandezza:** circa 3.250 righe in 16 file, più i nomi in `exchange-shell`. **Stima:** 3-4,5 ore (STIMATO). Una passata intera di prove dura circa 70 minuti: 11 + 25 per lo scambio, 25 + 10 per `exchange-shell` (MISURATI). Il confronto con i valori fissi (trappola 3) ne aggiunge circa 22 (STIMATO: 11 prima e 11 dopo). Il massimo vale se la revisione fa rifare la passata.
- **Regola 2:** il "prima" delle prove vere è già misurato (`scambio-pcim/risultati/`, `exchange-shell/results/`) e non si rifà. Non esiste invece il "prima" con i valori fissi: quello è nuovo.
- **Dove gira:** contenitore di Claude; le pagine grandi vere su GitHub, con il workflow che c'è già. Lo fa partire un push che cambia `exchange-shell/host/`: macchine gratuite, permesso dalla regola "Dove gira il lavoro" e dal piano di `exchange-shell` §4.
- **Perché serve un sì:** la regola generale c'è (un pezzo alla volta, quando chiude: istruzioni del progetto e chat del 23/12, 16:33-16:35 UTC), ma un sì a questo pezzo non l'ho trovato, e il piano del weekend non lo nomina.
- **Fretta:** nessuna. Basta che sia finita prima dell'innesto, che nasce così sui nomi inglesi.

### 3. Soglie di clock per 5,5x nel piano
- **Che cos'è:** `PIANO-v4.md` r. 46, 463 e 474 e `CONFRONTO-D4.md` §5 (r. 120) dicono ancora 3 volte e 140 MHz. Il conto è già fatto: per 5,5x lr10 a 266 core, caso pesante e senza corsia, vuole 165-298 MHz con la v4 (309 con il programma più lungo del 7 %) e 170-292 con la B (STIMATO, stesse formule di `conti-d4/lr10_vero.py`).
- **Perché serve un sì:** alle 16:08 UTC del 23/12 è partito senza chiedere un thread quasi uguale ("Allineare il piano all'obiettivo 5x") e Mirco l'ha fatto cancellare. In più c'è una scelta vera: se le 30 sintesi partono con la soglia di 3x o con quella di 5,5x.
- **Da dire a Mirco insieme alla domanda:** nel caso peggiore 5,5x vuole più dei 250 MHz che possiamo avere. Con 266 core e senza corsia non è quindi garantito: contano gli invii anticipati, O8 a 331 core e la corsia, che sono già nel piano.
- **Il mio consiglio: aspettare che chiuda la seconda parte del compilatore.** Le soglie dipendono dai cicli di lr10, e il thread dichiara che con gli invii presto il ciclo di lr10 con lo scambio scende del 33-34 % (cicli MISURATI, scambio STIMATO; non ancora sul ramo). Fatto adesso, il conto si rifà fra poco.
- **Fretta:** nessuna. La sintesi di prova si lancia uguale, e `PIANO-sintesi-v4.md` r. 151 dice già che per vendere serve 5,5.
- **Stima:** 1 ora (STIMATO). I file sono liberi: il lavoro 1, che li scriveva, ha chiuso.

### 4. Dhrystone e CoreMark su PicoRV32, sul modello
- **Che cos'è:** il pezzo dopo dei test RISC-V (r. 595). `$display` non serve: i programmi scrivono a 0x10000000, che il banco legge già. I sorgenti di Dhrystone stanno nel repository di PicoRV32 al commit che usiamo (controllato: `dhrystone/dhry_1.c`, `stdlib.c`, `testbench.v`). CoreMark va preso dal suo repository: non controllato.
- **Perché serve un sì:** `CONTROLLO-WEEKEND.md` lo mette dopo la seconda parte del programma host.
- **Il mio consiglio: non adesso.** Il chip è già uguale a Verilator per 621.533 cicli e su 45 programmi, e non aiuta il 5,5x.
- **Scrive:** solo una cartella nuova, `fase5/benchmarks-pico/`. **Legge:** `fase5/riscv-tests-pico/`, `fase1` e `fase2` al commit 83607f9c. **Dove gira:** contenitore. **Stima:** 2-3 ore (STIMATO).

### 5. Traduzione in inglese di `corsia-calendario` e `corsia-lr10`: file liberi da adesso, manca il sì di Mirco
- **Perché si può:** C2 ha chiuso. Li leggono solo `lane-compiler` (in inglese, chiuso), `corsia-v4` e lo studio chiuso `riporti-corsia`: nessun lavoro in corso (grep per cartella e per nome dei moduli).
- **Il mio consiglio: non adesso.** `lane-compiler` si riapre comunque per la corsia con più FPGA, e lì le sue prove si rifanno. Tradurre prima vuol dire rifarle due volte. Meglio subito prima o dentro quel lavoro.
- **Che cosa si traduce:** i 6 file che `lane-compiler` carica davvero, circa 2.000 righe. Gli altri 39 (compreso `corsia.cpp`, da cui `schedule.cpp` è stato riscritto) sono i programmi delle misure già chiuse: la scelta "tradurre o togliere" è la stessa degli studi chiusi, prima del lancio. Qui si aggiornano solo i nomi che citano.
- **Dove gira:** contenitore di Claude. **Stima:** 2,5-4 ore (STIMATO), di cui circa 1 di prove.
- **Perché serve un sì:** come per il lavoro 2, la regola generale c'è, un sì a questo pezzo no, e il piano del weekend non lo nomina.

## NO

| Lavoro | Che cosa manca |
| --- | --- |
| Compilatore, seconda parte: lotti e ordine degli invii; poi resto di O8 | chiude la prima parte; stesso thread, stessi file. Parte da sé |
| Compilatore: `XRCV`, formato v4, prove sul circuito | il risultato della sintesi; con la B si buttano circa 2,5 g (STIMATO) |
| Corsia con più FPGA in `lane-compiler` (non è nel piano) | i lotti del compilatore sul ramo e il risultato della sintesi: lotti e scadenze vanno in `emit_v5.py`, che con la strada B si butta |
| Corsia C5b | la scelta fra v4 e B, il compilatore per 8 FPGA, la corsia con più FPGA; per il confronto a 331 core anche il resto di O8. Il calendario di lr10 c'è già solo con il compilatore dell'ISA v1 (`corsia-lr10/RISULTATI.md`, `o8-memorie/RISULTATI-O8.md` r. 19): da solo non si rifà adesso, lo rifà C5b con la strada scelta. "Scrivere prima lo stato" serve solo se lr10 non sta nei registri, e si vede in C5b |
| Corsia C6 | è la revisione (gstack e revisore), non un lavoro a parte: per C1-C5a è fatta, il resto va con C5b |
| Corsia C7, il circuito | C5b chiuso e il sì di Mirco |
| UVM G3 e G4 (con P0 e P1) | chiude G1-G2; stesso thread |
| U3, U4, U5b, U5 con il guscio, U5c parte 2, G5, pacchetti UVM, P2, P3, guscio con più clock | G4, stessi file di UVM; G5, P2 e P3 anche un sì; U5c parte 2 anche G5 e una correzione del convertitore |
| cocotb K2; nuova corsa di K1 | G3; G3 e G4 |
| Innesto del traduttore in `converti.py`; patch "Sì, push adesso" | il traduttore finito e il sì di Mirco; la patch serve solo se il traduttore non riesce |
| Collegamento dello scambio nella CL, memorie nelle URAM, clock più lento | il risultato della sintesi, poi uno alla volta: correzione, collegamento (anche con le URAM), clock |
| Lavori della sola strada B: registro sul filo lento e scambio veloce nel core di oggi, "corri da solo" | servono solo se la sintesi dice B |
| Programma host, seconda parte | il risultato della sintesi: quello che resta sono i pezzi solo v4 (`DOPO-parte-v4.md`) |
| Test RISC-V su Rocket, `$display`, `$finish` | la seconda parte del programma host. In più ogni test vuole un Rocket nuovo costruito con Maven, che stasera rispondeva 429 (DICHIARATO, `revisione-uvm/REVISIONE.md`) |
| Gemmini rimisurato (N6a), limiti su Gemmini (N6c) | il compilatore v4 finito, se no si rifà |
| Sintesi di prova della v4 | è pronta: la lancia Mirco, dal 24/12 sera. Non è un lavoro da thread |
| Sintesi di lr10, 30 sintesi, 8 FPGA, prove su FPGA, N2, N7, N8, fasi 4-6, N9 | scelta della strada, sintesi prima, o una spesa |
| Unire `CORSIA-v4.md` in `ISA-v4.md` | `CORSIA-v4.md` r. 9 lo mette quando chiude il thread del core v4, che aspetta la sintesi; con la B non si unisce. In più `lane-compiler/sources.txt` ha l'impronta dei due testi e delle due tabelle `.csv`: cambiarli adesso vuol dire rifare le sue prove |
| `ISA-v4.md` §8, larghezza delle costanti nei `derivati` | è una regola nuova in un contratto: vuole una versione nuova e l'avviso a chi lo usa. I contratti vanno in fila con la CL, uno alla volta, e la prima della fila è la sintesi (`CONTROLLO-WEEKEND.md`, "Quanti lavori insieme"). Con la B serve solo se il suo compilatore scrive quel formato. Non blocca nessuno: C2 scrive `derivati` vuoti (`emit_v5.py` r. 98), il programma host rifiuta i casi ambigui. Si fa dopo la sintesi, prima che il compilatore scriva i `derivati` |
| Pagina Simulation del sito | Mirco deve guardare la bozza. Non è un lavoro da lanciare |

**Le altre traduzioni**

| Pezzi | Perché no |
| --- | --- |
| `corsia-v4` (con `docs/rtl-fpga/corsia-v4/prova/`) | aspetta la sintesi: con la B C1 e C3 si riportano sul formato di oggi, con la v4 il contratto si unisce a `ISA-v4.md`. Si traduce dopo, una volta sola |
| `corsia-calendario`, `corsia-lr10` | file liberi: lavoro 5 |
| `compilatore-v4`, `quota-scambio`, `o8-memorie`, `lr10-fnxir` | in lavoro, o usati dal compilatore (`percorsi.py` r. 19, `tempi.py` r. 14, `prove.py` r. 1414) |
| `core-v4`, `core-v4-shell`, `isa-v4` | li cambia la correzione dopo la sintesi, li leggono `lane-compiler` e, dopo la sintesi, il collegamento nella CL |
| `fase1`, `fase2`, `fase3`, `fase3a`, `g0-u0`, `g1-g2`, `traduttore-radice`, `n4-memoria`, `n5-clock`, `luce-giro4` | in uso, anche dai comandi della sintesi (`core-v4-shell/aws/lancia.sh` r. 29) e dal traduttore; per ultimi |
| Tre studi chiusi: `riporti-corsia`, `divisione-urgenti`, `luce-giro5-ia` | nessun programma li legge, quindi i file sono liberi. Ma non sono codice del prodotto, e dopo la traduzione vanno rifatte misure già chiuse. Prima del lancio Mirco sceglie: tradurli o toglierli dal repository. Non serve deciderlo adesso |
| Le altre cartelle di `lab/rtl-fpga/` (`gemmini`, `mercato`, `idee-fable`, `script`, `testbench-clienti`, `verilator-veloce`...) | studi, misure e strumenti: chi li legge non l'ho controllato una per una. Stessa scelta degli studi chiusi, prima del lancio |

## Testi di incarico pronti

### Lavoro 2, solo dopo un sì di Mirco
> Traduci in inglese `lab/rtl-fpga/scambio-pcim/`, con lo stesso metodo di `docs/rtl-fpga/runtime-host/PIANO-traduzione.md`: solo nomi, commenti e messaggi, comportamento identico. Parti dall'ultimo commit del ramo (almeno 9749142b: il collegamento fra FPGA è chiuso lì dentro). Il piano passa in revisione prima del codice.
> **Aggiorna insieme `lab/rtl-fpga/exchange-shell/`,** che è già in inglese ma usa i nomi dello scambio: `tests/patches.py` (cerca pezzi di testo nei banchi), `tests/cores.py`, `tests/bench_top.sv`, `tests/cores_top.sv`, `tests/cl_top.sv`, `tests/integration_top.py`, `tests/cores_sdk.h`, `tests/host_test.c`, `tests/huge_pages_test.c`, `run_tests.py`, `run_faults.py`, `rtl/exchange_shell.sv`, `host/exchange_platform.{c,h}`, `README.md`. Rifai il grep: l'elenco può non essere completo. I nomi che vengono da `core-v4/` e `core-v4-shell/` restano com'erano: quelle cartelle non si toccano. Valgono anche le porte di `fnxs_scambio` che hanno lo stesso nome in `fnx4_macchina` (`tx_*`, `rx_*`, `cr_*`, `cred_*`...): sono collegate con `.*`, cioè per nome, e si tradurranno insieme al core. La cartella `scambio-pcim` non cambia nome.
> **Otto trappole, da scrivere nel piano.** L'elenco può non essere completo. Sono di due specie: nomi che legano due file senza che nessuno dia errore se cambiano da una parte sola, e testi o nomi che cambiano un seme, un valore di partenza o un conto. Il piano elenca tutti quelli che trova delle due specie (testi, metodi ridefiniti, funzioni sostituite, porte, variabili d'ambiente come `FNXS_CARTELLA` e `FNXS_RTL`; `FNX4_CARTELLA` è del core e resta), e non solo questi:
> 1. Tre testi in `banco/vera.py` sono semi del caso: `f'vera {seme}'`, `f'scambio {seme}'`, `f'F {seme}'`. Non si traducono.
> 2. `banco.cpp` r. 299 ricava il seme anche dal nome della famiglia (`std::hash` di `caso`, `ordine`, `lontane`...). Se traduci i nomi, il seme deve restare quello del nome vecchio, con una tabella.
> 3. Verilator 5.054 dà ai registri senza `rst` un valore di partenza che dipende dal **nome** del segnale e del modulo (`V3EmitCFunc.cpp` r. 612 e 640). Tradotto l'RTL, cicli, lotti e riletture possono cambiare senza che ci sia un errore. Il confronto dei numeri si fa quindi con valori fissi: due copie di tutto il ramo fuori dal repository (`vera.py` e `prove.py` cercano le cartelle vicine), codice vecchio e codice nuovo, tutte e due con `Verilated::randReset(0)` e costruite con `--x-assign 0 --x-initial 0`; `prove.py` intero in tutte e due, e i numeri devono essere **identici**. In più l'RTL vecchio e nuovo si confrontano parola per parola, tolti commenti e nomi, e i nomi devono corrispondere uno a uno.
> 4. `tests/cores.py` sostituisce `vera.libreria` con la sua. Se il nome cambia solo da una parte Python non dice niente, e le prove girano senza il modulo nuovo. Ci vuole un controllo che se ne accorga: per esempio un guasto messo in `exchange_shell.sv`, che il gruppo `cores` deve vedere.
> 5. **Un nome di prova sconosciuto non dà errore: gira un'altra prova, e passa.** `banco.cpp` r. 377 fa una corsa a caso per ogni nome diverso da `dirette`; `vera.caso` finisce in `caso_ingressi`; `prove.py` con un gruppo che non conosce dice "TUTTO BENE". I nomi sono scritti a mano in `banco.cpp`, `vera.py`, `prove.py`, `guasti.py`, e in `run_tests.py` e `cores.py` di `exchange-shell`. **Non aggiungere errori sui nomi sconosciuti:** `guasti.py`, `prove.py` e `cores.py` contano un errore qualsiasi come "guasto preso", e le prove dei guasti diventerebbero cieche. Il comportamento resta quello di oggi. Il controllo lo fa il programma di confronto (quello del punto 2 di `PIANO-traduzione.md`), che legge i file: ogni nome mandato da chi lancia deve essere fra quelli riconosciuti da chi esegue, e ogni nome vecchio deve avere la stessa traduzione dappertutto. Eccezione: `caso` in `banco.cpp` e `ingressi` in `vera.caso` sono i casi di riserva e lì non sono confrontati, quindi si ammettono per elenco; altrove (`prove.py`, `names` in `run_tests.py`) si controllano come gli altri. Per provare il controllo: rimetti un nome vecchio in un file alla volta, e deve accorgersene ogni volta.
> 6. `run_tests.py` di `exchange-shell` legge le righe stampate dai banchi ("tutto", "media"...) e i nomi dei conti (`programmi`, `saltati`, `cicli`...): se non li trova, una parte dà 0 o sparisce senza errore. Lo stesso programma di confronto controlla anche questi, e le parole che `cores.py` r. 80 cerca negli errori ("in flight", "config"...): un messaggio tradotto non deve contenerle per caso. E importa `prove` per nome: se quel file cambia nome, va aggiornato.
> 7. `guasti.py` r. 216 conta i guasti presi cercando il testo `preso `. L'etichetta di chi scappa non deve contenere quella di chi è preso ("not caught" contiene "caught"), e nemmeno la descrizione del guasto o il motivo, perché il conto legge la riga intera.
> 8. **I metodi di `vera.Macchina` che ridefiniscono quelli di `core-v4` tengono il loro nome,** `corsa` per primo (`vera.py` r. 107): è lì che si confrontano le uscite con il modello, e lo chiama `core-v4/prove4.py`, che non si tocca. Con un altro nome gira il metodo di base, nessuno confronta più le uscite e la parola della fermata, e i programmi passano con gli stessi numeri (provato da un revisore con una macchina finta).
>
> **Prova che i banchi sono svegli, dopo la traduzione:** rovina apposta un'uscita in `v_uscita` (`vera.cpp`). Devono fallire `prove.py vere` e i gruppi `plain` e `cores` di `exchange-shell`.
>
> **Prove, dopo.** Tutte le prove e i 137 guasti dello scambio, `run_tests.py` e i 91 guasti di `run_faults.py`. Il "prima" è quello salvato in `scambio-pcim/risultati/` e `exchange-shell/results/`: non rifarlo. Devono essere uguali le righe di prova, le corse, i programmi, i saltati e gli sbagliati (0); cicli, lotti, crediti, riletture, accessi e secondi qui possono cambiare (trappola 3). Di `exchange-shell/results/tests.txt` conta la corsa intera, fino a "ALL PASSED in 1495 s"; per i gruppi rifatti dopo (`lint`, `tap`, `cl`, `host`) valgono le righe in fondo. I guasti si mettono cercando testo: devono restare gli stessi, uno per uno. Lancia anche `stima_yosys.sh`, che nessuna prova chiama: le celle devono essere quelle di `risultati/stima-yosys.txt`, e se cambiano spiega perché. Servono Verilator 5.054, l'SDK di AWS al commit c0671419 e `cl_ports.vh`: comandi nel `README.md` di `exchange-shell`; per l'SDK, nel passo "the AWS SDK" di `exchange-shell.yml`. Per l'area serve Yosys, che `installa.sh` non mette: `yowasp-yosys==0.72.0.0.post1310` in una cartella isolata, e la variabile `YOSYS` che lo indica.
> **Pagine grandi su GitHub.** La prova parte solo se cambia `exchange-shell/host/` o i suoi file, non se cambia `scambio-pcim/host/fnxs_host.h`, che pure usa. Aggiungi quella cartella ai `paths` di `exchange-shell.yml`. Deve passare sull'ultima versione di `fnxs_host.h`; si legge dalle righe stampate.
> **Documenti.** Aggiorna i nomi citati in `SCAMBIO.md`, `PROGETTO-scambio.md`, `RISULTATI-scambio.md` e nei documenti di `exchange-shell`. In `SCAMBIO.md` aggiungi le due note chieste da `exchange-shell/RISULTATI.md` §4: registro 3 bit 2 (r. 102) e `WVALID` dopo `AWVALID` (r. 116). Sono spiegazioni, non regole nuove. I rapporti in `gstack/` restano com'erano. Le altre cose di quel §4 (bit di `rst`, `CL.md`, fili nella CL) non si fanno: aspettano la sintesi. L'attesa di 7 secondi in `fnxs_host.h` non si corregge qui: è comportamento.
> Codice in inglese, documenti per Mirco in italiano. Revisione gstack e revisore esterno. Prima del push `git pull`; se c'è un conflitto, fermati e avvisa il coordinatore. Niente spese.

### Lavoro 6, il coordinatore
> Aggiorna lo stato della corsia, senza cambiare decisioni, soglie, totali o date. Numeri di riga al commit 1589bf58.
> 1. `docs/rtl-fpga/PIANO-v4.md` r. 126 e tabella r. 501-505: scrivi che C1, C2, C3, C4 e C5a sono fatti. Rimandi: C1 `corsia-v4/CORSIA-v4.md`, C3 `corsia-v4/interprete/RISULTATI.md`, C2, C4 e C5a `lane-compiler/RISULTATI.md`. La rimisura dei VCPL di C5a è in `riporti-corsia/RIMISURA.md`: non si rifà (anche r. 521-522, che ne parlano al futuro). R. 509 (C7): "la codifica non è scritta" non è più vero, sta in `corsia-v4/corsia-v4.csv`; gli incroci nel Verilog mancano ancora. I giorni della colonna "Stima" restano.
> 2. Stesso file, r. 127 e 506: a C5b manca anche la corsia con più FPGA in `lane-compiler`, che oggi si ferma con più di una (`compile_lane.py` r. 54). Aggiungi una nota: i 13 g non la contano, e i giorni li stima chi scriverà il suo piano. Non inventare un numero.
> 3. `docs/rtl-fpga/lane-compiler/RISULTATI.md` §4, voce C5b: "pronto da provare così com'è su lr10" diventa "pronto per una FPGA; per lr10 serve prima la parte con più FPGA". Ai r. 9 e 76, e in `lane-compiler/PIANO.md` r. 16, il pezzo con più FPGA è chiamato "seconda parte del compilatore": scrivi che è un lavoro a parte, dopo i lotti, perché il compilatore esclude la corsia (`PIANO-compilatore-v4.md` r. 141). Il messaggio di `compile_lane.py` r. 55 dice la stessa cosa: scrivi nella nota che si cambia quando si riapre `lane-compiler`, il codice adesso non si tocca. Copia `RISULTATI.md` e `PIANO.md` anche in `/mnt/project-files/lane-compiler/`.
> Non toccare `CORSIA-v4.md`, `ISA-v4.md` e le due tabelle `.csv`: `lane-compiler/sources.txt` ne ha l'impronta. Il r. 8 di `CORSIA-v4.md` ("C2 aspetta") si corregge quando si unisce a `ISA-v4.md`. Non toccare la frase che `core-v4-shell/regola.py` cerca nel piano; alla fine `documents_agree()` deve passare. Non presentare i VCPL dei due chip come velocità del prodotto. Revisione gstack e revisore esterno. Prima del push `git pull`; se c'è un conflitto, fermati. Niente spese.

### Lavoro 3, solo dopo un sì di Mirco
> Metti l'obiettivo di 5,5x in `docs/rtl-fpga/PIANO-v4.md` (r. 46, 463 e 474) e in `docs/rtl-fpga/core-v4/CONFRONTO-D4.md` §5: 3x = il motore funziona, 5,5x = si va live, 10x = si vende a tanti. Accanto ai 140 MHz, che valgono per 3x, scrivi i clock per 5,5x rifacendo il conto di `conti-d4/lr10_vero.py` con 5,5 al posto di 3, in Python e in awk, in file nuovi. Cambia anche la formula: (VCPL + 707) / 29,6 vale per 3x; per 5,5x il divisore è 13,2 (19,61 µs meno 6,38). Rileggi anche le righe 49, 57 e 471 del piano (numeri di riga al commit 9749142b), che parlano di 3 volte. Scrivi che nel caso peggiore servono più di 250 MHz e che cosa lo abbassa. Usa la soglia delle 30 sintesi che ha scelto Mirco. Non toccare la frase che `core-v4-shell/regola.py` controlla, né `regola.py`, né `PIANO-sintesi-v4.md`. Revisione gstack e revisore esterno.

### Lavoro 4, solo dopo un sì di Mirco
> Fai girare Dhrystone e CoreMark su PicoRV32 sul modello del motore, contro Verilator ciclo per ciclo e poi senza Verilator, come in `lab/rtl-fpga/fase5/riscv-tests-pico/`. Cartella nuova `lab/rtl-fpga/fase5/benchmarks-pico/`, codice in inglese. Usa il chip `muldiv` di quel lavoro, perché i programmi vogliono moltiplicazioni e divisioni. `fase1`, `fase2` e PicoRV32 agli stessi commit di `riscv-tests-pico`, senza cambiarli. I programmi vanno collegati e avviati da 0: Dhrystone di suo parte da 0x10000, fuori dai 64 KiB del banco. Il numero di giri si fissa nel piano, perché decide la durata. È una prova di correttezza, non di velocità: i punteggi non si pubblicano come velocità del motore. Piano rivisto prima del codice, poi revisione gstack e revisore esterno. Niente spese.

### Lavoro 5, solo dopo un sì di Mirco (consiglio: non adesso)
> Traduci in inglese i 6 file della corsia che `lane-compiler` carica: `lab/rtl-fpga/corsia-calendario/calendario_corsia.py`, `corsia-calendario/registri/` (`calendario_vincolato.py`, `porte.py`, `corsia.v`, `prova_corsia.py`), `corsia-lr10/corsia_lr10.py`. `corsia.cpp` e gli altri programmi non si traducono. Metodo di `docs/rtl-fpga/runtime-host/PIANO-traduzione.md`: solo nomi, commenti e messaggi. Parti dall'ultimo commit del ramo. Il piano passa in revisione prima del codice.
> **Aggiorna i nomi in chi li usa,** senza tradurlo: `lane-compiler/`, `corsia-v4/`, `docs/rtl-fpga/corsia-v4/prova/`, `riporti-corsia/` e gli altri script delle due cartelle. Le cartelle non cambiano nome. Restano com'erano i nomi di `fase1`, `fase2`, `luce-giro4` e `o8-memorie`, compresi i testi che fanno da nome (`invio`, `xinvio`, `gruppo`...).
> **Trappole, da mettere nel piano:** `lane-compiler/reference.py` cambia il testo di `calendario_vincolato.py` cercando righe precise e sostituisce funzioni di `calendario_corsia` per nome; `corsia_lr10.py` fa lo stesso. I calendari salvati (`/mnt/project-files/corsia-lr10/salvati/`, `.json` in `risultati/`) hanno campi con nomi italiani: devono restare leggibili. Le regole generali sui nomi che legano due file sono nel lavoro 2. `CORSIA-v4.md` cita `corsia.v` e `calendario_vincolato.py` e ha l'impronta in `sources.txt`: se quei due file cambiano nome, va aggiornato anche lui.
> **Prove del compilatore.** Prima di tutto `python sources.py check` in `lane-compiler`: 11 dei file con l'impronta sono di `compilatore-v4`, che sta cambiando. Compila i due chip di C5a **prima e dopo la traduzione sullo stesso commit**: i programmi devono essere uguali byte per byte. Il "prima" deve essere uguale anche a quello del commit 1589bf58: allora P7 (circa 40 minuti) non si rifà; se no il compilatore è cambiato, e lo dici al coordinatore invece di lanciare `write`. Rifai `tests.py`, P1, P2, P3, P5, P8 e P9, P4 per i file di `lane-compiler` che cambiano, con gli stessi numeri di `docs/rtl-fpga/lane-compiler/risultati/`, e le prove di `corsia-v4`, da confrontare con `lab/rtl-fpga/corsia-v4/risultati/prove.txt` (la riga delle impronte cambia per forza) e `docs/rtl-fpga/corsia-v4/prova/risultati.txt`. Alla fine `python sources.py write`.
> **Prove delle due cartelle.** Quelle del compilatore non eseguono tutto il codice tradotto. Rifai anche `registri/prove_verilator.sh` (0 differenze), `prova_verifica.py` e `registri/prova_verifica_banchi.py`: stesso esito dei file in `risultati/`. `guasti_corsia.py` conta come "trovato" anche un comando sbagliato: ogni guasto vale solo se la riga dice "posti con uscite diverse" (frase da tradurre uguale in `prova_corsia.py` e `guasti_corsia.py`) con un numero maggiore di 0. `registri/prova_da_capo.py` usa codice tradotto: il piano dice quali casi salvati (`risultati/da-capo-*.txt`) si rifanno. Quello che nessuna prova esegue si elenca e si rilegge fianco a fianco. Le misure delle due cartelle non si rifanno. La modifica chiesta da `riporti-corsia/RIMISURA.md` §3 per `corsia-calendario` non si fa qui: cambia il comportamento.
> Codice in inglese, documenti per Mirco in italiano. Revisione gstack e revisore esterno. Prima del push `git pull`; se c'è un conflitto, fermati e avvisa il coordinatore. Niente spese, niente script di `vivado/`.

## Dove ho cercato
`git log` da 86e3ac6a a 1589bf58; chi legge ogni cartella di `lab/rtl-fpga/`, con grep su programmi e workflow; stato dei thread; `PIANO-v4.md` §3 e fasi; `CONTROLLO-WEEKEND.md`; `LAVORI-LANCIABILI-23-12.md` di stamattina; `controllo-piano/CONTROLLO.md`; `DOPO-parte-v4.md`; `revisione-uvm/REVISIONE.md`. Per il lavoro 4: "dhrystone" e "coremark" in `lab/` e `docs/`: solo righe di piano e dati di altri. L'area dello scambio con Yosys è già misurata (`RISULTATI-scambio.md` §4): non si rifà come misura, si rilancia solo per controllare che la traduzione non l'abbia cambiata.

## Controlli fatti
| Giro | gstack `review` (critici/alti/medi/bassi) | Revisore esterno nuovo | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 4 / 6 | 0 / 0 / 3 / 4 | corretti tutti: la traduzione passa fra i lavori che vogliono un sì; la riga del contratto ISA esce dal lavoro 1 |
| 2 | 0 / 0 / 0 / 7 | 0 / 0 / 0 / 4 | **puliti tutti e due**; bassi corretti e chiuso (regola del 22/12) |
| 3, giro breve delle 00:41 | 0 / 0 / 2 / 3 | 0 / 0 / 1 / 5 | corretti tutti, tutti nel testo di incarico del lavoro 2: due trappole in più, "prima" e "dopo" senza contraddizioni, elenco dei file, pagine grandi, Yosys |
| 4 | 0 / 0 / 2 / 4 | 0 / 0 / 1 / 4 | corretti tutti. I medi venivano dalla correzione del giro 3 (errore sui nomi sconosciuti), che avrebbe reso cieche le prove dei guasti. **Cambiato metodo:** niente cambi di comportamento, un programma confronta i nomi |
| 5 | 0 / 0 / 0 / 2 | 0 / 0 / 1 / 4 | corretti tutti: trappola 8, e l'incarico adesso chiede l'elenco di tutta la specie e una prova che i banchi sono svegli |
| 6 | 0 / 0 / 0 / 3 | 0 / 0 / 0 / 2 | **puliti tutti e due**; bassi corretti e chiuso (regola del 22/12) |
| 7, giro breve delle 05:31 | 0 / 0 / 0 / 7 | 0 / 0 / 1 / 5 | corretti tutti. Medio: nel lavoro 5 una parte del codice tradotto non la eseguiva nessuna prova |
| 8 | 0 / 0 / 0 / 8 | 0 / 0 / 0 / 5 | **puliti tutti e due**; bassi corretti e chiuso (regola del 22/12) |

Il revisore esterno è un'altra istanza di Claude con solo i file e la domanda (Codex non è installato). gstack 1.114.0.0, senza i suoi programmi.

## Non verificato
- Il numero del 33-34 % su lr10 è DICHIARATO dal thread del compilatore: il codice non è sul ramo.
- Quanti giorni vuole la corsia con più FPGA.
- Le trappole del lavoro 2 vengono dalla lettura del codice (e, per la terza, dei sorgenti di Verilator v5.054). Non ho provato a tradurre niente: se e di quanto cambierebbero i numeri non lo so.
- Non ho rilanciato le prove di nessun pezzo.
- Le stime sono mie, non del piano.
