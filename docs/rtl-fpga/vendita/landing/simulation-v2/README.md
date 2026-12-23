# Pagina Simulation, da zero (23/12/2026)

**BOZZA privata**, non online. Piano, fonti di ogni riga ed esito del controllo di partenza in `PIANO.md`. Il giro completo di gstack e
revisore esterno si fa sulla versione che approva Mirco. Non riusa niente di `../simulation/` (bocciata).

Per vederla: `python3 -m http.server` in questa cartella. Prove: `node tests/check.js`.

| File | Cosa fa |
|---|---|
| `index.html` | testi, menu e fondo pagina (copiati dalla home al commit `2a69735a`; i collegamenti vanno alla sua pagina privata) |
| `css/site.css` | in cima lo stile comune della home, poi quello di questa pagina |
| `js/nav.js` | il menu della home |
| `js/figures.js` | la figura della corsa ciclo per ciclo e i quadratini delle due macchine |

- **5.5x**: deciso da Mirco (OBIETTIVO, non misurato). **1h 26m** = 7h 52m / 5.5, come nella home. **263,104,882 cicli**: ESEMPIO, 1h 26m a circa
  51 kHz (5,5 x 9,27 kHz, RIPORTATO da Parendi).
- **2.128 processori** (266 x 8): STIMATO, `PIANO-v4.md` §2. **28 thread**: RIPORTATO, `../TESTI.md`.
- La figura è uno schema: lunghezze delle righe e scambi sono disegnati, non presi da un programma vero.
- Prima di andare online: cambiare gli indirizzi di menu, fondo pagina e collegamenti nel testo.
