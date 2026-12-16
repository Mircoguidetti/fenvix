# Piano delle pagine del sito Fenvix (16/12/2026)

Richiesta di Mirco (16/12, 17:17): navbar con solo **Product** (menu che si apre), **Security** e **Docs**. Ogni voce
porta a una pagina vera, con lo stesso mood e la stessa qualità della Home, e con **disegni e animazioni nuovi**:
niente riuso dei disegni della Home. La dashboard tolta dalla Home va in una pagina dove ha senso, **dritta**, senza
inclinazione. Questo è solo il piano: nessuna pagina si costruisce prima del sì di Mirco.

**Cosa vendiamo e a chi:** simulazione RTL ciclo per ciclo su FPGA AWS F2, dentro la CI e dentro il conto AWS del
cliente; per ingegneri di verifica e design di startup di chip (RISC-V, AI) che oggi usano Verilator.

## Regole uguali per tutte le pagine

- Stessa base della Home: font Archivo, sfondi solo bianco `#fff` e scuro `#0F1A1F`, accento blu `#1D4ED8`, icone
  Lucide, animazioni GSAP, logo FENVIX, navbar e footer della Home.
- Ogni pagina ha **un disegno principale nuovo**, animato, fatto per quella pagina (elencato sotto). I disegni della
  Home (forma d'onda, gara, pipeline a 4 icone, tabella bit-exact, vista debug, pacchetti nel conto AWS, chip a strati)
  **non** si ripetono.
- Niente fasi, fonti, etichette, sezioni 01/02/03, moduli o raccolta email (regole già date da Mirco).
- Si promettono solo funzioni previste dal prodotto (`HANDOFF.md`, `COME-VENDERE.md`): niente funzioni inventate.
- Ogni pagina: prova su 1440, 720, 390 e 360 px, movimento ridotto, zero errori; poi gstack design-review e revisore
  esterno finché è pulita; poi push su main di fenvix-landing.
- Gli indirizzi nuovi sostituiscono i redirect alla Home in `vercel.json` man mano che le pagine nascono.

## Menu Product (mega-menu)

Due colonne. A sinistra le funzioni, a destra un riquadro scuro con una mini-animazione nuova (un piccolo chip che si
accende cella per cella) e il link alla pagina più importante.

| Voce | Riga sotto il titolo | Pagina |
|---|---|---|
| Speed | About 4x faster than multithreaded Verilator | `/product/speed/` |
| How it works | From your RTL to cycles on FPGAs | `/product/how-it-works/` |
| CI integration | One step in the pipeline you already run | `/product/ci/` |
| Debug | Waveforms saved around every failure | `/product/debug/` |
| Pricing | Hourly, billed through AWS Marketplace | `/pricing/` |

Security e Docs restano voci dirette nella navbar.

## Le pagine

### 1. Speed (`/product/speed/`)
- **Messaggio:** i test lunghi su SoC grandi diventano corti; più il design è grande, più conviene.
- **Disegno nuovo:** "scala del design": un cursore che fa crescere il SoC da 1 a 64 core. Il chip disegnato si
  riempie di core e due contatori di tempo (CPU e Fenvix) si allontanano. Illustrativo, senza numeri misurati nuovi.
- **Sezioni:** dove serve (boot di Linux, workload reali, regressioni notturne), perché la CPU smette di scalare,
  stesso risultato di Verilator, domande frequenti.

### 2. How it works (`/product/how-it-works/`)
- **Messaggio:** il design diventa un programma per un motore fisso nelle FPGA, quindi niente sintesi a ogni modifica.
- **Disegno nuovo:** "dal grafo al calendario": il design come grafo di nodi che si divide in gruppi colorati (i core),
  poi i gruppi si dispongono in un calendario a righe, ciclo per ciclo, che scorre.
- **Sezioni:** linguaggi supportati (Verilog, SystemVerilog, Chisel), compilazione in minuti, esecuzione su fino a 8
  FPGA, cosa resta uguale a Verilator.

### 3. CI integration (`/product/ci/`)
- **Messaggio:** si aggiunge un passo alla pipeline, il resto non cambia.
- **Disegno principale:** **la dashboard tolta dalla Home**, dritta e piatta: l'elenco dei test della regressione
  che si completano, con i tempi. Qui ha senso perché è la vista di una regressione in CI.
- **Sezioni:** esempi di configurazione a schede (GitHub Actions, GitLab CI, Jenkins) con pulsante Copy, report JUnit e
  codici di uscita, runner nel conto AWS del cliente.

### 4. Debug (`/product/debug/`)
- **Messaggio:** quando un test fallisce, i cicli prima del guasto sono già salvati.
- **Disegno nuovo:** un visore di forme d'onda che si può usare: cursore da trascinare, zoom, ricerca di un segnale,
  marcatore del guasto. Diverso dalla vista statica della Home.
- **Sezioni:** finestra di cicli salvata, file FST e VCD per GTKWave o Surfer, riproduzione dello stesso ciclo.

### 5. Pricing (`/pricing/`)
- **Messaggio:** si paga l'ora di simulazione, sulla bolletta AWS.
- **Disegno nuovo:** "come arriva la fattura": una riga di uso che scorre (ore di simulazione) e diventa una voce
  della fattura AWS.
- **Sezioni:** On demand e Team pilot (come nella Home ma più complete), cosa è incluso, domande frequenti.
  **Nessuna cifra:** il prezzo non è deciso (`COME-VENDERE.md`).

### 6. Security (`/security/`)
- **Messaggio:** il Verilog non esce mai dal conto AWS del cliente.
- **Disegno nuovo:** mappa a strati del conto del cliente (VPC, istanza F2, disco, IAM) con un interruttore "chiudi la
  rete": si stacca la connessione verso l'esterno e la simulazione continua.
- **Sezioni:** nessun accesso del venditore (regola del Marketplace), immagine FPGA cifrata, niente telemetria senza
  consenso, domande per il reparto sicurezza.

### 7. Docs (`/docs/`)
- **Messaggio:** come si parte in 10 minuti.
- **Disegno nuovo:** un terminale "quickstart" a passi, con il comando che si scrive e il risultato.
- **Sezioni:** Quickstart, comandi `fenvix`, configurazione CI, linguaggi e limiti, FAQ. Ricerca nella pagina.
- **Attenzione:** oggi `/docs` porta alla Home. Il vecchio sito `docs.fenvix.dev` è del prodotto precedente e non si
  tocca senza il sì di Mirco.

## Ordine proposto e stime

Stima da senior, pagina per pagina, comprese prove e revisioni (gstack + revisore esterno, di solito 2-3 giri):

| Ordine | Pagina | Stima | Motivo |
|---|---|---|---|
| 1 | Menu Product + Debug | 4 ore | Il visore interattivo è il disegno più complesso; il menu serve a tutte le pagine |
| 2 | CI integration | 3 ore | Riusa la dashboard già fatta, da raddrizzare; schede di configurazione |
| 3 | Security | 3 ore | Mappa a strati con interruttore |
| 4 | How it works | 3,5 ore | Animazione grafo → calendario |
| 5 | Speed | 3 ore | Cursore della scala |
| 6 | Pricing | 2,5 ore | Animazione della fattura, niente cifre |
| 7 | Docs | 4 ore | Più testo, ricerca, esempi da tenere coerenti con il prodotto |

Totale circa 23 ore di lavoro. Ogni pagina va online da sola, appena è pulita, così Mirco la vede su fenvix.dev.

**Piano B:** se una pagina non convince Mirco sul gusto, si rifà solo il suo disegno principale, non tutta la pagina.

## Decisione chiesta a Mirco

Sì a questo piano, partendo da **Menu Product + Debug**?
