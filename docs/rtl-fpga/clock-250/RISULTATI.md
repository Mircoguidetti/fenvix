# Core a 5 stadi, verso 250 MHz: risultati (26/12/2026)

Incarico: lavoro 1, parti A e B, di `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12.md`. Costo: 0 €. Nessuna sintesi è partita.

**In breve.** I comandi della sintesi ora chiedono e controllano 5 stadi. Il core e il circuito a 5 stadi passano tutte le prove. I quattro pezzi lenti fuori dal core sono stati accorciati, si comportano come quelli di oggi a ogni ciclo, e sono pronti da innestare dopo la corsia. **Questo lavoro da solo non porta a 250 MHz:** nella sintesi vera del 24/12 il core si fermava a 229,9 MHz, e il core è della corsia. La proposta per il core è in fondo.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO:** tutte le prove del punto 1 e 2, qui o su GitHub Actions (corse 51923476535 e 51936082563).
- **STIMATO con Yosys:** i nanosecondi e lo spazio del punto 3. Dicono quale percorso è più lungo e di quanto cambia, non il clock.
- **LETTO:** la sintesi vera del 24/12 (64 core, 14 stadi): `lab/rtl-fpga/clock-250/results/synthesis-24-12.txt`.
- **NON verificabile gratis:** il clock vero. Serve una sintesi con Vivado, che si paga.
- **NON verificato:** come Vivado chiama i registri degli stadi in tutti i casi. Se il conto non torna, il rapporto lo scrive come errore, non lo nasconde.
- **NON verificata:** la proposta per il core (punto 5).

## 1. Parte A: 5 stadi nei comandi
| Che cosa | Esito |
| --- | --- |
| `FNX_STADI` nei comandi di lancio | obbligatorio: senza, non parte niente. Da 3 a 14 |
| Rapporto della sintesi | conta gli stadi di ogni core e li confronta con quelli chiesti; se sono diversi è un errore |
| Prove finte dei comandi e del rapporto | tutte passate; 40 guasti su 40 trovati nel rapporto, 17 controlli su 17 sul circuito |
| Core a 5 stadi, prova intera | 2.022 casi, 0 errori |
| Core a 5 stadi, guasti | 179 su 179 trovati |
| Circuito a 5 stadi, con lo scambio e con due clock | tutte passate, guasti compresi |
| Forma da 324 core (18 × 18) e da 306 (18 × 17) | comandi in `core-v4-shell/LEGGIMI.md`. Quella da 306 ha solo griglia, maschera e parametri: **manca la corsia** |
| Spazio (STIMATO) | 324 core: BRAM 85,0%, LUT 83,4%, URAM 60,8%. 306 core: 80,7%, 79,0%, 57,2% |
| `small-cl` | la modifica è pronta in `clock-250/for-small-cl/small-cl.patch`, **non applicata**. Le sue 33 prove passano |

Le prove a 5 stadi girano in una copia fatta da `clock-250/stages_copy.py`: lì un core con un altro numero di stadi non si costruisce, quindi una prova rimasta a 14 si ferma invece di passare.

## 2. Parte B: i quattro pezzi, in copia
| Pezzo | Uguale a oggi, ciclo per ciclo | Guasti trovati |
| --- | --- | --- |
| Nodo della rete | sì, tutti i 2.048 numeri di core su 9 griglie | 7 su 7 |
| Raccolta | sì, 7 forme da 1 a 324 core, compresi reset da 1 a 4 cicli e un programma muto | 37 su 37 |
| Consegna | sì, stesse forme | 25 su 25 |
| Porta dell'host | sì, 60 semi | 26 su 26 |
| Macchina intera, 36 core in 3 gruppi | 50 casi, 0 differenze | 4 su 4 |

L'innesto è un programma, `clock-250/graft.py`: mette i file nuovi al loro posto e riscrive i guasti che cercavano le righe vecchie. Nessun guasto è stato tolto. È stato provato in due copie, a 5 stadi e con gli stadi di oggi: @@GRAFT@@
Anche le prove dello scambio registrato del ramo `4odp16` (gruppo `replay`, quelle corte) passano con i file nuovi.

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

- **Il nodo di oggi, con 18 colonne, è più lento del core: senza quello nuovo la sintesi a 324 o 306 core non va fatta.**
- **Fili:** oggi un registro di raccolta e consegna arriva a tutti i core (324 su 324, nella raccolta). Nei file nuovi arriva al più a 16. È la cosa che conta di più per il percorso lento della consegna del 24/12 (232,9 MHz), che era quasi tutto filo.
- **Spazio a 324 core:** circa 36.000 LUT in meno, il 2,8% del chip. Il nodo ne toglie 104 per core (33.700), la raccolta 3.800; la consegna ne aggiunge circa 500 (calcolati da 64 e 128 core), la porta dell'host meno di 1.000.
- La consegna a 324 core non si può misurare: Yosys finisce la memoria. A 64 e 128 core i ns sono gli stessi.

**Attenzione quando si leggono questi numeri.** Nel circuito intero Yosys accorcia solo il percorso più lungo, quello del core, e lascia allungare gli altri: lì gli stessi pezzi sembrano più lenti che da soli. Oggi e nuovo si confrontano solo se misurati nello stesso modo, come qui sopra.

## 4. Per fare l'innesto, dopo la corsia
1. Prendere la punta di `claude/agenti` con la corsia dentro e lanciare `python3 clock-250/make_bridge.py --check`: dice se il ponte è cambiato.
2. `python3 clock-250/graft.py CARTELLA_DEL_REPOSITORY`. Se una riga non si trova più, si ferma e dice quale.
3. Rilanciare le prove di `clock-250/github/run.txt`.
4. Se il ramo `4odp16` è sul ramo comune, rifare con i suoi programmi gli elenchi dei registri che le sue prove non muovono (`not_moved.txt`, `not_seen.txt`): contengono nomi di registri di raccolta e consegna, che cambiano.

Fusione di prova con il ramo della corsia: tre conflitti piccoli, già descritti al suo thread.

## 5. Proposta per il core, dopo la corsia
Dopo questo lavoro il percorso più lento resta quello del core: lettura dei registri e calcolo nello stesso ciclo (0,349 ns di troppo il 24/12). A 5 stadi, il terzo e il quarto sono solo attesa. Quindi si può **dividere la lettura dal calcolo senza aggiungere stadi**.

Da provare prima: la memoria del core potrebbe vedere una scrittura un ciclo dopo, e allora il compilatore dovrebbe saperlo. Non l'ho verificato, perché quei file sono in lavorazione nel thread della corsia.

Riserva, se la sintesi dirà che i fili della consegna sono ancora troppo lunghi: un registro in più fra consegna e core (`DT` = 3), che cambia anche la compilazione.

## 6. Revisioni
@@REVIEW@@
