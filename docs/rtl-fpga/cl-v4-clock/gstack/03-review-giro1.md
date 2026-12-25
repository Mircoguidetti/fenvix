# Revisione del codice E3, giro 1: skill gstack `review`, completa, con tutti gli specialisti (25/12/2026)

Guardati i commit 7d75b793 e 98d23d51, confrontati con cbeade43. Tutte le prove sono state fatte in una copia, `/tmp/rev03a/repo`.

**Esito: non pulito. 0 critici, 1 alto, 4 medi, 2 bassi.**

- **Nel circuito (`rtl/`) non ho trovato errori.** L'alto e tutti i medi sono nelle prove, nei vincoli e nel controllo per Vivado.
- L'alto: la prova 1b, "passaggio spento = circuito di E2", non parte. Con una riga corretta passa, 16 programmi su 16.

## Cosa ha verificato / cosa NON ha verificato
**MISURATO qui, sul codice com'è:**
- passaggio da solo e coda da sola: 8 semi ciascuno da 8 milioni di cicli, circa 64 milioni di cicli per tipo, 0 errori;
- `lint`, `bridge`, `reset`, `start`, `headers`, `wires`, `constraints`: passano (le prime cinque e `wires` in forma `--quick`);
- 17 prove dalla CL intera a 170 MHz e le stesse a frequenza a caso (clock perso, reset della shell, scambio pieno, altri): 0 sbagliate;
- richiesta PCIS più lunga, un programma: 1.677 cicli (6,7 µs) a 170 MHz e 1.432 (5,7 µs) a 200. Il limite è 2.000 cicli (8 µs);
- 152 dei 257 guasti di `run_faults.py`, più 27 miei sul passaggio.

**Verificato leggendo:** tutti i file del cambiamento, script e vincoli del kit AWS al commit c0671419, specifica della shell, guide AMD UG903, UG835 e UG906. Il kit passa `-keep_equivalent_registers`, quindi i registri Gray doppi non vengono uniti dalla sintesi.

**NON verificato:**
- il vero Vivado: qui non c'è. I nomi dei registri dopo la sintesi e il testo vero di `report_bus_skew` restano da vedere;
- i 271 programmi a tutte le frequenze (girano su GitHub Actions) e gli altri 105 guasti sui fili del top;
- il comportamento elettrico vero, e un MMCM vero che perde il clock;
- l'innesto nei file comuni: non è in questo cambiamento.

## Che cosa della skill è stato fatto
- Letti `SKILL.md`, `sections/preamble.md`, `sections/review-army.md`, `sections/edge-case-audit.md`, `gate-integrity.md`. In questa versione della skill lo specialista è uno solo, `specialists/cross-cutting.md`: passata fatta da me, senza altri agenti.
- `gstack-gate-diff cbeade43`: 8 pezzi, tutti letti, nessun controllo allentato.
- `gstack-review-precision gate --read-only`: lanciato sull'alto.
- Non fatti, per incarico: revisore esterno (lo fa un altro), telemetria, registro personale, correzioni.
- `Gate edits: none` (nessuna prova esistente tolta o allentata).

## Rilievi

### 1. ALTO: la prova 1b (`same`) finisce sempre in errore
**Dove:** `bench/bridge_tests.py:14`, `run_tests.py:67`.
**Perché:** `bridge_tests.py`, quando viene importato, mette `XCL_RTL` = la nostra cartella `rtl/`. Il processo figlio che deve costruire il circuito di E2 eredita quel valore (`cl-v4-exchange/bench/cl_cores.py:20`) e cerca lì i file di E2, che non ci sono.
**Prova:** `python3 run_tests.py --quick same`
```
WRONG crossing off, as cl-v4-exchange: mirror 0: 813f798597857b8b/67276 and there wrong: does not build:
[Errno 2] No such file or directory: '.../cl-v4-clock/rtl/fnx4_core.sv'
```
**Danno:** la prova chiesta dall'incarico ("con il passaggio spento il circuito è quello di E2, ciclo per ciclo") oggi non prova niente. In più ferma `run_faults.py`: ogni parte che contiene il guasto 122 dice "nothing changed: NOT PASSED", e il guasto 122 non viene visto. Fallisce a voce alta, non in silenzio.
**Correzione:** nel figlio di `same_as_before` mettere `XCL_RTL` = `cl-v4-exchange/rtl`. Provata nella copia: 16 programmi su 16 uguali, 203 secondi.

### 2. MEDIO: il controllo per Vivado dice OK anche con limiti mancanti, sbagliati o violati
**Dove:** `aws/check_crossings.tcl:48` (cerca solo la parola "Slack"), il ciclo sui percorsi sopra (guarda solo che il limite esista, non quanto vale), `aws/try_constraints.py:57` (salta apposta quelle righe).
**Prova:** stesso Vivado finto del progetto. Risponde sempre `FNXK CROSSING OK ... every crossing has its limit`, con uscita 0, in questi casi:

| Caso | Uscita |
| --- | --- |
| tolta la prima riga `set_bus_skew` | 0, OK |
| tolta la seconda riga `set_bus_skew` | 0, OK |
| tolta la riga `set_false_path` di `locked` | 0, OK |
| `report_bus_skew` risponde "Slack: -3.217 ns (VIOLATED)" | 0, OK |
| `set_max_delay` da 400 ns invece di 4 | 0, OK |
| `set_bus_skew` da 400 ns invece di 4 | 0, OK |

**Danno:** il piano (§5, prova 5) dice "tolto uno, si ferma": per tre righe non è vero. Uno skew violato non lo dice nessun altro: per AMD il rapporto dello skew "is currently not included inside the timing summary report" ([UG906](https://docs.amd.com/r/2023.1-English/ug906-vivado-design-analysis/Report-Bus-Skew)). Non è alto perché il limite di 4 ns sul ritardo, se rispettato, tiene già vicini i bit.
**Correzione:** controllare il valore del limite su ogni percorso; contare i vincoli di skew attesi; leggere lo slack e fermarsi se è negativo sul circuito finito. Aggiungere i sei casi a `try_constraints.py`.

### 3. MEDIO: un solo limite di skew copre dieci code diverse, nei due versi
**Dove:** `make_clock.py:68-69`, `aws/cl_timing_user.xdc:11-12`.
**Perché:** per AMD lo skew è "the largest capture time difference across all the paths that are covered by a same `set_bus_skew` constraint" ([UG903](https://docs.amd.com/r/2023.1-English/ug903-vivado-using-constraints/About-Bus-Skew-Constraints)). Va quindi scritto per ogni contatore. Qui invece ogni riga mette insieme dieci contatori che non c'entrano fra loro.
**Prova:** dalla rete di Yosys, la riga `u_w` prende 10 contatori, 5 da `clk_main_a0` a `clk_core` e 5 al contrario; la riga `u_r` lo stesso.
**Danno:** la differenza misurata comprende anche la distanza fra i due clock, contata nei due versi. Esempio di calcolo, con un ritardo inventato: se i due clock arrivano ai registri a 2,1 ns uno dall'altro, i due versi differiscono di 4,2 ns, già oltre i 4 anche con fili perfetti. Quanto sia davvero lo dice solo Vivado, e non ho trovato scritto se separa le coppie di clock. Oggi non ferma niente, per il rilievo 2; corretto il 2, potrebbe fermare una sintesi già pagata per un falso errore.
**Correzione:** una riga per ogni contatore (20 righe scritte da `make_clock.py`), insieme al rilievo 2.

### 4. MEDIO: con il clock perso il DMA vero non dà errore all'host; la prova dice di sì grazie alla shell finta
**Dove:** `bench/clock_cores.py:115`, `README.md` ("the PCIS answers with an error"), `PIANO.md` §7 ("niente numeri sbagliati").
**Perché:** la specifica AWS dice "The shell does not propagate the AXI-4 error responses to the PCIe bus. All PCIe cycles are terminated with non-error responses" (`AWS_Shell_Interface_Specification.md`, "CL AXI Completer Error Reporting"; lo scrive anche `CL.md:67`). `fnxh_leggi_blocco` e `fnxh_scrivi_blocco` (`fase3/host/fnx_host.c:67-87`) non leggono 0x08 né 0x34. L'errore che la prova vede lo inventa la shell finta (`piattaforma_cl.cpp:281, 320, 396`).
**Prova:** nella copia, tolti quei tre controlli, cioè una shell che si comporta come quella di AWS: `run_tests.py 'mirror:0' 'clock lost:0'`
```
WRONG 200 MHz, clock lost 0: Difference: cycle 65461: clock lost, and the DMA says that all is well
ok    200 MHz, mirror: 1 programs, ... 0 wrong
```
**Danno:** se il clock si perde durante una lettura DMA, l'host riceve tutti 1 e un "tutto bene". Se non guarda poi 0x08 o 0x34, usa dati falsi. Il circuito fa il possibile: manca la regola per l'host. Non è alto perché 0x08 e 0x34 lo dicono a chi li legge.
**Correzione:** scrivere in README, piano e consegna per H1: dopo ogni DMA (o gruppo) si legge 0x34 o 0x08 prima di usare i dati. Nella prova, shell che non riporta l'errore e host che lo scopre dal registro.

### 5. MEDIO: 13 guasti non risultano come devono, quindi `run_faults.py` non passa
**Prova:** `run_faults.py top bridge clock flush` → 26 su 29; `queue control crossing` → 92 su 94; 29 guasti sui fili scelti da me → 21 su 29. Sempre "NOT PASSED".

| Guasto | Perché non si vede |
| --- | --- |
| 119, lo scambio non aspetta la coda `rx` | **buco vero.** Con `rx_pronto` fisso a 1 nel top passano anche 45 programmi a 170 MHz: dalla CL intera la coda `rx` non si riempie mai |
| 120, 0x34 dice sempre 200 MHz | **buco vero.** `headers` lancia `mirror:0`, che non legge mai 0x34 |
| 180 e 202, `bid` e `rid` fissi a 0 | **buco vero.** In questi programmi un ID sempre 0 passa |
| 185 e 211, `bready` e `rready` fissi a 1 | **buco vero.** In questi programmi la shell finta non fa mai aspettare una risposta |
| 14 e 25, attesa di 32 cicli e reset a clock perso | la forma `--quick` è troppo corta. In quella lunga si vedono: 8 semi su 8 il 14, 5 su 8 il 25 |
| 122, passaggio che non si spegne | è il rilievo 1 |
| 136 e 150, `ocl_bresp` e `ocl_rresp` a 0 | nel ponte sono sempre 0 (`fnx4_cl.sv:315, 318`): circuito uguale, manca in `SAME` |
| 139 e 153, `ocl_bready` e `ocl_rready` fissi a 1 | la presa dei registri è sempre pronta quando arriva la risposta: circuito uguale, manca in `SAME` |

**Danno:** la prova 8 dell'incarico ("tutti visti") non si può chiudere. I fili dei buchi veri li ho letti nel top e sono giusti: è la prova che non li guarda.
**Correzione:** un programma che riempie la coda `rx` (o un banco del top con il lato core fermato); leggere 0x34 in `headers`; ID diversi da 0 e pause della shell nei programmi di quei fili; più cicli per 14 e 25; i quattro uguali in `SAME` con il motivo. Provare anche i 105 fili che non ho lanciato.

### 6. BASSO: la lista dei fili non vede un clock usato come dato
**Dove:** `bench/crossings.py:131` (le uscite del MMCM hanno "nessun clock") e `:102` (il BUFG si salta).
**Prova:** aggiunto in `fnxk_control.sv` un registro `always_ff @(posedge clk_f) tick <= clk_c;` che entra in `lost`. Risultato del programma: `wrong = []`, cioè tutto a posto.
**Danno:** un filo vero fra i due lati sfugge al controllo che deve trovarli tutti. Oggi nel circuito non c'è.
**Correzione:** dare a quelle uscite un nome di clock proprio quando arrivano a un ingresso che non è di clock, e aggiungere il guasto a `FAULTS`.

### 7. BASSO: due miei guasti sul reset delle code non si vedono
**Dove:** `rtl/fnxk_crossing.sv`, code `u_ask` e `u_cmd`: `.w_clr(clr_f)` cambiato in `.w_clr(rst_f || clr_f)`.
**Perché conta:** è la regola scritta nel commento del file ("a pointer that jumped now would make the core side ... take old rows again"). Per `u_rx` lo stesso guasto si vede; per queste due no, perché il banco non guarda il ponte falso mentre il lato 250 è chiuso (`crossing_alone.cpp`, condizione `!rst && d.s_open && c_known`).
**Prova:** `crossing` in forma `--quick`: "every test passes" per tutti e due. In forma lunga non provato.
**Danno:** nessuno oggi, il circuito è giusto. Una modifica sbagliata lì passerebbe.
**Correzione:** nel banco, controllare che dopo un reset della shell il ponte non riceva richieste già fatte.

## La lista `SAME` ("non cambiano niente")
I 7 guasti dichiarati uguali li ho lanciati tutti: nessuno si vede, come dichiarato. I motivi scritti reggono, riletti sul codice.

## Che cosa ho cercato nel circuito senza trovare errori
- reset della shell in ogni stato della partenza, anche ripetuto e di un ciclo;
- clock perso con richieste OCL e PCIS prese a metà, e clock fermo con `locked` alto: l'attesa più lunga è circa 1.150 cicli (4,6 µs, calcolata dal codice), sotto gli 8 µs;
- registro 0x30 durante un reset, due volte di fila, con righe nelle code;
- contatori Gray, 32 posti contro 3 registri di ritorno, credito massimo;
- regola 10 (`avvio` con scritture PCIS aperte): 20.000 casi, 0 errori.
