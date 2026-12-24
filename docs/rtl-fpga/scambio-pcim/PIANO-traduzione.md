# Piano: lo scambio fra FPGA in inglese (24/12/2026)

Compito: `lab/rtl-fpga/scambio-pcim/`, un altro pezzo della traduzione del codice in inglese (regola di Mirco del 23/12). Incarico intero in
[traduzione/INCARICO.md](traduzione/INCARICO.md); sì di Mirco del 24/12. Costo 0 €. Etichette: MISURATO, STIMATO, RIPORTATO.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato leggendo tutto il codice** delle due cartelle, `core-v4/prove4.py`, `rtl4.py`, `motore4.py`: le otto trappole dell'incarico sono vere, più quelle dalla 9 alla 14 qui sotto.
- **Verificato nei sorgenti di Verilator 5.054** (`src/V3EmitCFunc.cpp`): il valore di partenza di un registro senza `rst` usa un numero ricavato dal nome del segnale e da quello del modulo.
- **Verificato con grep su tutto il ramo:** fuori dalle due cartelle nominano lo scambio solo `.github/workflows/exchange-shell.yml` e documenti (`PIANO-v4.md`, `CONFRONTO-D4.md`,
  `PIANO-lotti-invii.md`, quest'ultimo da non toccare, e 5 file di `project-files-archive/`, che sono storia e restano com'erano).
- **Dopo il piano:** che cosa è girato e con che esito sta in [traduzione/CONSEGNA.md](traduzione/CONSEGNA.md) e nei file dei risultati, non qui.
- **NON verificato:** niente di nuovo sul comportamento dello scambio e sull'hardware vero. Questo lavoro non li cambia.

## Cosa cambia e cosa no
**Cambia:** nomi di file, moduli, segnali, funzioni, tipi, campi, variabili, commenti, messaggi, uscite delle prove, `LEGGIMI.md` (diventa `README.md`). La tabella dei nomi è [NOMI-inglese.md](NOMI-inglese.md).
**Non cambia:**
- il comportamento, compresi i difetti già scritti nei documenti (l'attesa di 7 secondi in `fnxs_host.h`);
- la cartella `scambio-pcim`, i file `fnxs_host.h` e `fnxs_crc.svh`, il prefisso `fnxs_`, i formati in memoria e i numeri dei registri;
- i nomi che vengono dal core: porte `tx_*`, `rx_*`, `cr_*`, `cred_*`, `h_*`, `o_stato`, `o_errore`, `o_j` (collegate con `.*`), parametri (`NLOT`, `NRIGHE`, `SENZA_MEM`...), `FNX4_CARTELLA`;
- `core-v4/`, `core-v4-shell/`, `isa-v4/`, `fase3/`, `fase3a/`, `lr10-fnxir/`, `n4-memoria/`: si leggono e basta;
- i rapporti in `gstack/` e i file in `traduzione/INCARICO.md`: sono storia.

## Le trappole
Due specie: **(L)** nomi che legano due file e che nessuno segnala se cambiano da una parte sola; **(N)** testi o nomi che cambiano un seme, un valore di partenza o un conto.

| # | Specie | Dove | Cosa si fa |
| --- | --- | --- | --- |
| 1 | N | `vera.py`: `f'vera {seme}'`, `f'scambio {seme}'`, `f'F {seme}'` sono semi | restano in italiano, con un commento che dice perché |
| 2 | N | `banco.cpp`: il seme dipende da `std::hash` del nome della famiglia | una tabella nel banco dà il nome vecchio per ogni nome nuovo; un nome fuori tabella dà sé stesso, come oggi |
| 3 | N | valori di partenza di Verilator dal nome del segnale | confronto a valori fissi, vedi "Come" punto 4 |
| 4 | L | `exchange-shell/tests/cores.py` sostituisce `vera.libreria` | il programma di confronto controlla che ogni nome assegnato su un modulo nostro esista già in quel modulo; un guasto in `exchange_shell.sv` deve far fallire il gruppo `cores` |
| 5 | L | un nome di prova sconosciuto fa girare un'altra prova, che passa | **nessun errore nuovo** sui nomi sconosciuti; il programma di confronto controlla chi manda e chi riconosce, eccezioni per elenco: `caso` e `ingressi` |
| 6 | L | `run_tests.py` legge le righe stampate e le chiavi dei conti; `cores.py` cerca parole negli errori | il confronto prova le espressioni di `run_tests.py` sulle righe che i banchi stampano davvero, e cerca le parole `xs_`, `OCL`, `bus master`, `config`, `in flight` nei messaggi tradotti |
| 7 | L | `guasti.py` conta i presi cercando `preso ` nella riga | etichette `caught  ` ed `ESCAPED `; nessuna descrizione e nessun motivo contiene "caught" |
| 8 | L | metodi di `vera.Macchina` che ridefiniscono quelli di `core-v4` | tengono nome e nomi degli argomenti: `__init__`, `__del__`, `_bene`, `scrivi_host`, `leggi_host`, `carica`, `corsa`, `_dopo`, `passa`, `svuota`, `confronta_n1`, `azzera`, `conti`, e gli attributi della base |
| 9 | L | `prove4.macchina = macchina`: `vera.py` sostituisce una funzione di `core-v4` | il nome a sinistra resta, quello a destra si traduce |
| 10 | L | chiavi dei conti: `programmi`, `saltati` (da `prove4`), `cicli`, `lotti`, `pause` (dal core) | restano; solo `riletture` è nostra e diventa `rereads` in tutti i file insieme |
| 11 | L | prefisso `coppie_da_` nei file di risultati di `fase3a` e `lr10-fnxir` | resta |
| 12 | L | riferimenti per gerarchia (`dut.scambio.niente`...), nomi dei file che Verilator produce (`Vvera_top__ALL.a`, `Vfnxs_scambio.h`), pezzi di C++ cercati da `patches.py`, righe cercate dai guasti | stessa tabella di nomi per tutti; ogni testo cercato deve comparire una volta sola nel file nuovo |
| 13 | L | `run_faults.py` chiama "non compila" un errore che contiene `build of` o `link`; `run_tests.py` cerca `FPGA` e `MALE` | nessun messaggio tradotto contiene quelle parole per caso; `MALE` diventa `FAIL` insieme in tutti e due |
| 14 | L | moduli Python con lo stesso nome nelle due cartelle (`cores.py`, `run_tests.py`) importati nello stesso programma | i nostri si chiamano `real_cores.py`, `all_tests.py`, `faults.py` |

Variabili d'ambiente: `FNXS_CARTELLA` diventa `FNXS_BUILD` in tutti e due i lati, `FNXS_RTL` resta, `FNX4_CARTELLA` è del core e resta.

## Come
1. Un programma cambia nomi, commenti e testi pezzo per pezzo della grammatica (SystemVerilog, C, C++) con due tabelle; il codice in mezzo non si riscrive. Dove la stessa parola italiana ha due significati
   (`letto` è la testa dell'anello ma in due posti è "è stato letto") la tabella lo dice riga per riga. Python e bash, che sono pochi e pieni di testi, si traducono a mano.
   `fnxs_crc.svh` lo rigenera `make_crc.py`.
2. `patches.py` e le coppie "testo vecchio, testo nuovo" di `guasti.py` passano dalla **stessa** tabella. Controllo: guasto messo nel file vecchio e poi tradotto = guasto nuovo messo nel file nuovo, per tutti i 137 e i 91.
3. **Controllo che il codice sia lo stesso,** con un secondo programma (`gstack/09-traduzione/compare.py`) che legge solo i file vecchi e nuovi, non le tabelle:
   - tolti commenti e testi, stessi simboli, numeri e parole del linguaggio, nello stesso ordine; nomi uno a uno in ogni file, e fra i file per i nomi che li legano (porte, API, chiavi);
   - stessi `%` nei testi con lo stesso ordine; per Python stesso albero, con lo stesso controllo dei nomi; dove un file Python cambia di più (tabella dei guasti) si confronta il valore, non il testo;
   - le trappole da 1 a 14, una per una;
   - i nomi uniti o divisi apposta sono in `exceptions.py`, uno per uno, con il motivo (fra questi `wait_us`, che in `exchange_platform.c` c'era già come funzione); i testi che cambiano in `changed_texts.txt`: uno fuori lista è un errore;
   - **il programma si prova da solo:** rimette un nome vecchio in un file alla volta, e deve accorgersene ogni volta (dove la stessa parola è anche un'altra cosa nel file, se ne accorge il compilatore o Python: `compare.py` elenca quei casi). Un controllo che non si è mai visto fallire non conta.
4. **Numeri a valori fissi (trappola 3).** Due copie di tutto il ramo fuori dal repository, codice vecchio e codice nuovo, tutte e due con `Verilated::randReset(0)` e `--x-assign 0 --x-initial 0`;
   `prove.py` intero in tutte e due. I numeri devono essere **identici**: corse, cicli, lotti, crediti, riletture, programmi. Queste due modifiche vivono solo nelle copie.
5. **I banchi sono svegli.** Un'uscita rovinata apposta in `v_uscita`: devono fallire `prove.py vere` (`all_tests.py real`) e i gruppi `plain` e `cores` di `exchange-shell`.
6. I commenti di `fnxs_host.h` e dell'RTL sono il contratto per chi usa lo scambio, e un "non" perso passa tutte le prove: la revisione li rilegge fianco a fianco.

## Quando è riuscito
| Prova | Prima | Dopo |
| --- | --- | --- |
| Confronto del codice | - | 0 differenze non spiegate; ogni nome vecchio rimesso viene visto dal confronto, o dal compilatore nei casi che `compare.py` elenca |
| Prove a valori fissi, vecchio contro nuovo | da fare, prima volta | numeri identici in ogni riga |
| Tutte le prove dello scambio | `risultati/prove.txt`, `durata.txt` | stesse righe, corse, programmi, saltati; 0 sbagliati |
| 137 guasti dello scambio | `risultati/guasti.txt` | gli stessi, uno per uno, con lo stesso esito |
| `run_tests.py` di `exchange-shell` | `results/tests.txt`, fino a "ALL PASSED in 1495 s"; per `lint`, `tap`, `cl`, `host` le righe in fondo | stesse righe, corse, programmi |
| 91 guasti di `run_faults.py` | `results/faults.txt` | gli stessi, uno per uno |
| Celle di Yosys | `risultati/stima-yosys.txt` | uguali; se no si spiega con la causa trovata |
| Banchi svegli: un'uscita rovinata in `v_output` | - | falliscono `all_tests.py real` e i gruppi `plain` e `cores` |
| Un guasto in `exchange_shell.sv` (trappola 4) | - | fallisce il gruppo `cores` |
| Pagine grandi vere su GitHub | già passate | passano con il nuovo `fnxs_host.h`. Girano solo dopo il push su `claude/agenti`: il lavoro si dice riuscito solo quando sono verdi. Se falliscono: si legge la riga, si corregge subito con un altro commit; se la causa non si trova in giornata, si torna indietro con `git revert` del commit del codice |
| Parole italiane rimaste | - | solo quelle dell'elenco "non cambia", delle trappole 1, 2 e 8-11 e i nomi del core; elenco intero in `gstack/09-traduzione/unchanged.txt` |

Nelle prove normali cicli, lotti, crediti, riletture, accessi e secondi **possono** cambiare (trappola 3). Il "prima" è già misurato e non si rifà. Se un conto che doveva restare uguale cambia, si cerca la causa: non si aggiusta il conto.

## Dove gira
**Contenitore di Claude** (4 processori, 15 GB, Python 3.13, Verilator 5.054). Una passata intera: 11 + 25 minuti per lo scambio, 25 + 10 per `exchange-shell` (MISURATI nei lavori di prima, sulle loro
macchine). Il confronto a valori fissi: circa 22 minuti (STIMATO). I pezzi sono indipendenti, ma i lavori sono "passa o non passa" e se ne fa una passata sola: dividerli su 4 macchine di GitHub farebbe risparmiare forse
40 minuti e chiederebbe un workflow nuovo, con Verilator da compilare ogni volta (qui più di 10 minuti). Non conviene. La memoria basta (MISURATO prima: sotto 4 GB).
**GitHub** solo per le pagine grandi vere, che qui non si possono avere: workflow che c'è già, macchine standard gratuite, risultato letto dalle righe stampate. Si aggiunge `lab/rtl-fpga/scambio-pcim/host/**` ai suoi `paths`.

## File
**Scrive:** `lab/rtl-fpga/scambio-pcim/`, `lab/rtl-fpga/exchange-shell/` (solo i nomi presi dallo scambio), `docs/rtl-fpga/scambio-pcim/`, `docs/rtl-fpga/exchange-shell/PIANO.md` e `RISULTATI.md`, i `paths` di `exchange-shell.yml`.
**Legge:** `core-v4/`, `core-v4-shell/`, `isa-v4/`, `fase3/`, `n4-memoria/`, risultati di `fase3a/` e `lr10-fnxir/`. **Non tocca** `compilatore-v4/`, `traduttore-radice/`, `g1-g2/`, dove lavorano altri.
Codice vecchio e nuovo entrano in **un solo commit**, a prove finite: sul ramo le due cartelle funzionano sempre. Prima di ogni push `git pull`; un conflitto con file di altri ferma il lavoro.
In `SCAMBIO.md` si aggiungono due spiegazioni già chieste (registro 3 bit 2, `WVALID` dopo `AWVALID`): non sono regole nuove.

## Piano B
- Il controllo automatico non regge su un costrutto: quel pezzo si confronta a mano, riga per riga, e lo si scrive.
- I numeri a valori fissi non sono identici: si divide la traduzione per file (prima solo l'RTL, poi solo il banco, poi solo Python) finché si trova il nome che cambia il conto, e quel nome si aggiunge alle trappole.
- Le celle di Yosys cambiano: si confronta il modulo uno a uno con i nomi vecchi rimessi; se la causa è l'ordine dei nomi dentro Yosys lo si scrive con la prova.

## Stima
3-4,5 ore (STIMATO nell'incarico: circa 3.250 righe in 16 file, più i nomi in `exchange-shell`). Il massimo vale se la revisione fa rifare la passata di prove.

## Revisione
Un giro = skill gstack `plan-eng-review` (1.114.1.0, commit 225af30) e un revisore esterno nuovo (altra istanza di Claude, solo file e domanda; Codex non è installato). Voti: critici / alti / medi / bassi.

| Giro | `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | non fatta in questo giro | 0 / 0 / 0 / 3 PULITO (`gstack/10`) | corretti tutti e tre |
| 2 | 0 / 0 / 0 / 4 PULITO (`gstack/12`), sul piano corretto e a codice già scritto | il giro 2 del codice (`gstack/12`) | corretti tutti e quattro. **Piano chiuso** |
