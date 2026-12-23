# Core v4 nella shell di AWS: sintesi di prova

Il core v4 (`../core-v4`) dentro la CL della fase 3, per sapere da Vivado quanto va veloce ogni pezzo. Piano, regola e revisioni:
`docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md`. Niente qui dentro tocca il core di oggi: `fase3` si usa da fuori, com'è.

| File | Cosa |
| --- | --- |
| `rtl/fnx4_per_cl.sv` | un modulo `fnx_macchina` con dentro la macchina v4 e l'anello: `fnx_cl.sv` non se ne accorge |
| `rtl/fnx4_anello.sv` | rimanda alla macchina le righe e i crediti che manda (solo per la prova) |
| `sorgenti.txt` | l'elenco dei file, uno solo per tutti gli strumenti |
| `aws/` | i comandi per Mirco e la macchina. `fai_aws.py` li fa da quelli di P10; a mano ci sono solo `tetto.sh` e `rapporti.tcl` |
| `regola.py` | dai clock delle due corse a: v4, B o incerto |
| `risultati/` | area e percorso peggiore di ogni pezzo, con Yosys |

## Prove (gratis)
Prima `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054). Yosys 0.72 e tclsh 8.6 stanno in `/home/claude/strumenti`; `FNX_YOSYS` e `FNX_TCLSH` ne indicano altri.

| Comando | Cosa prova | Tempo |
| --- | --- | --- |
| `bash lint_f2.sh` | il top con i file veri di AWS | 10 s |
| `python3 prove_cl4.py` | programmi veri attraverso OCL e PCIS, anello, comandi vietati, 8 × 8 | 3 min |
| `python3 guasti_cl4.py` | guasti nell'adattatore e nell'anello | 11 min |
| `python3 aws/prova_rapporti.py` | i pezzi e i conti di `rapporti.tcl`, con Vivado finto e i nomi veri | 5 s |
| `python3 aws/fai_aws.py --controlla` | i comandi AWS sono quelli generati | 1 s |
| `bash aws/test_aws_finto.sh` | i comandi, con `aws` finto | 20 s |
| `FNX_KIT_BASE=<kit> bash aws/test_macchina.sh` | la macchina, con il kit vero e Vivado finto | 5 min |
| `python3 regola.py --prova` | la regola | 1 s |
| `python3 equivalenze.py` | la logica riscritta ad albero nel core è uguale a prima, per tutti gli ingressi | 5 s |
| `python3 stima_yosys.py` | area, e percorso peggiore di ogni pezzo e di ogni classe (`tempi_yosys.py`) | 6 min |

## Dopo la corsa
La riga `FNX|regola|finale|…` dà S, oggi, scambio e host. Se manca (i rapporti si sono fermati a metà) si usa `FNX|regola|dai 20.000 arrivi peggiori|…`, che ha gli stessi numeri presi da una strada sola; lì `host` può essere `?`. Vale solo se finisce con "collegato tutto"; se `errori=` non è 0, prima si leggono le righe `FNX|rapporti_errore`. `python3 regola.py S oggi scambio host [P10 comune|xsend|host]` dice cosa fare e a quanto va davvero questa v4: la porta dell'host non entra nei conti, ma la rallenta finché non si aggiunge un registro.

P10 è il clock del percorso peggiore della corsa del core di oggi (`FNX|percorso|clk_main_a0|…|fmax_mhz=…`). La parola dopo dice in che pezzo sta quel percorso (`FNX|percorso_da|clk_main_a0` e `percorso_a`): l'elenco è in testa a `regola.py`. Si usa solo se la riga dei tempi di quella corsa è `FNX|tempi|post_route` o `FNX|tempi|post_route.VIOLATED`: `post_phys_opt` e `post_place` sono prima dei fili veri. I rapporti di P10 non dicono se il circuito è collegato tutto: con `post_route` si guarda anche che Vivado non abbia dato errori di instradamento (righe `build_errore`). In ogni caso P10 non può far dire "v4" se senza P10 non lo si direbbe.
