# Riporto di E2, giro 1: revisore esterno (24/12/2026)

Commit 5d21c288, in un worktree mio. **Esito: pulito.** Critici 0, alti 0, medi 2, bassi 3.

Il circuito nelle cartelle vere è quello provato da E2, le prove guardano i file veri, e con il top vecchio `lancia.sh` si ferma prima di chiamare AWS. I due medi non toccano il circuito: sono una stima che adesso esce rossa e una risposta di `regola.py` che si contraddice.

## Rilievi

### 1. MEDIO: `stima_yosys.py` sul circuito nuovo esce con rc 1, e il commit non lo dice
`lab/rtl-fpga/core-v4-shell/stima_yosys.py:212-244`; `risultati/stima-yosys.txt` è rimasto quello del circuito con l'anello.

Comando: `python3 stima_yosys.py --processi 2`, 5 min 28 s. Risultato: `TROPPO LENTI: solo_v4`, rc 1. Il file nel repository dice "niente oltre i limiti".

CL 2 × 2, filo da 0,4 ns, stessa funzione `pezzo()` sul commit prima e sul commit nuovo (sul nuovo due volte, stesso risultato):

| Classe | Prima | Adesso |
| --- | --- | --- |
| solo_v4 | 6,47 ns | 6,97 ns |
| oggi | 6,62 ns | 6,97 ns |
| scambio | 7,01 ns | 7,05 ns |

6,97 / 6,62 = 1,0529; il limite è 1 / 0,95 = 1,0526: lo supera di pochissimo. Il percorso è `u_passo.lv -> u_passo.ia`, dentro un file che il riporto non cambia, e il pezzo `passo 2 x 2` da solo resta a 6,47. Quindi può essere solo Yosys che sceglie LUT diverse, ma **la causa non l'ho provata**. Da fare: capirla e scriverla, rifare `risultati/stima-yosys.txt`, senza alzare il limite per far passare la prova.

### 2. MEDIO: con la memoria più lenta di tutti, `regola.py` dice "strada B" e poi "prima si corregge la memoria"
`lab/rtl-fpga/core-v4-shell/regola.py`, funzione `risposta` e tabella `STEPS`.

Comando: `python3 regola.py 130 200 210 150 1 memoria=110`. Righe uscite:
- `SOTTO: strada B`
- `il pezzo più lento di tutti è la memoria nelle URAM: Vivado lavora prima su quello, quindi gli altri numeri possono essere più bassi del vero`
- `prima si corregge la memoria nelle URAM (...) prima di pagare un'altra sintesi (...) non è un motivo per passare alla B`

Chi legge trova due ordini opposti su una decisione grande. Con la porta dell'host più lenta di tutti c'è un'eccezione scritta (si corregge lei e si chiede un'altra sintesi); con la memoria, per lo stesso motivo, no. Che la memoria stia fuori dal conto è deciso nell'incarico: manca che cosa si fa in questo caso.
Caso vicino: `130 200 210 120 1 memoria=110` propone l'eccezione della porta dell'host, che nei documenti vale se la porta è "il pezzo più lento di tutti". Qui lo è la memoria.

### 3. BASSO: `lancia.sh` controlla lo scambio, ma non il core, il ponte e gli altri file
`lab/rtl-fpga/core-v4-shell/aws/fai_aws.py:32-41` (`CIRCUITO`), `aws/prova_design.py` (`controlla`).

- Core di prima (`frozen/before/fnx4_core.sv`, memorie in Block RAM) messo nel file vero: `lancia.sh`, con un `aws` finto, scrive "lo scambio vero c'è, l'anello no" e chiama `sts get-caller-identity`, cioè va avanti. Anche `prova_design.py --design` dice che va bene, rc 0.
- Passano il controllo di `lancia.sh` anche il ponte di prima, e `exchange_skid.sv`, `exchange_ocl_tap.sv`, `fnxs_crc.svh` o `fnx4_core.sv` vuoti. Con il ponte di prima Yosys non costruisce il top, quindi la build si fermerebbe presto, a macchina già accesa.

È basso perché i file vengono tutti dallo stesso commit, e lì `make_rtl.py --check` e `same_as_e2.py` se ne accorgono (provato con il core). L'incarico chiedeva il top vecchio, e quello è fermato. Rimedio facile: guardare anche i `module` degli altri file e `ram_style = "ultra"` nel core.

### 4. BASSO: nessuna prova si accorge se i rapporti smettono di cercare i percorsi delle URAM
`lab/rtl-fpga/core-v4-shell/aws/rapporti.tcl`, `per_pezzi`, filtro di `get_cells`; `aws/prova_rapporti.py`, `tipi` e `disegno`.

Tolto `|| REF_NAME =~ URAM*` da quel filtro: `prova_rapporti.py` rc 0, `test_macchina.sh passa` OK, `test_aws_finto.sh` OK, `fai_aws.py --controlla` OK. Motivo, letto nel codice: i percorsi finti partono e arrivano da `mem_reg_bram_0` e dai registri, mai da una cella `URAM288`; e il Vivado finto di `test_macchina.sh` non guarda il filtro. Il file di oggi è giusto, e l'altra strada (`generale`) non usa quel filtro. Rimedio: qualche percorso da e verso le celle `URAM288`.

### 5. BASSO: una riga sbagliata in `LEGGIMI.md`
`lab/rtl-fpga/core-v4-shell/LEGGIMI.md`, tabella dei file, riga di `rtl/fnx4_cl.sv`: dice che nel ponte ci sono "i pezzi della memoria nelle URAM". `grep -i uram rtl/fnx4_cl.sv` non trova niente: le memorie sono in `core-v4/rtl/fnx4_core.sv`. Nel ponte ci sono le porte dello scambio, le misure e il registro 0x30.

## Che cosa ho controllato
- **Circuito:** `same_as_e2.py` (4 file uguali), `fai_ponte.py --controlla`, `make_rtl.py --check`, `lint.sh`, `lint_f2.sh`: passano. Letti i cambi di core, ponte, involucro e top.
- **Comandi AWS:** `fai_aws.py --controlla`, `prova_rapporti.py`, `test_aws_finto.sh`, `test_macchina.sh` (tutti i casi), `test_collect.py` (756 situazioni, 0 sbagliate), `prova_design.py` (3 guasti visti su 3): passano. Letto nel kit vero che anche i file `.svh` arrivano dove Vivado legge.
- **`rapporti.tcl` rotto da me in 17 modi:** 14 visti. I 3 non visti: quello del rilievo 4; il tetto a 250 MHz tolto al numero della memoria; il conto dei core che guarda solo le URAM. Gli ultimi due non li conto come rilievi, perché il file di oggi è giusto.
- **`regola.py --prova`** passa, con le righe vecchie senza `memoria=`.
- **Le prove guardano i file veri:** `fault_in_real_file.py` nei casi `core`, `bridge`, `machine`, `top`: ogni prova vede il guasto da sola.
- **Guasti:** gli 8 della porta dell'host passati in `run_faults.py`, visti tutti; `prove_ponte.py --guasti --parte 3/10`, 6 su 6, compreso "errori: si spengono tutti"; `guasti4.py --solo memoria`, il guasto riscritto è visto.
- **Cinque cambi miei nel circuito, con le prove veloci:** uno visto (il quarto della parola che non segue le letture dell'host). Uno era solo di controllo e due non cambiano il comportamento che si può vedere. Resta non visto un core senza memoria che all'host legge 1 invece di 0: quella riga c'era già prima del riporto, quindi non è un rilievo di questo commit.
- **Chi usa il core da fuori:** `exchange-shell/run_tests.py --quick` senza i gruppi host, bench e duration: passa. `f2-exchange-prep --quick`: passa tutto, tranne il gruppo `aws`, che qui non parte perché manca la variabile `FNX_AWSCLI` (ambiente mio, non il riporto). `prova_mappa` di `fase3/banco/test_cl.py`: passa.
- **Prove vecchie:** `prove_cl4.py` e `guasti_cl4.py` si fermano con rc 1 e dicono quale lanciare.

## Che cosa NON ho controllato
- Le prove lunghe intere: 271 programmi, 2.022 programmi, tutta la lista dei guasti, `guasti4.py` intera.
- `space.py`, i casi `core, memory` e senza guasto di `fault_in_real_file.py`, `stima_yosys.py --prova-larghi`, i programmi sui core veri di `scambio-pcim/`.
- Il workflow su GitHub: solo letto.
- Vivado vero: clock, uso delle URAM e nomi delle celle nella rete finale non si possono sapere senza una sintesi a pagamento.
- K1, che non è in questo commit.
