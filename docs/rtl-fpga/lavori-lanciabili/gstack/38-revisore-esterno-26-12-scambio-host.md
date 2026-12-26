# Revisore esterno: guasti nascosti dello scambio e programma host con la corsia (26/12/2026, sera)

Un'altra istanza di Claude, nuova a ogni giro, con i soli file e la domanda. Codex non è installato. Riassunto dei rapporti.

## Giro 1: non pulito (0 critici, 1 alto, 1 medio, 3 bassi). I due "sì" reggono
**Rifatto e giusto:** i conti dei 106 con `all_faults()` e `not_shown()`; la prova `lane_host.py`, stesso testo; nessun ramo confrontabile tocca `host-v4/` o `runtime-host/`; `motore4.cpp` conosce già la corsia, quindi lr10 dal caricatore in C si può fare (senza corsia, sul ramo `jg0mhu`, 12.000 cicli in 1.657 secondi).

| Voto | Rilievo e prova | Dopo |
| --- | --- | --- |
| ALTO | Lavoro 2, prova 9. `opening.py --scan` fallisce già oggi (13 righe mancanti, 20 con i file nuovi) e la riga da aggiungere stava in un file non permesso. L'albero di serie di `build_tree.py` è c63cefc3, dove `host-v4/` non c'è: prima e dopo sono uguali per forza. `owners_faults.py` dopo un commit dice `0 changed files` | prova riscritta con le parole del revisore, permesso aggiunto |
| MEDIO | Lavoro 2: `host-v4/RISULTATI.md` e i documenti di `runtime-host` diventano vecchi e non erano fra i file permessi | permesso aggiunto |
| BASSO | Lavoro 1: il ramo `claude/extra-exchange-formal` ha le prove matematiche degli stessi moduli e non era nominato | aggiunto fra le cose da riusare |
| BASSO | Il foglio non è ancora su `claude/agenti`; il commit 7a02d4fb7 non lo contiene | frase corretta; i thread si aprono dopo il salvataggio |
| BASSO | Nella prova 2 del lavoro 2 manca `credits.py` | aggiunto |

**Non verificato dal revisore:** il valore 1415 al posto di 771 (la prova non è finita nei suoi 110 secondi; qui era finita in 27 secondi più la costruzione), la corsa di `small-cl`, i giorni.

## Giro 2, revisore nuovo, sulle correzioni: **pulito** (0 critici, 0 alti, 0 medi, 1 basso)
- **BASSO:** `run.sh "graft host-faults K/N"` non si lancia dentro i due alberi (`fatal: not a valid object name: df25dcc4`) e cerca gli strumenti in `$HOME`. Con il checkout intero e `DEST` funziona: con `isa` 5 accettata, parte 1/40, 7 guasti visti su 7. Corretto con le parole del revisore.
- **Provato e giusto:** opzioni di `build_tree.py`; solo l'albero finito contiene la modifica; 13 righe mancanti in `opening.py --scan`, nessuna nostra; con `isa` 5 accettata `run_tests.py --seeds 200` passa; nessun permesso tocca i file dell'altro account; nessun workflow parte da queste cartelle.
- **Non verificato:** `host-faults` per intero, `host.py`, `stops.py`, `outside.py`, `faults.py` di `big-memories`; i giorni; la corsa di `small-cl`.
