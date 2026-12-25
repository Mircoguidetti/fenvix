# G4, ultima correzione: gstack `review` completa, tutti gli specialisti (commit 8b3d10b6, diff da 1504664a)

PR type: mixed (Python, documenti)

## Verdetto: PULITO. 0 CRITICO, 0 ALTO, 0 MEDIO, 1 BASSO
Il MEDIO di 23 e 24 è corretto. La correzione ha però tolto ogni limite di tempo dopo il `force`, e questo apre un piccolo buco nuovo (B1).

## Cosa ha verificato / cosa NON ha verificato
**Verificato, con comandi eseguiti (file in `/tmp/rev59/gstack`):**
- **Scansione "429 su 429"**, rifatta su una copia con il codice di questo commit (`scan.py`, `scan.out`): 96+56+109+56+56+56 = **429 fermate, tutte `stop_run`, 0 `WRONG`**. Sono 6 banchi, 56 momenti e 2 valori.
- **Corse senza fermata della stessa scansione:** in 319:33 ce ne sono 56 con righe diverse dal chip, e la frase del documento non ne parla. Le ho guardate (`d319.py`): sono tutte `order`, il limite 2 già noto. Non sono un difetto.
- **`prova_classi.py`**, tre casi rilanciati, exit 0: `190:1:right` dà `stop_run`; `522:2:before` e `554:0:before` danno `stop_run` senza errore e 3 `WRONG` con l'errore.
- **Errori messi da me nel guscio del seme 190** (`mut2.py`; `force` a 96, fermata a 111) e una fermata falsa in 334:99 (B1).
- **Diff e commenti**, letti per intero. Cartella rivista: nessun file cambiato.

**NON verificato:**
- il seme 235, che non ho rilanciato;
- gli altri 10 casi di `prova_classi.py`, quindi i numeri 815 e 106: il diff non tocca quei casi, valgono i conteggi di 23 e 24;
- la scansione prova solo `force` su uscite di 1 bit: quelle più larghe le coprono solo i semi normali;
- la corsa su GitHub, i Rocket, `prova_pico.sh`, `rifai_g12.sh`.

## Rilievi

### B1. BASSO: una fermata falsa, molto dopo il `force` e per un'altra uscita, è `stop_run`
**Causa:** `lab/rtl-fpga/g1-g2/fuzz_comb.py`, funzione `classify`, riga 330, `said = m and at and re.search(...)`. Senza `<= 10` basta che nel banco ci sia stato un `force`: non si controlla che il messaggio parli dell'uscita forzata.

**Prova** (`mut2.py`, seme 334, banco 99, `force` su `o4`, che qui non cambia niente; nel guscio ho messo una fermata falsa per `o0`):
```
130 force
[405] %Fatal: ... guscio fz: output o0 written by the bench (force) ...
now stop_run | before the diff WRONG
```
Senza l'errore il guscio non si ferma.

**Perché non è di più:** per nascondersi, un guscio dovrebbe fermarsi a torto con proprio quel messaggio. I banchi senza `force` sono circa 9 su 10 (`r.random() < 0.1`), e lì la stessa fermata è `WRONG`.

**Correzione più piccola:** leggere il nome in `force dut.NOME` da `tb{v}.sv` e chiedere lo stesso nome nel messaggio (`output NOME`, `l'uscita NOME`, `l'uscita costante NOME`). Non dovrebbe creare falsi allarmi: nelle 429 fermate giuste il nome coincide 429 volte su 429. La correzione stessa non l'ho eseguita.

## Risposte alle domande
**1. Il rilievo è corretto?** Sì.
- **Guscio giusto mai `WRONG` per un `force`:** nessun caso trovato, 429 su 429 più i semi 190, 522 e 554. La distanza massima fra `force` e fermata è 21 unità. Il conto torna anche leggendo il codice: il banco ha sempre `#5 clk`, il guscio controlla al cambio o al fronte dopo, e il confronto è `< fermata - 10`.
- **Guscio sbagliato prima della fermata:** resta `WRONG`. Seme 190, `o0` sbagliata solo per un tratto:

| Errore fra | Adesso | Nota |
|---|---|---|
| nessun errore | `stop_run` | prima del diff `WRONG`: era il falso allarme |
| 50 e 55 (prima del `force`) | `WRONG` | |
| 97 e 100 (dopo il `force`) | `WRONG` | ora queste righe si confrontano |
| 102 e 109 (ultimo periodo) | `stop_run` | non confrontato: è scritto in testa al file |

- **Difetto nuovo:** solo B1.

**2. Le frasi sono vere?** Sì.
- **`RISULTATI-g3.md`:** 429, 6 banchi, 56 momenti e due valori sono veri; "non salvata nel repo" è vero.
- **`RISULTATI-g4.md`, righe 6 e 7:** corrispondono al codice e ai rapporti 23 e 24 (per il seme 235 mi baso su quelli).
- **`fuzz_comb.py`, prime righe e commento:** descrivono la regola di adesso.
- **`prova_classi.py`:** `right` fa quello che dice.
- **`genera.py`, commento di `EFFECTS`:** la frase spezzata (B1 di 23) è a posto.

## Liste di gstack
- **Gate edits:** tolto il limite `<= 10` in `classify`. È giustificato dalla misura (429 su 429), con il resto B1. Il confronto delle righe è più severo di prima.
- **Testing, reliability, targeted:** B1. **Maintainability, security, performance, simplification, cross-cutting:** niente di provato.
- **Non applicabili:** API, migrazioni, design, macchine a stati, SQL, LLM.
- **Edge-case audit:** fatto da me, in linea, con gli errori messi apposta. Nessun altro agente.
- **Non fatto della skill:** i comandi di gstack che scrivono registri o controllano il contratto, e Codex. Non ho letto i file di `sections/` e `references/`; delle liste degli specialisti ho letto quelle da testing a simplification, non le ultime (cross-cutting, reliability, state-machines, testing-reliability, targeted), che ho coperto a giudizio mio.
