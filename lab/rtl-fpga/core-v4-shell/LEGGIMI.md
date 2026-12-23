# Core v4 nella shell di AWS: sintesi di prova

Il core v4 (`../core-v4`) dentro la CL della fase 3, per sapere da Vivado quanto va veloce ogni pezzo. Piano, regola e revisioni:
`docs/rtl-fpga/core-v4/PIANO-sintesi-v4.md`. Niente qui dentro tocca il core di oggi: `fase3` si usa da fuori, com'è.

| File | Cosa |
| --- | --- |
| `rtl/fnx4_per_cl.sv` | un modulo `fnx_macchina` con dentro la macchina v4 e l'anello; risponde all'host 7 cicli dopo |
| `rtl/fnx4_cl.sv` | il ponte di `fase3/rtl/fnx_cl.sv` con le letture chieste in fila. Lo fa `fai_ponte.py`: non si cambia a mano |
| `rtl/fnx4_anello.sv` | rimanda alla macchina le righe e i crediti che manda (solo per la prova) |
| `sorgenti.txt` | l'elenco dei file, uno solo per tutti gli strumenti |
| `aws/` | i comandi per Mirco e la macchina. `fai_aws.py` li fa da quelli di P10; a mano ci sono solo `tetto.sh` e `rapporti.tcl` |
| `regola.py` | dai clock della corsa a: v4, B o incerto, e il confronto con 140 MHz |
| `risultati/` | area e percorso peggiore di ogni pezzo, con Yosys |

## Prove (gratis)
Prima `source /home/claude/strumenti/ambiente.sh` (Verilator 5.054). Yosys 0.72 e tclsh 8.6 stanno in `/home/claude/strumenti`; `FNX_YOSYS` e `FNX_TCLSH` ne indicano altri.

| Comando | Cosa prova | Tempo |
| --- | --- | --- |
| `bash lint_f2.sh` | il top con i file veri di AWS | 10 s |
| `python3 prove_cl4.py` | programmi veri attraverso OCL e PCIS, anello, porta dell'host, comandi vietati, 8 × 8 | 3-16 min, secondo le altre prove in corso |
| `python3 guasti_cl4.py` | guasti nell'adattatore, nell'anello e nella porta dell'host della macchina | 11-25 min |
| `python3 fai_ponte.py --controlla` | il ponte è quello generato | 1 s |
| `python3 prove_ponte.py` | le prove del ponte di P9 sul ponte nuovo, i cicli di una chiamata da 4 e 8 KB, e un banco a caso | 14-28 min, secondo le altre prove in corso |
| `python3 prove_ponte.py --guasti [--parte K/N]` | guasti nel ponte | 19 min |
| `python3 aws/prova_rapporti.py` | i pezzi e i conti di `rapporti.tcl`, con Vivado finto e i nomi veri | 5 s |
| `python3 aws/fai_aws.py --controlla` | i comandi AWS sono quelli generati | 1 s |
| `bash aws/test_aws_finto.sh` | i comandi, con `aws` finto | 20 s |
| `FNX_KIT_BASE=<kit> bash aws/test_macchina.sh` | la macchina, con il kit vero e Vivado finto | 5 min |
| `python3 regola.py --prova` | la regola | 1 s |
| `python3 equivalenze.py` | la logica riscritta ad albero nel core è uguale a prima, per tutti gli ingressi | 5 s |
| `python3 stima_yosys.py` | area, percorso peggiore di ogni pezzo e di ogni classe, e nessun registro collegato a tutti i core (`tempi_yosys.py`) | 6-9 min |
| `python3 stima_yosys.py --prova-larghi` | la ricerca dei registri collegati a tutti i core ne trova cinque messi apposta | 9 min |

## Dopo la corsa
La riga `FNX|regola|finale|…` dà S, oggi, scambio e host. Se manca (i rapporti si sono fermati a metà) si usa `FNX|regola|dai 20.000 arrivi peggiori|…`, che ha gli stessi numeri presi da una strada sola; lì `host` può essere `?`: non è fra i più lenti. Vale solo se finisce con "collegato tutto"; se `errori=` non è 0, prima si leggono le righe `FNX|rapporti_errore`. `python3 regola.py S oggi scambio host` dice cosa fare e a quanto va davvero questa v4 (140 MHz: 3 volte Verilator con i numeri di oggi). La porta dell'host non entra nel conto, ma conta nel clock vero, e se è la più lenta di tutti cambia il passo dopo (tabella nel piano, §4).

Quale riga vale, in quest'ordine: (1) il circuito non ci sta, non si collega tutto o la sintesi supera le 16 ore: NON RIESCE, sia che i numeri ci siano sia che manchino; (2) la riga della regola c'è: S, oggi, scambio e host decidono fra V4, SOTTO e INCERTO; (3) la riga manca per un altro motivo (Vivado non legge il codice, i rapporti si sono fermati, le righe sono andate perse): SENZA NUMERI, e questa corsa non si conta mai fra le sintesi fatte. Per NON RIESCE si lancia `python3 regola.py non-riesce`, per SENZA NUMERI `python3 regola.py senza-numeri`.

Dopo la prima sintesi andata male ("sotto" o non riuscita) si aggiunge in fondo quante se ne sono fatte da allora: 1 alla successiva, poi sempre 2 (senza contare le SENZA NUMERI). La tabella vale solo per questa prova a 64 core; per la sintesi di lr10 vale `CONFRONTO-D4.md` §5 punto 4.

Il clock della corsa del core di oggi (112,9 MHz) è fermo sul filo fra il ponte dell'host e i core: non entra nella regola. Serve solo a vedere se i pezzi di oggi vanno più piano dentro la v4 che da soli.
