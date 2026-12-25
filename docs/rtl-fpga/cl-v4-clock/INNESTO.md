# E3: modifiche pronte per i file comuni (25/12/2026)

**Si fa quando `docs/rtl-fpga/cl-v4-merge/RISULTATI.md` dice in cima che riporto e K1 sono chiusi tutti e due.** Fino ad allora nessuno di questi file si tocca.
Le modifiche al circuito le fa un programma e sono già provate sui file veri di oggi. Quelle ai comandi AWS sono scelte e scritte qui, ma **non ancora scritte in codice**: K1 può cambiare gli stessi file.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato:** le modifiche al circuito si applicano ai file veri dopo il riporto e danno il circuito provato (`make_rtl.py --check`; i due revisori del terzo giro lo hanno rifatto in una copia, e i file che si rompono sono scritti qui sotto); i posti nominati qui sotto esistono nei file di oggi, letti uno per uno.
- **NON verificato:** che si applichino ancora dopo K1 (se un testo non c'è più, `make_rtl.py` si ferma e lo dice); tutta la parte AWS, che si prova nell'innesto (prova 9).

## 1. Circuito
| File comune | Che cosa cambia | Da dove |
| --- | --- | --- |
| `core-v4-shell/rtl/fnxk_{cross,control,flush,crossing,clock}.sv`, `fnxk_clock_cfg.vh` | file nuovi, copiati uguali | `cl-v4-clock/rtl/` |
| `core-v4-shell/fai_ponte.py` | 3 righe in più nella lista `CAMBI`, poi si rifà `fnx4_cl.sv` | lista `BRIDGE` di `cl-v4-clock/make_rtl.py`, tolta la riga del commento |
| `core-v4-shell/rtl/fnx_cl_f2.sv` | 5 sostituzioni | lista `TOP`, tolta la riga del commento |
| `core-v4-shell/sorgenti.txt` | i 5 file nuovi dopo lo scambio e prima di `fnx4_per_cl.sv` o `fnx4_cl.sv`, come in `cl-v4-clock/sources.txt` | |

**`make_clock.py` deve scrivere nei file veri** (`core-v4-shell/rtl/fnxk_clock_cfg.vh` e `core-v4-shell/aws/cl_timing_user.xdc`): oggi scrive solo in `cl-v4-clock/`, e il circuito vero resterebbe a 200 mentre i vincoli cambiano.

Dopo l'innesto `cl-v4-clock/make_rtl.py` non genera più niente: controlla solo che i file siano quelli, come ha fatto E2.

## 2. Comandi AWS (`core-v4-shell/aws/`)
Si cambiano le liste di `fai_aws.py`, che riscrive gli script. Ogni punto ha un errore da mettere apposta.
| Che cosa | Dove | L'errore che deve fermare |
| --- | --- | --- |
| I file nuovi fra quelli scaricati e in `design/`; l'intestazione `.vh` in `F2` | `FILE`, `DESIGN`, `N` | un file tolto dalla lista |
| `cl_timing_user.xdc` scaricato e copiato in `build/constraints/` **con questo nome**: `synth_CL_TEMPLATE.tcl` (righe 91-94) legge solo questo e `cl_synth_user.xdc`. La prova prende i nomi **dallo script vero del kit**, non da una lista nostra | passo 3 di `sulla_macchina.sh`; prova in `prova_design.py` | un altro nome |
| `check_crossings.tcl` scaricato | `FILE` | file assente |
| Prima di accendere: il circuito ha il passaggio, e i vincoli hanno il clock dei core con la frequenza di `fnxk_clock_cfg.vh` | `CIRCUITO` in `lancia.sh`, e la lista dei fili sul circuito di Yosys | vincoli assenti, vuoti o di un'altra frequenza |
| Il controllo dei vincoli dopo `synth_design`, dopo `link_design` e prima del piazzamento, e sul circuito finito (`fnxk_check_or_stop MHZ FASE`; `FINITO` solo sull'ultimo; MHZ `off` senza passaggio) | righe aggiunte alle copie degli script del kit sulla macchina, e `rapporti.tcl` | clock tolto dai vincoli: si ferma dopo la sintesi, senza pagare il piazzamento |
| Il `set_clock_groups` del kit tolto, **solo se la DDR è spenta** | copia di `cl_ddr_timing_aws.xdc:30` sulla macchina | riga rimasta: il controllo si ferma |
| La riga di `mmcm_cascade.xdc` pronta ma spenta, da accendere se Vivado rifiuta di piazzare il generatore | variabile in `sulla_macchina.sh` | |
| Il modello del generatore usato nelle prove non deve partire | `CIRCUITO` | `xilinx_models.sv` fra i file |
| Nessuna IP di Xilinx in più: il generatore è una primitiva scritta nel nostro codice. Il controllo guarda che ogni modulo usato sia nostro, del kit o una primitiva | `prova_design.py`. Il suo guasto alla riga 87 cerca `.rx_pronto(1'b1), .*);`, che cambia: va riscritto | un modulo tolto dai file |

## 3. Rapporti e regola del 95 %
Con due clock il conto di oggi non va più bene in tre punti (*deciso da Claude, da rivedere*; prima di scriverlo passa da gstack):
1. **Lo scambio ha il suo clock.** Oggi `exchange` è nella classe "scambio", quindi entra in C, il clock della strada B. Con due clock deve solo tenere 250 MHz: numero a parte nella riga della regola, come `memoria=`. In C restano raccolta e consegna.
2. **Il tetto non è più 250 per i core.** Vivado smette di migliorare un percorso quando tiene la frequenza chiesta: a 200 MHz richiesti ogni pezzo si conta al più 200, se no si confrontano numeri che Vivado non ha cercato di alzare.
3. **I percorsi si cercano su tutti e due i clock**, e quelli del passaggio (`u_crossing`, `u_clock`) sono un pezzo nuovo, `passaggio`. Quelli fra i due clock hanno il loro limite e non entrano nel conto.

File: `rapporti.tcl` (`PEZZI`, `pezzo`, `classe`, `generale`, `regola`), `prova_rapporti.py`, `regola.py`, e §4 di `docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md`. **La tabella "Cosa si fa" non si tocca:** `regola.py --prova` la confronta parola per parola.

## 4. Contratto e prove
- `docs/rtl-fpga/contratti/CL.md` §2: registro 0x34, 0x30 che svuota le code, bit 2 **e bit 4** di 0x08 che contano anche le scritture ferme prima del passaggio (usano lo stesso segnale del ponte), e la regola "dopo ogni DMA si legge 0x34", **con la sua eccezione**: un clock che si ferma con il segnale di aggancio ancora alto non si vede in 0x34, si vede solo perché le letture non rispondono, quindi l'host deve avere un tempo massimo. La mappa per l'host (`fnx_cl_mappa.h`) è di H1: si scrive nel contratto che manca.
- `lab/rtl-fpga/cl-v4-exchange/`: `bench/cl_cores.py` con i due clock; `bench/reset_bench.cpp` con l'ingresso nuovo del ponte `write_ahead` a 0 (se no resta a caso e la prova `reset` fallisce); `run_faults.py`, dove i guasti 99 e 153 non trovano più il loro testo; `lint.sh`, `space.py`, `sources.txt`; `.github/workflows/cl-v4-exchange.yml` se cambia la cache o la lista. Le nostre prove restano in `cl-v4-clock/`.
- **Prova 1b (passaggio spento = E2) e `measure_crossing.py`:** oggi confrontano con i file veri di `core-v4-shell/rtl/`, che dopo l'innesto sono i nostri. Il termine di paragone diventa una copia ferma del circuito di prima dell'innesto, con K1 dentro, in `cl-v4-clock/frozen/`, controllata con lo sha256 come fa `cl-v4-exchange/frozen/`. Senza, la prova confronterebbe il circuito con sé stesso.
- `core-v4-shell/`: `banco/banco_ponte.cpp` con `write_ahead` a 0, come fa già `cl-v4-clock/bench/bridge_tests.py`; `prove_ponte.py`; `lint_f2.sh`. `banco/macchina_finta.sv` non cambia: sta sotto il ponte. Poi, `stima_yosys.py`.

## 5. Ordine e prova 9
1. `git pull`; `make_rtl.py --check` dice quali file ha cambiato K1; si rifanno le due liste se serve.
2. Circuito, poi prove 1, 3, 4, 6, 8 con K1 dentro.
3. Comandi AWS e rapporti: `fai_aws.py --controlla`, `prova_rapporti.py`, `test_aws_finto.sh`, `test_macchina.sh`, `prova_design.py`, `regola.py --prova`.
4. Contratto e piano della sintesi. gstack e revisore esterno fino a zero critici e alti. Poi `claude/agenti`.
