# Revisione design, quarto giro (chiusura): home v3 Opus 5.6 (23/12/2026)

Solo controllo, nessun file della pagina toccato. Guardate solo le quattro modifiche e quello che toccano. Prove in `/tmp/rev1/r4`. Chromium con grafica software; Safari, Firefox e telefoni veri non verificati.

## 1. Modifiche del terzo giro
| Modifica | Stato | Prova |
|---|---|---|
| Titolo e chip, `site.css:84` | **Risolto** | Titolo staccato dal chip a tutte le larghezze. Distanza orizzontale fra la fine di "simulation," e l'angolo della base, letta a occhio sulle immagini (circa): 1100 = 45 px, 1440 = 49, 1536 = 21, 1680 = 27. Mouse al centro. (`h1100.png`, `h1440.png`, `h1536.png`, `h1680.png`) |
| Atto 3 a 1536 | **A posto** | otto FPGA intere, lontane dal testo (`act3.png`) |
| Hero a 390 | **A posto** | nessuno scorrimento orizzontale, chip sotto i pulsanti (`h390.png`) |
| Scritta della CI, `page.js:157` | **Risolto** | un giro intero e fino alla fine del secondo: "3 checks running" a 0,1 s, "All checks have passed" a 7,9 s, di nuovo "running" a 12,7 s, "passed" a 20,5 s |
| Menu Product, `page.js:40-41` | **Risolto** | si chiude con Tab, Shift+Tab, click fuori ed Escape (il fuoco torna su Product). Un click sul bordo vuoto del pannello non lo chiude |
| Registro sicurezza, `page.js:225` | **Risolto** | al nuovo giro le righe vecchie sono spente, le nuove piene; il totale segue solo le nuove (184 MB = 0.19 GB, poi 0.26). Visto su due ripartenze (`sec0.png`, `sec1.png`) |

Nessun errore in console a 1440 (pagina percorsa fino alla sicurezza).

## 2. Problemi

### BASSO 1. La CI dice "3 checks running" anche quando due test sono già finiti
- **Dove:** `js/page.js:157`.
- **Prova:** a 6,3 s irq_storm e dma_stress hanno la spunta, sotto c'è ancora "3 checks running" (`ci7.png`). Dura da 5,1 a 7,9 s, a ogni giro.
- **Correzione (non provata):** riga 157, `onUpdate`:
```js
onUpdate: () => { const n = TESTS.filter(([, m]) => tl.time() < 2.8 + m / SPEED / 118 * 5).length; foot.textContent = n ? `${n} check${n > 1 ? 's' : ''} running` : 'All checks have passed'; }
```

## 3. Nota, non contata come problema
Con Tab premuto entro 50 ms da Invio il fuoco salta il pannello, che sta ancora comparendo, e va su Security. Con 300 ms funziona. È il ritmo di un programma, non di una persona.

## Verdetto
**PULITO:** 0 critici, 0 alti, 0 medi, 1 basso.
