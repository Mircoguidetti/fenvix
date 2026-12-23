# Pagina Simulation (23/12/2026)

**BOZZA privata**, non online: c'è solo la prima schermata. Le sezioni sotto si decidono con Mirco, una alla volta. Piano e controllo di partenza in
`PIANO.md`. Il giro completo di gstack e revisore esterno sulla pagina si fa sulla versione che sceglie Mirco.

Per vederla: `python3 -m http.server 8102` in questa cartella, poi `http://localhost:8102`.

| File | Cosa fa |
|---|---|
| `index.html` | testi, menu e fondo pagina (copiati dalla home al commit `c11b83a8`, con 5.5x) |
| `css/site.css` | colori, caratteri, pulsanti e menu della home, più la prima schermata |
| `js/nav.js` | il menu della home |
| `js/screens.js` | i due schermi in 3D. Un solo testo, scritto lettera per lettera: Fenvix in 5 s, Verilator in 5 x 5,5 = 27,5 s, poi 5 s di pausa e ricomincia |
| `vendor/three.module.min.js` | three.js 0.170.0, copiato dalla home |
| `img/` | i due schermi fermi, usati solo senza JavaScript o senza 3D |
| `prove/test.js` | prove su 7 schermi: tempi, stesse righe, blu, menu, movimento ridotto, senza 3D, senza JavaScript |

- **"5.5x"**: deciso da Mirco (OBIETTIVO, non misurato). **8 h** è un esempio; **1 h 27 min** è 8 h / 5,5 = 87,3 minuti.
- **Righe di avvio**: ESEMPIO scritto a mano nello stile di un avvio di Linux su RISC-V, non la registrazione di una corsa.
- **"Every cycle matches Verilator"**: descrive il prodotto finito.
- Menu e pulsanti portano alla pagina privata della home: gli indirizzi vanno cambiati prima di andare online.
