# 11b · Revisore esterno indipendente, hero in filigrana, giro 2 (23/12/2026)

## Verdetto: PULITO
Zero critici, zero alti, zero medi. Due rilievi BASSI, tutti e due provati. La home regge.

Ho letto solo i file della pagina, il README e il diff da `f91ffa8d`, non gli altri rapporti in `gstack/`.
Script e schermate in `/tmp/rev11b` (cartella temporanea).

## Rilievi

### 1. BASSO: su telefono una linea finisce a metà pagina
- **Dove:** `js/chip.js:90`, linea `[5, 24, 0, 1, 3, -2, 8, .3]` (il tratto esterno è lungo solo 8).
- **Prova:** a 390x760, ad apertura finita, la linea in basso a destra si interrompe nel bianco circa al punto (283, 713),
  107 px prima del bordo destro e 47 px prima del fondo. Schermate `g-orig.png` e `g-zoom.png`. Il calcolo delle estremità
  (`ends.py`) dà lo stesso a 390x844 e 360x640. Il README dice che le linee "arrivano dai lati": questa nasce nel vuoto.
- **Non succede** a 1024x640, 1366x768, 1920x1080 e 1920x800. Su tablet verticale (768x1024) il calcolo trova tre estremità
  dentro la pagina: questa, `[0, 21, ...]` e `[24, 5, ...]`; a 1080x1500 solo questa.
- **Correzione:** portare 8 a 16. Calcolo rifatto: nessuna estremità in pagina ai tre formati telefono. Provata anche nella
  pagina, sostituendo il file solo nel browser di prova (`g-far.png`).

### 2. BASSO: il chip sparisce se la scheda grafica si perde di nuovo appena ripresa
- **Dove:** `js/chip.js:277` e `js/track.js:77-81`.
- **Prova:** 3 perdite del contesto WebGL con 250 ms fra ripresa e perdita successiva. Errore `Cannot read properties of null
  (reading 'trim')`, poi centinaia di avvisi "Feedback loop" e chip vuoto fino al ricaricamento: accanto a "It starts with your
  chip" resta un riquadro bianco (`g-orig-3xb.png`). Non compare nemmeno l'immagine di riserva.
- **Perché è basso:** con pause di 1 s e 2,5 s il chip torna sempre, e torna anche dopo una perdita sola a 0, 60, 150, 300 e
  600 ms dalla creazione. Serve una sequenza forzata. C'era già in `f91ffa8d` (stessa prova, stesso errore): non viene da
  questa modifica.
- **Causa:** three.js si ferma a metà del disegno delle ombre e continua poi a disegnare lì invece che sulla pagina.
- **Correzione:** prima di `renderer.render(scene, cam)` aggiungere `renderer.setRenderTarget(null)`. Provata nello stesso
  modo: stessa sequenza, il chip torna e gli avvisi sono zero (`g-rt-3xb.png`). Il primo errore in console resta.

## Cosa ho provato e regge
- **Apertura** su computer (1024x640) e telefono (390x760): completa. Scorrendo a metà accelera; tornando su è intera.
- **Scorrimento** di tutta la pagina avanti e indietro, e 14 salti veloci cima-fondo: stato finale giusto, zero errori.
- **Link interni** `#how`, `#speed`, `#ci`, `#pricing`, computer e telefono: si arriva sulla sezione giusta. Risalendo, da
  `#how` (e da `#speed` su computer) il chip è già pronto, dalle altre l'apertura parte e si completa (a 2,5 s era ancora in corso, come previsto).
- **Pulsanti della hero** mentre si scorre: cliccabili finché si vedono. Sotto il 30% di opacità non prendono più il tocco.
- **Menu**, "Compiler" dal menu, Indietro, ricarica: giusti. Cursore delle ore a 2, 3, 5, 12 e 24: conti coerenti.
- **Tastiera:** 12 Tab di fila, il fuoco è sempre su un elemento visibile. La hero torna visibile quando ci si entra.
- **Rotazione e misure:** 18 formati da 320x568 a 1920x800. Nessuno scorrimento di lato.
- **"Riduci movimento":** immagine finale subito, un disegno fermo per ogni didascalia.
- **Senza WebGL, senza JavaScript, e bloccando uno alla volta** three.js, `chip.js`, `track.js`, `page.js`, GSAP: testo e
  pulsanti ci sono sempre. Al posto del chip compare l'immagine fissa; senza GSAP il chip 3D resta.
- **Contesto WebGL perso e ripreso** durante l'apertura, nella hero, alle didascalie 1 e 3, alla CI, con rotazione nel
  frattempo e con "riduci movimento": sempre recuperato.
- **three.js in ritardo di 5 s:** testo subito leggibile, il chip entra al punto giusto.
- **Caratteri veri** (Archivo, JetBrains Mono) a 1280x720, 390x760 e 320x568: impaginazione a posto.

## Cosa NON ho verificato
- Fluidità: qui il 3D gira via software, non si può giudicare.
- Safari, Firefox e telefoni veri: ho usato solo Chromium. Le prove "telefono" sono emulate.
- Quasi tutte le prove girano con i caratteri di riserva (Google Fonts bloccato apposta per velocità).
