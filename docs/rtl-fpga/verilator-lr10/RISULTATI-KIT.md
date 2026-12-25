# Kit per misurare Verilator su lr10: che cosa è pronto (24/12/2026, aggiornato il 25/12)

**Sì, il kit è pronto e provato gratis.** Nessun server acceso, 0 € spesi. La misura vera la lancia Mirco (sì del 24/12 a una misura). Il 25/12 si è aggiunta una tappa finale con tutti i 97 core al lavoro: §6.

**La misura è stata fatta il 25/12:** 19,96 kHz come riferimento (`RISULTATI-MISURA.md`). Questo documento racconta lo stato del kit prima del lancio.

**Cosa vendiamo e a chi:** ore di simulazione di chip più veloci di Verilator, ad aziende che fanno chip e oggi usano Verilator. Il kit misura Verilator, cioè il numero da battere di 5,5 volte.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO qui, 4 CPU:** lr10 vero compilato e fatto girare con 4 e con 2 thread; tutte e cinque le configurazioni sul chip piccolo (3×3, 6 core); i guasti messi apposta; accensione e raccolta con un AWS finto; il costo in due modi.
- **STIMATO:** durata sul server (da 2 ore e 20 a 3 ore e mezza, con la tappa nuova) e costo.
- **NON verificato, lo dice solo la corsa vera:** la velocità con 8-64 thread; i pacchetti e la compilazione di Verilator su quel server (qui si è controllato che pacchetti e commit esistano); lo spegnimento vero (qui i suoi comandi si controllano solo come testo); la quota AWS libera quel giorno. I 9,27 kHz di Parendi sono RIPORTATI.

## 1. Le prove
| Prova (§6 del piano) | Esito |
| --- | --- |
| lr10 con 4 thread | giusto: ciclo 451.524, stessi accessi e stesse impronte, nei due modi di mettere i thread. Preparato in 423 s con 7,5 GB, compilato in 966 s |
| lr10 con 2 thread | giusto: ciclo 451.524, stessi accessi e stesse impronte, nei due modi. Preparato in 387 s, compilato in 1.519 s |
| Cinque configurazioni sul 3×3 | tutte costruite e giuste: 25 corse su 25, dalla prima tappa al rapporto finale (`results/3x3-five-configurations.txt`). La corsa di controllo è stata aggiunta dopo ed è provata solo con gli strumenti finti |
| Guasti | 16 guasti, tutti visti, più un giro senza guasti (`test_bench.sh`): impronta o ciclo sbagliato, programma caduto o ucciso, corsa lenta, compilazione fallita, profilo che non corrisponde, tappa fermata a tempo, sorgenti diversi |
| Script del server | 8 casi, tutti giusti, con strumenti finti (`aws/test_machine.sh`) |
| AWS finto | 35 casi, tutti giusti (`aws/test_fake_aws.py`): macchina non ammessa, altra macchina del progetto accesa, freni e allarme, raccolta |
| Costo | `cost.py` e `cost.awk` danno gli stessi numeri |

**Le velocità viste qui non valgono niente come confronto:** questo computer ha 4 CPU e intanto compilava. Per esempio lr10 con 4 thread ha fatto 0,78 e 1,01 kHz.

**Una cosa utile imparata qui.** Sul 3×3 le corse finali sono uscite più lente di quelle di scelta (21,5 contro 30,7 kHz), perché il computer era occupato, e il kit non lo diceva. Sul server questo farebbe sembrare Verilator più lento, a nostro favore. Ora il kit avvisa, e per il 5,5× usa la mediana più alta di tutta la misura (piano §3, punti 9 e 10).

## 2. Quanto costa la misura vera
Euro con IVA, disco e indirizzo compresi (STIMATO, prezzi del listino AWS del 24/12).

| Macchina | Se dura 3 ore, senza la tappa del §6 | Tetto (5 h 45) |
| --- | --- | --- |
| c7i.16xlarge (Intel, 32 core veri) | 9,68 € | 18,56 € |
| c8i.16xlarge (Intel, 32 core veri) | 10,16 € | 19,48 € |
| c8a.16xlarge (AMD, 64 core veri) | 11,68 € | 22,39 € |

La tabella di marcia parla di una c7i e di circa 19 €. **Consiglio: c8a.** Sulle macchine gratuite di GitHub, con 4 thread, l'AMD ha fatto 4.520 cicli al secondo e l'Intel 2.190 (MISURATO su un altro chip, `verilator-veloce/RISULTATI-MULTITHREAD.md`). Con la sola c7i rischiamo un Verilator troppo lento e un 5,5× troppo facile, che un cliente smonterebbe subito.

## 3. Prima di accendere
1. **Fatto (24/12):** il programma e i cicli sono quelli del lavoro 1 (lr10 con il programma vero nel modello del motore). Il chip originale in Verilator del lavoro 1 usa lo stesso commit di Parendi (46cb8a77), lo stesso `mt-mm_32` (impronta 0cc13ba3…) e la stessa memoria da 64 KiB, e dà lo stesso ultimo ciclo, 451.524, con gli stessi accessi e le stesse impronte. Il modello del motore è uguale a quello sui 40 segnali dei due bus, in tutti i 451.521 cicli confrontati, e nella memoria finale; nel suo conteggio finisce al 453.354, perché il reset dura di più. Nel kit non cambia niente. Fonte: commit 2ea5d561, `lab/rtl-fpga/lr10-program/`. **Per il 5,5×** dal lato del motore va usato il programma compilato con la memoria: oggi 2.862 cicli del motore per ciclo del chip, con un solo tentativo per FPGA, non i 2.556 di un lr10 senza memoria.
2. Nessuna sintesi accesa: la macchina usa tutta la quota. Il comando controlla da solo e si ferma.
3. Il sì di Mirco alla spesa e alla macchina.

## 4. Che cosa non dimostra
- Con `mt-mm_32` lavora un core su 97: per questo c'è la tappa del §6. È il programma di serie della demo di Parendi per lr10, ma l'articolo non dice quale ha usato.
- I thread si scelgono senza profili; con i profili il numero migliore potrebbe spostarsi.
- Se tutte e tre le corse di un'opzione vengono rallentate allo stesso modo, e la corsa di controllo no, il kit non se ne accorge. Tutte le corse restano stampate.
- È una macchina sola: un server più veloce può esistere.

## 5. Revisioni
La tabella dei giri è in fondo a `PIANO.md`, i rapporti sono in `gstack/`.

## 6. La tappa con tutti i 97 core al lavoro (25/12, `PIANO-97-CORE.md`)
Dopo le 5 corse finali: coppie "programma di prima, programma nuovo" in ordine alternato, 5 con la configurazione del numero e 5 con la migliore senza profili. In più circa 19 minuti e 1,20 € (STIMATI): la durata tipica passa da 11,68 a circa 12,90 €, il massimo resta 22,39 €.

| Prova (§6 del piano) | Esito |
| --- | --- |
| Il numero di prima non cambia | giusto: con la tappa o senza, le sei righe del rapporto e il file delle corse sono identici, anche con 9 guasti nella tappa. Corse nuove scritte apposta fra le vecchie: la prova lo vede (`test_bench.sh allcores`) |
| Guasti della tappa | giusto: impronta o ciclo sbagliato, programma caduto, ucciso, lento, assente o diverso, tempo che non basta. Il numero arriva intero e si dice che cosa manca |
| Regola di lettura | giusto: uguale in tre modi su 400 misure a caso (`test_allcores.py`) |
| Server finto | 11 casi giusti (`aws/test_machine.sh`), anche con un file della tappa sbagliato e con una corsa che non finisce mai |
| AWS finto | 41 gruppi giusti (`aws/test_fake_aws.py`): dopo una misura il lancio si ferma senza chiamare AWS, anche se la risposta all'accensione si era persa; dopo un rifiuto chiaro si può riprovare |
| Costo | uguale in due modi |
| Programma nuovo su lr10 vero, 4 thread, qui | giusto: ciclo 491.403, accessi e impronte di `lr10-all-cores/results/expected.txt` (`results/lr10-all-cores.txt`). Una coppia sola: la seconda non ci stava nel tempo dato e non è partita, come deve |
| Corsa vera completa sul 3×3, 2 thread, qui | giusto: 46 corse su 46, dalla prima tappa all'ultima, 20 sono delle coppie (`results/3x3-all-cores.txt`). Il computer era occupato: velocità e rapporti non valgono |

**Che cosa non dimostra:** la regola è severa, quindi con corse che ballano di qualche punto è probabile un "non deciso". Non vuol dire che la velocità è la stessa. Per il 5,5× vale comunque la più alta (raccomandazione, da rivedere con Mirco).
