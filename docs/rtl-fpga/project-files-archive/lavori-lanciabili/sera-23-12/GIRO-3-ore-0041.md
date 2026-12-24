# Quali lavori possono partire adesso

**Ora del controllo: 24/12/2026, 00:41 UTC (01:41 in Italia). Ramo `claude/agenti` al commit 9749142b.** Giro breve: ho riguardato solo quello che è cambiato dalle 23:33 UTC. I giri prima sono in `GIRO-1-ore-2146.md` e `GIRO-2-ore-2333.md`: **chi arriva qui da `exchange-shell/PIANO.md` ("punto 3"), da C2 o dalla traduzione di `runtime-host` legga il primo**.

**In breve: adesso niente può partire senza un sì di Mirco. Tre lavori hanno i file liberi e aspettano solo quel sì: la traduzione dello scambio (libera da adesso), le soglie per 5,5x, Dhrystone e CoreMark. Nessuno dei tre ha fretta e nessuno accorcia la fine. Il resto aspetta un lavoro in corso, la sintesi o Mirco.**

**Che cosa è cambiato.** Il collegamento fra FPGA ha chiuso (00:41 UTC, commit 59f1e9a2) e libera la traduzione dello scambio, nient'altro: quello che gli resta (`exchange-shell/RISULTATI.md` §4) si fa con la sintesi in mano. Le tre correzioni ai testi sono fatte (commit 7f95ce5f, chiuse alle 23:53 UTC) e liberano i file delle soglie per 5,5x.

È solo un controllo: niente lanciato, misurato o messo sul ramo. Etichette: MISURATO, STIMATO, DICHIARATO (dai thread), RIPORTATO. "g" = giorni da senior del piano. Righe del piano = `docs/rtl-fpga/PIANO-v4.md`.

**Regola usata.** Un lavoro parte solo se: gli ingressi sono sul ramo; nessuno cambia i file che scrive; quelli che legge sono fermi o a un commit fissato; non è già fatto; non chiede spese o scelte aperte. Un lavoro nuovo, non scritto nel piano del weekend, vuole anche un sì chiaro di Mirco. Nel dubbio aspetta.

## Chi sta lavorando adesso (DICHIARATO dai thread, ultimi stati fra 00:31 e 00:36 UTC)

| Lavoro | File che cambia | A che punto è |
| --- | --- | --- |
| Compilatore v4, prima parte | `compilatore-v4/` | corsa finale sui 3.162 guasti, circa 2 ore; poi prove e giro 8. Il piano della seconda parte è già in revisione nello stesso thread |
| Corsia C2, con C4 e C5a | cartelle sue, non ancora sul ramo | guasti a macchina, 134 su 1.204; poi prove finali e giro 3 |
| UVM G1-G2 | `g1-g2/` | giro 28 corretto; poi push e giro 29 |
| Traduttore | `traduttore-radice/` | strada nuova (legge solo Verilator); prove sui file di altri |

Finiti: collegamento diretto fra FPGA, correzioni ai testi, traduzione di `runtime-host`, `riscv-tests-pico`, `cocotb-k0`. Nessuno dei quattro in corso scrive i file dei lavori 2, 3 e 4 qui sotto.

## SÌ, SENZA CHIEDERE

Nessuno. Il lavoro 1 (tre correzioni ai testi) è fatto: commit 7f95ce5f. I numeri degli altri restano quelli di prima.

## FILE LIBERI, MA SERVE UN SÌ DI MIRCO

### 2. Traduzione in inglese di `scambio-pcim`: file liberi, manca il sì di Mirco
- **Perché adesso si può:** il collegamento fra FPGA ha chiuso e nessuno tocca più `scambio-pcim/` e `exchange-shell/` fino all'innesto, che aspetta la sintesi. Fuori da quelle due cartelle li nominano solo il workflow `exchange-shell.yml`, `PIANO-v4.md` e `CONFRONTO-D4.md` (grep su tutto il ramo).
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
- **Fretta:** nessuna. La sintesi di prova si lancia uguale, e `PIANO-sintesi-v4.md` r. 151 dice già che per vendere serve 5,5.
- **Stima:** 1 ora (STIMATO). I file sono liberi: il lavoro 1, che li scriveva, ha chiuso.

### 4. Dhrystone e CoreMark su PicoRV32, sul modello
- **Che cos'è:** il pezzo dopo dei test RISC-V (r. 595). `$display` non serve: i programmi scrivono a 0x10000000, che il banco legge già. I sorgenti di Dhrystone stanno nel repository di PicoRV32 al commit che usiamo (controllato: `dhrystone/dhry_1.c`, `stdlib.c`, `testbench.v`). CoreMark va preso dal suo repository: non controllato.
- **Perché serve un sì:** `CONTROLLO-WEEKEND.md` lo mette dopo la seconda parte del programma host.
- **Il mio consiglio: non adesso.** Il chip è già uguale a Verilator per 621.533 cicli e su 45 programmi, e non aiuta il 5,5x.
- **Scrive:** solo una cartella nuova, `fase5/benchmarks-pico/`. **Legge:** `fase5/riscv-tests-pico/`, `fase1` e `fase2` al commit 83607f9c. **Dove gira:** contenitore. **Stima:** 2-3 ore (STIMATO).

## NO

| Lavoro | Che cosa manca |
| --- | --- |
| Compilatore, seconda parte: lotti e ordine degli invii; poi resto di O8 | chiude la prima parte; stesso thread, stessi file. Parte da sé |
| Compilatore: `XRCV`, formato v4, prove sul circuito | il risultato della sintesi; con la B si buttano circa 2,5 g (STIMATO) |
| C4, C5a | già in corso dentro C2 |
| Corsia C5b, poi C6 e C7 | C1-C5a chiusi, scelta fra v4 e B, compilatore per 8 FPGA; per C7 il sì di Mirco |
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
| Unire `CORSIA-v4.md` in `ISA-v4.md` | C2 la legge, e la v4 non è confermata |
| `ISA-v4.md` §8, larghezza delle costanti nei `derivati` | è una regola nuova in un contratto: vuole una revisione nuova (4.3) e l'avviso a chi lo usa (r. 204-207), e C2 e il compilatore ci stanno lavorando sopra. Si fa quando chiudono, prima che il compilatore scriva i `derivati` |
| Pagina Simulation del sito | Mirco deve guardare la bozza. Non è un lavoro da lanciare |

**Le altre traduzioni**

| Pezzi | Perché no |
| --- | --- |
| `corsia-v4`, `corsia-calendario`, `corsia-lr10` | C2 li usa; dopo, insieme al codice di C2 |
| `compilatore-v4`, `quota-scambio`, `o8-memorie`, `lr10-fnxir` | in lavoro, o usati dal compilatore (`percorsi.py` r. 19, `tempi.py` r. 14, `prove.py` r. 1269) |
| `core-v4`, `core-v4-shell`, `isa-v4` | li cambia la correzione dopo la sintesi, li leggono C2 e, dopo la sintesi, il collegamento nella CL |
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

### Lavoro 3, solo dopo un sì di Mirco
> Metti l'obiettivo di 5,5x in `docs/rtl-fpga/PIANO-v4.md` (r. 46, 463 e 474) e in `docs/rtl-fpga/core-v4/CONFRONTO-D4.md` §5: 3x = il motore funziona, 5,5x = si va live, 10x = si vende a tanti. Accanto ai 140 MHz, che valgono per 3x, scrivi i clock per 5,5x rifacendo il conto di `conti-d4/lr10_vero.py` con 5,5 al posto di 3, in Python e in awk, in file nuovi. Cambia anche la formula: (VCPL + 707) / 29,6 vale per 3x; per 5,5x il divisore è 13,2 (19,61 µs meno 6,38). Rileggi anche le righe 49, 57 e 471 del piano (numeri di riga al commit 9749142b), che parlano di 3 volte. Scrivi che nel caso peggiore servono più di 250 MHz e che cosa lo abbassa. Usa la soglia delle 30 sintesi che ha scelto Mirco. Non toccare la frase che `core-v4-shell/regola.py` controlla, né `regola.py`, né `PIANO-sintesi-v4.md`. Revisione gstack e revisore esterno.

### Lavoro 4, solo dopo un sì di Mirco
> Fai girare Dhrystone e CoreMark su PicoRV32 sul modello del motore, contro Verilator ciclo per ciclo e poi senza Verilator, come in `lab/rtl-fpga/fase5/riscv-tests-pico/`. Cartella nuova `lab/rtl-fpga/fase5/benchmarks-pico/`, codice in inglese. Usa il chip `muldiv` di quel lavoro, perché i programmi vogliono moltiplicazioni e divisioni. `fase1`, `fase2` e PicoRV32 agli stessi commit di `riscv-tests-pico`, senza cambiarli. I programmi vanno collegati e avviati da 0: Dhrystone di suo parte da 0x10000, fuori dai 64 KiB del banco. Il numero di giri si fissa nel piano, perché decide la durata. È una prova di correttezza, non di velocità: i punteggi non si pubblicano come velocità del motore. Piano rivisto prima del codice, poi revisione gstack e revisore esterno. Niente spese.

## Dove ho cercato
`git log` da 86e3ac6a a 9749142b; chi legge ogni cartella di `lab/rtl-fpga/`, con grep su programmi e workflow; stato dei thread; `PIANO-v4.md` §3 e fasi; `CONTROLLO-WEEKEND.md`; `LAVORI-LANCIABILI-23-12.md` di stamattina; `controllo-piano/CONTROLLO.md`; `DOPO-parte-v4.md`; `revisione-uvm/REVISIONE.md`. Per il lavoro 4: "dhrystone" e "coremark" in `lab/` e `docs/`: solo righe di piano e dati di altri. L'area dello scambio con Yosys è già misurata (`RISULTATI-scambio.md` §4): non si rifà come misura, si rilancia solo per controllare che la traduzione non l'abbia cambiata.

## Controlli fatti
| Giro | gstack `review` (critici/alti/medi/bassi) | Revisore esterno nuovo | Dopo |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 4 / 6 | 0 / 0 / 3 / 4 | corretti tutti: la traduzione passa fra i lavori che vogliono un sì; la riga del contratto ISA esce dal lavoro 1 |
| 2 | 0 / 0 / 0 / 7 | 0 / 0 / 0 / 4 | **puliti tutti e due**; bassi corretti e chiuso (regola del 22/12) |
| 3, giro breve delle 00:41 | 0 / 0 / 2 / 3 | 0 / 0 / 1 / 5 | corretti tutti, tutti nel testo di incarico del lavoro 2: due trappole in più, "prima" e "dopo" senza contraddizioni, elenco dei file, pagine grandi, Yosys |
| 4 | 0 / 0 / 2 / 4 | 0 / 0 / 1 / 4 | corretti tutti. I medi venivano dalla correzione del giro 3 (errore sui nomi sconosciuti), che avrebbe reso cieche le prove dei guasti. **Cambiato metodo:** niente cambi di comportamento, un programma confronta i nomi |
| 5 | 0 / 0 / 0 / 2 | 0 / 0 / 1 / 4 | corretti tutti: trappola 8, e l'incarico adesso chiede l'elenco di tutta la specie e una prova che i banchi sono svegli |
| 6 | 0 / 0 / 0 / 3 | 0 / 0 / 0 / 2 | **puliti tutti e due**; bassi corretti e chiuso (regola del 22/12) |

Il revisore esterno è un'altra istanza di Claude con solo i file e la domanda (Codex non è installato). gstack 1.114.0.0, senza i suoi programmi.

## Non verificato
- Il codice di C2 non è sul ramo: che usi le cartelle della corsia viene dal suo incarico.
- Le trappole del lavoro 2 vengono dalla lettura del codice (e, per la terza, dei sorgenti di Verilator v5.054). Non ho provato a tradurre niente: se e di quanto cambierebbero i numeri non lo so.
- Non ho rilanciato le prove di nessun pezzo.
- Le stime sono mie, non del piano.
