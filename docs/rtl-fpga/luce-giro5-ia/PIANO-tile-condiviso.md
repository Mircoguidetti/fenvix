# Piano A: lotti con il codice dei tile scritto una volta (19/12/2026)

Richiesta: Mirco, 19/12 22:17 UTC, "Allora, intanto fixa quella della seconda chip a 16 blocchi", sì al piano A di
`RISULTATO-16tile.md` §5. Costo 0 €. Tutto in `lab/rtl-fpga/luce-giro5-ia/tile/`; generatore, banco, interprete e
convertitore del repo usati da fuori, non cambiati.

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO prima del piano** (`tile/tile_comuni.py` su 4 tile): le copie si corrispondono per posizione nell'ordine
  del file (k-esimo nodo del tile t = k-esimo nodo del tile 0): 108.279 nodi, 11.887 registri, 48 memorie per tile,
  stessa operazione, larghezza, interi e argomenti. Unica differenza: un nodo per tile (`mux`, posizione 99.565) legge
  una costante di fuori che vale 0, 1, 2, 3 (il numero dell'hart). Archi combinatori: 2.380 da fuori ai tile, 348 dai
  tile a fuori, 0 fra tile diversi.
- **MISURATO dai due revisori del piano** (loro programmi in `/tmp`, RIPORTATO; da rifare nel passo (a) con
  `tile_comuni.py`): a 16 tile 2 turni di tile (108.241 e 38 nodi per tile), turni di fuori 28.748 e 48.876 nodi;
  ogni `memr` di un tile legge una memoria del suo tile; nessuna scrittura né `next` attraversa il confine, salvo 16
  `next` (uno per tile) che prendono un ingresso; nessuna uscita del chip viene dai tile; l'unica costante di fuori
  letta dai tile è quella dell'hart.
- **NON verificato:** tutto il resto (è il piano).

## Problema e obiettivo

A 16 tile i lotti fanno 0,81-0,96× Verilator (mediana 0,90); la causa stimata è il codice replicato 16 volte (45,3 MB).
Obiettivo: codice per ciclo intorno a 5 MB e lotti di nuovo sopra Verilator a 16 tile, misurati come prima.

## Come funziona

1. **Disposizione dello stato T.** Prima la parte fuori (ingressi, registri e nodi fuori dai tile, come oggi), poi 16
   regioni di tile tutte uguali: [porte d'ingresso del tile][registri del tile][nodi del tile], nello stesso ordine per
   ogni tile. Il valore k del tile t sta in `base_t + rel_k`. Una "porta d'ingresso" è un valore di fuori (nodo,
   registro, ingresso o costante diversa fra tile) letto dal tile: per ogni tile si copia nella sua porta prima di
   calcolare il tile. Le costanti uguali in tutti i tile si scrivono nel codice come oggi (nota dopo il codice: nel generatore passano anche loro da una porta, vedi `RISULTATO-tile-condiviso.md` §2).
2. **Ordine di calcolo.** Turni: fuori 0, tile 1, fuori 2, tile 3, ... Ogni nodo va nel primo turno dopo i suoi
   argomenti; per i tile si prende il turno più alto fra le 16 copie dello stesso nodo (così il codice è uno solo).
   Si ripete finché nessun turno cambia. Dentro un turno: ordine del file (che è topologico).
3. **Codice.** Ogni turno di tile si spezza in pezzi da circa 4.000 nodi come `pezzi()` del giro 4 (un turno intero
   da 108.241 nodi non si compila: i revisori del piano l'hanno fermato dopo 500 s, un pezzo da 4.000 nodi compila in
   2 s), ognuno una funzione `tile_eval_J(V* Tt, int t, int base)` nel suo file, scritta una volta dal tile 0 con
   offset relativi (stesso generatore di operazioni del giro 3 e 4, via sottoclasse, con `p()` che dà `Tt[rel]`);
   `eval` chiama, per ogni pezzo, i 16 tile (`Tt = T + base_t`; fra tile non ci sono archi, quindi l'ordine fra tile
   non conta), dopo aver copiato le porte d'ingresso del turno. Le memorie
   dei tile: un vettore per memoria corrispondente, con il tile nell'indice. I turni di fuori: codice come oggi, con gli
   offset assoluti (un valore del tile t letto da fuori sta in `base_t + rel`).
4. **Fronte.** Come oggi: prima scritture delle memorie, poi R = valori futuri, poi registri = R; per i tile, una
   funzione condivisa chiamata 16 volte con la sua parte di R. Prima del fronte si ricopiano le porte d'ingresso (per i
   `next` e le scritture che leggono valori di fuori).
5. **Stessa interfaccia** della classe `Lotti` di oggi (costruttore `Lotti(int)`, `NB`, `B`, `scrivi`, `eval`,
   `fronte`, `leggi`): il banco
   `banco_lotti_rocket.cpp` e `fai.sh` del giro 4 si usano così come sono; `modello.mappa` con gli offset nuovi e i
   registri nello stesso ordine di oggi (così le impronte dei registri si confrontano con i lotti vecchi). I lotti nuovi
   nascono dal FNX-IR rifatto con la mappa delle istanze (`/tmp/g5/*-ist/chip.fnx`): stessi id e stesso ordine di
   quello delle misure, cambiano solo i numeri nei nomi di 644 registri a 16 tile (164 a 4; revisori del piano).

## Passi e stime (STIMATO, da senior, lavoro per lavoro)

| Passo | Cosa | Stima | Motivo |
| --- | --- | --- | --- |
| (a) | corrispondenza delle copie, porte d'ingresso, disposizione di T (`tile_comuni.py` + disposizione) | 1,5 giorni | la corrispondenza c'è già; restano porte e offset |
| (b) | turni di calcolo e controllo a metà strada | 1,5 giorni | punto fisso sui turni, prova che ogni nodo ha gli argomenti pronti |
| (c) | generatore: funzioni condivise di eval e fronte, memorie dei tile, chiamate per tile | 1 giorno | sottoclasse del generatore del giro 4 |
| (d) | prove e misure: impronte uguali ai lotti vecchi, interprete, velocità | 1 giorno | prove già scritte, si usano da fuori |

Totale 5 giorni. Se finisce molto prima o molto dopo, il codice si rilegge da capo (regola del progetto).

**Controllo a metà strada (dopo b):** se i turni di tile per ciclo sono più di 4, il codice condiviso si spezza in
tanti pezzi piccoli: si misura subito `size` e una corsa breve prima di andare avanti. Dopo (c): se il codice dei
lotti a 16 tile supera 15 MB (3 volte la stima di 5,3 MB), mi fermo e cerco perché prima delle misure.

## Prove (tutte salvate in `lab/rtl-fpga/luce-giro5-ia/risultati/`)

1. Impronte dei registri di tutte le 16 corsie uguali ai lotti vecchi (che sono uguali all'interprete) dopo 200, 2.000
   e 40.000 cicli, a 4 e a 16 tile; dump della corsia 1 uguale al dump vecchio per posizione e valore (non per nome).
2. Interprete della fase 1 contro i lotti nuovi a 4 tile (14.011 cicli, programma finito) con `prova_interprete.py`.
3. Velocità come in `RISULTATO-16tile.md` §4: 5 corse alternate sul core 2 contro lo stesso Verilator delle misure di
   prima (`vl3` a 8 e 16 tile, `vl` a 4 tile, dove `vl3` non c'è), con 16 corsie, a 4, 8 e 16 tile; dimensione del codice con `size`.

## Piano B, C, D

- **B (se i turni sono troppi o il codice non scende):** condividere solo il turno più grande del tile (1.731.856 nodi
  su 1.732.464 secondo il revisore del giro 4, RIPORTATO) e lasciare il resto come oggi.
- **C (se la velocità non sale abbastanza):** parole strette (piano B di `RISULTATO-16tile.md`, 3 giorni).
- **D (costa, serve il sì di Mirco):** una macchina con più cache per core.

## Revisione del piano

gstack `plan-eng-review` completa (passi a mano dove gli script scrivono log) + revisore esterno nuovo.
- gstack: 0 CRITICO, 0 ALTO, 1 MEDIO, 4 BASSI. Esterno: 0 CRITICO, 0 ALTO, 1 MEDIO, 1 BASSO. Pulito per la regola del
  progetto (zero critici e zero alti).
- MEDIO (tutti e due): i turni di tile vanno spezzati in pezzi (scritto al punto 3).
- BASSI: `controlla()` non guardava il tile della memoria letta né i `next` e le scritture (aggiunto in
  `tile_comuni.py`); quale FNX-IR si usa e confronto del dump per posizione; `vl` a 4 tile; interfaccia completa.
- Le correzioni del piano ripassano dai revisori insieme al codice.
