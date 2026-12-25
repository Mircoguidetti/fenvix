# K1, giro 1, skill gstack `review` completa: **PULITO**

Commit 3f236309, contro 653ecef1. **0 critici, 0 alti, 3 medi, 2 bassi.**
Il circuito e i comandi AWS fanno quello che dicono. I medi riguardano le taglie più grandi di 64 core, cioè quelle della prossima sintesi.

Le prove lunghe su GitHub (corsa 51701565621) non erano finite quando ho chiuso: questo "pulito" non le sostituisce.

## Rilievi

### 1. MEDIO: `prova_design.py` si rompe con le taglie vere (256, 266, 324 core)
- **Dove:** `lab/rtl-fpga/core-v4-shell/aws/prova_design.py`, righe 37-50 (`rete`).
- **Prova:** cartella lasciata da `test_macchina.sh passa` con `TAGLIA="19 14 32768 <maschera 1 su 4>"` (il caso passa), poi `prova_design.py --design ... --taglia "19 14 32768 ..."`: codice 1, `wasmtime._trap.Trap: error while executing`. Yosys legge il circuito, ma si ferma nel passo `proc`:

| Core | Esito di `read_slang; proc; write_json` | Memoria |
| --- | --- | --- |
| 8 × 8 | riesce | 0,5 GB |
| 12 × 12 | riesce | 1,7 GB |
| 16 × 16 | **si ferma** | 3,96 GB |
| 19 × 14 | **si ferma** | 4,0 GB |

  La causa più probabile è il limite di 4 GB di Yosys in WebAssembly (la macchina aveva 13 GB liberi). 18 × 18 non l'ho provato con questo comando: è più grande dei due che si fermano.
- **Che cosa comporta:** `rapporti.tcl` (righe 244-245) dice che lati scambiati e parole fino a 16.384 "le guarda `prova_design.py`, prima di pagare". Alla taglia che si paga oggi non può farlo. Non dà una risposta sbagliata, si ferma con un errore; e il passaggio dei valori è provato su due taglie piccole. Per questo non è alto.
- **Correzione, provata:** prima di `proc` togliere i moduli che la prova non guarda: `delete rf_diviso* fnx4_alu* fnx_nodo* fnx4_raccolta* fnx4_consegna* fnx4_passo*; proc; write_json`. 19 × 14 riesce in 43 s con 1,8 GB e `controlla` dà zero errori; chiedendo 14 × 19 dice "core per lato (19, 14), chiesti 14 e 19". 18 × 18 riesce in 50 s con 2,3 GB. Poi aggiungere ai passi prima del lancio questa prova con la taglia vera.

### 2. MEDIO: `lancia.sh` accetta taglie che non stanno nelle Block RAM
- **Dove:** `aws/fai_aws.py` riga 47, e quindi il primo controllo di `aws/lancia.sh`. Guarda solo le URAM (al più 800).
- **Prova:** 19 × 19, 20 × 20 e 24 × 24 core con 16.384 parole, memoria in 2 core: `lancia.sh` risponde "taglia: 20 x 20 core ... 402 URAM" e va avanti (provato fino allo user-data, senza AWS). Le Block RAM di `fnx_cl` contate con Yosys: 162,5 a 4 × 4 e 378,5 a 8 × 8, cioè 4,5 per ogni core in più. Quelle libere sono 1.680 (`stima_yosys.BRAM_LIBERE`):

| Core | Block RAM (calcolo dalla retta, senza lo scambio) | Sulle libere |
| --- | --- | --- |
| 353 | 1.679 | 100 % |
| 361 | 1.715 | 102 % |
| 400 | 1.890 | 113 % |

  Quindi fra 354 e 799 core il controllo dice sì a una sintesi che quasi certamente finirebbe con un errore di posto: NON RIESCE, da pagare. Vale con Yosys, per Vivado è una stima.
- **Perché non è alto:** le taglie previste sono 256, 266 e 324, che ci stanno.
- **Correzione:** nello stesso controllo, `90,5 + 4,5 × core` (più lo scambio, dal conto di `space_large.py`) al più 1.680; stampare anche questo numero nella riga "taglia:"; un caso in `test_aws_finto.sh`.

### 3. MEDIO: `regola.py --corsa` dà la risposta della prova a 64 core a qualunque taglia
- **Dove:** `lab/rtl-fpga/core-v4-shell/regola.py`, riga 240 (`from_run`). Il file non è cambiato in K1; è K1 che permette altre taglie.
- **Prova:** righe di una corsa finta con `FNX|taglia_costruita|chiesti 324 core...`, S=180, oggi=200, scambio=200, `errori=0`. Risposta: "SOTTO: si corregge il pezzo peggiore solo v4 ... e si rifà la sintesi"; con `1` in fondo, "**SOTTO: strada B**". Nessuna riga dice che la tabella non vale.
- **Che cosa comporta:** il piano (riga 132) e `LEGGIMI.md` (riga 65) dicono che per la sintesi di lr10 la tabella non vale e si usa `CONFRONTO-D4.md` §5 punto 4. Il programma, che ora la taglia ce l'ha nel file, non lo dice. Non è alto perché l'avviso è scritto subito accanto alle istruzioni.
- **Correzione:** se c'è `FNX|taglia_costruita` e i core contati non sono 64, dare solo i clock e scrivere "la tabella vale per 64 core: vedi CONFRONTO-D4 §5 punto 4". Le frasi confrontate con i quattro documenti non cambiano.

### 4. BASSO: il rapporto non scrive che lati e parole non li distingue
- **Dove:** `aws/rapporti.tcl` riga 260. Il piano, passo 2, chiede: "se no il rapporto scrive che non le distingue".
- **Prova:** è già un caso di `prova_rapporti.py` (riga 392): circuito con 2 × 2 core e una URAM di dati per core, taglia chiesta `4 1 1024 f`: nessun errore. La riga dice "chiesti 4 core, 4 con la memoria di 1024 parole|contati 4 core, 4 con la memoria, 8 URAM". L'avviso c'è solo in un commento.
- **Correzione:** aggiungere in fondo alla riga "lati e parole fino a 16.384: non si vedono da qui".

### 5. BASSO: la frase sul limite non vale per i percorsi della coda
- **Dove:** `docs/rtl-fpga/cl-v4-merge/RISULTATI.md` riga 87 e `lab/rtl-fpga/cl-v4-exchange/space.py` riga 56.
- **Prova:** subito dopo i percorsi della coda c'è scritto "Il limite, 2 % più del circuito di prima, non è stato alzato". Per la coda il piano voleva "al loro valore più il 2 %"; in `space.py` il limite è `QUEUE = 0.5`, metà del percorso più lungo. Nel core la coda sta a 3,01 ns su 6,62 (0,45): passerebbe fino a 3,31 ns, cioè il 10 % in più. In più per la CL si prende la migliore di quattro gemelle: la CL 2 × 2 con il numero di versione vero sta a 5,32 ns contro 5,02 (+6 %), e da sola supererebbe il 2 %.
- **Correzione:** scrivere i due criteri e il numero della CL vera quando si riempie la riga [SPACE], oppure stringere il limite della coda.

## Che cosa ho provato senza trovare problemi
- **Comandi:** `fai_aws.py --controlla` (7 file, 22 della corsa), `regola.py --prova`, `test_aws_finto.sh` (25 s), `prova_rapporti.py` (16 guasti su 16), `prova_design.py` (due taglie giuste, 12 guasti su 12), `test_macchina.sh passa` a 19 × 14 con maschera da 63 cifre: 266 core, 66 con memoria, 398 URAM, come nel conto a mano.
- **Virgolette e passaggio dei valori:** letti da `lancia.sh` allo user-data, a `sulla_macchina.sh`, al file `.vh` e al Tcl. Valori vuoti, con spazi, con `$(...)`, con zeri davanti o con lettere maiuscole: fermati prima di chiamare AWS. Il Python di `lancia.sh` si legge anche con la sintassi della 3.8.
- **Ordine:** la taglia si scrive dopo il controllo delle impronte e prima della copia in `design/`. Il kit porta anche i `.vh` nella cartella che legge Vivado (`encrypt.tcl`, riga 28).
- **Rapporti:** se il tempo finisce prima del controllo della taglia manca la riga finale, e `regola.py` non decide. Una taglia diversa conta come errore, e anche lì non decide.
- **Circuito:** il top passa il lint con 1 × 1, 1 × 8, 8 × 1, 2 × 2, 19 × 14 e 18 × 18. Con 65.536 parole il lint fallisce, come deve; `lancia.sh` le rifiuta.
- **Coda nelle LUT:** cambia solo l'attributo. `pair-e2` in versione breve: 511 programmi, 0 differenze. `wide-memory`: 6 programmi giusti. I due guasti `wide` visti, e senza guasto passa.
- **Correzioni di 653ecef1:** `make_rtl.py` si ferma su una cartella vuota e su una che non esiste. La frase "183 = 179 presi + 4 che non cambiano niente" torna con la lista di `run_faults.py` (oggi 192, di cui 4 senza effetto).
- **`same_as_e2.py --at 653ecef1`:** uguali. Senza `--at` ora dice "diverso" per core e top, com'è giusto dopo K1.
- **Prove allentate (`gstack-gate-diff`):** 3 pezzi elencati e letti, nessuno indebolisce un controllo. Nessuna chiave o password trovata nel diff.

## Che cosa non ho provato
- Le prove lunghe su GitHub. All'ultimo controllo erano finite e passate: `cores` (3 parti su 3), `rest` (2 su 2), `model` (2 su 2), `lint bridge reset port whole`. In corso: `pair`, `pair-e2`, `random`, `guasti4.py`, i guasti (8 parti), `space.py`, `space_large.py`, `stima_yosys.py`, `fault_in_real_file.py`.
- I tre guasti `queue`, `memory_mask_check.py`, `test_collect.py` e gli altri casi di `test_macchina.sh`: letti o lasciati alle prove dell'autore, non rilanciati.
- Vivado vero: i nomi delle URAM nella rete finale, i piedini letti da `porte`, e se la build di 324 core finisce nei 960 minuti di `BUILD_MAX_MIN`. Non si può sapere senza pagare.

## Come ho lavorato
Skill `review` per intero, in sola lettura: lettura del diff, controllo delle prove allentate, ruolo trasversale (`cross-cutting`, l'unico specialista che la skill installata ha). L'ho fatto io, senza altri agenti, come chiesto: non è quindi un secondo lettore indipendente. Revisore di un'altra famiglia: Codex non è installato, copertura mancante. Il registro di gstack non l'ho scritto. Modifiche alle prove (Gate edits): nessuna.
Nel repository non ho cambiato niente; le mie copie `/tmp/rks-*` sono cancellate. Nessuna spesa, nessuna macchina accesa.
