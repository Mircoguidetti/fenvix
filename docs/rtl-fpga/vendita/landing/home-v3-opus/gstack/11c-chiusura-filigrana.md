# 11c · Chiusura della hero in filigrana (23/12/2026)

- **Giri:** 2, ognuno con gstack (design-review e review completa) e un revisore esterno nuovo.
- **Primo giro** (`10`, `10b`, `10c`): critici 0, alti 2 (lo stesso difetto), medi 6 (in parte doppi), bassi 9 (in parte doppi). Corretti.
- **Secondo giro** (`11`, `11b`): PULITO per tutti e due. Critici 0, alti 0, medi 0, bassi 5.
- **I 5 bassi sono corretti dopo il secondo giro**, senza un altro giro (regola di Mirco del 22/12: se restano solo bassi si
  correggono, si rifanno le prove automatiche e si chiude):

| Rilievo | Correzione | Prova rifatta |
|---|---|---|
| 11 n.1, tastiera: testo della hero sopra il chip | si riaccendono solo i pulsanti | 390x844: pulsanti a opacità 1, titolo a 0 |
| 11 n.2, 3D perso su telefono: pagina più lunga | su telefono nessuna immagine di riserva finché il 3D non torna | altezza 9422 px prima e dopo |
| 11 n.3, barra trasparente senza `page.js` | barra sempre piena senza la classe `js` | 390x780, scorso di 250 px: il titolo non passa sotto il logo |
| 11b n.1, linea che finisce a metà pagina | tre linee allungate | 390x760, 768x1024 e 1440x637: arrivano al bordo |
| 11b n.2, 3D perso più volte di fila | `setRenderTarget(null)` prima di disegnare | tre perdite di fila a 1000x560: il chip torna |

Rifatte anche le prove sui rilievi del primo giro (riquadro su `#speed`, tocco sul chip, 3D perso su computer, 320 px): passano.

**Non verificato, perché qui non c'è modo:** Safari, Firefox, telefoni veri e fluidità su una scheda grafica vera.
