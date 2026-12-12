# Prova 4: ibernazione selettiva (congelare e mandare in swap solo i processi che non servono, l'agente resta vivo)

Deciso da Claude, da rivedere.

## Perché, dai dati

- Prova 1 e 2: spegnere e riaccendere (R) libera più RAM di tutti, ma costa CPU e tempo al risveglio, e perde lo stato dell'anteprima. Perde contro lo swap sulle attese brevi.
- Prova 2 e collaudo a 60 s: congelare (F) impedisce al dev server di riportare in RAM le pagine durante l'attesa. Sulle attese di 12 s vale poco (4,5% di N), a 60 s di più (22 contro 58 MiB, una prova: da confermare con la prova 3, in corso).
- I limiti di F sono due:
  - ferma tutto il container, quindi anche l'agente se gira dentro la sandbox;
  - l'anteprima non risponde.
- Le pause dell'intera sandbox (E2B, Agent Sandbox suspend) hanno lo stesso limite: fermano anche l'agente.
- La differenza possibile, che coincide con quella indicata dal revisore esterno di Mirko: la **granularità**. Si fermano e si mandano in swap solo i processi che durante l'attesa non servono (dev server, language server, watcher). L'agente e quello che deve restare vivo continuano a girare. Niente riavvio: niente costo di CPU, niente perdita di stato. Vale per qualsiasi linguaggio, perché lavora sui processi.

## Banco

Stesso container della prova 1 (app Lovable, Vite), più un **agente finto dentro la sandbox**, un processo Python che a ogni ciclo:
- chiama un "modello" finto fuori dal container: un server HTTP che risponde in streaming per tutta l'attesa (W secondi, un pezzo ogni 0,5 s);
- poi chiama lo strumento: scrive un file sorgente con una classe Tailwind nuova e legge l'anteprima.

Correttezza: l'agente deve ricevere tutti i pezzi dello stream, senza errori né scadenze, e l'anteprima deve mostrare la modifica.

## Condizioni (W = 12 s e W = 60 s; 10 ripetizioni ciascuna; ordine casuale, seme 7)

- **N**: niente.
- **S**: swap su disco di tutti i processi, poi limite tolto (come S-libero); nessuna rilettura.
- **F**: congelamento di tutto il container più swap, scongelato alla fine.
- **H (ibernazione selettiva)**: SIGSTOP solo ai processi del dev server (npm, sh, vite, esbuild) più swap delle loro pagine; l'agente resta vivo e la sua memoria non viene toccata; SIGCONT alla fine dell'attesa, poi rilettura delle pagine.

## Misure

- RAM del container in attesa (come prova 1).
- Tempo dalla fine dell'attesa alla modifica visibile nel browser.
- CPU del container.
- **Correttezza dell'agente**: pezzi dello stream ricevuti / attesi, errori, durata del ciclo dell'agente.

## Previsioni (scritte prima)

- F: l'agente perde lo stream o lo legge tutto in ritardo alla fine (congelato), ciclo più lungo; RAM più bassa.
- H: l'agente riceve tutto in orario; RAM vicina a F (più la RAM dell'agente, che resta in uso); tempo di ritorno come S.
- S: RAM più alta di H a 60 s (ritocco del dev server).

## Regole (fissate prima)

- H vale se:
  - l'agente riceve il 100% dello stream in tutte le prove;
  - la sua RAM in attesa è più bassa di S di almeno il 10% di N a 60 s;
  - il tempo massimo di ritorno non supera quello di S di più di 0,2 s.
- F è "rotto" se in almeno una prova l'agente perde pezzi o sfora il ciclo di più di 1 s.

## Revisione del piano (revisore esterno) e piano corretto

Problemi gravi trovati e accettati:
1. H blocca l'anteprima come F. Il "Perché" lo dimenticava.
2. Il limite del cgroup in H non era definito: abbassato su tutto il container comprime anche l'agente.
3. H e S non erano alla pari sulla rilettura.
4. Il test dello stream non mostra il difetto di F, perché i dati restano nel buffer TCP.
5. La soglia del 10% è dentro il rumore.

Stato dell'arte (dal revisore, da citare):
- TideSand libera l'80% senza fermare i processi e rilegge al segnale del proxy.
- Crab, per i checkpoint, esclude già il processo dell'agente.
- H come meccanismo non è nuovo (freezer di Android per singola app, systemd freeze). Il pezzo non descritto da nessuno, per quanto trovato, è "fermare solo i processi non-agente durante l'attesa del modello".

Verifica fatta dopo la revisione: quante architetture tengono l'agente dentro la sandbox (fonti lette il 12/12):
- Cloudflare Sandbox, pagina "coding agents": "In the Devin, Cursor, Gemini, and OpenAI Agents API examples, the vendor worker process runs inside the sandbox".
- OpenHands V1: la sandbox Docker consigliata "runs the agent server inside a Docker container".
- LangChain: due schemi, "Agent IN Sandbox" e "Sandbox as Tool".

Quindi l'agente dentro la sandbox è comune. In quell'architettura la pausa dell'intera sandbox durante l'attesa del modello non si può usare, perché l'agente deve ricevere lo stream. Restano lo swap (ScaleOps, TideSand) e H.

### Piano corretto (deciso da Claude, da rivedere)

**Carico.** Una sandbox da agente di codice, non solo app builder:
- app Lovable con Vite (come prima);
- un **language server TypeScript** (typescript-language-server/tsserver) aperto sul progetto, che risponde a una richiesta prima dell'attesa;
- un **agente finto di peso realistico** (Node, circa 150-200 MiB di heap) che durante l'attesa legge lo stream dal modello finto fuori dal container.

**Condizioni (attese di 12 s e 60 s; 20 ripetizioni per H e S, 10 per N; ordine casuale, seme 7).**
- **N**: niente.
- **S**: uscita in swap delle pagine anonime di tutti i processi tranne l'agente, niente congelamento, rilettura 1,5 s prima della fine. È lo stile TideSand/ScaleOps, con l'agente escluso perché è attivo.
- **H**: gli stessi processi (dev server e language server) spostati in un cgroup figlio del freezer e congelati, poi uscita in swap delle stesse pagine, scongelamento e rilettura 1,5 s prima della fine. L'agente non viene mai toccato.

Nessun limite di memoria abbassato per nessuno. La swap cache inutile si toglie nel conteggio, come nella prova 1.

**Misure.**
- RAM del container in attesa (come prova 1).
- Tempo di ritorno: risposta del language server più file dell'anteprima.
- CPU del container.
- Agente: pezzi ricevuti, ritardo massimo tra un pezzo e il successivo.
- Una richiesta all'anteprima a metà attesa: latenza.
- Una scrittura di file a metà attesa: la modifica deve comparire nell'anteprima dopo il ritorno.

**Regole (fissate prima).**
- H vale se:
  - la RAM in attesa a 60 s è più bassa di S di almeno 5% di N, con il limite basso dell'intervallo bootstrap al 95% sopra il 5% ("non deciso" se l'intervallo contiene il 5%);
  - l'agente riceve tutti i pezzi con ritardo massimo tra pezzi sotto 1 s, come in N;
  - la modifica scritta durante l'attesa compare;
  - la mediana del tempo di ritorno non supera S di più di 0,1 s.
- A 12 s si riporta senza regola.
- Il costo di H (l'anteprima non risponde durante l'attesa) si riporta sempre.

Si lancia solo dopo la fine della prova 3, sulla stessa macchina.
