# Giro 47 (chiusura) – skill gstack `review`, modalità piena, tutte le liste

PR type: mixed (applicazione + script di prova + CI)

## Verdetto: PULITO
0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO provati. Le correzioni dei giri 42-46 non hanno rotto niente che io abbia potuto provare.

## Verificato (con comandi eseguiti)
Letti: tutto il diff 74edd21c..HEAD di `directives.py`, `prova_casi.sh`, `cases/round41`, `cases/round44`, `github/jobs.txt`, workflow e `RISULTATI.md`; di `prova_vecchio.sh` letto in gran parte, e tutte le righe di controllo cambiate confrontate con un programma (punto 4). Letto anche il sorgente di Verilator 5.054.

**1. Fermata su `timing_off`** (`directives.py`, `build`)
- In Verilator `timing_off` agisce su: ritardi, `@`, `wait`, `fork` / `disable fork` / `wait fork`, ritardi dentro un'assegnazione (`V3Width.cpp` r. 901, 928, 955, 2568, 7106, 8516) e skew di un clocking (`V3AssertPre.cpp` r. 551). La ricerca `[#@]|\b(wait|fork)\b` li copre tutti. Restano solo gli avvisi su `process` e `semaphore` (r. 5469, 8074), che non cambiano valori.
- Le prove nuove servono. Con 74edd21c due di loro danno valori diversi in silenzio:
  - `a3`: chip `5 q 0`, `15 q 18`; guscio `8 q 11`, `18 q 18`
  - `f1`: chip `r 1`, `r 2`, `r 3`; guscio `r 0`, `r 1`, `r 2`
  - Con 74edd21c `a1` ed `e1` invece erano già giusti: oggi `genera.py` si ferma anche lì. È il prezzo, scritto, del cambio di metodo del giro 43.
- Miei casi in `/tmp/rev47/gstack/t`:

| caso | forma | esito |
|---|---|---|
| g1 | commento `tag` con una virgoletta dispari prima di `timing_off` | `genera.py` si ferma (`verilator -E` toglie la virgoletta) |
| g3 | `timing_off` che esce da una macro | `genera.py` si ferma |
| g4 | `timing_off` solo dentro il modulo, package con attese prima | `genera.py` si ferma (limite scritto) |
| g2 | `timeunit` + `timing_off`, nessun package | righe uguali (`6 q 11` ... `36 q 32`) |
| g7 | due file con `timing_off`, package con `event` e `->` | righe uguali |
| k1 | `timing_off` in un `ifdef`, package con `#3` | righe uguali; con `-DSIM_FAST` chip `5 q 0`, guscio fermo con `FNX_GUSCIO_FERMO_la_macro_SIM_FAST_e_definita...` |
| k2 | `timing_off` dato dal banco con una macro | righe uguali; con la macro del banco chip `5 q 0`, guscio fermo con `FNX_GUSCIO_FERMO_macro_TMODE_not_the_one_of_the_chip` |
| g5 | `lint_restore` nel package, `lint_save` prima | `genera.py` si ferma (limite scritto) |

**2. `_counts` per `public`**
- `V3PreProc::comment` conferma la regola. Con `// verilator public_flat_rd /* testo */` in un `ifdef` e `-DDBG` il chip stesso non compila (`BADVLTPRAGMA`) e il guscio si ferma: non è una fermata di troppo. Uguale in 74edd21c.

**3. `lint_off()` con `file_start`**
- `wall_package`, `wall_comment_after_package`, `wall_comment_before_package`: 3 di 3 come atteso.
- Caso mio con due file e `-Wall`: chip e guscio compilano e danno le stesse righe. Con un `lint_off` in un header il chip non compila per un avviso e il guscio sì: è il limite scritto al giro 43.

**4. Prove spostate e script**
- 6 casi delle tabelle, 6 come atteso: `timing_off_escaped_name`, `public_with_text_in_ifdef`, `empty_macro_in_operator`, `macro_defined_with_itself_defined`, `include_not_found_defined`, `timing_off_no_waits`.
- `--accetta-rapporto` in `empty_macro_in_operator` è giustificato: senza, `genera.py` si ferma solo per il `case full/parallel` del package `p1p`.
- `macro_verilator`: la riga che ora si cerca c'è (`guscio_mv.sv` r. 53).
- Prova negativa del controllo nuovo di `prova_casi.sh` (due chip con stessa cartella e stesso top), su una copia: si ferma, uscita 1.
- `prova_vecchio.sh`: confrontate da programma tutte le righe tolte che davano `esito=1` con quelle nuove. Cambia solo `esito=1` in `bad $LINENO`, tranne 6 righe: le 5 fermate passate a `round44` e quella di `macro_verilator` (la sesta fermata, `macro_of_itself`, stava in un elenco).
- `bad $LINENO`: provata a parte in tre righe di bash, stampa la riga e mette `esito=1`. Sintassi dei due script giusta (`bash -n`).
- "163 casi fissi": contati, 163.

**5. Prove a caso, semi nuovi**
- `fuzz_env.py` 18900:18907, 3 varianti: same 3, stop 7, genera_stop 5, discard 9; zero WRONG, WRONG_BUILD, GENERA_ERROR, PROOF_STOP.
- `fuzz_scope.py` 18950:18953: nessun valore diverso; 3 `other_order` (ordine, limite scritto).

## NON verificato
- `prova_vecchio.sh`, `rifai_g12.sh`, `prova_pico.sh` interi: vietati dal brief. Il risultato delle corse su GitHub Actions non l'ho guardato.
- Un package con `semaphore`, `timing_off` e `--no-timing`: `genera.py` si ferma nel convertitore, quindi il guscio non c'è e il confronto non si può fare.
- Gli altri 154 dei 163 casi: non rifatti.

## Liste della skill
- Checklist, primo passaggio: SQL, corse fra processi, uscite di LLM: non presenti nel diff. Comandi shell: `${3//+/ }` senza virgolette è voluto. Valori nuovi (`+` nella colonna dei chip): seguiti in `generate`, `one` e nel controllo `twice`.
- Controlli allentati (`gstack-gate-diff`: 23 punti segnati nei file di tutto il diff, quelli di questa cartella letti nel diff): le 6 fermate tolte da `prova_vecchio.sh` sono 12 casi più forti in `round44`; `--accetta-rapporto` è giustificato sopra.
- api-contract, data-migration, state-machines, performance, security, targeted: niente da segnalare o non applicabili.
- testing, testing-reliability, maintainability, simplification, reliability, cross-cutting: niente da segnalare. `Skeleton.timing_off` è stata tolta senza lasciare chiamate.
- Passaggio avversario: i casi g1-g7, k1, k2, c2, s1 qui sopra.
- Non fatto della skill: gli script di stato e telemetria, il contratto e la voce esterna (`gstack-outside-voice`); l'incarico chiedeva una lettura sola senza altri agenti.

## Nota, non è un rilievo
Il workflow `.github/workflows/g1-g2.yml` ora parte solo sul ramo `claude/project-thread-wjeslg`: su `claude/agenti` queste prove non partono più da sole. È scritto nel commento del file; va ricordato quando si unisce il ramo.
