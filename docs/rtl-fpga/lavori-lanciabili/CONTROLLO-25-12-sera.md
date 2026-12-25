# Che cosa può partire la sera del 25/12/2026

**Sì, due lavori a 0 € possono partire adesso**, in due thread nuovi, senza macchine di GitHub per cominciare.

| # | Lavoro | Fretta | Che cosa sblocca |
| --- | --- | --- | --- |
| 1 | **Guscio per chip con reset asincrono e più orologi** (RA), con dentro le due scomodità di `genera.py` | alta: quasi tutti i chip veri hanno il reset asincrono | i banchi UVM pubblici (U5) e la prova UVM dei chip della campagna |
| 2 | **Somma di controllo sui pacchetti UVM**, nel modello | bassa: serve quando UVM girerà su una FPGA vera | chiude 24 guasti del collegamento che oggi non si vedono |

**I banchi UVM pubblici (U5) non partono ancora.** Aspettano il lavoro 1 e la chiusura del traduttore. La prova di oggi fa risparmiare lavoro: i loro tre chip passano dal traduttore nuovo, due così come sono e `regfile` dentro un involucro che abbiamo già, quindi **non vanno riscritti a mano**, come si pensava.

Parole usate: **guscio** è il pezzo che mette il nostro motore al posto del chip dentro il banco del cliente; **banco** è il programma di prova; **reset asincrono** è un reset che agisce subito, senza aspettare l'orologio; **modello** è il nostro motore simulato in un programma, senza FPGA; **innesto** è mettere nei file veri le modifiche provate in copia; **guasto** è un errore messo apposta per vedere se una prova lo trova.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** `claude/agenti` al commit df25dcc4 (25/12, 22:07 UTC) e i file cambiati nei rami aperti: traduttore (`claude/project-thread-txxx7j`), scambio (`claude/project-thread-4odp16`), memorie grandi (`claude/project-thread-nk9jy3`) e compilatore (`claude/project-thread-xdbvsr`), questi ultimi due dell'altro account.
- **MISURATO qui**, `lab/rtl-fpga/lavori-lanciabili/probes/u5_translator.sh` ed esito in `u5_translator.txt` (la MMU con il convertitore di oggi è lanciata a mano, il comando è nello script):
  - `genera.py` rifiuta un sommatore con il reset asincrono, sia dal Verilog sia dalla forma a un orologio che fa `abbassa.py`. Quella forma esiste già e si calcola: manca il guscio;
  - il traduttore nuovo, al commit 3ee90d10, accetta il sommatore e la MMU di C910 (6.878 operazioni, 3-4 secondi) così come sono, e `regfile` dentro il nostro involucro `regfile_porte.sv`: da solo no, perché ha come porta un'interface. Il convertitore di oggi rifiuta `regfile` anche con l'involucro, e anche la MMU: 2-3 minuti, poi si ferma sulla regola D6 per un reset attivo basso (`refill_num_index`). **Accettato non vuol dire giusto:** i valori non sono stati confrontati con Verilator, e quel traduttore non è ancora chiuso.
- **NON verificato:** i giorni di lavoro, presi dalla tabella di marcia dove c'erano; quando il traduttore sarà chiuso; quanto costa la somma del lavoro 2 nel chip grande: è la sua prima misura.

## 1. PUÒ PARTIRE: reset asincrono e più orologi nel guscio (RA)
**Perché adesso.** Aspettava registri e asserzioni UVM (U3), chiusi oggi. Il resto c'è già da N5: il contratto (`docs/rtl-fpga/contratti/FNX-IR-v2.md`), la riduzione a un orologio solo (`lab/rtl-fpga/n5-clock/fnxir2/abbassa.py`) e un guscio di prova con le sue regole (`lab/rtl-fpga/n5-clock/guscio/`). Motore e compilatore non cambiano, quindi non dipende dalla forma del motore.

**Obiettivo:** `genera.py` accetta un chip con reset asincrono da una porta e con più orologi che arrivano da fuori, e il banco vede le stesse uscite del chip vero, anche fra due fronti. Le forme che il contratto non copre si fermano con un messaggio.

**Scrive solo in:** `lab/rtl-fpga/g1-g2/`, `lab/rtl-fpga/multi-clock-wrapper/` e `docs/rtl-fpga/multi-clock-wrapper/` (le ultime due nuove). In `lab/rtl-fpga/uvm-registers/` solo `rifai_uvm.sh`, `prova_firtool.py`, `prova_rules.py` e `prova_faults.py`, e solo dove la prova 5 lo chiede. Ogni riga cambiata si elenca nel risultato. Se servono prove su GitHub, solo una riga con il proprio ramo in `.github/workflows/g1-g2.yml`.

**Tre file da non toccare all'inizio:** `programma.py` e `nomi.cpp` in `g1-g2/`, che l'innesto delle memorie grandi sta cambiando, e `cl-v4-exchange/sources.txt`. I primi due si possono cambiare solo quando quell'innesto è su `claude/agenti`. Finché non c'è, si leggono e basta.

**Non tocca mai:** `lab/rtl-fpga/n5-clock/`, `lab/rtl-fpga/fase1/`, `lab/rtl-fpga/fase2/`, `lab/rtl-fpga/fase3/`, `lab/rtl-fpga/traduttore-radice/`. L'ingresso è il testo FNX-IR v2, che danno sia `converti2.py` sia il traduttore nuovo: così, quando il traduttore entra, il guscio non si rifà.

**Prima le due scomodità, poi RA,** nello stesso thread: cambiano lo stesso file e chiedono le stesse prove finali, oltre 4 ore. Sono la rilettura veloce dello stato (`lab/rtl-fpga/uvm-bench-wrapper/genera_fast.py`, già provata) e le definizioni `-D`. La prima accorcia anche le prove di RA.

**Prove che lo chiudono:**
1. **stesso banco, chip originale in Verilator e guscio:** tutte le uscite confrontate a ogni istante in cui qualcosa cambia, **non solo ai fronti dell'orologio**, con il reset dato fra due fronti in momenti a caso. Chip: il sommatore pubblico, `due.v`, `tre.v` e `async_fifo` di N5, due PicoRV32 su due orologi, e il Rocket piccolo **originale**, con i suoi due moduli a reset asincrono e non con la copia `chip_sync.sv` usata finora;
2. **il primo banco UVM pubblico:** quello del sommatore (`cheajguevara/Verilator_UVM`, commit 41aed9ff), senza cambiarlo, sul guscio: stesso esito con 3 semi, e gli stessi 18 errori con il chip rotto;
3. le 25 forme di banco SystemVerilog di `lab/rtl-fpga/n5-clock/guscio/risultato_misura_t10.txt`, sul guscio vero: le 13 buone uguali al chip, le 12 fermate ancora fermate;
4. chip a caso con uno, due e tre orologi, reset attivi alti e bassi, uscite che sono registri e uscite che sono logica: mai un valore diverso senza messaggio. Il confronto a caso con Verilator di `genera.py` deve coprire anche questi chip, e restare acceso;
5. accesso per nome (`--backdoor`): i registri con reset asincrono, compresi i 3 del Rocket piccolo che oggi non hanno nome, si leggono e si scrivono davvero per nome. Un messaggio al loro posto, che è quello che succede oggi, vale solo per forme elencate una per una con il motivo. **I nomi si danno solo a chi arriva da FNX-IR v2.** Dalla versione 0, dove il reset è letto al fronte, quei registri restano senza nome: con il nome il guscio mostrerebbe il valore vecchio fra il reset e il fronte (provato dal revisore: chip 0, guscio f0). Quindi le prove di oggi sulla versione 0 restano come sono, e il Rocket piccolo si rifà in più dall'originale con la v2;
6. **un chip a un orologio non cambia:** il guscio generato è uguale a prima, byte per byte, tranne le righe che dicono comando e versione;
7. la rilettura veloce dà lo stesso esito di quella di prima, con il controllo ogni 50 cicli; con `-D` il guscio è uguale a quello fatto con il file in più di `lab/rtl-fpga/uvm-bench-wrapper/chips.sh`, e una definizione diversa fra chip e banco si ferma;
8. guasti messi apposta nel codice nuovo, tutti visti: reset visto solo al fronte, orologio scambiato, periodo sbagliato, impulso di reset perso, uscita non aggiornata fra due fronti;
9. P0 e P1 ancora puliti; alla fine tutte le prove di G1-G3 (`rifai_g12.sh`) e di `lab/rtl-fpga/uvm-registers/rifai_uvm.sh`;
10. gstack e revisore esterno puliti.

**Trappole:**
- `converti2.py` ha 10 forme rare che danno un valore sbagliato in silenzio (`docs/rtl-fpga/n5-clock/PROVA-MIRATA.md`). Non si corregge qui, lo sostituisce il traduttore: per questo il confronto con Verilator della prova 4 non si salta;
- la forma a un orologio chiama l'orologio `fnx_clock_base`, e `genera.py` rifiuta i nomi che cominciano con `fnx_`. Le porte del guscio sono gli orologi veri del chip, non quello;
- con un reset attivo basso, un registro in più (`fnx_rp_...`) ricorda il reset di prima: l'uscita fra due fronti dipende anche da lui;
- **la v2 da sola non basta per i nomi:** anche lì il registro tiene il valore vecchio finché il motore non fa il passo del reset, e una scrittura per nome con il reset attivo resta coperta. Il guscio tratta i due casi, o si ferma con un messaggio. Si provano tutti e due;
- un impulso di reset che comincia e finisce fra due fronti non esiste nel modello: si ferma;
- `rifai_g12.sh` in fila dura circa 4 ore e un quarto: si divide in gruppi, dando i nomi delle prove. Una modifica a `genera.py` dopo le prove finali le annulla;
- quando il traduttore sarà unito al convertitore (R2) cambieranno altri file vicini: RA deve entrare prima, o R2 aspetta. Mai i due innesti insieme.

**GitHub Actions:** zero macchine. Per le prove finali, se ce ne sono libere, 4 farebbero prima: si chiedono al coordinatore.
**Stima:** la tabella dice 1,5 giorni, 3 con intoppi. Con le due scomodità e le prove finali conto 3 giorni, 5 con intoppi: è una stima mia.

## 2. PUÒ PARTIRE: somma di controllo sui pacchetti UVM
**Perché adesso.** `docs/rtl-fpga/uvm-attach/RISULTATI.md` §4: con la somma spenta, com'è oggi sulla FPGA, 24 guasti del collegamento su 128 non si vedono, e in 3 casi non se ne accorge neanche UVM. Vuol dire dare al cliente un esito sbagliato in silenzio. La proposta scritta lì non è mai stata provata. La somma sta nella logica attaccata al chip e nel programma che legge, quindi vale con qualunque forma del motore. Solo il margine sul 4× (prova 5) è provvisorio: si rifà con il motore nuovo.

**Obiettivo:** ogni anello di pacchetti porta con sé una somma, con dentro il nome dell'anello, calcolata **quando il pacchetto viene scritto** e controllata dal programma che legge. I 24 guasti si vedono tutti, e si sa quanto costa.

**Scrive solo in:** `lab/rtl-fpga/uvm-ring-sum/` e `docs/rtl-fpga/uvm-ring-sum/`, cartelle nuove. Legge al commit df25dcc4, e copia quello che deve cambiare: `lab/rtl-fpga/uvm-packets/`, `lab/rtl-fpga/uvm-attach/`, `lab/rtl-fpga/uvm-reference-bench/` e il modello del motore, `lab/rtl-fpga/fase3/modello/`.

**Prove che lo chiudono:**
1. i 128 guasti di `uvm-attach` §4 rifatti: i 104 di prima ancora visti, e i 24 scoperti visti tutti dal collegamento. Guasti nuovi: due parole scambiate di posto, un pacchetto intero preso da un altro anello con lo stesso ciclo, un pacchetto del giro prima, la somma stessa rovinata;
2. si scrive quali guasti la somma scelta **non può** vedere e con che probabilità. Una somma semplice non vede due parole scambiate: va scelta apposta;
3. niente falsi allarmi: le 12 corse buone del 3×3 (1, 2, 4 e 8 agenti, 3 semi), le 28 con i 7 guasti del chip e le fermate a ogni ciclo danno le stesse operazioni e gli stessi errori di prima;
4. una fermata a metà di un pacchetto, un anello pieno e la ripartenza: la somma resta giusta;
5. il costo: operazioni e registri in più nel chip con 1, 8 e 22 agenti, byte in più a ogni fermata, tempo in più di UVM. Accanto, quanto resta del margine di `uvm-attach` §6. Se con 22 agenti il 4× non regge più, lo si dice in cima e si propone una somma più piccola;
6. gstack e revisore esterno puliti.

**Trappole:**
- **il modello del motore va fissato.** `attach_engine.cpp` e `native_gen.cpp` prendono `motore.cpp` dall'albero di oggi. L'innesto delle memorie grandi lo cambia: dopo il `git pull` la copia non si compila più (provato, 4 errori). Si estrae `lab/rtl-fpga/fase3/modello/` al commit df25dcc4 in una cartella fuori dal repository, come `chip.sh` fa già con `FERMO` e `V4`, e la copia prende quello;
- la somma copre quello che succede **dopo** la scrittura dell'anello. Un errore della logica prima resta scoperto: si scrive nei limiti;
- la somma vale sui pacchetti letti fino a quel momento: chi legge deve sapere fino a dove, se no dà falsi allarmi;
- un programma compilato nuovo chiede di rilanciare `early_reads.py`;
- il chip non ha licenza: chip, programmi compilati e registrazioni restano fuori dal repository e dai log.

**GitHub Actions:** zero macchine; lr10 intero resta fermo. **Stima mia:** 2 giorni, 3 con intoppi.

## Che cosa aspetta, e perché
| Lavoro | Che cosa aspetta |
| --- | --- |
| Banchi UVM pubblici (U5) | il lavoro 1 e il traduttore chiuso. I banchi girano già in Verilator (`lab/rtl-fpga/g0-u0/u5/banchi/`). La MMU passa così com'è. Per `regfile` serve in più: un pezzo che porti la sua interface al guscio, e l'opzione `+verilator+rand+reset+1`, perché quel banco non dà mai il reset; con quella opzione anche i registri del guscio partono da 1, e va controllato. Il sommatore lo prova già il lavoro 1. Partire prima con il traduttore di oggi vorrebbe dire rifare le prove a ogni sua correzione |
| Traduttore unito al convertitore (R2) e memorie da file nel traduttore (GC) | il traduttore chiuso, e il lavoro 1 già salvato |
| UART di OpenTitan (U5c) e segnali interni letti dal banco (G5) | il lavoro 1 e il traduttore chiuso |
| Reset troppo corto del core | l'innesto delle memorie grandi, che cambia ancora `lab/rtl-fpga/cl-v4-exchange/sources.txt`. Le altre due condizioni sono vere: 324 core innestati, prova matematica chiusa. I file del core li tiene l'altro account: la correzione va con la sua prossima modifica del core (5 stadi e orologio). Non c'è fretta: il nostro ponte tiene il reset almeno 3 cicli |
| Circuito piccolo per una FPGA | lo scambio chiuso, poi macchine GitHub |
| Pacchetti UVM su lr10 intero | la forma nuova del motore, poi macchine GitHub |
| Scrivere una memoria per nome dal banco | l'innesto delle memorie grandi, che cambia il modello del motore. Poi è un lavoro piccolo, dopo il lavoro 1 |
| Stampa e fine del test (D1, D2) | un sì di Mirco (tabella di marcia: entro il 10/02), e il compilatore dell'altro account, che cambia gli stessi file |
| Guscio in un secondo simulatore (P2) | **Mirco:** un account AMD gratis, oppure 4-7 € su AWS. In tabella è per fine dicembre |
| Compilatore, formato v4 (A3); sintesi; corse su AWS | fermi per decisione di Mirco |
| Idee per il motore (`docs/rtl-fpga/speed-ideas/IDEE.md`) | Mirco decide se passarle all'altro account |
| Prime prove dei chip della campagna (C1) | il traduttore chiuso |

**Non vale un lavoro da solo:** i due difetti bassi dei limiti 10 e 11 di `docs/rtl-fpga/uvm-registers/RISULTATI.md`. Si fermano con un messaggio. Il thread del lavoro 1 corregge quello di `genera.py` se passa da quelle righe.

## Testi di incarico pronti
> **1.** Fai accettare al guscio i chip con reset asincrono e con più orologi che arrivano da fuori (RA in `lab/rtl-fpga/tabella-di-marcia/works.csv`), e prima togli le due scomodità di `genera.py`: la rilettura lenta dello stato e le definizioni `-D` che mancano. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 1 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-sera.md`, che contiene file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/contratti/FNX-IR-v2.md` (§5 sono le regole del guscio), `docs/rtl-fpga/n5-clock/RISULTATI-n5.md` §6, `docs/rtl-fpga/uvm-registers/RISULTATI.md`, `docs/rtl-fpga/g3-g4/RISULTATI-g3.md` e `docs/rtl-fpga/uvm-bench-wrapper/RISULTATI.md`. Parti dal commit df25dcc4 o dalla punta del ramo. Scrivi solo in `lab/rtl-fpga/g1-g2/`, `lab/rtl-fpga/multi-clock-wrapper/` e `docs/rtl-fpga/multi-clock-wrapper/`, le ultime due nuove, più le poche righe di `lab/rtl-fpga/uvm-registers/` dette nel foglio; `lab/rtl-fpga/g1-g2/programma.py` e `lab/rtl-fpga/g1-g2/nomi.cpp` solo dopo che l'innesto delle memorie grandi (ramo `claude/project-thread-nk9jy3`) è su `claude/agenti`. Leggi e non cambiare `lab/rtl-fpga/n5-clock/`, il traduttore, il compilatore e i modelli del motore. Primo comando: `bash lab/rtl-fpga/installa.sh`; per il Rocket piccolo anche `bash lab/rtl-fpga/installa-rocket.sh`, e per P0 `python3 -m venv /home/claude/venv-slang && /home/claude/venv-slang/bin/pip install --only-binary :all: pyslang==9.1.0`. Piano corto rivisto prima del codice. Le prove stanno nel container, divise in parti; hai zero macchine su GitHub Actions: per le prove finali chiedi prima al coordinatore. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare, nessun messaggio agli altri thread. Mai chiavi o dati privati nei file, che sono pubblici. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dai tuoi file, fermati e dillo.

> **2.** Aggiungi ai pacchetti UVM una somma di controllo per ogni anello, con dentro il nome dell'anello, calcolata quando il pacchetto viene scritto, e misura quanti guasti del collegamento si vedono in più e quanto costa. Tutto nel modello, senza spendere. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e il paragrafo 2 di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-sera.md`, che contiene file permessi, trappole e prove di chiusura; poi `docs/rtl-fpga/uvm-attach/RISULTATI.md` (§4, §6 e §7) e `docs/rtl-fpga/uvm-packets/RISULTATI.md`. Leggi al commit df25dcc4, senza cambiarli, `lab/rtl-fpga/uvm-attach/`, `lab/rtl-fpga/uvm-packets/`, `lab/rtl-fpga/uvm-reference-bench/` e `lab/rtl-fpga/fase3/modello/`: quello che deve cambiare si copia, e il modello del motore si estrae a quel commit fuori dal repository, perché sul ramo comune sta per cambiare. Scrivi solo in `lab/rtl-fpga/uvm-ring-sum/` e `docs/rtl-fpga/uvm-ring-sum/`, cartelle nuove. Primi comandi: `bash lab/rtl-fpga/installa.sh`, poi `python3 -m venv /home/claude/strumenti/venv-o8 && /home/claude/strumenti/venv-o8/bin/pip install --only-binary :all: kahypar==1.3.7 numpy==2.2.6`; i programmi del 3×3 si rifanno con gli script di `lab/rtl-fpga/uvm-attach/`. Piano corto rivisto prima del codice. Le prove stanno nel container; hai zero macchine su GitHub Actions, e lr10 intero resta fermo. Il Verilog del chip non ha licenza: chip, programmi compilati e registrazioni restano fuori dal repository, che è pubblico, e fuori dai log. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessuna misura già fatta da rifare (le corse di prima si rifanno solo per il confronto con la somma), nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati e dillo.

## Revisione
| Giro | Chi | Critici / alti / medi / bassi |
| --- | --- | --- |
| 1 | gstack `plan-eng-review` (`gstack/32-plan-eng-review-sera.md`) | corretto prima del revisore esterno |
| 1 | revisore esterno nuovo (`gstack/33-revisore-esterno-sera.md`) | **pulito**: 0 / 0 / 3 / 3. Corretti tutti e sei |
| 2 | revisore esterno nuovo, sulle correzioni | **pulito**: 0 / 0 / 1 / 1. Corretti tutti e due |
| 3 | revisore esterno nuovo, breve | **pulito**: 0 / 0 / 0 / 1. Corretto con le parole del revisore |
