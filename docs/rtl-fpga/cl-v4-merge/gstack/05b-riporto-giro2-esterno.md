# Riporto di E2, giro 2: revisore esterno (25/12/2026)

Commit 4ae1ba34, worktree `/tmp/rev-ext`. Niente cambiato, niente salvato, 0 €.

**Esito: PULITO.** Critici 0, alti 0, medi 1, bassi 3.

Il circuito nelle cartelle vere è quello provato da E2. Le prove guardano i file veri. Non ho trovato un modo in cui i comandi AWS facciano pagare la sintesi di un circuito sbagliato. Il medio riguarda la stima gratuita dei tempi e come è raccontata; non tocca il circuito.

## Rilievi

### 1. MEDIO: il "niente oltre i limiti" di `stima_yosys.py` dipende dal numero scelto per la CL gemella, e il documento non lo dice
`lab/rtl-fpga/core-v4-shell/stima_yosys.py`, riga `GEMELLA, NEUTRO` (versione 1 → 3) e funzione `sempre`; `docs/rtl-fpga/cl-v4-merge/RISULTATI.md:45`.

Ho rifatto la CL 2 × 2 con altri numeri di versione, con le funzioni di `stima_yosys.py` (`sintetizza`, `classi`), filo da 0,4 ns. Metro: core di oggi, 6,62 ns. Limiti: solo v4 1,0526, scambio 1,10.

| Versione | solo v4 | Volte | scambio | Volte | Da dove |
| --- | --- | --- | --- | --- | --- |
| 1 (quella vera) | 6,97 | **1,0529, oltre** | 7,05 | 1,06 | file salvato |
| 3 (la gemella) | 6,47 | 0,98 | 7,47 | **1,13, oltre** | file salvato |
| 5 | 6,97 | **1,0529, oltre** | 7,01 | 1,06 | provato qui |
| 7 | 6,97 | **1,0529, oltre** | 6,97 | 1,05 | provato qui |
| 0 | 6,47 | 0,98 | 6,97 | 1,05 | provato qui |

- Con 5 o 7 al posto di 3 lo stesso programma direbbe `TROPPO LENTI: solo_v4`, rc 1, sullo stesso circuito.
- La gemella scelta ha un'altra classe oltre il limite (scambio 1,13 contro 1,10). `RISULTATI.md` non lo dice: racconta solo che il numero "toglie il livello in più".
- La conclusione resta giusta: con 0 e con 3 il livello in più non c'è, quindi non lo impone il codice. E un percorso allungato apposta si vede (`--prova-lenti`: 1,18 1,21 1,23, rifatto qui).
- Perché conta: al prossimo cambio, per esempio K1, la prova può diventare rossa o verde per caso.

Correzione: usare tre o quattro numeri e tenere il migliore di ogni classe. Scrivere in `RISULTATI.md` quanti numeri danno il livello in più (qui 3 su 5) e che nella gemella 3 lo scambio è a 1,13.

### 2. BASSO: una lettura lenta della URAM verso l'host finisce in `host=`, non in `memoria=`
`lab/rtl-fpga/core-v4-shell/aws/rapporti.tcl`, `classe` (prima `host`, poi `memoria`); `lab/rtl-fpga/core-v4-shell/regola.py:8`, che dice "peggiore fra i percorsi che partono o arrivano nelle memorie dei core".

Prova, con il Vivado finto di `prova_rapporti.py`: un percorso da `g_core[0].u_core/mem_reg_uram_0` a `g_core[0].g_porta.r_rd_reg`, slack -5 ns, tutti gli altri veloci. Esce `memoria=243.9|host=111.1`. `regola.py` risponde "il più lento di tutti è la porta dell'host" e della memoria non parla. Con `130 238 238 111.1 1 memoria=243.9` propone un'altra sintesi per la porta dell'host, senza l'avviso sulla memoria.

Può capitare: in `stima-yosys.txt` il percorso peggiore che esce dalla memoria dati è proprio questo (`mem_riga → c_rd`, 3,45 ns), poco sopra il peggiore della classe memoria (3,41).

È basso perché l'ordine delle classi è scritto nel piano §4, la riga `FNX|da_a` mostra il percorso vero, e il rimedio (un registro in più) è lo stesso.

Correzione: dirlo nella testa di `regola.py`, e far aggiungere una riga se il percorso `host` peggiore parte da una URAM.

### 3. BASSO: con `XCL_RTL`, un file che la CL non prende da lì passa senza avviso
`lab/rtl-fpga/cl-v4-exchange/make_rtl.py`, funzione `file`; `lab/rtl-fpga/cl-v4-exchange/README.md`, riga `XCL_RTL` ("a file in it takes the place of the real one with the same name").

Prova: due cartelle, una con `fnx4_corre.sv` (nome sbagliato), una con un `fnxs_crc.svh` che non è nemmeno codice. `XCL_RTL=<cartella> python3 run_tests.py --quick lint` dice `ALL PASSED` tutte e due le volte. Il file `.svh` è della CL (tipo `inc` in `sources.txt`) ma non viene mai sostituito.
Il giro 1 chiedeva di fermarsi anche per un file che non è della CL: è stata corretta solo la cartella che non esiste (provato: si ferma).
`run_faults.py` non è colpito: cambia solo cinque file `.sv`, tutti sostituiti davvero.

Correzione: fermarsi se nella cartella c'è un file che non è fra quelli di tipo `cl`.

### 4. BASSO: tre frasi non vere nei documenti
- `lab/rtl-fpga/core-v4-shell/LEGGIMI.md:28`: "`rapporti.tcl` rotto apposta in 8 modi". Il programma stampa `guasti: 10 errori messi in rapporti.tcl, visti tutti`.
- `lab/rtl-fpga/core-v4-shell/LEGGIMI.md`, riga di `run_faults.py`: guasti "nello scambio". Contati dal programma, i 183 guasti stanno in `fnx4_per_cl.sv`, `fnx4_cl.sv`, `fnx_cl_f2.sv`, `fnx4_core.sv` e `fnx4_macchina.sv`: nessuno nei file dello scambio, solo nei suoi fili nel top.
- `lab/rtl-fpga/cl-v4-exchange/frozen/README.md`, riga `before/`: chi la legge. Mancano `aws/prova_design.py` e `aws/test_aws_finto.sh` (`grep` non li trova). Era già nel giro 1.

## Che cosa ho provato senza trovare problemi
| Cosa | Esito |
| --- | --- |
| `same_as_e2.py`, `fai_ponte.py --controlla`, `make_rtl.py --check`, `fai_aws.py --controlla` | passano |
| `lint_f2.sh`, `run_tests.py --quick lint` | passano |
| `prova_rapporti.py` | passa; 1.415 registri e memorie, nessuno in "altro" |
| **8 errori miei, nuovi, in `rapporti.tcl`** | visti tutti e 8 |
| `prova_design.py` | passa, 4 guasti visti su 4 |
| `test_aws_finto.sh`, `test_collect.py` (756 situazioni), `test_macchina.sh` (`passa`, `violata`, `fino_phys_opt`) | passano |
| Il controllo dentro `lancia.sh`, da solo, anche con `LC_ALL=C`, e letto come Python 3.7 | va bene |
| `regola.py --prova`, e 8 casi a mano con la memoria lenta | passa. La contraddizione del giro 1 non c'è più: con "strada B" e memoria lenta adesso rimanda la decisione a Claude con gstack |
| `fault_in_real_file.py top` | `lint` e `mirror:0` vedono il guasto, da soli |
| **3 guasti miei nel circuito:** programma scritto con 11 bit di indirizzo, ponte senza il reset della shell, numero di lotto del credito sbagliato | visti tutti e 3. Il terzo non lo vede `mirror:0` da solo, lo vede `circuits` |
| Tabella "Il percorso che sembrava più lento" di `RISULTATI.md` | "nuovo, con il core di prima" rifatto: 6,47 ns, uguale. Le due righe con il circuito di prima non le ho rifatte |
| `stima_yosys.py --prova-lenti` | trovato, 1,18 1,21 1,23 |
| Prove vecchie `prove_cl4.py`, `guasti_cl4.py` | si fermano, rc 1, e dicono quale lanciare |
| Kit di AWS, letto | copia anche i file `.svh` dove Vivado legge, e a Vivado passa solo il nome del top |

**GitHub, corsa 51682277577, registri letti:** è finita, tutta verde. Anche l'ultima parte dei guasti è a posto, 23 su 23: quindi **183 su 183**, e la riga "in corso" si può chiudere. Guasti del core 179 su 179; core da solo 1.021 + 1.021 programmi per tre volte, 0 sbagliati; programmi dalla CL 0 sbagliati, 29 che non si compilano. La corsa è sul commit 5d21c288: da lì a 4ae1ba34 nessun file del circuito è cambiato (`git diff --stat`).

## Che cosa NON ho provato
- Le prove lunghe intere, qui: ho letto solo i registri di GitHub.
- `fault_in_real_file.py` negli altri quattro casi e senza guasto; `space.py`; `stima_yosys.py` intera e `--prova-larghi`; gli altri casi di `test_macchina.sh`.
- Le prove di chi usa questi file da fuori (`exchange-shell`, `scambio-pcim`, `f2-exchange-prep`, `prova_mappa`).
- Vivado vero: clock, uso delle URAM e nomi delle celle li dice solo una sintesi a pagamento.
- K1, fuori dalla domanda.
- I §2, 3, 5 e 6 di `PIANO-sintesi-v4.md` parlano ancora dell'anello e di 1.429,5 Block RAM: l'incarico permette di toccare solo il §4, quindi non è contato.
