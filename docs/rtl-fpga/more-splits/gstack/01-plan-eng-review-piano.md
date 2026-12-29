# plan-eng-review: più divisioni di lr10 fra le 8 FPGA (26/12/2026)

gstack, skill `plan-eng-review` (github.com/garrytan/gstack, commit `759ed42`), seguita a mano: gli script non sono installati. Modo: HOLD SCOPE. Oggetto: `../PIANO.md`. Scelte "decise da Claude, da rivedere".

## Step 0: che cosa serve davvero
- **Domanda:** quali sei divisioni provare. L'incarico dice quante, non quali. Sei semi a caso sarebbero la strada più semplice, ma i dati che abbiamo dicono già che cosa rende lenta una divisione: la FPGA più piena.
- **Che cosa c'è già e si riusa senza cambiarlo:** compilatore, confronto con il chip, pesi di `speed-ideas/weighted_split.py`, lettura dei registri di `multi-fpga/github/table.py`, misure di `words-1`.
- **Nuovo:** `pool.py` (molte divisioni in una volta, e il carico di ogni FPGA), `lr10.sh`, `table.py`, un file di GitHub.
- **NOT in scope:** cambiare il compilatore; spostare lavoro fra FPGA dopo la compilazione; altre forme del toro con la corsia; altri numeri di livelli.

## Architecture
```
chip (impronta 219896a3) -> pool.py nel container: ~20 divisioni -> stima della FPGA più piena -> le sei, salvate con l'impronta
   -> GitHub: divisione rifatta, stessa impronta o si ferma -> compile_multi -> run_chip 30 cicli -> table.py -> regole
```
- **[P2] Una divisione rifatta altrove può venire diversa:** l'impronta si controlla prima di compilare. Costa minuti, non l'ora di compilazione.
- **[P2] Il compilatore è cambiato** dopo le misure di `words-1` (`compile_multi.py`, `fronte.py`, `dividi.py`, `compile_lane.py`): serve il lavoro di controllo della regola 2.
- **[P3] Macchine:** 9 al massimo, concordate con il lavoro 2.

## Tests
- `pool.py` contro `split.py` sul chip a 3 × 3: file identici per `words` semi 2 (3%) e 3 (1%) (MISURATO). Su lr10 la divisione `words` seme 1 deve avere l'impronta di prima, `bfb3fb4a…`.
- `table.py` sulle misure di prima deve ridare le mediane pubblicate: 2.185, 2.065, 2.163, 2.165 (MISURATO: sì).

## Failure modes
Nel piano, §4. Nessuno resta silenzioso: impronta, confronto con il chip e lavoro di controllo falliscono tutti con un errore.

## Performance
19 lavori da circa 70 minuti, 9 alla volta: circa 3 ore e mezza; conferma e corse senza corsia circa altre 3 (STIMATO dai registri di `multi-fpga/gb`).

**0 critici, 0 alti, 2 medi, già nel piano.**

## Revisore esterno (istanza nuova di Claude, solo file e domande)
**Pulito: 0 critici, 0 alti, 1 medio, 2 bassi.** Corretti tutti prima di lanciare.
- Medio: la regola 4 usava due statistiche che vicino alla soglia possono dare esiti opposti. Ora è una sola, la mediana dei rapporti, e il 2% vale anche per la conferma.
- Basso: la stima che sceglie le sei non aveva un nome né un piano di riserva. Ora è nel piano, §1.
- Basso: il piano nominava lo script sbagliato.
Ha rifatto i numeri del piano dai dati: uguali.
