# plan-eng-review: innesto delle memorie riempite da file (25/12/2026)

gstack 1.114.1.0, commit 225af3000430, skill `plan-eng-review`, seguita a mano: script e Codex non installati. Oggetto: `../CONTROLLO-25-12-memorie.md`, ramo al commit 62112e95.

## Scope
Chi innesta le modifiche 1-6 e quando; quando il traduttore prende la 1 e la 7; che cosa si sblocca. Una prova in una copia, nessun innesto. Ambito accettato.

## Architecture
- **La consegna dice "entrano così come sono". È vero, ma non basta:** `graft_check.sh` fa girare anche i lavori degli altri. La 2 è in conflitto con il compilatore, la 5 e la 6 rompono le prove di `host-v4`, la 3, la 5 e la 6 cambiano file di cui lo scambio tiene l'impronta.
- **Taglio dopo la 3:** è una tappa già provata dal lavoro (`prefixes.py`, tappa 3), e con quella `host-v4` passa.
- Alternativa scartata: ogni padrone la sua. Tre padroni non ci sono più, l'ordine lega gli altri, e due elenchi di impronte si rifarebbero sei volte.
- Alternativa scartata: tutto oggi, una mano sola. Tre lavori in corso si fermerebbero.
- Alternativa scartata: tutto dopo che hanno chiuso tutti. A3 cambierebbe gli stessi file del compilatore, e la 2 andrebbe riscritta.
- **La 7 allo stesso thread, non al traduttore:** il traduttore chiude senza riaprire la revisione. Ogni sua corsa vale solo per il commit che prova. Cambia la proposta di ieri: segnato "da rivedere".
- **Memorie grandi adesso:** P4 §3 dice che un lavoro aspetta un altro solo se ne usa il risultato. Del formato v4 non usa niente.

## Code quality
Una prova sola per i conflitti e per i lavori degli altri, che il thread dell'innesto rilancia con i commit di quel giorno.

## Tests
Il punto debole sono le impronte: riscriverle è un comando, e farebbe passare tutto senza aver provato niente. Prova 3: prima le prove, poi l'elenco.

## Performance
`graft_check.sh`: circa 7 minuti. `coverage_check.py mutants` intero dura circa tre ore: su GitHub Actions, solo sulle righe cambiate.

## NOT in scope
Innestare, scrivere ai thread, cambiare `works.csv`, l'innesto del traduttore in `converti.py`.

## What already exists
`build_tree.py --at`, `prefixes.py`, `opening.py`, `same.py`, `make_rtl.py`, `sources.py`. Si riusano.

## Failure modes
| Guasto | Come si vede |
| --- | --- |
| Il ramo comune fermo a metà | un solo push per innesto |
| Impronte riscritte senza prove | prova 3 |
| A3 parte prima di A | trappola, con un limite di un giorno |
| Conflitto con E3 su `sources.txt` | E3 ha la precedenza, l'elenco si riscrive |
| Bit alti dell'indirizzo persi nelle memorie grandi | lavoro 2, prove 1 e 7 |

## Esito
0 critici, 0 alti aperti.
