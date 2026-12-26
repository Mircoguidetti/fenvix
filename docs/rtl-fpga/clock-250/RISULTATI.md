# Core a 5 stadi, verso 250 MHz: risultati (26/12/2026)

Incarico: lavoro 1, parti A e B, di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12.md`. Costo: 0 €. Nessuna sintesi è partita.

**In breve.** I comandi della sintesi ora chiedono il numero di stadi e lo controllano nel circuito finito. Il core e il circuito a 5 stadi passano le prove. I quattro pezzi lenti fuori dal core sono stati accorciati, fanno quello che fanno quelli di oggi (le tre differenze volute sono al punto 2), e sono pronti da innestare dopo la corsia. **Questo lavoro da solo non porta a 250 MHz:** nella sintesi vera del 24/12 il core si fermava a 229,9 MHz, e il core è della corsia. La proposta del punto 5 divide i suoi tre percorsi più lenti restando a 5 stadi: in una copia funziona. Per 250 MHz vanno accorciati anche i fili fra macchina e core, e il clock vero lo dirà solo la sintesi.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** le prove dei punti 1 e 2. La tabella del punto 6 dice, riga per riga, quale corsa su GitHub la sostiene e che cosa è stato corretto dopo: nessuna delle prime tre corse è passata tutta al primo colpo.
- **STIMATO con Yosys:** i nanosecondi e lo spazio del punto 3. Dicono quale percorso è più lungo e di quanto cambia, non il clock.
- **LETTO:** la sintesi vera del 24/12 (64 core, 14 stadi): `lab/rtl-fpga/clock-250/results/synthesis-24-12.txt`.
- **NON verificabile gratis:** il clock vero. Serve una sintesi con Vivado, che si paga.
- **NON verificato:** come Vivado chiama i registri degli stadi in tutti i casi. Se il conto non torna, il rapporto lo scrive come errore, non lo nasconde.
- **Provata solo in una copia:** la proposta per il core (punto 5). I suoi guasti messi apposta non sono stati rifatti.
- **Sul ramo comune:** la parte A, insieme alla modifica dei comandi di `small-cl` (sì di Mirco, 26/12/2026). La parte B è pronta e provata, ma **non è nel circuito**: aspetta la corsia.

## 1. Parte A: 5 stadi nei comandi
| Che cosa | Esito |
| --- | --- |
| `FNX_STADI` nei comandi di lancio | obbligatorio: senza, non parte niente. Da 3 a 14: non sceglie 5 da solo |
| Rapporto della sintesi | conta gli stadi di ogni core e li confronta con quelli chiesti; se sono diversi è un errore |
| Prove finte dei comandi e del rapporto | tutte passate; 40 guasti su 40 trovati nel rapporto, 17 controlli su 17 sul circuito |
| Core a 5 stadi, prova intera | 2.022 casi, 0 errori; 515 non sono partiti, perché il programma a caso non sta nel calendario di quella macchina (con gli stadi di oggi sono 509) |
| Core a 5 stadi, guasti | 179 su 179 trovati, con i file di oggi (corse 1 e 5) e con quelli nuovi della parte B (corsa 2) |
| Circuito a 5 stadi, con lo scambio | tutte passate, guasti compresi (corse 1, 2, 4, 5 e 6); 34 circuiti a caso su cui il compilatore rinuncia (oggi 29) |
| Circuito a 5 stadi, con due clock | tutte passate, con i core a 200 MHz; 260 guasti su 260 trovati, con i file di oggi e con quelli nuovi (altri 7 non cambiano niente, e infatti non si vedono) |
| Forma da 324 core (18 × 18) e da 306 (18 × 17) | i comandi li stampa `python3 clock-250/forms.py`, che oggi scrive **non pronte**: a tutte e due manca il nodo nuovo (punto 3), a quella da 306 anche la corsia |
| Spazio (STIMATO) | 324 core: BRAM 85,0%, LUT 83,4%, URAM 60,8%. 306 core: 80,7%, 79,0%, 57,2% |
| `small-cl` (il circuito piccolo, a 14 stadi) | la modifica è applicata: anche i suoi comandi chiedono gli stadi e li contano nel circuito finito. Le sue 34 prove passano, sulla versione del 26/12 delle 13:57 UTC |

Le prove a 5 stadi girano in una copia fatta da `clock-250/stages_copy.py`: lì un core con più di 6 stadi non si costruisce, quindi una prova rimasta a 14 si ferma invece di passare. Fanno eccezione i circuiti vecchi tenuti fermi per confronto (`frozen/`).

`prova_design.py --taglia` ora vuole sette valori invece di sei: corretti anche `fewer-bram/short_tests.sh` e i due comandi scritti in `docs/rtl-fpga/small-cl/`.

## 2. Parte B: i quattro pezzi, in copia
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
Percorso più lungo, in ns, con un filo da 0,2 / 0,3 / 0,4 ns per salto (STIMATO). Il core a 5 stadi, nello stesso modo, è a 4,72 / 5,42 / 6,12. Il traguardo era stare entro l'85% del core con tutti e tre i fili.

| Pezzo | Oggi | Nuovo | Del core |
| --- | --- | --- | --- |
| Nodo, 18 colonne | 5,01 / 6,71 / 8,41 | 1,53 / 2,03 / 2,53 | 41% al più |
| Raccolta, 64 core | 3,87 / 4,87 / 5,87 | 2,47 / 2,97 / 3,55 | 58% al più |
| Raccolta, 324 core | 3,97 / 4,97 / 5,97 | 2,47 / 2,97 / 3,55 | 58% al più |
| Consegna, 64 core | 3,89 / 5,19 / 6,49 | 3,11 / 3,99 / 4,99 | 82% al più |
| Consegna, 128 core | 4,27 / 5,37 / 6,49 | 3,11 / 3,99 / 4,99 | 82% al più |
| Porta dell'host | 3,33 / 4,43 / 5,53 | 2,13 / 2,83 / 3,53 | 58% al più |

La riga della porta dell'host è misurata con tutti e quattro i pezzi nuovi. Con la sola porta nuova è 2,43 / 3,23 / 4,03, il 66%.

- **Il nodo di oggi, con 18 colonne, è più lento del core: senza quello nuovo la sintesi a 324 o 306 core non va fatta.**
- **Fili:** oggi un registro di raccolta e consegna arriva a tutti i core (324 su 324, nella raccolta). Nei file nuovi arriva al più a 16. I registri copiati hanno `keep`, che durante la sintesi impedisce di unirli ma non vale più nei passi dopo ([UG901](https://docs.amd.com/r/2024.2-English/ug901-vivado-synthesis/KEEP)); il passo che potrebbe riunirli lì (`opt_design -merge_equivalent_drivers`) non è fra quelli che partono da soli ([UG904](https://docs.amd.com/r/2024.2-English/ug904-vivado-implementation/Available-Logic-Optimizations)). Dopo la sintesi vera conviene comunque contare le copie `g_gruppo`. È la cosa che conta di più per il percorso lento della consegna del 24/12 (232,9 MHz), che era quasi tutto filo.
- **Spazio a 324 core:** circa 36.000 LUT in meno: il 2,8% del chip intero (1.303.680), o il 3,5% della parte usabile (1.034.432), che è la base delle percentuali del punto 1. Il nodo ne toglie 104 per core (33.700), la raccolta 3.800; la consegna ne aggiunge circa 500 (calcolati da 64 e 128 core), la porta dell'host meno di 1.000.
- La consegna a 324 core non si può misurare: Yosys finisce la memoria. A 64 e 128 core i ns sono gli stessi.

**Attenzione quando si leggono questi numeri.** Nel circuito intero Yosys accorcia solo il percorso più lungo, quello del core, e lascia allungare gli altri: lì gli stessi pezzi sembrano più lenti che da soli. Oggi e nuovo si confrontano solo se misurati nello stesso modo, come qui sopra.

## 4. Per fare l'innesto, dopo la corsia
1. Prendere la punta di `claude/agenti` con la corsia dentro e lanciare `python3 clock-250/make_bridge.py --check`: dice se il ponte è cambiato.
2. `python3 clock-250/graft.py CARTELLA_DEL_REPOSITORY`. Se una riga non si trova più, si ferma e dice quale. Poi `python3 clock-250/tests/fault_texts.py CARTELLA_DEL_REPOSITORY`: controlla che ogni guasto trovi ancora la sua riga.
3. Rilanciare **tutte** le prove di `clock-250/github/after-graft.txt` (94, su GitHub): corsia e pezzi nuovi insieme, agli stadi di oggi e a 5. Le ultime 32, dello scambio registrato, durano ore e vogliono prima il passo 4. Quelle di `run.txt` dopo l'innesto non valgono più, perché confrontano i file nuovi con quelli vecchi.
4. Rifare con i programmi di `f2-exchange-prep/tests` gli elenchi dei registri che le prove non muovono (`not_moved.txt`, `not_shown.txt`, `not_seen.txt`): contengono nomi di registri di raccolta e consegna, che cambiano.

Fusione di prova con il ramo della corsia: tre conflitti piccoli, già descritti al suo thread.

## 5. Proposta per il core, dopo la corsia
I percorsi del core sotto i 250 MHz nella sintesi del 24/12 (LETTO):

| Percorso | 24/12 | Con la proposta |
| --- | --- | --- |
| lettura dei registri e calcolo, nello stesso ciclo | 229,9 MHz | diviso |
| lettura dei registri e indirizzo della memoria, nello stesso ciclo | 230,0 MHz | diviso |
| uscita della memoria e scelta del valore, nello stesso ciclo | 235,4 MHz | diviso |
| nodo della rete, scrittura nei registri del core | 242,2 MHz | **resta** |

A 5 stadi, dopo la scelta del valore ci sono due cicli che aspettano e basta (a 14 sono undici). La proposta ne usa due: un ciclo solo per leggere i registri, uno per il calcolo, uno solo per la memoria, poi la scelta. **Il numero di stadi resta 5 e il compilatore non cambia.** È un programma, `clock-250/core_split.py`, che cambia una copia: il file vero del core è della corsia e non è stato toccato.

| Che cosa | Esito |
| --- | --- |
| Prova intera del core e del circuito | core: 2.025 casi, 0 errori. Circuito con lo scambio e con due clock (core a 200 MHz): tutti i gruppi lanciati passati (corsa 9, MISURATO) |
| Confronto fianco a fianco con il core di oggi, a 5, 6 e 14 stadi e a 5 senza memoria, programmi a caso (`tests/core_beside.py`) | 0 differenze in 424 milioni di cicli, con corse interrotte a metà, zona doppia dei registri e core senza memoria (`results/core_beside.txt`, MISURATO qui); 8 guasti su 8 visti. La corsa 9, senza questi tre casi: 333 milioni, 0 differenze |
| Percorso più lungo del core, STIMATO con Yosys nel circuito da 4 core, con il filo da 0,2 / 0,3 / 0,4 ns | da 5,02 / 5,82 / 6,62 a 3,78 / 4,48 / 5,18 ns |
| Percorso più lungo di tutto il circuito, stesso modo | da 5,02 / 5,82 / 6,93 a 4,57 / 5,77 / 6,97 ns. È `lv` in `fnx4_passo.sv`, che con il filo da 0,4 era già il più lungo. Anche quel file è della corsia |
| Spazio | circa 30 LUT e 155 registri in più per core (STIMATO) |

**Non è una promessa di 250 MHz.** Restano da accorciare il percorso del nodo qui sopra e i fili fra la macchina e i core, fra 234,5 e 242,5 MHz: porta dell'host, reset, inizio del Vcycle. Sono nella tabella del piano (§3), quasi tutti in file della corsia. E il clock vero lo dice solo Vivado.

**Che cosa controllare quando si mette nel core vero:**
- la memoria si legge un ciclo dopo, alla fine del ciclo t+2. Una scrittura che parte dopo la lettura arriva alla fine di t+5 o più tardi, quindi non la disturba. Una scrittura partita prima deve essere già finita, perché il contratto (`ISA-v4`, §2) vieta di leggere una parola con una scrittura in volo;
- i guasti messi apposta nel core cercano le righe vecchie: vanno riscritti. Non è stato fatto;
- il rapporto della sintesi (`rapporti.tcl`) non conosce i registri nuovi e li metterebbe nella classe sbagliata: vanno aggiunti. La sua prova, `prova_rapporti.py`, si ferma e lo dice;
- vale da 5 stadi in su, quindi anche con i 14 di oggi.

Riserve: un sesto stadio, oppure, se i fili della consegna sono ancora troppo lunghi, un registro in più fra consegna e core (`DT` = 3). Tutti e due cambiano la compilazione.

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
| 9 | la proposta per il core, versione di adesso (la 8 l'ho fermata prima che partisse) | 8 su 8 | niente |

## 7. Revisioni
Otto giri con revisori esterni, sempre nuovi; la skill gstack nei giri 1, 2 e 7 (nel 7 su tutto quello che è cambiato dopo il giro 1). **Ultimo esito: pulito, 0 critici, 0 alti.** Nei quattro circuiti nuovi e nel core diviso nessun giro ha trovato un errore. I rilievi, giro per giro, sono in `gstack/03-revisioni.md`; quelli sul piano in `gstack/02-revisore-esterno.md`.
