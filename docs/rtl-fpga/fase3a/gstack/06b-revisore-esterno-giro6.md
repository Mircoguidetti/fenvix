# Fase 3a, giro 6: revisore esterno (solo le correzioni del giro 5)

- Commit rivisto: `d5f04c65` (diff `9c9541d3..d5f04c65` su `lab/rtl-fpga/fase3a` e `docs/rtl-fpga/fase3a/PIANO-3a.md`)
- Revisore: istanza di Claude nuova, che ha ricevuto solo i file e la domanda. Non ha letto `docs/rtl-fpga/fase3a/gstack/`.
- Conteggio: **0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI** (provati)
- Giudizio: **PULITO**

Le prove sono girate su una copia in `/tmp/giro6-esterno/repo` (estratta con `git archive d5f04c65`). Nelle copie ho
cambiato solo le cartelle di costruzione, che ora stanno sotto `/tmp/giro6-esterno/`. Nessun file del repository è stato
toccato, tranne questo rapporto. Niente AWS e niente strumenti FPGA veri, tranne `fpga-describe-local-image -S 0 -H`
(senza `-R`) del caso 7c di `test_macchina.sh`.

## Prove eseguite (una alla volta)

| Prova | Esito |
| --- | --- |
| `banco/prove.sh` | 23 su 23. `taratura.txt` è identica a quella del commit; `prove.txt` è uguale tranne l'ora |
| `aws/test_macchina.sh` | `TEST MACCHINA: OK` (user-data di 10.121 byte) |
| `aws/test_aws_finto.sh` | `TEST AWS FINTO: OK` |
| `conto/prova_otto.sh` | `PROVA OTTO: OK` |

## Confermati (correzione giusta, provata)

1. **`otto.awk` per M4 prende l'ultima chiamata buona, non il minimo di tutte le chiamate.** Per la prova ho messo prima
   una chiamata buona con M4 cresce = 1,00 GB/s e poi quella del caso a mano (8,96 GB/s):
   - con `otto.awk` di `9c9541d3`: `PCIM diretto: t_x(8) fra 39.71 e 65.54 µs` (il vecchio errore);
   - con `otto.awk` di `d5f04c65`: `fra 7.87 e 17.78 µs`, uguale a `otto.py`, che dà `fra 7.87 e 17.78`.
   - A ordine rovesciato (la chiamata lenta per ultima), awk e python danno tutti e due `fra 39.71 e 65.54`.
   - Quindi la prova (2c) di `prova_otto.sh` distingue davvero il vecchio comportamento dal nuovo.
   - Le altre regole restano uguali nei due modi, con l'uscita di `misura.c`: una sola riga per ogni coppia
     (in_volo, indirizzo); se M4 va male, c'è sempre una riga `ERRORE`, e la chiamata si butta.
2. **L_w sotto zero va a 0, nei due conti.** Il caso è M2 = M1 = 250 cicli, con b(1) = 3. Python scrive
   `AVVISO: ... = -12 ns ... L_w messo a 0` e awk dà `fra 6.87 e 16.28 µs`. Il conto a mano lo conferma:
   - basso = 0 + 35840/8,96 + 1000 + 1000 + 871,6 = 6871,6 ns;
   - alto = 1,5 × (4000 + 2000 + 1000 + 3584) + 404 = 16280 ns.

   Mettere L_w a 0 rende t_x più basso: è meno prudente che lasciare il numero vero, ma è meno ottimista che usare un
   numero sotto zero.
3. **M7 controlla che l'HBM sia pronta.**
   - OCL 0x300, bit 2:1: la fonte è il README di `cl_dram_hbm_dma`, riga 90 ("HBM Status | 0x0300 | ... bit[2:1] - HBM
     Initialized"), e `cl_hbm_wrapper.sv`, righe 249-252 (`{1'b0, hbm_ready_q, cfg_hbm_reset}`).
   - La finestra DMA 0x10_0000_0000 corrisponde all'HBM (README, riga 73).
   - La prova nuova di `prove.sh` distingue davvero: ho ricompilato la finta con `misura.c` senza le due righe nuove, e con
     `FNX_GUASTO=hbm --solo M7` stampa i numeri di M7 (`FNX|M7|h2c|64B_p50_ns=10016|...`, `errori=0`). Con il codice del
     commit invece stampa l'AVVISO.
4. **Con due nodi NUMA l'immagine si ricarica.** Ho fatto una variante di `test_macchina.sh` in `/tmp`.
   - Caso NUMA: 3 caricamenti di `agfi-09d63a981b83fa3ea` (PCIM, altro nodo, XDMA), con quello dell'altro nodo prima di
     `numactl`.
   - Caricamento che fallisce solo al secondo: `FNX|ERRORE|immagine ... non caricata`, poi
     `FNX|salto|altro nodo|numactl assente o immagine non ricaricata`. Dopo, M7 gira lo stesso, la riga di controllo
     torna (`righe=51`) e si ha `pcim=si`.
   - Lo stato iniziale 0x14 = 31 è giusto: `cl_tst.sv`, riga 306, ha `cfg_max_read_req = ... 31` nella dichiarazione.
5. **`git sparse-checkout set --cone`.**
   - La sequenza di `sulla_macchina.sh` (init, remote, `set --cone sdk shared developer_resources/runtime_ami_builder`,
     fetch con `--depth 1` di uno SHA, checkout `FETCH_HEAD`) l'ho provata con git 2.43.0 contro un repository locale.
     Dà rc=0, HEAD giusto, e porta `sdk/`, `shared/` e `developer_resources/runtime_ami_builder/...`, più i file in cima,
     come vuole il modo cono. Lascia fuori `hdk/` e `developer_resources/altro/`.
   - Rocky 8 AppStream ha git 2.43.0, 2.43.5 e 2.43.7 (fonte: indice dei pacchetti sorgente di Rocky 8 AppStream,
     https://mirrors.mit.edu/rocky/8/AppStream/source/tree/Packages/g), quindi l'immagine 1.19.5 (Rocky 8.10) ha almeno
     la versione provata.
6. **`raccogli.sh` e la console "None".** Ho usato un `aws` finto: la console salvata ha già `FNX|FINE|`, poi la console
   risponde `None` e la macchina è `terminated`.
   - Codice nuovo: tiene il file salvato, stampa il riassunto e scrive `CONTROLLO: righe FNX arrivate 3 di 3: complete`.
   - Codice di `9c9541d3`: il file diventa `None` e si legge `CONTROLLO: riga FNX|FINE assente`.
7. **Commento di `misura.c` e piano.** M5 e M6 usano al più 2.000 campioni, M6 a 4 KB al più 200: è così nel codice
   (`CAMPIONI < 2000 ? ...`, `n < 200 ? n : 200`). Per M2, bit 5 di 0x00 è `cfg_iter_mode` (`cl_tst.sv`, riga 376) e
   `wr_inst_done` con iter e cont spenti vale `wr_inst_addr==0` (righe 689-691): è un solo passaggio, come scrive il
   piano. Il conto "23 prove" corrisponde a quello che ho eseguito.

Non ho trovato niente che queste correzioni abbiano rotto: le quattro prove passano, e i casi in più che ho provato io
(sopra) danno quello che ci si aspetta.

## Errori provati

| # | Voto | File e riga | Prova | Correzione |
| --- | --- | --- | --- | --- |
| B1 | BASSO | `docs/rtl-fpga/fase3a/PIANO-3a.md`, riga 362 ("L_w sotto zero ora va a 0 con un avviso, nei due modi"); la formula alla riga 171 non dice che L_w si ferma a 0 | `awk -f conto/otto.awk taratura.txt neg.txt` stampa solo le due righe di t_x, senza avviso. L'avviso c'è solo in `otto.py` | Scrivere "va a 0 nei due modi; l'avviso lo scrive otto.py" e aggiungere alla riga 171 "(sotto zero: 0)" |
| B2 | BASSO | `lab/rtl-fpga/fase3a/conto/prova_otto.sh`, riga 52 | La seconda sostituzione `s/GB\/s=10.00\|ns_host=1\|contatore_shell=512$/&/` rimette la riga uguale: `diff` fra l'uscita con e senza di essa dà "identici". La prova resta valida (vedi Confermati 1), ma la sostituzione non fa niente e chi la legge si confonde | Toglierla |

## Aperti (senza prova, o fuori dalle correzioni)

- `test_macchina.sh` non controlla che nel caso NUMA si ricarichi l'immagine (non conta i caricamenti) né il ramo
  "immagine non ricaricata". Li ho provati io con una variante (Confermati 4) e funzionano: è una prova che manca, non un
  errore.
- Il piano scrive "`--cone` non dipende dalla versione di git". È vero solo da git 2.35 in su: secondo quello che
  ricordo, ma non ho verificato su una versione vecchia, prima di 2.35 `set` non accettava `--cone`. Sull'immagine
  (git 2.43) non cambia niente.
- L'AVVISO di M7 può scattare sull'F2 vera solo se l'HBM non è pronta dopo l'installazione del driver. Si vede solo con
  la corsa.
