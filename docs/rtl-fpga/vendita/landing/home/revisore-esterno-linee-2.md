# Revisore esterno: linee sottili di Hero e CTA finale (giro 2)

Data: 16/12/2026. Revisore indipendente (altra istanza di Claude), ha ricevuto solo il diff `/tmp/thin.diff`, la pagina costruita (`dist/`) e gli screenshot `/tmp/shots/thin-*.png`.

## Cosa ha verificato / cosa NON ha verificato
- Verificato: il server su :8765 serve proprio `dist/index.html` (md5 uguale, c4f8c7e0...); il codice di `chipBuild` in `index.html` e in `dist/index.html` è identico.
- Verificato con Playwright (Chromium headless, dpr 1), script in `/tmp/rev2/measure.js`, `dyn.js`, `font.js`: lettura dei pixel delle canvas `#hchip` e `#fchip` a linee del tutto costruite (~16 s), distanza minima da ogni testo (testo reale via Range per pill, titolo, sottotitolo, comando; rettangolo dei due bottoni), distanza dalla navbar, colori, errori JS, resize, prefers-reduced-motion, animazione fuori schermo, font caricati in ritardo (4 s).
- NON verificato: Safari/Firefox, dpr 2 (schermi retina), schermi reali. La maschera radiale su desktop non è considerata (i pixel letti sono quelli prima della maschera: il caso misurato è il peggiore).
- Giudizio estetico ("poche linee", "molto tenue") guardato sugli screenshot, non misurabile con un numero: nessun rilievo.

## Misure (distanza minima in px tra un pixel di linea e il testo; "inside" = pixel di linea sopra un testo)
| Larghezza | Hero: min distanza testo | Hero: distanza dalla navbar | CTA: min distanza testo | inside | errori JS |
|---|---|---|---|---|---|
| 1440 | 72 (comando) | 61 | 57 (titolo) | 0 | nessuno |
| 1024 | 76 (comando) | 61 | 66 (bottone) | 0 | nessuno |
| 768 | 43 (comando) | 35 | 40 (titolo) | 0 | nessuno |
| 390 | 70 (bottone) | 633 | 48 (titolo) | 0 | nessuno |
| 360 | 76 (bottone) | 607 | 48 (titolo) | 0 | nessuno |

- Colori: tutti i pixel delle linee hanno lo stesso tono neutro (RGB premoltiplicato 0-13 / 8-28 / 8-28, cioè rgba(15,26,31) a bassa opacità); nessun blu, nessun blocco, nessun punto (`plain:true`, `blocks:0`, `via` trasparenti).
- Resize dopo il caricamento 1440 → 390 → 360 → 1024 → 1440: inside 0 sempre, min distanza 44-58 px dal testo, navbar a ≥35 px.
- Fuori schermo (hero e CTA entrambi fuori vista): contatore di `clearRect` fermo per 3 s (hchip 1086 → 1086, fchip 6 → 6); torna a muoversi rientrando nell'hero (1115 → 1236 in 2 s).
- prefers-reduced-motion (1440 e 360): 2 disegni per canvas e poi fermo (2 → 2 in 3 s), linee statiche, inside 0, nessun errore.
- Font in ritardo di 4 s: inside 0, distanze uguali al caso normale, nessun errore.
- Movimento: le linee crescono strato per strato (4 strati, 2,8 s l'uno, tracciato 3,2 s, ciclo 20,8 s), visibile negli screenshot 3/6/12 s.
- Nota non legata al diff: su mobile (≤560 px) la riga di comando è nascosta da una regola già esistente (`.cmd{display:none}`), quindi lì non c'è nulla da tenere lontano.

## Rilievi provati
Nessuno. CRITICO 0, ALTO 0, MEDIO 0, BASSO 0.

## Verdetto
PULITO.
