# Corsia veloce con il calendario vero (19/12/2026)

Richiesta: Mirco, 19/12 07:45 UTC ("Falli partire"), sul passo 3 di `luce-giro4/RISULTATO.md` §7: costruire il
calendario vero con latenza per core, in un file separato che usa il compilatore della fase 2 da fuori, e misurare
quanto del guadagno della corsia veloce resta su PicoRV32 e Rocket; se possibile anche il Rocket a 64 core su 8 FPGA.
Costo: 0 €. Nessun file del motore, del compilatore, dell'interprete o del giro 4 è cambiato: tutto è in
`lab/rtl-fpga/corsia-calendario/` (README lì) e li usa da fuori.

**Cosa vendiamo e a chi** (`PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di
chip che usano Verilator. Qui non ci sono numeri di mercato.

Etichette: MISURATO (oggi, da noi), STIMATO (calcolo o modello nostro), RIPORTATO (fonte terza o altro file del repo),
DICHIARATO (venditore).

## Cosa ha verificato / cosa NON ha verificato

- **MISURATO:** calendari veri a lista con latenza per core (VCPL in cicli del motore) su PicoRV32 (1 e 16), Rocket
  piccolo e grande a 1 core, Rocket grande a 6 core (Parendi 3×3), Rocket a 64 core su 8 FPGA (§5); ogni calendario
  ricontrollato da una funzione indipendente (zero errori su tutte le corse); con la corsia vuota il calendario ridà
  gli stessi tempi del compilatore, nodo per nodo, in ogni corsa; il compilatore di oggi al suo meglio (più k, con e
  senza spostamento di alberi); i file dei chip sono gli stessi del giro 4 (sha256 uguali).
- **STIMATO:** niente nei numeri del calendario. La velocità vera è f / VCPL: le frequenze restano quelle del giro 4
  (STIMATO, NON verificate).
- **NON verificato:** che un core veloce (latenza 2-4) giri alla frequenza dei core a 14 stadi (sintesi, fase 3);
  che una corsia "a gruppo" (8 core veloci che condividono i registri, fino a circa 1.400 registri, 8 risultati e
  circa 16 letture per ciclo) si possa fare su FPGA alla frequenza piena (sintesi, fase 3); il programma vero del
  motore con la corsia (qui si costruisce il calendario, non le istruzioni né la memoria dei registri).

## 1. Cosa c'è di nuovo rispetto al giro 4

Il giro 4 contava un **limite** con un modello (trovato 2,2-3,0× sui Rocket, prudente 1,4-2,2×). Qui il calendario
è **costruito**, con le regole vere del compilatore:
- l'insieme dei nodi veloci è quello del giro 4 (stesso programma `corsia.py`, non modificato);
- le loro istruzioni (tranne LLD/LST, che restano nel core della loro memoria) vanno nella corsia e il grafo si rifà
  con `calendario.pianifica` vero: invii, copie delle parole di stato e scritture nascono dalle regole del
  compilatore;
- il calendario è quello a lista del compilatore (stessa priorità, un nodo per ciclo per core, rete del toro con
  collegamenti e arrivi), con latenza Lf nei core veloci; un valore che passa fra corsia e core normali è un'istruzione
  SEND (ISA di oggi: parte dopo la latenza del produttore e arriva dopo L o Lf + salto + 1), un arrivo per ciclo per
  core;
- due forme di corsia: **gruppo** (8 core veloci che condividono i registri: un core largo 8, come conta il modello)
  e **separati** (8 core veloci da 1 posto, ognuno con i suoi registri: un valore fra due core veloci è un SEND);
- due forme di invio: **isa** (ISA di oggi) e **fuso** (un SEND parte il ciclo dopo il suo produttore: cambia
  l'hardware, quindi si confronta con oggi rifatto anche lui con l'invio fuso).

**Cosa il modello del giro 4 non vedeva (trovato leggendo il codice e misurato qui):** un valore che passa da un core
normale alla corsia costa nel modello L + salto (16 cicli con salto 2); con l'ISA di oggi è un SEND: L + L + salto + 1
(31 cicli). E il calendario a lista, con latenze corte, si allontana dal suo limite (già visto nel giro 4, E1).

## 2. Controlli (MISURATO)

- Corsia vuota → stessi tempi del compilatore, nodo per nodo (`controllo_senza_corsia: ok` in ogni `.json`;
  `assert` sempre acceso).
- `verifica` ricontrolla da capo ogni calendario: ogni arco, posti per ciclo e per core, collegamenti del toro, arrivi,
  VCPL. Zero errori su tutte le corse (`tabella.py` si ferma se uno non è zero). `prova_verifica.py`: su calendari
  veri zero errori, e 4 rotture fatte apposta (arco, posti, collegamento, VCPL) trovate tutte
  (`risultati/prova-verifica.txt`). Il revisore gstack ne ha provate altre 2 (troppi nodi nella corsia, due arrivi
  nello stesso ciclo): trovate.
- `limite`: sotto quel VCPL nessun calendario di quel grafo con quelle regole può scendere (cammino più lungo con le
  latenze vere; regola di Jackson per i core da 1 posto; per la corsia a gruppo testa minima + ⌈n/8⌉ − 1 + coda
  minima). In ogni corsa VCPL ≥ limite (`assert`).

## 3. Risultato sui chip che stanno in una FPGA

Tabella scritta da `tabella.py --md` dai `.json` (completa con tutte le varianti in `risultati/tabella.txt`).
Guadagno = VCPL di oggi / VCPL con la corsia, stesso chip e stesso k; per i piani B contro oggi rifatto con lo stesso
piano B (oggi non migliora quasi mai: il calendario di oggi a L 14 è già vicino al suo limite); `fuso` contro oggi
rifatto con l'invio fuso. "A lista" = calendario del compilatore com'è; piano B 1 = priorità corretta sulla catena
critica (`migliora`); piano B 2 = nodi veloci scelti con il calendario vero (`affina`); limite = sotto il quale non si
scende con l'insieme del piano B 2.

<!-- tabella: python3 lab/rtl-fpga/corsia-calendario/tabella.py --md -->
TABELLA_MD

**Contro il compilatore di oggi al suo meglio** (rilievo del revisore esterno, giro 1): il migliore di oggi su tutti
i k provati, con e senza spostamento di alberi (`oggi_migliore.py`, `risultati/oggi/`), contro la migliore corsia
(`tabella.py`, ultima parte):

<!-- python3 lab/rtl-fpga/corsia-calendario/tabella.py (ultima parte) -->
```
MIGLIORI_TXT
```

## 4. Cosa vuol dire (giudizio con i dati)

**Sì, una buona parte del guadagno resta, ma solo con un calendario migliore e con la corsia "a gruppo".**

1. *Con il calendario a lista di oggi ne resta poco.* Sui Rocket a 1 core il calendario del compilatore com'è dà
   1,24-1,78× (gruppo, isa), contro 2,2-3,0× trovati dal modello (MISURATO). Due cause, misurate: la priorità del
   calendario a lista ("cammino fino alla fine") non vede quando un nodo diventa pronto, e i nodi della catena critica
   aspettano un posto nei core normali (sul Rocket piccolo, 637 dei 997 cicli della catena critica sono attese di un
   posto, `catena_critica`); e ogni valore che passa fra core normali e corsia costa un SEND vero (31 cicli invece di 16).
2. *Con i due piani B torna quasi tutto, sulla corsia a gruppo.* Piano B 1 (priorità corretta sulla catena critica) e
   piano B 2 (nodi veloci scelti con il calendario vero) portano i Rocket a 1 core con 8 core veloci a **1,82-2,48×**
   allo stesso k, e il Rocket a 6 core a **2,06-2,12×**; con 16 core veloci il Rocket piccolo arriva a **2,97×**
   (MISURATO). Il calendario sta a 1-12% dal suo limite. Contro il compilatore di oggi al suo meglio (tutti i k, con
   spostamento di alberi e con lo stesso piano B 1): Rocket piccolo 2,37× (8 core veloci) e 2,84× (16), Rocket grande
   2,21×, Rocket a 6 core 1,96× (MISURATO).
3. *Con 8 core veloci separati (ognuno con i suoi registri, quello che si costruisce con i core di oggi) resta meno:*
   1,43-1,94× allo stesso k, 1,65-1,79× contro il migliore di oggi (MISURATO). Il piano B 3 (core assegnati dal
   calendario a gruppo) sposta poco (Rocket piccolo da 1,82× a 1,86×). Qui il collo è che ogni valore fra due core
   veloci diversi è un SEND.
4. *L'invio fuso non serve:* contro oggi rifatto con l'invio fuso il guadagno della corsia è uguale o più basso che
   con l'ISA di oggi (Rocket piccolo 2,39× contro 2,48×). L'invio fuso aiuta il motore senza corsia quasi quanto
   quello con la corsia: non è una leva della corsia.
5. *PicoRV32:* da solo 2,7-4,3× (gruppo) ma lì la corsia prende metà del chip (giro 4); 16 PicoRV32 1,5-1,6×.

Quindi la previsione del giro 4 si conferma nella forchetta prudente-trovato, **a due condizioni**: (a) un calendario
migliore di quello a lista di oggi (fatto qui: piani B 1 e 2, a 0 €, fuori dal compilatore); (b) la corsia a gruppo,
cioè 8 core veloci che leggono e scrivono gli stessi registri (fino a circa 1.400 registri da 16 bit, 8 scritture e
circa 16 letture per ciclo). La (b) è un banco di registri a molte porte su FPGA: è il punto da verificare con la
sintesi (fase 3), NON verificato. Sui core separati, che non chiedono hardware nuovo oltre all'inoltro, il guadagno
misurato è 1,65-1,79× contro il migliore di oggi sui Rocket.

Frequenza: tutti i numeri sono in cicli del motore. La velocità vera è f / VCPL, e il core veloce deve tenere la
frequenza dei core a 14 stadi (punto aperto del giro 4, NON verificato).

## 5. Rocket a 64 core su 8 FPGA

R64

## 6. Prossimi passi (a 0 €, con il piano B)

1. **Corsia a gruppo in hardware (il punto che decide fra 1,7× e 2,2-2,8×).** Prova a 0 €: sintesi di un banco di
   registri da 2.048 × 16 bit con 8 porte di scrittura e 16 di lettura sulla VU47P con Vivado (o, se Vivado non c'è
   gratis, Yosys + nextpnr su una FPGA simile, come stima). Piano B: due gruppi da 4 (meno porte per banco), da
   misurare con lo stesso programma (un valore fra i due gruppi è un SEND); piano C: core separati (1,65-1,79×, già
   misurato).
2. **Il calendario dei piani B dentro il compilatore della fase 2** (oggi sono fuori, in questa cartella): serve per
   il programma vero del motore. Il piano B 1 migliora anche il calendario di oggi su qualche chip (Rocket a 6 core da
   3.820 a 3.598 cicli a k 128, Rocket piccolo da 1.617 a 1.586): vale anche senza corsia.
3. **Core separati più vicini al gruppo:** il limite dei separati è 1,84-2,44× (tabella, colonna limite); la strada è
   un'assegnazione dei nodi ai core veloci che tenga insieme le catene (per esempio KaHyPar sul grafo della corsia,
   già nel repo).

## Revisione

REVISIONE
