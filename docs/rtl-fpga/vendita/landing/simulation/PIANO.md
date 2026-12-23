# Pagina Simulation: piano e controllo di partenza (23/12/2026)

**Cosa si fa ora:** la prima schermata della pagina Simulation, in bozza privata. Le sezioni sotto si decidono dopo, una alla
volta, con Mirco.

**Cosa vendiamo e a chi:** simulazione RTL ciclo per ciclo su FPGA AWS, nel conto AWS del cliente; per chi progetta e verifica
chip e oggi usa Verilator.

## Cambio di disegno (23/12, 17:29)

Le due trame non sono piaciute: guardandole non si capiva a cosa servivano. **Scartate** (restano nel commit `2742ef7d`). Mirco ha
detto "prova" a questa idea: lo stesso chip che avvia Linux su due schermi grandi in 3D, Verilator e Fenvix, con le stesse
righe. Fenvix finisce e diventa blu mentre Verilator è ancora all'inizio. Sotto, 8 h e 1 h 27 min (8 h / 5,5). Titolo uguale.
Deve capirsi anche da fermo. Com'è fatto: `README.md`. Le sezioni 3 e 4 qui sotto parlano del disegno scartato; 1, 2 e 5 valgono
ancora, con una differenza: ora si usa three.js, copiato dalla home allo stesso commit.

## Deciso da Mirco (23/12), prima versione

- Titolo "Same result. 5.5x faster." Sotto: "Every cycle matches Verilator. You just stop waiting for it."
- Disegno: due trame di linee sottili, una sopra l'altra. Quella di Fenvix si disegna 5,5 volte più in fretta. Quando arriva
  l'altra, combaciano e diventano una sola. Bianco, linee nere, un solo filo blu, delicato.
- Qualità della home, nessun disegno riusato dalla home o da altre pagine. Il numero è 5.5x ovunque.

## 1. Chi scrive cosa

| Cosa | Scrive | Legge |
|---|---|---|
| Questa pagina | solo `docs/rtl-fpga/vendita/landing/simulation/` (cartella nuova) e una pagina privata nuova | la home al commit `c11b83a8` |
| Thread "Modificare la home Opus" | `docs/rtl-fpga/vendita/landing/home-v3-opus/` e la sua pagina privata | - |

- La home è in modifica adesso (da 4x a 5.5x). Quindi si **copia** da un commit fisso solo quello che ogni pagina ha in comune:
  colori, caratteri, pulsanti, menu, logo. Nessun collegamento ai suoi file.
- Il menu copiato dice ancora "4x": qui diventa "5.5x". Le sue voci e i pulsanti portano alla pagina privata della home, alle
  stesse sezioni di oggi; si cambiano quando le altre pagine esistono. Del suo `page.js` si copia solo la parte del menu.
- Il ramo è lo stesso, le cartelle no. Prima del push `git pull --no-rebase` e controllo che nel diff non ci siano segreti; se c'è un conflitto fuori dalla cartella ci si ferma.
- Il repository del sito (`fenvix-landing`) non si tocca.
- I due workflow in `.github/workflows/` partono solo per cartelle di `lab/` elencate: un push qui non li fa partire.

## 2. Dove gira

Pagina statica, senza build. Le prove (Chromium, 4 larghezze, movimento ridotto) durano meno di un minuto nel contenitore:
GitHub Actions non farebbe guadagnare niente. Il disegno deve reggere su un telefono, quindi canvas 2D e non 3D.

## 3. Il disegno

- Una trama è un intreccio di circa 40 fili. Ogni filo corre da sinistra a destra e, a ogni passo, può scambiarsi di posto con il
  vicino. L'intreccio è calcolato **una volta sola** e disegnato due volte: le due trame sono uguali per costruzione, e quando
  si sovrappongono combaciano davvero, non per un trucco grafico.
- Le due trame sono teli visti in leggera prospettiva, uno sopra l'altro. Durate: Fenvix `T/5.5`, Verilator `T`, dalla stessa
  costante (`T` = 8,25 s, quindi 1,5 s per Fenvix). Poi i due teli si vengono incontro.
- Ogni telo è disegnato una volta sola su un canvas suo; l'animazione ne scopre solo la parte nuova e poi sposta i due canvas.
  A teli uniti resta visibile solo quello di Fenvix, che sta sopra: il blu non viene coperto e le linee non si scuriscono.
- Il filo blu sta solo nel telo di Fenvix; a telo unico ne resta uno.
- Diverso dalla home: lì ci sono chip 3D, tracciati ad angolo retto, onde digitali e barre del tempo. Qui curve intrecciate.
- Una volta per caricamento. Con "riduci movimento": subito il telo unico finito. Senza JavaScript: titolo, testo e pulsanti.
- Fuori vista o scheda nascosta: il disegno si ferma.

## 4. Casi da provare

| Caso | Atteso |
|---|---|
| 1440, 768, 390, 360 px | niente scorrimento laterale, titolo e disegno non si coprono |
| Rapporto dei tempi | tempo Verilator / tempo Fenvix = 5,5 ± 0,1, sull'orologio dell'animazione |
| Trame unite | sullo schermo i due canvas hanno la stessa posizione e gli stessi pixel pieni (differenza 0); prima dell'unione no |
| Filo blu | a teli uniti si vede, e il telo di Verilator è nascosto |
| Fluidità, 390 px, CPU rallentata 4 volte | fotogramma mediano sotto 20 ms, altrimenti Piano B |
| Senza JavaScript | titolo, testo, pulsanti e menu; nessun riquadro vuoto |
| Fuori vista o scheda nascosta | l'orologio dell'animazione si ferma |
| Menu e pulsanti | nessun link morto; menu apribile da tastiera e da telefono |
| Movimento ridotto | un fotogramma fermo, trama unica |
| Ridimensionamento durante l'animazione | si ridisegna senza ripartire |
| Errori in console | 0 |
| "4x" o "5x" da soli in tutto l'HTML (`(?<![\d.])[45]x\b`) | 0 |

## 5. Fuori da questo passo

Sezioni sotto la prima schermata; messa online; modifica del menu della home (lo fa il suo thread); revisione completa di
grafica e codice (gstack e revisore esterno): la bozza si mostra prima, come per la home, e il giro completo si fa sulla
versione scelta da Mirco. Fino ad allora la schermata è una bozza, non un lavoro finito.

**Piano B:** se il disegno in prospettiva non resta delicato o è lento su telefono, teli piatti con la stessa trama.

## 6. Esito del controllo (23/12)

gstack `plan-eng-review` e revisore esterno: **può partire** per tutti e due, 0 critici e 0 alti. Medi e bassi corretti qui sopra.
Rapporti: `gstack/01-plan-eng-review.md`, `gstack/01b-revisore-esterno.md`.
