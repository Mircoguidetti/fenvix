# Piano T10 parte B: fotografie periodiche e rigioco anche in Verilator (17/12/2026)

Piano da far passare da gstack `plan-eng-review` e dal revisore esterno prima del codice. Base: `PROGETTO-fase2.md`
§T10 ("poi l'alternativa B, con un suo piano"), `debug-e-luce/memo-debug-v4.md` §3 (alternativa B) e la parte A fatta
(`DEBUG-A.md`, codice `lab/rtl-fpga/fase2/debug/debug_a.py`).

## Cosa ha verificato / cosa NON ha verificato
- **Verificato (MISURATO, 17/12, `risultati/debug-a.txt`):** la parte A funziona: fotografia dal modello C++,
  ripartenza dell'interprete, rigioco di 1.024 cicli, VCD uguale a Verilator sui bit stretti (PicoRV32 2,3 M
  bit-ciclo stretti, 0 differenze; Rocket piccolo uguale) e 5 guasti presi.
- **Verificato (lettura del codice):** il modello VPI della fase 1 (`fase1/banco/vlib.cpp`, `--vpi --public-flat-rw`)
  legge tutti i registri e le memorie per nome (`vl_stato`); scrivere con `vpi_put_value` è la stessa interfaccia VPI
  (standard IEEE 1800, Verilator la offre con `--public-flat-rw`; provata dai revisori, sotto). Nella fase 1 il PicoRV32 aveva
  126 nomi "solo in Verilator" (`fase1/risultati/picorv32-fine-firmware.txt`): fra loro possono esserci fili (che
  `eval` ricalcola) ma anche registri che FNX-IR non ha (stato che la fotografia non contiene): da contare.
- **Verificato (MISURATO dai revisori della plan-eng-review e del giro esterno, 17/12, `/tmp/per_t10b/`,
  `/tmp/ext_t10b/`, Verilator non modificato):** su PicoRV32 un modello nuovo con `--vpi --public-flat-rw --trace` che
  riceve con `vpi_put_value` solo i 142 registri e la memoria della `Mappa` a s = 8.192, 10.240 o 10.976, e poi
  rigioca fino a 12.000, scrive una VCD identica byte per byte alla corsa da 0 (fili compresi; i 126 nomi "solo in
  Verilator" non servono). Sul Rocket piccolo, scrivendo solo i 743 nomi della `Mappa` (la `Mappa` salta i 17
  registri `interno`, `fase1/banco/confronto.py:45-46`): a s = 8.192 resta diverso solo il ciclo s (3 registri
  `_RW0_raddr_d0`, bit stretti); a s = 8.057 e 8.106 il rigioco diverge fino a N (1.642 e 5.175 valori diversi, somme su 44 cicli presi a campione).
  Gli `interno` hanno un nome Verilator, con una regola fissa: FNX-IR `<mem>_rwN_{ind,en,modo}_d0` →
  `<mem>_ext._RW0_{raddr,ren,rmode}_d0`, `<mem>_rN_{ind,en}_d0` → `<mem>_ext._R0_{addr,en}_d0` (N è il numero di riga del FIRRTL, una porta per memoria nel Rocket
  piccolo; tutti i 17 controllati valore per valore contro Verilator su 10.000 cicli con il modello C++: 0 diversi;
  la dcache vale qualcosa in 2.082 cicli, i 2 della mmio e i 5 `rmode` valgono sempre 0 e si controllano solo per
  nome, larghezza e lettura di `converti.py`/`rocket.sv`, revisori del giro 3); scrivendo anche quelli le differenze vanno a 0, anche con la fotografia vera del modello C++ a s = 8.242 e
  8.304 (`/tmp/per_t10b2/`, `/tmp/per_t10b3/`). Un registro saltato si vede nella finestra [N - W, N) (PicoRV32, s = 10.240) solo in 8 casi su 142, da s in
  38 su 142 (i 104 mai visti valgono 0).
- **NON verificato:** la dimensione di una fotografia del Rocket grande e di lr10; il
  costo di una fotografia nel motore vero (fase 3).

## 1. Cosa aggiunge a A
A rilancia il test dall'inizio fino a N − W. B salva lo stato **ogni K cicli** durante la corsa e tiene gli ingressi
degli ultimi K + W cicli, così il rigioco parte dalla fotografia più vicina prima di N − W, senza rilanciare. In più
prova a rigiocare **in Verilator** partendo dalla nostra fotografia: così il cliente vede tutti i fili col nome di
Verilator (anche quelli combinatori, che FNX-IR non nomina: `memo-debug-v4.md`, "Nomi dei fili").

## 2. Come
1. **B1, fotografie periodiche nel modello C++** (`fase2/debug/debug_b.py`, che riusa `debug_a.py`): durante la corsa
   del modello, ogni K cicli si tiene lo stato (registri e memorie per nome, come A) in una coda delle ultime 2
   fotografie, e gli ingressi in un anello degli ultimi K + W cicli. Al ciclo N (fine della corsa o "errore") si
   prende la fotografia più recente a un ciclo s ≤ N − W, si riparte l'interprete da s, si rigiocano s..N con gli
   ingressi dell'anello (e le uscite del modello di [s, N) in un secondo anello, per il controllo delle uscite di A a
   ogni ciclo) e si scrivono le onde per [s, N). Vincolo: K ≥ W (con la coda di 2 fotografie, se K < W può non
   esserci una fotografia valida; il programma lo controlla all'avvio). Confronto con Verilator come A. Si misurano:
   byte di una fotografia (parole a 16 bit dello stato del modello: `Macchina.n_stato`), tempo per fotografia, e
   tempo del rigioco in funzione di N − s. K di partenza: 4.096 (STIMATO: rigioco al più K + W cicli).
2. **B2, rigioco in Verilator dalla nostra fotografia** (`fase2/debug/vl_rigioca.cpp`, con le scritture VPI dentro
   lo stesso file, circa 15 righe: la libreria della fase 1 non si tocca e non si copia; Verilator non si tocca): un
   modello Verilator con `--vpi --public-flat-rw --trace --trace-max-array 100000 --trace-max-width 0
   --trace-underscore` (le opzioni di traccia di A: senza `--trace-underscore` i `_RW0_*_d0` spariscono) riceve, prima del ciclo s, tutti i registri e le memorie
   della fotografia via `vpi_put_value` (nomi dalla `Mappa` della fase 1), fa `eval` e poi rigioca s..N con gli
   ingressi registrati, scrivendo la VCD di **tutti** i segnali per [s, N). I 17 registri `interno` del Rocket piccolo non hanno nome
   Verilator nella `Mappa`: si scrivono con la regola di nome sopra (circa 10 righe, errore se un nome manca o se
   la larghezza non torna, o se due `interno` vanno sullo stesso nome Verilator).
   - **Controllo:** la VCD del rigioco B2 si confronta con quella di una corsa intera di Verilator da 0 (stesso
     `vl_traccia.cpp` di A, con la traccia aperta a s invece che a N − W) su **tutti** i nomi della VCD e su **tutti**
     i cicli [s, N), non solo la finestra: bit stretti (regola P1, due corse da 0 con x-assign 0 e 1), differenze
     attese 0. Nomi mai stretti: per i nomi con nome FNX-IR le regole (a)/(b) di A; i fili senza nome FNX-IR mai
     stretti si contano e si elencano con la loro quota, ma non fermano la prova (sul Rocket piccolo 70 di loro non
     passano la (b) per costruzione, per esempio un filo che nega un registro X: MISURATO dai revisori del giro 2). È la prova che i fili combinatori ricalcolati da Verilator
     dopo la nostra fotografia sono giusti.
   - **Stato che FNX-IR non ha:** non serve una regola per separare registri e fili (VPI dà `vpiReg` a entrambi):
     il controllo è il confronto di tutti i nomi su tutti i cicli da s; se diverge, si scrive quali nomi e si passa
     alla catena C.
3. **Chip:** PicoRV32 (N = 12.000) e Rocket piccolo (N = 10.000), W = 1.024, K = 4.096 e K = 1.024; in più una
   corsa con s = N − W, dove un errore non ha cicli per svanire: PicoRV32 con K = 1.024 e N = 12.288 (s = 11.264);
   e una corsa sul Rocket piccolo con s = 8.242 (fotografia a un ciclo scelto, opzione di prova), dove 8 `interno`
   (anche della dcache) valgono qualcosa e senza di loro il rigioco diverge. La coda parte con lo stato iniziale del
   modello (ciclo 0, preso prima del primo Vcycle: serve quando N < 2K). Un nome presente in una sola delle due VCD
   ferma la prova (copertura, come A).

## 3. Prove (nessuna prova senza un errore che prenderebbe)
1. B1: fotografia presa al ciclo sbagliato (s − 1 dichiarata come s) → controllo delle uscite di A si ferma.
2. B1: anello degli ingressi corto di un ciclo (manca l'ingresso del ciclo s) → si ferma con un errore chiaro.
3. B2: un registro della fotografia non scritto in Verilator (saltato) → il confronto con la corsa da 0 si ferma
   ripetuto su **tutti** i registri con valore diverso da 0 alla fotografia (PicoRV32, s = 10.240): il confronto
   da s deve fermarsi per ognuno (i registri a 0 non si possono vedere, il modello nuovo parte da 0: si scrive quanti);
   la stessa prova sul Rocket piccolo, s = 8.242, sugli 8 registri `interno` diversi da 0.
6. B1/B2, con K = 1.024 (con K = 4.096 la scelta sbagliata dà lo stesso s): scelta della fotografia sbagliata (la più recente anche se s > N − W) → si ferma il controllo s ≤ N − W,
   scritto nel programma; ogni corsa scrive anche s atteso e s preso.
4. B2: una memoria scritta con l'indice rovesciato → si ferma (prova che la funzione di indice della `Mappa` è usata).
5. B2: VCD del rigioco spostata di un ciclo → si ferma (come A).

## 4. Rischi e catena (tutte a 0 €)
- `vpi_put_value` non scrive le memorie o i registri dopo l'appiattimento di Verilator: B si scrive la fotografia in
  un file di stato e lo si carica con le funzioni `VerilatedSave/VerilatedRestore` di Verilator (`--savable`), solo
  se il formato si può produrre senza modificare Verilator (memo v4: non verificato); C rigioco solo nell'interprete
  (B1, come A), fili combinatori senza nome come oggi.
- Stato di Verilator senza nome in FNX-IR: C come sopra, e si scrive quali nomi mancano.
- Memoria: le fotografie del Rocket grande sono piccole rispetto al modello (848.008 bit di memorie, MISURATO in
  `PROGETTO-fase2.md`): nessun rischio qui.

## 5. Stima (da senior, STIMATO)
B1 (fotografie, anello, rigioco da s, misure): 2 h; B2 (scrittura VPI nel main, regola di nome degli `interno`, main con traccia,
controllo dei nomi senza fotografia, confronto su tutti i nomi): 3 h; prove dei guasti 1,5 h (prova 3 su tutti i registri);
corse 1,5 h (in più il Rocket a s = 8.242); revisioni 2 h. Circa 10,5 h, a 0 €.

## 6. Plan-eng-review giro 1 e revisore esterno giro 1
plan-eng-review (completa, prove in `/tmp/per_t10b/`): NON PULITO, 1 ALTO, 4 BASSO; revisore esterno: PULITO,
2 MEDIO, 2 BASSO. Corretti tutti: confronto su [s, N) e corsa con s = N − W (ALTO); prova 3 su tutti i registri;
vincolo K ≥ W; anello delle uscite; scritture VPI nel main (niente libreria nuova); `interno` del Rocket scritti
come non scrivibili, con la misura; nessuna regola registri/fili, conta il confronto; regola (b) per i fili senza
nome FNX-IR; il caso "Rocket con s = N − W" non c'è (con N = 10.000 i due K danno s = 8.192): coperto dalla corsa
PicoRV32 con s = N − W.

## 7. Plan-eng-review giro 2 e revisore esterno giro 2: NON PULITI (2 ALTO comuni), corretti
1. ALTO: i 17 `interno` del Rocket hanno un nome Verilator e vanno scritti (senza, il rigioco diverge a s = 8.106 e
   a s = 8.192 il controllo si ferma al ciclo s) → regola di nome, corsa a s = 8.106, prova 3 anche sugli `interno`.
2. ALTO: la regola (b) per i fili senza nome FNX-IR dà falsi allarmi sul Rocket (70 fili) → si contano, non fermano.
3. BASSO: stima allineata (niente libreria nuova); fotografia del ciclo 0 nella coda.

## 8. Plan-eng-review giro 3 e revisore esterno giro 3: PULITI
plan-eng-review PULITO (2 BASSO); revisore esterno PULITO (1 MEDIO, 3 BASSO). Corretti: controllo s ≤ N − W e prova 6
(MEDIO); opzioni di traccia complete; corsa del Rocket a s = 8.242 (dcache non a 0); sezione "Verificato" aggiornata
(17 `interno` controllati valore per valore, fotografia vera del modello); campioni dei 1.642/5.175 dichiarati;
errore se due `interno` vanno sullo stesso nome; stato iniziale nella coda; nome in una sola VCD ferma la prova.
Queste correzioni ripassano da un revisore nuovo.
Revisore esterno nuovo sulle correzioni (giro 4): PULITO, 2 BASSO (stima con 8.106 invece di 8.242; corsa della
prova 6 non detta, con K = 4.096 la prova non può fermarsi): corretti. Piano approvato per il codice.

## 9. Risultati (MISURATO, 17/12/2026, `lab/rtl-fpga/fase2/risultati/debug-b.txt`)
Codice: `lab/rtl-fpga/fase2/debug/debug_b.py` (riusa `debug_a.py`), `vl_rigioca.cpp`, `test/test_debug_b.py`.

| corsa | s (atteso) | cicli rigiocati | B1: bit-ciclo stretti, diversi | B2: nomi (senza nome FNX-IR), bit-ciclo stretti, diversi |
|---|---|---|---|---|
| PicoRV32, N 12.000, K 4.096 | 8.192 (8.192) | 3.808 | 8.284.582, 0 | 327 (135), 14.430.345, 0 |
| PicoRV32, N 12.000, K 1.024 | 10.240 (10.240) | 1.760 | 3.829.749, 0 | 327 (135), 6.670.375, 0 |
| PicoRV32, N 12.288, K 1.024 (s = N − W) | 11.264 (11.264) | 1.024 | 2.229.087, 0 | 327 (135), 3.883.140, 0 |
| Rocket piccolo, N 10.000, K 4.096 | 8.192 (8.192) | 1.808 | 15.147.424, 0 | 14.817 (8.245), 91.633.556, 0 |
| Rocket piccolo, N 10.000, K 1.024 | 8.192 (8.192) | 1.808 | 15.147.424, 0 | 14.817 (8.245), 91.633.556, 0 |
| Rocket piccolo, s fisso 8.242 | 8.242 (8.242) | 1.758 | 14.728.524, 0 | 14.817 (8.245), 89.099.876, 0 |

- B2: il modello Verilator nuovo, che riceve solo la nostra fotografia (nomi della `Mappa` più i 17 `interno` del
  Rocket con la regola di nome), dà gli stessi valori della corsa da 0 su tutti i bit stretti di tutti i nomi della
  VCD (fili combinatori compresi) e su tutti i cicli da s. Fili senza nome FNX-IR mai stretti: 12 sul PicoRV32,
  1.633 sul Rocket piccolo (contati, non fermano, §2).
- Fotografia del modello: 266 parole da 16 bit (532 byte) sul PicoRV32 (la memoria da 64 KiB del PicoRV32 sta nel
  banco, non nel chip: con gli ingressi registrati il rigioco non la usa), 13.785 parole (27.570 byte) sul Rocket
  piccolo; rigioco nell'interprete 0,1-0,4 s (PicoRV32) e circa 4 s (Rocket piccolo) per 1.000-3.800 cicli.
  Le parole sono `Macchina.n_stato`, che conta registri, memorie e anche le uscite (stesso buffer): è un tetto
  della fotografia, non la sola parte di stato. Tempo per fotografia: misurata solo la copia in Python (al più
  0,1 ms, MISURATO); la lettura dello stato dal modello C++ avviene a ogni ciclo dentro `vcycle` e non è misurata
  a parte, quindi il costo vero di una fotografia non è misurato (vedi NON verificato).
- Fotografia del ciclo 0 (`--s 0`): corsa in più sul PicoRV32 (N 3.000, K 4.096), aggiunta dopo la revisione:
  passata; B1 6.455.003 bit-ciclo stretti, 0 diversi; B2 11.299.549, 0 diversi, 10 fili senza nome FNX-IR mai
  stretti (MISURATO, `risultati/debug-b.txt`). Con `--s S` l'anello tiene tutti i cicli da S a N, quindi S può
  essere qualunque ciclo con S ≤ N − W.
- La corsa Rocket piccolo è stata rifatta il 17/12 con la stampa intera: stessi esiti (tutte passate, prova 3 8/8),
  e il file dei risultati ha la lista completa dei 1.633 fili mai stretti.
- Prove dei guasti (§3), tutte fermate: fotografia s − 1 (uscite diverse al ciclo 10.242); anello corto (errore
  chiaro); memoria `cpuregs` con indice rovesciato (155.494 valori diversi); VCD spostata (32.469); scelta della
  fotografia sbagliata (controllo s ≤ N − W); prova 3: 38 registri su 38 diversi da 0 presi sul PicoRV32 (104 a 0),
  8 `interno` su 8 sul Rocket piccolo (9 a 0).
- **NON verificato:** Rocket grande (non nel piano); che GTKWave apra le onde; costo di una fotografia nel motore
  vero (fase 3).
