# Home v3, versione Opus 5.6 (23/12/2026)

Proposta di home nuova, da confrontare con quella di oggi (fenvix.dev) e con la versione Fable. **Non è online:** il sito
cambia solo quando Mirco sceglie. Tutto quello che serve è in questa cartella, tranne i caratteri (Archivo e JetBrains Mono), che arrivano da Google Fonts; non c'è nessun passo di build.

Per vederla: `python3 -m http.server` in questa cartella, poi `http://localhost:8000`.

| File | Cosa fa |
|---|---|
| `index.html` | testi e struttura; icone Lucide 0.469.0 e logo di `fenvix-landing` già dentro |
| `css/site.css` | stile: solo bianco `#fff` e scuro `#0F1A1F`, blu `#2F64F0` come accento |
| `js/chip.js` | la scena 3D (three.js): 576 celle che da chip intero diventano 8 FPGA |
| `js/track.js` | fa costruire il chip all'apertura della pagina e lega la scena allo scorrimento |
| `js/page.js` | menu, linee sottili dietro hero e CTA (la stessa idea di fenvix.dev, riscritta) e tutte le altre animazioni |
| `vendor/` | three.js 0.170.0 e GSAP 3.12.5, copiati da npm senza modifiche |
| `img/base.webp` | la sola base, `draw(0, 0, -1)`: si vede finché il 3D si carica, poi il chip ci si costruisce sopra |
| `img/chip.webp` | il chip finito, `draw(0, 0)`: si vede con "riduci movimento" finché il 3D si carica, senza JavaScript o se manca WebGL |

Le due immagini sono fatte con `chip.js` a 1100x1100, `centre(true)`, sfondo trasparente.

## Da dove vengono i numeri

- **"4x"**: deciso da Mirco (OBIETTIVO, non misurato). Tutti i tempi della pagina sono 4x applicato a un esempio: 8 h → 2 h,
  7h 52m → 1h 58m, 5h 12m → 1h 18m, 3h 20m → 50m.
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
- Linee sottili di fenvix.dev dietro la hero e la CTA.
- Menu Product: Simulation, Compiler, Debug, CI integration. Security, Pricing e Docs stanno in alto. Finché le pagine non
  esistono, ogni voce porta alla sezione più vicina (Docs porta alla CI).
- Chip 3D in grigi neutri; il blu resta ai due blocchi blu e a ciò che sta lavorando.
- Hero: "Read the docs" al posto di "See how it works" (per ora porta alla CI, come Docs nel menu). Tolte le etichette sul chip.
- All'apertura della pagina il chip si costruisce in 2 secondi: bordi, cache, 64 core a onda, poi si accendono i due blocchi
  blu. Parte una volta per caricamento, quando il chip è sullo schermo; se la pagina si apre su "How it works" il chip è già pronto. Non si ripete tornando su. Con "riduci movimento" il chip è già costruito.
