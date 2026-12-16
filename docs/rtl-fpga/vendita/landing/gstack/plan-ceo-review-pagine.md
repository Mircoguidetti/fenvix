# gstack plan-ceo-review sul piano delle pagine (16/12/2026)

Piano rivisto: `docs/rtl-fpga/vendita/landing/PIANO-PAGINE.md` (109 righe, file non ancora in git).
File di contesto letti: `CLAUDE.md`, `docs/rtl-fpga/HANDOFF.md`, `docs/rtl-fpga/vendita/COME-VENDERE.md`,
`/home/claude/fenvix-landing/index.html` (Home live, commit `4ded5b5`), più quello che serviva per controllare i fatti:
`fenvix-landing/vercel.json`, `scripts/build.mjs`, `scripts/build_pages.py`, `README.md`, `PIANO.md`, `PIANO-v3.md`,
`PIANO-v4.md`, `fase2/PROGETTO-fase2.md`, `debug-e-luce/memo-debug-v4.md` e la vecchia Home con la dashboard
(`git show 30b71a6:docs/rtl-fpga/vendita/landing/home/index.html`).

## Cosa ha verificato / cosa NON ha verificato

- **Verificato (file e riga, o comando):** ogni rilievo qui sotto ha la citazione del file e della riga; i comandi
  sono scritti accanto.
- **NON verificato:** le stime in ore del piano (riga 91-103); come si vede la pagina finita (non esiste ancora);
  il testo completo della pagina AWS sulla misura a consumo (letto solo il titolo nei risultati di ricerca: mi appoggio
  a `COME-VENDERE.md` righe 89-92, che la riporta).

## Skill e versione

- Skill: gstack `plan-ceo-review` v1.0.0, letta per intero: `SKILL.md`, `sections/preamble.md`,
  `sections/review-sections.md` (1.933 righe), `sections/checklist.md`, `sections/manifest.json`.
- Versione gstack: `git -C /root/.claude/skills/gstack log -1 --oneline` → `c2a5f2ad6 Update CI audit runner rates
  with historical schedules and marginal cost (#5461)`.
- Modo: **HOLD SCOPE** (scelto dal fondatore tramite il chiamante; nessuna espansione proposta).
- Profondità: piano pronto per l'implementazione (pagine di un sito statico).

## Passi eseguiti e saltati

| Passo | Stato | Perché |
|---|---|---|
| Preamble `gstack-skill-start` | eseguito | `SKILL_START_PROTO: 1`, `SESSION_KIND: interactive`, `TELEMETRY: off` |
| Aggiornamento gstack (`UPGRADE_AVAILABLE 1.111.7.0 → 1.112.0.0`) | saltato | vietato dal compito (niente upgrade) |
| Domanda sulla telemetria | saltata | vietato dal compito; telemetria resta off |
| System audit (git log, stash, TODO) | eseguito | repo `fenvix` ramo `claude/agenti`, `fenvix-landing` pulito su `main` a `4ded5b5`; niente `TODOS.md` |
| Design doc check | eseguito | `gstack-design-doc-find` → nessun design doc |
| Offerta di `/office-hours` | saltata | chiederebbe all'utente; il piano ha già il problema chiaro. Deciso da Claude, da rivedere |
| Prior learnings | eseguito | nessun risultato; la domanda "cross-project" non fatta (chiede all'utente) |
| Brain context | eseguito | `brain unreachable; no cache available` |
| Landscape check | eseguito in piccolo | Aside non c'è; una ricerca WebSearch sulla misura a consumo del Marketplace (rilievo A4). Le altre ricerche di mercato non cambiano un piano di pagine in HOLD |
| 0A-0C, 0E, 0G (HOLD), 0I | eseguiti | sotto |
| 0D domande all'utente | sostituite | ogni scelta = raccomandazione della skill, "deciso da Claude, da rivedere" |
| 0F, 0H, Spec Review Loop | non applicabili | solo per i modi EXPANSION |
| `gstack-ceo-mode-handoff` | non eseguito | è un passo che scrive lo stato della modalità; il compito vieta di modificare altro oltre al rapporto |
| Sezioni 1-10 | eseguite | sotto |
| Sezione 11 (Design) | eseguita | il piano è tutto UI |
| Outside voice | **non disponibile** | Codex non installato; il ripiego nativo chiede l'Agent tool con tipo `Plan`, che questo agente non ha. Il revisore esterno lo deve lanciare il chiamante (regola `CLAUDE.md`, sezione gstack) |
| Scrittura del report nel piano, Review Log, decision log, learnings, JSONL dei task | non eseguiti | il compito permette di scrivere solo questo rapporto. Campi "non salvati" sotto |
| Exit gate e telemetria finale | non eseguiti | il report non è nel file del piano (vietato) → esito "Blocked" per la regola della skill; la telemetria è off |

## Step 0

### 0A. Premessa

- Problema vero: Mirco ha chiesto una navbar con Product (menu), Security, Docs, e pagine vere dietro ogni voce, con
  disegni nuovi. Il piano risponde direttamente a questa richiesta (righe 3-6). La premessa è giusta.
- Costo di non fare niente: oggi tutte le voci portano ad ancore della Home (`index.html` righe 326-334) e gli
  indirizzi `/product/*`, `/security`, `/pricing`, `/docs` rimandano alla Home (`vercel.json`). Sito "di una pagina".
- Contesto da tenere presente (non è un rilievo sul piano): il prodotto non esiste ancora (fase 1-2 del piano,
  `HANDOFF.md` righe 50-59), quindi **ogni frase delle pagine descrive un prodotto futuro**. Per questo la regola della
  riga 19 del piano ("solo funzioni previste") è il punto più importante della revisione.

### 0B. Codice che esiste già e righe REALITY

| Pezzo | Dove | Il piano lo usa? |
|---|---|---|
| Navbar con menu Product a 5 voci, mobile, Escape, focus | `index.html` righe 316-341, 609-623 | sì, ma lo rifà a due colonne |
| Footer chiaro | `index.html` righe 591-597 | sì |
| CSS di base (colori, bottoni, sezioni chiare/scure) | `index.html` righe 18-310 | sì, ma copiato in ogni pagina (rilievo M2) |
| Dashboard tolta dalla Home | solo nel git del repo `fenvix`: `30b71a6:docs/rtl-fpga/vendita/landing/home/index.html` righe 327-352 e 788-789 | sì, ma il piano non dice dove trovarla (rilievo A6) |
| Sistema di parti comuni (`_nav.html`, `_footer.html`) | `fenvix-landing/pages/` + `scripts/build_pages.py` | no; è del prodotto vecchio e sovrascrive la Home (rilievo A1) |
| Build che copia in `dist/` | `scripts/build.mjs` righe 219-230 | il piano non lo cita (rilievo A2) |

Righe REALITY:
```
REALITY: premise-table finding 6 affermazioni del piano senza base nei piani del prodotto (Jenkins, JUnit, CLI documentata, "10 minuti", rete chiusa, 4.1x) unverified=6 PIANO-PAGINE.md:59,85,83,77,57
REALITY: already-done pass nessuna pagina nuova in fenvix-landing (git log -3: solo 4ded5b5 Home) fenvix-landing@4ded5b5
REALITY: surface-check finding il comando `fenvix` e le sue opzioni non esistono in nessun piano (PIANO-v4.md:411 dice solo "riga di comando e azione CI") PIANO-PAGINE.md:85
REALITY: binding-decisions pass nessuna decisione registrata (gstack-decision-search vuoto); regole di Mirco rispettate su colori, form, fasi PIANO-PAGINE.md:13-19
REALITY: numbers finding stime in ore non verificate; "4.1x" della dashboard non misurato PIANO-PAGINE.md:91-103
REALITY: deferred-asks pass nessun issue collegato PIANO-PAGINE.md:3
REALITY: pr-count n/a push diretto su main per pagina, nessuna PR PIANO-PAGINE.md:21
```
`PLAN_REALITY`: non eseguito il controllo automatico (`gstack-plan-reality check` vuole il file di report; il report non è
nel file del piano).

### 0C. Dove porta

```
  OGGI                         QUESTO PIANO                       FRA 12 MESI
  Home sola, voci = ancore --> 7 pagine + mega-menu, ognuna  -->  sito che dice la verità sul prodotto
  redirect alla Home           con un disegno nuovo               (numeri di fase 4 misurati, docs vere
                                                                   della riga di comando di fase 6)
```
Il piano va nella direzione giusta. Il rischio è che Docs e alcune frasi corrano più avanti del prodotto (A3, A4, A5).

### 0E. Modo

HOLD SCOPE, dato dal chiamante. Nessuna nuova domanda di approccio serviva.

### 0G. Controlli HOLD

1. Complessità: 7 pagine + menu + modifiche a `vercel.json`, `build.mjs`, Home = più di 8 file. Si giustifica: sono
   pagine separate richieste da Mirco. La parte riducibile è la ripetizione di navbar/footer/CSS (M2).
2. Minimo per l'obiettivo: menu + pagine; le parti che possono aspettare senza bloccare sono la ricerca in Docs e lo
   zoom del visore (non le tolgo: HOLD).
3. Regole fisse da mantenere: disegni nuovi, solo bianco e scuro, niente form, niente funzioni inventate, dashboard
   dritta. Sotto, ogni violazione è un rilievo.

### 0I. Ore 1 → 6+ (cosa troverà chi costruisce)

- Ora 1: dove sta la dashboard (A6); come si aggiunge una pagina a `dist/` (A2); non lanciare `build_pages.py` (A1).
- Ore 2-3: cosa scrivere in Docs se la riga di comando non è progettata (A3); dove porta "Get started" (M4).
- Ore 4-5: il redirect `/product/:path*/` toglie o lascia tutte le pagine prodotto insieme (A2); i link della Home
  ancora su ancore (M3).
- Ore 6+: menu e visore con tastiera, mobile, movimento ridotto (M7).

## Rilievi

Voti: CRITICO, ALTO, MEDIO, BASSO. Nessun CRITICO.

### ALTO

**A1. Uno script vecchio sovrascrive la Home e le pagine nuove.**
Prova: `scripts/build_pages.py` riga 34 `'home': 'index.html'`, righe 39 e 41 `'security': 'security/index.html'`,
`'pricing': 'pricing/index.html'`; `README.md` riga 37 dice di lanciarlo ("Edit the sources in `pages/`, then run it").
Le pagine nuove `/security/` e `/pricing/` (piano righe 68, 75) stanno proprio in quei file, oggi occupati dalle pagine
del prodotto vecchio. Chi segue il README cancella la Home nuova e le pagine.
Correzione: nel piano, primo passo "pulizia": togliere o rinominare `build_pages.py` e gli altri generatori vecchi,
riscrivere `README.md` per il sito nuovo, sostituire i file vecchi in `security/`, `pricing/`, `product/*`.

**A2. Le pagine nuove non arrivano online con quello che dice il piano.**
Prova: il piano riga 22 cita solo `vercel.json`. Ma `scripts/build.mjs` righe 225-229 copia in `dist/` solo
`index.html`, `404.html`, `site/vendor` e le icone: una pagina in `product/debug/index.html` non finisce in `dist/`.
In più `vercel.json` ha un solo redirect `"/product/:path*/" → "/"`: toglierlo per la prima pagina (Debug) apre tutti
gli indirizzi `/product/*`, comprese le pagine non ancora fatte (che finirebbero in 404).
Correzione: nel piano, per ogni pagina: (1) aggiungerla alla lista di copia di `build.mjs`; (2) sostituire il redirect
generico con redirect uno per uno per le pagine non ancora pronte; (3) controllo dopo il deploy: l'indirizzo risponde
200 e le altre voci ancora rimandano alla Home.

**A3. La pagina Docs documenterebbe un prodotto che non esiste.**
Prova: piano riga 83 "come si parte in 10 minuti", riga 85 "Quickstart, comandi `fenvix`, configurazione CI".
La riga di comando è prevista ma non progettata: `PIANO-v4.md` riga 411 "Riga di comando e azione CI | 7 g"
(fase 6). Scrivere comandi e opzioni vuol dire inventarli (regola del piano riga 19 e vincolo di Mirco). "10 minuti" è
contro `COME-VENDERE.md` riga 180: la quota F2 di un conto nuovo "parte da 0 vCPU" e va chiesta ad AWS.
Correzione: Docs come pagina "come funzionerà" con solo concetti già nei piani (dove gira, cosa entra, cosa esce,
quota F2 da chiedere), senza nomi di opzioni né tempi; oppure Docs ultima e rimandata a quando la riga di comando ha un
suo progetto. Togliere "10 minuti". Decisione per Mirco (scelta raccomandata: la prima).

**A4. L'interruttore "chiudi la rete e la simulazione continua" può essere falso.**
Prova: piano righe 77-78. `COME-VENDERE.md` righe 89-92: il modello consigliato è "a consumo", in cui "il nostro
programma deve parlare con il servizio di misura di AWS"; riga 221-222: "la sola uscita permessa è verso servizi AWS
(misura del Marketplace)". Con la rete chiusa la misura a consumo non parte. Il prezzo non è deciso (riga 195-200).
Correzione: il disegno mostra la rete chiusa **verso di noi** e verso internet, con l'uscita verso AWS (misura e
fattura) che resta, oppure dice "nessuna connessione verso Fenvix" (già vero per regola, righe 98-99). Stessa frase
nella Home (`index.html` riga 531 "Close the network and it still runs"): segnalarla a Mirco, fuori da questo piano.

**A5. Jenkins e JUnit non sono funzioni previste.**
Prova: piano riga 59 "GitHub Actions, GitLab CI, Jenkins ... report JUnit e codici di uscita". `PIANO.md` riga 67:
"riga di comando + azione per GitHub/GitLab CI"; `grep -rn -i 'junit\|jenkins' docs/rtl-fpga` trova solo i file della
landing. Una scheda di configurazione Jenkins con codice da copiare è una funzione inventata.
Correzione: schede solo GitHub Actions e GitLab CI; "JUnit" e "Jenkins" tolti, oppure Mirco li aggiunge al piano del
prodotto (fase 6) prima. La Home dice le stesse cose (`index.html` righe 365, 461-462): da segnalare a Mirco.

**A6. La dashboard da riusare contiene numeri non misurati e una forma d'onda, e il piano non dice dove trovarla.**
Prova: la dashboard non è più in nessun file: `grep -rln 'class="job'` vuoto; esiste solo in
`git show 30b71a6:docs/rtl-fpga/vendita/landing/home/index.html`. Lì, righe 348-350: `vs Verilator 4.1x`,
`Mismatches 0`; riga 352: `<canvas id="wave">` (forma d'onda animata); righe 788-789: `rotateX:14` e animazione
legata allo scroll (l'inclinazione che Mirco non vuole). Il piano riga 16 mette "forma d'onda" fra i disegni della Home
da non ripetere, e riga 58 vuole "l'elenco dei test".
Correzione: nel piano scrivere (1) la fonte esatta (commit `30b71a6`, righe 327-352); (2) togliere `perspective`,
`rotateX` e lo scroll legato; (3) togliere la forma d'onda e lasciare elenco test + contatori; (4) togliere "4.1x"
(nessuna misura nostra: `HANDOFF.md` righe 38-43, il 4,13× è di Parendi su IPU) o scrivere "target". Il CSS
`.stage/.app` rimasto nella Home (`index.html` righe 112-142) è codice morto: toglierlo quando si sposta.

**A7. Il visore di Debug è lo stesso disegno della Home, solo più interattivo.**
Prova: piano riga 16 mette "vista debug" fra i disegni da non ripetere; riga 64 propone "un visore di forme d'onda ...
marcatore del guasto". La Home ha già forme d'onda in righe con cursore rosso del guasto (`index.html` righe 501-513,
`.cursor` riga 254). Mirco: "non voglio vedere nessun duplicato". È anche la prima pagina in ordine (riga 95).
Correzione: un disegno diverso che mostra la funzione vera di `memo-debug-v4.md` e `PROGETTO-fase2.md` riga 200-202:
la corsa che scorre con una finestra mobile di 1.024 cicli che si "congela" al guasto, la fotografia al ciclo N−1024 e
il ricalcolo che produce il file FST. Niente righe di forme d'onda come disegno principale.

### MEDIO

**M1. Push su `main` per ogni pagina: il sì deve essere esplicito.**
Prova: piano righe 21 e 103; `CLAUDE.md` Autorizzazione punto 2: "toccare `main`" chiede il sì al passo preciso.
Correzione: nella domanda a Mirco (riga 109) scrivere che il sì copre il push su `main` di `fenvix-landing` per ogni
pagina pulita, dopo il controllo del diff per segreti. (Non c'è `.github/`: il push non fa partire GitHub Actions,
verificato con `ls -a .github`.)

**M2. Navbar, footer e CSS copiati in 8 file.**
Prova: piano riga 13-14 "stessa base della Home"; la Home ha tutto dentro un solo file (`index.html` righe 17-310 di
CSS, 316-341 navbar, 591-597 footer). Ogni pagina ne avrebbe una copia: il mega-menu nuovo va cambiato in 8 posti.
Correzione: un file CSS e un JS comuni in `site/` (copiati da `build.mjs`) e navbar/footer inseriti dal build (il
meccanismo `_nav.html` di `build_pages.py` mostra che si può fare in poche righe).

**M3. La Home non è nel piano ma va cambiata.**
Prova: Home righe 326-334, 337, 352-353, 584-585, 595 puntano a ancore (`#speed`, `#ci`, `#pricing`). "Docs" e "Read
the docs" portano a `#ci`. Il mega-menu nuovo (righe 24-37 del piano) deve stare anche nella Home.
Correzione: aggiungere "Home: mega-menu nuovo e link alle pagine" al primo passo.

**M4. Dove portano "Get started" e "Start a pilot".**
Prova: Home righe 337, 352, 562, 572, 584 portano a `#pricing`; il piano non dice niente; niente form (regola di
Mirco); niente contatti esterni (`HANDOFF.md` riga 81). Con le pagine nuove il pulsante non ha una meta.
Correzione: decidere una meta sola (per esempio `/pricing/`) e scriverla nel piano. Domanda per Mirco.

**M5. Velocità: "about 4x" e il cursore della scala.**
Prova: piano riga 31 "About 4x faster" e righe 42-44 "due contatori si allontanano". Il 4× viene da Parendi (4,13×,
`HANDOFF.md` riga 38); l'obiettivo del nostro piano è 3× (`HANDOFF.md` riga 43); su design piccoli Manticore fa 1,58×
e perde in 1 benchmark su 9 (`memo-debug-v4.md` riga 34). Un disegno che a 1 core mostra Fenvix davanti dice una cosa
non vera.
Correzione: a design piccolo i due contatori partono uguali (o Fenvix dietro) e si separano solo crescendo; la frase
del menu resta quella della Home (già approvata), ma va detto a Mirco che è un numero di ricerca, non nostro.

**M6. Il mini-chip del mega-menu somiglia al chip a strati della Home.**
Prova: piano riga 27 "un piccolo chip che si accende cella per cella"; Home righe 656-755 `chipBuild` (chip che si
costruisce) nell'hero e nella CTA, voluto da Mirco. Il menu è in ogni pagina: sarebbe il "duplicato" più visto.
Correzione: un'altra idea per il riquadro (per esempio un'anteprima ferma della pagina scelta, che cambia al passaggio
del mouse sulle voci), oppure niente animazione.

**M7. Stati e accessibilità del menu e dei disegni interattivi non scritti.**
Prova: il piano riga 20 chiede prove su 4 larghezze e movimento ridotto, ma non dice: come si apre il mega-menu su
mobile (oggi la Home lo appiattisce, `index.html` riga 90) e cosa succede al riquadro scuro; tastiera e lettore di
schermo per cursore della scala (Speed), interruttore (Security), schede (CI).
Correzione: una riga per pagina: controllo con tastiera (Tab, frecce, Escape), `aria` del cursore e dell'interruttore,
riquadro scuro nascosto sotto 900 px.

**M8. Prezzo "a ore" più dettagliato prima della decisione.**
Prova: piano riga 35 e 69 "Hourly"; `COME-VENDERE.md` righe 89-90: l'arrotondamento all'ora penalizza la CI, meglio
"a consumo"; righe 22-23: offerta pubblica 20%, privata 3%; riga 195-200: decisione di Mirco. La pagina "più completa"
di On demand rende pubblico un modello non scelto.
Correzione: Pricing con testo neutro ("billed through AWS Marketplace, on your AWS invoice"), senza "hourly", finché
Mirco non sceglie.

**M9. Security e CI rischiano di sembrare copie della Home.**
Prova: Home Security = riquadro "Your AWS account" con pacchetti fermati da un muro (righe 535-544); piano riga 77 =
mappa del conto con rete che si stacca. Home CI = blocco YAML + terminale (righe 466-492); piano riga 59 = blocchi di
configurazione. Stessa idea, forma un po' diversa.
Correzione: per Security, mettere al centro un'idea nuova (per esempio chi può vedere cosa: tabella animata di
`COME-VENDERE.md` riga 50-56, AFI / compilatore / Verilog); per CI il disegno è la dashboard, i blocchi di codice
restano testo secondario.

### BASSO

- **B1.** Il piano riga 13 dice "accento blu `#1D4ED8`"; la Home usa due blu (`index.html` riga 21: `--blue:#2F64F0`,
  `--blue2:#1D4ED8`). Scrivere entrambi.
- **B2.** "File FST e VCD" (riga 66): il piano del prodotto prevede solo FST (`PROGETTO-fase2.md` riga 201;
  `memo-debug-v4.md` riga 82). VCD togliere o segnare da aggiungere.
- **B3.** Chisel (riga 52) passa da firtool, già usato per i Rocket (`PIANO-v4.md` riga 217): va bene, ma solo
  tramite il Verilog generato; scriverlo così.
- **B4.** Sottotitolo "How it works" diverso fra piano (riga 32 "From your RTL to cycles on FPGAs") e Home (riga 327
  "From your RTL to waveforms, no FPGA tools"): sceglierne uno.
- **B5.** Stime (righe 91-103) senza base misurata: scriverlo nella tabella ("stima, non verificata").
- **B6.** `docs.fenvix.dev` è ancora usato dal build (`build.mjs` riga 102 `const DOCS = "https://docs.fenvix.dev"`):
  verificare che non finisca in link della pagina Docs nuova.

## Sezioni 1-11 (sintesi)

- **1 Architettura:** rilievi A1, A2, M2, M3. Schema:
```
  fonti (root/*.html, site/) --build.mjs--> dist/ --Vercel--> fenvix.dev
        ^ build_pages.py (vecchio) sovrascrive index.html, security/, pricing/   <-- A1
  vercel.json: /product/:path*/ -> /  (un solo interruttore per 4 pagine)      <-- A2
```
  Ritorno indietro: `git revert` del commit della pagina + push; nessun dato in gioco. Reversibilità 5/5.
- **2 Errori e rimedi:** sito statico. Punti che possono fallire: CDN di GSAP/Lucide (oggi file locali in
  `site/vendor`, ok), font Google (ricade sui font di sistema, ok), `navigator.clipboard` (la Home ignora l'errore,
  `index.html` riga 626 `.catch(() => {})`: errore silenzioso; nelle pagine nuove mostrare "Copy failed"). 1 lacuna.
- **3 Sicurezza:** nessun dato raccolto, nessuna form. Rischio: dire cose false sulla sicurezza (A4). Nessuna chiave
  nel sito; il controllo segreti prima del push resta (M1).
- **4 Casi limite di interazione:** cursore della scala trascinato in fretta, interruttore cliccato due volte, ricerca
  Docs vuota o senza risultati, menu aperto e cambio pagina con il tasto indietro: il piano non li elenca (M7).
- **5 Qualità del codice:** copie di navbar/CSS (M2); CSS morto della dashboard (A6).
- **6 Test:** il piano chiede 4 larghezze, movimento ridotto, zero errori (riga 20). Manca: controllo dei link (nessun
  link a ancore vecchie o a `docs.fenvix.dev`), controllo dopo il deploy (A2), tastiera (M7).
- **7 Prestazioni:** un canvas animato per pagina più quello del menu: fermarli fuori schermo come fa la Home
  (`IntersectionObserver`, riga 742). Da scrivere nel piano.
- **8 Osservabilità:** sito statico senza analisi; il controllo minimo è il test dopo il deploy (A2).
- **9 Messa online:** pagina per pagina su `main` (M1); ordine giusto: build + redirect nello stesso commit (A2).
- **10 Futuro:** quando la riga di comando esisterà, Docs andrà riscritta: meglio non scrivere ora comandi (A3).
- **11 Design:** gerarchia chiara per pagina; rischio "già visto" in A7, M6, M9; responsive e accessibilità in M7.
  Consiglio della skill: lanciare `/plan-design-review` (installato) prima di costruire.

## Registri

Rimedi ed errori (sito statico, per capacità):

| Parte | Cosa va storto | Rimediato? | Test? | Cosa vede l'utente |
|---|---|---|---|---|
| Build | pagina non copiata in `dist/` | no ← A2 | no | 404 o Home |
| Redirect | redirect generico tolto troppo presto | no ← A2 | no | 404 sulle pagine non pronte |
| Script vecchio | Home sovrascritta | no ← A1 | no | sito vecchio online |
| Copy | clipboard negata | silenzioso | no | niente |
| Animazioni | movimento ridotto | sì (riga 20) | sì | disegno fermo |

Lacune critiche (no rimedio, no test, silenzioso): nessuna "silenziosa" grave; A1 e A2 si vedono subito sul sito.

## NOT in scope

Nessuna espansione (HOLD). Fuori da questo piano ma da segnalare a Mirco: frasi della Home su Jenkins/JUnit, rete
chiusa e "4x" (A4, A5, M5).

## Domande per Mirco (decise da Claude, da rivedere)

1. Docs: pagina "come funzionerà" senza comandi (raccomandata) o rimandata.
2. Meta di "Get started" senza form: raccomandata `/pricing/`.
3. Il sì al piano include il push su `main` per ogni pagina.

## Outside voice

Non disponibile: Codex non installato; il ripiego nativo della skill chiede l'Agent tool tipo `Plan`, che questo
agente non ha. Nessuna copertura esterna: il revisore esterno deve lanciarlo il chiamante, come vuole `CLAUDE.md`.

## Riepilogo

```
  +====================================================================+
  |            MEGA PLAN REVIEW — COMPLETION SUMMARY                   |
  +====================================================================+
  | Mode selected        | HOLD SCOPE                                  |
  | System Audit         | build_pages.py vecchio sovrascrive la Home  |
  | Step 0               | HOLD; nessuna espansione                    |
  | Section 1  (Arch)    | 4 issues                                    |
  | Section 2  (Errors)  | 5 percorsi, 1 GAP (copy silenzioso)         |
  | Section 3  (Security)| 1 issue (A4), 1 High                        |
  | Section 4  (Data/UX) | 4 casi limite, 4 non scritti                |
  | Section 5  (Quality) | 2 issues                                    |
  | Section 6  (Tests)   | 3 gaps                                      |
  | Section 7  (Perf)    | 1 issue                                     |
  | Section 8  (Observ)  | 1 gap                                       |
  | Section 9  (Deploy)  | 2 rischi                                    |
  | Section 10 (Future)  | Reversibilità 5/5, debito: 2                |
  | Section 11 (Design)  | 5 issues                                    |
  | Rilievi              | CRITICO 0, ALTO 7, MEDIO 9, BASSO 6         |
  | Outside voice        | non disponibile                             |
  | Lake Score           | N/A                                         |
  | Unresolved decisions | 3                                           |
  | Reality rows         | 7/7, unverified=6                           |
  +====================================================================+
```

## GSTACK REVIEW REPORT

| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | 1 | ISSUES OPEN | mode: HOLD_SCOPE, 0 critical gaps; ALTO 7, MEDIO 9, BASSO 6 |
| Outside Review | nessuno | Independent 2nd opinion | 0 | unavailable | no completed external review (Codex assente, Agent `Plan` non disponibile) |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | 0 | — | — |
| Design Review | `/plan-design-review` | UI/UX gaps | 0 | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | 0 | — | — |

- **OUTSIDE COVERAGE:** codex, plan-review, unavailable, nessun rilievo esterno.
- **VERDICT:** nessuna revisione CLEAR; eng review required. Review Log non salvato (vietato dal compito): campi non
  salvati `status=issues_open, unresolved=3, critical_gaps=0, mode=HOLD_SCOPE`.

**UNRESOLVED DECISIONS:**
- Docs senza comandi o rimandata (A3)
- Meta di "Get started" (M4)
- Sì esplicito al push su main per pagina (M1)
