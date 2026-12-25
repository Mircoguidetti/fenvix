# Meno Block RAM per core: risultati (25/12/2026)

**Stato: finito, e innestato sui file veri il 25/12/2026 (sul commit 2041ae2c di `claude/agenti`).** I comandi della prossima sintesi sono sospesi: la taglia e il clock possono cambiare.

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-k1-sintesi.md` §2. Piano: [PIANO.md](PIANO.md). Costo: 0 €. Nessuna macchina accesa, nessuna sintesi lanciata. Le scelte sono "decise da Claude, da rivedere".

Parole: **Block RAM** e **URAM** sono le memorie piccole e grandi della FPGA, le **LUT** la sua logica, che può fare anche da memoria piccola; la **cassetta** è la memoria dove un core riceve i dati dalle altre FPGA; la **coda** è quella dei dati che manda; un **guasto** è un errore messo apposta per vedere se le prove lo trovano; **CL** è la parte nostra dentro la FPGA.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione (Verilator) e con Yosys 0.72:** le prove della tabella. Ogni prova ha anche un guasto, che deve vedere.
- **MISURATO con programmi finti:** i comandi AWS. `aws` e Vivado sono finti; il kit di AWS, il Tcl e i nomi dei registri sono veri.
- **STIMATO per Vivado:** lo spazio. Lo conta Yosys, in due modi. Per il core del 24/12 Yosys contava 1.763 LUT e Vivado 1.560.
- **NON verificabile gratis:** se Vivado mette davvero la cassetta nelle LUT (per lui è un consiglio: i rapporti la contano, e se fa altro lo dicono), il clock a 324 core, e se bastano i 64 GB del server.

## Che cosa cambia
Due scelte nuove, nel solo file delle misure (`fnx4_sizes.vh`):
| | Come prima (valori di serie) | Forma nuova |
| --- | --- | --- |
| cassetta | mezza Block RAM per core | nelle LUT |
| posti nella coda | 512 | 256 |
| Block RAM per core | 4,5 | **4** |

Il core si comporta uguale a ogni ciclo: cambia dove stanno i dati, non quando si leggono. Chi carica il programma adesso conta i posti che il programma usa e li confronta con quelli del circuito: se non bastano lo rifiuta con un messaggio.

## Spazio a 324 core (18 × 18, 32.768 parole, memoria in 1 core su 4)
| | Block RAM | LUT, primo modo | LUT, secondo modo |
| --- | --- | --- | --- |
| come prima | 94,9 % | 80,0 % | 78,1 % |
| **cassetta nelle LUT, coda da 256** | **85,0 %** | **83,5 %** | **81,0 %** |
| cassetta nelle LUT, coda da 512 | 85,0 % | 87,5 % | 85,9 % |

Percentuali di quello che la shell di AWS lascia libero, contato da Vivado il 24/12. Con la memoria in tutti i core le LUT della forma nuova arrivano all'85,9 %, e all'89,7 % con la coda da 512. C'è dentro il passaggio fra i clock: 3.083 LUT, cioè le 2.950 di `cl-v4-clock/RISULTATI.md` più 133 usate come registri a scorrimento, che quel conto non guarda. Le LUT usate come memoria sono il 54-56 % delle 474.024 che possono farlo. URAM: 486 su 800.

Dopo l'innesto `lavori-lanciabili/less_bram.py`, il conto da cui è nato questo lavoro, non parte più: cerca nel core una riga che è cambiata. Vale fino al commit 2041ae2c, e il suo esito resta in `less_bram.txt`. Al suo posto c'è `cl-v4-merge/space_large.py --fewer 256` o `512`, e lo dice la seconda riga di quel file.

## Le prove dell'incarico
| # | Prova | Esito |
| --- | --- | --- |
| 1 | core nuovo e core di K1 fianco a fianco, tutti i registri e le memorie a ogni ciclo | coda da 512: **2.042 programmi, 0 diversi**. Coda da 256: 2.042 programmi, **0 diversi, 1 rifiutato**: vuole 316 posti, contati anche da un programma a parte. Guasto, caricatore fermo a 64: visto |
| 2 | posti della coda usati dai programmi veri | al più **72** (Rocket a 64 core), 13 (lr10), 6 (PicoRV32): sotto la soglia di 200 scritta nell'incarico, quindi la coda è da **256**. Dettagli qui sotto |
| 3 | 256 valori passano, 257 no | sì, nel caricatore e nel circuito (`places.py`). Guasto, caricatore lasciato a 512: visto |
| 4 | cassetta letta e scritta sullo stesso posto nello stesso ciclo | vale il dato vecchio: 7.947 volte su 200.000 cicli, sulla rete che esce da Yosys, più 22.215 con l'host. Guasto, vale il nuovo: visto |
| 5 | tutti i guasti del core e della CL | core: **179 trovati su 179** (`results/faults_core.txt`). CL: 207 cambi, **tutti con l'esito giusto**: 203 guasti visti, e 4 che non cambiano niente e infatti passano (`run_faults.py`, 8 parti su GitHub, corsa 51738864761, `results/faults_cl.txt`). Errori messi nei file veri della copia: 11 casi su 11, ognuno visto dalle prove scelte per lui (`results/faults_real_files.txt`; gli ultimi 3 sono stati lanciati sui file veri, dopo l'innesto); senza errori passano tutte (18 su 18). Nel core i primi 167 li ha trovati GitHub; poi i quattro processi di `guasti4.py` sono rimasti fermi insieme per due ore, fino al tempo massimo. Quei quattro e gli altri 8, rifatti qui uno per volta, sono stati trovati tutti in meno di 200 secondi l'uno: si era fermato il programma di prova, non il circuito. Per la prossima volta c'è `core_faults.py`, che lancia ogni guasto in un processo nuovo con un tempo massimo |
| 6 | spazio, in due modi, e percorso più lungo | spazio: qui sopra, i due modi concordano. Percorsi: limite dell'incarico: al più 1,02 volte quello di oggi. Il core nuovo da solo è a **0,92-0,94**, cioè più corto. Nella CL è a **1,00**: è la migliore di 4 copie uguali fatte con un numero di versione diverso, e 2 su 4 stanno nel limite (con il circuito di oggi 3 su 4), perché Yosys sceglie ogni volta in modo un po' diverso. **Un limite mio è cambiato dopo un esito rosso:** quello sui soli percorsi della cassetta era misurato sul core da solo, e nella CL dava 1,40-1,59, perché lì c'è anche l'indirizzo che arriva dall'host. Adesso la CL ha il suo, preso dalla misura: serve a vedere se peggiora in futuro, non dice che va bene. Che va bene lo dice il confronto con il percorso più lungo: 2,1-4,0 ns, al più il 58 %; con la cassetta in Block RAM erano 1,9-2,5. Guasti, una moltiplicazione dopo la cassetta e dopo la coda: visti |
| 7 | comandi AWS: forma chiesta, contata e controllata | `lancia.sh` vuole `FNX_CODA` e `FNX_CASSETTA`, senza valori di riserva, e conta Block RAM e LUT secondo la forma. I rapporti contano la forma nel circuito costruito: se è diversa da quella chiesta è un errore, e `regola.py` non decide niente. 36 guasti nei rapporti e 15 nella cartella per Vivado, visti tutti |
| 8 | memoria di Vivado | i rapporti scrivono il picco che Vivado dichiara e la memoria rimasta libera. Se il sistema lo ferma perché è finita, la corsa finisce `memoria_finita`, diverso da "tempo finito" e da "non ci sta" |
| 9 | le prove 1, 3, 5, 7 con l'orologio dentro | la copia ha già l'orologio dentro, e i file dell'innesto sono quelli della copia, byte per byte. Dopo l'innesto, sui file veri: 17 prove brevi su 17 (ci sono dentro 3 e 7), 128 programmi della prova 1 con 0 differenze e 1 rifiutato (vuole 316 posti), 10 cambi della prova 5, tutti con l'esito giusto (`results/after_the_graft.txt`). Le corse intere sono quelle della copia |
| 10 | comandi della prossima sintesi | **sospesi dal coordinatore** il 25/12: la taglia e il clock possono cambiare. `lancia.sh` è pronto, ma non è stata lanciata nessuna sintesi |
| 11 | gstack e revisore esterno | tabella in fondo |

## Le tre condizioni del coordinatore, provate sulla copia
Provate sul commit 5bbe2b14 di `claude/agenti`, che ha già dentro l'orologio e il primo innesto delle memorie da file. Le stesse prove erano già passate stamattina sul commit prima (73e28dc2). Fra 5bbe2b14 e il commit su cui è fatto l'innesto (2041ae2c) non cambia nessuno dei file che tocchiamo.

1. **Il secondo innesto delle memorie da file entra dopo il nostro senza niente da riportare a mano.** Le loro modifiche 4, 5 e 6 (`lab/rtl-fpga/memory-images/ported/`) si applicano pulite prima o dopo le nostre, e i file che escono sono identici. In comune ci sono solo `carica4.py` e `prove4.py`, in righe diverse. Chi innesta per secondo rifà le impronte con `make_rtl.py` e con `lane-compiler/sources.py write`, dopo le prove. Con tutte e due dentro: le 14 prove brevi passano, 305 casi del core hanno 0 errori, e 128 programmi sono uguali al core di K1 a ogni ciclo (`results/with_file_memories.txt`; girate sulla base 73e28dc2 con le modifiche da 1 a 6: i file del core, del caricatore e delle prove sono identici a quelli di adesso, confrontati).
2. **Il programma che comanda le FPGA funziona con il circuito nuovo.** `host-v4`, senza cambiarne una riga: `loader.py` intero dà gli stessi conti con e senza le nostre modifiche; 24 sequenze di `cl.py` sul circuito intero e 30 di `runs.py` passano, sia con la coda da 512 sia con quella da 256. Con la versione nuova di `host-v4` (86f41502) sono passate altre 12 e 30 sequenze per ogni coda, e `map.py`, che prova sul circuito ogni numero della mappa dei registri (`results/host_program.txt`). `runs.py` usa il modello del core, non il circuito: prova il caricatore. Le prove lunghe di `host-v4` non sono state rifatte.
3. **`regola.py` dà le stesse frasi sulla sintesi del 24/12.** Il file vero di quella corsa non è nel repository né fra i file del progetto (cercato). Allora le due versioni hanno letto 12 corse scritte con i clock veri del 24/12 e le 8.820 delle prove nel formato di quel giorno: **0 frasi diverse** (`same_rule.py`, `results/same_rule.txt`). Una corsa nel formato di oggi è letta con parole diverse, ed è voluto: se il circuito costruito non è quello chiesto, adesso dice anche che i suoi clock sono di un altro circuito.

## Che cosa cambia per gli altri lavori
- **I 190-198 MHz per il 5,5× non valgono più.** Il paragrafo 1 di `CONTROLLO-25-12-k1-sintesi.md` li dava quando Verilator su lr10 era stimato a 9,27 kHz; misurato oggi fa 19,96 kHz (`docs/rtl-fpga/verilator-lr10/RISULTATI-MISURA.md`), quindi il 5,5× sale a 109,8 kHz. La taglia e il clock da chiedere possono cambiare: per questo i comandi della prossima sintesi non sono stati preparati. Lo spazio, le prove e la forma nuova del core non dipendono da quel numero.
- **Compilatore:** una sua prova (`masks` in `test_batches.py`) si fermava dopo l'innesto, perché costruisce il caricatore a mano senza il conto dei posti. Aggiunta una riga, con il sì del coordinatore: dà gli stessi conti di prima, e tre errori messi apposta (due nelle maschere, uno nel caricatore) si vedono ancora. La stessa prova nella copia vecchia (`compilatore-v4/unfinished/part2`, che `PASSAGGIO.md` dice di non usare) adesso si ferma: non è stata toccata.
- **Circuito piccolo per una FPGA (`lab/rtl-fpga/small-cl`): tre suoi controlli restano rossi, e non va lanciata nessuna sua sintesi prima di aggiornarlo.** È il lavoro di un altro account e non è stato toccato. Copia i nostri comandi AWS e vuole che il circuito dica `XF = 512`, che adesso sta nel file delle misure. Quindi `aws/make_commands.py --check` dice `DIFFERENT` per `lancia.sh` e `sulla_macchina.sh`, `shape.py` dice che `XF` non è un parametro del circuito, e `prova_design.py --taglia "4 3 32768 fff"` si ferma. Una sintesi lanciata con i suoi comandi di adesso finirebbe senza una decisione, perché ai nostri rapporti manca la forma chiesta. Il circuito con quella forma è uguale a prima. Si rimette a posto con `git apply lab/rtl-fpga/fewer-bram/for-small-cl/small-cl.patch`: riscrive i due comandi con il suo stesso programma, e aggiunge la forma di oggi (coda da 512, cassetta in Block RAM). Il terzo controllo si lancia con la forma in fondo: `--taglia "4 3 32768 fff 512 bram"`. Provata in una copia: i due controlli tornano verdi e le sue 29 prove dei comandi passano (`results/other_folders.txt`).
- **Corsia:** l'impronta di `carica4.py` in `lane-compiler/sources.txt` è stata riscritta dopo aver rifatto le sue prove (47 su 47, e `prove_v5.py` intero).
- **Il compilatore crede ancora che la coda abbia 512 posti** (`check_batches.py`, `QUEUE = 512`). Un programma che ne vuole da 257 a 512 si compila, e su un circuito da 256 è rifiutato al caricamento, con il messaggio giusto. I programmi di oggi ne usano al più 72.
- Gli altri lavori che usano gli stessi file (orologio, scambio, porta delle FPGA, registrazioni) sono stati provati con le loro prove brevi: passano (`results/other_folders.txt`).

## Quanti posti usa davvero la coda
Contati da due programmi che non hanno niente in comune: il controllo del compilatore, che somma arrivi e partenze, e uno scritto qui, che rifà ogni ciclo. Danno lo stesso numero su ogni FPGA. I giri del chip sono messi uno subito dopo l'altro, che è il caso peggiore.

| Programma | Invii alla fine del giro (come oggi) | Invii presto (`--exchange`) |
| --- | --- | --- |
| Rocket a 64 core, 8 FPGA da 12 × 8 | **72** | 48 |
| lr10, 8 FPGA da 18 × 18 | 12 | 13 |
| PicoRV32, 2 e 8 FPGA da 4 × 4 | 6 | 6 |

Le divisioni sono state fatte con il compilatore del commit 33cb4d88 e i lotti contati con quello di oggi (73e28dc2): i numeri non cambiano. Guasto, la raccolta che prende un core per volta nel secondo conto: i due numeri diventano diversi, visto. In prove del compilatore Rocket era arrivato a 85 e 100 (RIPORTATO).

**Un caso che non entra, e nessuna coda basta.** Rocket diviso fra le FPGA in un modo più rozzo, senza i contatori impacchettati, concentra 2.722 invii su una FPGA sola. Con gli invii alla fine la raccolta avrebbe 5.401 passi da fare in un giro di 3.637 cicli: non sta mai al passo, e la coda cresce a ogni giro (`queue_places_rocket64_refused.txt`). Una coda da 512 non lo salva. Con gli invii presto la coda è di 88 posti, ma il programma passa altri limiti del v4 (1.094 righe in uscita, il massimo è 1.024). Quello che lo risolve è impacchettare i contatori: gli invii di quella FPGA scendono a 802 e la sua coda a 60 posti, ed è il Rocket della tabella (i 72 sono di un'altra FPGA).

Il Rocket piccolo della fase 1, che il piano nominava, non è stato rifatto: Maven ha rifiutato lo scaricamento dei suoi pezzi (errore 429, troppe richieste). Quello a 64 core è più grande e usa la coda molto di più.

## Revisioni
| Giro | Che cosa | Chi | Critici | Alti | Medi | Bassi | Esito |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | piano | gstack `plan-eng-review` ([01](gstack/01-plan-eng-review.md)) | 0 | 1 | 3 | 0 | da correggere, corretto |
| 1 | piano | revisore esterno ([01b](gstack/01b-revisore-esterno.md)) | 0 | 0 | 3 | 3 | pulito, corretti |
| 2 | piano | revisore esterno nuovo ([02](gstack/02-revisore-esterno.md)) | 0 | 0 | 1 | 3 | pulito, corretti |
| 1 | circuito e comandi | gstack `review` completo ([03](gstack/03-review-circuito-comandi.md)) | 0 | 0 | 0 | 1 | pulito, corretto |
| 1 | circuito e comandi | revisore esterno nuovo ([03b](gstack/03b-revisore-esterno.md)) | 0 | 0 | 0 | 3 | pulito, corretti |
| 2 | correzioni e risultati | gstack `review` completo ([04](gstack/04-review-giro2.md)) | 0 | 1 | 1 | 2 | da correggere, corretti |
| 2 | correzioni e risultati | revisore esterno nuovo ([04b](gstack/04b-revisore-esterno.md)) | 0 | 1 | 1 | 1 | da correggere, corretti: l'alto e il medio sono gli stessi trovati da gstack |
| 3 | correzioni del giro 2 | gstack `review` completo ([05](gstack/05-review-giro3.md)) | 0 | 0 | 1 | 2 | **pulito**, corretti |
| 3 | correzioni del giro 2 | revisore esterno nuovo ([05b](gstack/05b-revisore-esterno.md)) | 0 | 0 | 0 | 2 | **pulito**, corretti |
| 4 | innesto sulla base 5bbe2b14, tre condizioni | gstack `review` completo ([06](gstack/06-review-giro4.md)) | 0 | 1 | 1 | 2 | da correggere, corretti |
| 4 | innesto sulla base 5bbe2b14, tre condizioni | revisore esterno nuovo ([06b](gstack/06b-revisore-esterno.md)) | 0 | 0 | 1 | 4 | pulito, corretti |
| 5 | correzioni del giro 4 | gstack `review` completo ([07](gstack/07-review-giro5.md)) | 0 | 1 | 0 | 2 | da correggere, corretti |
| 5 | correzioni del giro 4 | revisore esterno nuovo ([07b](gstack/07b-revisore-esterno.md)) | 0 | 0 | 0 | 2 | **pulito**, corretti |
| 6 | correzioni del giro 5, patch per il circuito piccolo | gstack `review` completo ([08](gstack/08-review-giro6.md)) | 0 | 0 | 1 | 1 | **pulito**, corretti |
| 6 | correzioni del giro 5, patch per il circuito piccolo | revisore esterno nuovo ([08b](gstack/08b-revisore-esterno.md)) | 0 | 0 | 1 | 1 | **pulito**, corretti |
| 7 | innesto sui file veri e risultati | ultima lettura, revisore esterno nuovo | 0 | 0 | 0 | 2 | **pulito**, corretti: un commit superato e una tabella spezzata |

**Che cosa è cambiato nel metodo dopo il giro 4.** L'alto era una prova di un'altra cartella, che nessuna delle nostre prove lancia. Ho cercato tutte le cartelle che usano i file cambiati e ho lanciato le loro prove brevi; quelle dei due compilatori adesso sono in `short_tests.sh`, che ne lancia 17.

**Che cosa è cambiato nel metodo dopo il giro 2.** L'alto era una prova rimasta con i numeri vecchi: avevo rifatto le prove, poi cambiato un numero, e di quel gruppo avevo rilanciato solo una parte. Adesso `short_tests.sh` lancia tutte le prove brevi insieme, e si usa dopo ogni cambio e dopo ogni `git pull`.
