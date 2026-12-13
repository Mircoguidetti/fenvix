# Agenti: dove siamo dopo la prova 1 e cosa fare (memo di strada)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- Le prove 1-4 e la stima C0, con i dati nei `lab/exp3`-`exp7` e `exp5` citati (misure nostre, su una sola macchina, sandbox Vite).
- Le fonti sui concorrenti citate (blog Kubernetes, guida GKE, E2B, TideSand, Ambar, SpecBox), lette sulle pagine.

**NON verificato (o non trattato):**
- Che i numeri valgano su sandbox vere di clienti: le prove usano una sola app Vite, attese scelte o rigiocate, una sola macchina.
- La densità della prova 3 (585 contro 376 sandbox) è un calcolo da misure su poche sandbox, non una prova con molte sandbox insieme (lo misura la prova 6: stato in `lab/exp9-densita-vera/RISULTATI.md`).
- Se un cliente paga per questo: il memo non lo tratta.
- Lo stato di oggi: le prove 5 e 6 e la direzione su Kubernetes sono in altri file (`lab/exp8-tracce`, `lab/exp9-densita-vera`, `fenvixd-v1-piano.md`).

Deciso da Claude, da rivedere. Stato: bozza per la revisione CEO di gstack.

## Cosa vendiamo e a chi (una riga)

Software che libera la RAM delle sandbox degli agenti AI mentre aspettano il modello, venduto alle aziende che fanno girare quelle sandbox sui propri server o sul proprio Kubernetes.

## Cosa è provato (con link ai dati)

1. Prova 1 (`lab/exp3-contro-scaleops/RISULTATI.md`, 120 prove, due revisioni esterne). Su una sandbox vera di app builder (Vite):
   - il nostro metodo (spegnere e riaccendere) libera il 93% della RAM;
   - lo swap compresso in RAM (zram) libera il 49-50%;
   - lo swap su disco libera il 77-84%.
   - Ma riparte in 0,9 s (fino a 1,3 s) contro 0,1 s, e la pagina si ricarica.
   - Con le regole fissate prima non vince.
2. Dove va il tempo di ripartenza (`lab/exp4-ripartenza`):
   - avvio di Node e Vite circa 0,55-0,9 s;
   - Tailwind/PostCSS circa 1 s;
   - anche mettendo tutto in cache resta 1,4-1,7 s (misura del revisore esterno).
   - La strada "ripartire più in fretta" è sospesa.
3. Concorrente standard (fonti lette): Kubernetes ha lo swap dei nodi in GA dalla 1.34. Il blog ufficiale del 5/10/2026 e la guida GKE Agent Sandbox lo consigliano su SSD NVMe per sandbox inattive, con 200 pod per nodo invece di 130 (Chromium). È gratis.
4. In corso: variante F, cioè swap più congelamento dei processi durante l'attesa (prova 2, 110 prove). Prima prova: RAM come il nostro metodo, ripartenza come lo swap. Ma il revisore esterno ha mostrato che l'idea esiste già (Android cached apps freezer, `docker pause`, GKE Pod snapshots) e che rompe gli agenti che girano dentro la sandbox.

5. E2B (letto sulla documentazione): ha la pausa con memoria e anche il "reboot on resume" e le snapshot "filesystem-only". La sandbox riparte dal disco, buttando tutta la memoria: niente processi, niente cache, niente connessioni. È il nostro "ricalcolare" applicato a tutta la sandbox, agente compreso. La nostra differenza possibile è solo la granularità: buttare solo i processi ricostruibili e tenere vivo l'agente.
6. Mirco ha fatto rivedere la prova 1 a un agente esterno. Soglie proposte, che adotto (deciso da Claude, da rivedere):
   - RAM almeno -80%;
   - ripartenza p95 sotto 500 ms;
   - nessuna modifica al codice dell'agente;
   - nessun cambio nel risultato dell'agente;
   - risparmio misurabile per sandbox, cioè densità con 10, 50 e 100 sandbox.

   Domanda strategica aperta: strato sopra sandbox esistenti, oppure controllo del runtime?

## Lettura onesta

- Il "ricalcolare invece di conservare" batte lo swap compresso sulla RAM, ma non batte lo swap su SSD. E perde sul tempo.
- I meccanismi di base (swap, congelamento, snapshot) sono gratuiti o già nei prodotti dei grandi.
- ScaleOps vende l'orchestrazione sopra questi meccanismi: quando, a chi, quanto, con quale rischio.
- Un vantaggio, se c'è, non è nel meccanismo. È nel sapere esattamente quando l'agente aspetta e quando riprende, e nel ripagare un costo misurato.

## Strade possibili

A. **Orchestrazione consapevole dell'agente.** Un piccolo agente sul nodo riceve dal framework dell'agente (OpenHands, LangGraph, SDK) i segnali "inizio attesa / fine attesa / strumento in arrivo". Con questi segnali sceglie per ogni sandbox swap, congelamento o spegnimento, e riporta la memoria prima del risveglio. Concorrente diretto: ScaleOps (dice di farlo senza segnali). Da verificare: se i segnali danno un vantaggio misurabile (RAM e ritardo) contro la stima basata sull'osservazione.

B. **Dove lo swap dei nodi non arriva.** Sandbox in microVM (Kata, Firecracker) su Kubernetes. Lo swap del nodo vede la memoria della VM come un blocco unico e non sa cosa c'è dentro. Da verificare con una misura: swap del processo VMM contro balloon o free page reporting. Contro: le piattaforme di microVM grandi lo fanno in casa (verdetto del memo di mercato).

C. **Misurare prima il valore in soldi.** Quante sandbox in più entrano per nodo, con swap su SSD contro swap più F contro nostro metodo, con molte sandbox insieme e attese vere (mediana 2,7 s). Se la differenza in soldi è piccola, nessuna variante si vende.

D. **Fermarsi sull'idea agenti.** Solo con dati completi al 100% (regola di CLAUDE.md). Oggi non ci sono: la prova 2 è in corso, e C non è fatta.

## Raccomandazione

C prima di tutto, perché decide se A o B valgono qualcosa. Una prova di densità: N sandbox per macchina, con le attese vere, in quattro modi:
- niente;
- swap su SSD di Kubernetes ("pigro");
- swap + F;
- nostro metodo.

Misura: quante sandbox entrano prima che peggiori il tempo di risposta.

## Aggiornamento (sera del 12/12, dopo la revisione CEO e le prove 2 e C0)

Revisione CEO (gstack, revisore esterno). Correzioni accettate:
- La strada A (segnali dal modello) è già pubblicata e open source: TideSand (proxy davanti al modello, prefetch quando arriva il nome del tool), Ambar, SpecBox. Non è una differenza.
- Il numero "200 pod invece di 130" viene dalla pagina gke-swap di Agent Sandbox, non dal blog di Kubernetes. Quella pagina si contraddice (120/130/140) e mostra latenze p99 alte a 200 pod (268 s).
- Lo swap di Kubernetes vale solo per i pod Burstable ed è passivo (agisce sotto pressione).
- La premessa di B era sbagliata: lo swap dell'host lavora a pagine anche sulla memoria delle VM.

Risultati nuovi (provato):
- **Prova 2** (`lab/exp4-ripartenza/RISULTATI.md`, 120 prove): congelare tutto il container (F) sulle attese di 12 s libera solo il 3-5% di N più dello swap. Lo swap su disco senza rilettura fa meglio di F. R non vince di nuovo: prova 1 replicata.
- **C0** (`lab/exp5-densita/RISULTATI.md`, stima rivista): contando anche la CPU, R perde sulle attese del modello in ogni caso. Riaccendere Vite costa circa 3-4 s di CPU per risveglio. Sulle attese di minuti R batte lo swap solo con meno di circa 0,15 core in lavoro, e lì i concorrenti veri sono la pausa dell'intera sandbox e F.

Verificato dopo (fonti lette):
- In molte architetture l'agente gira **dentro** la sandbox: Devin, Cursor Cloud Agents, Gemini, OpenAI Agents API (pagina "coding agents" di Cloudflare Sandbox) e OpenHands V1 (agent server nel container Docker). LangChain li descrive come uno dei due schemi principali.
- In questa architettura, durante l'attesa del modello non si può mettere in pausa tutta la sandbox, perché l'agente deve ricevere lo stream.

In corso:
- **Prova 3**: attese di 5 minuti, N / swap senza limite / F / R, con la CPU del container.
- **Prova 4** (piano rivisto): ibernazione selettiva, cioè congelare e mandare in swap solo dev server e language server, con l'agente vivo dentro la sandbox. Confronto con lo swap degli stessi processi. Controlli: stream dell'agente, modifica durante l'attesa, anteprima a metà attesa.

Lettura onesta a oggi:
- Il meccanismo "ricalcolare" (R) è battuto dallo swap sulle attese brevi e da pausa o congelamento su quelle lunghe.
- Le varianti di congelamento danno pochi punti di N in più dello swap.
- Non è ancora un motivo per chiudere: mancano le prove 3 e 4 e i carichi da agente di codice (language server).
- Ma il vantaggio, se c'è, sarà piccolo in RAM. Andrà cercato nella granularità (agente vivo) e nei casi dove lo swap non arriva.

## Aggiornamento (notte del 12-13/12): prova 3 finita e rivista

Indicazione di Mirco (12/12 sera): prodotto e cliente restano fissi. I risultati negativi servono a cambiare tecnica dentro il prodotto, non a rimettere in discussione il prodotto. Sono d'accordo: la tecnica cambia, il prodotto no.

**Prova 3** (`lab/exp6-attese-lunghe/RISULTATI.md`): 60 prove, due analisi indipendenti, due revisioni esterne.
- Attese di 5 minuti.
- Tecnica vincente F: congelare la sandbox, mandare la memoria in swap su disco, svuotare la RAM rimasta (`force_empty`).
- RAM in attesa: 8 MiB contro 210 di N (−96%); con lo swap stile ScaleOps 58 MiB.
- Pronta in 0,34 s di mediana e 0,45 s al massimo.
- Densità a u = 0,1 core (server da 8 vCPU e 30 GiB):

  | Tecnica | Sandbox per server |
  |---|---|
  | F | 585 |
  | Swap stile ScaleOps | 376 |
  | R | 348 |
  | N | 131 |

  F è prima in tutte e 4 le letture della RAM.
- Cosa la rende diversa dallo swap dei nodi:
  - sa quando la sandbox è ferma (segnale dell'agente) e la congela, così le pagine non risalgono;
  - svuota la swap cache, che senza pressione resta in RAM (80-95 MiB misurati).
- Limite: vale con l'agente fuori dalla sandbox. È il caso delle piattaforme dove l'agente chiama la sandbox come strumento, lo schema "Sandbox as Tool" di LangChain.
- Errore trovato dal revisore e corretto: nella prima tornata quella swap cache non era contata.

Direzione (deciso da Claude, da rivedere): il prodotto unisce due tecniche.
- Con l'agente fuori dalla sandbox: congelamento + swap + svuotamento, guidati dai segnali dell'agente.
- Con l'agente dentro: lo stesso, ma solo sui processi di contorno (prova 4, in corso).
- R (spegnere e ricostruire) resta un'opzione solo per processi che si ricostruiscono a costo quasi zero, non come tecnica principale.

## Aggiornamento (13/12 mattina): prova 4 e 4b finite, tre revisioni esterne

**Prova 4** (`lab/exp7-ibernazione-selettiva/RISULTATI.md`, 183 prove valide): agente vivo dentro la sandbox, con dev server Vite e tsserver. Si congela solo il contorno (H).

Cosa regge dopo le revisioni:
- **RAM:** H tiene la sandbox a 196 MiB contro 787 di N. Lo swap fatto una volta sola risale a 394 MiB. Lo swap ripetuto ogni 5 s (S2) arriva a 212 MiB, cioè quasi pari a H.
- **Costo:** per arrivare lì, S2 spende 1,5 s di CPU in più per minuto di attesa per sandbox e circa 570 MiB di swap in più, soprattutto all'inizio di ogni attesa. H no, perché i processi congelati non ritoccano le pagine.
- **Agente intatto:**
  - memoria;
  - stream: 120 pezzi su 120;
  - lavoro dopo il ritorno uguale a N.
- **Ritorno:**
  - con 1,5 s di preavviso: 0,24 s;
  - senza preavviso: 0,77 s di mediana, che scende a 0,44 s se nessun file viene modificato durante l'attesa. La soglia di 0,5 s è superata.

Cosa non regge (ritirato con dati):
- "H libera 158 MiB in più dello swap": era contro uno swap fatto una volta sola.

Domande aperte per la direzione:
1. Il preavviso dallo stream è realistico? Cioè quanto dura lo streaming degli argomenti di una chiamata a strumento: se più di circa 1 s, il ritorno è a 0,24 s.
2. Il risparmio di CPU e disco contro lo swap ripetuto vale soldi con molte sandbox? Serve una prova di densità vera (molte sandbox su un server).
3. Strato indipendente sopra le sandbox esistenti, oppure dentro il runtime (Kubernetes / Agent Sandbox)?
