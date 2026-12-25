# K1, giro 6: revisore esterno (commit f021a7af, contro 9ec866d0)

**Esito: PULITO.** Critici 0, alti 0, medi 0, bassi 1.

I numeri nuovi sono giusti e uguali dappertutto: programmi, prove, risultati e frasi. L'unico rilievo è una frase del riporto che dice un po' troppo.

## Rilievo

### 1. BASSO: "ognuno visto da solo da ogni prova che legge quel file" non è vero nella riga del riporto
**Dove:** `docs/rtl-fpga/cl-v4-merge/RISULTATI.md:26`. È lo stesso difetto corretto adesso nella riga di K1, rimasto in quella del riporto.
**Prova:** in una copia del commit 653ecef1 ho messo in `fnx4_core.sv` il guasto "the data are not sent to the URAMs" (tolto `ram_style = "ultra"` dai dati) e rifatto le impronte. `run_tests.py --quick --processes 2 sizes:0`, che legge quel file, risponde "0 wrong", "ALL PASSED", codice 0. Lo vede solo `space`, ed è l'unica prova che `fault_in_real_file.py` lancia per quel guasto.
**Conseguenza:** nessuna sul circuito. Il guasto non cambia il comportamento, solo dove finisce la memoria, e `space` lo prende.
**Correzione:** come nella riga di K1: "ognuno visto da solo da ogni prova che la lista di `fault_in_real_file.py` gli dà".

## Che cosa ho controllato

| Che cosa | Esito |
| --- | --- |
| Risorse libere | 1.034.432 LUT, 1.644 Block RAM, 800 URAM: uguali in `SINTESI-V4-24-12.md`, `synthesis_numbers.csv`, `stima_yosys.py`, `space_large.py`; le Block RAM e le URAM anche in `fai_aws.py` e `lancia.sh` |
| Massimo di 342 core | il controllo vero di `lancia.sh` su 517 taglie da 300 a 400 core: 0 risposte sbagliate, massimo 342 (1.641 Block RAM); 343 ne vuole 1.645,5 |
| `lancia.sh` generato | `fai_aws.py --controlla` passa (7 file, 22 della corsa) |
| `test_aws_finto.sh` | passa. Con il limite cambiato apposta a 1.680 o a 1.640 fallisce (codice 1): le prove al limite guardano davvero il numero. 51 taglie fermate e 3 al limite: contate |
| `space_large.py` | con i numeri dei pezzi salvati al posto di Yosys riscrive `space_large.txt` identico |
| Tabella di 256, 266 e 324 core | percentuali rifatte a parte: tutte uguali. LUT dei due modi: −3,0 %, +2,8 %, +1,9 %; il 3,2 % scritto è il massimo su tutte le memorie (642.502 contro 622.544) |
| 8 × 8 core | 17,4 %, 23,7 % e 25,7 % giusti |
| 94,9 % contro 92 % | 1.560 / 1.644 = 94,9 %. Tolte 85 e messe 32: 1.507, il 91,7 %. L'incarico contava 1.507,5 (`synthesis_speed.txt:54`). Il mezzo blocco che resta è il `passo`. Spiegazione giusta |
| `results/faults.txt` | 8 guasti in 5 file, 14 prove senza guasto. Ogni riga di prova è nei registri GitHub della corsa 51701565621, tranne il caso "core, memory", che il file dichiara lanciato qui: su GitHub si era fermato mentre Yosys partiva, come è scritto |
| Righe 24 e 26 del riporto | i registri della corsa 51682277577 sono al commit 653ecef1; il circuito non cambia fra 5d21c288 e 653ecef1, e cambia con K1 |
| Righe 4 delle due tabelle | il file vero della sintesi non è nel repository; `regola.py --prova` passa |
| Impronte (`sources.txt`) | `make_rtl.py --check` passa |
| Valori vecchi | nessun 1.680, 350 core o 92,9 % rimasto nei documenti e nei programmi di K1, a parte la storia dei giri e `stima-yosys.txt`, che si sta rifacendo |

## Note, non sono rilievi
- L'ultima riga di `faults.txt` è scritta a mano: il programma stampa un'altra frase, meno chiara. Il contenuto è vero.
- Vivado, oltre alle 32 Block RAM, il 24/12 ha usato 7 URAM per raccolta e consegna. A 324 core diventerebbero 655 invece di 648 (81,9 %): non cambia niente.

## Che cosa non ho provato
Nessuna sintesi Yosys. `stima_yosys.py` l'ho solo letto. Non ho rifatto il caso "core, memory" con `space`, né le prove lunghe (letti i registri). Vivado vero no.

`/tmp/rk5` non è cambiato. Copie in `/tmp/rev12b` e `/tmp/rev12b-old`. Nessuna spesa, nessuna macchina accesa.
