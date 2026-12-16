# gstack `design-review`: linee animate di sfondo (Hero e CTA finale), giro 2

Data: 16/12/2026. Revisione in sola lettura: non ho modificato nessun file del repo.
Cosa ho rivisto: il diff `/tmp/thin.diff` (repo `/home/claude/fenvix-landing`, `index.html`). `dist/index.html` è identico byte per byte (`cmp index.html dist/index.html` → SAME).
Pagina servita: http://localhost:8765, con Playwright (`/opt/node-tools/node_modules/playwright`) e i font girati su copie locali come in `/tmp/thin.js`.

## Esito

**PULITO**: nessun rilievo CRITICO o ALTO dimostrato. Ci sono 2 rilievi BASSO (estetici, con prova) e una nota per il mobile che non è un difetto.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** tutte le misure qui sotto le ho rifatte io in questo giro, sulla pagina servita, a 1440, 1024, 768, 390 e 360 px. Ho seguito un ciclo completo di 21,5 s con orologio controllato. Ogni fotogramma è catturato due volte, con e senza `.chip`, e confrontato pixel per pixel. Ho controllato anche prefers-reduced-motion, gli errori JS e il comportamento fuori schermo.
- **Non verificato:**
  - Safari e Firefox: ho usato solo Chromium headless.
  - Schermi con DPR 3: il canvas si ferma a DPR 2.
  - Il ridimensionamento della finestra a metà ciclo.
  - L'effetto su una persona vera (quanto è "delicato"): l'ho giudicato solo dai numeri e dagli screenshot.

## Passi della skill: eseguiti e saltati (con il motivo)

| Passo | Stato |
|---|---|
| Preambolo, `gstack-skill-start` | eseguito (`SKILL_START_PROTO: 1`). Ho saltato le domande sull'aggiornamento di gstack (1.111.7 → 1.112.0) e sulla telemetria: sono un sotto-agente senza AskUserQuestion, e aggiornare toccherebbe la macchina (CLAUDE.md, Autorizzazione punto 4). |
| Albero di lavoro pulito | `git status` mostra `M index.html`. Ho saltato il commit e lo stash perché la revisione è in sola lettura e non c'è un ciclo di correzioni. |
| Browser Aside | non c'è (`aside` assente). Anche il fallback `$B` dice NEEDS_SETUP, e costruirlo cambierebbe la macchina. Ho usato **Playwright/Chromium** come motore, come chiesto. |
| Designer `$D` (mockup) | DESIGN_NOT_AVAILABLE: saltato. |
| Detector impeccable | IMPECCABLE_NOT_AVAILABLE: saltato, nessuna proposta di installazione. |
| Learnings | `cross_project_learnings` non impostato, nessuna domanda (sotto-agente). Nessun learning trovato. |
| Fase 1 (prima impressione), Fase 3 (screenshot desktop e mobile) | eseguite: ho letto gli screenshot in `/tmp/shots/thin-*` e `/tmp/dr-lines2/`. |
| Fase 2 (`gstack-design-measure.ts`) | saltata: richiede Aside o `$B`, e nessuno dei due c'è. Token letti dal `:root` (`--paper:#fff`, `--ink:#0F1A1F`, `--line:#E1E6E6`). |
| Sezione craft-audit (pagina Persuade): `gstack-design-lint` | eseguita su `dist/index.html`. Nessun rilievo cade sulle righe del diff (95-98 e 659-762). Le righe 93 e 99 sono codice vecchio, fuori dalla modifica. |
| Categoria 7 (motion), con `sections/motion-review.md` | eseguita (vedi sotto). |
| Voci esterne (`sections/outside-voices.md`) | **non disponibili**: Codex non è installato, e questo sotto-agente non ha uno strumento per lanciare un'altra istanza di Claude. Per CLAUDE.md, il revisore esterno indipendente lo deve lanciare chi mi ha chiamato. |
| Fasi 8-9 (correzioni) e Fase 11 (TODOS) | saltate: la revisione è in sola lettura. |
| Baseline | scritta in `/root/.gstack/projects/Mircoguidetti-fenvix-landing/designs/design-audit-20261216/design-baseline.json`. |

## Requisiti del fondatore: soddisfatti?

| Requisito | Esito | Prova |
|---|---|---|
| Linee sottili, un solo colore neutro molto tenue | **Sì** | Larghezza 1 px a tutti i livelli (`w:[1,1,1,1]`). Colore sempre `rgb(15,26,31)` (l'ink) con alpha .075, e .12 mentre la linea si disegna. Scarto misurato tra pixel con linea e senza linea, a linea ferma: mediana 9-18 su 255, p95 18-35. Su sfondo bianco una linea ferma è circa `rgb(237,238,238)`. |
| Niente linee blu | **Sì** | Il massimo di (B−R) sui pixel delle linee è 3-5 a ogni larghezza (`analyze.py`, riga "max(b-r)"): grigio neutro, non blu. |
| Niente blocchi grigi, niente punti sparsi | **Sì** | Ho applicato un'erosione 3×3 (5×5 a DPR 2) alla maschera delle linee, su tutti i 43 fotogrammi e tutte le larghezze: 0 pixel "spessi". Ci sono solo tratti di 1 px, nessun punto o rettangolo pieno. Nel codice `blocks:0` e `plain:true` saltano blocchi, vias e punte. |
| Poche linee | **Sì** | A linea ferma: desktop 7-10 tracciati per vista, che coprono lo 0,4-0,5% dei pixel; 390/360 px: 1-2 tracciati, 0,1-0,3% dei pixel. |
| Lontane dal testo (titolo, sottotitolo, bottoni, pill, comando) | **Sì** | Distanza minima tra un pixel di linea che scurisce e il riquadro visibile più vicino, su tutto il ciclo: hero 33,8 px (1440), 49,8 px (1024), 43 px (768), 70,4 px (390), 50,7 px (360). CTA: 48,1 / 67 / 32 / 49,8 / 49,5 px. Con riduzione del movimento: da 44 a 76 px. In nessun fotogramma un pixel di linea cade dentro un riquadro di testo. |
| Lontane dalla navbar in alto | **Sì** | Nella fascia y<84 dell'hero ci sono 0 pixel di linea in tutti i fotogrammi. La linea più alta parte a y=130 (1440) e y=104 (768), mentre la nav è alta circa 68 px. |
| Costruzione del chip strato per strato, lenta e sottile | **Sì** | I pixel di linea per fotogramma crescono a gradini (per esempio a 390 px: 82 → 538 → 996 → 1588 → 1974 → 2264 → 2548 → 2700). Restano fermi circa 5 s, poi svaniscono in 2,4 s fino a ~0. Il ciclo dura 20,8 s, ogni strato parte 2,8 s dopo il precedente e ogni tracciato si disegna in 3,2 s. Tra un ciclo e l'altro non ci sono salti: si riparte da 0 pixel. |
| Funziona su desktop e mobile, anche a 360 px | **Sì** | Linee presenti e nessun errore a 1440, 1024, 768, 390 e 360 px (vedi la nota per il mobile qui sotto). |
| Rispetta prefers-reduced-motion | **Sì** | Con `reducedMotion:'reduce'`: 0 chiamate di disegno (`clearRect`) in 2 s su hero e CTA. Le linee restano disegnate ferme (hchip 5770 px, fchip 4533 px a 1440). |
| Nessun errore JS | **Sì** | `pageerror`, console error e warning: `[]` in tutte le esecuzioni (5 larghezze, con e senza riduzione del movimento). |
| Nessuna animazione fuori schermo | **Sì** | Contando `clearRect` per canvas: hero visibile 120 in 2 s; a metà pagina, con hero e CTA fuori vista, hchip 0 e fchip 0 in 3 s; CTA visibile fchip 118-120 e hchip 0 in 2 s. Stessi risultati a 1440 e a 360. |

## Rilievi

### BASSO-1: le linee toccano il bordo sinistro della finestra ma si fermano 10 px prima del bordo destro

- **Cosa ho visto:** a 1440 px, nel fotogramma a linea ferma (n. 24), ci sono 422 pixel di linea (hero) e 346 (CTA) nelle colonne x ≤ 1. Nelle colonne x ≥ 1438 ce ne sono 0.
- **Comando:** script Python su `/tmp/dr-lines2/out/{hero,cta}-d-24-{on,off}.png`, output `hero cols x<=1 px: 422  x>=1438: 0` e `cta cols x<=1 px: 346  x>=1438: 0`.
- **Nello screenshot:** in `/tmp/shots/thin-d-cta.png` c'è una verticale su x=0 tra y≈345 e y≈655, che si legge come un bordo della pagina. A destra la griglia finisce a 1430 px (`cols = floor(1440/26) = 55`, 55×26 = 1430), quindi il disegno non è simmetrico.
- **Effetto:** solo estetico, non viola nessun requisito.
- **Correzione possibile:** centrare la griglia, con uno scarto di `(W - cols*P)/2`, oppure togliere i tracciati che stanno sulla riga o colonna 0 e sull'ultima.

### BASSO-2: mentre si disegna, la linea è circa il doppio più scura di quando è ferma

- **Cosa ho visto:** a 1440 px, nel fotogramma 12 (strati che si stanno disegnando) lo scarto dei pixel di linea ha p95 35 e massimo 68 (hero), p95 29 e massimo 47 (CTA). Nel fotogramma 24 (linee ferme) il p95 è 18-19.
- **Causa:** sulla linea base (.075) si sovrappone il tratto "hot" (.12). Il massimo 68 cade dove due tratti in disegno si incrociano.
- **Effetto:** il colore resta lo stesso (neutro) e il requisito "un solo colore" è rispettato. Per un attimo, però, il tratto in disegno è meno "molto tenue" di quello fermo.
- **Correzione possibile:** se il fondatore vuole una tenuità costante, mettere `hot` uguale a `layer[0]`, oppure `hotA` a circa .4.

### Nota (non è un difetto): sul telefono la costruzione si vede poco

A 390 e 360 px le zone libere lontane dal testo sono solo una fascia di circa 50-90 px sotto i bottoni (hero) e sopra il titolo (CTA). Per questo si vedono 1-2 tracciati e la crescita strato per strato si nota appena (`/tmp/dr-lines2/out/hero-s-24-on.png`, `/tmp/shots/thin-m-cta.png`). È la conseguenza diretta dei requisiti "poche linee, lontane dal testo", quindi non lo conto come rilievo. Lo segnalo perché il fondatore decida se gli va bene così.

## Motion (categoria 7, tabella di `motion-review.md`)

- Scopo dell'animazione: atmosfera ("costruzione del chip"). Si avvia da sola, non dipende da tocchi o clic, quindi i controlli "Gate", "Pointer" e "Interrupt" non si applicano.
- Proprietà: è un disegno su canvas, non c'è layout animato.
- Riduzione del movimento: rispettata (immagine ferma, 0 fotogrammi).
- Pausa fuori schermo: rispettata (IntersectionObserver).
- Nessuna riga della tabella risulta violata. Verdetto motion: **Approve**.

## Prove: comandi ed esecuzioni (da rifare)

- `node /tmp/dr-lines2/measure.js hero|cta`: 1440, 390 e 360 px; 43 fotogrammi ogni 0,5 s, con e senza canvas. Poi `python3 /tmp/dr-lines2/analyze.py hero|cta` e `hits.py`.
- `node /tmp/dr-lines2/measure_t.js hero|cta` per 768 e 1024 px, poi `analyze_t.py`.
- Distanza minima dal testo: lo script Python della sezione 3 di questo giro. Esclude i link nascosti del menu a tendina (riquadri `A` senza testo), che sono invisibili. Conta solo i pixel che **scuriscono**, perché un pixel fisso al bordo della pill (899,169), più chiaro di 3 livelli in tutti i fotogrammi, è un artefatto di composizione e non una linea.
- `node /tmp/dr-lines2/offscreen.js`: conteggio di `clearRect` per canvas, errori JS, riduzione del movimento.
- `node /tmp/dr-lines2/rmdist.js`: distanze con riduzione del movimento.
- Nota sul metodo: nei fotogrammi 0-2 (≤1,5 s) la differenza con e senza canvas include l'entrata GSAP del testo, che non è controllata dall'orologio. Per questo `analyze.py` li esclude (`i<3`), e li ho esclusi anche io.

## Riassunto

- Rilievi: CRITICO 0, ALTO 0, MEDIO 0, BASSO 2.
- Correzioni applicate: 0 (revisione in sola lettura).
- Detector: non installato.
- Revisore esterno: **non eseguito da questo sotto-agente** (Codex assente, nessuno strumento per avviare un'altra istanza di Claude). Va lanciato da chi mi ha chiamato prima di considerare il passo finito.
