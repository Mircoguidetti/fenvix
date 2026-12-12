# Prova 2: far ripartire il dev server in fretta (variante R2)

Deciso da Claude, da rivedere.

## Da dove viene (dati della prova 1, `lab/exp3-contro-scaleops/RISULTATI.md`)

Il nostro metodo R libera il 93% della RAM durante l'attesa, contro il 49-50% di ScaleOps con swap compresso e il 77% con swap su disco. Ma riparte lento: 0,9 s in mediana e 1,29 s al massimo dopo la fine dell'attesa, contro circa 0,1 s di S. Per le regole fissate prima perde (ritardo ammesso +0,5 s).

## Dove va il tempo di ripartenza (misurato, `script/scomposizione.py`, 8 ripetizioni; `script/profilo.py`)

- `docker exec`: 0,08 s.
- Vite fino alla porta aperta: 0,51-0,60 s.
- Da porta aperta a tutti i 71 file serviti: circa 1,3-1,4 s (totale 1,82-1,99 s). Un secondo giro a caldo dura 0,06-0,07 s.
- Profilo dei plugin alla ripartenza (somma, con DEBUG):
  - react-swc: 1637 ms su 30 file;
  - vite:css: 1089 ms su 1 file (Tailwind/PostCSS di index.css);
  - component-tagger: 151 ms;
  - import-analysis: 110 ms.
- I file delle dipendenze già preparate (`node_modules/.vite/deps`) aspettano dietro a questo lavoro: 600 ms l'uno.

Quindi circa il 70% del ritardo è lavoro che Vite rifà da zero: trasformare gli stessi file, che non sono cambiati. Il risultato di quel lavoro pesa 4,0 MiB (sorgenti trasformati) contro 330 MiB di RAM del processo.

## Idea R2

Come R (spegnere, riaccendere 1,5 s prima), ma alla riaccensione Vite non ricalcola le trasformazioni dei file non cambiati. Le legge da una piccola cache su disco: chiave = plugin + percorso + hash del contenuto in ingresso.

È ancora "ricalcolare invece di conservare" per i 330 MiB del processo. Si conservano solo i 4 MiB che costano più CPU da rifare.

Come: un plugin Vite aggiunto alla configurazione (il cliente non cambia il suo codice: si avvia Vite con una configurazione che importa la sua e aggiunge il plugin). Il plugin avvolge l'hook `transform` dei plugin costosi (react-swc, component-tagger) e salva e rilegge il risultato.

vite:css è più delicato, perché registra dipendenze per l'aggiornamento a caldo (HMR):
- primo passo: solo react-swc e tagger;
- secondo passo: vite:css, solo se il controllo di correttezza passa.

## Controlli di correttezza (prima di misurare il tempo)

1. Byte identici: tutti i file dell'anteprima serviti con e senza cache devono essere uguali byte per byte (dopo aver tolto i `?v=` e i `?t=`).
2. Aggiornamento a caldo: si modifica un componente durante la sessione e la modifica deve comparire nel browser come senza cache.
3. File cambiato mentre Vite era spento: la cache non deve servire la versione vecchia (la chiave contiene l'hash del contenuto).

## Misura

Stesso banco e stesso programma della prova 1 (`prova.py`), con condizioni nuove:
- R2-anticipato: R2 riacceso 1,5 s prima;
- R2-tardi: R2 riacceso a fine attesa.

Confronto con S-zram-lz4, S-zram-lzo-rle e S-disco. 20 ripetizioni per R2-anticipato e per gli S, 10 per R2-tardi, ordine casuale.

Le S si rifanno nello stesso giro, invece di riusare la prova 1, perché la macchina potrebbe essere cambiata.

## Previsioni (scritte prima)

- Ripartenza fino a tutti i file serviti: 0,6-0,9 s, invece di 1,8-2,0 s.
- R2-anticipato: pronto alla fine dell'attesa. Il tempo è quello della ricarica della pagina nel browser, circa 0,2-0,3 s.
- RAM durante l'attesa: come R (circa 25 MiB), più la cache dei file su disco, che non conta nella misura principale.
- R2-tardi: circa 0,9-1,2 s.

## Regole (le stesse della prova 1, fissate prima)

- Contro S-zram: R2 vince se libera almeno il 37% di N in più e il suo tempo massimo non supera quello di S di più di 0,5 s.
- Contro S-disco: R2 vince se la sua RAM non supera quella di S-disco di più del 5% di N, il tempo massimo non è peggiore di più di 0,5 s, ed evita almeno 100 MiB di swap per risveglio.

## Limiti noti già ora

- Funziona solo per Vite: copre Lovable, Bolt e molti app builder, ma non Next.js. Il prossimo passo sarebbe verificare quanti usano Vite.
- La cache occupa disco (circa 4 MiB per sandbox).
- Il browser ricarica comunque la pagina e lo stato dell'anteprima si perde.
- Più CPU di S al risveglio: da misurare.

## Revisione del piano (plan-eng-review di gstack + revisore esterno, prove rapide del revisore)

Il revisore ha misurato tre cose che cambiano il piano:
- La cache delle sole trasformazioni di swc e tagger non accorcia la ripartenza: 2,12-2,39 s contro 2,06-2,25 s senza. Il blocco vero è Tailwind/PostCSS.
- La cache del CSS con chiave "hash di index.css" serve CSS vecchio, sia dopo una modifica a freddo sia con l'aggiornamento a caldo.
- Anche con tutto in cache la ripartenza resta 1,38-1,72 s, non 0,6-0,9 s, per l'avvio a freddo di Node e Vite.

Ricerca fatta dopo la revisione (fonti pubbliche, lette):
- Kubernetes ha lo swap dei nodi in GA dalla 1.34. Il blog ufficiale (5/10/2026) consiglia di appoggiarlo su SSD NVMe per le sandbox inattive.
- La guida Agent Sandbox per GKE usa lo swap su Local SSD per le sandbox degli agenti: 200 pod per nodo invece di 130.
- Quindi il concorrente gratuito e standard è "S disco" (swap su SSD), non la zram.

Contro S disco, R libera solo il 15,5% di N in più. Quel vantaggio viene soprattutto da circa 40 MiB che il dev server fermo ritocca e riporta in RAM durante l'attesa, più la swap cache.

### Decisione (deciso da Claude, da rivedere)

R2, cioè la cache delle trasformazioni, è sospeso:
- anche nel caso migliore misurato arriva al limite di 1,5 s;
- dipende da Vite + Tailwind 3 + lovable-tagger;
- la chiave corretta per il CSS è complicata.

Si prova prima una variante più semplice e generale.

### Variante F: swap + congelamento

Come S, ma dopo l'uscita in swap i processi del container vengono congelati con il freezer del cgroup (`freezer.state = FROZEN`), così non ritoccano la memoria. Si scongelano 1,5 s prima della fine, insieme alla rilettura delle pagine.

Niente riavvio, niente ricarica della pagina, nessuna dipendenza da Vite.

Condizioni:
- F-disco e F-zram-lz4 (20 prove ciascuna);
- di nuovo, nello stesso giro, S-disco e S-zram-lz4 (20 ciascuna), N (10) e R-anticipato (20).

Previsioni scritte prima:
- F-disco: RAM vicina a R (25-40 MiB), tempo vicino a S (0,1-0,2 s);
- F-zram: RAM poco sotto S-zram (circa 140-170 MiB), perché il residuo compresso resta.

Regole:
- F contro S: vale come miglioramento se libera almeno il 10% di N in più con tempo massimo non peggiore di 0,2 s.
- F contro R: le regole della prova 1, con F al posto di S.

Limite già noto: con il container congelato, l'anteprima aperta dall'utente non risponde durante l'attesa. Con S risponde, solo più lenta; con R è spenta. Va detto nel risultato.

Da capire a parte, senza misure: se un prodotto "F" ha spazio, visto che ScaleOps potrebbe aggiungere il congelamento facilmente.
