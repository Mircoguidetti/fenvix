# Revisore esterno: modifiche del 23/12 (home v3 Opus 5.6)

Guardate solo le modifiche non ancora salvate in git e quello che toccano. Nessun file della pagina toccato. Prove con Chromium e grafica software, script e immagini in `/tmp/rev2`. **Non verificati:** Safari, Firefox, telefoni veri, scheda grafica vera, ritorno con il tasto Indietro (bfcache).

## Verdetto
**NON PULITO:** 0 critici, 1 alto, 1 medio, 7 bassi. L'alto si corregge con una riga, già provata.

## ALTO

### A1. Le linee dietro la hero allungano la hero: su schermi larghi il testo scende, dopo un allargamento i pulsanti escono dallo schermo
- **Dove:** `css/site.css:80` (`.track>.lines{...position:relative;inset:auto}`), con `js/page.js:304` che scrive larghezza e altezza del canvas.
- **Causa:** il canvas è un elemento della griglia, quindi le sue proporzioni contano per l'altezza della riga. All'inizio sono 300x150 (2:1), poi quelle dell'ultimo ridisegno. Se la finestra si allarga, la riga cresce, il canvas si ridisegna più alto e resta così.
- **Prova** (altezza della hero; giusta = altezza dello schermo, fra 620 e 1000):

| Caso | Hero | Giusta | Fondo dei pulsanti |
|---|---|---|---|
| carico a 1920x900 | 960 | 900 | 734 |
| carico a 2560x1080 | 1280 | 1000 | 894 |
| carico a 1366x650 | 683 | 650 | 581 |
| finestra da 1000x800 a 1200x800 | 960 | 800 | 703 |
| finestra da 1000x800 a 1440x800 | 1152 | 800 | **822, fuori dallo schermo** |
| finestra da 1000x800 a 1920x800 | 1536 | 800 | **1022, fuori dallo schermo** |

  A 1280x720, 1440x900 e 1920x1080 caricati da zero l'altezza è giusta: per questo non si nota.
- **Correzione (provata a 6 misure, altezza sempre giusta):** `site.css:80` diventa `.track>.lines{grid-area:1/1/2/4}`. Restano `position:absolute;inset:0` di riga 76: il canvas riempie la riga e non la allunga più.

## MEDIO

### M1. La forma d'onda dice che il tratto rigiocato dura 36 cicli, la barra sopra dice 4,5 milioni
- **Dove:** `js/page.js:127` (`N = 36`), `143` (posizione delle fotografie), `172` e `178` (area azzurra e "Only this stretch is replayed").
- **Prova:** la barra è lunga 48.213.907 cicli e l'ultimo tratto è 0,72 / 7,72 della barra, cioè circa 4,5 milioni di cicli. Sotto, lo stesso tratto si apre in 36 colpi di `clk`, che si contano. Il segno blu scorre insieme sulla barra e sull'onda, quindi il disegno dice proprio che sono la stessa cosa.
- **Perché conta:** chi verifica chip conta i clock. Una fotografia ogni 36 cicli non è credibile e 4,5 milioni di cicli non stanno in quel disegno. È un giudizio, non un errore del codice: l'idea generale si capisce lo stesso.
- **Correzione (non provata):** scrivere che si vede solo la fine, per esempio "Last 36 cycles shown" nello spazio vuoto in basso a sinistra dell'area azzurra (`x0 + 16`, `bot - 16`), e aggiungerlo all'`aria-label` di `index.html:159`.

## BASSO

### B1. Rientrando nel debug si vede il disegno finito, poi si cancella di colpo
- **Dove:** `js/page.js:219`. `tl.pause(0)` non chiama `onUpdate`, quindi `paint()` non parte.
- **Prova:** dopo un giro intero, uscita e rientro con 150 px visibili: "Fails at cycle 48,213,907" e file già salvato. Al 35% visibile il disegno torna a "Cycle 6,887,694".
- **Correzione (provata):** `if (!v) { played = false; tl.pause(0); paint(); }`

### B2. L'ultima macchina fotografica non diventa blu, solo la sua stanghetta
- **Dove:** `js/page.js:193`, contro `css/site.css:159`: `.cam` ha un `color` suo e vince.
- **Prova:** colori calcolati a fine animazione: stanghetta `rgb(29,78,216)`, icona `rgb(15,26,31)`.
- **Correzione (non provata):** togliere `color:var(--ink)` da `.replay .cam`.

### B3. "no acknowledge" esce dal bordo intorno a 700 px
- **Dove:** `js/page.js:157`.
- **Prova:** a 700 px la scritta finisce a 675, la linea rossa è a 671: l'ultima lettera è tagliata dalla linea (`d700.png`). A 768 e oltre sta dentro.
- **Correzione (non provata):** usare "no ack" quando `L - X(LATE) < 125`, non solo sotto 640.

### B4. Sul telefono la riga `pc` è quasi tutta vuota
- **Dove:** `js/page.js:163-165`.
- **Prova:** a 360 e 390 px un solo valore scritto su 9 (`1a50`); a 360 manca anche il secondo `RUN`. Gli esagoni vuoti sembrano un errore.
- **Correzione (non provata):** togliere la riga `pc` quando `narrow`.

### B5. Telefono: linee della hero quasi assenti, e assenti senza WebGL
- **Dove:** `js/page.js:262`, `313-316`; `css/site.css:91-92`.
- **Prova:** a 390x844 le linee sono 2 (circa 20 a 1440). I primi 84 px del pannello sono vietati (valore pensato per il menu, che lì non c'è). Senza WebGL `#hlines` resta a opacità 0, perché `.stage canvas` vale anche per lui. Negli atti 1-4 continua a ridisegnarsi mentre è invisibile (costo minimo: 0,07 ms per fotogramma).
- **Correzione (non provata):** `.stage #chip` e `.stage.on #chip` al posto di `.stage canvas`; margine alto 0 sul telefono; più linee quando il canvas è piccolo.

### B6. Avanzi
- `js/page.js:9`: la classe `motion` su `<html>` non è più usata da nessuna regola.
- `css/site.css`: `.v .blk` (riga 119) non trova nulla; `--ink2`, `--ok`, `--io` (righe 3, 6, 7) non sono usate.
- **Correzione:** togliere. Nessuna icona inutilizzata, nessun id doppio.

### B7. "Run your longest tests on every commit" promette più dei numeri della pagina
- **Dove:** `index.html:221`.
- **Prova:** la pagina stessa dice 8 h -> 2 h, cioè 4 prove al giorno, e 7h 52m -> 1h 58m per `linux_boot`. Una squadra con più di qualche commit al giorno non ci sta con una macchina sola.
- **Nota:** il testo viene dalla CTA di Fable scelta dal fondatore: decide lui. Alternativa: "Run your longest tests every day, on FPGAs in your own AWS account."

## Il disegno del debug si capisce da solo?
**Sì, a disegno finito.** Barra, fotografie, errore in rosso, ultimo tratto blu che si apre sotto e "no acknowledge" si leggono in ordine senza il paragrafo. Durante l'animazione meno: per i primi 4,8 s circa le righe dei segnali sono vuote e il file compare dopo circa 8 s. Il punto debole è la scala (M1).

## La forma d'onda è credibile?
**Sì, i segnali sono coerenti.**
- I segnali cambiano sul fronte di salita. Nei primi due casi `irq_ack` arriva 2 cicli dopo `irq` e i due scendono insieme.
- `state` entra in HANDLER con l'ack. `pc` salta a `8000_2f10` e poi riprende dall'istruzione dopo (`1a44` -> `1a48`, `1a48` -> `1a4c`).
- Il terzo `irq` resta alto, `state` resta RUN, il rosso parte dal ciclo 29, cioè 27 + 2: giusto.
- Un gestore di sole due istruzioni è molto corto, ma per un esempio va bene.

## Provato e a posto
- **Costo:** linee 0,05-0,09 ms per fotogramma, disegno del debug 0,14-0,24 ms (solo JavaScript). Lavoro totale del browser 89-115 ms al secondo nelle sezioni debug, prezzi e CTA. Con grafica software il chip 3D rallenta tutto: non dice nulla su una scheda vera.
- **Larghezze 360, 390, 430, 600, 640, 700, 768, 900, 901, 1024:** nessuno scorrimento orizzontale, nessuna scritta sovrapposta nel debug.
- **Ridimensionamento a metà animazione** (1200 -> 800 -> 390 -> 1200): il canvas passa fra i due contenitori, il disegno si rifà, nessun errore. Resta A1.
- **Menu da tastiera:** Invio apre, Tab passa le 4 voci e poi Security chiudendo il pannello, Esc riporta il fuoco su Product. Il link Compiler arriva all'atto giusto a 1440 e 390.
- **Movimento ridotto:** tutto fermo e completo. **Senza JavaScript:** testi, prezzi e CTA leggibili, disegni nascosti; sul telefono manca il menu (c'era già). **Senza WebGL:** resta l'immagine ferma, con gli stessi grigi.
- **Contrasto dei colori nuovi:** minimo 4,97 (rosso sull'azzurro), sopra 4,5.
- **`aria-label` del debug:** corrisponde al disegno.
- **Prezzi e CTA:** testi identici a Fable; `.fix` rinominato `.flat`, quindi nessuno scontro con `.fix` della giornata.
- **README:** corretto dove controllato: tempi a 4x, versioni di three.js e GSAP, immagine 1100x1100 trasparente, N2 in `PIANO-v4.md` non ancora costruito. Le icone non le ho confrontate con l'originale Lucide.
- **Console:** nessun errore a 1440 e 390.
- **Solo letto, non provato:** perdita e ripristino di WebGL (`track.js:80-84`), ritorno con Indietro (`page.js:97`).
