# 10b. Revisione del codice: filigrana e apertura con le lineette (23/12/2026)

- Skill: gstack `review`, richiesta come "full review" con `--all-specialists`, solo rapporto. Nessun file della pagina toccato.
- Base: `git diff f91ffa8d -- home-v3-opus`, area di lavoro compresa. Tipo: application.
- Specialisti applicati da me, uno dopo l'altro: prestazioni, manutenzione, semplificazione, affidabilità, test, trasversale.
  Senza materia in questo diff: API, migrazioni, macchine di approvazione, sicurezza (nessun dato o input nuovo).
- La skill chiede anche un altro agente e un revisore esterno: non lanciati, come da incarico. Vanno contati a parte.
- Prove: Playwright, 3D via software, script in `/tmp/rev10b`. Gate edits: none (nessun test nel diff).

## Verdetto: NON PULITO (0 critici, 1 alto, 3 medi, 3 bassi)

### ALTO 1. Su telefono un pannello bianco copre l'inizio di "The answer comes back..."
- Dove: `css/site.css:233` (`.panel` alto `100svh - 68px`, sporge di 46svh sotto `.stage`), `js/track.js:39` e `:71`.
- Perché: `--in`, che ritaglia il pannello, viene scritto solo da `paint`. Se la pagina si apre più in basso, `.stage` è fuori
  schermo, `paint` non gira mai e il pannello resta intero sopra la sezione dopo.
- Prova (390x844): aperto `/#ci`, poi risalito a 10 px dopo l'inizio di `#speed`. `--in` vuoto, `p` = 0, pannello da -397 a
  378 px: titolo e testo coperti di bianco. A 60 px copre fino a 328, a 200 px fino a 188. Non succede aprendo `/#speed` esatto,
  arrivando dalla hero con un pulsante, o con "riduci movimento".
- Correzione (provata su una copia): mettere `--in`, `--veil` e opacità della hero in una funzione `skin()`, e nell'observer
  `if (!on) { p = target(); skin(); }`. Stesso percorso: a 150 px c'è il titolo, non più il pannello.

### MEDIO 1. Contesto WebGL perso: spariscono i testi
- Dove: `js/track.js:48` (`if (!on || lost) return`), `:60` e `:76`. Lo stile della pagina si ferma insieme al 3D.
- Prova 1000x700: contesto perso alla didascalia 3, poi torno in cima: hero con opacità 0, resta solo il menu. Prova 390x844:
  contesto perso in cima, poi didascalia 1: schermo tutto bianco sotto il menu. Dura finché il contesto non torna; dopo il
  ripristino la pagina è giusta. Prima di questo diff c'era l'immagine di riserva (`chipStill`).
- Correzione (provata): `loop` e `still` chiamano `skin()` anche con `lost`, saltando solo `chip.draw`; e su telefono
  `.stage:not(.on){visibility:hidden}`. Risultato: hero a opacità 1 e didascalie leggibili.

### MEDIO 2. I pulsanti della hero restano cliccabili quando non si vedono più
- Dove: `js/track.js:41`: arriva a opacità 0 a `p` = 0,57, ma la hero sta sopra il chip (z-index 4 su telefono).
- Prova 390x844, scorso di 300 px: opacità 0, "Get started" è ancora a 233-287 px, in mezzo al chip e largo 350 px. Un tocco lì
  porta a `#pricing` (da 300 a 7507 px). Succede anche a 200 e 250 px. Prova 1440x900, scorso di 480 px: opacità 0, il
  pulsante invisibile è a 130-184 px e il clic porta a `#pricing`.
- Correzione (provata per il tocco): `hero.style.pointerEvents = p > .57 ? 'none' : ''`. Per la tastiera (non provata):
  `.hero:focus-within{opacity:1!important}`.

### MEDIO 3. Su telefono le didascalie sono coperte finché three.js non è arrivato
- Dove: `css/site.css:232-233`: il pannello bianco pieno c'è già prima che `track.js` parta; three.js pesa 691 KB.
- Prova 390x844, three.js ritardato di 6 secondi: scorrendo alla didascalia 1, a 150, 300, 500 e 700 px c'è solo il pannello.
- Correzione: la stessa regola `.stage:not(.on){visibility:hidden}` nel blocco sotto i 900 px (provata sul contesto perso,
  non con three.js lento: la classe `on` manca in entrambi i casi).

### BASSO 1. README: l'immagine di riserva non sta solo "accanto alla prima didascalia"
- Dove: `README.md:16`. Prova 1100x700, senza WebGL, senza three.js e senza JavaScript: dopo 1, 2 e 3 schermate l'immagine è
  sempre a 0-700 px, quindi segue le didascalie. Solo su telefono è ferma sopra la prima.
- Correzione: "accanto alle didascalie (su telefono sopra la prima)".

### BASSO 2. Commenti vecchi e codice mai usato
- `js/track.js:15` parla della base che appare in dissolvenza: `base.webp` è stata tolta. `css/site.css:74` dice che `.lines`
  sta anche dietro la hero: ora è solo nella CTA. `id="panel"` (`index.html:78`) non è usato da CSS o JS (ricerca).
- Già presenti prima del diff: `open` (`js/chip.js:189`) e `c.board` (`js/chip.js:69`), scritti e mai letti.
- Correzione: aggiornare i due commenti e togliere i tre nomi.
### BASSO 3. Il menu lascia intravedere il testo che gli passa sotto
- Dove: `css/site.css:52`, sfondo da `#fff` a `rgba(255,255,255,.985)`. Prova 390x844: sotto il menu si legge appena "It starts
  with your" (grigio 251 su 255). Nessun motivo scritto nel commit o nei rapporti.
- Correzione: tornare a `#fff`, oppure scrivere perché serve.

## Provato e a posto
- Apertura: scorrendo a 1 s `built` non torna mai indietro e finisce in 1,2 s; ricarica alla didascalia 2: chip già pronto;
  fermi i fotogrammi per 3 s (come una scheda nascosta), riprende senza salti; perso e ripristinato durante l'apertura: chip intero.
- Da 1000 a 800 px e ritorno durante l'apertura: canvas e posto del chip si aggiornano, l'apertura continua.
- "Riduci movimento": immagine finale subito. Senza WebGL, senza three.js, senza JavaScript: testi e immagine ci sono.
- Hero ferma: 0 ricalcoli di stile o layout in 94 fotogrammi; `chip.webp` non viene scaricata quando il 3D funziona.
- Pulsanti della hero interi all'apertura a 844x390, 667x375, 320x568, 360x640, 1280x600.

## Non rilievi e non verificato
- Ombre ricalcolate a ogni fotogramma nella hero: fermarle non cambia i fotogrammi qui (9,3 contro 9,7 al secondo).
- Su telefono, dopo la hero, il canvas disegna 776 px e se ne vedono 388: è vero, ma non ho misurato un rallentamento.
- Fluidità su telefoni e computer veri: qui il 3D gira solo via software.
