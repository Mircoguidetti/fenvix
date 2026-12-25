PR type: mixed (scripts/tooling, CI, casi di prova Verilog, documentazione)

# Giro 46, revisore esterno: **PULITO** (0 CRITICO, 0 ALTO, 0 MEDIO, 0 BASSO)

Commit `c59a3421` contro `647f7147`, solo `lab/rtl-fpga/g1-g2` e `.github/workflows/g1-g2.yml`. `genera.py` è identico nei due commit.

**Da sapere prima di chiudere (non è un difetto del codice):** su GitHub Actions il commit `c59a3421` non ha nessuna esecuzione. L'ultima (51668821484) è su `647f7147`, ancora in corso quando ho guardato. Il workflow parte solo se cambia `github/jobs.txt`, e questo diff non lo tocca. Su `647f7147` la parte `suite vecchio` deve fallire, perché lì ci sono ancora le tre attese vecchie. Per avere le prove intere di questo commit serve un push che cambi `jobs.txt`.

## Verificato
**(1) `prova_vecchio.sh`: nessun controllo perso, tutti cambiano ancora il codice di uscita.**
- Ho rimesso `esito=1` al posto di `bad $LINENO` nel file nuovo e l'ho confrontato con il vecchio. Restano solo: la funzione `bad()`, il commento in testa e le righe dei tre chip spostati (3 `gen_job`, 3 `echo`, 3 controlli). Quindi condizioni, `&&`, `||`, righe multiple e cicli `for` sono uguali carattere per carattere.
- I conti tornano: 113 `esito=1` nel vecchio; nel nuovo 80 `bad`, più 30 `esito=1` che avevano già un messaggio, più i 3 controlli tolti.
- Ho eseguito gli 80 controlli uno per uno, vecchio e nuovo, con `[`, `grep` e `cmp` finti e 64 combinazioni di vero/falso ciascuno: 5120 confronti, 0 esiti diversi, 3726 fallimenti, 0 fallimenti senza messaggio.
- `bad` non è mai chiamata in una sotto-shell o dopo una pipe. `bash -n` passa. `$LINENO` dà la riga giusta anche nelle forme su più righe (provato a parte).

**(2) I tre chip spostati: nessuna protezione persa, `genera.py` fa bene ad accettarli.**
- `mr.v`, `mp.v` e `mi.v` hanno lo stesso codice di `macro_parametro.v`, `macro_incollata.v` e `include_mancante.v`; cambia solo il nome del modulo.
- Su `647f7147` `genera.py` li accettava già (uscita 0 per tutti e tre): le tre attese "si deve fermare" erano già false.
- Le 6 righe nuove, eseguite con `prova_casi.sh`: 6 su 6 come attese (3 `same` con ultima riga `60 q 39`, 3 fermate con il nome della macro).
- Forme in più, fuori dalle righe della tabella:

| Caso | Chip (prima, ultima riga) | Guscio |
|---|---|---|
| `mr`, `` `define VELOCE `` in un file prima | `10 q 5`, `60 q 40` | non si costruisce, `FNX_GUSCIO_FERMO_la_macro_VELOCE_e_definita...` |
| `mp`, `` `define USA_VELOCE 1 `` in un file prima | `10 q 5`, `60 q 40` | non si costruisce, `..._USA_VELOCE_e_definita...` |
| `mi`, `-DFPGA_XILINX -Iinc`, l'header ora esiste e definisce `VELOCE` | `10 q 5`, `60 q 40` | non si costruisce, `..._FPGA_XILINX_e_definita...` |
| `mi`, `-Iinc`, header presente ma ramo non preso | `10 q 4`, `60 q 39` | uguale |
| `ne` (mio): nome incollato dentro una macro dentro un'altra | `10 q 4`, `60 q 39` | uguale |
| `ne`, `-DUSA_VELOCE` | `10 q 7`, `60 q 42` | non si costruisce, `..._USA_VELOCE_e_definita...` |
| `ne`, `-DUSA_VELOCE -DUSA_TURBO` | `10 q 12`, `60 q 47` | non si costruisce, con i due nomi |

Nessun valore diverso in silenzio. Con il solo `-DUSA_TURBO` il guscio di `ne` si ferma anche se il chip non cambia: è una fermata prudente su una forma rara, uguale su `647f7147` perché `genera.py` è lo stesso. Non la conto come rilievo di questo giro.

**(3) `prova_casi.sh`: il controllo nuovo è giusto.**
- Confronta cartella, modulo e file, cioè proprio quello che decide la cartella del guscio (`gen-CARTELLA-TOP`).
- Sulle tabelle vere non ferma niente: 163 casi, 0 doppioni, e nessuna riga ha un numero di moduli diverso dal numero di chip.
- Provato su una copia con righe aggiunte:
  - stesso modulo con un altro file: si ferma, uscita 1;
  - doppione nel secondo modulo di una riga con due: si ferma;
  - `mr.v` contro `mr.v+mp.v`: si ferma;
  - stesso chip con altre opzioni: passa, come deve.

**Resto del diff:** i numeri nuovi di `RISULTATI.md` tornano (163 casi fissi, 12 in `round44`, 6 chip). Il workflow è YAML valido, e il commento sul ramo dice quello che fa.

**Lista gstack `review`:** Gate Integrity: i tre controlli tolti sono sostituiti da 6 righe più forti (chip e guscio confrontati), e la prova è qui sopra. Shell Injection, Completeness Gaps, Distribution & CI/CD, Repo Conventions: niente. Non pertinenti: SQL, Race Conditions, LLM Output, Async/Sync, Column/Field Name, LLM Prompt, Time Window, Timing-Dependent Tests, Keyboard-Count, Type Coercion, View/Frontend, Approval Classes.

## NON verificato
- `prova_vecchio.sh` intera: non eseguita, come chiesto. Non so quindi se tutte le sue attese tornano su questo commit.
- Gli altri 157 casi di `prova_casi.sh`: non rieseguiti.
- `fuzz_env.py` e `fuzz_scope.py`: nessun seme nuovo, perché `genera.py` non è cambiato.
- `gstack-gate-diff`: non ha stampato la sua riga di riepilogo con gli argomenti che ho usato; ho letto a mano tutte le righe tolte.

## Rilievi
Nessuno, di nessun voto.
