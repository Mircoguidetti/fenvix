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
- **NON finito:** il piano chiede di misurare tutti i 31 nomi grandi. Al 25/12 ne abbiamo misurati 7: OpenC910, Gemmini, CVA6, PULPissimo, VeeR EH2 e BlackParrot sono grandi, VeriGPU è medio. Snitch e Rocket a 64 core sono grandi contando solo i registri che si sono mossi. Altri 6 hanno solo una taglia pubblicata da altri e 16 non li sappiamo ancora. Tre misure lunghe si rifanno dal 25/12 su GitHub (`chip-large.yml`): Ara, Caliptra e MemPool (versione da 16 core). Gli altri hanno bisogno dei loro programmi per creare i file, o non li abbiamo ancora provati (`names.tsv`, una riga per nome).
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

**Medi: gli elenchi pubblici da soli non bastano.** Ne servono 222.
- Elenco di progetti (tutti i 137): 6 medi interi. 31 non li abbiamo misurati: quasi sempre mancano file che creano i loro programmi, o parti di altri (il motivo di ognuno è in `results/sample.tsv`).
- OpenCores (120 presi a caso su 835): 10 medi interi. In tutto l'elenco ce ne aspettiamo circa 70, fra 34 e 124.
- È un minimo: contano come "non medi" anche quelli che nessun programma ha letto.
- Da un progetto grande si può ricavare più di un chip medio. Non l'ho contato.

**Grandi:** ne servono 28, più 4 di scorta.
- **11 misurati da noi**: OpenC910, Gemmini, l'encoder H.265, CVA6, OpenC906, PULPissimo, Zipline, VeeR EH2, VeeR EL2, Ternip, BlackParrot. Cinque di questi non erano nei 31 nomi del piano.
- **2 contati dai registri**, perché Yosys non finisce Rocket a 64 core e non legge Snitch. Nella nostra corsa in Verilator si sono mossi circa 469.000 e 212.000 bit di registro (`results/run.tsv`), e nei 28 chip misurati in tutti e due i modi le celle di logica sono sempre almeno 2,78 volte i bit di registro. La soglia è 150.000 celle.
- **6 con la sola taglia pubblicata**, da rifare.
- In tutto 19. **Ne mancano 13** per arrivare a 32. Restano 17 nomi da misurare (16 del piano e RedMulE) e altri da cercare.
- **MemPool** è già misurato una volta: almeno 2.374.759 celle di logica, quindi grande. Non è ancora nel conto, perché quella corsa ha scritto 65.536 bit di memoria e i suoi sorgenti ne danno almeno 34 milioni. Con lui sarebbero 20.
- **Errore nostro, corretto il 25/12:** sopra i 10 milioni Yosys scrive i numeri così: `1.19E+07`. `cells.py` non li leggeva e prendeva il numero di un pezzo più piccolo. Nei risultati che abbiamo ancora sul disco cambia solo la memoria di OpenC910 (11,9 milioni di bit, non 1.048.576), che era già grande. Dei progetti misurati su GitHub (`results/sample.tsv` e `sample2.tsv`) i file non ci sono più, e un numero letto male lì può dare un medio falso. Un controllo non ne trova: in tutte le 113 righe con la corsa completa le celle sono almeno la somma di logica e memoria, e nei medi falsi costruiti apposta no. È un indizio, non una prova: nel chip JPEG dei 25, contato bene, le celle sono meno della somma.
- **Per leggere Ara, MemPool e PULPissimo** abbiamo tolto l'azzeramento delle loro memorie, che le trasformava in registri. Così i loro bit contano come memoria e non come logica, come per gli altri chip: uno con poca logica risulta "grande solo per le memorie".
- **Altri cambi ai sorgenti, solo per contare:** le righe che il lettore non accetta, circa 120 in Ara e poche in MemPool e in Caliptra; in PULPissimo i piedini del chip, che sono del costruttore, e un pezzo dell'ingresso nella sua versione per FPGA; in Caliptra l'azzeramento di circa 850 gruppi di registri diventa sincrono, e alcune porte (AXI e memorie) restano dentro senza collegamento, quindi il conto può perdere un po' di logica. Tutto è scritto in `large.py` e `large_tops.sv`.
- **Ara** con 4 corsie chiede più di 14 GB: è pronta con 2 corsie, che è una sua configurazione (`config/2_lanes.mk`).
- **RedMulE** non si legge ancora: il lettore rifiuta 10 punti dei suoi sorgenti. Uno è la porta della memoria, che vuole un blocco nostro che le dia le misure.
- Una FPGA fatta da studenti, da 464.000 celle, è a parte: è grande, ma non sappiamo se una sua corsa vuol dire qualcosa.

## Il programma che confronta

`campaign.py trace` scrive tutti i segnali di una corsa, `campaign.py compare` ne confronta due e dice il primo passo diverso e quali segnali. `test_compare.py` mette un errore alla volta apposta: 231 errori in 30 chip, visti tutti. In C1 il nostro traduttore deve scrivere lo stesso file.

Le revisioni sono in `REVIEWS.md`: nove giri, gli ultimi "puliti" (zero critici, zero alti).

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

I 257 progetti presi a caso si misurano sulle macchine gratuite di GitHub (`.github/workflows/chip-sample.yml`). I file degli altri non entrano nel nostro ramo.
