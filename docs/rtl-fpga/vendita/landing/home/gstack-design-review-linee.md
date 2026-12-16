# gstack `design-review` — linee animate di sfondo (Hero e CTA finale)

Data: 16/12/2026. Oggetto: `/tmp/thin.diff` (repo `/home/claude/fenvix-landing`, `index.html`), servito da `http://localhost:8765/` (`dist/index.html`: stesso codice JS e stessa maschera CSS del diff, verificato con `diff` delle due funzioni `chipBuild` → identiche).

## Cosa ha verificato / cosa NON ha verificato

- Verificato (con misure sul render): colore e intensità delle linee, assenza di blocchi e puntini, distanza linee–testo per 40 istanti su un ciclo intero (hero e CTA, desktop 1440×900 DPR 1 e mobile 390×844 DPR 2), comportamento con `prefers-reduced-motion: reduce`, costruzione a strati nel tempo.
- NON verificato: browser reali diversi da Chromium headless (Safari/iOS non provati); tablet 768; costo CPU dell'animazione; resto della pagina fuori dal diff.
- Revisore esterno della skill: **non disponibile** (vedi sezione "Voci esterne").

## Metodo (riproducibile)

Script in `/tmp/dr-lines/` (fuori dal repo; nessun file del repo modificato):
- `measure.js`: Playwright 1.63 con orologio finto (`page.clock`), 43 istanti a passo 0,5 s (≈21 s, un ciclo intero). Per ogni istante due screenshot identici, il secondo con `.chip{visibility:hidden}`: la differenza è **esattamente** quello che le linee aggiungono a schermo (maschera CSS compresa). Font Google instradati in locale come in `/tmp/thin.js`.
- `analyze.py`, `hits.py`, `crop.py`: contano i pixel di linea (differenza ≥ 3 o ≥ 8 su 255, solo dove il fondo è bianco ≥ 240) dentro i rettangoli di testo e bottoni, distanza minima, colore; ritagli con le linee evidenziate in rosso.
- `reduce.js`: `reducedMotion:'reduce'`, hash dei pixel del canvas a 1,5 s e 6,5 s.
- I primi 3 istanti (< 1,7 s) sono esclusi dalle misure: contengono l'animazione d'ingresso dei testi, che falserebbe la differenza.

Prove in `/tmp/dr-lines/out/` e `/tmp/dr-lines/rm/`; copie dei ritagli in `/root/.gstack/projects/Mircoguidetti-fenvix-landing/designs/design-audit-20261216/screenshots/`.

## Rilievi (solo seri e provati)

### R1 — ALTO — Su mobile le linee passano sopra e accanto a titolo, sottotitolo e pill (Hero e CTA), anche con reduced-motion

Prova:
- `python3 -I hits.py hero 8` (soglia: differenza ≥ 8/255, cioè linea visibile), mobile:
  - box titolo "Simulate your SoC 4x faster…": fino a **809 px** di linea in un fotogramma (t≈7,2 s), intensità max 38;
  - box sottotitolo "Cycle-accurate…": **326 px** (t≈7,7 s), max 28;
  - pill "Built for AWS F2": 44 px.
- `python3 -I hits.py cta 8`, mobile: titolo "Find the bug before…" **490 px**, sottotitolo "Run your longest tests…" **285 px**.
- Distanza minima linea–testo su mobile: **0,0 px** per pill, titolo e sottotitolo (hero) e per titolo e sottotitolo (CTA); "Read the docs" 5,9 px. Su desktop, per confronto, il titolo è a 23,7 px e il sottotitolo a 90,6 px.
- Ritagli: `out/m-sub-f14.png` (una linea verticale passa sotto la "r" di "faster" nel sottotitolo), `out/m-h1-f13.png` (linee che corrono lungo "4x" e la fine di "AWS FPGAs."), `out/m-cta-f39.png` (linea orizzontale che arriva alla "F" di "FPGAs" e tratto sopra la "F" di "Find").
- Con reduced-motion il fotogramma fermo mostra lo stesso difetto in modo **permanente**: `rm/m-a.png` (linea verticale che attraversa "faster" a x≈364 CSS px; linee a sinistra lungo titolo e pill).

Causa (calcolo dai valori del diff): la zona pulita della maschera è un'ellisse in percentuale del riquadro (`ellipse 62% 58%`, trasparente fino al 55%). A 390 px di larghezza la zona pulita va da x≈62 a x≈328, mentre il testo occupa x 20–370. Esempio a x=364 al centro: distanza normalizzata (364−195)/(0,62·390)=0,70 → la linea passa al (0,70−0,55)/0,45 = 33% della sua intensità, proprio sopra il testo.

Requisito violato: "poche linee, lontane dal testo, titolo, sottotitolo e bottoni puliti" e "funziona su mobile".

Correzione proposta (non applicata, come richiesto): sotto ~700 px di larghezza non disegnare linee nella fascia verticale del testo (es. canvas limitato alle sole bande sopra la pill e sotto i bottoni, oppure maschera con zona pulita in px e non in %: es. `linear-gradient` verticale che azzera la fascia dal top della pill al fondo dei bottoni). Tenere le linee solo ai lati non basta su mobile, perché il testo arriva a 20 px dal bordo: serve la banda verticale.

### R2 — MEDIO — Su desktop le linee dell'Hero passano dietro la barra di navigazione (logo e "Product") e toccano il bottone "Get started" in alto

Prova:
- `hits.py hero 8`, desktop: box logo "FENVIX" fino a **105 px** di linea (intensità max 31), box "Product" 60 px (max 18).
- Ritaglio `out/d-nav-f16.png`: una linea a rettangolo attraversa "NVIX" del logo.
- Screenshot forniti `thin-d-6000.png` e `thin-d-12000.png`: linea verticale a x≈1196 attaccata al bordo sinistro del bottone "Get started" della nav (bottone da x=1198, misurato con `getBoundingClientRect`).

Causa: il canvas copre tutto l'Hero, compresa la fascia della nav trasparente; la maschera ellittica lascia la fascia alta a piena intensità. Il contenuto centrale su desktop invece è pulito (titolo ≥ 23,7 px, sottotitolo ≥ 90 px, bottoni ≥ 54 px).

Correzione proposta: azzerare la maschera nei primi ~80 px dell'Hero (altezza della nav), es. combinando la maschera radiale con un `linear-gradient(to bottom, transparent 80px, #000 140px)`.

### R3 — BASSO — Su desktop una linea arriva a 1,6 px dal comando `$ fenvix run …` / icona copia

Prova: distanza minima 1,6 px all'istante 42; ritaglio `out/d-cmd-f42.png` (linea verticale che scende dall'altezza dell'icona copia). Intensità bassa; si risolve con la stessa fascia pulita di R1 estesa al comando.

### R4 — BASSO — Spessore e intensità diversi tra desktop e mobile

Prova:
- Desktop DPR 1, profilo orizzontale a y=600 dell'istante 30: pixel di linea a x=1169 **e** 1170 (e 1325 e 1326) con differenza 2 e 3: ogni linea da 1 px è disegnata su 2 pixel a metà intensità (coordinate intere senza +0,5), quindi leggermente sfocata.
- Intensità (differenza dal fondo, percentili p50/p90/p99/max): hero desktop 6/14/24/47, hero mobile 10/25/51/79; CTA desktop 6/15/25/47, CTA mobile 10/30/51/51. Su mobile la linea è nitida e circa **il doppio più scura** che su desktop.

Effetto: su desktop la linea è più "sfumata" del voluto; su mobile meno "molto tenue" che su desktop. Correzione: disegnare a mezzo pixel (`x*P + .5`) e, se si vuole la stessa tenuità, ridurre l'alpha su DPR ≥ 2 (es. 0,05 invece di 0,075).

## Requisiti del fondatore

| Requisito | Esito | Prova |
|---|---|---|
| Linee sottili e delicate | Sì (con nota R4) | 1 px CSS; nessun quadrato pieno 4×4 px nei 40 istanti; desktop leggermente sfocato |
| Un solo colore neutro molto tenue | Sì | un solo inchiostro `rgba(15,26,31)` a 0,075 (linea ferma) e 0,16 (tratto mentre si disegna); sui pixel di linea blu−rosso ≤ 3 (desktop) e ≤ 5 (mobile); p90 dell'intensità 14–30 su 255 |
| Niente linee blu | Sì | stesso dato: blu−rosso ≤ 5 |
| Niente blocchi grigi | Sì | `blocks:0`; 0 quadrati pieni 4×4 px in hero e CTA, desktop e mobile |
| Niente puntini sparsi | Sì | `plain:true` salta puntini e via; stessa misura: 0 quadrati pieni |
| Poche linee | Sì | pixel di linea mediani: 0,48% dello schermo desktop, 0,28% mobile |
| Lontane dal testo | **Desktop: sì per il contenuto, no per la nav (R2). Mobile: no (R1)** | distanze sopra |
| Costruzione a strati, lenta e discreta | Sì | pixel di linea crescono a gradini per ~11 s (1080 → 10145 su desktop), restano ~3 s, svaniscono in ~2 s, poi ricominciano (ciclo da codice 20,8 s) |
| Desktop e mobile | Parziale | mobile non rispetta "lontane dal testo" (R1) |
| prefers-reduced-motion | Sì (con nota) | canvas identico a 1,5 s e 6,5 s (hash e conteggio 23112/10840 pixel uguali, 0 pixel cambiati a schermo); viene mostrato un fotogramma fermo completo, che però su mobile ha il difetto R1 |

## Voti della skill (solo per questa modifica)

- Classificazione: PERSUADE (landing). Prima impressione desktop: le linee restano ai margini, il titolo è il primo punto di attenzione, poi il bottone "Get started", poi il comando; le linee non competono. Su mobile la linea che taglia "faster" è il primo dettaglio "sporco" che si nota.
- Categoria 7 (Motion), tabella motion: Purpose = atmosfera (orient); Properties: canvas, non transizioni CSS; Reduced motion: rispettato (nessun movimento). Nessuna violazione "feel-breaking".
- Categoria 1 (Gerarchia): un rilievo ALTO (R1) → da A a B; R2 MEDIO → B−.
- AI slop: le linee a griglia sono vicine al motivo `[codex-grid-background]` del catalogo (nota polish, non voto): qui sono poche, rade e animate con un senso (chip a strati), quindi non le segno come slop.

## Voci esterne (outside voices)

- Codex: non installato (`command -v codex` → nulla).
- Seconda istanza Claude: lanciata con `claude -p` e il solo prompt "file + domanda" (`/tmp/dr-lines/outside-prompt.txt`): **fallita**, "Authentication error · Claude Code isn't signed in inside this container". In questo agente non c'è uno strumento per lanciare sotto-agenti.
- `outside_status: unavailable`. Secondo CLAUDE.md questo passo **non è finito** finché un revisore esterno indipendente non lo rilegge: lo deve lanciare la sessione principale.

## Passi della skill saltati e perché

- Controllo "albero pulito": l'albero è sporco perché la modifica in revisione non è committata; per istruzione non si toccano i file del repo, quindi niente commit/stash e **nessun ciclo di correzione (fasi 7–9)**: revisione in sola lettura.
- Browser Aside: assente (`NEEDS_ASIDE`). Browser `$B` di gstack: non compilato (`NEEDS_SETUP`); la compilazione richiede un sì, quindi ho guidato Chromium direttamente con Playwright.
- Fase 2 (`gstack-design-measure.ts`): richiede Aside o `$B`; saltata.
- Designer (`$D`, mockup): non installato; saltato.
- Rilevatore impeccable: non installato; l'offerta d'installazione richiede una domanda all'utente, non posta (agente lanciato da un'altra sessione).
- Domande di aggiornamento gstack e telemetria: rimandate (nessun canale per chiedere); telemetria resta spenta.
- Lint della pagina (`gstack-design-lint index.html`): eseguito; nessuna riga riguarda canvas o linee (l'unica riga "motion" è `ungated-hover-motion` su `.btn:hover`, preesistente e fuori da questo diff).

## Esito

Giro 1 della skill: CRITICO 0, **ALTO 1** (R1), MEDIO 1 (R2), BASSO 2 (R3, R4). **Non pulito**: su mobile le linee passano sopra il testo, nell'Hero e nella CTA, anche con reduced-motion. Desktop: il contenuto centrale è pulito, ma resta il problema della nav (R2). Colore, sottigliezza, niente blu, niente blocchi o puntini, movimento a strati e reduced-motion: rispettati.
