# Revisione dell'innesto del clock dei core (gstack `review`, "full review", --all-specialists)

Diff: `git diff base...HEAD`, HEAD = f3a8bee7. Non ho corretto niente.

**Verdetto: pulito.** 0 critici, 0 alti, 4 medi, 2 bassi, tutti provati.

I percorsi senza cartella sono sotto `lab/rtl-fpga/`.

## Cosa ho letto
- Piani: `PIANO.md`, `INNESTO.md`, `gstack/07-piano-innesto-gstack.md`, `PIANO-sintesi-v4.md` §1-6, `CONTROLLO-24-12-e2.md` §1-2, le modifiche a `contratti/CL.md`.
- Comandi AWS: `lancia.sh`, `sulla_macchina.sh`, `fai_aws.py` (quasi tutto), `kit_clock.py`, `make_clock.py`, `check_crossings.tcl`, `cl_timing_user.xdc`, `rapporti.tcl`, `prova_clock.py`, `prova_design.py`, `prova_rapporti.py` (prima parte), le modifiche a `test_macchina.sh` e `tetto.sh`; `regola.py`.
- `cl-v4-clock/` (prove, banchi, vincoli, finto Vivado), le modifiche a `cl-v4-exchange/`, il workflow, `cl-v4-merge/memory_mask_check.py`. Dei file del circuito ho guardato soprattutto l'attacco con le taglie di K1.
- Gli script del kit di AWS che costruiscono il circuito.
- `stima_yosys.py` non cambia in questo diff.

## Cosa ho eseguito
| comando | risultato |
|---|---|
| `fai_aws.py --controlla`, `fai_ponte.py --controlla`, `make_clock.py --check` | a posto |
| `regola.py --prova` | passa |
| `cl-v4-clock/aws/try_constraints.py` | 50 casi, passano tutti |
| `lint_f2.sh` | passa |
| `prova_rapporti.py` | passa, 26 guasti visti su 26 |
| `prova_clock.py --solo "2 2 1024 5 200"` | passa |
| `test_cl.py`, solo `prova_mappa` | passa |
| `cl-v4-merge/memory_mask_check.py` | **si ferma con errore** (rilievo 4) |
| prove mie su `rapporti.tcl`, `regola.py`, `lancia.sh` | rilievi 1, 2, 3, 5, 6 |

Non eseguiti, perché lunghi e lanciati altrove: i 271 programmi, `run_faults.py`, `test_aws_finto.sh`, `test_macchina.sh` intero, `prova_design.py`, `prova_clock.py` intero, `space_large.py`.

## Passi della skill
- Specialisti: la cartella ne ha uno solo, `cross-cutting`. L'ho fatto io, perché lanciare altri agenti era vietato.
- **Revisore esterno della skill: manca.** Codex non è installato (lo dice CLAUDE.md, non l'ho ricontrollato) e non potevo lanciare un'altra istanza di Claude.
- Modifiche alle prove (`gstack-gate-diff base`): 10 pezzi, tutti file nuovi. 9 sono segnati RH-13 e uno RH-15 (i tempi massimi del workflow, 60 e 180 minuti). Nessuno allenta una prova che c'era. `CROSSING(0)`, usato dai banchi che provano la CL senza il passaggio, l'ho letto a parte: è motivato.
- Non fatti: il registro della skill (`gstack-review-log`) e il filtro `gstack-review-precision`.

## Rilievi

### 1. MEDIO: il numero `aws=` è sbagliato se il percorso peggiore non ha un limite di 4 ns
**Dove:** `core-v4-shell/aws/rapporti.tcl:163-170` (`lato_aws`) e `:345-348` (`regola`); lo usa `core-v4-shell/regola.py:154`.

`aws` è calcolato come 1000 / (limite − margine). È giusto solo se il limite è un periodo intero, 4 ns. Il gruppo `clk_main_a0` comprende anche la shell di AWS, che può avere eccezioni sue.

**Prova** (`python3 /tmp/rev/g-work/t/aws.py`: procedure vere, percorso peggiore finto):

| percorso peggiore | esito vero | `aws` scritto |
|---|---|---|
| 4 ns, margine −0,1 | non rispettato | 243,9 (giusto) |
| 4 ns, margine 0 | rispettato | 250,0 (giusto) |
| 2 ns (mezzo ciclo), margine −0,5 | **non rispettato** | **250,0** |
| 8 ns (due cicli), margine +0,02 | rispettato | **125,3** |
| 5 ns (`max_delay`), margine +0,01 | rispettato | **200,4** |

Nel terzo caso un circuito guasto passa per buono. Negli ultimi due `regola.py` dice "quel circuito non si può usare" di un circuito buono e non applica la tabella. `prova_rapporti.py` non prova mai un limite diverso.

**Non verificato:** se percorsi così ci sono davvero nella shell. Serve il Vivado vero.

**Correzione:** decidere dal margine. Se è ≥ 0, `aws=250`; se è < 0, 1000 / (4 − margine). Scrivere anche il limite nella riga, e aggiungere questi casi alla prova.

### 2. MEDIO: se il generatore del clock non si piazza, la regola consiglia sempre `FNX_MMCM_CASCADE=1`, anche se c'era già
**Dove:** `core-v4-shell/regola.py:265-266`.

**Prova:** ho dato a `from_run` due corse ferme su `ERROR: [Place 30-718] … MMCM…`. Nella seconda la riga `FNX|clock_kit|…` dice che la cascata era accesa. Il testo è identico: "SENZA NUMERI … si rilancia con FNX_MMCM_CASCADE=1", e la corsa non conta come tentativo. Seguendo la regola si paga una corsa uguale a quella appena fallita.

**Correzione:** leggere la riga `clock_kit`. Se la cascata era già accesa, scrivere che non si rilancia e che decide Claude con gstack. Aggiungere il caso a `check_runs`.

### 3. MEDIO: `lancia.sh` accetta valori sbagliati di `FNX_MMCM_CASCADE` e la cascata resta spenta senza avvisi
**Dove:** `core-v4-shell/aws/lancia.sh:122` (nasce da `fai_aws.py:106`) e `sulla_macchina.sh:129` (da `fai_aws.py:209`).

**Prova:** con `FNX_MMCM_CASCADE=si` (e con `true`) `lancia.sh` va avanti e nello user-data scrive `FNX_MMCM_CASCADE=si`. `sulla_macchina.sh` accende la cascata solo con `= 1`. La corsa pagata si ferma di nuovo sullo stesso errore di piazzamento.

**Correzione:** in `lancia.sh` accettare solo vuoto, 0 o 1, fermarsi con gli altri valori e scrivere la scelta prima di accendere la macchina.

### 4. MEDIO: l'innesto ha rotto `memory_mask_check.py`, e nessuna lista lo lancia
**Dove:** `cl-v4-merge/memory_mask_check.py:56`.

È la prova di chiusura 7 di K1: rifà in un secondo modo la maschera delle memorie e la confronta con le URAM contate nel circuito.

**Prova:** eseguito, si ferma dopo 23 s:
```
fnxk_clock.sv:21: ERROR: unknown module 'MMCME4_ADV'
fnxk_clock.sv:29: ERROR: unknown module 'BUFG'
ERROR: Design elaboration failed
```
`grep` di `memory_mask_check` nei `.txt`, `.yml`, `.sh` e `.py` di `lab/rtl-fpga` e in `.github` trova solo il file stesso (i documenti lo citano, ma nessuna lista lo lancia), quindi nessuno se ne accorge. `space.py`, `prova_design.py` e `prova_rapporti.py` invece sono stati adattati.

**Correzione:** aggiungere il modello del generatore (`prova_rapporti.STUB_MMCM`) e `--blackboxed-module MMCME4_ADV --blackboxed-module BUFG`, rifare la prova con `--save` e metterla in `cl-v4-clock/github/run.txt`.

### 5. BASSO: la regola non dice niente se i tempi di hold non sono rispettati
**Dove:** `core-v4-shell/regola.py`, `read_run` (`:221`) e `from_run` (`:274`).

**Prova:** una corsa con `FNX|tempi_tutto|hold|gruppo=clk_core|slack_ns=-0.350` e `post_route.VIOLATED: collegato tutto` riceve "V4 fino a 200 MHz: si tiene il core v4", senza una parola sull'hold. Un circuito così non funziona a nessuna frequenza. `07-piano-innesto-gstack.md` dichiara già che l'hold non è contato: manca solo l'avviso a chi legge la risposta.

**Correzione:** una riga di avviso quando un margine di hold è negativo.

### 6. BASSO: con una taglia diversa da 64 core la regola non dice che il circuito non si può usare
**Dove:** `core-v4-shell/regola.py:286-289`.

**Prova:** una corsa con 324 core, `aws=215.0` e `passaggio=lento` dà i numeri e "NON SI DECIDE NIENTE CON LA TABELLA … Vale CONFRONTO-D4.md §5 punto 4", ma non dice che il circuito è inutilizzabile. Con 64 core e gli stessi due numeri lo dice. La taglia grande è quella della prossima sintesi.

**Correzione:** mettere la stessa frase anche in questo ramo.

## Sospetti controllati e lasciati cadere
- Vivado potrebbe unire i registri Gray con altri uguali: il kit passa `-keep_equivalent_registers`.
- `write_xdc -exclude_physical` esiste ([UG835](https://docs.amd.com/r/en-US/ug835-vivado-tcl-commands/write_xdc)), e `get_clocks -of_objects` accetta le celle ([UG835](https://docs.amd.com/r/2024.1-English/ug835-vivado-tcl-commands/get_clocks)).
- I valori del generatore sono dentro i suoi limiti, e il clock di ingresso ha il suo vincolo nel kit (10 ns).
- La durata del reset (63 cicli) basta fino a circa 18 × 19 core.

## Cosa non è verificato
- Niente è passato dal Vivado vero: vincoli, piazzamento del generatore e tempi sono provati solo con Yosys, Verilator e un finto Vivado.
- Il testo esatto dell'errore di piazzamento che `regola.py:265` cerca (`ERROR: [Place …MMCM`): l'ho cercato sul web e non ho trovato una fonte per questo circuito.
