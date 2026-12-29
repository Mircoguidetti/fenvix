# Codice, giro 2: revisore esterno nuovo (28/12/2026)

Un'altra istanza di Claude, con solo i file e la domanda.

# Revisione esterna del codice, giro 2: programma host, memorie da file e a pezzi (base cb017864, HEAD b8fb26b3)

**Voti: CRITICO 0, ALTO 0, MEDIO 0, BASSO 5. Verdetto: PULITO.**

Il programma C carica giusti tutti i programmi validi che ho provato (104, 105, pezzi, 1-8 FPGA). Per `isa` 4 e 5 le parole sono le stesse di prima, nello stesso ordine. Nessuna prova esistente è stata indebolita. Quattro dei cinque rilievi riguardano testi, uno i documenti malformati accettati.

## Rilievi provati
1. **BASSO, `docs/rtl-fpga/host-memories/RISULTATI.md:28` (riga 6): "Ogni cambio possibile sulle righe toccate del nucleo: 63, di cui 62 visti".** Il 63 è un'altra cosa.
   - `owners_faults.py --host` mette in testa la lista fissa `faults.targeted()`, poi i cambi sulle righe nuove. Contati con le stesse funzioni (`review2b-tmp/count.py`): `targeted 29 on changed lines 1 | automatic on changed lines 34`. Quindi i cambi possibili sulle righe toccate sono 34, più 29 guasti fissi, 28 dei quali su righe non toccate.
   - Il registro dice `63 faults, {'caught': 61, 'does not finish': 1, 'known': 1}`. Il 62° "visto" è `does not finish state.c:447`, una riga che il diff non tocca (in `state.c` cambia solo la 301).
2. **BASSO, `RISULTATI.md:5` e `:24` (riga 2): "programmi di oggi", 70,6 milioni di parole.** La prova citata, `host-lane/same.py`, parte solo da programmi `isa` 4: la sua prima riga dice "a program without the lane, on a machine without the lane", e usa solo `programs.dense`. Nessuna prova del repo confronta `isa` 5 con la libreria di partenza.
   - La frase però è vera. L'ho provato io (`cmp5.py`, stesse prove con le due librerie): 1.504 casi da programmi `isa` 5, 425 caricati, 23.438.232 parole nello stesso ordine, 0 differenze. Cambia solo il testo di 7 rifiuti su `isa`. Basta scrivere "senza corsia", o aggiungere la prova.
3. **BASSO, `RISULTATI.md:27` (riga 5): "Una parola cambiata apposta nel riferimento".** `big.py:127-130` (`--lie`) cambia l'immagine data alla libreria, non il riferimento. L'errore è visto rileggendo la memoria dopo il caricamento, prima di qualsiasi confronto con Verilator: `BAD host opening 2 105 {... "errors": ["A: at the load opening.mem is not its file"]}`, uguale con `first` e `last`.
   - Ho cambiato io un bit nel riferimento vero (`B.trace.json`, ultima parola): è visto, `B: after cycle 199: opening.mem[131071] e31e172801e2af193a8, Verilator e31e172801e2af193a9`. La prova è buona, la frase no.
4. **BASSO, `runtime-host/src/program.c:312` (`one_image`) e `:231` (`cut_memory`): documenti che il contratto rifiuta e il C carica.** Nelle immagini il C guarda solo `words` e `path`. Accetta `format`, `lsb`, `start`, `end`, `sha256` mancanti o sbagliati (ISA.md §8.1 li elenca; `modello_v4.py` li rifiuta), e chiavi in più nelle immagini, nei pezzi, nelle memorie a pezzi e nei `derivati`.
   - Prova: `fz.py`, 2.369 casi, 453 rifiutati da Python e accettati dal C, tutti di questo tipo. Esempio: `image field missing | wrong ErroreV4 ... fields missing or unknown | good`.
   - Nessuna parola caricata è sbagliata. Il nucleo faceva già così con 104, ma prima `host-v4` rifiutava tutto. `host-v4/README.md` elenca solo dove il nostro è più severo. Rimedio: controllarli, o scriverlo.
5. **BASSO, `.github/workflows/host-memories.yml:2` e `:13`: "at most 3 together (4 with one left from another start)".** Il gruppo ora è `host-memories-${{ github.sha }}`: due push hanno gruppi diversi e non si aspettano, quindi sono 3 macchine per ogni push (6 con due). Prima (`group: host-memories`) il limite c'era. Nessun costo: il repo è pubblico e le macchine sono standard.

## Che cosa ho provato a rompere
| Prova mia | Risultato |
| --- | --- |
| `fz.py`: 26 tipi di cambi su pezzi, immagini, larghezze, `W`, corsia, contro i modelli Python; e ogni parola finale delle memorie | nessun programma valido rifiutato; 0 valori sbagliati; differenze solo del rilievo 4 |
| `dz.py`: registri derivati dopo le immagini, 104 e 105, anche con memorie a pezzi e coni cambiati, contro `derived.values` | 344 valori giusti, 0 sbagliati; più 89 con ASan e UBSan |
| `wide.py`: memorie con banchi veri (fino a 32.768) e fino a 8 FPGA, 1-5 fette: caricamento, letture e depositi a cavallo dei banchi, altra immagine, fotografia, ripristino | 16 su 16; 5 su 5 con ASan e UBSan |
| `cmp5.py`: `isa` 4 e 5, libreria vecchia contro nuova | 1.808 casi, 26.357.954 parole uguali in ordine |
| `filled.py runs8`, semi miei | 100 sequenze, 186 programmi su 4-8 FPGA: RIGHT |
| `filled.py cl5 --often dead_state`, CL intera, semi miei | 6 sequenze: RIGHT |
| `big.py opening`, 2 FPGA, 105, 200 cicli, contro Verilator | RIGHT |

## Numeri di RISULTATI.md contro i registri
Tornano: 4.084 = 1.846 + 2.238; 692 su FPGA diverse; 5.200 programmi e 70.619.594 parole, 14 testi; 8.000 sequenze su 1-3 FPGA; 380 sulla CL (100 e 120); 16 corse da 3.000 cicli; 1.486-2.310 chiamate; 17 + 131 e 64 guasti (i due mancati nel primo lancio sono visti nel secondo, e mancavano anche alla partenza); 93 su 93; 14 prove e 19 file; 50 passi e 35 guasti; ASan. `reset`, `pico`, `credits`, `map` non sono nei registri di GitHub: li ho visti giusti in `scratch/rest.log`. Le 4.000 sequenze di `runs8` erano ancora in corso.

## Prove esistenti
Lette tutte le righe tolte. I due guasti e le attese di rifiuto tolti riguardano il rifiuto che ora non c'è più. I controlli sul caricatore Python sono tornati (93 su 93). Il cambio in `cl.cpp` rende la prova più severa.

## Workflow
Parte solo con un push su `claude/project-thread-08j99f` che cambia `memories.txt`; `contents: read`, nessun segreto, `persist-credentials: false`, solo `ubuntu-24.04`, tempi massimi messi. Nessun rilievo di sicurezza. Nessuna chiave trovata nel diff con una ricerca per i formati più comuni.

## Non provato
Le prove lunghe per intero (ho letto i registri), i guasti rifatti uno per uno, `opening`, `pieces` e `lines` rifatti qui, la F2 vera. Una mia prima corsa di `runs8` da 400 sequenze con un processo non aveva dato risultati dopo circa 500 s; rifatta con 100.

## Che cosa si è fatto dei rilievi
Frasi di `RISULTATI.md` corrette; `same5.py` confronta i programmi con la corsia con la versione di prima; il workflow ha di nuovo un gruppo solo, quindi al più 4 macchine anche fra due lanci; quello che la libreria accetta e Python no è scritto in `host-v4/README.md`.
