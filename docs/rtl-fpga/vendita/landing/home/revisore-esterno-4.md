# Revisore esterno, giro 4: Home di fenvix.dev prima del push su main

Revisore indipendente (istanza di Claude). Ho ricevuto solo i file e la domanda: "questa modifica è sicura e pronta per andare in produzione come Home di fenvix.dev?". Non ho modificato, committato o spinto nulla. Lavoro in `/tmp/ext-review-4/`.

## Cosa ho verificato / cosa NON ho verificato

Verificato, con un comando o uno screenshot:
- **Diff:** `git status` mostra solo `M index.html` e `?? site/vendor/` (3 file). `git diff --stat`: 1 file, +876 / -1197.
- **Build:** copia del repo in `/tmp/ext-review-4/repo` (senza `dist` e `node_modules`), `npm run build` → rc=0. `diff -rq` fra il `dist` ricostruito e `/home/claude/fenvix-landing/dist` → nessuna differenza. Lo script copia `site/` in `dist/site/` (`scripts/build.mjs` riga 230).
- **File caricati dalla Home (Playwright, 1440):** 8 richieste, tutte 200: `/`, `/site/vendor/gsap.min.js`, `/site/vendor/ScrollTrigger.min.js`, `/site/vendor/lucide.min.js`, il CSS dei font e 3 woff2 (instradati in locale). Nessun 404 e nessuna richiesta fallita a 1440, 720, 390, 360, 390 e 1440 con movimento ridotto. `favicon.svg`, `favicon-32.png` e `apple-touch-icon.png` esistono in `dist/`.
- **Script in `site/vendor/`:** intestazioni intatte (GSAP 3.12.5 e ScrollTrigger 3.12.5 con `@license` GreenSock; lucide v0.469.0 ISC). `cmp` con i file dei pacchetti npm (`gsap@3.12.5/dist/*.min.js`, `lucide@0.469.0/dist/umd/lucide.min.js`) → identici byte per byte.
- **Segreti:** `git diff HEAD | grep -iE "api[_-]?key|secret|token|password|AKIA|ghp_|sk-|BEGIN .*PRIVATE"` → solo righe tolte della vecchia pagina (`secrets.API_TOKEN` d'esempio) e `mask-image` (falso positivo su "sk-"). `123456789012` è l'ID d'esempio della documentazione AWS. Nessun segreto.
- **Errori JS:** zero `pageerror`, zero errori o warning in console alle 6 configurazioni.
- **Layout:** `scrollWidth == clientWidth` a 1440, 720, 390 e 360 (anche con movimento ridotto). Gli unici elementi oltre il bordo a 390/360 sono gli `span` dentro il `<pre>` YAML, che ha `overflow-x:auto`: scorre dentro il riquadro, non la pagina. Tutte le icone Lucide renderizzate (zero `i[data-lucide]` rimasti).
- **Logo:** il tracciato dell'SVG in nav e footer è identico a quello di `favicon.svg` e al `.mark` della Home precedente (`git show HEAD:index.html`).
- **Animazione del chip:** screenshot dell'eroe a 1, 4, 8 e 12 s (`shots/hero-*.png`) e della CTA finale (`shots/1440-final-*.png`, `shots/360-final-*.png`): blocchi tratteggiati, poi 4 strati di piste che si disegnano uno sopra l'altro, poi tenuta e dissolvenza. Il testo resta leggibile: la maschera radiale schiarisce le linee al centro.
- **CPU fuori schermo:** misura con CDP `Performance.getMetrics` e un hash del canvas. Con la pagina ferma su `#debug` gli hash di `#hchip` e `#fchip` non cambiano in 4 s: il disegno si ferma. Il costo che resta fuori schermo (circa 140 ms/s di task in Chromium headless senza GPU) non viene dal chip: con una variante dove i loop del chip e dell'onda smettono del tutto di chiedere frame il costo resta uguale (136,5 contro 146,9 ms/s). Contando le chiamate a `requestAnimationFrame`, il resto viene da `_rafBugFix` di ScrollTrigger. Non è un rilievo sul chip.
- **Movimento ridotto:** il chip disegna un fotogramma fermo e completo (dataURL identico dopo 2 s); zero elementi `.rv` con opacità < 1; barre, terminale, corsa e pipeline mostrati nello stato finale (`shots/rm-*.png`).
- **Menu mobile (390):** sopra sezione chiara e sopra sezione scura (`shots/menu-light.png`, `shots/menu-dark.png`) il pannello è chiaro con testo scuro, leggibile; chiuso sopra sezione scura la nav passa a `inv` (`shots/nav-dark-closed.png`). Clic su una voce: il menu si chiude e la pagina va alla sezione.
- **Coerenza dei numeri sulla pagina:** contatore dell'eroe circa 38 kHz (38,4 cicli/ms), ticker bit-exact 42.000 cicli ogni 1,1 s (circa 38 kHz), corsa 25% contro 100% (4x), "4.1x" nell'app, "about 4x" nel testo: coerenti fra loro. "Up to 8 FPGAs on one instance" e "Simulating on 8 FPGAs" coerenti con f2.48xlarge. Ciclo del fallimento 48,213,907 uguale nell'intestazione e nel cursore.

Non verificato:
- Il caricamento reale da Google Fonts: qui è bloccato e l'ho sostituito con file locali. La Home precedente caricava già Google Fonts, quindi non è una novità di questa modifica.
- Il deploy su Vercel e il dominio: non ho fatto push.
- Le altre pagine vecchie del sito: fuori da questa modifica, come da domanda.

## Rilievi

### 1. ALTO: la pagina dice che il prodotto è disponibile oggi, i documenti del progetto dicono che non lo è

- **Dove:** `index.html` riga 324 (pill dell'eroe `<b>Now on AWS</b>`), riga 562 ("For teams that want long tests in CI this week."), riga 565 ("Launch from AWS Marketplace in your account").
- **Prova:**
  - `docs/rtl-fpga/vendita/landing/TESTI.md` righe 101-102, il testo di partenza della landing: "Fenvix non è ancora disponibile. Non raccogliamo contatti finché il numero della fase 4 non è misurato."
  - `docs/rtl-fpga/PIANO-v3.md` righe 159-161: la fase 4 ("numero vero contro il miglior Verilator") è ancora da fare, con costo stimato e tetto da approvare. La scheda Marketplace non esiste ancora: `TESTI.md` riga 99 dice "Prezzo: sul Marketplace AWS ... da decidere".
  - Con il push su `main` la pagina va in produzione su fenvix.dev. Un visitatore legge "Now on AWS" e "this week", cerca Fenvix su AWS Marketplace e non lo trova.
- **Perché è serio:** è un'affermazione di fatto sullo stato del prodotto, non una scelta di stile. È falsa oggi ed è pubblica. Non è il problema delle etichette MISURATO/STIMATO, che la domanda esclude: si corregge senza mostrare fasi o etichette.
- **Correzione (piccola):** sostituire "Now on AWS" con una frase che non dica "disponibile", per esempio "Built for AWS EC2 F2" o "Coming to AWS Marketplace". Togliere "this week" alla riga 562. Alla riga 565 scrivere "From AWS Marketplace, in your account" senza il verbo "Launch" all'imperativo, oppure al futuro.

### 2. BASSO: il menu mobile non si chiude con Esc

- **Dove:** `index.html` righe 616-617 (gestori del menu): non c'è nessun gestore per `keydown`.
- **Prova:** Playwright a 390: clic su `#menu`, poi `keyboard.press('Escape')`, poi `nav.className` → `"solid open"`. Il menu resta aperto.
- **Correzione:** `addEventListener('keydown', e => { if (e.key === 'Escape' && nav.classList.contains('open')) menu.click(); });`

## Nota per il push (non è un rilievo)

`site/vendor/` è ancora non tracciato (`?? site/vendor/`). Il commit deve includerlo: senza, su Vercel `/site/vendor/*.js` dà 404 e la pagina resta senza icone e senza animazioni GSAP.

## Verdetto

**NON PULITO.** 1 rilievo ALTO provato (1), 1 BASSO (2). Zero CRITICO, zero MEDIO. Build, file, licenze, segreti, errori JS, larghezze, animazione del chip (si ferma fuori schermo), movimento ridotto e menu mobile sono a posto.
