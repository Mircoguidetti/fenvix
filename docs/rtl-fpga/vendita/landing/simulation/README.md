# Pagina Simulation (23/12/2026)

**BOZZA privata**, non online: c'è solo la prima schermata. Le sezioni sotto si decidono con Mirco, una alla volta. Piano e controllo di partenza in
`PIANO.md`. Il giro completo di gstack e revisore esterno sulla pagina si fa sulla versione che sceglie Mirco.

Per vederla: `python3 -m http.server 8102` in questa cartella, poi `http://localhost:8102`.

| File | Cosa fa |
|---|---|
| `index.html` | testi, menu e fondo pagina (copiati dalla home al commit `c11b83a8`, con 5.5x) |
| `css/site.css` | colori, caratteri, pulsanti e menu della home, più la prima schermata |
| `js/nav.js` | il menu della home |
| `js/weave.js` | le due trame: un solo intreccio, disegnato due volte. `T` = 8,25 s per Verilator, `T / 5,5` = 1,5 s per Fenvix |
| `prove/test.js` | prove su 6 schermi: trame uguali punto per punto, rapporto dei tempi, fluidità, menu, movimento ridotto, senza JavaScript |

- **"5.5x"**: deciso da Mirco (OBIETTIVO, non misurato). Il disegno mostra questo rapporto, non è la registrazione di una corsa.
- **"Every cycle matches Verilator"**: descrive il prodotto finito.
- Menu e pulsanti portano alla pagina privata della home: gli indirizzi vanno cambiati prima di andare online.
