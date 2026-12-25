# Riporto di E2 nelle cartelle vere, poi K1: piano corto (24/12/2026)

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-24-12-e2.md`, paragrafo 1 e testo 1. Lista dei cambi: `docs/rtl-fpga/cl-v4-exchange/RISULTATI.md` §3. Qui ci sono solo le scelte che quei due testi lasciano aperte.

Parole usate: **CL** è la parte nostra dentro la FPGA di AWS; **top** il file più esterno; **riporto** è mettere nei file veri le modifiche provate da E2 in una cartella a parte; **ponte** è `fnx4_cl.sv`, fra la porta dell'host e la macchina.

## Cosa ha verificato / cosa NON ha verificato
- **Letto nel codice:** tutti i file da cambiare e chi li legge; che il kit di AWS a Vivado passa solo il nome del top (`synth_CL_TEMPLATE.tcl`), quindi una misura vale solo se sta in un file che il top usa; che lo stesso kit porta nella cartella del circuito anche i file `.vh` e `.svh` (`encrypt.tcl`).
- **NON verificato, perché serve una sintesi a pagamento:** il clock vero con le URAM, e i rapporti nuovi su una rete vera di Vivado. Qui si provano con un Vivado finto e con i registri che escono da Yosys.

## Passo 1: il riporto, un salvataggio solo
| Pezzo | Scelta |
| --- | --- |
| Core e `fnx4_per_cl.sv` | il testo di E2; cambiano solo i commenti in testa |
| Ponte | i cambi `BRIDGE` diventano voci di `fai_ponte.py`, che lo riscrive |
| Top | file nuovo `core-v4-shell/rtl/fnx_cl_f2.sv`, da ora scritto a mano |
| Copie ferme | `git mv` di `cl-v4-exchange/rtl/` in `cl-v4-exchange/frozen/e2/`; il core, il ponte e l'involucro di prima in `cl-v4-exchange/frozen/before/`. Un README dice che sono copie ferme e chi le usa |
| `make_rtl.py` | resta il nome e restano le funzioni che gli altri chiamano. Non genera più niente: controlla le impronte di `sources.txt`, che punta ai file veri. Un guasto si prova ancora in una cartella a parte: un file con lo stesso nome lì dentro vince su quello vero |
| Prove vecchie | `prove_cl4.py` e `guasti_cl4.py` si fermano alla prima riga e dicono quale lanciare. I guasti sulla porta dell'host che stavano solo lì passano in `run_faults.py`: se no si perderebbero |
| `lancia.sh` | prima di accendere guarda il top che sta per spedire, senza commenti: se non contiene lo scambio si ferma. In più, elenco dei file: scambio sì, anello no |
| `rapporti.tcl` | via `anello`. Pezzo nuovo `exchange`: tutto quello che sta sotto `u_exchange`, trattato come raccolta e consegna (classe `scambio`). Un nome **nostro** (sotto `WRAPPER/CL/`) che non si riconosce va in "altro", non più in `ponte` senza dirlo. Tutto quello che sta fuori da `WRAPPER/CL/`, e il blocco `SH_DDR` di AWS che il top contiene, è la shell di AWS, che nella rete finale c'è: resta nella classe `host`, anche quando parla con lo scambio, se no un percorso suo peserebbe sulla v4 e farebbe rifare una sintesi buona. La memoria diventa una **classe a parte** con il suo numero `memoria=` nella riga della regola, fuori dal confronto con la strada B (deciso nell'incarico, da rivedere). Ci entrano **tutte e due** le memorie nelle URAM, i dati (`mem`) e il programma (`im`, oggi nel pezzo `emissione`), come due pezzi distinti: E2 le ha spostate insieme, e una URAM lenta si corregge allo stesso modo in tutte e due. Toglierle dal confronto lo rende più largo, quindi il rapporto non può tacere: se `memoria=` è sotto il 95 % di C, che è il clock della strada B, `min(oggi, scambio)`, la risposta di `regola.py` aggiunge "prima si corregge la memoria". Conta le URAM per core e quale porta legge e scrive |
| `prova_rapporti.py` | legge i registri dal top `fnx_cl_f2` e non più da `fnx_cl`, dove lo scambio non c'è. Pretende registri nel pezzo `exchange` e nessuno in "altro". In più, percorsi scritti a mano con celle finte della shell (`WRAPPER/IO_SHIM/...`): shell e scambio, shell e ponte, shell e shell. Guasti apposta, e deve fallire a ognuno: tolta la riga di `exchange`, tolta quella della memoria del programma, shell mandata in "altro" |
| `regola.py` | legge le righe vecchie (senza `memoria=`) e quelle nuove. Se la memoria è il pezzo più lento, lo dice e il clock vero è il suo. Le frasi confrontate con i quattro documenti non cambiano |
| `stima_yosys.py`, `tempi_yosys.py` | conoscono le URAM come `space.py`; il pezzo `anello` diventa lo scambio, contato una volta nella CL 8 × 8 e zero nella 2 × 2, perché sta nel top e non in `fnx_cl` |

**Due programmi nuovi in `lab/rtl-fpga/cl-v4-merge/`:**
- `same_as_e2.py`: i quattro file veri e quelli di E2 al commit b1b6b9a1, tolti i commenti, sono uguali. Il confronto è sulle parole del codice, quindi spazi e a capo non contano e tutto il resto sì. Dopo K1 il confronto si rifà al commit del riporto, perché core e top cambiano apposta.
- `fault_in_real_file.py`: in una copia del repository mette un guasto nel **file vero**, rifà le impronte e lancia **una alla volta** tutte le prove che leggono quel file. Ognuna deve fallire da sola, dicendo che cosa è sbagliato: se bastasse una, un'altra potrebbe guardare ancora la copia ferma. Core: modello, affiancato, un programma dalla CL intera, con un guasto nel comportamento; `space.py` con un guasto suo, una memoria senza `ram_style`, perché conta le risorse e non vede il comportamento; prima guarda il core vero, poi i circuiti rotti apposta. Ponte: `bridge`, `reset`, un programma. Involucro: `port`, un programma. Top: `lint`, un programma. Per `run_faults.py`: la cartella da cui parte ha le impronte dei file veri. Senza guasto le stesse prove passano.

**Una prova nuova sui comandi:** `aws/prova_design.py` apre con Yosys la cartella del circuito lasciata da `test_macchina.sh` e guarda la rete: lo scambio c'è, l'anello no. Con il top vecchio deve fallire.

## Passo 2: K1, un secondo salvataggio
**Coda degli invii.** Solo l'attributo che la mette nelle LUT; la lettura resta con il suo registro, quindi i tempi non cambiano. Il core si affianca a quello di E2 a ogni ciclo: il confronto di oggi conosce solo il core di prima, quindi se ne aggiunge un secondo, con i registri di E2 e un guasto sulla coda che deve farlo fallire.

**Percorso più lungo.** `space.py` si ferma se cresce più del 2 %, e con K1 un revisore ha misurato 7 % sulla CL 2 × 2 e 0 % sul core da solo. Il limite del 2 % **non si alza per far passare la prova**: prima si confrontano i due percorsi, cella per cella. Se il tratto non tocca la coda e cambia solo perché Yosys sceglie LUT diverse, lo si prova (stessa logica sul tratto, stesso effetto con un cambio che non c'entra). Poi `space.py` ha due limiti, scritti con il loro motivo: il percorso più lungo in tutto, al valore misurato e spiegato di K1 più il 2 %, e i percorsi che toccano la coda, al loro valore più il 2 %. Guasto apposta: un core reso lento con una moltiplicazione in più, che deve superare il limite. Il limite delle Block RAM scende da 5 a 4,5.

**Taglia.** Un file nuovo, `core-v4-shell/rtl/fnx4_sizes.vh`, con quattro valori: core in x, core in y, parole di memoria per core, maschera. Il top prende i suoi parametri da lì. I valori di serie (8 × 8, memoria ovunque) stanno solo in quel file.
- `lancia.sh` vuole le quattro misure scritte. Se ne manca una, è scritta male, la maschera è più larga dei core, i core in x o in y non sono fra 1 e 255 (il registro 18 li tiene in 8 bit), i core sono più di 2.048 o le parole non sono una potenza di 2 fra 1.024 e 32.768 (con 65.536 il circuito perde la memoria senza dirlo: `16'(W)` diventa 0), si ferma prima di accendere.
- La macchina riscrive il file nella cartella del circuito, e i rapporti contano core, URAM e **quali** core hanno la memoria nella rete, e li confrontano con quelli chiesti: se sono diversi, è un errore. In `prova_rapporti.py`: taglia giusta, un core in meno, memoria in un altro core, una URAM in meno. Guasto apposta: il numero copiato dal comando.
- **Le URAM non dicono le parole:** un core ne ha 2 sia con 4.096 sia con 16.384 parole, 3 con 32.768 (misurato dai revisori). Quindi le parole si controllano **prima di pagare**, con la prova qui sotto, e nel rapporto di Vivado dai bit di indirizzo collegati alla URAM dei dati, se si leggono; se no il rapporto scrive che non le distingue.
- Le prove che tengono da parte il circuito costruito guardano anche questo file: se cambia, si ricostruisce.
- Prova: `prova_design.py` apre con Yosys la cartella lasciata da `test_macchina.sh`, senza passare parametri, e guarda la rete: core in x e core in y separati, **elenco** dei core con memoria, righe della memoria di ogni core. Due taglie: 4 × 2, 1 su 4, 32.768 parole; e 4 × 2, 1 su 4, 8.192 parole. Mai i valori di serie, che nasconderebbero l'errore.
- Guasti apposta, uno alla volta, e la prova deve fallire a ognuno: il top ignora i core in x, i core in y, le parole, la maschera; core in x e in y scambiati; maschera letta al contrario.

**Maschera.** Quella di `memory_mask.py` letta al commit b1b6b9a1, rifatta in un secondo modo scritto da capo. 8 × 8 con memoria in 1 su 4: 64 + 16 = 80 URAM con 16.384 parole per core, 64 + 32 = 96 con 32.768, che è quello che il compilatore userà davvero con la maschera. Si provano tutti e due i conti. Il caricatore rifiuta un programma che usa la memoria di un core che non ce l'ha.

**Conto a 256, 266 e 324 core** di Block RAM, URAM e LUT, con i numeri nuovi e in due modi.

## Prove che chiudono
Sono le nove dell'incarico. Una prova non vale se non fallisce con l'errore messo apposta, e l'errore si mette nel circuito, non nel testo di un file.

Prove lunghe (2.022 programmi, 174 guasti, `guasti4.py`): prima un giro veloce nel container, poi quello intero su GitHub Actions, al più 6 macchine insieme, dal ramo di questo thread.

## Che cosa può andare storto
| Rischio | Come ci si accorge |
| --- | --- |
| Le prove guardano ancora la copia | `fault_in_real_file.py` non fallisce |
| Si paga una sintesi con il top o la taglia sbagliati | `lancia.sh` si ferma; `prova_design.py` guarda la rete |
| Un nome di registro cambia e finisce nel pezzo sbagliato | `prova_rapporti.py` legge i registri del top intero e non ne accetta nessuno in "altro" |
| Si rompe chi usa questi file da fuori | le quattro prove del punto 5, da una copia fuori dal repository |

Non si fa: scegliere la taglia vera (è di L1), accorciare la coda (si scrive solo come possibilità), l'orologio più lento (E3), la mappa per il programma host (H1).

## Revisione
Skill gstack: `plan-eng-review`. Revisore esterno nuovo ogni volta, solo file e domanda (altra istanza di Claude: Codex non è installato). Rapporti in `gstack/`.

| Giro | Skill gstack (critici / alti / medi / bassi) | Revisore esterno | Esito |
| --- | --- | --- | --- |
| 1 | 0 / 1 / 2 / 1 | 0 / 0 / 4 / 2 | non pulito; corretti tutti. L'alto: nessuna prova si accorgeva se le parole di memoria chieste non arrivavano al circuito |
| 2 | 0 / 1 / 1 / 1 | 0 / 1 / 1 / 2 | non pulito; corretti tutti. L'alto, lo stesso per tutti e due: la correzione del giro 1 metteva la shell di AWS nel numero della v4 |
| 3 | 0 / 0 / 1 / 3 | 0 / 0 / 1 / 2 | **pulito** tutti e due; corretti tutti, solo dettagli delle prove |
