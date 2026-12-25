# Riporto di E2, giro 3: revisore esterno (25/12/2026)

**Esito: PULITO.** Critici 0, alti 0, medi 0, bassi 1.

Commit c093175a, worktree `/tmp/rev3`. Niente cambiato, niente salvato, 0 €.

## Rilievi

### 1. BASSO: "183 presi su 183" conta anche 4 modifiche che nessuna prova vede, e non devono vederla
`docs/rtl-fpga/cl-v4-merge/RISULTATI.md:24`.
Prova: `grep -c 'it changes nothing' lab/rtl-fpga/cl-v4-exchange/results/faults.txt` dà 4 (numeri 113, 144, 169, 170). In `run_faults.py` sono in `SAME` ("They must go unseen"): escono con `seen` quando tutte le prove passano. Il programma scrive infatti "23 faults as they should be", non "seen".
Quindi i guasti presi sono 179; gli altri 4 non cambiano il comportamento, con il motivo scritto. Nessuna prova è sbagliata, è solo la frase.
Correzione: "183 su 183 come devono essere: 179 presi, 4 che non cambiano niente (il motivo è nel registro)".

## Che cosa ho provato
| Cosa | Esito |
| --- | --- |
| `sempre` con numeri inventati | lenta in tutte e quattro: detta. Lenta in tre su quattro: no. Lenta in tutte ma con fili diversi: detta (era il difetto del giro 2) |
| CL gemelle 0 e 5 e core di oggi rifatti con Yosys | uguali al file salvato: LUT 15.833, 15.938, 2.299; solo v4 6,47 e 6,97; scambio 6,97 e 7,01; metro 6,62 ns |
| Moltiplicazione in più nel passo, con i numeri 0 e 5 | vista in tutte e due: 1,30-1,38 volte |
| `XCL_RTL` con un nome sbagliato | `lint`, `bridge`, `reset`, `port`, `mirror:0`, `model` si fermano, rc 1 |
| `XCL_RTL` con `fnxs_crc.svh` rotto (provato solo `lint`) | si ferma, rc 1 |
| `XCL_RTL` con un file giusto della CL, e con lo stesso rotto (`lint`) | il primo passa, il secondo no |
| `run_faults.py 143` | guasto visto, e senza guasto passa: chi usa `XCL_RTL` funziona ancora |
| `make_rtl.py --check`, `same_as_e2.py`, `regola.py --prova`, `prova_rapporti.py` (10 guasti su 10), `test_collect.py` (756 situazioni), `fai_aws.py --controlla` | passano, rc 0 |
| `regola.py 230 230 230 168 1 memoria=170` | l'avviso nuovo esce; le due righe `FNX` che nomina esistono in `rapporti.tcl` |
| Nomi tolti da `stima_yosys.py` (`GEMELLA`) | nessun altro file li usa |

**Numeri di `RISULTATI.md` contro i file:** tornano la tabella dei quattro numeri di versione, 164.267 LUT, 422 Block RAM, 128 URAM, 271 programmi giusti e 29 saltati, 2.022 + 20 programmi, 179 guasti del core, 5 guasti nei quattro file con 12 prove e 11 prove senza guasto. La corsa 51682277577 è verde ed è sul commit 5d21c288; da lì a c093175a nessun file del circuito della CL è cambiato.

## Che cosa NON ho provato
- `stima_yosys.py` intera: non ho rifatto la CL vera, la gemella 3 e i pezzi da soli.
- `--prova-lenti` con i numeri 1 e 3; `--prova-larghi`; `space.py`; `fault_in_real_file.py`.
- `test_aws_finto.sh` e `test_macchina.sh` non lanciati.
- La riga di `RISULTATI.md` sulle prove di chi usa i file da fuori (`exchange-shell`, `scambio-pcim`, `f2-exchange-prep`, `prova_mappa`): nei tre file indicati i suoi numeri non ci sono.
- Vivado vero.
