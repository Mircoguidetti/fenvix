# Che cosa può partire dopo la traduzione dello scambio (24/12/2026, 12:40 in Italia)

**Sì, un lavoro gratis può partire adesso: preparare la prova dello scambio su una sola FPGA vera.** Quasi tutto il resto aspetta la sintesi, cioè la prova che dice a che velocità va il nostro circuito.

Parole usate: **core v4** è il nostro circuito nuovo; **strada B** è il circuito di prima, corretto, se la v4 è troppo lenta; **AFI** è l'immagine che si carica sulla FPGA; **QK** è la preparazione della prova su una FPGA, **Q2** la prova vera di circa 20 ore.

Aggiorna `LAVORI-24-12.md` solo per quello che cambia con questa chiusura. Ramo `claude/agenti` al commit 81d57f47. W = `lab/rtl-fpga/tabella-di-marcia/works.csv`, QA = `tabella-di-marcia/QUOTA-AWS.md`, P4 = `PIANO-v4.md`. Codice in `lab/rtl-fpga/`, documenti in `docs/rtl-fpga/`.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** consegna dello scambio; che cosa in W, P4 e QA nomina lo scambio; chi legge `scambio-pcim/` e `exchange-shell/` (grep: nessun lavoro in corso); che la cartella nuova non esiste e non fa partire GitHub Actions; che nel repository non c'è un comando che crea un'AFI (`create-fpga-image`).
- **NON verificato:** la durata del lavoro nuovo (QK intero è stimato 3 giorni, 5 con un intoppo; questa parte da sola non è stimata); se la sintesi parte oggi; che cosa fanno i thread in corso sulle loro macchine, oltre a quello che scrivono nelle liste.

## PUÒ PARTIRE: preparare la prova dello scambio su una FPGA vera (parte gratis di QK)
- **Obiettivo:** quando il circuito piccolo sarà pronto, avere già tre dei pezzi che gli stanno intorno (manca il caricatore):
  1. **comandi per l'immagine FPGA (AFI):** salvano il file della sintesi su un deposito S3 prima che la macchina si spenga, creano l'immagine, aspettano che sia pronta e cancellano il deposito e l'eventuale ruolo IAM. La sintesi di prova di questi giorni quel file non lo salva: da lì l'immagine non si può fare;
  2. **freni di spesa per una corsa di circa 20 ore:** quelli della corsa su FPGA si fermano a 120 minuti (`fase3a/aws/tetto.sh` r. 3); quelli della sintesi arrivano a 1.100, cioè 18,3 ore (`core-v4-shell/aws/tetto.sh` r. 4). Si riusa il meccanismo, con un tetto nuovo fra 1.200 e 1.440 minuti: oltre 24 ore il freno esterno di AWS non arriva;
  3. **altre FPGA finte:** un programma sul computer che fa la parte delle altre 1-7 FPGA. Manda e riceve i messaggi come farebbero loro, così una FPGA vera sola crede di essere in una macchina da 8.
- **Che cosa è cambiato:** i nomi e le funzioni dello scambio adesso sono fermi e in inglese. Prima della chiusura questo codice nasceva su nomi che stavano cambiando.
- **Perché non aspetta la sintesi:** il formato dei messaggi è lo stesso per il core v4 e per la strada B (`scambio-pcim/SCAMBIO.md` r. 5 e §6). In W QK aspetta E3 (r. 20), ma E3 serve al circuito, non a questi tre pezzi. **Lo anticipo: deciso da Claude, da rivedere.** Con la strada B si rifanno solo la registrazione e la prova 2; il resto vale.
- **Legge, a un commit fissato (81d57f47), senza cambiarli:** `scambio-pcim/`, `exchange-shell/`, `fase3a/aws/`, `core-v4-shell/aws/`, `fase3/`, `core-v4/`, `isa-v4/` (anche nei documenti), `n4-memoria/`, `fase2/motore/`. Serve anche il codice pubblico di AWS, fuori dal repository: i file del circuito li scarica `fase3/f2/prendi_aws_cl.sh`; l'SDK (`sdk/userspace`, commit c0671419) si prende con i comandi `git` di `.github/workflows/exchange-shell.yml`.
- **Scrive solo in:** `lab/rtl-fpga/f2-exchange-prep/` e `docs/rtl-fpga/f2-exchange-prep/`, cartelle nuove.
- **Prove che lo chiudono:**
  1. in Verilator, un modulo dello scambio vero e da 1 a 7 FPGA finte: ogni lotto e ogni credito arriva una volta sola, giusto e in ordine, passando anche da `exchange_shell`;
  2. il traffico registrato da una corsa con tutte le FPGA simulate (`scambio-pcim/bench/real_cores.*`) si ripete con una sola FPGA simulata e le altre finte: la FPGA dà gli stessi valori a ogni ciclo del chip simulato (non a ogni colpo di clock, che cambia con i ritardi). La stessa registrazione si ripete almeno 100 volte di fila, con un numero di `corsa` nuovo e senza spegnere lo scambio; si scrive quanti cicli copre e quanta memoria usa;
  3. la stessa piattaforma con l'SDK finto (`exchange-shell/tests/fake_sdk.*`), 1 FPGA elencata e 1-7 finte: accende, scambia, spegne;
  4. guasti messi apposta, tutti visti: CRC sbagliato, sessione vecchia, credito perso, FPGA finta lenta, spegnimento a metà;
  5. comandi e freni provati con AWS finto, con l'elenco di tutto quello che creano e come si cancella; costo rifatto in due modi, atteso circa 45 €, sotto il tetto di 68 € di QA;
  6. gstack e revisore esterno puliti.
- **Che cosa non si prova qui:** la memoria a pagine grandi vera della piattaforma nuova, perché l'SDK finto la finge. Il lavoro lascia pronta la prova, copiata da `exchange-shell/tests/huge_pages.sh`. Per lanciarla su GitHub (gratis) serve un file fuori dalle due cartelle: prima si chiede al coordinatore.
- **Trappole:**
  - `xs_open` accetta solo FPGA vere e prepara la memoria solo per loro (`exchange-shell/host/exchange_platform.c` r. 128 e 189-195). Serve una piattaforma nostra, nella cartella nuova, che dia anche alle finte memoria a pagine grandi, indirizzi fisici e registri, e scelga che numero ha la FPGA vera. `fnxs_host.h` non si cambia.
  - Le funzioni di traffico di `fnxs_host.h` firmano sempre come host (r. 173 e 183): per le FPGA finte invio e ricezione si scrivono nuovi, seguendo `scambio-pcim/SCAMBIO.md` §2-4.
  - Le FPGA finte non calcolano il chip: ripetono traffico registrato. Quello di 20 ore non si registra intero (STIMATO: da centinaia di GB in su): si registra una corsa corta e si ripete, riportando ogni volta i core allo stesso stato. Farle calcolare vuole il modello del core scelto, quindi la sintesi.
  - La sintesi di oggi usa `--no-encrypt`: `fase3/P10-kit-sintesi-piano.md` r. 94 dice che l'AFI vuole la cifratura, ma il revisore non ha trovato quest'obbligo nei file di AWS. Il lavoro lo chiarisce e scrive la fonte.
  - L'AFI si cancella con un comando a parte, dopo Q2. Il ruolo IAM chiede un sì di Mirco a parte (`fase3/P10-kit-sintesi-piano.md` r. 279).
- **Resta fuori, aspetta E3:** il circuito piccolo e il caricatore ridotto. **Resta fuori, è già del lavoro 4 di `LAVORI-24-12.md`:** la corsa breve Q1. I comandi AFI passano da quel lavoro a questo; `LAVORI-24-12.md` è corretto insieme a questo documento.
- **Fretta:** poca. QK è previsto finito il 04/01 e Q2 l'08/01 (STIMATI). Se Mirco dice no alle 20 ore, comandi AFI e freni servono comunque nella tappa 5; le FPGA finte restano senza un uso previsto. Per questo sono l'ultimo pezzo.

## ASPETTANO ANCORA
| Lavoro | Che cosa aspetta |
| --- | --- |
| Scambio collegato al circuito, memorie nelle URAM (E2) | il risultato della sintesi: dice se si fa il core v4 o la strada B. Lo scambio era l'altra attesa, ed è tolta (W r. 8; P4 r. 481-484) |
| Clock più lento (E3) | E2: stessi file |
| Coda degli invii nelle LUT (K1) | il risultato della sintesi (serve solo alla v4) ed E2 |
| Programma host per la v4 (H1) | E2 e il risultato: con la strada B circa 5,5 g su 9,5 si buttano (`runtime-host/DOPO-parte-v4.md`) |
| Circuito piccolo e caricatore ridotto (resto di QK) | E3 |
| Circa 20 ore su una FPGA (Q2) | QK, la misura di Verilator e il sì di Mirco alla spesa |
| Scambio misurato su 8 FPGA (X1) | le 192 vCPU di AWS |
| Traduzione della corsia (`corsia-calendario`, `corsia-lr10`) | file liberi, ma **non conviene:** `lane-compiler` si riapre dopo la seconda parte del compilatore e le sue prove si rifarebbero due volte. E la corsia la decide ancora Mirco |
| Traduzione di `corsia-v4`, `core-v4`, `core-v4-shell` | il risultato della sintesi, che li cambia; `core-v4` lo legge anche il compilatore |
| Traduzione di `fase1`, `fase2`, `fase3`, `fase3a`, `o8-memorie`, `lr10-fnxir` | li leggono i lavori in corso |

Gli altri lavori non dipendono dallo scambio: vale `LAVORI-24-12.md`, ma lì tre lavori lanciabili sono già partiti. La corsa breve Q1 aspetta sempre la risposta di Mirco sulle 32 vCPU; il thread della tabella di marcia, che l'ha presa, adesso prepara i 25 chip.

**Se la sintesi parte oggi,** il risultato può arrivare domani invece del 26/12. Allora si rifà questo controllo: E2 è il primo a sbloccarsi.

## Testo di incarico pronto
> Prepara, senza spendere, quello che serve per provare lo scambio fra FPGA su una sola FPGA vera (parte di QK, `docs/rtl-fpga/tabella-di-marcia/QUOTA-AWS.md`). Tre pezzi, in quest'ordine: (1) i comandi che salvano su S3 il file di una sintesi prima che la macchina si spenga, creano la nostra immagine FPGA (AFI), aspettano, e cancellano deposito e ruolo IAM; l'AFI si cancella con un comando a parte; (2) i freni di spesa per una corsa di circa 20 ore; (3) un programma in C o C++ che fa la parte delle altre 1-7 FPGA e segue il contratto `docs/rtl-fpga/scambio-pcim/SCAMBIO.md`, con una piattaforma sua, perché `xs_open` accetta solo FPGA vere. Repository Mircoguidetti/fenvix: passa subito al ramo `claude/agenti` (quello di partenza è vecchio) e leggi `CLAUDE.md` e `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-scambio.md`, che contiene ingressi, trappole e prove di chiusura. Leggi al commit 81d57f47, senza cambiarli, `lab/rtl-fpga/scambio-pcim/`, `lab/rtl-fpga/exchange-shell/`, `lab/rtl-fpga/fase3a/aws/`, `lab/rtl-fpga/core-v4-shell/aws/`, `lab/rtl-fpga/fase3/`, `lab/rtl-fpga/core-v4/`, `lab/rtl-fpga/isa-v4/`, `docs/rtl-fpga/isa-v4/`, `lab/rtl-fpga/n4-memoria/` e `lab/rtl-fpga/fase2/motore/`. Scrivi solo in `lab/rtl-fpga/f2-exchange-prep/` e `docs/rtl-fpga/f2-exchange-prep/`. Il circuito piccolo, il caricatore e la corsa breve Q1 non sono in questo lavoro. Primo comando: `bash lab/rtl-fpga/installa.sh`; il codice di AWS si prende, fuori dal repository, con `lab/rtl-fpga/fase3/f2/prendi_aws_cl.sh` e, per l'SDK, con i comandi `git` di `.github/workflows/exchange-shell.yml`. File scaricati e programmi compilati restano fuori dal repository, che è pubblico. Piano corto rivisto prima del codice. Codice e commit in inglese, documenti per Mirco in italiano semplice. Niente spese, niente cancellazioni, nessun server acceso, nessun deposito creato: solo AWS finto. Nessuna misura già fatta da rifare, nessun messaggio agli altri thread. gstack e revisore esterno a ogni passo, fino a zero critici e alti. `git pull` prima del push, mai `--force`; se c'è un conflitto fuori dalle tue cartelle, fermati.

## Revisione
Skill gstack: `plan-eng-review` (`gstack/06-plan-eng-review-scambio.md`). Revisore esterno nuovo, solo file e domanda (`gstack/07-revisore-esterno-scambio.md`).

| Giro | Critici / alti / medi / bassi | Esito |
| --- | --- | --- |
| 1 | 0 / 0 / 5 / 4 | pulito; corretti tutti |
| 2 | 0 / 0 / 3 / 6 | pulito; corretti tutti |

Due giri di fila puliti, solo con dettagli: le ultime correzioni non hanno rifatto un giro uguale. Percorsi e regole del testo li ha controllati `lab/rtl-fpga/lavori-lanciabili/check_paths.py`.
