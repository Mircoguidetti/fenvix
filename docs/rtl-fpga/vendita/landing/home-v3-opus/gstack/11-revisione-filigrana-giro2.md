# 11 · Secondo giro: design review e revisione del codice (23/12/2026)

**Verdetto: PULITO.** CRITICI 0, ALTI 0, MEDI 0, BASSI 3.

- **Skill gstack, solo rapporto:** `design-review`, poi `review` con checklist e specialisti applicati da me uno dopo l'altro (prestazioni,
  manutenzione, semplificazione, affidabilità, test, trasversale). Senza materia: API, migrazioni, macchine a stati, sicurezza.
- **Base del confronto:** `git diff 83607f9c` sulla cartella. Nessun file della pagina toccato. Prove e immagini in `/tmp/rev11a`.
- **Metodo:** pagina vera su `localhost:8101`, Chromium con 3D via software. Il revisore esterno va contato a parte.
- **Voti:** design A-, "sembra fatto da un'AI" A.

## 1. I rilievi del primo giro

| Rilievo | Esito | Prova |
|---|---|---|
| 10 A1, 10b A1: riquadro bianco su "The answer comes back..." | corretto | aperta su `#pricing`, `#ci`, `#speed` e risalita, a 390x844 e 820x1180: a +200, +60, +10 e -60 px in primo piano c'è sempre `speed` (24 casi su 24) |
| 10 M1, 10b M2, 10c 1: pulsanti invisibili cliccabili | corretto | 390x844: opacità 0,21 a 177 px, il tocco non li prende più. 1440x700: lo stesso da 343 px |
| 10 M2, 10b M1: 3D perso, testi spariti | corretto | perso nella hero, alla didascalia 3 e su Pricing, a 390 e 1440: titolo e didascalie leggibili, c'è l'immagine fissa; al ripristino il 3D riparte. Resta il BASSO 2 |
| 10b M3: didascalie coperte con three.js lento | corretto | three.js in ritardo di 7 s: a 100, 150 e 300 px ci sono titolo e testo; poi il chip arriva |
| 10 B1: primo titolo tagliato | corretto | da 60 a 170 px di scorrimento il bordo ora è sfumato (`m9.png`) |
| 10 B2, 10b B3: testo dietro la barra | accettato | barra al 99,6%, scelta voluta; negli scatti il testo non si nota |
| 10b B1: README, immagine di riserva | corretto | `README.md:16` |
| 10b B2, 10c 5: commenti vecchi, nomi inutili | corretto | ricerca: `open`, `c.board`, `id="panel"` non ci sono più; i due commenti sono giusti |
| 10c 2: fuoco su un pulsante invisibile | corretto | Maiusc+Tab dal cursore: "Read the docs" ha opacità 1 e bordo blu. Resta il BASSO 1 |
| 10c 3: `page.js` non si scarica | corretto | niente riquadri vuoti e niente pulsante del menu che non funziona. Resta il BASSO 3 |
| 10c 4: logo schiacciato a 320 px | corretto | 20x20 px a 320, 340, 360 e 390, nessuno scorrimento di lato |

## 2. Rilievi nuovi

### BASSO 1. Con la tastiera, su schermi stretti, il paragrafo della hero finisce sopra il chip a colori
- **Dove:** `css/site.css:83`, nato con la correzione del fuoco: riaccende tutta la hero, non solo i pulsanti.
- **Prova:** 390x844, Tab fino a "Get started", poi si scorre senza spostare il fuoco. A 230 px il 27% dei punti dietro al paragrafo ha
  contrasto sotto 4,5:1; a 300 px il 18%, con minimo 1:1 (`g_f_390_300.png`). Con dito e mouse non succede. A 1440 si legge.
- **Correzione (provata su una copia):** in `track.js:42` `hero.style.setProperty('--seen', seen)` al posto di `hero.style.opacity`, e in
  `track.js:77` `removeProperty('--seen')`; nel CSS, al posto della riga 83, `.hero>*{opacity:var(--seen,1)}` e
  `.hero .ctas:has(:focus-visible){opacity:1;pointer-events:auto}`. Restano accesi solo i pulsanti.

### BASSO 2. Su telefono, se il 3D si perde, la pagina si allunga di 388 px e il testo può saltare
- **Dove:** `js/track.js:77` e `:79`: la classe `no3d` mostra `.chip-flat`, che sotto i 900 px occupa posto (`css/site.css:240`).
- **Prova:** 390x844, alla didascalia 3. Con Chromium il testo resta fermo. Senza l'ancoraggio dello scorrimento il titolo passa da 574 a
  962 px, e torna a 574 al ripristino; su Pricing da 88 a 477 px. Secondo i dati di MDN, Safari ha l'ancoraggio solo dalla versione 27.
  Qui l'ho spento a mano: su un iPhone vero non è provato.
- **Correzione (provata su una copia):** alla perdita usare una classe `lost` invece di `no3d`, con `.lost .stage{visibility:hidden}` e
  `@media(min-width:901px){.lost .chip-flat{display:block}}`. Il titolo resta a 574 px prima, durante e dopo. Su telefono, finché il 3D
  non torna, si vede solo il testo.

### BASSO 3. Senza JavaScript, o se `page.js` non arriva, il menu è trasparente e il titolo ci passa sotto
- **Dove:** `css/site.css:50`: lo sfondo della barra arriva solo con la classe `solid`, messa da `js/page.js:15`. C'era già prima.
- **Prova:** `page.js` bloccato, 390x780, scorrimento di 250 px: "simulation," si sovrappone a "FENVIX" (`d_np0_250.png`).
- **Correzione (provata su una copia):** `html:not(.js) nav{background:rgba(255,255,255,.996);border-color:var(--line)}`.

## 3. Cosa ho provato e regge
- **Intorno a `#speed` su telefono** (390x844 e 844x390): 14 posizioni avanti e indietro più 6 salti veloci. Chip, contatore dei cicli,
  barra chiara e scura e titolo sono sempre giusti; il 3D si ferma fuori schermo e riparte al ritorno.
- **3D perso e ripristinato:** anche durante l'apertura, con "riduci movimento" e cambiando larghezza mentre è perso. Tornando su, la hero è intera.
- **Tutta la home a 1440x700 e 390x844:** ogni sezione vista in due punti, nessun testo coperto o tagliato, nessuno scorrimento di lato.
- **Hero e "How it works" a 820x1180, 844x390, 320x640:** pulsanti interi nella prima schermata, chip e didascalie al loro posto.
- **Menu del telefono aperto** (barra tutta bianca): il chip non perde strisce, a 390 e 820.
- **Console:** nessun errore nell'uso normale.
- `gstack-design-lint` segnala soprattutto spaziature fuori dalla scala di 4 px e bianco puro: scelte della pagina, nessuna è un rilievo.

## 4. Non fatto
- Safari, Firefox, telefoni veri e fluidità: qui il 3D gira solo via software.
- Contrasto della hero ferma e menu Product su computer non rimisurati: le correzioni non toccano colori del chip né quel menu.
