# K1, giro 1: revisore esterno (commit 3f236309, contro 653ecef1)

**Esito: NON PULITO.** Critici 0, alti 1, medi 0, bassi 1.

Il circuito e il percorso della taglia fino a Vivado sono a posto. L'alto è uno solo: `lancia.sh` fa partire anche taglie che nella FPGA non ci stanno.

## Rilievi

### 1. ALTO: `lancia.sh` controlla solo le URAM, e accende per taglie che non ci stanno
**Dove:** `lab/rtl-fpga/core-v4-shell/aws/lancia.sh` riga 39 (`servono {uram} URAM`), scritto da `aws/fai_aws.py` (`TAGLIA`). Anche la prova: `aws/test_aws_finto.sh`, caso 16c, vuole che 17 × 47 core dica "CORSA PARTITA".

**Prova.** `lancia.sh` vero, `FNX_LOCALE` e `FNX_SOLO_USERDATA=1`, memoria in tutti i core (17 × 47: in uno):

| Taglia | `lancia.sh` | Block RAM che servono | su 1.680 libere |
| --- | --- | --- | --- |
| 18 × 18 = 324 | parte | 1.560 | 92,9 %, ci sta |
| 20 × 18 = 360 | **parte** ("720 URAM") | 1.722 | **102,5 %** |
| 20 × 20 = 400 | **parte** ("800 URAM") | 1.902 | **113 %** |
| 17 × 47 = 799 | **parte** ("800 URAM") | 3.697,5 | **220 %** |

Conto: 4,5 per core (rifatto qui con Yosys: 1.380 LUT, 640 LUT come memoria, 44 SRL, 4,5 BRAM36, 2 URAM) più 102 fisse (passo 0,5, raccolta 39, consegna 46, scambio 16,5, da `core-v4-shell/risultati/`; la raccolta l'ho rifatta a 4 e a 256 core: sempre 39). Il limite 1.680 è `BRAM_LIBERE` di `stima_yosys.py`.
17 × 47 non entra nemmeno come LUT: solo core e nodi fanno 799 × 2.177 = 1.739.423, e il chip ne ha 1.303.680.
Con la memoria in tutti i core il massimo è 350 core, non i 400 che `lancia.sh` lascia passare. Il muro sono le Block RAM, come dice già `CONTROLLO-24-12-sintesi.md` ("Le Block RAM sono il primo muro"), e il comando guarda l'altra memoria.
**Danno:** si paga una sintesi (8-9 € tipici, fino a 17 €, piano §5) di un circuito che non ci sta.
**Limite della prova:** sono stime di Yosys. Che cosa farebbe Vivado di preciso non si può provare gratis: potrebbe spostare qualche memoria nelle LUT. L'incarico chiedeva di fermare valori mancanti, scritti male o con la maschera troppo larga, e quelli si fermano; questa è la parte "impossibile" della domanda.
**Correzione:** in `TAGLIA` fermarsi anche se `4.5 * x * y + 102 > 1680`, e se le LUT superano quelle del chip; scrivere le Block RAM nella riga `taglia:`. In 16c, 17 × 47 e 20 × 20 devono fermarsi, e il caso al limite che parte diventa uno che ci sta (per esempio 350 core parte e 351 no).

### 2. BASSO: "il limite non è stato alzato" tace che è cambiato il modo di confrontare
**Dove:** `docs/rtl-fpga/cl-v4-merge/RISULTATI.md` §2, "Il percorso più lungo"; `lab/rtl-fpga/cl-v4-exchange/space.py`, `ratios` e `if max(times[0]) > SLOWER`.
**Prova.** Dai numeri di `results/space.txt`: la CL 2 × 2 vera fa 5,32 / 6,22 / 7,12 ns, la migliore delle CL di prima 5,02 / 5,82 / 6,97. Il rapporto è **1,060 / 1,069 / 1,022, oltre il limite di 1,02**. La gemella fa 1,000 / 1,000 / 1,011, e la prova passa perché basta che una gemella stia nel limite. Il file stampa solo il rapporto della gemella migliore ("CL 2 x 2: worst path 1.00 1.00 1.01").
Il metodo è spiegato in `space.py` ed è lo stesso del riporto, dove però §1 lo dice. In §2 manca.
**Correzione:** quando si riempie la riga [SPACE], scrivere che il circuito vero è 1,02-1,07 volte quello di prima, che si guarda la migliore di quattro gemelle, e quante stanno nel limite. `results/space.txt` è di una versione precedente di `space.py` (una gemella, senza numero): va rifatto dalla corsa.

## Che cosa ho provato, senza problemi
- **Il core.** La differenza è solo l'attributo sulla coda: scrittura, lettura e registro `x_testa` sono gli stessi. `pair-e2` su `quarters limiti errori rifiuti`: 61 programmi, 1.028.813 cicli, 0 diversi.
- **`pair-e2` vede errori miei**, non della lista: la coda che dà subito il valore scritto nello stesso ciclo (visto al ciclo 439) e un solo posto sbagliato, il 300 (visto al ciclo 1.040).
- **Taglia mancante, scritta male, maschera più larga dei core, parole non ammesse:** `test_aws_finto.sh` passa, e in quei casi non chiama AWS.
- **La taglia arriva a Vivado.** `prova_design.py`: due taglie giuste, 12 errori su 12 visti (1 min 6 s). La macchina scrive `fnx4_sizes.vh` dopo il controllo delle impronte e prima della copia in `design/`.
- **I rapporti contano nel circuito.** `prova_rapporti.py`: 16 errori su 16 visti, compreso il numero copiato dal comando. Una taglia diversa aumenta `errori=` prima della riga finale, e `regola.py` allora non decide.
- **32.768 parole in 2 core su 8:** `wide-memory` 6 programmi giusti, 555.672 cicli; `large:0` e `lint` passano.
- **Altre forme** (1 × 1, 1 × 8, 8 × 1, 3 × 5, 255 × 2, 18 × 18): Verilator le legge senza avvisi.
- `fai_aws.py --controlla`, `regola.py --prova` e `make_rtl.py --check` passano.
- **Conti:** 248 LUT in più per core (2.020 contro 1.772), 192 come memoria; 80 e 96 URAM; 6-8 % sul core da solo; il percorso torna a 4,72 / 5,42 / 6,12 nei due casi citati. Tutto giusto con `space.txt` e `memory_mask.txt`.
- `space_large.py`: Yosys legge la raccolta a 266 e 324 core e la consegna a 324; la raccolta a 256 arriva in fondo. A 360 core Yosys si ferma (memoria di chiamata finita): non serve alle taglie di oggi.

## Che cosa non ho provato
- Le prove lunghe della corsa 51701565621: quando l'ho guardata, `cores`, `rest`, `model` e `lint bridge reset port whole` erano passate; `pair`, `pair-e2`, `random`, i guasti e le stime di Yosys erano ancora in corso.
- `test_macchina.sh` con tutti i casi (solo `passa`, da dentro `prova_design.py`), `test_collect.py`, `memory_mask_check.py` e `fault_in_real_file.py`: letti, non lanciati. `space.py` e `space_large.py` per intero: no.
- Se 960 minuti di build bastano a 256-324 core: non è una prova che si può fare gratis.
- Che cosa fa Vivado vero, e i nomi che dà alle celle.
