# Prova 3: attese di 5 minuti, risultati

Deciso da Claude, da rivedere. Dati in `risultati/` (prima tornata, 40 prove) e `risultati/ripetizione/` (S-libero e F-pigro rifatte, 20 prove). Calcolo in due modi: `script/analisi.py` (metodo 1) e `script/analisi2.py` (metodo 2, indipendente, legge solo i JSON, media pesata sul tempo, densità contata a interi). Uscite in `risultati/analisi2.txt` (tutte le prove valide) e `risultati/analisi.txt` (metodo 1, solo prima tornata; sulla ripetizione dà S 57,7 e F 7,7 MiB).

## In breve

- Sulle attese lunghe la tecnica migliore misurata è **F: congelare la sandbox e mandare in swap la sua memoria, poi svuotare quello che resta in RAM**.
- F tiene **8 MiB** di RAM in attesa, contro i 210 MiB della sandbox normale: il 96% in meno, il 98% rispetto ai 346 MiB del primo minuto.
- Torna pronta in **0,34 s** di mediana e **0,45 s** al massimo, sotto la soglia di 500 ms.
- Con poca CPU di lavoro (u = 0,1 core), in un server da 8 vCPU e 30 GiB entrano:

| Tecnica | Sandbox per server | RAM in attesa | Tempo per tornare pronta (mediana / max) |
|---|---|---|---|
| Nessuna (N) | 131 | 210 MiB | 0,09 / 0,09 s |
| Swap dei nodi, stile ScaleOps (S-libero) | 376 | 58 MiB | 0,11 / 0,12 s |
| **Congelare + swap + svuotare (F-pigro)** | **585** | **8 MiB** | **0,34 / 0,45 s** |
| Spegnere e riaccendere (R-tardi) | 348 | 12 MiB | 2,25 / 2,97 s |

- F fa entrare circa **1,6 volte** le sandbox dello swap stile ScaleOps (585 contro 376).
- La regola fissata prima riguardava R: **R NON VALE**. R batte lo swap solo se u < 0,085 core e non batte mai F, perché ogni riaccensione costa circa 3,5 s di CPU.

## La correzione del revisore (perché c'è una ripetizione)

- Il revisore esterno ha trovato che nella prima tornata, dopo l'uscita in swap, restavano in RAM circa 80-95 MiB di "swap cache".
  - La swap cache sono copie delle pagine già scritte sul disco.
  - Il limite del cgroup non riusciva a toglierle: abbassandolo, il kernel libera prima la page cache.
  - La metrica le escludeva. Contandole, F e S salivano a circa 95 MiB e il verdetto si ribaltava a favore di R.
- Ho verificato sul container vivo:
  - abbassando il limite a 100 MiB la swap cache scendeva solo da 99 a 69 MiB;
  - `memory.force_empty` la porta a zero: usage 8,2 MiB, rss 0, cache 0.
- Ripetizione con `SVUOTA_CACHE=1`, uguale per S e F:
  - prima si fa l'uscita in swap, poi `force_empty` (per F dopo il congelamento);
  - si conta anche la CPU spesa dall'host per farlo (`cpu_host_s`, 0,2-0,3 s).
- Con lo svuotamento le due letture della RAM coincidono quasi:
  - lettura "prudente" (swap cache contata): S 58, F 8 MiB;
  - lettura "solo processi": S 68, F 19 MiB, che comprende circa 11 MiB di memoria del kernel stimata prima.
- Il tempo per tornare pronti è misurato a freddo, senza copie calde in RAM: F passa da 0,24 a 0,34 s di mediana.
- Le prove N e R-tardi non cambiano: R non usa swap, N non fa niente.

## Densità in tutte le letture (u = 0,1 core; metodo 2)

| RAM in lavoro | Lettura RAM in attesa | N | S-libero | F-pigro | R-tardi |
|---|---|---|---|---|---|
| N medio (210 MiB) | prudente | 131 | 376 | 585 | 348 |
| N medio (210 MiB) | solo processi | 130 | 334 | 585 | 348 |
| N primo minuto (346 MiB) | prudente | 123 | 318 | 585 | 348 |
| N primo minuto (346 MiB) | solo processi | 122 | 287 | 536 | 348 |

- F è prima in tutte e quattro le letture.
- Con u = 0,2 core la CPU diventa il collo di bottiglia per tutti: F 322, S 301, R 234.
- Il metodo 1 riproduce le medie del metodo 2 entro 0,4 MiB (S 57,7 contro 58,1; F 7,7 contro 8,1).

## Cosa si è visto in più

- **La RAM di N scende da sola dopo circa 110 s**: da 346 a 132 MiB, in tutte e 10 le prove, sempre nello stesso istante.
  - È reale: in S-libero, nello stesso istante, scende anche lo swap.
  - È un timer dentro il container. Quale processo sia non l'ho verificato.
  - Conseguenza: sulle attese lunghe il vantaggio contro "non fare niente" è più piccolo di quello calcolato sul primo minuto. Per questo la tabella dà anche le letture con N medio.
- **S-libero risale**: appena tolto il limite riprende circa 42 MiB in 2 s, poi fa uno scalino verso i 110 s, insieme al timer di N (minuti: 53 / 53 / 61 / 62 / 62 MiB). Congelato (F), resta fermo a 7,4 MiB per tutti i 300 s, con zero pagine rilette dal disco durante l'attesa.
- **Le 5 prove prima del riavvio della macchina** (20:43 UTC) sono le più lente della loro condizione.
  - Medie quasi uguali senza di loro (R-tardi 356 invece di 348).
  - I massimi di R-tardi vanno letti con questa nota.

## Cosa la misura copre e cosa no

Copre:
- container Docker, cgroup v1, swap su file nel disco virtio;
- una sandbox con un dev server Vite reale (app da 354-368 MiB);
- attese di 300 s;
- RAM, CPU del container più quella spesa dall'host, tempo per tornare pronta.

Non copre:
- **Agente dentro la sandbox.** F congela tutta la sandbox, quindi vale quando l'agente sta fuori. Con l'agente dentro serve la prova 4: congelare solo il contorno.
- microVM (Firecracker, E2B): servono balloon o virtio-mem, non misurato.
- Molte sandbox insieme sullo stesso server: la densità è calcolata, non misurata.
- Disco NVMe vero, swap sotto pressione reale, cgroup v2.
- Anteprima durante l'attesa: con F è ferma. Una richiesta aspetta lo scongelamento.

## Cosa vuol dire per il prodotto

La tecnica da mettere nel prodotto per le attese lunghe è F guidato dai segnali dell'agente. Quando l'agente aspetta il modello o l'utente, Fenvix:
1. congela la sandbox;
2. ne manda la memoria su disco e svuota la RAM;
3. la scongela quando arriva la risposta.

Lo swap dei nodi non sa quando la sandbox è ferma, quindi la lascia ritoccare le pagine. Il prossimo passo è la prova 4: lo stesso con l'agente vivo dentro la sandbox.

## Seconda revisione esterna (sui risultati corretti)

- Il revisore ha rifatto tutti i numeri con un suo metodo (media semplice e densità continua): coincidono.
- Ha confermato che lo svuotamento non favorisce S e F:
  - la page cache è esclusa per tutti;
  - S e F tornano a freddo: 80 MiB riletti dal disco dopo l'attesa, zero durante;
  - la CPU dello svuotamento è contata (0,21-0,29 s).
- Correzioni applicate:
  - la soglia u* passa da 0,11 a 0,085 (veniva dalla prima tornata);
  - la descrizione di come risale S-libero.
- Note lievi:
  - con 10 prove, il p95 è uguale al massimo;
  - 0,45 s di F sta sotto i 500 ms con poco margine;
  - la lettura "solo processi" è pessimista per F e R di circa 11 MiB.
- Verdetto del revisore: **la conclusione regge**, nei limiti dichiarati (un container, cgroup v1, agente fuori dalla sandbox).
