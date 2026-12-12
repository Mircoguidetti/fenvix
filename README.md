# fenvix

Liberare la RAM delle sandbox degli agenti AI mentre l'agente aspetta il modello.

Stato: pre-prodotto. Metodo attuale: "ricalcolare invece di conservare" (prime misure il 12 dicembre 2026). Nessun
codice del prodotto senza il "sì" del fondatore.

**Per riprendere il lavoro: leggi prima `docs/handoff.md`, poi `CLAUDE.md`.**

- `docs/handoff.md`: passaggio di consegne (dove siamo, cosa è dimostrato, prossimo passo, come lavorare con il fondatore).
- `docs/memos/agenti-ricalcolo.md`: il metodo attuale, le misure, le prove da fare. Da leggere per intero.
- `docs/memos/agenti-modo-diverso.md`: i concorrenti (MEXT, TideSand, Ambar, AgentZip, TenonAgent, SpecBox, piattaforme).
- `docs/memos/agenti-pulizia-runtime.md`: la "pulizia" con il garbage collector, misurata su Node senza guadagno.
- `lab/exp0-agenti/`: esperimento 0 (agente simulato, sandbox con language server e test watcher). README con le tre
  misure (pagine, pulizia, ricalcolo), dati in `risultati*/`, programmi in `script/`.
- `lab/confronto-pagine/prezzo_mext.py`: prezzo di listino di MEXT (non verificato).
