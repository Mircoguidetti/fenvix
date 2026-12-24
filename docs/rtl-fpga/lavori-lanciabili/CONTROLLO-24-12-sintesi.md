# Che cosa può partire dopo la sintesi del core v4 (24/12/2026, 16:03 in Italia)

**Sì, un lavoro gratis del piano può partire adesso: E2, cioè attaccare lo scambio fra FPGA al circuito e spostare le memorie dei core nelle URAM.** Non serve aspettare il file intero.
**Il 5,5× è ancora possibile, ma non è provato.** A 229,9 MHz e con 324 core per FPGA il conto per lr10 dà 6,7 volte Verilator, se i programmi mandano i dati presto (il compilatore ci sta lavorando). Con 266 core dà 5,5: giusto sul filo. Senza mandarli presto si scende a 5,2 e 4,6. Tutto STIMATO.

Parole usate: **core** è uno dei piccoli processori del nostro circuito; **scambio** è il passaggio dei dati fra le FPGA; **Block RAM** e **URAM** sono le memorie della FPGA, piccole le prime e grandi le seconde; **LUT** è la logica; **CL** è la parte nostra dentro la FPGA di AWS; **clock** è la velocità del circuito.

Numeri della corsa: `SINTESI-V4-24-12.md`, RIPORTATI da screenshot. W = `lab/rtl-fpga/tabella-di-marcia/works.csv`, P4 = `PIANO-v4.md`. Ramo `claude/agenti` al commit 48655716.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** la regola rifatta con i quattro clock (risposta v4); le somme delle risorse; il conto della velocità e dello spazio, fatto in due modi con gli stessi numeri (`lab/rtl-fpga/lavori-lanciabili/compare_speed.sh`); che cosa in W e P4 aspettava la sintesi; che nessun lavoro in corso scrive nelle cartelle di E2.
- **NON verificato:** la lettura ufficiale con il file; il clock con più di 64 core; il programma di lr10 a 266 o 256 core con il compilatore nuovo; lo scambio su FPGA vere; i 9,27 kHz di Verilator, che vengono da un articolo.

## Domanda 1: che cosa può partire
### PUÒ PARTIRE: E2, lo scambio nel circuito e le memorie nelle URAM
- **Perché adesso:** in W (r. 8) E2 aspettava due cose: la traduzione dello scambio, chiusa stamattina, e la scelta fra core v4 e strada B. La scelta c'è: 100 % contro il minimo di 95 %.
- **Perché non aspetta il file:** il file può cambiare la scelta solo se uno dei quattro clock è stato copiato male, e i conti di `SINTESI-V4-24-12.md` tornano. E il primo pezzo (lo scambio) serve anche alla strada B. Il secondo (le memorie nel core v4) si fa per ultimo: quando ci si arriva il file di solito c'è. Se il file desse un'altra risposta si butta solo il secondo pezzo, 0 €. **Deciso da Claude, da rivedere.**
- **Perché non tocca i lavori in corso:** `core-v4/` lo legge il compilatore, `core-v4-shell/` ed `exchange-shell/` li legge la preparazione dello scambio. E2 li usa da fuori e scrive solo in cartelle nuove. I file del core da cambiare si copiano lì; tornano al loro posto dopo, quando i thread hanno finito.
- **Obiettivo, in quest'ordine:**
  1. **lo scambio al posto dell'anello di prova:** `exchange_shell` collegato alle porte della macchina v4 e alla shell, come nella tabella di `exchange-shell/RISULTATI.md` §4, e un bit di comando per il `rst` dei soli core;
  2. **programma e dati di ogni core nelle URAM.** Oggi una delle due memorie grandi è ancora nelle Block RAM: 12,5 blocchi per core. Senza questo passo in una FPGA stanno al più 127 core.
- **Legge, al commit 48655716, senza cambiarli:** `lab/rtl-fpga/core-v4/`, `lab/rtl-fpga/core-v4-shell/`, `lab/rtl-fpga/exchange-shell/`, `lab/rtl-fpga/scambio-pcim/`, `lab/rtl-fpga/fase3/`, `lab/rtl-fpga/n4-memoria/`, `lab/rtl-fpga/isa-v4/`; `docs/rtl-fpga/contratti/CL.md`, `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`, `docs/rtl-fpga/isa-v4/ISA-v4.md`.
- **Scrive solo in:** `lab/rtl-fpga/cl-v4-exchange/` e `docs/rtl-fpga/cl-v4-exchange/`, cartelle nuove, più `.github/workflows/cl-v4-exchange.yml` se serve.
- **Prove che lo chiudono:**
  1. i 271 programmi "core v4 vero" di `exchange-shell/` passano attraverso la CL intera, dalle porte della shell, 0 sbagliati. Alla CL nuova servono anche i parametri `DP`, `CN`, `NLOT` e gli altri limiti, con i valori di oggi se non detti;
  2. le prove del core v4 (`core-v4/prove4.py`) passano con il core dalle memorie nuove, 0 sbagliate, e lo stato è uguale a quello del core di prima a ogni ciclo del chip;
  3. `prove_ponte.py`, in una copia che punta al ponte nuovo e con le porte nuove aggiunte alle due macchine finte, passa. Il bit del `rst` non sta in un indirizzo che `prova_registri_ocl` vuole a 0, e ha una prova sua (`prova_mappa` guarda solo il file della fase 3). Di `prove_cl4.py` una parte usa l'anello che qui si toglie (freno, righe contate, fila piena, gruppo "anello"): si riscrive con lo scambio e una memoria dell'host simulata, e si scrive gruppo per gruppo che cosa resta, che cosa cambia e che cosa cade;
  4. scambio pieno, poi la sequenza di `scambio-pcim/SCAMBIO.md` §4 regola 7 (spegnere, aspettare `fermo`, `rst` dei soli core con il bit nuovo, 1 ms, anelli azzerati, sessione nuova, ricarica): nessun lotto vecchio arriva dopo. Se si salta il `rst`, la prova deve fallire;
  5. guasti messi apposta nei file nuovi, tutti visti;
  6. il top con le porte vere di AWS passa il controllo di `lint_f2.sh`, e Yosys conta per core al più 5 Block RAM e 2 URAM;
  7. l'elenco dei cambi da riportare in `core-v4/`, `docs/rtl-fpga/contratti/CL.md` e nei comandi AWS, senza farli;
  8. gstack e revisore esterno puliti.
- **Trappole:**
  - **prima si prova la lettura da 1 ciclo, come oggi:** in questa sintesi ogni core ha già una delle due memorie grandi in una URAM, senza registri in più, e il circuito fa 229,9 MHz. Quando arriva il file intero si guarda quale delle due è: può bastare spostare l'altra;
  - un registro in più in lettura è una scelta per il clock, non un obbligo. Se serve, va fatto come parametro (0 o 1), e tocca più posti: con 1 l'ultimo stadio deve arrivare dopo (L almeno 4: le prove con L = 3 di `prove4.py` restano con 0); la coda delle istruzioni e i suoi crediti in `fnx4_core.sv`; `NPREP` = 4 in `fnx4_passo.sv`, che oggi non ha un ciclo libero, se no `e_vuota` si accende a ogni partenza; le letture dell'host di programma e dati, che oggi rispondono al ciclo dopo;
  - letture e scritture allo stesso indirizzo nello stesso ciclo: oggi la lettura dà il valore vecchio. La URAM non lo garantisce da sola;
  - i dati sono 16.384 parole da 16 bit e una URAM è 4.096 × 72: si scrive un quarto di riga per volta;
  - il banco `banco4.cpp` legge la memoria `mem` del core per nome, a parole da 16 bit: con righe da 64 o 72 bit serve una copia del banco che traduce l'indirizzo. Il modello e il confronto non cambiano. La cartella del circuito si sceglie con `FNX4_RTL`;
  - Yosys usa le URAM solo se glielo si chiede: `stima_yosys.py` non lo fa, per questo dava 1.429,5 Block RAM contro le 833 di Vivado. Per la prova 6 va acceso, in una copia dello script. Il clock non lo dice nessuno strumento gratis;
  - la coda degli `XSEND` nelle LUT e la maschera delle memorie sono K1, il clock più lento è E3: restano fuori.
- **Fretta:** alta. E3, K1, H1 e la sintesi di lr10 aspettano questo. Stima in W: 2 giorni.

### Quale lavoro aspetta che cosa
| Lavoro | Che cosa aspetta |
| --- | --- |
| Lettura ufficiale della sintesi (chiude S2) | **il file intero** |
| Sapere quale filo è il più lento, e se conviene accorciarlo | **il file intero**: gli screenshot non lo mostrano |
| Clock più lento nella CL (E3) | **E2** (stessi file) e **il file intero**. Adesso serve di sicuro, se i fili lenti non si correggono: 229,9 è sotto i 250 della shell |
| Coda degli invii nelle LUT (K1) | **E2**, stessi file. Per 324 core è obbligatoria |
| Programma host per la v4 (H1) | **E2**. La scelta della strada non lo ferma più |
| `XRCV`, formato v4 e prove sul circuito (A3) | **il thread del compilatore**: la scelta c'è, manca la chiusura dei lotti (A2) |
| lr10 nella forma finale (L1) | A3 |
| Traduzione di `core-v4`, `core-v4-shell` | **il thread del compilatore**, quello della preparazione dello scambio e adesso E2: li leggono |
| Traduzione di `corsia-v4` | la scelta di Mirco sulla corsia |
| Resto del circuito piccolo (QK) | E3 |
| Misura di Verilator su lr10 (V1) | **solo il sì di Mirco:** la sintesi è spenta, quindi l'altro ostacolo è tolto. Costa circa 19 € (STIMATO) |
| Sintesi alla taglia di lr10 (L2) | L1, E3, K1, V1 e **la scelta di Mirco sulla corsia**: decisa dopo, la sintesi si rifà (9-20 €, P4 r. 129 e 534). La lancia Mirco |

## Domanda 2: che cosa dicono 229,9 MHz per il 5,5× su lr10
**È un buon numero.** Il minimo chiesto dal piano era 140 MHz, per il 3×. La tabella di marcia chiedeva circa 177 MHz per il 5,5×; con il programma di lr10 che ha anche la memoria, lo stesso conto oggi dà 198.

**Prima una correzione ai numeri di partenza:** i 2.862 cicli sono di lr10 con **324** core per FPGA, non con 256-266, e con un tentativo solo. Con 64 core lr10 non entra proprio: solo per tenere il programma ne servono almeno 124 per FPGA. Con 266 core c'è solo la misura del compilatore vecchio, 3.074-3.164 cicli, senza memoria. Per 266 e 256 qui si allunga il programma di 1,21 e 1,26 volte (STIMATO, con la peggiore delle due divisioni misurate; con l'altra a 266 sarebbe 1,18). In più tutti i programmi si allungano del 2,4 % per le istruzioni che leggono i dati ricevuti (`XRCV`), che il compilatore non scrive ancora.

Lo scambio usato è quello simulato per lr10: 663 cicli con i tempi misurati su **una** FPGA, 1.226 con quelli **stimati** per otto. Su otto FPGA vere non è mai stato misurato.

Quante volte Verilator a 229,9 MHz, e quanto clock serve per 5,5× (STIMATO, `lab/rtl-fpga/lavori-lanciabili/synthesis_speed.txt`):

| Programma | Scambio | 324 core | 266 core | 256 core |
| --- | --- | --- | --- | --- |
| manda i dati presto | tempi di una FPGA | 8,4× (150 MHz) | 6,9× (182) | 6,7× (190) |
| manda i dati presto | stimato per otto | **6,7× (190)** | **5,5× (230)** | **5,3× (239)** |
| manda i dati alla fine | tempi di una FPGA | 5,9× (215) | 5,1× (247) | 5,0× (253) |
| manda i dati alla fine | stimato per otto | 5,2× (244) | 4,6× (275) | 4,5× (282) |

Se il programma si allunga del 7 % invece del 2,4 % (il caso peggiore del piano), la seconda riga diventa 6,4× (198), 5,3× (240) e 5,1× (250).

- **La riga che conta è la seconda.** "Mandare presto" lo sta facendo il thread del compilatore: è scritto, non ancora rivisto, e provato su lr10 senza memoria. Qui è riportato al programma con la memoria in proporzione (STIMATO).
- **A 324 core c'è margine:** il clock può scendere da 229,9 a 190 MHz, cioè del 18 % (14 % nel caso peggiore), e il 5,5× resta. **A 266 siamo esattamente sul 5,5, a 256 manca il 4 %:** vicinissimo, ma senza riserva.
- **Quindi il numero di core conta quanto il clock.** Per il 5,5× la taglia giusta è 324, non 256-266. Le altre strade per guadagnare margine sono già nel piano: più tentativi del compilatore (senza memoria 6 tentativi hanno dato 2.556 cicli) e la corsia, un core speciale che vale 1,10-1,13 volte (STIMATO).
- **Resta fuori** il Verilator vero: se su una macchina di oggi facesse 12 kHz invece di 9,27, ogni numero della tabella scende di un quarto.

### Che cosa cambia da 64 a 256-324 core
Le Block RAM sono il primo muro. Con il circuito com'è ne servono 12,5 per core: **128 core e la FPGA è piena**, 127 con il modulo dello scambio.

| Circuito, con lo scambio | 256 core | 266 core | 324 core | Al massimo |
| --- | --- | --- | --- | --- |
| com'è oggi: Block RAM | 198 % | 205 % | 249 % | 127 core |
| dopo E2, memorie nelle URAM | 81 % | 84 % | **102 %, non ci sta** | 318 |
| dopo E2 e K1, coda nelle LUT | 73 % | 76 % | **92 %** | 354 |
| URAM dopo E2 | 65 % | 67 % | 82 % | |
| LUT | 51 % | 53 % | 64 % | |

(STIMATO dalle risorse vere di un core; le LUT crescono in proporzione ai core, che è un conto alto. "Al massimo" è il conto pieno, non quello che Vivado riesce a collegare. Vale con 32 KiB di dati per core; i pochi core con 64 KiB usano una URAM in più e sono di K1.)

- **La buona notizia:** le LUT bastano. Un core v4 ne usa 1.560 in Vivado; Yosys ne stimava 1.763.
- **Il rischio:** un circuito 4-5 volte più grande di solito va più piano, perché i fili sono più lunghi e passano fra le tre parti del chip. Quanto, non si può calcolare: lo dice solo la sintesi alla taglia di lr10 (L2). Il numero da battere lì è 190-198 MHz a 324 core, da rifare con il compilatore finito.

## Testo di incarico pronto
> Prepara, senza spendere, il lavoro E2 di `lab/rtl-fpga/tabella-di-marcia/works.csv`: (1) lo scambio fra FPGA collegato alla CL con il core v4, al posto dell'anello di prova, con un bit di comando per il `rst` dei soli core; (2) programma e dati di ogni core v4 nelle URAM. Prima il pezzo 1, poi il 2. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-sintesi.md`, che contiene ingressi, trappole e prove di chiusura; poi `docs/rtl-fpga/exchange-shell/RISULTATI.md` §4, `docs/rtl-fpga/core-v4/PROGETTO-core-v4.md` e `lab/rtl-fpga/core-v4-shell/LEGGIMI.md`. Leggi al commit 48655716, senza cambiarli, `lab/rtl-fpga/core-v4/`, `lab/rtl-fpga/core-v4-shell/`, `lab/rtl-fpga/exchange-shell/`, `lab/rtl-fpga/scambio-pcim/`, `lab/rtl-fpga/fase3/`, `lab/rtl-fpga/n4-memoria/` e `lab/rtl-fpga/isa-v4/`: li usano altri thread. I file del core da cambiare si copiano nella tua cartella. Scrivi solo in `lab/rtl-fpga/cl-v4-exchange/` e `docs/rtl-fpga/cl-v4-exchange/`, più il file nuovo `.github/workflows/cl-v4-exchange.yml` se usi GitHub Actions. Lì vale la regola 4 di Mirco del 24/12 (istruzioni del progetto), che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log, al massimo 6 macchine insieme, perché le 20 sono di tutti; nel checkout serve `fetch-depth: 0` e il workflow parte da un push che cambia un file della tua cartella. Le trappole del pezzo 2 sono nel documento: prima si prova la lettura da 1 ciclo. Prima di cominciarlo guarda se in `docs/rtl-fpga/lavori-lanciabili/SINTESI-V4-24-12.md` c'è la lettura ufficiale della sintesi: se dice strada B, il pezzo 2 non si fa e lo scrivi; se manca ancora, vai avanti. Il clock più lento (E3), la coda degli `XSEND` nelle LUT e la maschera delle memorie (K1) e il programma host (H1) non sono in questo lavoro. Primo comando: `bash lab/rtl-fpga/installa.sh`; i file di AWS per il top si prendono, fuori dal repository, con `lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh`; per i 271 programmi serve anche `sdk/userspace` di aws-fpga al commit c0671419, con `AWS_FPGA` che lo indica (i comandi sono in `.github/workflows/exchange-shell.yml`). Yosys si installa a parte: `yowasp-yosys==0.72.0.0.post1310` in `/home/claude/strumenti/venv-yosys`. I programmi di prova delle cartelle degli altri si lanciano da una copia fuori dal repository, perché `run_tests.py`, `all_tests.py` e `stima_yosys.py` riscrivono i loro risultati: prima di ogni commit `git status` deve mostrare solo le tue cartelle. File scaricati e programmi compilati restano fuori dal repository, che è pubblico. Piano corto rivisto prima del codice. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessun server acceso, nessuna sintesi lanciata. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

## Revisione
Skill gstack: `plan-eng-review` (`gstack/12-plan-eng-review-sintesi.md`). Revisore esterno nuovo, solo file e domanda (`gstack/13-revisore-esterno-sintesi.md`).

| Giro | Critici / alti / medi / bassi | Esito |
| --- | --- | --- |
| 1 | 0 / 0 / 6 / 5 | pulito; corretti tutti |
| 2 | 0 / 0 / 5 / 2 | pulito; corretti tutti |

Due giri di fila senza critici né alti. Le ultime correzioni, tutte sulle prove e sull'incarico di E2, non le ha rilette nessuno: il lavoro comincia con un piano rivisto, che le ricontrolla.
