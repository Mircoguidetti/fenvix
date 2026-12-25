# I primi 25 chip: scelti, fatti girare in Verilator e misurati (passo C0)

24/12/2026. Piano: `docs/rtl-fpga/tabella-di-marcia/PROVA-300-CHIP.md`. Qui ci sono solo Verilator e Yosys: il nostro traduttore non gira, quello è il passo C1. Uno dei 25, PicoRV32, il traduttore nuovo lo ha già passato: è uscito dal sorteggio e resta, ma in C1 non dirà niente di nuovo.

## Cosa ha verificato / cosa NON ha verificato

- **Verificato:** tutti e 25 i chip si compilano in Verilator 5.054, muovono almeno metà dei loro registri con i semi 1, 2 e 3, e lo stesso seme ripetuto dà lo stesso risultato (`results/run.tsv`).
- **Verificato:** la taglia di 23 chip su 25, con lo stesso programma per tutti (`results/size.tsv`). Mancano Snitch (sotto) e Rocket con 64 core, che non finisce in 25 minuti: un core da solo ha 150.445 celle di logica (prima versione della lista, commit `8881c9ee`), quindi 64 sono certamente un chip grande. 19 chip misurati con due versioni di Yosys: 18 uguali, uno con una cella di differenza (`results/readers.tsv`).
- **Verificato:** `fetch.sh` in una cartella vuota riscarica gli stessi file.
- **Solo un minimo:** Snitch non si legge con Yosys. Verilator conta 375.751 bit di registro, e nei chip misurati in tutti e due i modi ogni bit di registro porta con sé almeno 2 celle, quindi è grande. La taglia pubblicata è 1,5 milioni.
- **NON verificato:** le memorie dentro i chip. La soglia della metà vale per i registri. Quanto si usano le memorie è scritto a parte, e in alcuni chip è poco (SERV 4-6%, mor1kx 7-9%).
- **NON verificato:** che le uscite dei chip siano giuste rispetto alla loro specifica. Verilator è il nostro riferimento, non lo controlliamo qui.
- **NON verificato:** quanti dei 25 il nostro traduttore accetta, e quanti stanno nelle 8 FPGA. È C1 e i passi dopo.
- **NON finito:** il piano chiede di misurare tutti i 31 nomi grandi. Al 25/12 ne abbiamo misurati 10: OpenC910, MemPool (versione da 16 core), Gemmini, Ara (2 corsie), CVA6, PULPissimo, VeeR EH2 e BlackParrot sono grandi, VeriGPU è medio, Eyeriss v2 è grande solo per le memorie. Snitch e Rocket a 64 core sono grandi contando solo i registri che si sono mossi. Altri 5 hanno solo una taglia pubblicata da altri e 14 non li sappiamo ancora. Uno è Caliptra: su GitHub non finisce in 5 ore. Gli altri hanno bisogno dei loro programmi per creare i file, o non li abbiamo ancora provati (`names.tsv`, una riga per nome).
- **È un giudizio nostro:** quali chip medi del sorteggio sono progetti interi e quali solo pezzi (`whole.tsv`, una riga di motivo per ciascuno).

## I 25

- **3 piccoli, 18 medi, 4 grandi**, come nel piano.
- **Quattro medi sono cambiati**, perché misurandoli non erano medi: DarkRISCV è piccolo, SCR1 e ZipCPU sono grandi solo per le memorie, Ternip è grande. Al loro posto SHA-512 (riserva) e tre progetti interi del sorteggio, nell'ordine della prima misura: SHA3, OpenSpike, PicoRV32. Il sorteggio era fatto prima di misurare. La seconda misura ha trovato intero anche il 62°, CVE2, che verrebbe prima di PicoRV32: PicoRV32 resta, perché la regola non permette di togliere un chip per questo, e CVE2 va nella prossima lista (deciso da Claude, da rivedere). I quattro tolti girano e restano come prove in più.
- **Quattro medi lo sono solo contando le memorie:** AXI DMA, Ethernet MAC, PicoRV32 e Hazard3. La sola logica sta sotto 10.000 celle. La regola conta tutto, quindi restano medi.
- **Rocket** ha davvero 64 core. All'inizio ne avevo generato uno da un core solo; ho corretto.
- Rocket e Gemmini hanno solo clock e reset: i semi 1 e 3 sono la stessa corsa. Manca un secondo programma per ciascuno.

Elenco con indirizzo e versione: `chips.tsv`. Regole scritte prima di provare, e ogni cambiamento con il motivo: `RULES.md`.

## Ce ne sono abbastanza per arrivare a 210?

`results/supply.txt`, scritto da `supply.py`.

**Medi: con la fonte nuova probabilmente sì.** Ne servono 222, e 18 li abbiamo già. (La sera del 24/12 non bastavano: gli elenchi erano solo i primi due.)

| Dove | Progetti | Guardati | Medi interi trovati | Attesi in tutto (al 95%) |
| --- | --- | --- | --- | --- |
| **GitHub, 20 stelle o più** (25/12) | 2.720 che non conoscevamo | 240 a sorte | 18 | **circa 204** (123-315) |
| OpenCores | 835 | 120 a sorte | 10 | circa 70 (34-124) |
| Elenco di progetti | 137 | tutti | 6 | 6 |

- Non è un numero esatto, nei due sensi. Contano come "non medi" anche quelli che nessun programma ha letto (39 su 240 su GitHub, 31 su 137 nell'elenco). Al contrario, se il programma legge solo una parte, il chip intero può essere più grande: un revisore ne ha trovati due (Sobel e kasirga), tolti. Degli altri abbiamo guardato che cos'è la parte misurata, ma non li abbiamo rimisurati interi.
- **Il limite di questa fonte:** dei 18, 6 sono medi solo contando le memorie, altri 2 scrivono le memorie come registri e la loro logica vera è sotto 6.000 celle, e 8 sono processori, quasi tutti piccoli e fatti per studio. Con almeno 10.000 celle di logica vera sono 10 su 240, cioè circa 113 (55-205). In OpenCores sono 7 su 120, circa 49 (20-97). Le memorie scritte come registri le abbiamo cercate solo in alcuni: il numero può scendere ancora.
- Gli stessi progetti possono stare in più posti. Quelli visti nel sorteggio li abbiamo contati una volta sola.
- Se un progetto gira in Verilator e muove metà dei registri non lo sappiamo: si vede quando si prepara.
- Ci sono altri 2.413 progetti con 10-19 stelle, non guardati.

**Grandi: adesso 29.** Ne servono 28, più 4 di scorta.
- **22 misurati da noi.** I 9 nuovi del 25/12: Ventus (scheda grafica), A2O (processore POWER), Sargantana, nano-kpu, Corundum (scheda di rete), CyNAPSE, Tiny LeViT, Toooba, SystemOT. In sei di questi (Ventus, Sargantana, nano-kpu, Corundum, CyNAPSE, Toooba) abbiamo misurato una parte, che da sola supera già la soglia. Di A2O abbiamo sommato quattro parti (`a2o.sh`).
- **2 contati dai registri**, perché Yosys non finisce Rocket a 64 core e non legge Snitch. Nella nostra corsa in Verilator si sono mossi circa 469.000 e 212.000 bit di registro (`results/run.tsv`), e nei 28 chip misurati in tutti e due i modi le celle di logica sono sempre almeno 2,78 volte i bit di registro. La soglia è 150.000 celle.
- **5 con la sola taglia pubblicata**, da rifare.
- **Uno tolto:** Eyeriss v2. La taglia pubblicata è 300.000, ma la parte più grande che abbiamo letto ha 113.239 celle di logica: con la nostra regola è grande solo per le memorie. 14 parti non si leggono.
- **Ne mancano 3** per arrivare a 32. Caliptra non finisce neanche in 5 ore. Restano 15 nomi da misurare. Nel sorteggio da GitHub 4 su 240 sono grandi e interi, cioè circa 45 in tutta la fonte (12-115). Nove di quei 45 li abbiamo già contati: ne restano circa 36, e nel caso peggiore 3, giusti giusti.
- La logica di Ventus contiene memorie scritte come registri: senza, sono circa 818.000 celle e non 1.588.546. Resta grande. Per gli altri nuovi non l'abbiamo controllato.
- **NON verificato** per i nuovi: se girano in Verilator con ingressi che li muovono, e se stanno nelle 8 FPGA.
- **Errore nostro, corretto il 25/12:** sopra i 10 milioni Yosys scrive i numeri così: `1.19E+07`. `cells.py` non li leggeva e prendeva il numero di un pezzo più piccolo. Nei risultati che abbiamo ancora sul disco cambia solo la memoria di OpenC910 (11,9 milioni di bit, non 1.048.576), che era già grande. MemPool, misurato la prima volta con l'errore, è stato rifatto: 34,4 milioni di bit e non 65.536, stessa logica. Dei progetti misurati su GitHub (`results/sample.tsv` e `sample2.tsv`) i file non ci sono più, e un numero letto male lì può dare un medio falso. Un controllo non ne trova: in tutte le 113 righe con la corsa completa le celle sono almeno la somma di logica e memoria, e nei medi falsi costruiti apposta no. È un indizio, non una prova: nel chip JPEG dei 25, contato bene, le celle sono meno della somma.
- **Per leggere Ara, MemPool e PULPissimo** abbiamo tolto l'azzeramento delle loro memorie, che le trasformava in registri. Così i loro bit contano come memoria e non come logica, come per gli altri chip: uno con poca logica risulta "grande solo per le memorie".
- **Altri cambi ai sorgenti, solo per contare:** le righe che il lettore non accetta, circa 120 in Ara e poche in MemPool e in Caliptra; in PULPissimo i piedini del chip, che sono del costruttore, e un pezzo dell'ingresso nella sua versione per FPGA; in Caliptra l'azzeramento di circa 850 gruppi di registri diventa sincrono, e alcune porte (AXI e memorie) restano dentro senza collegamento, quindi il conto può perdere un po' di logica. Tutto è scritto in `large.py` e `large_tops.sv`.
- **Ara** con 4 corsie chiede più di 14 GB: è misurata con 2 corsie, che è una sua configurazione (`config/2_lanes.mk`).
- **RedMulE** non si legge ancora: il lettore rifiuta 10 punti dei suoi sorgenti. Uno è la porta della memoria, che vuole un blocco nostro che le dia le misure.
- Una FPGA fatta da studenti, da 464.000 celle, è a parte: è grande, ma non sappiamo se una sua corsa vuol dire qualcosa.

## Il programma che confronta

`campaign.py trace` scrive tutti i segnali di una corsa, `campaign.py compare` ne confronta due e dice il primo passo diverso e quali segnali. `test_compare.py` mette un errore alla volta apposta: 231 errori in 30 chip, visti tutti. In C1 il nostro traduttore deve scrivere lo stesso file.

Le revisioni sono in `REVIEWS.md`: quattordici giri, gli ultimi "puliti" (zero critici, zero alti).

## Come si rifà

```
bash fetch.sh                                   # scarica chip e programmi, versioni fissate
python3 make_jpeg.py /home/claude/chip-work/jpeg_data.inc     # le immagini per il chip JPEG (serve pillow==11.3.0)
bash gemmini_generate.sh; bash rocket_generate.sh; python3 -I generate.py     # i due chip generati (9 GB di memoria, da soli)
export YOSYS=/home/claude/chips/tools/oss-cad-suite/bin/yosys
python3 campaign.py run [CHIP ...]              # corsa in Verilator -> results/run.tsv
python3 campaign.py size [CHIP ...]             # taglia -> results/size.tsv
python3 campaign.py trace CHIP SEME FILE        # tutti i segnali di una corsa
python3 campaign.py compare FILE FILE           # confronta due corse: primo passo diverso e quali segnali
python3 large.py fetch [NOME ...]               # scarica gli altri nomi grandi, versioni fissate
python3 large.py [NOME ...]                     # gli altri nomi grandi -> results/large.tsv
python3 supply.py > results/supply.txt          # il conto, in due modi
```

I progetti presi a caso (257 il 24/12, 240 il 25/12) e i 23 nomi scelti da noi si misurano sulle macchine gratuite di GitHub (`chip-sample.yml`, `chip-chosen.yml`). `sample.py list-github` e `draw-github` rifanno l'elenco e il sorteggio, `a2o.sh` misura A2O. I file degli altri non entrano nel nostro ramo.
