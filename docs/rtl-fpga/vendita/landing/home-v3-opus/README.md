# Home v3, versione Opus 5.6 (23/12/2026)

La home di fenvix.dev. **Online dal 23/12/2026** (sì di Mirco): il sito si pubblica con Vercel dal ramo `main` di
`fenvix-landing`, commit `f20fbe8`, dove questi file stanno in `index.html` e `site/home/`. Là cambiano solo titolo, icone,
percorsi e immagine per i link condivisi. Questa cartella resta la copia di lavoro: una modifica qui non va online da sola. Tutto quello che serve è in questa cartella, tranne i caratteri (Archivo e JetBrains Mono), che arrivano da Google Fonts; non c'è nessun passo di build.

Per vederla: `python3 -m http.server` in questa cartella, poi `http://localhost:8000`.

| File | Cosa fa |
|---|---|
| `index.html` | testi e struttura; icone Lucide 0.469.0 e logo di `fenvix-landing` già dentro |
| `css/site.css` | stile: solo bianco `#fff` e scuro `#0F1A1F`, blu `#2F64F0` come accento |
| `js/chip.js` | la scena 3D (three.js): 576 celle che da chip intero diventano 8 FPGA |
| `js/track.js` | fa partire l'apertura della hero e lega la scena allo scorrimento: da dietro il testo al posto accanto alle didascalie |
| `js/page.js` | menu, linee sottili dietro la CTA (la stessa idea di fenvix.dev, riscritta) e tutte le altre animazioni |
| `vendor/` | three.js 0.170.0 e GSAP 3.12.5, copiati da npm senza modifiche |
| `img/chip.webp` | il chip finito, 1100x1100 su sfondo trasparente: si vede accanto alle didascalie (su telefono sopra la prima) solo senza JavaScript o senza WebGL |

## Da dove vengono i numeri

- **"5.5x"**: deciso da Mirco il 23/12 al posto di 4x (OBIETTIVO per il lancio, non misurato). Tutti i tempi della pagina
  sono 5.5x applicato a un esempio, arrotondati al minuto: 8 h → 1 h 27 min, 7h 52m → 1h 26m, 5h 12m → 57m, 3h 20m → 36m. Il
  numero sta in `SPEED` (`js/page.js`) e nei testi di `index.html`.
- **Giornata di lavoro**: conto fatto nella pagina (09:00-19:00, 30 minuti di correzione fra una prova e l'altra).
- **Forma d'onda del debug** (`irq_storm`: due interrupt con risposta, il terzo senza): ESEMPIO disegnato a mano, non una
  registrazione. Il debug a fotografie con ricalcolo dell'ultimo tratto è PREVISTO dal piano (N2 in `PIANO-v4.md`), non
  ancora costruito.
- **Cicli, MB del registro di sicurezza, nomi dei test**: esempi illustrativi.

## Modifiche del 23/12 (chieste da Mirco)

- Tolta la sezione "Drag across. Nothing changes." e tutti i pulsanti che fermano o rifanno le animazioni (resta "riduci
  movimento" del sistema).
- "When a test fails": disegno nuovo. La corsa intera sopra, l'ultimo tratto aperto sotto come forma d'onda.
- Prezzi e CTA finale presi dalla versione Fable, con i caratteri e le misure di questa pagina.
- Linee sottili di fenvix.dev dietro la CTA; nella hero la stessa idea è dentro la scena 3D (vedi sotto).
- Menu Product: Simulation, Compiler, Debug, CI integration. Security, Pricing e Docs stanno in alto. Finché le pagine non
  esistono, ogni voce porta alla sezione più vicina (Docs porta alla CI).
- Chip 3D in grigi neutri; il blu resta ai due blocchi blu e a ciò che sta lavorando.
- Hero: "Read the docs" al posto di "See how it works" (per ora porta alla CI, come Docs nel menu). Tolte le etichette sul chip.
- Hero: il chip sta dietro al testo come filigrana chiarissima, aperto in 8 parti, con un passaggio azzurro tenue insieme in
  tutte. Scorrendo si chiude, prende i suoi colori e va accanto alle didascalie (su telefono si stringe in alto, senza
  spostarsi di lato).
- All'apertura (circa 4,5 secondi, una volta per caricamento): 9 linee sottili arrivano dai lati, altre quasi invisibili
  segnano le 8 parti, i blocchi salgono da lì e il chip si apre. Le 9 linee restano, più leggere, fino ai bordi del chip. Se
  si scorre prima della fine, l'apertura accelera; se la pagina si apre su "How it works" il chip è già pronto. Con "riduci
  movimento" l'immagine è già quella finale.
