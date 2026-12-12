# Esperimento 0 (10-11 dicembre 2026): RAM recuperabile negli ambienti degli agenti

Copiato nel repo il 12 dicembre dalla cartella di lavoro della sessione (prima esisteva solo lì).

## Domanda

Un ambiente dove gira un agente di programmazione aspetta quasi sempre il modello. Quanta della sua RAM si può comprimere durante le attese, e quanto rallenta il lavoro?

## Come

- `script/agent.mjs`: agente **simulato**. Esegue strumenti veri (modifica + test, grep, lettura, typecheck, richieste al language server) su un progetto TypeScript, poi aspetta un tempo casuale al posto del modello. Non chiama un modello vero.
- Intorno all'agente girano un language server (`tsc`, `script/lsp_keeper.mjs`) e un test watcher (`vitest watch`), come in un ambiente reale.
- `script/run.sh`: tutto dentro un cgroup v1; memoria campionata ogni secondo (`mem.tsv`).
- `script/squeeze.py` (solo nelle prove `sq*`): imitazione del prodotto. Durante le attese spinge la memoria del cgroup in zram (lz4) e la lascia tornare quando il lavoro riprende.
- 3 prove normali (`base1-3`) e 3 compresse (`sq1-3`), circa 260 s ciascuna.
- Il progetto TypeScript usato (`repo/`, 595 MB) non è copiato qui.

## Risultati (`python3 lab/exp0-agenti/script/analyze.py lab/exp0-agenti/risultati`)

| | Normale | Compresso | Differenza |
|---|---|---|---|
| Memoria durante le attese (RAM + zram) | 566 MB | 193 MB | **−66%** |
| Tempo di lavoro per turno | 8.462 ms | 9.702 ms | +14,6% |
| Durata della sessione | 261,3 s | 262,5 s | +0,5% |

Rifatto in un secondo modo (awk sui `mem.tsv` e `squeeze.tsv`): normale 566 MB, compresso 193 MB, risparmio 65,9%.

## Cosa non dimostra

- L'agente è simulato: un agente vero può usare la memoria in modo diverso.
- Sessioni brevi (circa 4 minuti) su una sola macchina.
- zram con lz4, non NVMe; nessuna previsione delle pagine (le pagine tornano solo quando servono).
- Sono programmi Node.js: anche loro hanno un garbage collector, ma durante le attese l'ambiente è fermo e il GC probabilmente non gira (non l'ho verificato). Non dice niente su un programma Java che lavora di continuo, come la NameNode.
