# Revisore esterno, giro 1: PIANO-PAGINE.md (16/12/2026)

Revisore indipendente (altra istanza di Claude). Ho ricevuto solo il file e la domanda. Il piano non è stato toccato.

**Domanda:** Mirco può approvare il piano così com'è?

**Cosa ho controllato:** `PIANO-PAGINE.md` (109 righe); la Home live `/home/claude/fenvix-landing/index.html` (commit
`4ded5b5`, albero pulito, `main` allineato a `origin/main`); `HANDOFF.md`; `vendita/COME-VENDERE.md`; `PIANO.md`,
`PIANO-v4.md`, `debug-e-luce/memo-debug-v4.md` (per le funzioni previste); `vercel.json`; `scripts/build.mjs`; la
dashboard tolta (commit `30b71a6` di `docs/rtl-fpga/vendita/landing/home/index.html`).

**Cosa torna:** somma delle stime 4 + 3 + 3 + 3,5 + 3 + 2,5 + 4 = 23 ore (riga 103 giusta); navbar con solo Product,
Security, Docs (righe 3, 37); sfondi solo `#fff` e `#0F1A1F` (Home riga 20 `--paper:#fff`, riga 22 `--d0:#0F1A1F`,
riga 160 `.dark{background:var(--d0)}`); niente moduli né raccolta email (riga 18); dashboard dritta sulla pagina CI
(riga 57), e la dashboard esiste davvero in git (`30b71a6`, con `rotateX:14` all'ingresso, quindi "raddrizzare" è
corretto); vista debug della Home davvero statica (`drawDbg` disegna una volta, si ridisegna solo al resize, riga 655);
`/docs` oggi porta alla Home (`vercel.json` righe 8-17); prezzo senza cifre (riga 73, coerente con COME-VENDERE
righe 199-200).

## Rilievi

### 1. ALTO: il disegno della pagina Docs è un duplicato del terminale animato della Home

- **Prova:** piano riga 84: "un terminale "quickstart" a passi, con il comando che si scrive e il risultato". La Home ha
  già un terminale con comando e risultati che compaiono riga per riga: `index.html` riga 485 `<div class="term"
  id="term">` con `$ fenvix run --top soc`, "Compiling 64-core SoC ... done", "✓ linux_boot passed"; animato alla
  riga 808 `gsap.to('#term div', {opacity:1, y:0, ... stagger:.55 ...})`. In più la riga di comando dell'hero (riga
  355, `fenvix run --top soc --test linux_boot`). L'elenco dei disegni della Home da non ripetere (piano riga 16) non
  nomina il terminale, quindi il piano non se ne accorge.
- **Perché conta:** Mirko ha chiesto in modo esplicito "nessun duplicato" dei disegni della Home. Questo è lo stesso
  oggetto con la stessa animazione.
- **Correzione:** aggiungere a riga 16 terminale, riga di comando dell'hero, blocco YAML con Copy e barre "FPGA
  prototype / Fenvix" (righe 467-488 e 421-424 della Home); dare a Docs un disegno nuovo che non sia un terminale (per
  esempio un indice/albero della documentazione che si apre, o una mappa "dal file di progetto al risultato").

### 2. MEDIO: tre disegni "nuovi" ripetono la stessa scena di un disegno della Home

- **Prova:**
  - Speed (riga 44): "due contatori di tempo (CPU e Fenvix) si allontanano". Home riga 400 `#race`: due piste
    "Verilator, 32 threads" e "Fenvix on AWS F2" che avanzano con percentuali. Stesso confronto CPU contro Fenvix.
  - Security (righe 77-78): mappa del conto del cliente, "chiudi la rete" e la simulazione continua. Home righe 535-543:
    riquadro "Your AWS account" con RTL, compilatore, FPGA F2 e la barra "No connection back to Fenvix"; riga 531
    "Close the network and it still runs". Il piano stesso mette "pacchetti nel conto AWS" tra i disegni vietati (riga 16).
  - Debug (righe 64-65): visore di forme d'onda con marcatore del guasto. Home riga 512: forme d'onda con cursore sul
    ciclo del guasto `48,213,907`. La differenza dichiarata è solo l'interattività ("Diverso dalla vista statica").
- **Perché conta:** sono disegni ridisegnati ma con lo stesso soggetto e lo stesso messaggio; con la richiesta di Mirko
  ("non prendi i disegni della home e li riusi") il rischio di un "è lo stesso" è concreto. Non è un errore di gusto: il
  soggetto coincide, riga per riga.
- **Correzione:** o scegliere soggetti diversi (Speed: la scala del design senza i due contatori, solo il chip che
  cresce e un solo numero; Security: per esempio il percorso dell'AFI cifrata e dei permessi IAM, senza il riquadro
  "conto + rete chiusa"; Debug: la finestra di 1.024 cicli che si "congela" e si rigioca, come nel memo debug), o
  dichiarare a Mirko in chiaro che questi tre riprendono il soggetto della Home e chiedere se va bene.

### 3. MEDIO: CI integration promette Jenkins e report JUnit, che nessun piano del prodotto prevede

- **Prova:** piano riga 59: schede "GitHub Actions, GitLab CI, Jenkins" e "report JUnit". Il piano dichiara a riga 19
  di promettere solo funzioni previste. Nei documenti del prodotto: `PIANO.md` riga 67 "riga di comando + azione per
  GitHub/GitLab CI"; `PIANO-v4.md` riga 411 "Riga di comando e azione CI". Comando:
  `grep -rn -i "jenkins\|junit" --include=*.md docs/rtl-fpga | grep -v vendita/landing | wc -l` → `0`.
- **Correzione:** togliere Jenkins e JUnit dalla pagina, oppure aggiungerli al piano del prodotto (fase 6) con il sì di
  Mirko prima di scriverli sul sito. (Nota: la Home li cita già, righe 365, 461 e 462; vanno sistemati anche lì.)

### 4. MEDIO: Security e Pricing fissano un modello di prezzo che non è deciso

- **Prova:** piano riga 69 "si paga l'ora di simulazione" e riga 35 "Hourly"; riga 78 "chiudi la rete: ... la
  simulazione continua". COME-VENDERE righe 89-90: l'arrotondamento all'ora "penalizza una CI fatta di tanti lavori
  corti: meglio il modello a consumo"; righe 221-222: "la sola uscita permessa è verso servizi AWS (misura del
  Marketplace)"; righe 199-200 e 232: modello e prezzo sono "da decidere con Mirko". Con il modello a consumo il
  programma deve chiamare il servizio di misura di AWS, quindi "rete chiusa e continua" non è garantito (riga 92: NON
  VERIFICATO).
- **Correzione:** dire a Mirko che le due pagine dipendono dalla scelta "a ore" contro "a consumo"; fino alla scelta,
  testi neutri ("billed through AWS Marketplace", "no connection to Fenvix") e l'interruttore di Security che stacca
  solo la connessione verso Fenvix, non verso AWS.

### 5. MEDIO: Docs promette "si parte in 10 minuti" e documenta comandi che non esistono

- **Prova:** piano riga 83 "come si parte in 10 minuti", riga 85 "comandi `fenvix`". COME-VENDERE riga 180: la quota
  F2 "parte da 0 vCPU" su un conto nuovo e va chiesta ad AWS; riga 183-185: tempo NON VERIFICATO. La riga di comando è
  prevista solo in fase 6 (`PIANO-v4.md` riga 411) e non ha ancora un elenco di comandi in nessun documento: una
  pagina di riferimento dei comandi li inventerebbe.
- **Correzione:** togliere i "10 minuti" (o dire "dopo la quota F2"); per i comandi limitarsi a quelli già mostrati
  sulla Home, segnati come esempio, oppure rimandare la pagina di riferimento a quando la fase 6 definisce la riga di
  comando.

### 6. MEDIO: il piano non dice dove portano "Get started" e "Start a pilot"

- **Prova:** sulla Home tutti i pulsanti principali vanno a `#pricing` (righe 337, 352, 562, 572, 584), anche quelli
  dentro la sezione Pricing (riga 562, 572: la sezione punta a sé stessa). Il piano non dà una destinazione ai pulsanti
  delle pagine nuove; con le regole "niente moduli, niente email" (riga 18) e nessuna scheda Marketplace ancora
  pubblicata, sulla pagina `/pricing/` "Get started" non porta da nessuna parte.
- **Correzione:** scrivere nel piano la destinazione di ogni pulsante (per esempio `/pricing/` dalle pagine prodotto, e
  su `/pricing/` un pulsante verso `/docs/` o un testo "Coming to AWS Marketplace"), e farla decidere a Mirko.

### 7. MEDIO: "About 4x faster" sulla voce Speed e come messaggio della pagina, senza misura e sopra l'obiettivo

- **Prova:** piano riga 31 "About 4x faster than multithreaded Verilator". `PIANO-v4.md` riga 39: l'obiettivo è "almeno
  3 volte"; `HANDOFF.md` riga 38: 4,13× è di Parendi su IPU Graphcore, non di Fenvix; riga 42: per F2 c'è solo un
  "tetto stimato". La revisione gstack della Home l'aveva già segnato come ALTO (`home/gstack-design-review-1.md`
  righe 81-85).
- **Correzione:** sulla pagina Speed scrivere l'obiettivo o mettere accanto al numero il metodo; almeno dirlo a Mirko
  prima di dedicargli una pagina intera.

### 8. BASSO: togliere i redirect non basta, il build pubblica solo la Home

- **Prova:** piano riga 22 parla solo di `vercel.json`. `scripts/build.mjs` righe 225-230 copia in `dist/` solo
  `index.html`, `404.html`, `site/vendor` e le icone ("Built the Home into dist/"). Nel repo ci sono ancora le cartelle
  del prodotto vecchio `pricing/`, `security/`, `product/` (stessi indirizzi delle pagine nuove).
- **Correzione:** aggiungere al piano: ogni pagina nuova entra in `build.mjs`; le cartelle vecchie con lo stesso
  indirizzo si sostituiscono (restano in git).

### 9. BASSO: il colore d'accento indicato non è quello principale della Home

- **Prova:** piano riga 13 "accento blu `#1D4ED8`"; Home riga 21 `--blue:#2F64F0;--blue2:#1D4ED8`, e il colore vivo dei
  disegni è `#2F64F0` (`hot:'#2F64F0'`, righe 746 e 752), focus `var(--blue)` (riga 37).
- **Correzione:** scrivere "`#2F64F0` e `#1D4ED8` come nella Home".

## Conteggio

| Voto | Numero |
|---|---|
| CRITICO | 0 |
| ALTO | 1 (n. 1) |
| MEDIO | 6 (n. 2-7) |
| BASSO | 2 (n. 8-9) |

## Verdetto

**NON PULITO.** Un rilievo ALTO provato: il disegno della pagina Docs ripete il terminale animato della Home, contro la
richiesta esplicita di Mirko. Dopo la correzione del n. 1 (e dei medi, o del loro motivo scritto) il piano va riletto
da un revisore nuovo.
