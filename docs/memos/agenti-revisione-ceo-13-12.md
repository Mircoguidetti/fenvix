# Revisione CEO (gstack plan-ceo-review, HOLD SCOPE), 13/12 mattina

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- TraceLab e TideSand: letti su articolo, blog e dataset; i numeri del tempo di sessione rifatti poi in `lab/exp8-tracce`.
- Le decisioni della revisione CEO del 13/12 mattina e la correzione sulla voce esterna (91,6% blog contro 92,3% articolo).

**NON verificato (o non trattato):**
- I progetti aperti agent-freeze, agentbox #481, cheese #5099: solo i titoli dei risultati di ricerca, pagine non lette.
- Lo svuotamento su cgroup v2 (`memory.reclaim`), i risvegli in massa, le connessioni durante il congelamento, lo swap cifrato: elencati come rischi, non provati qui.
- Se un cliente paga: non trattato.

Deciso da Claude, da rivedere. Il prodotto e il cliente sono fissi (decisione di Mirco): liberare la RAM delle sandbox degli agenti durante le attese, per aziende che fanno girare quelle sandbox sui propri server.

## Premessa (0A)
- Problema vero: le sandbox occupano RAM mentre non lavorano, cioè mentre aspettano l'umano o il modello.
- Costo del non fare niente: con 800 MiB per sandbox (prova 4), un server da 30 GiB ne tiene circa 35; con 8 MiB in attesa ne tiene molte di più.
- La domanda di questa revisione: quale passo porta la tecnica (congelare + swap + svuotare, guidato dai segnali dell'agente) più vicino a funzionare per un cliente.

## Fatti verificati in questa revisione (fonti)
- **TraceLab** (UW, arXiv 2606.30560, blog e dataset pubblici CC BY 4.0) misura il tempo di sessione degli agenti di codice: umano 91-92%, generazione 3,3%, strumenti 4,8% (dati in [arxiv.org/html/2606.30560](https://arxiv.org/html/2606.30560) e [tracelab.cs.washington.edu](https://tracelab.cs.washington.edu/)).
  - Pausa umana: mediana 120 s (Claude), media 2.406 s.
  - Output mediano: 214 token a circa 47 token/s.
- **TideSand** (Berkeley, arXiv 2611.31118):
  - fa "speculative swapping" delle sandbox in attesa dell'inferenza, solo sotto pressione;
  - le ripristina quando arriva la risposta con chiamata a strumento;
  - throughput da 3,8 a 10 volte contro la prenotazione rigida;
  - non tratta l'attesa dell'umano.
- **Progetti aperti trovati** (titoli dai risultati di ricerca, pagine non lette: limite del servizio di lettura):
  - agent-freeze: congela agenti di codice inattivi in swap;
  - agentbox PR #481: agenti inattivi congelati e in swap;
  - cheese PR #5099: congela la sandbox inattiva e la sveglia alla prossima chiamata.

  La tecnica "congelare + swap" è nota. La differenza va cercata in tre cose:
  - lo svuotamento (8 contro 58 MiB della prova 3);
  - il congelamento selettivo con l'agente dentro (prova 4);
  - la politica guidata dai segnali dell'agente, misurata sulla densità.

## Alternative (0D) e scelta
- (a) Misurare il preavviso reale dallo stream.
- (b) Prova di densità con molte sandbox.
- (c) Prototipo come strato sopra Docker/Kubernetes.

Proposta di Claude: (c) + (b) insieme, cioè il prototipo usato nella prova di densità.

**Voce esterna** (agente indipendente). Prima un calcolo di mezza giornata sulle tracce TraceLab, con le pause umane tagliate allo spegnimento per inattività, perché il 92% viene da poche pause molto lunghe che le piattaforme spengono già. Poi il prototipo, che deve avere:
- cgroup v2, dove `force_empty` non esiste: si usa `memory.reclaim`;
- scongelamento alla prima richiesta all'anteprima.

Poi la densità contro la baseline più forte, "spegnimento + zswap", con soglie fissate prima:
- almeno 1,3 volte le sandbox;
- p99 del risveglio sotto 0,5 s;
- p99 dell'anteprima sotto 1 s;
- zero connessioni cadute.

Rischi da considerare:
- risvegli in massa;
- connessioni aperte durante il congelamento;
- segreti in swap, che serve cifrato;
- usura del disco;
- microVM.

**Decisione** (deciso da Claude, da rivedere): accetto l'ordine della voce esterna.
1. Calcolo sulle tracce: **fatto**, `lab/exp8-tracce/RISULTATI.md`.
   - Con lo spegnimento a 5-30 min, l'umano è il 37-57% del tempo acceso e il modello il 15-26%.
   - Preavviso dopo il messaggio dell'utente: 9,5 s di mediana.
   - Dopo un risultato di strumento basta solo nel 31% dei casi.
2. Prototipo `fenvixd` su cgroup v2 (`memory.reclaim`), con le due modalità (umano: tutta la sandbox; modello: solo il contorno) e lo scongelamento all'anteprima.
3. Prova di densità con molte sandbox, tracce rigiocate, baseline "spegnimento + zswap" e swap ripetuto, soglie scritte prima.

## Dove la voce esterna si sbagliava (con prova)
- "Il blog di TraceLab non riporta il 92,3%". Il blog dà 91,6%; l'articolo (arXiv 2606.30560) dà 92,3%. Il nostro calcolo dà 91,2%. Il punto vero, la coda delle pause lunghe, era giusto.

## Rischi aperti (da coprire nel prototipo)
- cgroup v2: lo svuotamento con `memory.reclaim` va misurato. Questa macchina ha la memoria su cgroup v1: serve un ambiente v2.
- Risvegli in massa e disco.
- Connessioni (websocket dell'anteprima, LSP) durante il congelamento.
- Swap cifrato.
