# lr10 esegue un programma vero nel modello del motore (24/12/2026)

**Sì, funziona.** lr10 intero (97 core), con una memoria da 64 KiB e chi risponde sul bus mmio dentro il motore, compilato per 8 FPGA, parte dal reset ed esegue i programmi `mt-mm_2` e `mt-mm_32` fino a "Test passed". A ogni ciclo tutti i 40 segnali dei due bus sono uguali a quelli del Verilog pubblicato, eseguito da Verilator. Costo: 0 €. **È il modello in C++ del motore, non una FPGA.**

**Cosa vendiamo e a chi** (`../PIANO-v4.md`): ore di simulazione RTL più veloci di Verilator, dentro la CI, a startup di chip. Qui non ci sono numeri di mercato né di velocità del prodotto.

**L'unica differenza voluta con il banco pubblicato:** lì la memoria è da 128 KiB, qui è da 64 KiB **nei due lati** del confronto, perché un core del motore ne tiene 64. Non cambia la corsa: il programma più lungo arriva alla voce 4.935 su 8.192, e con 128 KiB finisce allo stesso ciclo (`../n4-memoria/RISULTATI-A4-A2.md`).

## Cosa ha verificato / cosa NON ha verificato
**Verificato (MISURATO qui, 24/12):**
- i cicli confrontati e i conti della tabella del §1, contro il Verilog originale di Parendi (commit 46cb8a77, con la memoria a 64 KiB) in Verilator 5.054;
- su lr10, alla fine: la memoria da 64 KiB uguale (stessa impronta di quella dell'originale); con `mt-mm_32` il programma ha cambiato 16 voci su 8.192;
- sul 3x3 (lo stesso chip con 6 core), alla fine: tutti i registri e tutte le memorie uguali, per nome;
- il modello svelto uguale a quello di riferimento (`fase3/modello/motore.cpp`) in tutto lo stato: sul 3x3 per `mt-mm_2` intero; su lr10 solo in finestre, 772 cicli su 16.652 di `mt-mm_2` e 3.479 su 453.359 di `mt-mm_32` (dalla seconda finestra in poi si parte da uno stato salvato dal modello svelto);
- i guasti messi apposta (§3).

**NON verificato:**
- **niente FPGA vera**: né clock, né trasporto, né velocità;
- **lavora solo il core 0**: gli altri 96 stanno fermi su un salto (`../n4-memoria/N4-MEMORIA.md`). Questa prova dice poco di loro e della rete. La prova da stati a caso (`../compilatore-v4/RISULTATI-compilatore-v4.md`) li muove, ma su **un altro programma compilato**: un lr10 quasi uguale, senza la memoria e il risponditore. Su questo programma le parti ferme hanno solo il controllo automatico del compilatore (0 errori);
- su **lr10** i registri interni alla fine non sono confrontati con Verilator uno per uno: solo i bus a ogni ciclo e la memoria. Lo stato intero è confrontato sul 3x3;
- alcuni registri non arrivano al programma. Il convertitore toglie quelli che non servono a niente (82 sul 3x3, contati dal revisore esterno, conto non salvato; su lr10 non contati). Il compilatore toglie da lr10 altri 12.632 registri e 2 memorie che non arrivano a nessuna uscita (il gruppo più grande, 4.668, sono abilitazioni di lettura di memorie; ci sono anche contatori di debug);
- programmi diversi da `mt-mm`, e altri chip.

## 1. Le corse
| Chip | Programma | "Test passed" nell'originale, ciclo | Cicli confrontati | Diversi | Registri che cambiano | Memorie che cambiano |
| --- | --- | --- | --- | --- | --- | --- |
| 3x3 | `mt-mm_2` | 3.525 | 3.522 | 0 | 5.086 di 13.847 | 250 di 780 |
| 3x3 | `mt-mm_4` | 4.688 | 4.685 | 0 | 5.250 di 13.847 | 280 di 780 |
| 3x3 | `mt-mm_32` | 389.456 | 389.453 | 0 | 5.382 di 13.847 | 296 di 780 |
| **lr10** | `mt-mm_2` | 16.274 | **16.271** | **0** | 49.934 di 172.243 | 2.449 di 9.773 |
| **lr10** | `mt-mm_32` | 451.524 | **451.521** | **0** | 50.562 di 172.243 | 2.536 di 9.773 |

- **Che cosa si confronta:** dall'ultimo ciclo di reset a "Test passed" compreso, 40 segnali. "Test finito" e il valore 1 arrivano allo stesso ciclo in cui l'originale stampa "Test passed". I primi 4 cicli dell'originale sono di reset e non hanno un ciclo gemello: da noi il reset dura di più, perché intanto si carica il programma.
- **Quanti segnali si muovono:** 16 su 40 con `mt-mm_2`, 19 su 40 con `mt-mm_32`. Gli altri restano fermi nei due lati.
- `mt-mm_4` su lr10 finisce al ciclo 17.717 in Verilator; nel modello non è stato eseguito, perché `mt-mm_32` prova di più.
- **`mt-mm_2` e `mt-mm_4` leggono la memoria ma non la scrivono mai.** Le scritture le prova `mt-mm_32`: 80 sul 3x3, 24 su lr10.
- I registri che cambiano si contano dal ciclo 0: su lr10 8.331 cambiano già durante il reset e il carico del programma.
- Sul 3x3 i registri del programma sono 13.847 perché 132 sono copie aggiunte dal compilatore (letture fatte un ciclo prima): quelli del chip convertito, tutti confrontati, sono 13.715.

## 2. Che cosa c'è di nuovo nel motore
- **La memoria e il programma.** Il programma entra da una porta di carico mentre il reset è alto, una voce per ciclo (378 voci per `mt-mm_2`, 1.835 per `mt-mm_32`). Usa solo ingressi del chip: nessun contratto cambia e non serve che l'host scriva nelle memorie, cosa che la ISA non prevede. Su una FPGA vera non è provato.
- **Chi risponde sul bus mmio**, con tre uscite nuove: "test finito", il valore scritto e "scrittura non prevista" (rimasta a 0 in tutte le corse). Nell'originale "Test passed" è solo una stampa.
- **I tre file con il reset asincrono** sono diventati sincroni, come nella conversione già fatta di lr10. Il confronto con l'originale, che li ha asincroni, mostra che in queste corse non cambia niente.
- **Un modello più svelto** (`run_model.cpp`): su lr10 da 31 a 146 cicli al secondo (in media 58 con `mt-mm_2`, 116 con `mt-mm_32`; dipende da che cos'altro gira e dai pezzi: il primo ciclo di ogni pezzo costa circa 5 secondi, perché controlla tutte le regole) contro circa 5 di quello di riferimento. Così la corsa lunga, che il piano dei lavori stimava fino a circa 10 giorni, è finita in 72 minuti, caricamenti compresi.

## 3. Guasti messi apposta
| Guasto | Si vede? |
| --- | --- |
| 3x3: un confronto del core 0 girato da "diverso" a "uguale", prima del compilatore | sì, al ciclo 847 |
| 3x3: un bit di una parola del programma che il core 0 legge | sì, al ciclo 620, quando la legge |
| lr10: lo stesso bit | sì, al ciclo 682 |
| 3x3: un bit di un registro del core 0 a metà corsa | sì, 206 cicli dopo |
| 3x3: un bit di una parola mai letta | non nelle uscite; sì nello stato finale |
| 3x3: 12 istruzioni compilate scelte a caso e cambiate, una per corsa | **1 su 12** |

**L'ultima riga è il limite di questa prova:** con `mt-mm` gran parte del chip sta ferma (i registri che non cambiano mai sono il 63% sul 3x3 e il 71% su lr10), e un errore in una parte ferma non si vede. Perché ognuno degli 11 non si vede non è stato cercato. Per quelle parti serve la prova da stati a caso: c'è già su un lr10 quasi uguale, non su questo programma compilato.

## 4. Tempi e memoria (questa macchina: 4 vCPU, 16 GB, con altri lavori accesi)
| Passo su lr10 | Tempo | Memoria al massimo |
| --- | --- | --- |
| Costruire l'originale in Verilator | 385 s, poi 2.135 s di C++ | 7,2 GB; nel C++ fino a circa 4,5 GB per ogni compilatore aperto (letto con `ps`, non in un log) |
| `mt-mm_2` / `mt-mm_4` / `mt-mm_32` in Verilator | 78 / 76 / 1.845 s | 0,06 GB |
| Conversione in FNX-IR | 645 s | 5,0 GB |
| Compilazione per 8 FPGA | 1.850 s | 10,4 GB (tutta la macchina) |
| `mt-mm_2` nel modello | 288 s, più 8 s a ogni pezzo per caricare | 1,9 GB |
| `mt-mm_32` nel modello | 3.910 s (65 minuti), più 8 s a ogni pezzo per caricare | 1,9 GB |

Il programma compilato fa 2.862 cicli del motore per ogni ciclo del chip, con un solo seme, quindi un solo tentativo per FPGA: non è un numero di velocità e non sostituisce i 2.556 di `../compilatore-v4/`, che sono di un lr10 senza la memoria e con 6 tentativi per FPGA.

## 5. Le prove chieste dal lavoro 1
| Prova | Stato |
| --- | --- |
| 1. 3x3 con memoria e programma, ogni ciclo e stato finale | **fatta**, con tre programmi |
| 2. lr10 intero, programma corto dal reset a "Test passed" | **fatta**, `mt-mm_2` |
| 3. `mt-mm_32` | **fatta tutta**: si chiedevano solo finestre, sono coperti tutti i cicli fino al 451.524, nessuno escluso dopo il reset |
| 4. Un guasto si vede; quanti registri e memorie cambiano | **fatta** |
| 5. gstack e revisore esterno | vedi §6 |

## 6. Revisioni
- **Piano:** `plan-eng-review` e revisore esterno, 1 giro, pulito: 0 critici, 0 alti, 3 medi, 5 bassi (`gstack/01`, `gstack/02`).
- **Codice, `review` di gstack intera:** 2 giri (`gstack/03`). Giro 1: 3 critici e 3 minori. Giro 2: 0 critici e 8 minori. Tutti negli script di prova, tranne uno: la memoria del modello scritta qui era sbagliata (0,6 GB invece di 1,9). Corretti e riprovati; nessun confronto è cambiato.
- **Revisore esterno su codice e risultati, giro 1:** pulito, 0 critici, 0 alti, 2 medi, 2 bassi (`gstack/04`). Ha rifatto i confronti con un programma suo: 0 differenze. Corretti tutti e quattro, tutti nel testo.
- **Revisore esterno, giro 2** (nuovo, con la corsa lunga finita): pulito, 0 critici, 0 alti, 1 medio, 4 bassi, tutti nel testo e corretti (`gstack/05`). Ha rifatto con un programma suo il confronto di `mt-mm_32` su lr10: 451.521 cicli, 0 differenze.
- **Revisore esterno, giro 3** (nuovo, solo sul testo): pulito, 0 critici, 0 alti, 0 medi, 5 bassi di parole, corretti (`gstack/06`). Due giri di fila solo con dettagli: qui ci si ferma, come dice la regola. Queste ultime 6 frasi non le ha rilette nessun altro.

## 7. Che cosa serve sapere dopo
- I file pesanti (FNX-IR, programma compilato, tracce) non sono nel repository, che è pubblico: ci sono le impronte, anche delle tracce, in `lab/rtl-fpga/lr10-program/results/`. Si rifanno con i comandi del `README.md` di quella cartella, in circa 2 ore, più le corse.
- Il compilatore è quello fermo al commit a5e90ee0. Quando il compilatore v4 è finito si rifà solo la compilazione, con le stesse prove.
