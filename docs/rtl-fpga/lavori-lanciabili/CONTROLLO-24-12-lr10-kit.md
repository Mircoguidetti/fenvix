# Che cosa può partire dopo il programma su lr10 e il kit di Verilator (24/12/2026, 14:19 in Italia)

**Sì, un lavoro gratis può partire adesso: far lavorare tutti i 97 core di lr10 dentro il motore.** Le due chiusure da sole non sbloccano altro: il resto aspetta la sintesi di stasera, il compilatore o un sì di Mirco.

Parole usate: **lr10** è il chip grande del 5,5×, 97 processori uguali ("core"); **kit** è quello che misura Verilator su un server a pagamento; **modello** è il motore imitato da un programma, non una FPGA.

Aggiorna `LAVORI-24-12.md` e `CONTROLLO-24-12-scambio.md` solo per quello che cambia. Ramo `claude/agenti` al commit 76886b1e. **P** = `lab/rtl-fpga/lr10-program/` e il suo `RISULTATI.md`, sul ramo `claude/project-thread-5sm01h`, commit 2ea5d561 (non ancora su `claude/agenti`). W = `lab/rtl-fpga/tabella-di-marcia/works.csv`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** le due consegne e i loro script; stato dei lavori in corso, letto dalle loro liste alle 14:10 senza scrivere a nessuno; le cartelle nuove non esistono e non fanno partire GitHub Actions; il programma `traffic.S` si traduce qui per 97 core (548 byte); la sua prima versione ha già finito su lr10 in Verilator con il banco UVM, su GitHub Actions: 97 core, 1 giro (oggi se ne chiedono almeno 2), fine ai cicli 111.318-111.737, 0 errori (corsa 51575572273).
- **NON verificato:** la durata del lavoro nuovo; quanti cicli servono con la memoria da 64 KiB; quanti registri si muoveranno; se la velocità di Verilator cambia davvero quando lavorano tutti i core: è una delle domande del lavoro, e gratis si vede solo fino a 4 thread, mentre la misura a pagamento va da 8 a 64.

## PUÒ PARTIRE: tutti i 97 core al lavoro dentro il motore
- **Perché serve adesso:**
  1. la prima condizione per vendere è "zero differenze non segnalate". Oggi su lr10 lavora un core su 97, il 71% dei registri non cambia mai e, sul chip piccolo, di 12 istruzioni cambiate apposta se ne vede 1 (P §1 e §3). Un errore del compilatore nelle parti ferme non si vedrebbe;
  2. la prova da stati a caso, che muove quelle parti, c'è solo su un lr10 quasi uguale, non su questo programma compilato (P, "NON verificato");
  3. il kit misurerà Verilator con un core su 97 al lavoro e scrive che la velocità "dovrebbe dipendere poco" da questo, senza prova (`verilator-lr10/PIANO.md` §1). Il motore invece fa gli stessi passi a ogni ciclo, lavorino o no i core. Se Verilator cambia, il 5,5× va detto con il suo programma. Si controlla gratis.
- **Perché non aspetta:** il programma entra dalla porta di carico, quindi il chip compilato resta quello di P. Il compilatore si legge fermo ad a5e90ee0, come in P. Quando il compilatore v4 è finito si rifà la compilazione, e queste prove servono così come sono alla forma finale (L1).
- **Non è un doppione:** il banco UVM fa lavorare i 97 core, ma in Verilator, non nel motore. Il Rocket a 64 core dei 25 chip è un altro chip.
- **Due eccezioni alla regola di `LAVORI-24-12.md`, dichiarate:** non è nella tabella di marcia (è un'aggiunta a M1), e P non è ancora sul ramo `claude/agenti` (si legge a un commit fissato, già pubblicato). **Che cosa può partire lo dice questa sessione gstack per la regola 3 di Mirco del 24/12** ("se qualcosa può girare si fa girare"); il lancio lo fa il coordinatore. `CLAUDE.md` (Autorizzazione, punto 5) chiederebbe un sì di Mirco per un lavoro fuori dal piano: qui si segue la regola 3, che è più nuova, e lo si dice a Mirco nella risposta. La scelta è di Claude, da rivedere.
- **Legge, a un commit fissato, senza cambiarli:** P a 2ea5d561; `uvm-reference-bench/` a 258de858 (`sw/`, e `uvm/traffic_model.svh`, che calcola i risultati attesi ma con 30 e 15 blocchi: qui sono 14 e 7); `n4-memoria/a4/SimRAMLoadHex.sv`; `verilator-lr10/` a 76886b1e; `compilatore-v4/` ad a5e90ee0; il chip pubblico di Parendi a 46cb8a77.
- **Scrive solo in:** `lab/rtl-fpga/lr10-all-cores/` e `docs/rtl-fpga/lr10-all-cores/`, cartelle nuove.
- **Prove che lo chiudono, in quest'ordine:**
  1. **programma:** in Verilator, sul 3x3 (6 core) e su lr10, tutti i core lavorano e il risultato è quello calcolato a parte, senza il chip; almeno 2 giri, qui e nelle prove 3 e 4, perché un dato privato si rilegge solo dal secondo giro; si scrive quanti registri e memorie si muovono;
  2. **velocità di Verilator:** stesso eseguibile, stessa macchina, `mt-mm_32` e il programma nuovo alternati, almeno 3 coppie con 1, 2 e 4 thread, senza altri lavori accesi e con un solo modo di mettere i thread. Si scrive il rapporto di ogni coppia. Se cambia più del 10% **e** più dello scarto fra corse uguali, lo si dice subito al coordinatore, perché riguarda la misura a pagamento;
  3. **3x3 nel modello:** uscite uguali a Verilator a ogni ciclo e stato finale uguale, per nome;
  4. **lr10 intero nel modello:** dal reset a "test finito", 0 differenze sui 40 segnali a ogni ciclo, e memoria finale uguale;
  5. **stati a caso su lr10 compilato con memoria e risponditore** (`esegui_grande.py`, con `--ogni 10`): almeno 60 cicli, uguale a ogni ciclo; si scrive quanti registri e memorie si muovono;
  6. **guasti:** sul 3x3 le stesse 12 istruzioni di P, poi almeno 100 a caso, con `mt-mm_2` e con il programma nuovo; si scrive quante se ne vedono con ognuno. Quelle non viste si riprovano con gli stati a caso, e si scrive quante restano;
  7. gstack e revisore esterno puliti.
- **Trappole:**
  - `traffic.S` usa 128 KiB: i blocchi privati arrivano all'etichetta 31 (31 × 4 KiB). Qui la memoria è di 64 KiB e gli indirizzi più alti ricadono sui più bassi: cancellerebbero il programma. Vanno usate solo le etichette da 2 a 15. Bastano: anche i core che usano lo stesso gruppo (set) di indirizzi hanno 7 blocchi a testa, e nella cache di ogni core un gruppo ne tiene 4.
  - Con 64 KiB tutto sta nella cache comune (L2) e il bus di memoria quasi tace (MISURATO sul 3x3, `uvm-reference-bench/PIANO.md` §2). Quel bus lo prova `mt-mm_32`; qui si provano core e rete.
  - `traffic.S` manda i risultati dei core su indirizzi mmio che qui non sono previsti: `lr10-program/compare.py` si ferma alla prima "scrittura non prevista", e il chip pubblicato da lì in poi stampa una riga a ogni ciclo, che falsa anche la velocità. Consiglio: ogni core scrive il risultato in memoria, il core 0 li controlla tutti e scrive 1 solo se sono giusti. Così un errore in un core qualunque arriva alle uscite.
  - L'1 finale va scritto con `sd`, non con `sw` come in `traffic.S`: con `sw` il chip raddoppia il valore sui 64 bit del bus e `lr10-program/compare.py`, che vuole 1, si ferma anche su un chip giusto.
  - `esegui_grande.py` non accetta programmi con letture anticipate. Quello di lr10 in P non ne ha (172.243 registri, quelli del chip meno quelli tolti); il 3x3 ne ha 132, e lì si usa il chip riscritto, come nella P3 di `compilatore-v4/RISULTATI-compilatore-v4.md`.
  - Il programma compilato di P non è salvato: si rifà in circa 2 ore, con 10,4 GB al massimo (P §4), e si confrontano le impronte prima di usarlo.
  - `lr10-program/faults.py` cambia solo il programma scritto come testo (`.fnxm`); `esegui_grande.py` legge gli altri due file (`.fnxp.json` e `.bin`) e ne controlla l'impronta. Per provare lo stesso guasto con gli stati a caso serve un pezzo nuovo. Inoltre `faults.py` si ferma a 20.000 cicli se non si passa `--cycles`.
  - Sono legati a `mt-mm` anche `lr10-program/check_3x3.sh`, `lr10-program/check_lr10.sh`, `lr10-program/check_memory.py` e `lr10-program/count_cycles.sh`, e `verilator-lr10/bench.sh` accetta un programma solo. Non si cambiano: si copia quello che serve nella cartella nuova.
- **Dove gira:** GitHub Actions se finisce prima, dividendo i guasti e i due chip su più macchine (gratis, 20 insieme per tutti i lavori). Lo script per lanciarle sta in `.github/workflows/`, fuori dalle due cartelle: file nuovo `lr10-all-cores.yml`, che parte solo quando cambia `lab/rtl-fpga/lr10-all-cores/ci-trigger.txt`, come fa il banco UVM (che parte anche quando cambia lui stesso). Le macchine scaricano tutta la storia (`fetch-depth: 0`), se no mancano i commit fissati. **Mai passare chip, programmi compilati o tracce da una macchina all'altra o pubblicarli:** il repository è pubblico, quindi ognuna se li ricostruisce. A mano non si può: il file dovrebbe stare sul ramo di partenza del repository.
- **Tempi:** 1 giro fa circa 110.000 cicli nella corsa UVM, che ha una memoria diversa; a 31-146 cicli al secondo sono da 13 minuti a 1 ora di modello. Con 2 o 3 giri si moltiplica circa per 2 o 3 (STIMATO, da misurare). Il lavoro intero non è stimato.
- **Fretta:** media. Le prove 1 e 2 vengono per prime perché servono a leggere bene la misura a pagamento, **che però non le aspetta:** se Mirco dice sì, la misura parte con `mt-mm_32` come previsto.

## ASPETTANO ANCORA
| Lavoro | Che cosa aspetta |
| --- | --- |
| Misura di Verilator su lr10 (V1) | il sì di Mirco alla spesa (scheda già aperta) e la sintesi spenta. Programma e cicli sono confermati (commit 76886b1e) |
| lr10 nella forma finale (L1) | la seconda parte del compilatore, che aspetta la prima e il risultato della sintesi. L'altra attesa, il programma su lr10, è tolta |
| Circa 20 ore su una FPGA (Q2) | il circuito piccolo, la misura V1 e il sì di Mirco |
| Scambio nel circuito, clock lento, coda degli invii, programma host, circuito piccolo (E2, E3, K1, H1, resto di QK) | il risultato della sintesi, atteso stasera |
| Il codice del programma su lr10 sul ramo `claude/agenti` | il permesso di Mirco, già chiesto. Non ci sono conflitti (provato). Il lavoro nuovo non lo aspetta |

Per il resto valgono i due controlli di prima. **Quando arriva il risultato della sintesi si rifà questo controllo:** il primo a sbloccarsi è E2.

## Testo di incarico pronto
> Prepara, senza spendere, la prova di lr10 con tutti i 97 core al lavoro dentro il modello del motore, uguale a Verilator a ogni ciclo, e misura gratis se la velocità di Verilator cambia quando lavorano tutti i core. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-lr10-kit.md`, che contiene ingressi, trappole e prove di chiusura nell'ordine da seguire. Leggi senza cambiarli: `lab/rtl-fpga/lr10-program/` e `docs/rtl-fpga/lr10-program/` al commit 2ea5d561 del ramo `claude/project-thread-5sm01h` (parti dal suo `README.md`), `lab/rtl-fpga/uvm-reference-bench/` al commit 258de858, `lab/rtl-fpga/verilator-lr10/` al commit 76886b1e, `lab/rtl-fpga/compilatore-v4/` al commit a5e90ee0. Scrivi solo in `lab/rtl-fpga/lr10-all-cores/` e `docs/rtl-fpga/lr10-all-cores/`, più il file nuovo `.github/workflows/lr10-all-cores.yml` se usi GitHub Actions. Lì vale la regola 4 di Mirco del 24/12, che prevale su quello che `CLAUDE.md` dice di GitHub Actions: se fa finire prima una prova si usa, e per le macchine standard gratuite non serve un altro sì; mai macchine a pagamento, mai chiavi o dati privati nei log. Al massimo 6 macchine insieme, perché le 20 sono di tutti. Primo comando: `bash lab/rtl-fpga/installa.sh`. File scaricati, chip convertiti, programmi compilati e tracce restano fuori dal repository, che è pubblico, e fuori dai file pubblicati da GitHub Actions: solo script, log e impronte. Il lavoro è stato indicato da una sessione gstack per la regola 3 di Mirco del 24/12 (se qualcosa può girare, si fa girare). Piano corto rivisto prima del codice. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessun server a pagamento. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread: se la velocità di Verilator cambia più della soglia della prova 2 dillo al coordinatore. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

## Revisione
Skill gstack: `plan-eng-review` (`gstack/08-plan-eng-review-lr10-kit.md`). Revisore esterno nuovo, solo file e domanda (`gstack/09-revisore-esterno-lr10-kit.md`).

| Giro | Critici / alti / medi / bassi | Esito |
| --- | --- | --- |
| 1 | 0 / 0 / 5 / 5 | pulito; corretti tutti |
| 2 | 0 / 0 / 2 / 7 | pulito; corretti tutti |

Due giri di fila puliti, solo con dettagli: le ultime correzioni non hanno rifatto un giro uguale. Percorsi e regole del testo li ha controllati `lab/rtl-fpga/lavori-lanciabili/check_paths.py`; quelli di `lr10-program/`, che non sono ancora sul ramo, si controllano nel commit 2ea5d561.
