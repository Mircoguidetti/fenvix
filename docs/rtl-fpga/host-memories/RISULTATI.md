# Programma host: memorie riempite da file e memorie più grandi di un core. Risultati (28/12/2026)

**Sì, funziona in simulazione.** Il programma in C che comanda le FPGA adesso carica anche i programmi con memorie riempite da un file (formati `isa` 104, e 105 con la corsia veloce) e quelli con una memoria tagliata in pezzi perché più grande di un core. Prima li rifiutava. Li fa correre, ne legge e ne cambia le memorie, e può cambiare il file senza ricompilare.
**La prova finale:** una memoria da 131.072 parole di 76 bit, riempita da un file e tagliata in 20 pezzi, è uguale a Verilator per 3.000 cicli dal ciclo 0, con 1 e con 2 FPGA, con e senza corsia.
**Per i programmi di oggi non cambia una parola:** 175 milioni di parole uguali a quelle della versione di prima e nello stesso ordine in ogni FPGA, con e senza corsia.
**Che cosa manca:** una F2 vera, come per tutto `host-v4`. Shell, driver e tempi di AWS qui sono imitati.

Codice: `lab/rtl-fpga/runtime-host/src/program.c` e `lab/rtl-fpga/host-v4/src/check.c`, poche righe: il resto era già pronto e veniva fermato prima. Prove nuove: `filled.py`, `big.py` e `same5.py` in `lab/rtl-fpga/host-v4/tests/`. Piano: `PIANO.md`. Revisioni: `gstack/`. Costo 0 €. Le scelte sono "decise da Claude, da rivedere".

Parole: **corsia** è un core in più per ogni FPGA con istruzioni veloci; **CL** è la parte nostra dentro la FPGA di AWS; **registro derivato** è un registro che tiene una lettura di memoria già fatta un ciclo prima; **guasto** è un errore messo apposta per vedere se le prove lo trovano.

## Cosa ha verificato / cosa NON ha verificato
- **MISURATO in simulazione:** tutto il §1, sul modello C++ del core, sulla CL intera in Verilator e contro Verilator sul Verilog di partenza. Partenza: commit cb017864.
- **NON verificabile gratis:** la F2, la shell e il driver veri; quindi anche il tempo vero di caricamento. Qui si conta solo quante volte il programma chiama la porta: 1.486-2.310 per caricare tutto, immagini comprese.
- **NON provato qui:**
  - una sola memoria a cavallo di due FPGA **contro Verilator**: nessun compilatore di oggi la produce, perché chi la legge nello stesso ciclo deve stare con tutti i suoi pezzi. Il programma host la carica giusta: lo dicono le parole e le sequenze a caso (righe 1, 3 e 4), confrontate con il modello Python. Con 2 FPGA Verilator controlla una memoria grande su una, o una per parte;
  - la CL intera con più di 3 FPGA: da 4 a 8 c'è solo il modello C++;
  - `multi-fpga` non sa ancora tagliare le memorie: la prova finale taglia prima e rimette insieme dopo, con `split_memories.py`.

## 1. Le prove
| # | Prova | Esito |
| --- | --- | --- |
| 1 | parole scritte dal C: prima quelle del caricatore Python, poi ogni parola delle immagini una volta sola nel suo posto | **4.084 programmi, 0 differenze**: 1.846 senza corsia (1-3 FPGA) e 2.238 con la corsia (1-8 FPGA), con immagini, con pezzi, con tutti e due; 692 con i pezzi di una memoria su FPGA diverse. Un pezzo in un core costruito senza memoria è rifiutato |
| 2 | programmi di oggi contro la libreria di partenza; buoni, o con una cosa cambiata a caso | **Nessuna parola diversa, stesso ordine in ogni FPGA.** `host-lane/same.py --programs 400 --first 1000`, senza corsia: 5.200 programmi, 2.132 caricati, 70,6 milioni di parole. `same5.py --programs 600 --first 500`, dal generatore con la corsia: 7.200 programmi, 2.033 caricati (1.692 con la corsia), 104,8 milioni di parole. Cambia solo il testo di 41 rifiuti di un `isa` sbagliato |
| 3 | sequenze a caso sul modello C++: corse, letture, depositi, fotografie, ripristini, errori, cambio dell'immagine | **12.000 sequenze giuste**: 4.000 senza corsia e 4.000 con la corsia su 1-3 FPGA, 4.000 miste su 4-8 FPGA. Migliaia con registri derivati, che nel file hanno apposta il valore di memorie vuote |
| 4 | le stesse sulla CL intera in Verilator, solo dalle porte della shell | **380 sequenze giuste**: 100 con accessi persi, 120 con letture che falliscono e schede che si spengono |
| 5 | contro Verilator dal ciclo 0 (`big.py`) | **16 corse da 3.000 cicli giuste**: 2 circuiti, 1 e 2 FPGA, 104 e 105, due file diversi per ognuna. Uscite e registri a ogni ciclo, memorie intere a metà e alla fine; indirizzi scritti e riletti sui due lati di ogni confine tra i pezzi. Una parola cambiata apposta nel file che riceve il programma host, la prima o l'ultima, è vista; un bit cambiato nel riferimento di Verilator pure (prova del revisore) |
| 6 | guasti nel codice | nuovi: **17 su 17 visti**. Di prima, `host-v4` e corsia: **131 su 131 e 64 su 64**. Nel nucleo altri 63, tutti i cambi possibili sulle righe toccate (34) e una lista fissa (29): 61 visti, 1 fermato dal limite di tempo (su una riga non toccata), 1 che non cambia niente |
| 7 | le prove degli altri lavori, con le righe del rifiuto diventate "caricato giusto" | passano: `runtime-host`, `host-v4` (`loader`, `runs`, `cl`, `reset`, `pico`, `credits`, `map` per la corsia), `host-lane` (`words`, `runs5`, `cl_lane`), le 14 di `memory-images`, `big-memories` (50 passi, e 35 guasti visti) |
| 8 | memoria (ASan e UBSan) | 0 errori: nucleo, parole, 300 sequenze, la prova 5 con 300 cicli |

## 2. Che cosa non si carica nemmeno adesso
`isa` 6 e 106 (due corsie): il circuito non c'è. I due caricatori Python (`carica4.py`, `loader5.py`) continuano a rifiutare immagini e pezzi: il riferimento delle prove è il loro caricamento dello stesso programma senza immagini, più il contenuto dei file nei posti che dice `split_memories.py`.

## 3. Difetti trovati dalle prove lunghe e dalle revisioni
Nel programma host, solo due testi di errore: dicevano "isa 5" anche per un programma 105. Corretti. Nelle prove, tutti corretti:
- riscrivendo `loader.py` erano spariti quattro controlli sul caricatore Python: li ha segnalati la prova stessa, che conta quali controlli sono scattati. Rimessi: 93 su 93;
- due guasti di `host-v4` ("una lettura DMA che fallisce") si vedono sul container ma non sulle macchine GitHub di oggi: succede uguale con il commit di partenza. La prova si fidava di quello che restava per caso nel buffer. Ora il banco ci mette valori sbagliati apposta, e si vedono ovunque;
- la prova `opening` di `memory-images` finisce con un errore da prima di questo lavoro, per 19 file di altri che non sono nella sua lista. Nel nostro lancio è verde solo se le 14 prove passano e la lista è quella di partenza;
- un guasto automatico non cambia niente (`>= 100` contro `> 100`, con 100 già rifiutato): ora è fra quelli noti, con il motivo.

**Dove il nostro è meno severo di Python:** di un'immagine la libreria legge le parole e basta. Un documento con `format`, `lsb`, `start`, `end` o `sha256` mancanti o strani, o con una chiave sconosciuta, lo carica, e il modello Python lo rifiuta. Nessuna parola sbagliata: 2.369 documenti cambiati apposta dal revisore. È scritto in `host-v4/README.md`.

**Documenti superati**, veri quando sono stati scritti: `../host-lane/RISULTATI.md` riga 38, `../big-memories/INNESTO.md` riga 12 e `../memory-images/INNESTO-B.md` riga 12 dicono che `host-v4` rifiuta questi programmi. Sono fuori dalle cartelle di questo lavoro: da oggi vale questo documento.

## 4. Revisioni
Piano: 1 giro, gstack `plan-eng-review` e revisore esterno: 0 critici, 4 alti, 5 medi, 3 bassi, tutti corretti prima di scrivere la prova finale.
Codice, giro 1, gstack `review` completa e revisore esterno: **"pulito" tutti e due**, 0 critici, 0 alti, 1 medio, 8 bassi (alcuni uguali fra i due), corretti. Hanno anche riletto il piano corretto.
Codice, giro 2, gli stessi due ruoli con istanze nuove: **"pulito" tutti e due**, 0 critici, 0 alti, 0 medi, 8 bassi (3 e 5): frasi di questo documento, il limite di macchine nel workflow, il confronto con la versione di prima che mancava per la corsia. Corretti.

Ultima rilettura, solo le correzioni del giro 2, con un revisore nuovo: **"pulito"**, 0 critici, 0 alti, 0 medi, 3 bassi (`gstack/07`), corretti. Dopo due giri di soli dettagli si è cambiato metodo, come dice la regola: l'ultima correzione di `same5.py` non è passata da un altro giro, ma dal guasto con cui il revisore l'aveva provata. Prima dava RIGHT, ora WRONG.
