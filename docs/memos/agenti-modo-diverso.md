# Pagine per gli agenti AI: c'è un modo diverso da MEXT? (12 dicembre 2026)

## Cosa ha verificato / cosa NON ha verificato

**Verificato:**
- I paper TideSand, AgentZip, Ambar, SpecBox, TenonAgent: letti (alcune citazioni solo da riassunto, segnate).
- Il confronto con l'esperimento 0 (−66% di memoria): misura nostra, calcolo rifatto con awk.

**NON verificato (o non trattato):**
- Il −66% viene da un agente simulato con attese scelte da noi (96% di attesa): non da agenti veri.
- Quanto costa il problema in dollari per cliente; che le piattaforme non lo facciano da sole (P4).
- Le pagine di CodeSandbox, Morph e Northflank: non aperte.
- Il memo è superato in parte (vedi la nota in alto): le azioni proposte non valgono più.

> **Superato in parte (sera del 12 dicembre).** L'analisi dei concorrenti resta valida. Le azioni proposte qui (lettura
> dei paper entro il 19 dicembre, prefetch, attese reali) sono state sostituite: la lettura è fatta, la "condivisione
> delle pagine" (alternativa B) è già fatta da AgentZip, la "pulizia" non ha dato guadagno su Node, e il metodo attuale è
> in `docs/memos/agenti-ricalcolo.md`.

Sessione office-hours (gstack), lavoro autonomo autorizzato da Mirko: "sì, cerca il modo diverso per gli agenti con gstack".
Le decisioni marcate "deciso da Claude, da rivedere" sono di Claude e vanno riviste da Mirko.

Etichette usate: [misurato] = nostro esperimento; [calcolo] = programma salvato e rifatto in un secondo modo;
[fonte] = letto sulla pagina originale; [venditore] = dichiarato dall'azienda, non verificabile; [non verificato].

## Cosa venderemmo e a chi (una riga)

Un componente software per le aziende che fanno girare sandbox di agenti AI (E2B, Daytona, Modal, Vercel, Blaxel e chi
fa agenti in casa): libera la RAM della sandbox mentre l'agente aspetta il modello e la riporta prima del comando successivo.
Si paga a pilot fisso, poi percentuale della RAM risparmiata verificata.

## Risposta breve

1. **Il problema è vero e conta.** Meta, Berkeley (gruppo di Ion Stoica), HKUST e Beihang ci hanno scritto paper nel 2026.
   Ambar (Meta + UT Austin): "memory capacity limits the number of agents that a server can support" e
   "more than 90% of CPU cores remain idle" [fonte]. È un buon segno: c'è un problema che costa.
2. **Il "modo diverso" che avevo proposto non è nuovo.** Usare il segnale del modello (l'agente aspetta → comprimo;
   arriva la chiamata a un tool → riporto la memoria) è già nei paper:
   - TideSand (Berkeley, 23 nov 2026, codice open source): "speculative swapping, which offloads the memory of sandboxes
     waiting on inference and restores it before their next tool call"; "the next tool-bearing model response signals
     that the agent is about to resume execution" [fonte].
   - AgentZip (HKUST, 10 set 2026): "aligns expensive compression with LLM waiting periods" e prefetch al ritorno [fonte].
   - Ambar (Meta, 25 nov 2026): avviso quando il server del modello inizia a scrivere una chiamata a un tool
     [non verificato parola per parola: era nella parte della pagina letta solo come riassunto].
   - SpecBox (Beihang, lug 2026): "identifies pending tool execution demands mid-LLM token generation" [fonte].
3. **Nessun prodotto in vendita lo fa ancora sotto il secondo** (per quello che ho trovato). Il più vicino è Blaxel:
   la memoria resta salvata e non si paga in "standby", ma lo standby parte dopo circa 15 secondi di inattività [venditore].
   Le nostre attese durano in media 12,6 s [misurato, simulazione]: con la soglia di Blaxel quasi nessuna attesa verrebbe usata.
   Altri: E2B pausa in ~4 s per GiB e riprende in ~1 s; Fly sconsiglia il suspend sopra 2 GB; Runloop non salva la memoria;
   Vercel fa pagare la memoria anche quando la CPU è ferma ("including idle time") [venditore].

Quindi: l'idea non è da chiudere (nessun dato lo dice: i paper confermano il problema e nessuno lo vende). Ma la differenza
non può essere "usiamo il segnale del modello": quello lo pubblicano già, e TideSand lo regala in open source.

## Noi rispetto ai paper (stessa scala)

Programma: `lab/exp0-agenti/script/confronto_paper.py`, rifatto con awk, stessi risultati [calcolo].

| | Memoria liberata | Costo in tempo |
|---|---|---|
| Noi, esperimento 0 (agente simulato, senza prefetch) | 566 → 193 MB = 2,93x, −65,9% [misurato] | lavoro +14,7% (+1.240 ms su 20 turni, circa 62 ms a turno) [misurato]* |
| AgentZip | fino a 8,7x (−88,5%); Linux normale 2,1x [fonte] | da 3,1x a 1,40x dopo prefetch [fonte] |
| Ambar | 5,9x agenti per server [fonte] | P99 fino a +6,3% [fonte] |
| SpecBox | picco −45,9% (misura diversa: sandbox avviate al volo) [fonte] | — |
| TideSand | throughput 3,8-10x rispetto alla riserva fissa [fonte] | — |

\* Il README dell'esperimento dice +14,6%: la differenza viene dall'arrotondamento delle medie; da sistemare nel README.

Il nostro −66% è buono ed è ottenuto senza prefetch. Per arrivare al livello di Ambar sul tempo (+6,3%) bisogna togliere
circa metà dei 1.240 ms (somma dei 20 turni, non per turno: correzione del 12/12): a ogni turno tornano dalla zram solo 13-15 MB (massimo ~60 MB) [misurato, `analisi_ritorno.py`].
Riportarli prima della chiamata al tool, invece che a colpi di page fault, è il prefetch che ci manca [stima, non misurato].

Attenzione onesta: nella nostra simulazione l'agente aspetta il 96% del tempo perché i tempi d'attesa li abbiamo scelti noi.
Ambar misura su agenti veri 72% e 81% [fonte]. Il nostro −66% "durante le attese" va quindi rifatto con attese reali.

## Premesse (Fase 3)

| # | Premessa | Stato |
|---|---|---|
| P1 | Il problema (RAM ferma nelle sandbox in attesa) costa soldi ai venditori di sandbox | Sostenuto da 4 paper e dal prezzo di Vercel [fonte]; quanto costa in $ per cliente: non verificato |
| P2 | Il segnale del modello è la nostra differenza | **Falsa**: già pubblicata (TideSand, AgentZip, SpecBox) [fonte] |
| P3 | Nessuno lo vende come prodotto | Vero per quello che ho trovato (11 piattaforme guardate); può cambiare in mesi |
| P4 | Le piattaforme non lo faranno da sole | Non verificato: Modal (1/3 dei ricavi dalle sandbox [fonte giornalistica]) ha i soldi per farlo |

## Possibili modi diversi rimasti (Fase 4)

- **A) Essere il prodotto che i paper non sono.** Componente installabile su Firecracker/gVisor/container, che porta
  il risparmio dei paper alle piattaforme medie (non Modal, che può farselo). Differenza: tempo di arrivo e integrazione,
  non l'idea. Rischio: TideSand è open source, quindi il "come" è gratis per tutti.
- **B) Condividere invece di comprimere.** Molte sandbox dello stesso cliente partono dalla stessa immagine (stesso Node,
  stesso language server, stesse librerie): le pagine uguali si potrebbero tenere una volta sola. Se i 4 paper lo fanno
  già: **non l'ho verificato** (ho letto solo gli abstract di AgentZip, SpecBox e TenonAgent). Si somma ad A.
  **Aggiornamento 12/12 (lettura completa):** B è già fatta da AgentZip (copy-on-write + compressione per differenza,
  76-96% di pagine uguali o quasi). Il modo diverso trovato è un altro: `agenti-pulizia-runtime.md`.

**Scelta: A + verificare B (deciso da Claude, da rivedere).** Motivo: A da sola è una corsa contro un codice gratuito;
B, se nessuno l'ha fatta, è un "come" diverso e misurabile sul nostro esperimento 0 (che lancia già più sandbox uguali).

## Un'azione (data e numero)

Entro il 19 dicembre 2026, se Mirko dice "sì": leggere per intero Ambar, TideSand, AgentZip e TenonAgent e rispondere
a una domanda: qualcuno di loro condivide le pagine uguali tra sandbox (B)? Solo lettura, nessun esperimento.

## KILL / CONTINUE

- **CONTINUE** per B se nessuno dei 4 paper fa la condivisione, e poi (con un altro "sì") se una misura su 10 sandbox
  uguali dell'esperimento 0 libera almeno il 30% in più rispetto alla sola compressione.
- Se B è già fatta: B si toglie dalla lista (solo B, non l'idea "pagine per agenti"); si resta su A o C con i dati in mano.

## Piano di misura (solo piano, niente esecuzione senza "sì")

1. Aggiungere a `squeeze.py` il prefetch al segnale di fine attesa: obiettivo lavoro ≤ +6,3% (livello Ambar) tenendo
   il risparmio ≥ 60%.
2. Rifare l'esperimento con attese prese da tracce reali (quota d'attesa 72-81%, come Ambar) invece che scelte da noi.
3. Per B: 10 sandbox uguali, misurare le pagine identiche (KSM del kernel, già presente in Linux, come primo strumento).

## Fonti (lette sulle pagine originali il 12/12/2026)

- Ambar: https://arxiv.org/abs/2611.35212 — TideSand: https://arxiv.org/abs/2611.31118 (codice: github.com/TideSand/tidelet)
- AgentZip: https://arxiv.org/abs/2609.11294 — SpecBox: https://arxiv.org/abs/2607.23933 — TenonAgent: https://arxiv.org/abs/2611.00051
- Piattaforme [venditore]: docs.e2b.dev/sandbox/persistence, daytona.io/docs/en/persistence, modal.com/docs/guide/sandbox-memory-snapshots,
  vercel.com/docs/sandbox/pricing, developers.cloudflare.com/containers/pricing, docs.fly.io/reference/suspend-resume,
  docs.blaxel.ai/Sandboxes/Overview, docs.runloop.ai/docs/devboxes/lifecycle
- Mercato (numeri delle aziende, non verificabili): E2B ~$120M di ricavi annui (dealroom), Modal $750M raccolti e
  "nearly a third" dei ricavi dalle sandbox (siliconangle), Daytona $60M a $1B di valutazione (pulse2).
- Le pagine delle piattaforme le ha lette un agente di ricerca; i 5 paper li ho fatti rileggere da un secondo agente
  con citazioni parola per parola. Le pagine di CodeSandbox, Morph e Northflank non sono state aperte: non verificate.
