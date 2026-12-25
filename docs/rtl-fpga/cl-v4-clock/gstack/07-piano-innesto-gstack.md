# Revisione gstack `plan-eng-review` di INNESTO.md §2 e §3 (25/12/2026)

- **Bersaglio:** `docs/rtl-fpga/cl-v4-clock/INNESTO.md` §2 e §3, com'è nella cartella di lavoro (modificato e non ancora in un commit, sopra 7160daa7). Sola lettura: nel repository non è cambiato niente.
- **Skill:** `plan-eng-review` completa, senza domande: ai punti di approvazione vale la raccomandazione, segnata "deciso dal revisore, da rivedere".
- **Voce esterna della skill:** NON fatta (Codex non c'è, e a questa revisione era vietato lanciare altre istanze). La copertura esterna manca: la deve dare chi ha chiesto la revisione.
- **Registro delle revisioni di gstack:** non scritto (permesso solo questo file).

## Cosa ha verificato / cosa NON ha verificato
- **Eseguito qui:** `regola.py`; `check_crossings.tcl` con il Vivado finto di `cl-v4-clock/aws/`; gli script veri del kit (`build_all.tcl`, `synth_…`, `build_level_1_cl.tcl`, commit c0671419) in `tclsh` con comandi finti e il controllo messo nei due punti del piano; `cerca` e `tieni` presi da `rapporti.tcl`; `try_constraints.py` (49 su 49).
- **NON verificabile qui:** come si comporta il vero Vivado (nomi, piazzamento del generatore, testo esatto dei suoi errori). Dove conta è scritto.
- L'elenco dei registri usato (`/tmp/e3/cells.txt`) è quello di Yosys del 24/12, di prima di K1. Serve per nomi e clock dei registri del passaggio.

## Risposte alle quattro domande
**(a) La regola risponde ancora alla domanda di D4?** Solo in parte. Il tetto alla frequenza chiesta può dare un V4 che a 250 sarebbe SOTTO o INCERTO (rilievo 2); non può creare un SOTTO sbagliato (griglia di 19.683 casi per frequenza, 0). `aws=` fuori dal conto è giusto, ma se è lui il più lento la tabella manda lo stesso alla strada B (rilievo 4).
**(b) Le classi sono complete?** No. I percorsi fra i due clock che superano il loro limite non li conta nessuno (rilievo 1). La seconda ricerca può contare un percorso a 250 in `scambio` o `host`, e una seconda volta in `aws` (rilievo 3).
**(c) I punti dove si mette il controllo funzionano?** Sì. Eseguiti nell'ordine vero: dopo `synth_design` si ferma prima di `write_checkpoint post_synth`; nel collegamento si ferma dopo i vincoli di posto e prima di `opt_design`. Il kit non li annulla: `hdk_setup.sh -s` salta download e sottomoduli, `aws_gen_clk_constraints.tcl` riscrive solo `generated_cl_clocks_aws.xdc`, `encrypt.tcl` tocca solo `design/`. I testi da cambiare ci sono una volta sola (`opt_design` da solo su una riga: 1; `set_clock_groups`: 1). **Attenzione, non è un rilievo:** nella CL creata `build_level_1_cl.tcl` è una copia vera e non più un collegamento (`shutil.copytree`, provato), quindi va cambiato quello in `fnx_cl_f2/build/scripts/`; `cl_ddr_timing_aws.xdc` invece è quello comune in `shell_stable`.
**(d) Che cosa non si vede prima di pagare?** I nomi e il piazzamento del generatore, già dichiarati nel piano. Non dichiarato: se il controllo ferma la sintesi, il motivo si perde (rilievo 6), e se è il piazzamento a fermarsi conta come tentativo fallito della v4 (rilievo 5).

## Rilievi

### 1. ALTO — un passaggio fra i due clock che supera il suo limite non lo vede nessuno
`[CRITICAL] (confidenza 9/10) INNESTO.md §3.1` "I percorsi fra i due non entrano nei conti: li guarda il controllo del punto 4 di §2."
**Prova.** Il controllo legge solo che il limite esista: `check_crossings.tcl:53` legge `EXCEPTION`, `:55` legge `REQUIREMENT`; `grep SLACK` non trova niente. Sul circuito finito (`FINISHED` = 1), con ogni passaggio a slack −3,0 ns e poi −100 ns:
```
FNXK CROSSING OK (fake): cores at 200 MHz, every crossing has its limit      rc=0
```
Lo stesso vale per `regola.py`: accetta `post_route.VIOLATED: collegato tutto` e non legge la riga `FNX|tempi_tutto`.
**Conseguenza.** Un circuito che non rispetta i tempi proprio nel passaggio esce con `errori=0` e un V4. Le righe delle code si leggono almeno 3 cicli dopo la scrittura (12 ns a 250 MHz): un ritardo piccolo oltre i 4 ns non rompe niente, uno grande dà dati sbagliati sulla scheda vera, senza errore.
**Correzione.** Con `FINISHED`, `fnxk_check` guarda anche `SLACK`: se è sotto 0 lo mette fra gli errori, con il percorso peggiore. `rapporti.tcl` stampa in ogni caso il peggiore dei due versi. Guasto nuovo in `try_constraints.py`: un passaggio con slack −0,1 sul circuito finito deve fallire (prima dell'instradamento no, è una stima).

### 2. MEDIO — con una frequenza sotto 250 il V4 può essere la risposta sbagliata alla domanda di D4
`[CRITICAL] (confidenza 9/10) INNESTO.md §3.4` "Se tutto la tiene, `regola.py` dice che il numero è un minimo."
La domanda (`CONFRONTO-D4.md` §5 punto 2): la v4 fa almeno il 95 % del clock della B, contando al più 250?
**Prova** (`regola.esito` con i valori veri e con quelli tagliati alla frequenza chiesta):

| Chiesti | Veri: S / oggi / scambio | Tetto 250 (D4) | Tetto alla frequenza chiesta |
| --- | --- | --- | --- |
| 200 | 190 / 240 / 240 | SOTTO, 79,2 % | **V4, 95,0 %** |
| 200 | 190 / 240 / 190 | INCERTO | **V4** |
| 170 | 161,5 / 250 / 250 | SOTTO, 64,6 % | **V4, 95,0 %** |
| 225 | 213,8 / 250 / 250 | SOTTO, 85,5 % | **V4, 95,0 %** |

Griglia da 120 a 250 MHz a passi di 5, chiesti 200: 385 casi da SOTTO a V4, 1.100 da INCERTO a V4, nessuno nel verso contrario.
Nella prima riga S **non** tiene i 200, quindi l'avviso "è un minimo" non esce: è C a essere tagliato. La tabella, che non si tocca, stampa "si tiene il core v4".
**Perché non è alto.** Il piano scrive che il V4 vale fino alla frequenza chiesta, e la scelta a 64 core è già stata fatta a 250 il 24/12 (238,4 / 229,9 / 232,9, RIPORTATO): tagliata a 200 dà ancora V4.
**Correzione.** L'avviso esce quando **C** è al tetto e il tetto è sotto 250, non solo quando lo è tutto. Se S è sotto 237,5 (il 95 % di 250) il programma scrive "V4 fino a N MHz: a 250 questa corsa non risponde, vale la scelta del 24/12", al posto del passo della tabella. Prove: le quattro righe qui sopra.

### 3. MEDIO — la seconda ricerca (`per_pezzi`) non guarda il clock, e il piano cambia solo la prima
`[CRITICAL] (confidenza 8/10) INNESTO.md §3.1` "Ogni percorso si classifica sul suo clock. `generale` cerca…"
La riga finale, quella che decide, esce anche da `per_pezzi`: `cerca` fa `get_timing_paths -from $da -to $a` senza clock, e `tieni` sceglie il peggiore per **slack**, non per MHz. Con due clock lo slack non si confronta più.
**Prova 1, il nome non dice il lato.** `u_tx/u_w/from_reg` è su `clk_core`, `u_rx/u_w/from_reg` su `clk_main_a0`; stesso modulo per le 10 code. Anche `rst_n_q`, che `pezzo` mette nel ponte, è su `clk_main_a0`.
**Prova 2, `cerca` e `tieni` veri con due percorsi:**
```
250: slack −1,5 (181,8 MHz)   core: slack 0,0 (200 MHz)     → scambio=181.8   giusto: 200
250: slack −0,3 (232,6 MHz)   core: slack −0,2 (192,3 MHz)  → scambio=200.0   giusto: 192,3
```
**Effetto sulla risposta:** S 175, oggi 200: con scambio 181,8 INCERTO, con quello vero SOTTO. S 184, oggi 200: con scambio 200 SOTTO, con quello vero 192,3 INCERTO. Nel primo caso il percorso è contato due volte, in `scambio` e in `aws`.
**Correzione.** Scriverlo nel piano: i pezzi di `per_pezzi` prendono solo i registri del clock dei core (`all_registers -clock clk_core` o il clock della cella). Il lato 250 non ha pezzi: ha un numero solo, il peggiore da `clk_main_a0` a `clk_main_a0`. In `prova_rapporti.py` percorsi a caso sui due clock, con i due casi qui sopra.

### 4. MEDIO — `aws` è il più lento, la v4 è SOTTO, e la tabella manda alla strada B
`[CRITICAL] (confidenza 8/10) INNESTO.md §3.2` "non è un motivo per la strada B" e "La tabella «Cosa si fa» non si tocca."
**Prova.** Chiesti 200, `aws` a 215 MHz (slack −0,651 ns), S a 185 (slack −0,405), oggi e scambio a 200. `regola.py 185 200 200 200 1`:
```
regola del 95 %: 92.50 %      SOTTO: strada B
```
Lo stesso caso con la porta dell'host più lenta (`185 200 200 180 1`) dà "si corregge la porta dell'host e si chiede a Mirco un'altra sintesi". Il motivo scritto in `PIANO-sintesi-v4.md` §4 è che Vivado lavora prima sul percorso peggiore, quindi gli altri numeri possono essere più bassi del vero. Con `aws` è lo stesso, ma nessuna riga lo copre: il programma direbbe insieme "si corregge lì" e "strada B".
In MHz `aws` sembra pure più veloce (215 contro 185): con due clock il più lento per Vivado si vede dallo slack.
**Correzione.** Se `aws` è sotto 250 la tabella non si applica: "NON SI DECIDE: il lato di AWS non tiene 250, si corregge e si rifà", come per una taglia sbagliata, e non conta come tentativo della v4. La tabella resta uguale parola per parola.

### 5. MEDIO — se Vivado rifiuta di piazzare il generatore, conta come tentativo fallito della v4
`[CRITICAL] (confidenza 8/10) INNESTO.md §2.5` "Se Vivado rifiuta di piazzare il generatore: `FNX_MMCM_CASCADE=1`…"
**Prova.** `regola.from_run` su una corsa fermata da `ERROR: [Place 30-718] Sub-optimal placement for an MMCM/PLL cascade` (il testo è un esempio: conta il prefisso `[Place `):
```
rifatte 0:  NON RIESCE: si corregge il punto che l'ha fermata (1-2 giorni) e si rifà la sintesi
rifatte 1:  NON RIESCE: strada B
```
Il tentativo si conta dalla prima "non riuscita". Quindi la corsa dopo, con `FNX_MMCM_CASCADE=1`, è già la numero 1: se dà 94 % esce "strada B", senza la correzione a cui la v4 ha diritto. Ma il generatore non c'entra con la v4: la B lo avrebbe uguale.
**Correzione.** `sulla_macchina.sh` riconosce l'errore di piazzamento che nomina MMCM, BUFG o `u_clock` e scrive una riga sua; `regola.py` la legge come SENZA NUMERI, "si rilancia con `FNX_MMCM_CASCADE=1`". Una prova con quella riga.

### 6. MEDIO — se il controllo ferma la sintesi, il motivo non arriva alla console
`[CRITICAL] (confidenza 8/10) INNESTO.md §2.3` "se fallisce Vivado si ferma lì".
`sulla_macchina.sh` passo 4 copia solo le righe `^(ERROR|CRITICAL WARNING)` e le ultime 15 di `build.log`. Il controllo scrive `FNXK CROSSING WRONG …`.
**Prova.** `build_all.tcl` vero in `tclsh`, controllo che fallisce dopo `synth_design`: riga `WRONG` alla 49 su 65; `build_errore` dà solo `ERROR: Vivado exited with status 1`; le ultime 15 righe sono la traccia di Tcl, senza `WRONG`. Tre di quelle righe vengono dal mio avvio finto: anche togliendole resta al più l'ultima riga `WRONG`. Con i vincoli assenti le righe sono 29: la prima dice la causa ("clock… not clk_core: the constraints… have not been read"), l'ultima no.
**Conseguenza.** È proprio il rischio che il piano dichiara non verificabile (nomi diversi nel vero Vivado). La sintesi è già pagata, la macchina si cancella, e per sapere quale nome è diverso se ne paga un'altra.
**Correzione.** Copiare sulla console le righe `^FNXK CROSSING` (prime 15) con un'etichetta `FNX|`. Alla prima fermata stampare anche i nomi trovati: clock, e qualche registro `*from_reg*`. In `prova_clock.py`: il motivo deve essere fra le righe `FNX|`.

## Sezioni della skill
**Scope Challenge.** Si toccano circa 10 file, con 2 programmi nuovi (`kit_clock.py`, `prova_clock.py`): sopra la soglia degli 8. Non c'è una disposizione più piccola che tenga gli stessi controlli: disposizione originale confermata (deciso dal revisore, da rivedere). Scope accettato com'è.
**Altra forma possibile:** script del kit nostri al posto delle modifiche con sostituzione. Scartata: sarebbero una seconda copia da tenere uguale al kit; la sostituzione che si ferma se il testo cambia è migliore.

**Reality rows**
REALITY: premise-table pass testi del kit e ordine riletti ed eseguiti; unverified=1 (nomi nel vero Vivado) docs/rtl-fpga/cl-v4-clock/INNESTO.md:7
REALITY: already-done pass nessun commit ha già cambiato rapporti o regola per i due clock lab/rtl-fpga/core-v4-shell/regola.py:50
REALITY: surface-check pass righe del kit trovate una volta sola (kit: cl_ddr_timing_aws.xdc riga 30, build_level_1_cl.tcl) docs/rtl-fpga/cl-v4-clock/INNESTO.md:18
REALITY: binding-decisions finding la tabella resta, ma due casi nuovi non sono coperti (rilievi 4 e 5) docs/rtl-fpga/cl-v4-clock/INNESTO.md:33
REALITY: numbers finding tetto alla frequenza chiesta (rilievo 2) docs/rtl-fpga/cl-v4-clock/INNESTO.md:29
REALITY: deferred-asks pass la mappa per l'host è di H1, scritto docs/rtl-fpga/cl-v4-clock/INNESTO.md:36
REALITY: pr-count pass un solo innesto docs/rtl-fpga/cl-v4-clock/INNESTO.md:38

```
lancia.sh ─ FNX_MHZ → make_clock.py (si ferma qui: 0 €)
   └► sulla_macchina.sh ─ make_clock.py → cfg.vh + xdc ─ kit_clock.py ─► build_all.tcl
        synth_design ─► [controllo] ─► post_synth.dcp ─► link_design ─► [controllo] ─► opt/place/route
             │ fallisce: motivo perso (6)                                    └ place rifiuta MMCM: conta contro la v4 (5)
        rapporti.tcl: core→core ─► S, oggi, scambio, memoria, host  (seconda ricerca senza clock: 3)
                      250→250   ─► aws                              (sotto 250 + SOTTO: 4)
                      fra i due ─► controllo                        (slack non letto: 1)
        regola.py: tetto = frequenza chiesta (2)
```
**Prove che mancano nel piano** (6, una per rilievo, scritte in ogni "Correzione").
**Prestazioni.** Nessun rilievo provato. Il controllo in più chiede al massimo 100.000 percorsi per verso, contro 2.671 passaggi in tutto.
**Modi di guastarsi:** 1 buco critico, cioè senza prova, senza gestione e in silenzio (rilievo 1).
**Già esistente e riusato:** `make_clock.py`, `check_crossings.tcl`, il Vivado finto, `test_macchina.sh`.
**Fuori da questa revisione:** §1 e §4 del piano, il circuito, i tempi di hold (non contati nemmeno oggi).
**Parallelo:** no, `rapporti.tcl`, `regola.py` e le loro prove vanno insieme. **TODO:** nessuno.

## Implementation Tasks
- [ ] **T1 (P1)** `check_crossings.tcl`, `try_constraints.py`: slack dei passaggi sul circuito finito (rilievo 1)
- [ ] **T2 (P2)** `regola.py`: avviso quando C è al tetto sotto 250 (rilievo 2)
- [ ] **T3 (P2)** `rapporti.tcl`, `prova_rapporti.py`: `per_pezzi` solo sul clock dei core (rilievo 3)
- [ ] **T4 (P2)** `regola.py`: `aws` sotto 250, la tabella non si applica (rilievo 4)
- [ ] **T5 (P2)** `sulla_macchina.sh`, `regola.py`: piazzamento del generatore rifiutato (rilievo 5)
- [ ] **T6 (P2)** `sulla_macchina.sh`, `prova_clock.py`: il motivo del controllo sulla console (rilievo 6)

## Conteggio
**CRITICO 0 · ALTO 1 · MEDIO 5 · BASSO 0.** Esito: **NON PULITO** (1 alto aperto).

## GSTACK REVIEW REPORT
| Review | Trigger | Why | Runs | Status | Findings |
|--------|---------|-----|------|--------|----------|
| CEO Review | `/plan-ceo-review` | Scope & strategy | non letto | — | — |
| Outside Review | nessuno | Independent 2nd opinion | 0 | skipped (vietato dall'incarico) | — |
| Eng Review | `/plan-eng-review` | Architecture & tests (required) | questa, non nel registro | ISSUES OPEN | 6 issues, 1 critical gaps |
| Design Review | `/plan-design-review` | UI/UX gaps | non letto | — | — |
| DX Review | `/plan-devex-review` | Developer experience gaps | non letto | — | — |

- **OUTSIDE COVERAGE:** plan-review, skipped: la dà chi ha chiesto la revisione.
- **VERDICT:** ENG NOT CLEARED, eng review required dopo le correzioni.

NO UNRESOLVED DECISIONS
