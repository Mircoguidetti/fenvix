# PUÒ PARTIRE · NON PULITO

Revisore esterno, giro 1, su `simulation/PIANO.md` (23/12/2026). Zero CRITICO, zero ALTO, 2 MEDIO, 3 BASSO.
Nessuno impedisce di partire: sono righe da aggiungere al piano. Non ho letto gli altri file di `gstack/`.

## Rilievi

### 1. MEDIO: il menu copiato dal commit fisso porta "4x" e collegamenti che qui non esistono
- **Prova:** `git show c11b83a8:docs/rtl-fpga/vendita/landing/home-v3-opus/index.html`, dentro `<nav>`: "Your RTL on AWS
  FPGAs, about 4x faster". Nello stesso menu: `#speed`, `#compiler`, `#debug`, `#ci`, `#security`, `#pricing`. Sono
  sezioni della home: nella pagina nuova, che ha solo la prima schermata, non portano da nessuna parte.
- Il piano (sez. 1) dice di copiare il menu, ma (sez. "Deciso da Mirco") vuole 5.5x ovunque. Dei collegamenti non parla.
- **Correzione:** una riga in sez. 1: "nel menu copiato 4x diventa 5.5x; i collegamenti puntano alla home (o restano fermi
  nella bozza, detto a Mirco)".

### 2. MEDIO: la prova "Trame unite, differenza 0" non può fallire
- **Prova:** sez. 3 calcola l'intreccio una volta e lo disegna due volte. Se si confrontano i punti dell'intreccio, si
  confronta un dato con se stesso: 0 sempre, anche con i teli ancora staccati. Esempio con prospettiva 500/(500+z): il
  punto x=100 si vede a 100 sul telo z=0 e a 86,2 sul telo z=80. Dati uguali, 13,8 px di distanza sullo schermo.
- **Correzione:** confrontare le coordinate **sullo schermo, dopo la prospettiva, a fine discesa**; e controllare che prima
  della discesa la differenza sia maggiore di 0.

### 3. BASSO: "rapporto = 5,5" misurato sulla pagina non esce esatto
- **Prova:** lo schermo si aggiorna a scatti. A 60 al secondo, contando i fotogrammi interi, con T = 5, 6, 7, 8, 9 o 10 s il
  rapporto viene sempre 5,4545 (es. T=6: 6/1,1). Il piano non dà né T né una tolleranza.
- **Correzione:** scrivere T e la tolleranza (un fotogramma per durata), e misurare con l'orologio dell'animazione, che si
  ferma a scheda nascosta.

### 4. BASSO: la ricerca di "5x da solo" trova anche il titolo giusto
- **Prova:** su "Same result. 5.5x faster." le ricerche `5x` e `\b5x` danno 1 risultato; l'atteso è 0.
- **Correzione:** usare `(?<![\d.])[45]x\b`: 0 sul titolo, 1 su "about 4x faster" (provato).

### 5. BASSO: a teli uniti il piano non dice chi sta sopra
- **Prova:** il filo blu esiste solo nel telo di Fenvix; nello stesso punto l'altro telo ha un filo nero. Se quello di
  Verilator è disegnato per ultimo, il nero copre il blu, contro "ne resta uno". Inoltre due linee al 50% sovrapposte fanno
  il 75% (1 - 0,5 × 0,5): la trama unica si scurisce.
- **Correzione:** "a discesa finita si disegna un solo telo, quello con il filo blu".

## Controllato, e torna

- **Collisioni:** `origin/claude/agenti` è a `c11b83a8`, lo stesso commit scelto. Su nessun ramo un commit tocca
  `landing/simulation/`. Gli ultimi 8 commit della home toccano solo `home-v3-opus/` (0 file fuori). Gli altri lavori di
  oggi stanno in altre cartelle. Non posso vedere modifiche non ancora inviate da altre sessioni.
- **Commit fisso:** contiene colori, caratteri, pulsanti, menu e logo (`css/site.css`, `index.html`).
- **Workflow:** `traduttore-radice.yml` parte per 2 file di `lab/`; `verilator-veloce.yml` per file di `lab/` e per sé stesso
  (o a mano). Un push in questa cartella non ne fa partire nessuno.
- **Disegno:** nessuna trama intrecciata nelle due home. Le linee sottili della home (`wires` in `page.js`) sono ad angolo
  retto. Il confronto Verilator/Fenvix a due corsie c'è già (`#race`, `#day`), ma con barre; il soggetto l'ha deciso Mirco.
- **Prove:** Chromium e Playwright sono già installati nel contenitore. Il "meno di un minuto" **non l'ho verificato**: la
  pagina non esiste ancora.
