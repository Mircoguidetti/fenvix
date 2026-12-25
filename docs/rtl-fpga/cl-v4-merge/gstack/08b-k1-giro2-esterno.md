# K1, giro 2: revisore esterno (commit 187ee8ad, contro 653ecef1 e 3f236309)

**Esito: NON PULITO.** Critici 0, alti 1, medi 0, bassi 0.

Il circuito, il lancio, i conti e la taglia fino a Vivado reggono. L'alto è nella lettura delle corse: con una taglia diversa da 64 core, se la build si ferma prima del piazzamento, `regola.py` usa lo stesso la tabella dei 64 core e arriva a dire "strada B".

## Rilievo

### 1. ALTO: corsa da 324 core che non ci sta o finisce il tempo: `regola.py` dice "NON RIESCE: strada B" con la tabella dei 64 core
**Dove:** `lab/rtl-fpga/core-v4-shell/regola.py:247-248`. Il numero di core si legge solo dalla riga `FNX|taglia_costruita`. Quella riga la scrive `aws/rapporti.tcl:260`, solo se si apre un DCP da `post_place` in poi. Se Vivado si ferma prima (non ci sta, errore di piazzamento, tempo massimo) la riga non c'è, e il programma tratta la corsa come una da 64 core. La taglia chiesta però nel file c'è sempre: `FNX|taglia|18 x 18 core|...` (`aws/sulla_macchina.sh`).

**Prova 1, comandi veri con Vivado finto.** Copia in `/tmp/rev2x/repo`; nel Vivado finto di `test_macchina.sh` ho aggiunto solo un `ERROR: [Place 30-487]` prima di scrivere `post_place`. Lanciato `TAGLIA="18 18 16384 fff..." test_macchina.sh fino_phys_opt`, poi il `regola.py` vero sul file della corsa (`/tmp/v4-macchina.ovmc/caso-fino_phys_opt/run.txt`):
```
FNX|taglia|18 x 18 core|16384 parole|maschera fff...
FNX|build|codice_1|0min|dcp: post_synth post_link post_opt
FNX|build_errore|ERROR: [Place 30-487] The packing of instances into the device could not be obeyed
--- regola.py --corsa run.txt 0
NON RIESCE: si corregge il punto che l'ha fermata (1-2 giorni) e si rifà la sintesi
--- regola.py --corsa run.txt 1
NON RIESCE: strada B
```
**Prova 2** (`/tmp/rev2x/t.py`, righe scritte a mano): `build|tempo_scaduto` con i soli DCP fino a `post_opt` dà le stesse due risposte.

**Prova 3** (stesso file): anche con la riga `taglia_costruita`, se i core chiesti sono 324 e quelli contati 64 (il top non ha usato la taglia) e la build finisce il tempo a `post_place`, dice "NON RIESCE: strada B". Il numero contato è 64, quindi la tabella vale, anche se il circuito è quello sbagliato.

**Perché è alto.** È il modo più naturale di fallire della prossima sintesi (256-324 core, Block RAM oltre il 90 %). Il verdetto è falso: per quella taglia vale `CONFRONTO-D4.md` §5 punto 4, dove se non ci sta si usano meno core o decide Mirco, e non c'è "strada B". L'altra risposta manda a rifare una sintesi a pagamento.
Smentisce anche tre frasi: `RISULTATI.md` §2 ("Con un altro numero di core dà i clock e dice che con la tabella non si decide"; "se sono diversi da quelli chiesti è un errore, e la regola non decide") e `LEGGIMI.md:63`.

**Perché le prove non lo vedono.** `aws/test_macchina.sh:206` (da `fai_aws.py:333`) aspetta "non si decide" solo se `taglia_costruita` c'è: senza quella riga accetta "NON RIESCE" anche a 8 core. In `regola.py`, `check_runs` prova l'errore di piazzamento a 324 core solo con la riga messa a mano, che in quel caso nella corsa vera manca.

**Correzione.** Guardare anche la riga `FNX|taglia|X x Y core`: se il prodotto, oppure i core contati, non è 64, la tabella non si usa. L'ho provato in una copia (`/tmp/rev2x/repo/lab/rtl-fpga/core-v4-shell/regola_fix.py`): il file della prova 1 dà "NON SI DECIDE NIENTE CON LA TABELLA ... ne ha 324", e `--prova` passa ancora. Le righe della sintesi del 24/12 non hanno `FNX|taglia|`, quindi non cambiano. Da aggiungere alle prove: in `test_macchina.sh` guardare `FNX|taglia|` e non `taglia_costruita`, più un caso che si ferma prima di `post_place`; in `check_runs` i casi di piazzamento e di tempo con la sola riga `FNX|taglia|`, e quello con chiesti 324 e contati 64.

## Che cosa ho provato, senza problemi
- **`lancia.sh`** (vero, `FNX_SOLO_USERDATA=1`): si ferma con 351 × 1, 18 × 18 con 32.768 parole ovunque (972 URAM), maschera di 2.048 bit su 64 core, `{2048{1'b1}}`, a capo dentro un numero o dentro la maschera. Partono 1 × 1, 255 × 1 e 14 × 25, che stanno nei limiti; una maschera con 500 zeri davanti va bene (user-data 4.144 byte su 16.000).
- **Conto delle Block RAM.** Yosys, rifatto qui: 4,5 per core con 16.384 parole, con 32.768 e senza memoria (URAM 2, 3 e 1; LUT 2.064, 2.094 e 1.985). Quindi `4,5 × core + 102` non dipende da parole e maschera.
- **`prova_design.py --taglia`:** 19 × 14 con 32.768 parole passa in 70 s, come dice `RISULTATI.md`; passano anche 1 × 8 e 8 × 1, dove un lato è 1.
- **`prova_rapporti.py`** passa, 16 errori su 16 visti; **`test_aws_finto.sh`** passa.
- `regola.py --prova`, `fai_aws.py --controlla`, `make_rtl.py --check`: passano. `test_macchina.sh tempi` a 18 × 18 passa (lì `post_place` c'è).
- **Frasi di `RISULTATI.md` ricontate:** 51 taglie fermate e 3 che partono in `test_aws_finto.sh`; 12 errori in `prova_design.py`; 9 guasti in più in `run_faults.py`; 248 LUT in più; 6-8 % sul core da solo. Tutte giuste.
- **`space.py`, `space_large.py`:** letti. Il rapporto con il numero di versione vero adesso si stampa; la retta 3 × 3 e 5 × 5 e il controllo della formula di `lancia.sh` sono coerenti.

## Che cosa non ho provato
- `space.py`, `space_large.py` e `stima_yosys.py` per intero (girano già), le prove lunghe "in corso", `test_collect.py`, `memory_mask_check.py`, `fault_in_real_file.py`, tutti i casi di `test_macchina.sh`.
- Che cosa fa Vivado vero con le Block RAM al 90-100 %: non si può sapere gratis.
