# Riporto di E2, giro 1: `review` completa (24/12/2026)

Commit 5d21c288, confrontato con quello prima (cbeade43). Prove in una copia in `/tmp`, con Verilator 5.054, Yosys 0.72, tclsh 8.6 e il kit AWS c0671419.

**Esito: NON PULITO. Critici 0 / alti 1 / medi 1 / bassi 3.**

Il circuito è quello di E2, e non ho trovato un modo in cui i comandi AWS facciano pagare una sintesi con il top vecchio. L'alto è un controllo gratuito che con questo commit diventa rosso, mentre i documenti dicono ancora che è verde.

## Rilievi

**1. ALTO. `stima_yosys.py`, il controllo gratuito prima di pagare Vivado, adesso finisce con un errore, e nessuno lo dice.**
Dove: `lab/rtl-fpga/core-v4-shell/stima_yosys.py:244` (l'uscita), `lab/rtl-fpga/core-v4-shell/risultati/stima-yosys.txt:46` e `docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md:200` (quello che dicono).
Prova: `python3 stima_yosys.py --processi 1` su 5d21c288 stampa `TROPPO LENTI: solo_v4` e finisce con rc 1. Ho rifatto la CL 2 × 2 e il core di oggi sui due commit, con filo da 0,4 ns:

| Commit | solo v4 | core di oggi | Volte | Limite (1 / 0,95) |
| --- | --- | --- | --- | --- |
| prima (cbeade43) | 6,47 ns | 6,62 ns | 0,977 | 1,0526 |
| questo (5d21c288) | 6,97 ns | 6,62 ns | **1,0529** | 1,0526 |

- Il file salvato nel commit è ancora quello del circuito vecchio: "niente oltre i limiti", 1.429,5 Block RAM, il pezzo `anello`. I numeri nuovi sono 422 Block RAM, 128 URAM e 164.267 LUT.
- Il superamento è minimo (0,02 %), su una stima. Il percorso è `u_passo.lv` → `u_passo.ia`, in un file che il commit non tocca: può essere solo Yosys che sceglie LUT diverse, ma **non l'ho dimostrato**.
- Perché alto: è la prova che dice se la v4 rischia di andare sotto la regola del 95 % prima di spendere. Era verde, ora è rossa.
- Nella cartella di lavoro c'è già il file rifatto, non salvato, con la stessa riga `TROPPO LENTI: solo_v4`. Quindi il numero è confermato due volte.

Correzione: capire il percorso come il piano fa per K1 (stessa logica sul tratto? stesso effetto con un cambio che non c'entra?), scriverlo in `RISULTATI.md`, salvare il file nuovo. Il limite non si alza per far passare la prova. Il §6 del piano della sintesi è fuori dal permesso dell'incarico: va segnalato al coordinatore.

**2. MEDIO. La prova dei rapporti non si accorge se la shell di AWS sparisce dal numero `host`.**
Dove: `lab/rtl-fpga/core-v4-shell/aws/prova_rapporti.py:325-336`; il codice giusto è `rapporti.tcl:146`.
È il punto dell'alto del giro 2 del piano, dal lato opposto. `PIANO.md:22` promette "percorsi scritti a mano" fra shell e scambio, shell e ponte, shell e shell. Nel programma a mano ci sono solo i nomi delle celle; i percorsi sono a caso, e nei 6 disegni la shell non è mai più lenta del ponte di più di 0,021 ns.
Prova: in una copia di `rapporti.tcl`, riga 146, `tieni PEGGIO $vero` diventa `tieni PEGGIO $c`. `prova_rapporti.py` passa tutta, **rc 0**. Con un solo percorso in più, dallo scambio alla shell, con slack -9 ns:

| `rapporti.tcl` | host | errori |
| --- | --- | --- |
| vero | 76,9 | 0 |
| rotto | **250,0** | 0 |

Quel numero cambia la risposta di `regola.py`: `130 200 210 120 1` dice "si chiede a Mirco un'altra sintesi", `130 200 210 250 1` dice "strada B".
Il codice del commit è giusto: manca la prova che lo tiene giusto.
Correzione: i tre percorsi a mano, molto più lenti degli altri, e questo errore fra i `GUASTI`.

**3. BASSO. La stessa prova non si accorge se le URAM non vengono cercate.**
Dove: `prova_rapporti.py:139` (`tipi`); il filtro è in `rapporti.tcl:175`.
`tipi` dà alle memorie nomi nuovi (`..._reg_uram_0`), ma i percorsi usano quelli vecchi: nessun percorso parte o arriva in una cella URAM.
Prova: tolto `|| REF_NAME =~ URAM*` dalla ricerca di `per_pezzi`, `prova_rapporti.py` finisce con **rc 0**. È basso perché resta l'altra strada, quella dei 20.000 arrivi.
Correzione: almeno un percorso da e verso `mem_reg_uram_0` e `im_reg_uram_0`.

**4. BASSO. Con `XCL_RTL` su una cartella che non esiste, le prove passano sul circuito vero senza dirlo.**
Dove: `lab/rtl-fpga/cl-v4-exchange/make_rtl.py:39-42`.
Prova: `XCL_RTL=/cartella/che/non/esiste python3 run_tests.py --quick lint` stampa `ALL PASSED`, rc 0. Lo stesso vale per un file con il nome sbagliato. Prima la cartella serviva intera. `run_faults.py` non è colpito: un guasto non visto lì è un errore.
Correzione: fermarsi se la cartella non c'è o contiene un file che non è della CL.

**5. BASSO. Tre frasi false nei documenti nuovi.**
- `core-v4-shell/LEGGIMI.md:10`: il ponte `fnx4_cl.sv` avrebbe "i pezzi della memoria nelle URAM". Non è vero: `grep -c ram_style rtl/fnx4_cl.sv` dà 0. Nel ponte sono entrati le porte dello scambio, le misure come parametri, il registro 0x30 e il bit 4.
- `cl-v4-exchange/frozen/README.md:8`: `e2/` sarebbe letta da `bench/core_alone.py`. Quel file legge solo `frozen/before/` (riga 31). E `before/` la leggono anche `prova_design.py` e `test_aws_finto.sh`, che non sono in elenco.
- `cl-v4-merge/README.md:10`: elenca `results/`, che nel commit non c'è.

## Osservazioni senza voto
- `lancia.sh` controlla lo scambio, non le memorie. Con il core di prima (`frozen/before/fnx4_core.sv`) al posto di quello vero accetta e prepara la corsa. Succede solo se qualcuno rimette il file vecchio, e `make_rtl.py --check` e `same_as_e2.py` lo vedono: l'incarico chiede solo lo scambio.
- I §2, 3, 5 e 6 di `PIANO-sintesi-v4.md` descrivono ancora il circuito con l'anello. L'incarico permette di toccare solo il §4.

## Che cosa ho controllato
| Prova | Esito |
| --- | --- |
| `same_as_e2.py`; `make_rtl.py --check`; `fai_ponte.py --controlla`; `fai_aws.py --controlla` | passano |
| `lint_f2.sh`; con un filo troppo stretto nel top | passa; fallisce, come deve |
| `regola.py --prova`; `prova_mappa` | passano |
| `prova_rapporti.py`; altri 15 errori miei in `rapporti.tcl` | passa; 13 visti, 2 no (rilievi 2 e 3) |
| `test_aws_finto.sh`, compresi i 5 circuiti senza scambio | passa: non chiama AWS |
| `prova_design.py`; `test_macchina.sh` intera; `test_collect.py` | passano |
| `fault_in_real_file.py`, i 5 casi con il guasto | ogni prova vede il suo, da sola |
| `run_faults.py "host port"`, gli 8 guasti spostati da `guasti_cl4.py` | 8 su 8; senza guasto passa |
| Testi dei 183 guasti di `run_faults.py` e dei 179 di `guasti4.py` | tutti presenti una volta sola |
| `guasti4.py`, il guasto riscritto; `prove_ponte.py --guasti`, quello riscritto | presi |
| File cambiati, contro il permesso dell'incarico | tutti dentro |
| Segreti nel diff | nessuno trovato |

**Non controllato:** i 271 e i 2.022 programmi e le liste intere dei guasti (girano su GitHub); `fault_in_real_file.py` senza guasto; `stima_yosys.py --prova-larghi`; le prove di `exchange-shell`, `scambio-pcim` e `f2-exchange-prep`; Vivado vero, che qui non c'è. `RISULTATI.md` è incompleto apposta e non è contato.

## La skill
- `review` di gstack, seguita passo per passo. Questa versione ha un solo specialista, la passata trasversale (`cross-cutting.md`); `--all-specialists` non esiste più. L'ho fatta io, perché l'incarico vieta altri agenti: **non è una lettura indipendente.**
- Codex non è installato: la seconda opinione manca e la deve dare il revisore esterno.
- Controllo sulle prove indebolite (`gstack-gate-diff`): 6 pezzi letti, 5 con segnalazione `noqa`, tutte per import dopo `sys.path`. **Gate edits: none**, nessuna prova tolta senza motivo.
- Per gstack il rilievo 1 è `CRITICAL`, perché una prova fallisce. Nella scala del progetto gli do ALTO: nessun circuito sbagliato, superamento minimo.
- Non ho corretto niente (sola lettura). Deciso da Claude, da rivedere.
