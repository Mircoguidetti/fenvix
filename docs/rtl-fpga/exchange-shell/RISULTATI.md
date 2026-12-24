# Risultati: l'innesto dello scambio PCIM, la parte che non dipende dalla sintesi (23/12/2026)

**Sì, i due pezzi ci sono e passano tutte le prove che si possono fare senza una F2.** Un modulo che si collega alle porte della shell di AWS, e la parte host che trova le FPGA, le spegne, prepara la memoria e le collega. Servono uguali con la v4 e con la strada B.
Codice, in inglese: `lab/rtl-fpga/exchange-shell/` (parte da `README.md`). Piano: `PIANO.md`. Spesa: 0 €. Le scelte sono "decise da Claude, da rivedere".

## Cosa ha verificato / cosa NON ha verificato
**Verificato, in simulazione (Verilator 5.054) o eseguendo il programma:**
- il core v4 di oggi con lo scambio, e lo stesso core configurato come nella scheda (`HR` = 1, `DT` = 2), senza e con il modulo nuovo;
- tutte le prove dello scambio rifatte passando dalle porte della shell;
- la parte host su una macchina finta, con l'elenco delle FPGA fatto dal codice vero di AWS;
- la memoria a pagine grandi **vera**, con il codice vero di AWS, su una macchina di GitHub.

**NON verificato:** niente è mai girato su una F2 vera. Mancano quindi la shell vera, il clock a 250 MHz (il modulo non è stato sintetizzato), due processori veri (NUMA), il bus master vero e l'ordine fra scritture e letture dell'OCL dentro la shell. Per queste cose serve AWS, che è una spesa. **Cercato:** nei documenti di AWS al commit c0671419 l'ordine fra i canali dell'OCL non è scritto.

## 1. Che cosa c'è
| File | Che cosa fa |
| --- | --- |
| `rtl/exchange_shell.sv` | avvolge `fnxs_exchange`: registri sull'OCL, bus sulle porte `cl_sh_pcim_*` / `sh_cl_pcim_*` di `cl_ports.vh` |
| `rtl/exchange_ocl_tap.sv` | sta sull'OCL davanti alla CL: 0x200-0x3FF allo scambio, il resto passa uguale. La CL non cambia |
| `rtl/exchange_skid.sv` | il registro in mezzo, uno per canale |
| `host/exchange_platform.{h,c}` | `xs_open` e `xs_close`: lucchetto, elenco delle FPGA, spegnimento di tutte, file degli anelli, bus master |
| `host/prepare_machine.sh` | una volta a ogni avvio: riserva le pagine grandi e monta hugetlbfs |

## 2. Risultati
Tutto MISURATO oggi, qui (4 CPU, Verilator 5.054) o su GitHub. Righe stampate: `lab/rtl-fpga/exchange-shell/results/`.

| Prova | Esito |
| --- | --- |
| Le 271 prove "core v4 vero" con il core di oggi, senza cambiare niente | 271, 0 sbagliate |
| Le stesse con il core come nella scheda (`HR` = 1, `DT` = 2) | 271, 0 sbagliate |
| Le stesse attraverso il modulo nuovo e la parte host vera (60 con l'host che muore a metà) | 271, 0 sbagliate |
| Controllo: `rst` dei core dimenticato dopo un crash | visto 8 volte su 8, senza e con il modulo |
| Banco dello scambio attraverso il modulo: 86 casi diretti, 1.090 a caso | 1.176 corse, 0 sbagliate |
| Registri della CL della fase 3 dietro il modulo, contro la CL da sola | nessuna risposta diversa |
| Parte host su macchina finta | 21 casi, tutti a posto (con ASan e UBSan) |
| Pagine grandi vere (GitHub, prova 51468622720) | tutti i controlli a posto, 9 guasti su 9 visti |
| Collegamento al top della fase 3, con le porte vere di AWS | nessun avviso nei nostri file |
| Un guasto alla volta nei nostri file | 91 guasti, 91 visti |

Le 29 combinazioni in più che le prove dei circuiti saltano (il circuito non si compila per quella misura) sono saltate anche nelle prove di partenza.

**Quanto costa il registro in mezzo** (MISURATO in simulazione, con le latenze misurate nella fase 3a; stessi semi, 10 giri): quasi niente.

| Un ciclo del programma, 8 FPGA | Senza | Con |
| --- | --- | --- |
| Rocket 64 core, latenze misurate | 791-819, media 804 | 788-829, media 802 |
| lr10, latenze misurate | 644-661, media 652 | 649-663, media 657 |
| Rocket 64 core, latenze di 8 FPGA insieme (STIMATE) | 1.384-1.426, media 1.410 | 1.397-1.576, media 1.430 |
| lr10, latenze di 8 FPGA insieme (STIMATE) | 1.159-1.203, media 1.179 | 1.168-1.226, media 1.200 |

La banda scende di meno dell'1% (16.660 → 16.785 cicli per lo stesso traffico). Tutte le righe: `results/duration.txt`.

**Pagine grandi vere** (GitHub Actions, kernel 7.0, un nodo): il programma viene ucciso con `kill -9` mentre una FPGA (finta) è accesa. Le tre pagine restano occupate, un altro programma che prende tutta la memoria grande libera non le tocca, e il programma dopo ritrova gli stessi dati allo stesso indirizzo fisico. Pagine finite, cartella sbagliata e permessi mancanti danno un errore chiaro.

## 3. Tre cose trovate per strada
1. **L'SDK di AWS scrive 4 byte a zero in ogni file che apre.** Aprire i file con una FPGA ancora accesa le cambia la memoria. Per questo `xs_open` spegne sempre prima.
2. **Per ricaricare un'AFI: `xs_close` prima, `xs_open` dopo.** Al contrario, il programma può cadere, perché la vecchia finestra sulla FPGA non vale più.
3. **Una FPGA che non si ferma si scopre in circa 7 secondi, non in 1** (MISURATO qui): `fnxs_host.h` conta le attese da 10 µs, che sul sistema durano di più. Non rompe niente: è solo più lento a dirlo. Quel file è dello scambio e non l'ho toccato.

## 4. Che cosa resta, dopo la sintesi del core
**Fili da collegare nella CL:**
| Da | A |
| --- | --- |
| `clk`, `rst_n` | `clk_main_a0`, e `rst_main_n` passato da due registri (come in `fnx_cl_f2.sv`) |
| `tx_*`, `cr_*`, `rx_*`, `cred_*` | le porte con lo stesso nome di `fnx4_macchina`; `rx_pronto` a 1 con la v4 |
| `ocl_cl_*`, `cl_ocl_*` | porte OCL della shell |
| `ocl_*` | porte OCL di `fnx_cl` / `fnx4_cl`, che oggi vanno alla shell (`ocl_wstrb` resta libero: la CL non lo ha) |
| `cl_sh_pcim_*`, `sh_cl_pcim_*` | porte PCIM della shell, al posto della sezione PCIM del modello di AWS |

`tests/integration_top.py` fa già questo collegamento sul top della fase 3, solo per controllare nomi e larghezze.

**Da fare da chi tiene quei file (non li ho toccati):**
- **CL:** un bit di comando per il `rst` dei soli core, separato da quello del modulo (contratto, regola 7).
- **`CL.md` §2:** 0x200-0x3FF ai registri dello scambio: 0x200 + 4 × registro, 104 registri fino a 0x39C, poi si legge 0. Una scrittura con `WSTRB` non pieno non fa niente. È una proposta.
- **`SCAMBIO.md` §5, registro 3, bit 2** (scritto nel contratto il 24/12): con il registro in mezzo "già dati al bus" vuol dire "dati al registro", non "`AWVALID` alzato sulla shell". Nessuna regola ci si appoggia.
- **`SCAMBIO.md` §5, `WVALID` dopo `AWVALID`** (scritto nel contratto il 24/12): alle porte della shell non vale più. Con un registro per canale il dato di un gruppo può arrivare prima del suo indirizzo (MISURATO dai due revisori: 1-2 gruppi alla volta, mai senza il modulo). AXI4 lo permette, e l'esempio di AWS ha lo stesso registro su ogni canale.
- **Programma host:** `xs_open` va chiamata prima di riservare molta memoria. La funzione di AWS che prende gli indirizzi fissa in RAM tutta la memoria che il programma ha in quel momento (MISURATO: 512 MiB riservati e mai usati diventano 529 MB occupati).
- **Sintesi:** se il registro in mezzo tiene basso il clock, al suo posto va `axi_register_slice` di Xilinx: cambia solo `exchange_skid.sv`.

## 5. Tempo
Stima del piano: 1 g. Tempo vero: circa 3 ore in tutto, revisioni comprese (lavoro di Claude, con le prove in parallelo). È molto meno della stima: per questo il codice è stato riletto da capo il 23/12 alle 23:20 UTC. La rilettura e i guasti hanno tolto una condizione doppia e un reset inutile nel rubinetto. Il resto del tempo in meno viene dal banco e dal modulo di scambio, che c'erano già.
Il workflow `.github/workflows/exchange-shell.yml` è l'unico file fuori dalle cartelle nuove: GitHub li legge solo lì. Parte solo se cambiano la parte host o la sua prova.

## 6. Revisione
Un giro = skill gstack completa e un revisore esterno nuovo (altra istanza di Claude, solo file e domanda; Codex non è installato). Rilievi: critici / alti / medi / bassi.

| Giro | Skill gstack | Revisore esterno |
| --- | --- | --- |
| 1, piano | `plan-eng-review` 0 / 1 / 1 / 3 | 0 / 0 / 1 / 4 |
| 2, piano | `plan-eng-review` 0 / 0 / 1 / 3 | 0 / 0 / 0 / 4 |
| 3, piano | `plan-eng-review` 0 / 0 / 0 / 1 | 0 / 0 / 1 / 3 |
| 4, codice, piano e risultati | `review`, tutti gli specialisti: 0 / 0 / 1 / 6 | 0 / 0 / 0 / 4 |
| 5, codice, piano e risultati | `review`, tutti gli specialisti: **0 / 0 / 0 / 6, pulito** | **0 / 0 / 0 / 2, pulito** |

Ultimo giro pulito per tutti e due, con soli bassi: corretti, prove automatiche rifatte, chiuso. Rapporti in `gstack/`; che cosa è stato corretto a ogni giro è in `PIANO.md` §8.
Resta scoperto, e scritto nella prova: `AWREADY` e `WREADY` della CL scambiati fra loro non si vedrebbero, perché le due CL che abbiamo li alzano sempre insieme. I fili sono stati letti e sono giusti.
