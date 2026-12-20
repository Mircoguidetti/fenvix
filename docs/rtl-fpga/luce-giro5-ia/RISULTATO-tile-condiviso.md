# Piano A fatto: lotti con il codice dei tile scritto una volta (19/12/2026)

Richiesta: Mirco, 19/12 22:17 UTC ("intanto fixa quella della seconda chip a 16 blocchi"). Piano:
`PIANO-tile-condiviso.md`. Costo 0 €. Codice in `lab/rtl-fpga/luce-giro5-ia/tile/`; generatore del giro 3 e 4, banco,
`fai.sh`, interprete, convertitore e `quota_ripetuta.py` usati da fuori, non cambiati.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo o modello nostro), RIPORTATO (fonte terza o altro file del repo).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** il generatore nuovo a 4 e 16 tile; dimensione del codice e tempo di compilazione; correttezza contro
  i lotti vecchi (impronte di tutte le 16 corsie, dump della corsia 1) e contro l'interprete della fase 1 (4 tile);
  velocità contro Verilator e contro i lotti vecchi nelle stesse corse, a 4 e 16 tile.
- **NON verificato:** 8 tile (non rifatti); interprete direttamente sui lotti nuovi a 16 tile (fatto per
  transitività: i lotti nuovi sono uguali ai vecchi, che erano uguali all'interprete); 4 core occupati insieme; la
  causa del limite che resta (stato, STIMATO).
- **Attenzione sulle misure di stasera:** la macchina è molto più rumorosa di oggi pomeriggio. Verilator a 16 tile
  varia da 365 a 674 cicli/s (nel pomeriggio 464-621), e i lotti vecchi a 4 tile danno 0,96-1,40× (nel pomeriggio
  1,71-1,85×). Il numero più solido è quindi il rapporto lotti nuovi / lotti vecchi nella stessa corsa.

## 1. Risposta breve

**Sì, funziona e i lotti tornano sopra Verilator a 16 tile, ma non ancora a 2×.**
- Codice dei lotti a 16 tile: da 45,3 a **4,7 MB** (MISURATO, `size`); compilazione da 1.793 a 120 s di CPU.
- Risultati identici ai lotti vecchi (MISURATO): impronte di tutte le 16 corsie uguali dopo 200 e 2.000 cicli; dump
  della corsia 1 dopo 40.011 cicli uguale su 198.444 parole su 198.444 (i lotti vecchi erano uguali all'interprete);
  impronte di tutte le 16 corsie uguali anche dopo 40.000 cicli (`risultati/tile-16g16-impronte-40000.txt`).
  A 4 tile uguali all'interprete direttamente: 50.244 parole su 50.244 dopo 14.011 cicli.
- Velocità a 16 tile, 16 corsie, stesse corse (MISURATO, `risultati/tile-misura-16g16.txt`):
  - lotti nuovi / lotti vecchi: **1,54-1,77×**;
  - lotti nuovi / Verilator: 0,94-1,55× in queste 5 corse, 1,02-1,69× in altre 4 (`tile-corsie-16g16.txt`);
    mediana sulle 9 corse **1,13×**. I lotti vecchi sono misurati solo nelle prime 5 corse: lì 0,53-1,01×.
  - con 8 corsie invece di 16 (metà stato), nelle 4 corse di `tile-corsie-16g16.txt`: 1,27-2,32×, mediana 1,58×;
    nelle stesse 4 corse le 16 corsie danno 1,02-1,69×, mediana 1,20×. In ogni corsa 8 corsie vanno meglio di 16.
- A 4 tile (codice da 11,6 a 3,6 MB): lotti nuovi 1,56-2,06× Verilator, lotti vecchi nelle stesse corse 0,96-1,40×.

Il risultato è buono: il problema del codice è risolto (sotto quello dei 4 tile di prima) e i lotti sono di nuovo
davanti. Per arrivare al 2× a 16 tile manca lo stato: a ogni ciclo i lotti toccano ancora circa 80 MB con 16 corsie
(STIMATO dal conto di `RISULTATO-16tile.md` §4, la disposizione non cambia le parole toccate). Un indizio, non una
prova (STIMATO, 4 corse rumorose): con 8 corsie (40 MB) la mediana sale da 1,20 a 1,58 nelle stesse corse.

## 2. Come è fatto (MISURATO dove ci sono numeri)

- `tile/tile_comuni.py`: divide il chip in tile e parte fuori con la mappa delle istanze e controlla che le copie
  siano uguali per posizione. Esito a 4 e 16 tile: uguali; l'unica differenza è la costante del numero dell'hart, che
  sta fuori dal tile e passa da una porta. Il controllo guarda sempre tutti i nodi, registri e memorie (nessun tetto
  al numero di differenze, correzione del giro 1). Anche le costanti di fuori uguali in tutti i tile passano da una
  porta (il piano diceva di scriverle nel codice: risultato uguale, costa solo qualche copia per turno).
- `tile/genera_tile.py`: stato [fuori][tile 0]...[tile 15], ogni tile con la stessa disposizione [porte][registri]
  [nodi]; turni fuori 0, tile 1, fuori 2, tile 3 (punto fisso in 2 giri); i turni di tile spezzati in 29 pezzi da
  4.000 nodi, ognuno chiamato per i 16 tile con la base del tile; 32 porte (34 parole) per tile; memorie dei tile con il
  tile nell'indice; fronte: scritture, poi R, poi registri. Stessa interfaccia della classe di prima: il banco e
  `fai.sh` del giro 4 sono usati così come sono.
- A 16 tile (`/tmp/g5/16g16-tile/info.json`): turni di tile 108.241 e 38 nodi per tile, turni di fuori 28.748 e 48.876
  (uguali a quelli dei revisori del piano); NT 2.032.613 parole per corsia (prima 2.032.069: +544 per le porte).
- Generazione 25 s, 1,8 GB; g++ 32 s reali, 120 s di CPU, 0,33 GB (prima 902 s reali, 1.793 s di CPU).

## 3. Tempi contro la stima

Stima del piano: 5 giorni (da senior). Fatto in circa 2 ore di lavoro mio. Per la regola del progetto, un lavoro
finito molto prima della stima si rilegge da capo: la revisione qui sotto lo fa sul codice intero, non solo sul diff.

## 4. Prossimo passo (a 0 €)

1. **Piano B, parole strette** (`RISULTATO-16tile.md` §5): lo stato toccato a 16 tile scende da 80 a circa 18-26 MB
   (STIMATO). Con lo stato a metà (8 corsie) la mediana è già 1,58× (STIMATO come causa, 4 corse); con un quarto dello stato ci si aspetta di
   superare il 2× (STIMATO). Stima 3 giorni da senior.
2. **Subito e gratis:** usare 8 corsie per i chip grandi (mediana 1,58× invece di 1,20× nelle stesse corse), finché il piano B non c'è.
3. **Misure da rifare a macchina calma**, perché stasera anche i numeri vecchi sono più bassi del pomeriggio.

## Revisione

Piano: gstack `plan-eng-review` (0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSI) + revisore esterno (0, 0, 1, 1): pulito.

**Giro 1** sul codice intero, da capo:
- gstack `review` completa con `--all-specialists` (gli specialisti fatti dal revisore stesso, Codex non installato):
  **non pulito**, 0 CRITICO, 1 ALTO, 0 MEDIO, 3 BASSI. Ha costruito 16 chip sintetici (da 1 a 6 tile, pezzi da 1 a
  1.000 nodi): impronte uguali ai lotti vecchi su tutti; ha rigenerato i lotti a 4 tile, identici a quelli misurati.
- revisore esterno (un'altra istanza di Claude, solo file e domanda): **pulito**, 0 CRITICO, 0 ALTO, 1 MEDIO, 3 BASSI.
  Ha costruito 97 chip casuali (2, 3 e 16 tile, porte larghe, valori a 130 bit, pezzi da 1 nodo): 97 su 97 uguali
  all'interprete, ciclo per ciclo, su uscite, registri e memorie.
- Rilievi (lo stesso difetto è ALTO per uno e MEDIO per l'altro) e correzioni:
  - ALTO: `controlla()` si fermava dopo 20 differenze; con 22 tile o più le differenze ammesse (numero dell'hart)
    riempivano il tetto e due tile diversi passavano (controesempi di tutti e due i revisori: risultato sbagliato).
    Corretto: nessun tetto. I due controesempi ora sono rifiutati ("tile non uguali").
  - BASSO: il fronte si spezzava ogni 20.000 righe anche a metà di una scrittura di memoria (errore di compilazione).
    Corretto: ogni scrittura è un elemento intero. I due chip dei revisori ora compilano.
  - BASSO: nel §1 il confronto 1,13 → 1,58 mescolava serie diverse e diceva "prova". Corretto: 1,20 → 1,58 nelle stesse
    4 corse, STIMATO come causa; lotti vecchi solo nelle prime 5 corse.
  - BASSO: il piano diceva che le costanti uguali si scrivono nel codice; nel codice passano da una porta. Scritto.
  - BASSO: file dell'interprete senza intestazione; espressione dei tile senza risultati dava `IndexError`. Corretti.
  - Aggiunte le impronte a 40.000 cicli (trovate uguali da tutti e due i revisori).
- Sui chip veri i file generati dopo le correzioni sono identici byte per byte a quelli misurati (4 e 16 tile).

**Giro 2** (revisori nuovi, codice a 597c8749):
- gstack `review` completa con `--all-specialists`: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO. 94 chip casuali su
  94 uguali all'interprete (da 1 a 23 tile, pezzi da 1 a 1.000 nodi, valori fino a 200 bit); un mutante senza le porte
  prima del fronte viene scoperto; a 23 tile un tile diverso viene rifiutato; fronte spezzato a ogni scrittura: uguale.
- revisore esterno nuovo: **pulito**, 0 CRITICO, 0 ALTO, 0 MEDIO, 2 BASSI. Uguali all'interprete a 30 e 64 tile; tile
  diversi rifiutati a 30 e 64 tile (con il codice di prima del giro 1 erano accettati); chip veri rigenerati identici.
- I 2 BASSI, scritti come limiti con il motivo (nessuno dà risultati sbagliati, tutti e due falliscono in modo visibile,
  nessuno dei due c'è nei chip veri):
  - un nodo di fuori che legge la memoria di un tile diverso dal tile 0: il generatore accetta, ma g++ si ferma
    ("M<n> was not declared"). Nei chip Rocket/Gemmini `archi()` non trova letture di memoria fra parti diverse.
  - un'`--espressione` senza il gruppo del numero del tile dà `IndexError: no such group`: l'espressione deve avere
    il gruppo `(_\d+)?` come quella di serie.
- Segreti nel diff 2ffb5874..HEAD: nessuno (tutti e due i giri).

Giri: 2. Giro 1: 1 ALTO, 1 MEDIO (lo stesso difetto), 6 BASSI. Giro 2: 0 CRITICO, 0 ALTO, 0 MEDIO, 3 BASSI. Esito
dell'ultimo giro: pulito.
