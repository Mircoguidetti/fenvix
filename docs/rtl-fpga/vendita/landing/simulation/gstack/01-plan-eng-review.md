# Revisione tecnica del piano Simulation (gstack `plan-eng-review`, giro 1, 23/12/2026)

**PUÒ PARTIRE.** Nessuno scrive in questa cartella e un push qui non fa partire niente.
**PULITO:** 0 CRITICO, 0 ALTO, 4 MEDIO, 4 BASSO. I medi si correggono con righe nel piano, senza cambiare il disegno.

Bersaglio: `../PIANO.md` (r. = riga). Ramo `claude/agenti` a `c11b83a8`, riletto con `git fetch` a fine revisione: nessun commit nuovo.

## Può partire adesso? I controlli
| Domanda | Risposta | Prova |
|---|---|---|
| La cartella è libera? | Sì | `git ls-tree -r origin/claude/agenti .../landing \| grep -ci simulation` → 0; `git log --all` su quella cartella → vuoto |
| Altri rami toccano la landing? | No | 9 rami su origin: solo `claude/agenti` ha file in `vendita/landing` (49), gli altri 0 |
| Il thread della home esce dalla sua cartella? | No, finora | ultimi 8 commit della home: 0 file fuori da `home-v3-opus/`. Il thread è attivo adesso |
| Cosa legge questa pagina? | La home al commit `c11b83a8` | il commit esiste ed è la punta del ramo; quello che la home cambia dopo non arriva qui |
| Un push fa partire GitHub Actions? | No | i due workflow filtrano `lab/rtl-fpga/traduttore-radice/github/*`, `lab/rtl-fpga/verilator-veloce/*` e il proprio file |
| Girare nel contenitore è giusto? | Sì | Chromium c'è; una prova con 2 aperture e 180 fotogrammi: 8 secondi in tutto |

## Rilievi
**M1, MEDIO (9/10). Quando le trame si uniscono, il filo blu può sparire e le linee si ingrossano.** R. 41: "a telo unico ne resta
uno". Il piano non dice quale telo si disegna per ultimo. Prova su canvas con 40 fili uguali, 1440 px:

| Disegno finale | Pixel blu | Inchiostro |
|---|---|---|
| un telo solo | 1.299 | 46.788 |
| Fenvix, poi Verilator sopra | **0** | 63.341 (+35%) |
| Verilator, poi Fenvix sopra | 1.795 | 63.341 (+35%) |

La prova "differenza 0" (§4) passa in tutti e tre. *Correzione:* "a unione finita si disegna solo il telo di Fenvix; durante la
discesa Fenvix sta sopra e l'altro sfuma". In §4: alla fine, pixel uguali a un telo solo.

**M2, MEDIO (8/10). "Lento su telefono" (r. 63) non ha un numero, e §4 non prova la fluidità.** Così il piano B non scatta mai con
certezza. Prova a 390 px, dpr 3, processore rallentato, senza scheda grafica (non è un telefono vero):

| Come si disegna | Rallentato 4x | Rallentato 6x |
|---|---|---|
| tutto da capo a ogni fotogramma | 33 ms (30 al secondo) | 50 ms (20 al secondo) |
| solo i tratti nuovi | 16,7 ms (60 al secondo) | 16,7 ms (60 al secondo) |

*Correzione:* disegnare solo i tratti nuovi, un canvas per telo; nella discesa muovere i due canvas già pronti (questa parte non l'ho
misurata). In §4: "390 px, dpr 3, rallentato 4x: fotogramma mediano sotto 20 ms, altrimenti piano B".

**M3, MEDIO (9/10). Menu e pulsanti copiati non portano da nessuna parte.** R. 24 copia "pulsanti, menu", ma nella home sono ancore
interne: `href="#speed"`, `#compiler`, `#debug`, `#ci`, `#security`, `#pricing` (`index.html` r. 46-72). Qui quelle sezioni non esistono:
il clic non fa niente. Anche apertura del menu e menu da telefono dipendono da `js/page.js` r. 10-36, che il piano non nomina.
*Correzione:* "i link vanno alla pagina privata della home con la stessa ancora; si copia anche la parte menu di `page.js`". In §4: ogni
link ha una destinazione; il menu si apre a 390 px.

**M4, MEDIO (8/10). La revisione è rimandata, ma la regola la vuole a ogni passo.** R. 60-61: "revisione completa di grafica e codice, che
si fa sulla versione scelta da Mirco". `CLAUDE.md`: "Ogni passo passa da gstack, sempre [...] pagine e documenti per Mirko". Per la home è
già successo (4 commit "BOZZA", poi il giro in `07f5930c`), ma non ho trovato la regola scritta. *Correzione:* se l'ha deciso Mirco,
scriverlo con la data; se no, un giro prima di chiamare finita la prima schermata. Mostrare la bozza prima va bene.

**B1, BASSO (9/10). `T` non ha un valore e il "5,5" non ha tolleranza** (r. 39 e §4). Con T = 5,5 s Fenvix dura 1 s: un fotogramma di
scarto (16,7 ms) dà fra 5,41 e 5,59, quindi "= 5,5" esatto può fallire anche se è giusto. *Correzione:* scrivere T e "5,5 ± 0,1".

**B2, BASSO (9/10). Due comportamenti promessi non hanno una prova** (r. 43-44): senza JavaScript, e pausa fuori vista o a scheda nascosta.
*Correzione:* due righe in §4. Per la pausa: dopo 3 s fuori vista riparte da dov'era, senza salto, e il rapporto resta 5,5.

**B3, BASSO (10/10). `git pull` da solo si ferma se qualcun altro ha fatto push** (r. 25). `pull.rebase` e `pull.ff` non sono impostati;
prova su due copie: `fatal: Need to specify how to reconcile divergent branches`, uscita 128. *Correzione:* `git pull --no-rebase`, e
prima del push il controllo del diff per segreti che `CLAUDE.md` chiede e il piano non cita.

**B4, BASSO (9/10). La home a `c11b83a8` contiene ancora "4x"** nel menu (r. 46) e nelle descrizioni (r. 8 e 10). La prova di §4 cerca
"nel testo": le descrizioni non si vedono e sfuggono. *Correzione:* cercare in tutto il file HTML.

## Le sezioni della skill
- **Ambito:** accettato com'è. Meno di 8 file, nessun servizio nuovo. Nessun `TODOS.md`, nessuna voce da aggiungere.
- **Architettura:** intreccio calcolato una volta e disegnato due volte è la forma giusta: le trame sono uguali per costruzione.
  L'alternativa (due SVG animati) non serve. Flusso: `seme → intreccio → punti(telo) → tratti nuovi → unione → un telo solo`.
- **Qualità:** copiare da un commit fisso è giusto. Diverso dalla home: vero, là le linee sono ad angolo retto (`page.js`, `wires`).
- **Prestazioni:** M2. Il calcolo pesa poco (circa 1 ms); costa colorare i pixel.
- **Prove:** 7 righe in §4. Guasti silenziosi critici: 0. Scoperti: colore e spessore finali (M1), fluidità (M2), link e menu (M3), senza JavaScript e pausa (B2).
- **Righe di realtà:** premesse verificate tranne una (che la home stia passando da 4x a 5.5x: su git non si vede ancora); già
  fatto: no; comandi: B3; decisioni vincolanti: M4; numeri: B1; richieste rimandate: in §5; PR: nessuna.

Correzioni proposte: "deciso da Claude, da rivedere"; il piano non è stato toccato. Il revisore esterno è a parte. Piano di prova e
lista dei compiti di gstack non sono salvati a parte: sono le correzioni qui sopra.

**Nota, non un rilievo:** la pagina è privata, il codice no. `gh api repos/Mircoguidetti/fenvix` dà `"visibility":"public"`: dopo il push
i testi si leggono su GitHub, come già succede per la home. `CLAUDE.md` autorizza il push su questo ramo.

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| Eng Review | `/plan-eng-review` | Architettura e prove | 1 | ISSUES OPEN | 8 rilievi, 0 critici |

**VERDICT:** può partire; M1-M4 si correggono nel piano. Restano segnati aperti finché non lo sono.
**UNRESOLVED DECISIONS:**
- M4: chi ha deciso di rimandare la revisione completa
