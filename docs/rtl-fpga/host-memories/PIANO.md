# Programma host: memorie riempite da file e memorie più grandi di un core. Piano (28/12/2026)

**Che cosa cambia:** il programma che comanda le FPGA oggi rifiuta due tipi di programma: quelli con memorie riempite da file (`isa` 104, e 105 con la corsia) e quelli con una memoria tagliata in pezzi perché più grande di un core (`pezzi`). Alla fine li carica, li fa correre, ne legge e ne cambia lo stato. Per i programmi di oggi non cambia una parola.
Contratto: `../contratti/ISA.md` §8.1 e `pezzi`, `../isa-v4/ISA-v4.md` §6 e §8, `../corsia-v4/CORSIA-v4.md`. Costo 0 €. Partenza: commit cb017864.

## Cosa ha verificato / cosa NON ha verificato
- **LETTO:** `runtime-host/src/{program,state,run,derived}.c`, `host-v4/src/{check,backend,image,run,cl}.c`, le prove di `host-v4`, `host-lane`, `runtime-host`, `memory-images/proofs`, `big-memories/proofs`, `modello_v4.py`, `modello_v5.py`, `images.py`, `split_memories.py`, `carica4.py`, `loader5.py`, `multi-fpga/compile_multi.py`.
- **TROVATO leggendo:** il nucleo (`runtime-host`) sa già leggere immagini e pezzi, scrivere le immagini dopo il caricamento e rifare i registri derivati. Si ferma solo con `isa` 105. Chi rifiuta è `host-v4/src/check.c`, in due punti. Quindi il codice è poco; il lavoro sono le prove.
- **NON verificato quando il piano è stato scritto:** nessun codice esisteva. Che cosa è stato provato dopo sta in `RISULTATI.md`.

## 1. Scelte
**A. Chi scrive il contenuto delle memorie.** Resta com'è: il backend carica il programma con le memorie a 0, poi il nucleo scrive le immagini con la porta che usa per i depositi, e rifà i derivati (ISA-v4 §6 punto 5). Alternativa scartata: far scrivere le immagini al backend dentro il suo caricamento. Risparmierebbe gli zeri di quei core, ma vorrebbe due strade per la stessa cosa e una regola in più per ogni backend.

**B. Che cosa cambia nel codice.**
| File | Cambio |
| --- | --- |
| `runtime-host/src/program.c` | 105 ammesso: vale tutto quello che vale per 5 (terzo file, al più 2.047 core) e tutto quello che vale per 104 (`immagini`, `loadable`, `derivati`) |
| `host-v4/src/check.c` | 104 e 105 ammessi: 104 si controlla come 4, 105 come 5. Una memoria a pezzi segna "ha bisogno di memoria" su ogni core che ne tiene uno (serve al controllo sui core costruiti senza) |
| testi, commenti, README | le frasi superate |

**C. Se la scrittura di un'immagine fallisce.** Il caricamento del programma ritenta 3 volte da solo; la scrittura delle immagini no: la libreria dice l'errore, non lascia correre, e chi la usa ricarica: il caricamento riscrive tutto. È la stessa regola di depositi e ripristini, che oggi le prove con gli accessi persi coprono già; per questo `backend.c` non cambia (tolto dopo la revisione: avrebbe aggiunto un reset anche ai programmi di oggi). Le parole perse non passano in silenzio: la porta verso la CL conta quelle arrivate.

**D. Formati rifiutati anche dopo:** 6 e 106 (due corsie). I caricatori Python continuano a rifiutare immagini e pezzi: non si toccano.

## 2. Con che cosa si confronta
Per questi programmi non esiste un caricatore Python. Il riferimento si costruisce da due parti scritte da altri:
- **parole:** quelle del caricatore Python per lo stesso programma senza immagini e con i pezzi come memorie separate (`split_memories.flat`), più il contenuto delle immagini nei posti che dice `split_memories.place`;
- **corse:** il modello C++ del core caricato con quelle parole; nomi, letture, depositi e derivati dal modello Python, che conosce immagini e pezzi; per i circuiti anche il loro interprete;
- **circuito vero:** Verilator 5.054 sul Verilog, che non sa niente di noi.

## 3. Prove
I programmi nuovi vengono da un file a parte, `host-v4/tests/filled.py`: le sequenze di oggi e i loro numeri di partenza non cambiano, e i guasti di oggi restano visti.

| # | File | Che cosa |
| --- | --- | --- |
| 1 | `host-v4/tests/loader.py` (`images`, `pieces`), `filled.py words` | parole, 104 (1-3 FPGA; fino a 8 nella prova 3) e 105 (1-8 FPGA): prima quelle del caricatore Python, una volta ognuna; poi, sopra gli zeri, ogni parola delle immagini una volta sola nel suo posto; poi solo i derivati. Immagini, pezzi, tutti e due; pezzi nello stesso core, in core diversi, in FPGA diverse. Un pezzo in un core costruito senza memoria: rifiutato. 6, 103 e 106: rifiutati |
| 2 | `host-lane/same.py` | programmi di oggi: stesse parole nello stesso ordine della libreria di partenza |
| 3 | `filled.py runs`, `runs5`, `runs8` (4-8 FPGA) | le sequenze a caso di `runs.py` (corse, letture, depositi, fotografie, ripristini, errori) su programmi tutti con immagini o pezzi, 104 e 105, e un'azione in più: cambiare l'immagine e ricaricare. Una parte ha registri derivati, con nel file il valore di memorie vuote: solo il ricalcolo lo aggiusta. Si contano: con meno di un minimo di 105 con derivati, o di pezzi su FPGA diverse, la prova è sbagliata |
| 4 | `filled.py cl`, `cl5` | le stesse sulla CL intera in Verilator, anche con accessi persi |
| 5 | `host-v4/tests/big.py` | contro Verilator dal ciclo 0. `opening` (131.072 × 76 bit con immagine, 20 pezzi pieni) e `pair` (due memorie così, indipendenti: con 2 FPGA una per parte), 1 e 2 FPGA, 104 e 105. Uscite e registri a ogni ciclo, memorie intere a metà e alla fine, due immagini con lo stesso programma aperto una volta. Indirizzi dai due lati di ogni confine: si conta che siano stati scritti e poi riletti |
| 6 | `host-v4/tests/faults.py`, `host-lane/faults.py` | un guasto apposta per ogni riga nuova e per quelle del nucleo che ora servono (`cut_words`, `fnx_word`, `fnx_write_images`, ricalcolo anche solo con la corsia); poi tutti i guasti di oggi |
| 7 | `memory-images/proofs/{stops,opening}.py`, `ported/paths.txt`, `host-lane/words.py`, `runtime-host/tests/run_tests.py` | le righe che vogliono il rifiuto diventano "caricato giusto"; poi tutte le prove di `runtime-host`, `host-v4`, `host-lane`, `memory-images/proofs`, `big-memories/proofs`. `opening.py` dà già 19 errori alla partenza (25 senza il traduttore che conosce le immagini), nessuno del programma host: qui deve dare gli stessi |
| 8 | – | 1 e 3 anche con ASan e UBSan, e un giro corto della 5 |

**Che cosa Verilator non può controllare.** Nessun compilatore di oggi mette una sola memoria a cavallo di due FPGA: chi la legge nello stesso ciclo deve stare con tutti i suoi pezzi. Con 2 FPGA `opening` ha quindi i 20 pezzi su una e altro stato sull'altra. I pezzi di una memoria su due FPGA li coprono i programmi delle prove 1, 3 e 4. `multi-fpga` da solo non taglia le memorie: la prova 5 taglia prima e rimette insieme dopo, con le funzioni di `split_memories.py`.

Le prove lunghe girano su GitHub: workflow `host-memories.yml`, al più 4 macchine insieme, parte solo dal ramo di questo lavoro.

## 4. Che cosa può andare storto
| Rischio | Come si vede o si evita |
| --- | --- |
| la macchina parte con le memorie a 0 e nessuno se ne accorge | prove 1, 3 e 5: contenuto riletto per nome e confrontato dal ciclo 0 |
| registri letti in anticipo da una memoria con immagine: valore di prima | prova 3, con derivati contati per 104 e per 105 |
| pezzi scambiati fra loro (fetta, banco, FPGA) | contenuti a caso, diversi per ogni voce; prove 1, 3 e 5 (`pair`) |
| il riferimento della prova sbaglia come il codice | la prova 5 confronta con Verilator |
| un errore durante le immagini lascia la macchina a metà | accessi persi nella prova 4 |
| caricamento lento (655.360 parole di immagine) | si contano gli accessi nella prova 5; sulla F2 vera non si può misurare qui |

**Ordine:** alberi di partenza e prove di oggi; codice; prove 1-3; prova 5; CL; guasti; prove degli altri; revisioni.
**Fuori:** `isa` 6 e 106, sintesi, F2 vera, circuito, compilatori (far tagliare le memorie a `multi-fpga` è un lavoro a parte).
