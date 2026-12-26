# Core a 5 stadi pronto per la sintesi, verso 250 MHz: piano (26/12/2026)

**Stato: fatto, tranne l'innesto della parte B, che aspetta la corsia. Risultati in `RISULTATI.md`.** Dove il lavoro è andato in modo diverso dal piano, qui sotto è scritto *(fatto: …)*.

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12.md` §1, lavoro 1. Costo: 0 €. Nessuna sintesi parte. Le scelte sono "decise da Claude, da rivedere".

Parole usate: **stadi** sono i cicli che un'istruzione impiega nel core (oggi 14, con il compilatore nuovo 5); **raccolta** porta fuori i dati dei core, **consegna** li porta dentro; **porta dell'host** è la strada fra il computer e i core; **innesto** è mettere nei file veri le modifiche provate in copia; **percorso** è la logica fra due registri: il più lungo decide il clock.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO oggi:** la prova corta del core a 5 stadi, rifatta qui: 305 casi, 0 errori. Di questi, 4 (`limite_fpga`) usano sempre 4 stadi, e 49 dei 100 circuiti a caso sono saltati, perché quel programma a caso non sta nel calendario. Non è quindi la prova intera: quella è al §2.
- **LETTO, sintesi vera del 24/12** (64 core, 14 stadi, 8 x 8; il file intero, 148 righe, impronta 030547e067dc giusta: `lab/rtl-fpga/clock-250/results/synthesis-24-12.txt`): i percorsi lenti di Vivado, uno per uno, al §3.
- **MISURATO con Yosys:** l'elenco dei percorsi più lunghi di raccolta e consegna (`lab/rtl-fpga/clock-250/paths.py`), §3. È una classifica, non un clock.
- **MISURATO con Yosys dal thread della corsia, da rifare qui:** il nodo della rete divide il numero del core per le colonne in un ciclo solo. Con 8 o 16 colonne sono solo fili; con 18 (324 e 306 core) sono 16 livelli, 6,7 ns contro i 5,4 del core: **diventa il percorso più lento di tutti**. La sintesi del 24/12 aveva 8 colonne e non poteva vederlo (`/mnt/project-files/lane-circuit/node-columns/README.md`).
- **LETTO:** nessun ramo aperto cambia `core-v4-shell/`, `cl-v4-merge/` o `core-v4/` (26/12, ore 8:40). Il ramo della corsia non è ancora su GitHub: si ricontrolla prima di salvare.
- **NON verificabile gratis:** il clock vero e come Vivado chiama i registri degli stadi. Il modello di Yosys dà alla porta dell'host il percorso più corto dei quattro, mentre Vivado il 24/12 l'ha trovata quasi la più lenta (230,5 MHz): lì pesano i fili, che Yosys non vede.

## 1. Parte A: il numero di stadi
| Dove | Che cosa cambia |
| --- | --- |
| `fnx4_sizes.vh`, `fnx_cl_f2.sv` | una misura in più, `FNX4_L`, come le altre sei. Nel file resta 14, il valore delle prove di oggi |
| `lancia.sh`, `sulla_macchina.sh` (da `fai_aws.py`) | `FNX_STADI`, obbligatorio e senza riserva, da 3 a 14. Se manca, non parte niente. La macchina lo scrive in `fnx4_sizes.vh` e controlla di averlo scritto |
| `rapporti.tcl` | conta gli stadi di ogni core dai nomi dei registri `st_t`, `st_chi`, `st_rd`, `st_val`: l'indice più alto più 1. Nella sintesi del 24/12 i nomi dello stadio 2 e del 12 sono così; quello dell'ultimo registro non si è visto. Se sono diversi da quelli chiesti, o non si trovano, è un errore, come per la cassetta |
| `regola.py` | un circuito con altri stadi non decide niente. La tabella a 64 core vale ancora: confronta pezzi dello stesso circuito |
| `prova_design.py --taglia` | un numero in più: legge il circuito con Yosys e conta gli stadi dei registri di ogni core, prima di pagare |
| `space_large.py` | lo spazio a 5 stadi e la forma da 306 core (18 colonne × 17 righe, come la compilano tutti i programmi con la corsia di `multi-fpga/`: con la griglia girata il caricatore li rifiuta e le memorie stanno in altri core), con le stesse due strade di conto |
| `LEGGIMI.md` | i comandi per 324 core, 5 stadi. Quelli per 306 con la sola griglia, maschera e parametri, segnati "non pronti: manca la corsia" *(fatto in modo diverso: li stampa `clock-250/forms.py`, e `LEGGIMI.md` lo dice. Tutte e due le forme sono segnate non pronte finché manca il nodo nuovo)* |

**File fuori dalle tre cartelle.** `cl-v4-exchange/sources.txt` tiene le impronte dei file del circuito: cambia solo quello, con il suo programma. Va chiesto al coordinatore. Per `small-cl/` la modifica si consegna in `clock-250/for-small-cl/`, senza applicarla *(applicata il 26/12, con il sì di Mirco)*.

## 2. Parte A: le prove a 5 stadi
Le prove che ci sono scrivono il numero di stadi dentro il loro codice, in più punti, e lanciano altri programmi: cambiarlo da fuori lascerebbe pezzi a 14 o a 4 senza dirlo. Quindi `clock-250/stages_copy.py CARTELLA` fa **una copia del repository** e lì cambia ogni punto. Un testo che non si trova è un errore. I file veri non si toccano.

| Che cosa si cambia nella copia | Dove |
| --- | --- |
| le forme dei core (`CONF`, `LONTANI`, `LENTI`, `SENZA`, `GRANDE`), `limite_fpga` (oggi 4) e `limite_ritorno` (scritto a mano per 3) | `core-v4/prove4.py` |
| `SIZES`, `LARGE`, `TODAY`, `MASKED`, i due numeri scritti a mano, `sizes` (deve restare diverso da 5: 6) e l'elenco `SKIPPED`, che si ricalcola | `cl-v4-exchange/bench/cl_cores.py` |
| `-GL=4` | `cl-v4-exchange/bench/bridge.py`, `core-v4-shell/banco/cl4.py` |
| `CONF`, `GRANDE` | `core-v4-shell/prove_cl4.py` |
| `FNX4_L` | `fnx4_sizes.vh` |
| **sbarramento:** il core della copia si ferma con un errore se lo si costruisce con altri stadi (tranne i 6 di `sizes`, *fatto: il core accetta 5 o 6 e basta*) | `core-v4/rtl/fnx4_core.sv`, solo nella copia |

Lo sbarramento vale anche nei programmi lanciati da altri programmi: una prova rimasta a 14 o a 4 non passa in silenzio, si ferma.

| Prove, nella copia | Quante |
| --- | --- |
| `core-v4/prove4.py`, intera | 2.022 casi; oggi 750 a 3 stadi, 425 a 4, 395 a 7, 423 a 14, 29 fissi |
| `core-v4/guasti4.py` | 179 guasti, tutti da trovare anche a 5 *(fatto: due si vedono o no secondo l'istante, cioè secondo il seme: nella copia si provano quattro semi, 3, 0, 1 e 2)* |
| `cl-v4-exchange/run_tests.py` e `run_faults.py` | tutti i gruppi, 207 guasti |
| `cl-v4-clock/run_tests.py` | due clock |

- Un guasto che a 5 stadi non si trova è un buco nelle prove: si guarda uno per uno. Se riguarda un pezzo che a 5 stadi non esiste, si scrive.
- **I gruppi di 16 core con DT = 2** nelle prove di oggi quasi non ci sono: nessun caso di `prove4.py` ha DT = 2 e più di 16 core, e `large` è l'unico in quelle dello scambio (2 programmi). Per la parte B si aggiungono, in `clock-250/`, una macchina intera di 6 × 6 core con DT = 2 *(`tests/whole.py`)* e le sole raccolta e consegna, vecchia e nuova affiancate, con 64 e 324 core.
- I casi che a 5 stadi non si compilano si contano e si scrivono, non si tolgono in silenzio.
- Le corse lunghe vanno su GitHub Actions, al massimo 8 macchine insieme.

## 3. Parte B: i percorsi, in copia
**Che cosa dice la sintesi vera** (mancano a 4,000 ns = 250 MHz):

| Percorso | ns che mancano | Livelli | Che cos'è | Chi lo può toccare |
| --- | --- | --- | --- | --- |
| registri del core → fine del calcolo | 0,349 (229,9 MHz) | 10 | logica del core | corsia: `fnx4_core.sv` |
| registri del core → memoria del core | 0,347 | 5 | logica e filo | corsia |
| porta dell'host → shell di AWS | 0,339 | - | filo lungo, sullo stesso clock | **già risolto** il 25/12: ora in mezzo c'è il passaggio fra i due clock |
| **consegna → tutti i core** | **0,293 (232,9 MHz)** | **1** | **filo: 4,28 ns per una porta sola** | **qui** |
| porta dell'host, dato verso tutti i core | 0,265 | 0 | filo | corsia: `fnx4_macchina.sv` |
| memoria del core → registro dopo il calcolo | 0,248 (235,4 MHz) | 4 | logica del core: conta per dividere gli stadi | corsia: `fnx4_core.sv` |
| memoria del core → porta dell'host | 0,242 | 5 | logica | corsia |
| stato, inizio del Vcycle → core | 0,195 e 0,123 | 1 e 0 | filo | corsia: `fnx4_passo.sv`, `fnx4_macchina.sv` |
| reset → tutti i core | 0,168 | 1 | filo | un registro in `fnx4_per_cl.sv`, ma chi lo riceve è della corsia |
| nodo della rete → registri del core | 0,128 | 5 | logica | **qui il nodo** |
| **raccolta: tabella → core** | margine 0,023 (251,4 MHz) | 6 | logica e filo | **qui** |

A 64 core, fuori dal core pesano i **fili**: un registro solo che arriva a tutti. A 324 core è peggio, perché i core sono 5 volte tanti. Yosys non vede i fili: dice solo quali catene di logica sono lunghe. Quindi due misure, non una (punto 4 delle prove).

**Fin dove si arriva.** Il core di oggi resta a 229,9 MHz e non è nostro. La parte B toglie gli altri ostacoli che si possono togliere qui; da sola **non porta a 250**. La proposta per il core si scrive e si fa dopo la corsia: con 5 stadi c'è un ciclo di sola attesa, l'ultimo *(corretto il 26/12: prima qui c'era scritto "il 3 e il 4", ma nel terzo si sceglie il valore)*, quindi lettura dei registri e calcolo si possono dividere in due senza cambiare il numero di stadi. Resta però l'uscita della memoria (235,4 MHz): vedi `RISULTATI.md`, punto 5. NON verificato: la memoria del core potrebbe vedere scritture un ciclo dopo.

Regola: **la copia deve comportarsi uguale a ogni ciclo** dove il caricatore conta i cicli, perché `carica4.py` è del thread della corsia. Un ciclo in più è ammesso solo dove chi riceve aspetta comunque (righe verso l'altra FPGA, crediti).

| Pezzo | Come si accorcia | Cicli |
| --- | --- | --- |
| **Nodo** (`fase3/rtl/fnx_nodo.sv`), con colonne che non sono una potenza di 2 | tabelle piccole al posto della divisione. "Sono arrivato" è un confronto con il numero del core sulle porte locale e x; sulla porta y resta il confronto della sola riga, se no non è uguale (18 colonne, nodo 0, `iy_dst` = 1) | uguali |
| **Consegna, parola verso i core** | dei due registri che ci sono già (DT = 2), il primo diventa una copia per ogni gruppo di 16 core, senza logica davanti se non "è per questo gruppo"; la scelta si fa dentro il gruppo | uguali |
| **Raccolta, tabella verso i core** | lo stesso: prima il gruppo, poi il core dentro il gruppo | uguali |
| **Raccolta, 1 valore su 324** | la scelta in due passi: dentro il gruppo un ciclo prima, poi fra i gruppi | uguali |
| Raccolta: conto dei cicli e tabella dei passi → indirizzo della tabella | passi letti in anticipo; il confronto "si può partire" è già fatto in un registro | uguali |
| Raccolta: posto della parola → riga da 512 bit | posto già decodificato un ciclo prima | uguali |
| Raccolta: copia del lotto che si riempie | i valori si leggono un ciclo prima, **e se in quel ciclo il passo prima li sta cambiando si prende il valore nuovo**: senza, due passi di fila dello stesso lotto leggono la copia vecchia (provato dal revisore) | uguali |
| Raccolta: coda dei lotti pronti → ultima riga → coda | la testa della coda in registri | +2 verso l'altra FPGA |
| Raccolta: un programma muto (0 passi) seguito da un altro senza reset | la riga proposta dal thread della corsia (`n_passi == 0`), da provare qui | - |
| Consegna: decisione → posto del lotto | il posto dopo si calcola mentre si guarda il lotto | uguali |
| Consegna: scelta del lotto | maschera "dopo l'ultimo servito" già in registri | uguali |
| Consegna: crediti da rendere | un registro in più, un credito ogni due cicli (un lotto ne costa almeno 4) | +1 o +2 sul credito |
| Consegna: reset troppo corto | `rst` su `e2_cv` ed `e3_cv` | uguali |
| Porta dell'host: scritture a pacchetti | conti su indirizzo e corsie fatti quando arriva la battuta; errori un registro dopo *(fatto: non è servito, anche gli errori restano allo stesso ciclo)* | uguali |

**DT = 3 non si fa ora:** darebbe un registro in più fra consegna e core, ma cambia la compilazione. Resta la prima riserva se la sintesi dice che il filo è ancora troppo lungo.

**File da cambiare insieme all'innesto** *(fatto: li cambia tutti `clock-250/graft.py`, con i guasti riscritti; per lo stesso motivo anche `core-v4-shell/prove_ponte.py` e, quando il ramo `4odp16` sarà sul ramo comune, `f2-exchange-prep/tests/circuit_faults.py`)*, perché cercano righe esatte del circuito: `core-v4/guasti4.py` (21 guasti nella raccolta, 37 nella consegna), `cl-v4-exchange/run_faults.py`, `core-v4-shell/fai_ponte.py` (il ponte si cambia lì, non nel file generato), `core-v4-shell/equivalenze.py`. Per ogni riga riscritta si scrive il guasto equivalente: nessuno si toglie. Il nodo sta in `fase3/`, fuori dalle tre cartelle: si prova in copia e si innesta con il resto. **Senza il nodo nuovo la sintesi a 324 core non va fatta.**

**Prove della parte B**
0. Nodo: tutti i 2.048 numeri di core possibili, per ogni posizione, con le griglie 8 × 8, 12 × 8, 16 × 16, 17 × 18, 18 × 17, 18 × 18 e 19 × 14: uguale a quello di oggi.
1. Vecchio e nuovo affiancati, con 4, 20, 64 e 324 core e DT = 1, 2 e 3 (con DT = 1 non c'è un registro da usare per i gruppi: resta la scelta diretta di oggi), stessi ingressi a caso ma leciti, compresi passi di fila dello stesso lotto e raccolta sempre piena: uscite uguali a ogni ciclo dove deve essere così; dove è ammesso un ritardo, stessi dati nello stesso ordine. Un guasto messo apposta in ogni punto cambiato si deve trovare.
2. Reset da 1, 2, 3 e 4 cicli: 0 scritture nelle cassette.
3. Nella copia di §2 con i file nuovi: le prove del core e del circuito a 5 e a 14 stadi, guasti compresi, e quelle dello scambio del ramo `4odp16`.
4. Due misure, prima e dopo (`paths.py`; *fatto: `results/paths.txt`*):
   - **logica (Yosys):** il percorso più lungo di raccolta, consegna, nodo e porta dell'host contro quello del core a 5 stadi, con il filo a 0,2, 0,3 e 0,4 ns per salto. Il core è a 4,72 / 5,42 / 6,12 ns. Oggi la raccolta è a 3,87 / 4,87 / 5,87 (82, 90, 96%), la consegna a 3,89 / 5,19 / 6,49 (82, 96, 106%). **Traguardo: al massimo l'85% con tutti e tre i fili.** Raccolta a 64 e 324 core. La consegna a 324 finisce la memoria di Yosys: si misura a 64 e 128 e si dice;
   - **fili:** a quanti core arriva un registro solo. Oggi tutti. **Traguardo: nessun registro di dato o di scelta di raccolta e consegna arriva a più di 16 core.** È il numero che ha a che fare con il percorso peggiore del 24/12.
5. Spazio: LUT in più sotto l'1% del chip a 324 core.

**Giorni della parte B: 3,5-4,5** (STIMATO). L'innesto aspetta la corsia.

## 4. Ordine
1. Parte A nei file veri, prove a 5 stadi, revisione pulita, salvataggio.
2. Parte B in copia, prove, revisione pulita, salvataggio della sola cartella `clock-250/` con il file dell'innesto.

## Che cosa può andare storto
| Rischio | Come ci si accorge |
| --- | --- |
| Vivado fonde o rinomina i registri degli stadi e il conto è sbagliato | errore scritto, il circuito resta e il clock si legge: decide Claude con gstack. Si può contare di nuovo senza rifare la sintesi |
| Una prova dice "a 5 stadi" ma ne usa 14 | lo sbarramento nella copia ferma la costruzione |
| La copia della parte B invecchia mentre la corsia cambia i suoi file | la copia tocca nodo, raccolta, consegna e ponte. La corsia oggi cambia una riga della raccolta (il programma muto), già messa nella copia; prima dell'innesto si confrontano di nuovo i file e si rilancia tutto |
| Con la corsia il percorso più lento diventa un altro | si rifà `paths.py` dopo il suo innesto |
