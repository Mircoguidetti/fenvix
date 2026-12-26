# Revisione dell'innesto nei file veri

Skill gstack: `review` 1.114.1.0 seguita a mano per intero, con `--all-specialists` (in questa versione gli specialisti sono un lettore solo, `specialists/cross-cutting.md`). Cambio letto: bb6db3f5..a622e6f4, 55 file. Codex non è installato: il revisore esterno è un'altra istanza di Claude, nuova a ogni giro, che riceve solo i file e la domanda.

`Pre-Landing Review: 7 issues (0 critical, 7 informational)`. `Gate edits: none: solo programmi del compilatore, dei modelli, delle prove e della libreria in C; niente permessi, rete, dati di utenti`.

| Giro | Chi | Critici / alti / medi / bassi | Esito |
| --- | --- | --- | --- |
| 1 | lettore gstack | 0 / 0 / 1 / 3 | 3 corretti, 1 scritto nei limiti |
| 1 | revisore esterno A | 0 / 0 / 2 / 1 | **pulito**; corretti tutti |
| 2 | revisore esterno B | 0 / 0 / 2 / 3 | **pulito**; corretti tutti |
| 3 | revisore esterno C | 0 / 0 / 1 / 2 | **pulito**; corretti tutti |
| 4 | revisore esterno D | 0 / 0 / 1 / 3 | **pulito**; corretti tutti |
| 5 | revisore esterno E | 0 / 0 / 0 / 1 | **pulito**; corretto |
| 6, dopo l'ultima unione | lettura gstack | 0 / 0 / 0 / 0 | niente da correggere |
| 6 | revisore esterno F | 0 / 0 / 1 / 2 | **pulito**; corretti tutti |
| 7 | revisore esterno G | 0 / 0 / 0 / 2 | **pulito**; corretti tutti |
| 8 | revisore esterno H | 0 / 0 / 0 / 0 | **pulito** |

Nessun giro ha trovato un valore sbagliato nel compilatore, nei modelli o nella libreria.

## Giro 1
**Lettore gstack.**
1. MEDIO: `github/run.sh "graft g4 small"` non partiva su una macchina nuova: mancava la cartella. **Corretto.**
2. BASSO: un campo sconosciuto in una memoria a pezzi: Python rifiuta, la libreria in C ignora. **Resta così**, scritto nei limiti: provato che la libreria fa lo stesso con le memorie intere, e i valori non cambiano.
3. BASSO: `run.sh "graft exchange"`, lanciato fuori da GitHub, riscriveva l'elenco delle impronte prima delle prove. **Corretto:** fuori da GitHub si ferma.
4. BASSO: i documenti dicevano ancora "niente è stato innestato". **Corretti** (lo stesso del punto 2 qui sotto).

**Revisore A.**
1. MEDIO: `unseen-faults/fault_effect_2.py` apriva una memoria a pezzi senza accorgersene; su un caso costruito (512 voci da 1.041 bit) la risposta era sbagliata. **Corretto**: si ferma e lo dice.
2. MEDIO: documenti superati. **Corretti** i nostri; la tabella di marcia e il piano di OpenTitan sono di altri: segnalati.
3. BASSO: la ricetta di `memory-images/README.md` per `faults.py` non valeva più. **Corretta.**

**Cambio di metodo.** I programmi che leggono il programma compilato per conto loro erano già spuntati tre volte (`attach_engine.cpp`, `hard_states.cpp`, `host-v4`), trovati uno a uno. Ora c'è `proofs/readers.py`: trova chi nomina la sezione delle memorie del file `.fnxm`, gli dà una memoria intera, che deve leggere, e una a pezzi, dove si deve fermare dicendo perché; poi compila i programmi C++ che usano `motore.cpp`, tranne i due banchi di `fase3/banco`.

## Giro 2
**Revisore B**, sulle correzioni. I tre programmi corretti sono giusti; gli errori erano nella prova nuova e nei testi.
1. MEDIO: `readers.py` trovava solo `'MEM'` fra virgolette: non i due programmi C++ che dicevamo, né un lettore scritto con `'MEM '`. **Corretto:** ora la prova si ferma con le versioni di prima dei due programmi e con il lettore finto del revisore, provato. Il limite che resta è scritto.
2. MEDIO: due comandi del README non valevano sull'albero di oggi (`outside.py` vuole un confronto di prima dell'innesto, `owners_faults.py` non trova righe cambiate). **Corretto.**
3. BASSO: `readers.py` era nel blocco di comandi sbagliato. **Corretto.**
4. BASSO: una frase di RISULTATI superata ("restano 5 guasti"). **Corretta.**
5. BASSO: l'intestazione di `run.sh` non diceva l'eccezione di `exchange`. **Corretta.**

## Giro 3
**Revisore C**, sulle correzioni e sul documento.
1. MEDIO: `readers.py` non trovava ancora un lettore scritto con un'espressione regolare o in awk. Era il secondo giro con lo stesso tipo di problema: **cambiato metodo**. Non cerca più un modo di scrivere: guarda ogni programma che contiene la parola `MEM`, anche se git non lo ha ancora, e ognuno deve essere in un elenco con il motivo. Provato con i lettori finti dei due revisori.
2. BASSO: i due banchi di `fase3/banco` non vengono compilati, e il testo diceva "tutti". **Corretto** il testo, e la prova ora fallisce se cominciano a guardare le memorie.
3. BASSO: due righe della tabella non dicevano dei guasti già dichiarati. **Corrette.**

## Giro 4
**Revisore D**, sulle ultime correzioni. Nessun numero sbagliato; quattro buchi della ricerca di `readers.py`, che oggi non nascondono niente:
1. MEDIO: `"\nMEM "` non era trovato. **Corretto** con la ricerca proposta dal revisore.
2. BASSO: guardava solo sette tipi di file, e solo in `lab/rtl-fpga`. **Corretto:** ora guarda tutto il repository e lascia fuori testi, dati, Verilog e due cartelle: questa e `traduttore-radice`.
3. BASSO: un programma C++ nuovo non ancora in git non veniva compilato. **Corretto.**
4. BASSO: `#  include` con gli spazi. **Corretto.**

**Cambio di metodo.** Tre giri di fila hanno trovato buchi nella stessa ricerca. Una ricerca di testo non può trovare ogni modo di scrivere un lettore: invece di inseguirli, i testi ora dicono che è un aiuto e non una garanzia. I lettori di oggi li hanno cercati anche a mano i revisori A e C, in tutto `lab/rtl-fpga`.

## Giro 5
**Revisore E**, sull'ultima correzione: un BASSO, la frase del giro 4 non nominava le due cartelle lasciate fuori e i file `.tcl`. **Corretta** la frase; i `.tcl` ora si guardano.

## Giro 6, dopo l'ultima unione
**Skill gstack `review`** a mano, sulle poche righe nuove; **revisore F**, nuovo, sull'unione con i registri scritti per nome (`df25dcc4`), su `by_name.sh` e sui testi. Unione giusta; ha provato anche un circuito suo, 40.000 voci di 40 bit in 6 pezzi con accanto una memoria piccola: uguale a Verilator. **Pulito**: 0 critici, 0 alti.
1. MEDIO: `INNESTO.md` diceva che le altre prove non usano i file arrivati. Non è vero per `g4`, `same.py`, `faults.py`, le memorie da file e tre prove di `g1-g2`. **Corretto:** rifatte, con l'esito nella tabella.
2. BASSO: con 2 FPGA il registro `pc` di `by_name.v` si può solo leggere, e il commento non lo diceva. **Corretto.**
3. BASSO: la sezione in cima non parlava dell'ultima unione. **Corretta.**

## Giro 7
**Revisore G**, nuovo, sulle correzioni del giro 6 e sui numeri. Ha rifatto `callers.py` sui file uniti e confrontato i numeri con i registri delle corse. **Pulito**: 0 critici, 0 alti, 0 medi.
1. BASSO: i circuiti `c1` e `c2` di `uvm-registers` non erano stati rifatti, e PicoRV32 aveva girato 1.000 cicli e non 3.000, senza dirlo. **Corretto:** `c1` e `c2` li ha rifatti lui, uguali; PicoRV32 rifatto con 3.000 cicli, uguale.
2. BASSO: la tabella in cima si fermava al giro 5. **Corretta.**

## Giro 8
**Revisore H**, nuovo, sulle correzioni del giro 7: nessun rilievo. **Pulito.** `prova_casi` girava ancora: il suo esito è stato scritto dopo.
