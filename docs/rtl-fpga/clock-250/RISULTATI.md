# Core a 5 stadi, verso 250 MHz: risultati (26/12/2026)

Incarico: lavoro 1, parti A e B, di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12.md`. Costo del lavoro: 0 €. La sintesi del 28/12 si è fermata dopo 39 minuti, prima del piazzamento: il clock ancora non lo sappiamo, lo spazio sì (`GUASTO-28-12.md`).

**In breve.** I comandi della sintesi ora chiedono il numero di stadi e lo controllano nel circuito finito. I quattro pezzi lenti fuori dal core sono stati accorciati e sono **nel circuito**, insieme alla corsia. Anche il core è diviso nel file vero: restano 5 stadi, i risultati sono gli stessi ciclo per ciclo, e il suo percorso più lungo scende da 5,42 a 4,08 ns (STIMATO, filo da 0,3 ns). La corsia ora si accende dai comandi, con `FNX_CORSIA`, e il rapporto la conta nel circuito finito: le forme da 324 core e da 306 con la corsia passano il controllo prima di pagare. **Non è una promessa di 250 MHz:** il pezzo più lento adesso è `lv` in `fnx4_passo.sv`, restano i fili fra macchina e core, e il clock vero lo dirà solo la sintesi.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** le prove dei punti 1 e 2. La tabella del punto 6 dice, riga per riga, quale corsa su GitHub la sostiene e che cosa è stato corretto dopo: nessuna delle prime tre corse è passata tutta al primo colpo.
- **STIMATO con Yosys:** i nanosecondi e lo spazio del punto 3. Dicono quale percorso è più lungo e di quanto cambia, non il clock.
- **LETTO:** la sintesi vera del 24/12 (64 core, 14 stadi): `lab/rtl-fpga/clock-250/results/synthesis-24-12.txt`.
- **NON verificabile gratis:** il clock vero. Serve una sintesi con Vivado, che si paga.
- **NON verificato:** come Vivado chiama i registri degli stadi in tutti i casi. Se il conto non torna, il rapporto lo scrive come errore, non lo nasconde.
- **Sul ramo comune:** la parte A, insieme alla modifica dei comandi di `small-cl` (sì di Mirco, 26/12/2026). Il resto (parte B, core diviso, corsia dai comandi, liste nuove) è sul ramo `claude/project-thread-2mzare`: che cosa manca per unirlo è in `RIPRENDERE.md`.

## 1. Parte A: 5 stadi nei comandi
| Che cosa | Esito |
| --- | --- |
| `FNX_STADI` nei comandi di lancio | obbligatorio: senza, non parte niente. Da 3 a 14: non sceglie 5 da solo |
| Rapporto della sintesi | conta gli stadi di ogni core e li confronta con quelli chiesti; se sono diversi è un errore |
| Prove finte dei comandi e del rapporto | tutte passate; 50 guasti su 50 trovati nel rapporto, 19 su 19 nel circuito, compresi quelli della corsia |
| Core a 5 stadi, prova intera | 2.022 casi, 0 errori; 515 non sono partiti, perché il programma a caso non sta nel calendario di quella macchina (con gli stadi di oggi sono 509) |
| Core a 5 stadi, guasti | 179 su 179 trovati, con i file di oggi (corse 1 e 5), con quelli nuovi della parte B (corsa 2) e con il circuito di adesso (corsa 11); altri due aggiunti il 27/12, trovati, con gli stadi di oggi e con 5 |
| Circuito a 5 stadi, con lo scambio | tutte passate, guasti compresi (corse 1, 2, 4, 5 e 6); 34 circuiti a caso su cui il compilatore rinuncia (oggi 29) |
| Circuito a 5 stadi, con due clock | tutte passate, con i core a 200 MHz; 260 guasti su 260 trovati, con i file di oggi e con quelli nuovi (altri 7 non cambiano niente, e infatti non si vedono) |
| Forma da 324 core (18 × 18) e da 306 (18 × 17) | i comandi li stampa `python3 clock-250/forms.py`: **pronte** tutte e due, 324 senza corsia e 306 con la corsia. Dal 26/12 sera il programma dell'host carica anche i programmi con la corsia (`../host-lane/RISULTATI.md`); le sue prove rifatte sul circuito di questo lavoro: la mappa dei registri (`map.py`), 40 sequenze sulla CL intera senza corsia (`cl.py`) e 200 con la corsia (`cl_lane.py`), 0 differenze |
| Spazio (STIMATO) | con le memorie di lr10, cassetta nelle LUT e coda da 256. 324 core: Block RAM 85,0%, LUT 78,8%, URAM 60,8%. 306 core con la corsia: 80,7%, 82,4%, 58,2%. Il circuito nuovo usa circa 150 LUT in meno per core di quello di prima (83,4% → 78,8% con 324 core). I comandi di sintesi ne contavano fino al 7% in più: ora il conto è entro il 2% di quello di Yosys (`cl-v4-merge/results/`), quindi vicino al 100% dice poco. Le due forme sono lontane da lì |
| `small-cl` (il circuito piccolo, a 14 stadi) | la modifica è applicata: anche i suoi comandi chiedono gli stadi e li contano nel circuito finito. Le sue 34 prove passano, sulla versione del 26/12 delle 13:57 UTC |

Le prove a 5 stadi girano in una copia fatta da `clock-250/stages_copy.py`: lì un core con più di 6 stadi non si costruisce, quindi una prova rimasta a 14 si ferma invece di passare. Fanno eccezione i circuiti vecchi tenuti fermi per confronto (`frozen/`).

`prova_design.py --taglia` ora vuole otto valori invece di sei, con gli stadi e la corsia: corretti anche `fewer-bram/short_tests.sh` e i due comandi scritti in `docs/rtl-fpga/small-cl/`.

## 2. Parte B: i quattro pezzi, ora nel circuito
| Pezzo | Uguale a oggi | Guasti trovati |
| --- | --- | --- |
| Nodo della rete | sì, tutti i 2.048 numeri di core su 9 griglie | 7 su 7 |
| Raccolta | sì, 7 forme da 1 a 324 core, con programmi fino a 64 lotti e lotti fino a 120 righe | 42 su 42 |
| Consegna | sì, stesse forme, con programmi fino a 64 lotti, lotti fino a 200 righe e 2.200 passi, compreso l'ordine dei crediti | 33 su 33 |
| Porta dell'host | sì, 60 semi | 26 su 26 |
| Macchina intera, 36 core in 3 gruppi | 50 casi, 0 differenze | 4 su 4 |

**Dove il nuovo è diverso, apposta:**
- le righe verso l'altra FPGA escono 2 cicli dopo, i crediti 1 o 2 cicli dopo. Chi riceve aspetta comunque, quindi il risultato non cambia;
- con un reset di 1-4 cicli il vecchio può sbagliare, il nuovo no;
- con un programma che non manda niente all'host il vecchio può sbagliare, il nuovo no.

L'innesto è un programma, `clock-250/graft.py`: mette i file nuovi al loro posto e riscrive i guasti che cercavano le righe vecchie. Nessun guasto è stato tolto. Se un file è cambiato rispetto a quello su cui è stato preparato, si ferma e non scrive niente (se si ferma dopo aver scritto, rimette tutto com'era: 10 casi provati apposta con `tests/graft_stops.py`). È stato provato in due copie, a 5 stadi e con gli stadi di oggi (corsa 2: 30 gruppi di prove su 32 al primo colpo; negli altri due c'erano 4 guasti che non si vedevano più, riscritti e ora trovati). Nessun errore dei circuiti nuovi.
Anche le prove corte dello scambio registrato (`f2-exchange-prep`, gruppo `replay`) passano con i file nuovi.

## 3. Quanto si accorcia
Percorso più lungo, in ns, con un filo da 0,2 / 0,3 / 0,4 ns per salto (STIMATO). Il core a 5 stadi prima della divisione, nello stesso modo, è a 4,72 / 5,42 / 6,12. Il traguardo era stare entro l'85% del core con tutti e tre i fili.

| Pezzo | Oggi | Nuovo | Del core |
| --- | --- | --- | --- |
| Nodo, 18 colonne | 5,01 / 6,71 / 8,41 | 1,53 / 2,03 / 2,53 | 41% al più |
| Raccolta, 64 core | 3,87 / 4,87 / 5,87 | 2,47 / 2,97 / 3,55 | 58% al più |
| Raccolta, 324 core | 3,97 / 4,97 / 5,97 | 2,47 / 2,97 / 3,55 | 58% al più |
| Consegna, 64 core | 3,89 / 5,19 / 6,49 | 3,11 / 3,99 / 4,99 | 82% al più |
| Consegna, 128 core | 4,27 / 5,37 / 6,49 | 3,11 / 3,99 / 4,99 | 82% al più |
| Porta dell'host | 3,33 / 4,43 / 5,53 | 2,13 / 2,83 / 3,53 | 58% al più |

La riga della porta dell'host è misurata con tutti e quattro i pezzi nuovi. Con la sola porta nuova è 2,43 / 3,23 / 4,03, il 66%.

- **Il nodo di prima, con 18 colonne, era più lento del core.** Quello nuovo è nel circuito.
- **Fili:** oggi un registro di raccolta e consegna arriva a tutti i core (324 su 324, nella raccolta). Nei file nuovi arriva al più a 16. I registri copiati hanno `keep`, che durante la sintesi impedisce di unirli ma non vale più nei passi dopo ([UG901](https://docs.amd.com/r/2024.2-English/ug901-vivado-synthesis/KEEP)); il passo che potrebbe riunirli lì (`opt_design -merge_equivalent_drivers`) non è fra quelli che partono da soli ([UG904](https://docs.amd.com/r/2024.2-English/ug904-vivado-implementation/Available-Logic-Optimizations)). Dopo la sintesi vera conviene comunque contare le copie `g_gruppo`. È la cosa che conta di più per il percorso lento della consegna del 24/12 (232,9 MHz), che era quasi tutto filo.
- **Spazio a 324 core:** circa 36.000 LUT in meno: il 2,8% del chip intero (1.303.680), o il 3,5% della parte usabile (1.034.432), che è la base delle percentuali del punto 1. Il nodo ne toglie 104 per core (33.700), la raccolta 3.800; la consegna ne aggiunge circa 500 (calcolati da 64 e 128 core), la porta dell'host meno di 1.000.
- La consegna a 324 core non si può misurare: Yosys finisce la memoria. A 64 e 128 core i ns sono gli stessi.

**Attenzione quando si leggono questi numeri.** Nel circuito intero Yosys accorcia solo il percorso più lungo, quello del core, e lascia allungare gli altri: lì gli stessi pezzi sembrano più lenti che da soli. Oggi e nuovo si confrontano solo se misurati nello stesso modo, come qui sopra.

## 4. Core diviso e corsia dai comandi
Il piano è `PIANO-2.md`, approvato da gstack e da un revisore esterno il 26/12.

| Percorso del core nella sintesi del 24/12 (LETTO) | MHz | Adesso |
| --- | --- | --- |
| lettura dei registri e calcolo, nello stesso ciclo | 229,9 | diviso |
| lettura dei registri e indirizzo della memoria, nello stesso ciclo | 230,0 | diviso |
| uscita della memoria e scelta del valore, nello stesso ciclo | 235,4 | diviso |
| nodo della rete, scrittura nei registri del core | 242,2 | **resta** |

A 5 stadi, dopo la scelta del valore c'erano due cicli che aspettavano e basta (a 14 erano undici): ora lavorano. Un ciclo solo per leggere i registri, uno per il calcolo, uno solo per la memoria, poi la scelta. **Il numero di stadi resta 5 e il compilatore non cambia.** Con 3 e 4 stadi il circuito è quello di prima: le due reti di Yosys sono uguali, cella per cella (`tests/same_core.py`).

| Che cosa | Esito |
| --- | --- |
| Core nuovo accanto a quello di prima, a ogni ciclo (`tests/core_beside.py`): 5, 6, 7 e 14 stadi; a 5 e a 7 anche senza memoria e senza corsia | uguale: 844 milioni di cicli di programmi a caso, 320 semi, 0 differenze (corse 11 e 13). 11 guasti su 11 visti |
| Core nuovo accanto ai tre core congelati, e tutte le altre prove sul circuito finale | le 87 righe della lista intera, una macchina ciascuna, sono passate (corse 11, 12 e 13), con gli stadi di oggi e con 5, con la corsia e i pezzi della parte B insieme; dopo di loro il circuito non è più cambiato. Le 32 lunghe, sullo scambio registrato: tutti i bit e tutti i 307 guasti hanno il loro esito (corse 12, 14, 15 e 17, più 10 guasti provati qui). Con la registrazione ripetuta su una FPGA, 109 guasti su 307 non si vedono (prima 106 su 305) e 7.121 bit su 21.525 (prima 6.693 su 20.191): `../f2-exchange-prep/RISULTATI.md`, punto 7 |
| Percorso più lungo, STIMATO, filo da 0,2 / 0,3 / 0,4 ns: core da solo | da 4,72 / 5,42 / 6,12 a **3,48 / 4,08 / 4,68**, con e senza corsia (limite scritto prima: 3,80 / 4,50 / 5,20) |
| Corsia da sola, e corsia dentro la macchina | 3,78 / 4,48 / 5,18 e 4,08 / 4,88 / 5,68 |
| Circuito intero da 4 core | 4,53 / 5,73 / 6,93: è `lv` in `fnx4_passo.sv`, poi la consegna |
| Un core, STIMATO | 1.347 LUT e 579 registri; prima 1.356 e 424 |

- **`FNX_CORSIA`** è obbligatoria, 0 o 1. Con 1 servono almeno 5 stadi e al più 2.047 core. Viene scritta nel circuito, riletta, contata nel circuito finito (8 URAM e i suoi registri) e confrontata con quella chiesta: diversa è un errore, anche nell'ultimo controllo prima dell'immagine FPGA di `small-cl`, che chiede 0.
- **Resta da accorciare:** `lv`, il percorso del nodo qui sopra, e i fili fra la macchina e i core, fra 234,5 e 242,5 MHz: porta dell'host, reset, inizio del Vcycle. Il reset è un registro solo (`m_rst`) che arriva direttamente, come già prima, agli ultimi registri di raccolta e consegna, due per core: 648 con 324 core.
- **Riserve:** un sesto stadio, oppure un registro in più fra consegna e core (`DT` = 3). Tutti e due cambiano la compilazione.

## 5. Per chi tocca il core dopo di noi
- **Che cosa rilanciare:** tutte le righe di `clock-250/github/after-graft.txt`, messe in `github/run.txt`: a ogni push che cambia quel file parte una macchina per riga, ma solo dal ramo scritto in `.github/workflows/clock-250.yml` (`branches`): chi lavora su un altro ramo ci mette il suo. Le ultime 32 sono lunghe. Le 12 di `stuck.py` finiscono sempre in errore se il circuito è cambiato, perché la lista è quella di prima: con `stuck.py --merge`, i file con quello che hanno scritto e `--write` si rifà `not_seen.txt`. Una parte dura da 2 ore a più di 5, secondo la macchina: se arriva al limite di 340 minuti si rifà in due metà (0/12 è 0/24 e 12/24). Le 20 di `circuit_faults.py` leggono solo `not_shown.txt`, che è scritto a mano: possono partire subito. `stuck.py --check`, 2 minuti, prova il programma stesso.
- `SPLIT = L >= 5`. Nel ciclo t+1 si leggono solo i registri (`rd0..rd3`), che entrano in `v0..v3`; in t+2 lavorano calcolo e indirizzo della memoria, dai registri `s2_*` e `v0..v3`; la catena `st_*` comincia dalla casella `F` = 3 e la parola della memoria entra alla `M` = 4. **Fra `rd` e `v` c'è posto per altra logica**, ed è lì che può stare un passo su una sorgente.
- La memoria si legge un ciclo dopo, alla fine di t+2. Va bene perché `ISA-v4` §2 vieta di leggere una parola con una scrittura in volo.
- Le liste dei guasti cercano righe di testo: `tests/fault_texts.py` dice subito quali non si trovano più. Dopo ogni modifica dei file del circuito va rifatta la lista delle impronte, `cl-v4-exchange/make_rtl.py`, altrimenti le sue prove si fermano prima di cominciare.
- `rapporti.tcl` mette ogni registro in una classe per nome: un registro nuovo va aggiunto, e `prova_rapporti.py` si ferma se manca.

## 6. Da dove viene ogni riga
Gli esiti di ogni prova su GitHub sono in `lab/rtl-fpga/clock-250/results/github-runs.txt`. Le prove dei banchi sono nella stessa cartella. **Nessun errore era del circuito:** erano prove che a 5 stadi, o con i file nuovi, andavano adattate.

| Corsa | Che cosa | Al primo colpo | Che cosa mancava, e dove è passato |
| --- | --- | --- | --- |
| 1 (51923476535) | parte A, circuito di oggi | 18 su 26 | 2 guasti del core e 4 dello scambio non visti: corsa 5. In una prova il core vecchio messo accanto a quello nuovo era rimasto a 14 stadi: rifatta qui, e nella corsa 2. Yosys non trovato sulla macchina: rifatta qui, e a 5 stadi nella corsa 3 |
| 2 (51936082563) | innesto, a 5 stadi e agli stadi di oggi | 30 su 32 | 4 guasti non visti: corsa 3 |
| 3 (51949730532) | due clock con i guasti, pezzi nuovi | 21 su 25 | un conteggio dei programmi e un seme erano quelli di oggi: corsa 4 |
| 4 (51953975524) | le prove corrette, consegna con programmi grandi, guasti della fase 3 sul nodo nuovo | 10 su 12 | un programma su 2.045 vedeva una differenza fra il core di oggi e quello vecchio, a 5 stadi, con e senza i file nuovi. Era un falso allarme: confrontava il segnale "coda piena" all'accensione, prima del primo avvio, quando i contatori sono a caso. Ora si guarda dal primo avvio: quel programma passa, e il gruppo intero è rifatto nella corsa 6 |
| 5 (51956302931) | i pezzi della corsa 1 con guasti non visti | 6 su 6 | niente |
| 6 (51961702731) | il gruppo corretto dopo la corsa 4 | 2 su 2 | niente |
| 7 (51964736440) | la proposta per il core, prima versione | 3 su 7 | un gruppo vuole una macchina a 6 stadi, e quella versione accettava solo 5: allargata. Un guasto messo apposta cercava l'incontro fra lettura e scrittura della memoria nel ciclo di oggi: spostato, qui passa. Corsa 9 |
| 9 (51966940161) | la proposta per il core, versione di adesso (la 8 l'ho fermata prima che partisse) | 8 su 8 | niente |
| 10 (51977728014) | il circuito con la parte B, il core di prima | 16 finite, 16 passate | le altre 63 le ho fermate: il core diviso entrava nel file vero e andavano rifatte tutte |
| 11 (51986081111) | **il circuito di adesso**, tutto insieme | 58 su 84 | 21 righe si fermavano subito, perché la lista delle impronte dei file non era stata rifatta; 4 guasti sugli indirizzi fuori dalla memoria non si vedevano più, e ora hanno una prova apposta; il conto delle LUT dei comandi era quello di prima. Corsa 12, e corsa 13 per il conto |
| 12 (52000612727) | le righe della 11 da rifare, e le 12 parti di `stuck.py` | 30 su 31 righe corte | `space.py`: il percorso dell'host verso la cassetta è 3,23 ns, con un limite di 2,83 preso dal circuito di prima. In quel punto il Verilog è identico e il percorso è al 60% del più lento: limite aggiornato, passa nella corsa 13. `stuck.py`: 11 parti dicono che la lista è cambiata, come devono; una ha superato il limite di tempo, rifatta nella 14 |
| 13 (52038421926) | spazio, percorsi, core accanto a quello di prima con 7 stadi | 3 su 3 | niente |
| 14 (52051189252) | la parte 0/12 di `stuck.py`, in due metà | finite tutte e due | la lista è un'altra, come deve: unita alle altre 11 parti e scritta in `not_seen.txt`, 7.121 bit su 21.525. I registri del core diviso quelle ripetizioni li provano poco, perché quasi tutte girano a 4 stadi: li provano le prove del core |
| 15 (52065210872) | `circuit_faults.py`, 305 guasti nel circuito vero | 15 parti su 18 lette | 30 guasti non letti in tempo: corse 16 e 17. 3 guasti non come dice la lista: un credito perso, che ora vuole una coincidenza rara, dichiarato con il motivo; e due che cadevano in un ramo del codice che il circuito vero non usa. Aggiunti gli stessi due nel ramo giusto: li vedono le prove del core e la ripetizione, provato qui |
| 16 (52280163699) | parti 18 e 19 di `circuit_faults.py` | 2 su 2 | gli esiti sono gli stessi delle altre prove; dovevano essere quelle che mancavano alla 15, ma la lista aveva ormai due guasti in più e le parti si erano spostate: 8 dei guasti mancanti ci sono, e li ho provati anche qui, per nome: 8 su 8 visti. Gli altri 22 no. L'hanno trovato i revisori. Corsa 17 |
| 17 (52287856116) | quei 22 guasti, per nome | 8 su 8 | niente: 12 visti e 10 no, tutti come dice la lista |

Il 28/12 GitHub non aveva più nessuna delle corse da 1 a 15 (non so perché): restano le righe salvate in `github-runs.txt`.

## 7. Revisioni
14 giri con revisori esterni, sempre nuovi; la skill gstack nei giri 1, 2, 7, 9, 11, 12 e 13 (dal 7 in poi su tutto quello che era cambiato). **Ultimo esito: pulito, 0 critici, 0 alti.** Nei quattro circuiti nuovi e nel core diviso nessun giro ha trovato un errore. I rilievi, giro per giro, sono in `gstack/03-revisioni.md`; quelli sul piano in `gstack/02-revisore-esterno.md`.
