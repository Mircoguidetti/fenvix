# Revisore esterno 1: Home Fenvix (`index.html`)

Domanda: la Home è pronta da mostrare al fondatore come landing page premium per sviluppatori (livello Linear, Vercel o Modal)?
Ho controllato i requisiti: inglese, niente fasi, fonti o etichette, niente sezioni numerate, movimento vero, icone Lucide,
nessun modulo di contatto, palette, telefono e desktop, nessuno scorrimento laterale, nessun errore JS, movimento ridotto,
funzioni credibili.

## Come ho controllato

- Playwright con Chromium. Le richieste alle CDN sono servite da copie locali: gsap 3, ScrollTrigger, lucide 0.469.0
  (la stessa versione caricata dalla pagina) e i font Archivo e JetBrains Mono. Gli script sono in `/tmp/ext-review/`:
  `r.js`, `s.js`, `t.js`, `m.js` e `d.js`.
- Larghezze provate: 1440x900, 720x900, 390x844 e 360x780. Movimento ridotto (`reduce`) a 390 e a 1440. Ho scorso la pagina
  200 px alla volta e poi ho aspettato 4,5 s.
- Screenshot in `/tmp/ext-review/` (`v1440-*.png`, `v390-*.png`, `tl.png`, `menu-speed.png`, `*-full.png`).

## Cosa va bene (provato)

- Nessun errore e nessun avviso in console, a nessuna larghezza e in nessuna modalità.
- `scrollWidth` è uguale a `clientWidth` a 1440, 720, 390 e 360. Gli unici elementi che escono a destra sono gli span del
  blocco YAML, dentro un `pre` con `overflow-x:auto`, quindi la pagina non si allarga.
- Tutte le 67 icone Lucide vengono disegnate. Non resta nessun `i[data-lucide]` non convertito.
- Dopo lo scorrimento tutti gli elementi `.rv` hanno opacità 1. Gara, terminale, barre e pipeline arrivano allo stato finale.
- Con movimento ridotto: tutti i contenuti sono visibili e negli stati finali (gara 25% contro 100%, il terminale mostra
  tutte le righe, la pipeline è accesa). Le animazioni CSS sono spente.
- La pagina non ha moduli né campi email, non usa emoji e non ha sezioni numerate.

## Rilievi

### 1. ALTO: il titolo promette "FPGA speed", ma il prodotto promette circa 4 volte Verilator

- **Dove:** `h1`, riga 316: "Simulate your chip at FPGA speed."
- **Prova:**
  - La pagina stessa dice "about 4x faster than multithreaded Verilator" (riga 317).
  - Nella card "Hours of FPGA builds" la pagina dice che il prototipo su FPGA è "fast once it runs" (riga 388). Quindi
    ammette che la velocità FPGA è un'altra cosa.
  - Il contatore dell'eroe avanza di `dt*31.7` cicli al millisecondo (riga 711), cioè 31,7 kHz.
  - I documenti del progetto dicono che sulla velocità pura Fenvix perde contro FireSim e FireAxe, che vanno a 1 MHz su F1
    (`TESTI.md` righe 23-25, `CONCORRENTI-16-12.md` riga 10). L'obiettivo di `PIANO-v3.md` (riga 11) è 27,8 kHz.
    1 MHz diviso 31,7 kHz fa circa 32 volte.
  - Un ingegnere chip legge "FPGA speed" come la velocità di un prototipo FPGA (MHz). Il prodotto non può offrirla.
- **Correzione:** un titolo che non prometta la velocità di un prototipo FPGA, per esempio "Simulate your chip on
  FPGAs, 4x faster than Verilator." oppure "Cycle-accurate RTL simulation on AWS FPGAs."

### 2. ALTO: l'esempio di CI smentisce la promessa di sicurezza

- **Dove:** il YAML nella sezione CI (righe 468-487) contro la sezione Security (righe 523-539).
- **Prova (screenshot `v1440-ci-0.png` e `v390-security-1.png`):**
  - La sezione Security dice "Your RTL never leaves your AWS account", "Your RTL stays on your disk" e
    "Fenvix compiler runs on your host".
  - Il YAML usa `runs-on: ubuntu-latest`, cioè una macchina ospitata da GitHub fuori dal conto AWS del cliente. Fa il
    checkout dell'RTL lì e il terminale mostra la compilazione lì ("Compiling 64-core SoC ... done in 3m 52s"), prima di
    "Launching f2.48xlarge in your account".
  - Nel YAML non c'è nessun passo di credenziali AWS (per esempio `aws-actions/configure-aws-credentials`). Quindi
    l'azione non potrebbe lanciare un'istanza nel conto del cliente.
  - Inoltre `PIANO-v3.md` (righe 162-163) dice che il SoC grande si compila su una r7i.8xlarge da 256 GiB, non su un
    runner standard.
  - È la promessa centrale per i clienti chip: chi legge vede la contraddizione nello stesso schermo.
- **Correzione:** `runs-on: [self-hosted, aws]` (un runner nel conto del cliente), oppure un passo
  `configure-aws-credentials` con un ruolo OIDC e la compilazione sull'istanza F2 o su un host del cliente. Il terminale
  deve dire dove compila ("Compiling on your f2 host...").

### 3. ALTO: sul telefono il menu aperto sopra una sezione scura nasconde logo, chiusura e pulsante

- **Dove:** CSS del nav, righe 52-54 e 67.
  - `nav.inv.solid{background:rgba(15,26,31,.82)!important}` ha una specificità più alta di
    `nav.open{background:var(--paper)!important}`. Quindi la barra resta scura.
  - `nav.open .brand` (inchiostro) e `nav.inv:not(.open) .menu` riportano l'inchiostro scuro sopra quel fondo scuro.
- **Prova (`m.js`, 390x844, menu aperto dentro `#speed`):**
  `cls:'solid inv open', bg:'rgba(15, 26, 31, 0.82)', brand:'rgb(15, 26, 31)', menu:'rgb(15, 26, 31)', cta:'rgb(15, 26, 31)'`.
  Lo screenshot `/tmp/ext-review/menu-speed.png` mostra la barra scura con il logo FENVIX quasi invisibile e la X di
  chiusura invisibile. Il pulsante "Get started" ha il fondo uguale alla barra e si legge solo la scritta. Succede in tutte
  le sezioni scure (Speed, Security, finale, footer).
- **Correzione:** quando il menu è aperto, togliere `inv`. In JS: `nav.classList.toggle('inv', !nav.classList.contains('open') && ...)`.
  Oppure in CSS: `nav.open.inv.solid{background:var(--paper)!important}`.

### 4. MEDIO: alla fine la gara mostra 31% contro 100% accanto a "4x" (cioè 3,2x)

- **Dove:** timeline della gara, riga 804: `.to(st, {v:31, duration:1.2}, 3.2)`.
- **Prova:** `r.js` legge lo stato finale `race:["31%","100%","4","1"]` a 1440, 720, 390 e 360. 100/31 = 3,23.
  Lo screenshot `v1440-speed-0.png` mostra "31%" e "100%" a sinistra del grande "4x". Con movimento ridotto invece è
  25% (corretto). Il confronto di velocità è l'animazione chiave richiesta, e i suoi numeri finali smentiscono il 4x.
- **Correzione:** togliere l'ultimo `.to(st,{v:31...})`, oppure fermare l'etichetta di Verilator a 25%.

### 5. MEDIO: le barre "FPGA prototype / Fenvix" non riempiono mai la traccia

- **Dove:** riga 176, `.tl div{display:grid;grid-template-columns:110px minmax(0,1fr)}`. Il selettore prende anche
  `div.bar`, che diventa una griglia, e il suo `i` finisce nella colonna da 110 px.
- **Prova (`t.js`, 1440):** a fine animazione la barra è `100% 110` px, mentre la traccia misura 390 px
  (`cols=110px 268px`). Lo screenshot `tl.png` mostra "FPGA prototype" pieno solo per circa il 28%. Chi legge vede
  "28% contro 9%", non "100% contro 9%".
- **Correzione:** `.tl>div{...}` al posto di `.tl div{...}`. Utile anche un'etichetta di tempo per barra.

### 6. MEDIO: le velocità mostrate nella pagina non tornano tra loro

- **Prova (`python3`, calcolo sui valori del codice):**
  - Contatore dell'eroe: 31,7 kHz (riga 711). Con 41.928.113.220 cicli già fatti (riga 632) il job `linux_boot` gira da
    15,3 giorni, e a 62% durerebbe 24,7 giorni in totale. Questo contraddice "rerun in minutes" e "Run your longest tests
    on every commit".
  - Ticker bit-exact: 1 milione di cicli ogni 1,1 s (righe 767 e 776), cioè 909 kHz, 29 volte il contatore dell'eroe.
  - Un ingegnere chip nota questi conti.
- **Correzione:** contatore iniziale coerente, per esempio circa 400-600 milioni di cicli per un boot in corso a circa
  30-40 kHz. Ticker a passi coerenti con la stessa velocità, per esempio 100k cicli ogni 3 s, oppure senza tempo reale.

### 7. MEDIO: "Sign in" contraddice "nessuna connessione verso Fenvix"

- **Dove:** nav, riga 305: `<a class="signin" href="#top">Sign in</a>`.
- **Prova:**
  - La pagina dice "No connection back to Fenvix", "We have no access to them" e "Close the network and it still runs"
    (righe 524-539). Il prodotto è un'AMI venduta su Marketplace nel conto del cliente.
  - Un "Sign in" presuppone un servizio ospitato da Fenvix con account. In più il link porta a `#top`, quindi non fa nulla
    (`d.js`: `signin:'#top'`).
- **Correzione:** togliere "Sign in", oppure sostituirlo con "AWS Marketplace" (link alla scheda).

### 8. BASSO: nella vista debug su telefono l'etichetta del ciclo esce dalla card

- **Prova (`d.js`, 390):** il bordo destro dell'etichetta `.cursor span` è a 397,95 px, quello della card a 370 px.
  `plic.irq_pending[7:0]` ha `scrollWidth 165 > clientWidth 119`. Lo screenshot `v390-debug-0.png` mostra "48,213,"
  tagliato e "plic.irq_pending" senza "[7:0]".
- **Correzione:** sotto 760 px spostare l'etichetta a sinistra del cursore (`left:auto;right:8px`) e accorciare i nomi
  dei segnali (per esempio `irq_pending[7:0]`).

### 9. BASSO: i pulsanti d'azione non portano da nessuna parte

- **Prova (`d.js`):** "Talk to us" e "Get started" dentro Pricing puntano a `#pricing`, la sezione in cui si trovano.
  "Read the docs" punta a `#ci` e "irq_storm.fst" a `#debug`.
- **Correzione:** per una bozza da mostrare va bene. Prima della pubblicazione: link alla scheda AWS Marketplace, a una
  pagina docs e a un indirizzo di contatto semplice (non un modulo).

## Cosa non ho trovato come errore

- Palette: `--paper`, `--ink` e `--blue2` corrispondono a #EEF1F0, #0F1A1F e #1D4ED8. Gli altri blu (#2F64F0, #2563eb,
  #5b8cff) sono sfumature secondarie e non rompono il requisito.
- La riga "Up to 8 FPGAs on one instance" è coerente con f2.48xlarge (8 FPGA, `PIANO-v3.md` riga 70).

## Verdetto

**NON PULITO.** 3 rilievi ALTI provati (1, 2 e 3), 4 MEDI (4, 5, 6 e 7), 2 BASSI (8 e 9). Nessun CRITICO.
