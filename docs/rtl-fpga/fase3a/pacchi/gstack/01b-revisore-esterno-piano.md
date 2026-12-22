# Revisore esterno sul piano `PIANO-PACCHI.md` (22/12/2026)

Revisore: un'altra istanza di Claude. Ha ricevuto solo i file e la domanda, non le conclusioni di chi ha scritto il
piano. Domanda: se si segue il piano, si ottiene un'opzione che con `pacchi=False` non cambia niente e con
`pacchi=True` dà programmi giusti, anche quando i contatori di un bus finiscono in FPGA diverse? Le prove del piano
lo dimostrerebbero?

## Cosa ha verificato / cosa NON ha verificato

- **Verificato, leggendo il codice:** `compila_fpga.py` (r. 193-229: `divisione` come funzione o come oggetto, controllo
  dell'impronta, `solo_tagliate` che rifà `dividi_fpga(..., fissa=d.blocco_pozzo)`); `dividi_fpga.py` (vertici = pozzi
  uniti dalle letture `memr` nel cono, `fissa` completa obbligatoria, r. 184-190); `anticipa.py` (A* copia il cono
  dell'indirizzo con il `next` di ogni registro, r. 110 e 132); `catene_mux.py` (rinumera, ma l'ordine relativo delle
  `memr` resta); `a2/impacchetta.py`, `a2/misura.py` (`padroni_pacchi`, `fissa_per`), `a2/uguali.py` (`attesi`).
- **Verificato, con un prototipo eseguito** (script in una cartella `mktemp -d` sotto `/tmp/rev01b/`, non nel repo):
  il flusso del piano (d0 su `anticipa(catene_mux(f))`, impacchettamento per (bus, FPGA) ottenuto con un trucco di
  nomi sopra `impacchetta.py` com'è, `padroni_pacchi` + `fissa_per` di `misura.py`, `compila_fpga` con la divisione
  fissata, confronto ciclo per ciclo con l'interprete sul FNX-IR di partenza, ogni contatore letto dal suo bit) su 200
  circuiti a caso (`test_anticipa.circuito` + 1-3 bus da 1-40 contatori, alcuni da 2 bit, letti da registri, da un
  indirizzo di memoria e da un'uscita; F 2/4/8, metà KaHyPar e metà divisione a caso): 198 uguali all'interprete,
  0 diversi, 2 fermati da `ErroreDividiFpga`; 367 bus con contatori in FPGA diverse. Senza contatori: 12 circuiti su
  12 con lo stesso sha256 di `compila_fpga` (prova 4 del piano). Il prototipo **non** è il codice che il piano
  scriverà (nomi dei registri nuovi diversi: `bus@p/...` invece di `count_pacco_<n>` di seguito nel bus).
- **NON verificato:** la prova 5 (64 core, 15-20 min per k, il file del 64 core non l'ho cercato); la prova 2
  (sha256 `a451a2f9...`); il modello C++ (`DOPPIO`); i casi della fase 1 (`--fase1`); quanto spesso il rilievo 1
  succede su un chip vero (nel 64 core di A2 non è successo, perché A2 ha compilato).

## Esito: NON PULITO (1 ALTO, 2 MEDI, 1 BASSO)

### Confermati (il piano regge)

- C1. `pacchi=False` = `compila_fpga(f, F, **kw)`: nessun cambio, per costruzione (nessun file del compilatore cambia).
- C2. Con `pacchi=True` i programmi che escono sono giusti, anche con bus divisi fra FPGA: prototipo, 198/198
  compilati uguali all'interprete, 367 bus divisi. Il motivo è strutturale: `compila_fpga` è giusto per ogni
  divisione valida (lo provano già `test_compila_fpga.casuali` con divisioni a caso) e l'impacchettamento non cambia la
  semantica; un pacco a cavallo darebbe più scambi, non un programma sbagliato.
- C3. L'impacchettamento non cambia né le catene di `mux` (l'uso dei `next` dei contatori passa dal registro al
  `concat`, sempre 1 uso; al posto del contatore c'è un `extract`, che non è un `mux`) né l'insieme e l'ordine delle
  letture anticipate (un `extract` di un registro non è un ingresso; `catene_mux` e `impacchetta` tengono l'ordine
  relativo delle `memr`): `fissa_per` abbina giusto le `anticipa/<n>`. Nel prototipo: stessa lista, stesse memorie.
- C4. `solo_tagliate`: la divisione data (fissata) passa per `d.blocco_pozzo` alla seconda `dividi_fpga`
  (`compila_fpga.py` r. 223-229); i registri nuovi restano nella FPGA data. Nessun problema trovato.
- C5. Prova 4 (senza contatori, sha256 uguale): 12/12 nel prototipo, con KaHyPar e con divisione a caso.

### Corretti / da correggere nel piano

**R1 — ALTO. `fissa_per` si ferma su circuiti validi, anche con ogni bus in una sola FPGA; il Piano B non lo copre.**
Dopo l'impacchettamento, per ogni lettura anticipata con l'indirizzo che dipende da un contatore, A* contiene
`extract(concat(next di TUTTI i contatori del pacco))` (`anticipa.py` r. 110 e 132: il registro diventa il suo
`next`, che ora è il `concat`). Se il `next` di un altro contatore dello stesso pacco legge una memoria con una
lettura non anticipata (indirizzo da un ingresso), il cono del registro D lega in `dividi_fpga` due memorie che in d0
stavano in FPGA diverse, e `fissa` dà due FPGA allo stesso vertice: `ErroreDividiFpga` (`dividi_fpga.py` r. 188-190).
Controesempio a mano (eseguito), un solo bus, tutto nella FPGA 0:
```
i = ingresso 1 bit;  c0 = x/tl2axi4/count_0, c1 = x/tl2axi4/count_1 (1 bit);  mA, mB: 1 bit x 2
rB = memr mB [i]     (non si anticipa)        rA = memr mA [c0]   (si anticipa: anticipa/7)
next c0 = c0 xor 1;  next c1 = c1 xor rB;  scrivi mA (i, i, not i);  scrivi mB (i, 1, i);  uscita o = rA xor c1
d0 (valida, fissa su g0): c0, c1, mB -> FPGA 0;  mA, anticipa/7, o -> FPGA 1
pacchi=False con d0: uguale all'interprete
flusso del piano (dove = FPGA di d0): ErroreDividiFpga: pozzi dello stesso vertice in due FPGA: ('r', 'anticipa/7')
```
Sui 200 circuiti a caso è successo 2 volte (semi 39 e 125), stesso meccanismo: memorie lette nel cono del registro D,
stampate dal prototipo, seme 39 `anticipa/141`: {m1} prima, {m0, m1} dopo (m0 in FPGA 1, m1 in FPGA 0); seme 125
`anticipa/82`: {m2} prima, {m0, m2} dopo. Il Piano B non basta: (1) "`fissa` parziale" non esiste in `dividi_fpga` (r. 188
`b = fissa[chiave(g, t, i)]`: una chiave mancante dà `KeyError`, provato) e cambiarlo vuol dire cambiare un file del
compilatore, che è vietato; (2) "si usa solo dove ogni bus sta in una FPGA" non copre il caso, perché qui il bus sta
tutto nella FPGA 0. Non dà programmi sbagliati (si ferma), ma la prova 3 del piano fallirebbe e il piano non dice
cosa fare. Strade che stanno fuori dal compilatore (da scegliere e provare): in `fissa_per` ricalcolare i vertici
(stessa unione per `memr` di `dividi_fpga`) e, a un vertice con due FPGA, darne una sola (cambia d0 solo lì, e lo si
scrive nell'`info`); oppure non mettere nello stesso pacco contatori che creano l'unione. In tutti i casi la prova 3
deve contare i circuiti fermati e il caso a mano sopra va nelle prove.

**R2 — MEDIO. Il controllo strutturale della prova 3 è vuoto e il confronto con l'interprete non vede i pacchi a
cavallo.** "ogni registro nuovo sta in una sola FPGA" è sempre vero: un registro ha un solo padrone
(`dividi_fpga.py` r. 226, `d.fpga_reg[i] = b`). Il confronto con l'interprete non vede un pacco a cavallo, perché il
programma resta giusto. Prova eseguita: il mutante "`dove` ignorato" (si impacchetta per bus e il pacco va nella FPGA
del primo contatore, senza fermarsi) sui semi 0-39 dà 26 circuiti uguali all'interprete con 72 pacchi a cavallo; viene
fermato solo per caso in 14 circuiti, da `ErroreDividiFpga` per lo stesso meccanismo di R1 (se R1 si corregge
unendo i vertici, quei 14 errori spariscono e il mutante passa). Sul 64 core (prova 5) i bus non sono divisi, quindi
quel mutante dà lo stesso numero. Da scrivere nella prova: per ogni registro nuovo, tutti i suoi contatori stavano in
d0 nella stessa FPGA e il registro nuovo è in quella FPGA nella divisione compilata (`info['fnx']` + la divisione
presa); e, per "divisione non fissata", che la divisione compilata dà a ogni pozzo vecchio la FPGA di d0.

**R3 — MEDIO. `uguali.py` com'è non accetta l'impacchettamento per FPGA.** La prova 3 dice "`uguali.py` sul FNX-IR
impacchettato", ma `uguali.attesi` (r. 43-60) ricava i gruppi solo per bus, senza FPGA. Eseguito su un bus di 3
contatori: `attesi` vuole `count_pacco_0 = [count_0, count_1, count_2]`; il piano, con count_1 in un'altra FPGA, fa
`count_pacco_0 = [count_0, count_2]` e `count_pacco_1 = [count_1]`, e `struttura` si ferma a r. 91 ("larghezza 2
(attesa 3)"). Va scritto nel piano che `uguali.py` riceve la FPGA di ogni contatore (la regola rifatta da capo anche
per FPGA), con la sua prova di mutanti rifatta; `uguali.py` è un file di A2, non del compilatore.

**R4 — BASSO. `divisione` data come oggetto.** `compila_fpga` accetta anche una `DivisioneFpga` già fatta
(r. 214-217, provato da `test_compila_fpga.rami_della_chiamata`); il passo 1 del piano scrive `d0 = divisione(g0)`,
che con un oggetto dà `TypeError: 'DivisioneFpga' object is not callable` (eseguito). Con `pacchi=True` quindi non
valgono "gli stessi argomenti di `compila_fpga`". Si sistema con il ramo `callable(...)` e il controllo
dell'impronta su g0, come in `compila_fpga`; da mettere in prova.

### Aperti

- A1. Prova 5 (64 core, VCPL 4.605 e 5.266): non eseguita. A2 ha compilato con `padroni_pacchi`, quindi sul 64 core
  ogni pacco stava in una FPGA e R1 non è successo; che il nuovo codice ridia lo stesso FNX-IR impacchettato lo dice
  solo la prova 2 (sha256), non eseguita.
- A2. Quanto conta R1 su chip veri: serve un indirizzo di memoria che dipende da un contatore `tl2axi4/count*`. Non
  l'ho cercato nei FNX-IR della fase 3.

## Risposta alla domanda

Con `pacchi=False`: sì, non cambia niente. Con `pacchi=True`: i programmi che escono sono giusti (prototipo, 198/198
uguali all'interprete, con 367 bus divisi). Ma l'opzione si ferma su circuiti validi (R1, anche con un bus tutto in
una FPGA), e il piano non ha una strada che regga per questo caso. Le prove del piano dimostrerebbero che i programmi
sono giusti, ma non che i pacchi stanno ognuno in una FPGA (R2), e la prova con `uguali.py` com'è fallirebbe (R3).
