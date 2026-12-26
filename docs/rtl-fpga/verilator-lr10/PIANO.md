# Misurare Verilator su lr10: piano (24/12/2026)

**Sì, si può preparare tutto gratis.** Questo piano fissa le regole **prima** di misurare. Il kit si prova qui a 0 €. Il server si accende solo con il sì di Mirco.

**Cosa vendiamo e a chi:** ore di simulazione di chip più veloci di Verilator, ad aziende che fanno chip e oggi usano Verilator. Qui si misura solo Verilator, il termine di confronto del 5,5×.

**La domanda:** quanti cicli al secondo fa il miglior Verilator su lr10 (97 core) su un server di oggi? Il 5,5× si conta sulla velocità più alta fra quelle misurate (§3, punto 10) e i 9,27 kHz dell'articolo di Parendi (`TABELLA-DI-MARCIA.md` §3).

**Aggiunta del 25/12, prima di misurare:** dopo le corse finali c'è una tappa con il programma che fa lavorare tutti i 97 core. Regole, tempi e prove in `PIANO-97-CORE.md`. Qui non cambia niente: né il numero, né i limiti, né il tetto.

**Misura fatta il 25/12:** 19,92 kHz, 19,96 come riferimento per il 5,5×. Risultati in `RISULTATI-MISURA.md`. Le regole qui sotto sono quelle scritte prima e non sono cambiate.

## Cosa ha verificato / cosa NON ha verificato
- **Verificato qui:** lr10 si prepara con 4 thread in 423 s e 7,5 GB (MISURATO, `results/lr10-2-and-4-threads.txt`; una prima prova con le opzioni dell'articolo ne aveva presi 519); clang è installabile dai pacchetti di Ubuntu; l'immagine Ubuntu 24.04 del 18/12/2026 è nell'elenco pubblico di Canonical; i prezzi sono nel listino pubblico di AWS del 24/12.
- **RIPORTATO (Parendi, arXiv 2403.04714 v2, tab. 2 e 3, §6):** 9,27 kHz su lr10 con 28 thread, su uno Xeon 6348 con 28 core per processore; 6,27 kHz con 32 thread su un EPYC 9554. Verilator 5.006 con `-O3`, provati da 2 a 32 thread. L'articolo non nomina l'uso di profili (PGO).
- **NON verificato, lo dice solo la corsa:** la velocità con più di 4 thread, la durata vera sul server, se la quota AWS è libera quel giorno.

## 1. Che cosa si misura (fisso)
| Voce | Valore | Perché |
| --- | --- | --- |
| Chip | lr10, `BigRocket10x10CoreMeshConfig`, Verilog di Parendi al commit 46cb8a7, memoria esterna da 64 KiB | è il chip del 5,5×, con la memoria che avrà nel motore |
| Programma | `mt-mm_32.hex` | è quello di serie nel Makefile pubblico di Parendi per lr10. L'articolo non dice che programma ha usato |
| Cicli | tutti: dal reset a "Test passed", ciclo 451.524 | nessuna finestra scelta da noi |
| Verilator | 5.054, da sorgente, commit bbb60a40 | la versione usata in tutto il progetto |
| Tempo contato | solo il ciclo di simulazione; accensione e caricamento fuori | favorisce Verilator, quindi è il confronto più duro per noi |
| Risultato giusto | ogni corsa finisce al ciclo 451.524 con gli stessi accessi e le stesse impronte di `n4-memoria/a4/risultati/corsa-s8192.txt` | una corsa veloce ma sbagliata non vale |

**Che cosa non dimostra.** Con questo programma lavora un core su 97, gli altri 96 girano su un salto (`n4-memoria/N4-MEMORIA.md`). Si usa lo stesso perché è quello della demo di Parendi e quello che girerà nel motore: il confronto vale solo a parità di programma. Verilator ricalcola tutto il chip a ogni ciclo, quindi la velocità dovrebbe dipendere poco da quanti core lavorano: il kit stampa la velocità ogni 50.000 cicli e lo fa vedere, ma non prova il caso con 97 core al lavoro.

## 2. Le configurazioni (fisse)
| Nome | Opzioni di Verilator | Compilatore |
| --- | --- | --- |
| **articolo** | quelle del Makefile di Parendi (`-O3 --x-assign 0`) | g++ 13, `-Os` (quello di serie) |
| **guida** | quelle che la guida di Verilator dà per la velocità: `-O3 --x-assign fast --x-initial fast --no-assert` | clang 18, `-O3 -march=native`, collegato statico (la guida consiglia clang, `-march=native` e statico; `-O3` del C++ è scelta nostra) |
| **guida-gcc** | come guida | g++ 13, `-O3 -march=native` |
| **profilo-thread** | guida, con i thread bilanciati su una corsa di prova (`--prof-pgo`). Se Verilator dice che il profilo non corrisponde (`PROFOUTOFDATE`), la configurazione è eliminata | come guida |
| **profilo-tutto** | la più veloce fra guida e profilo-thread | clang, ricompilata su una corsa di prova (`-fprofile-generate`, poi `-fprofile-use`; serve il pacchetto `libclang-rt-18-dev`). Senza profilo la configurazione è eliminata |

- **Thread:** 8, 12, 16, 20, 24, 28, 32, 48 su tutte le macchine, più 64 su quelle con 64 core veri.
- **Dove girano i thread:** due modi, tutti e due senza ricompilare. *Fissato:* `numactl` dà tanti core veri quanti sono i thread, e la scelta automatica di Verilator è spenta; quando i thread sono più dei core veri (48 su c7i e c8i) si aggiungono i thread gemelli. *Automatico:* sceglie Verilator. Il terzo modo, lasciar fare a Linux, non si prova a parte; con 64 thread su 64 core (c8a) "fissato" è proprio questo.
- I thread si scelgono con "guida" e non si ricercano per i profili: con i profili il numero migliore potrebbe spostarsi, e questo resta un limite dichiarato.

## 3. L'ordine e la regola di scelta (fissa)
1. **Giro largo:** configurazione "guida", tutti i numeri di thread, i due modi, 1 corsa ciascuno.
2. **Finale del giro largo:** i 4 migliori fanno altre 3 corse. Vince la mediana più alta: fissa thread e modo.
3. **Opzioni:** con quei thread e quel modo, le altre quattro configurazioni, 3 corse ciascuna. In fondo la "guida" fa una corsa di controllo.
4. **Il numero:** la configurazione con la mediana più alta fa **5 corse nuove**. Il numero è la loro mediana. Le corse che hanno fatto scegliere non contano, così la fortuna non entra nel numero.
5. Il tempo per le 5 corse finali è **riservato**: se il tempo stringe si saltano le configurazioni del punto 3, mai il punto 4. Il kit scrive che cosa manca: configurazioni, numeri di thread mai misurati bene, finalisti senza le 3 corse. Se manca qualcosa, il numero si presenta come "almeno".
6. Una corsa sbagliata (ciclo o impronte sbagliati, programma caduto) elimina il programma compilato che l'ha fatta (configurazione e numero di thread). Una corsa che non finisce in tempo elimina solo quel modo di mettere i thread, non l'altro. Dopo una corsa così non si ripetono le altre dello stesso gruppo. Tutto si scrive. Se succede nelle corse finali, la configurazione che segue prende il suo posto, una volta sola.
7. Mai una corsa a tempo mentre si compila.
8. Accanto al numero si scrivono sempre: il migliore **senza profili** (quello che un cliente ottiene seguendo la guida), la configurazione "articolo", minimo e massimo delle 5 corse.
9. **Macchina disturbata.** Se due corse giuste e uguali (stessa configurazione, thread e modo, in qualunque tappa) distano più del 10%, il kit scrive quali e avvisa che il numero può essere troppo basso. Aggiunta il 24/12, prima di misurare, perché è successo qui sul 3×3 con il computer occupato (30,7 contro 21,5 kHz). Le corse di un programma eliminato per un risultato sbagliato non si guardano. Limite: nel giro largo ogni prova si fa una volta sola, quindi un disturbo lì può far scartare un numero di thread senza che si veda. Lo stesso vale se tutte e tre le corse di un'opzione sono rallentate allo stesso modo e la corsa di controllo no: per questo si stampano tutte le corse.
10. **Per il 5,5× vale la mediana più alta di tutta la misura (3 corse di scelta, 3 di opzioni o 5 finali), o 9,27 kHz se è più alto.** Il confronto si stampa anche se le 5 corse finali non sono complete e il numero non c'è. Una mediana conta anche se una corsa successiva della stessa cosa non finisce in tempo; non conta mai se una corsa ha dato un risultato sbagliato. Così un disturbo non può abbassare il confronto sotto una velocità che Verilator ha già fatto. Con più macchine, il più alto dei loro confronti. *Deciso da Claude, da rivedere:* i profili sono ammessi anche se imparano sullo stesso programma che poi si misura. È il caso migliore per Verilator, quindi il più duro per noi.

## 4. La macchina
Quota normale: 64 vCPU, tutta usata. Quindi **mai con una sintesi accesa**: il comando si ferma se trova un'altra macchina del progetto.

| Macchina | Processore | Core veri | $ l'ora (listino 24/12) | 3 ore | Al massimo (5 h 45) |
| --- | --- | --- | --- | --- | --- |
| c7i.16xlarge | Intel Sapphire Rapids | 32 | 2,8560 | 9,68 € | 18,56 € |
| c8a.16xlarge | AMD EPYC 9R45 | 64 | 3,4486 | 11,68 € | 22,39 € |
| c8i.16xlarge | Intel Granite Rapids | 32 | 2,9987 | 10,16 € | 19,48 € |

Euro con IVA, disco e indirizzo compresi (STIMATO). **Durata STIMATA 2 - 3 ore:** circa 1 ora e un quarto per preparare e compilare (le 8 preparazioni partono insieme), più 48 corse da 451.524 cicli (50 su c8a, che prova anche 64 thread), che durano da 35 a 50 minuti a 7-10 kHz e il doppio alla metà della velocità. Il tetto è 5 ore e mezza dall'accensione del sistema, più un quarto d'ora per l'avvio. La tabella di marcia parla di c7i e circa 19 €.
**Da decidere con Mirco a kit chiuso.** Sulle macchine gratuite di GitHub, con 4 thread sul 64 core, l'EPYC 9V45 fa 4.520 cicli al secondo e lo Xeon 6973P-C 2.190 (MISURATO, `verilator-veloce/RISULTATI-MULTITHREAD.md`). Sono parenti stretti di c8a e c8i. Quindi la sola c7i rischia di dare un Verilator troppo lento e un 5,5× troppo facile. Il kit accetta tutte e tre, una alla volta.

## 5. Il kit
Cartella `lab/rtl-fpga/verilator-lr10/`, codice in inglese:
- `harness.cpp`: il programma che fa girare il chip. Fa gli stessi passi di quello di Parendi; in più dice a Verilator quanti thread usare e stampa la velocità ogni 50.000 cicli.
- `bench.sh`: prepara, compila, corre. **Lo stesso file gira qui e sul server**; cambiano solo le liste.
- `choose.py`, rifatto in `choose.awk`: la regola del §3. Se i due non scelgono uguale, il kit lo dice.
- `aws/`: accensione, corsa e raccolta, copiate da `core-v4-shell/aws/` (26 giri di revisione), che non si tocca. Restano i tre freni: spegnimento a tempo sulla macchina, secondo spegnimento forzato, allarme di AWS da fuori. La macchina si cancella allo spegnimento.
- `aws/limits.sh`: tempi e macchine ammesse in un posto solo. `aws/cost.py` e `aws/cost.awk`: il costo in due modi.

Sul server si crea solo: la macchina, il suo disco, l'allarme. Niente chiavi, porte aperte o depositi. I risultati escono sulla console, come per la sintesi.

## 6. Le prove che chiudono il kit (tutte a 0 €)
1. lr10 compilato qui con 2 e 4 thread da `bench.sh`, configurazione "guida" (quella del giro largo): ciclo 451.524 e impronte già salvate. Le velocità viste qui **non** sono il numero di confronto.
2. Tutte e cinque le configurazioni, regola di scelta compresa, sul 3×3 (6 core, stesso programma), che si compila in pochi minuti. Il suo ciclo finale e le sue impronte si fissano prima, con 1 thread e le opzioni dell'articolo.
3. Guasti messi apposta, tutti visti: impronta sbagliata, corsa che non finisce, compilazione fallita, tempo che finisce, profilo che non corrisponde.
4. Accensione, corsa e raccolta con un AWS finto: i casi di `core-v4-shell/aws/test_aws_finto.sh` che valgono ancora, più macchina non ammessa e altra macchina del progetto accesa. Lo script del server gira qui con strumenti finti; i comandi di spegnimento si controllano solo come testo e non si eseguono mai su questo computer.
5. Il costo uguale nei due modi.
6. gstack e revisore esterno: zero critici e alti.

## 7. Rischi
| Rischio | Che cosa si fa |
| --- | --- |
| La preparazione dura più del previsto | il tetto è 5 ore e 45; ogni tappa ha un'ora limite; le configurazioni con i profili sono le ultime, e se saltano si scrive |
| clang o i profili non reggono su lr10 | la configurazione è eliminata, le altre restano |
| Memoria: 8 preparazioni insieme | 8 × 7,5 = 60 GB su 128; il kit ne avvia una ogni 10 GB di memoria |
| Il lavoro 1 sceglie un altro programma | si cambia **prima** di lanciare: programma, ciclo e impronte stanno in un posto solo di `bench.sh` |
| Quota occupata | AWS rifiuta e non si spende niente |

## Revisioni del piano e del kit
| Giro | gstack `plan-eng-review` | Revisore esterno | Dopo |
| --- | --- | --- | --- |
| 1 | 0 critici, 0 alti, 4 medi, 3 bassi: **PULITO** (`gstack/01-plan-eng-review.md`) | 0 critici, 0 alti, 3 medi, 2 bassi: **PULITO** (`gstack/02-revisore-esterno.md`) | corretti tutti: tempo riservato alle corse finali, una sola definizione del numero, programma dell'articolo non noto, 48 thread su 32 core, profili che non corrispondono, prova qui con "guida", 3×3 con 6 core, durata scritta con il conto |
| 2 (kit e piano corretto) | `review` completa: 0 critici, **1 alto**, 2 medi, 4 bassi: NON PULITO (`gstack/03-review-kit.md`) | 0 critici, 0 alti, 1 medio, 5 bassi: **PULITO** (`gstack/04-revisore-esterno-kit.md`) | corretti tutti. Alto: il risultato diceva "non manca niente" anche se un numero di thread non era stato misurato; ora elenca che cosa manca. Regola 6 cambiata **prima** di misurare: una corsa lenta elimina solo il suo modo |
| 3 (correzioni e regola nuova) | 0 critici, 0 alti, 1 medio, 3 bassi: **PULITO** (`gstack/07-review-kit-giro3.md`) | 0 critici, **1 alto**, 0 medi, 3 bassi: NON PULITO (`gstack/08-revisore-esterno-giro3.md`) | corretti tutti. Prima del giro 3, corretti i 4 bassi del giro 2 (gstack 0/0/0/4 e revisore 0/0/0/1, **PULITI**: `gstack/05`, `gstack/06`). Alto: un disturbo durante la scelta o le opzioni non si vedeva. Cambiato metodo: una regola sola su tutte le corse (punto 9), il confronto prende la mediana più alta (punto 10), una corsa di controllo |
| 4 (regola nuova, risultati) | 0 critici, 0 alti, 2 medi, 2 bassi: **PULITO** (`gstack/09-review-kit-giro4.md`) | 0 critici, 0 alti, 1 medio, 5 bassi: **PULITO** (`gstack/10-revisore-esterno-giro4.md`) | corretti: una corsa fuori tempo non toglie più dal confronto una velocità già misurata; limite del punto 9 dichiarato; testi. Lasciato: una riga di avviso oltre 300 caratteri si tronca in fondo all'elenco, l'avviso resta |
| 5 (correzioni del giro 4) | 0 critici, 0 alti, 1 medio, 1 basso: **PULITO** (`gstack/11-review-kit-giro5.md`) | 0 critici, 0 alti, 2 medi, 0 bassi: **PULITO** (`gstack/12-revisore-esterno-giro5.md`) | corretti: l'avviso di disturbo conta anche le corse giuste seguite da una fuori tempo; il confronto esce anche senza il numero. Tre giri di fila con lo stesso tipo di rilievo, quindi **cambiato metodo**: `test_choose.py` rifà i punti 6, 9 e 10 in un terzo modo, su centinaia di misure a caso con corse sbagliate e fuori tempo |
| 6 (prova automatica) | non rifatta: metodo cambiato dopo il giro 5 | 0 critici, 0 alti, 1 medio, 1 basso: **PULITO** (`gstack/13-revisore-esterno-giro6.md`) | aggiunti i tre casi che mancavano alla prova e una frase al punto 9 |
| Conferma del lavoro 1 (solo testo) | 0 / 0 / 0 / 3: **PULITO** (`gstack/15`) | 0 / 0 / 0 / 1 e, riletto, 0 / 0 / 0 / 1: **PULITO** (`gstack/16`, `gstack/17`) | corretti; l'ultima frase è quella proposta dal revisore |
