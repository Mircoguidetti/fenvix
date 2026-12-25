# lr10 con tutti i 97 core al lavoro, nel modello del motore (25/12/2026)

**Sì, funziona.** lr10 intero, compilato per 8 FPGA, esegue nel modello un programma che fa lavorare tutti i 97 core, dal reset alla fine. In tutti i 491.400 cicli i 40 segnali dei due bus sono uguali a quelli del chip pubblicato eseguito da Verilator: 0 differenze, e alla fine la memoria è uguale. **La velocità di Verilator con 1 thread non cambia** (+0,6%); con 2 e con 4 thread non si vede una differenza oltre la soglia, ma su queste macchine corse uguali ballano del 30% e del 19%. Costo: 0 €. **È il modello in C++ del motore, non una FPGA.**

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, a startup di chip. Qui non ci sono numeri di mercato né la velocità del prodotto.

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO, 24 e 25/12, macchine gratuite di GitHub e questo container):**
- le corse del §2 contro il Verilog pubblicato di Parendi (commit 46cb8a77, memoria da 64 KiB) in Verilator 5.054;
- quanto lavora ogni core, contato dai core stessi (§1);
- sul chip piccolo (3x3, lo stesso chip con 6 core) anche tutti i registri e tutte le memorie alla fine, per nome;
- lr10 compilato contro l'interprete, da stati a caso, a ogni ciclo (§3);
- 112 guasti messi apposta nel 3x3 compilato (§4);
- la velocità di Verilator con i due programmi (§5).

**NON verificato:**
- **niente FPGA vera**: né clock, né trasporto, né velocità del motore;
- **su lr10 i registri interni non sono confrontati con Verilator uno per uno** durante il programma: solo i bus a ogni ciclo e la memoria alla fine. Un errore dentro un core si vede solo se cambia un risultato o quello che passa sui bus. Il confronto dentro il chip c'è sul 3x3 (stato finale) e su lr10 da stati a caso (contro l'interprete del progetto e non contro Verilator);
- **negli stati a caso le memorie partono da zero**, non da valori a caso, e cambiano solo se le scrive il chip. Leggere una memoria quasi sempre dà zero, quindi quella parte è provata meno;
- **in gran parte della corsa i bus stanno fermi**: i core lavorano dentro e parlano poco fuori. In 27 finestre da 10.000 cicli su 50 i segnali sono identici alla finestra prima. Lì il confronto dice solo che nessuno parla quando non deve;
- **33 guasti su 112 non li vede nessuna prova.** Non è stato cercato se cambiano davvero qualcosa in questo chip o se sono cambi senza effetto;
- la velocità di Verilator con più di 4 thread e su un server grande: le macchine gratuite hanno 2 core veri;
- programmi veri di clienti. Questo è scritto apposta per muovere il chip.

## 1. Il programma
Ogni core fa 2 giri uguali: legge e scrive i suoi blocchi e quelli in comune, poi per 1.024 volte usa scritture corte, `lr`/`sc`, istruzioni compresse e numeri con la virgola. Divisione e radice una volta ogni 8. Alla fine il core 0 confronta il risultato di ogni core con quello calcolato da `make_program.py`, che non usa il chip.

| | Soglia fissata prima | Misurato su lr10 |
| --- | --- | --- |
| Istruzioni utili per ciclo, di ogni core | almeno 0,25 | da 0,273 a 0,284 (mediana 0,280). Sul 3x3 con 512 ripetizioni da 0,285 a 0,289 |
| Finisce con "Test passed" | sì | sì, al ciclo 491.403 |
| Con il risultato atteso del core 96 sbagliato apposta | deve dire core 96 | sì, dice core 96. Sul 3x3 lo stesso con il core 5 |

## 2. Le corse nel modello
| Chip | Programma | Cicli confrontati | Differenze | Registri che cambiano | Memorie che cambiano |
| --- | --- | --- | --- | --- | --- |
| 3x3 | corto (2 giri, 32 ripetizioni) | 83.331 | 0 | 9.003 di 13.715 | 645 di 780 |
| 3x3 | 2 giri, 512 ripetizioni | 231.331 | 0 | 8.992 di 13.715 | 644 di 780 |
| **lr10** | **2 giri, 1.024 ripetizioni** | **491.400** | **0** | **108.786 di 172.243 (63%)** | **8.675 di 9.773 (89%)** |
| lr10, per confronto (`../lr10-program/`) | `mt-mm_32`, lavora un core | 451.521 | 0 | 50.562 di 172.243 (29%) | 2.536 di 9.773 (26%) |

- **I core lavorano tutti allo stesso modo:** in ognuno dei 97 cambia fra il 54,7% e il 55,2% dei registri.
- I registri e le memorie che cambiano si contano dal ciclo 0, quindi anche durante il reset e il carico del programma.
- 19 segnali su 40 si muovono, come con `mt-mm_32`. Gli altri stanno fermi nei due lati.
- Alla fine la memoria da 64 KiB ha la stessa impronta; il programma ha cambiato 638 voci su 8.192.
- Sul 3x3 anche le 43 uscite sono uguali a quelle dello stesso Verilog convertito, e alla fine lo sono 13.715 registri e 780 memorie.
- Su lr10 modello e Verilator hanno girato su macchine diverse. Si confrontano le impronte dei segnali ogni 10.000 cicli e quella di tutta la corsa: se una differenza c'è, l'impronta cambia.
- Il chip convertito e il programma compilato hanno le stesse impronte di `../lr10-program/`: è lo stesso chip, senza ricompilarlo in un altro modo.

## 3. lr10 da stati a caso
Registri e ingressi a caso, contro l'interprete, confronto a ogni ciclo delle uscite e di tutti i registri e le memorie del programma compilato. Il compilatore ne ha tolti 12.632 e 2, che non arrivano a nessuna uscita: quelli non si confrontano. Le memorie partono da zero.

| Corsa | Cicli | Differenze | Registri che cambiano | Memorie che cambiano |
| --- | --- | --- | --- | --- |
| ingressi tutti a caso, registri nuovi ogni 10 cicli | 60 | 0 | 104.157 di 172.243 | 5.073 di 9.773 |
| chip sempre fuori dal reset, registri nuovi ogni 10 cicli | 60 | 0 | 97.802 di 172.243 | 5.729 di 9.773 |
| **chip sempre fuori dal reset, registri nuovi a ogni ciclo** | **300** | **0** | **134.730 di 172.243 (78%)** | **8.881 di 9.773 (91%)** |

Nella prima corsa anche il reset è a caso, quindi il chip ne è fuori solo per pochi cicli: per questo ci sono le altre.

È la prova che nel lavoro prima mancava su questo programma compilato: c'era solo su un lr10 quasi uguale.

## 4. Guasti messi apposta (3x3)
112 istruzioni compilate scelte a caso e cambiate, una per corsa.

| Chi li vede | Visti su 112 |
| --- | --- |
| `mt-mm_2`, il programma di prima | 29 (16 nelle uscite, 13 solo nello stato finale) |
| il programma nuovo, corto | 43 (36 nelle uscite, 7 solo nello stato finale) |
| gli stati a caso (tre serie, fino a 300 cicli) | 71 |
| almeno una delle tre prove | 74 |
| quattro serie in più da 500 cicli, sui 38 rimasti | altri 5 |
| **in tutto** | **79 (71%)** |

**Per lr10 valgono numeri più bassi**, perché lì lo stato finale non si confronta con Verilator. Contando solo le uscite del programma nuovo e le due serie da 60 cicli se ne vedono 62 su 112 (55%). Per questo su lr10 è stata aggiunta anche la serie da 300 cicli del §3: con quella sono 74 su 112 (66%).

Il programma nuovo vede di più di quello vecchio, ma la prova che vede di più è quella da stati a caso. Vanno tenute tutte e due: 3 guasti li hanno visti solo i programmi e non le prime tre serie a caso (uno di questi, provato dal revisore, lo vede anche una serie in più). Un bit cambiato a metà corsa in un registro del core 0 si vede con `mt-mm_2` e non con il programma nuovo. L'elenco è in `results/faults-count.txt` e `results/faults-more-states.txt`.

## 5. La velocità di Verilator cambia se lavorano tutti i core?
Stesso eseguibile e stessa macchina per i due programmi, 4 coppie di corse intere in ordine alternato. Rapporto = velocità con il programma nuovo diviso velocità con `mt-mm_32`.

| Thread | I 4 rapporti | Mediana | Scarto fra corse uguali | Esito con la regola del piano |
| --- | --- | --- | --- | --- |
| 1 | 1,005 1,007 1,007 1,005 | 1,006 | 0,2% | non cambia (+0,6%) |
| 2 | 1,182 0,983 0,962 1,039 | 1,011 | 30,2% | sotto la soglia, ma con molto rumore: una differenza più piccola di circa il 30% qui non si può escludere |
| 4 | 1,108 1,099 1,014 1,021 | 1,060 | 18,8% | sotto la soglia, ma con molto rumore: una differenza più piccola di circa il 19% qui non si può escludere |

- **Che cosa vuol dire per il 5,5×:** la misura vera può usare `mt-mm_32`, un programma pubblicato che un cliente può rifare. Con 1 thread la prova è netta. Con tanti thread su un server lo dirà solo la misura a pagamento.
- **La differenza, se c'è, è a nostro favore, e va detto.** In 10 coppie su 12 Verilator è più lento con `mt-mm_32` che con il programma nuovo. Di mediana: 0,6% con 1 thread (tutte e 4 le coppie), 1,1% con 2 e 6% con 4, questi due dentro il rumore. Se il 6% fosse vero, un 5,5× misurato con `mt-mm_32` sarebbe 5,2× con tutti i core al lavoro. Per questo consiglio di aggiungere alla misura a pagamento anche qualche corsa con questo programma.
- Le velocità assolute (circa 0,41 kHz con 1 thread, 0,63 con 2, 0,8 con 4) sono di macchine gratuite: non sono il numero del 5,5×.

## 6. Che cosa si è rotto per strada
- **Il rapporto di prova scriveva troppo.** La prima corsa su lr10 si è fermata: la versione che conta le istruzioni scriveva oltre l'area mmio, che è di 1 KiB, e il chip la leggeva come fine del test. Con 6 core non succedeva. Corretto; il programma delle prove non è cambiato (stessa impronta).
- **128 ripetizioni erano poche:** STIMATO circa 0,09-0,10 istruzioni utili per ciclo (quella corsa si è fermata prima di dirlo). Perché così poche non è stato misurato. Sono salite le ripetizioni, non è scesa la soglia (`PIANO.md` §1).
- **Il README di `lr10-program` ha un buco:** il compilatore vuole anche `docs/rtl-fpga/contratti/isa.csv`, che `compile.sh` non prende. Qui ci pensa `setup.sh`; quel lavoro non è stato toccato.
- Una macchina di GitHub (2 thread) si è fermata subito perché lo scarico di uno strumento ha risposto 503. Rilanciata.

## 7. Le prove chieste (`../lavori-lanciabili/CONTROLLO-24-12-lr10-kit.md`)
| Prova | Stato |
| --- | --- |
| 1. programma in Verilator, 3x3 e lr10 | **fatta** |
| 2. velocità di Verilator con 1, 2 e 4 thread | **fatta**: netta con 1 thread, con molto rumore con 2 e 4 |
| 3. 3x3 nel modello, ogni ciclo e stato finale | **fatta** |
| 4. lr10 intero nel modello | **fatta** |
| 5. lr10 compilato da stati a caso | **fatta** |
| 6. guasti | **fatta** |
| 7. gstack e revisore esterno | §8 |

## 8. Revisioni
| Giro | Su che cosa | gstack | Revisore esterno |
| --- | --- | --- | --- |
| 1 | piano | `plan-eng-review`, pulito: 0 critici, 0 alti, 4 medi, 3 bassi | pulito: 0, 0, 1, 5 |
| 2 | script | `review`, non pulito: 0 critici, 1 alto, 1 medio, 2 bassi | pulito: 0, 0, 3, 4 |
| 3 | correzioni | non fatto, coperto dal giro 5 | non pulito: 0, 1, 0, 1 |
| 4 | correzioni e script nuovi | non fatto, coperto dal giro 5 | pulito: 0, 0, 1, 1 |
| 5 | tutto, risultati compresi | `review`, pulito: 0, 0, 3, 6 | pulito: 0, 0, 4, 2 |
| 6 | correzioni del giro 5 e velocità con 2 thread | metodo di `review` e lettura da fuori, fatti dallo stesso revisore nuovo: pulito, 0, 0, 0, 4 | (lo stesso) |
| 7 | le 4 correzioni del giro 6 | non fatto: quattro dettagli | pulito: 0, 0, 0, 0 |

Tutti i rilievi sono corretti. I rapporti sono in `gstack/`.

**Deciso da Claude, da rivedere:** la soglia di 0,25 istruzioni utili per ciclo; la soglia del 10% per la velocità; il programma corto per i guasti.

I file pesanti (chip convertito, programma compilato, tracce) non sono nel repository, che è pubblico: ci sono script, log e impronte in `lab/rtl-fpga/lr10-all-cores/`. Per rifare tutto vedi il `README.md` di quella cartella.
