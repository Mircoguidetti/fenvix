# Piano: registri, asserzioni e prove UVM (U3, U4, U5b) — versione 3, 25/12/2026

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-25-12-prossimi-lavori.md`, paragrafo 1. La versione 3 contiene le correzioni delle letture della versione 1 (`gstack/01`, `gstack/02`: 1 CRITICO, 4 ALTI, 3 MEDI, 2 BASSI) e della versione 2 (`gstack/03`, `gstack/04`: 0 CRITICI, 5 ALTI di cui 2 trovati da tutti e due, 2 MEDI, 1 BASSO).

## Cosa ha verificato / cosa NON ha verificato
- **Provato, UVM:** con UVM 2017-1.0 e 2020.3.2, Verilator 5.054 costruisce e fa girare un banco che scrive e legge un registro per nome sul chip. `force` da UVM sul chip si ferma se il segnale non è marcato `forceable`.
- **Provato, scrittura da fuori sul chip in Verilator:** la logica si ricalcola all'evento dopo, non nella stessa chiamata. Una scrittura subito dopo `@(posedge clk)` mescola valori vecchi e nuovi (`q` prende 41, vecchio, e `s` 70, nuovo): il motore non lo può rifare, quindi lì ci si ferma.
- **Provato, scritture chip contro motore (`deposit_check.py`):** PicoRV32, 142 registri e 1 memoria trovati per nome su 142 e 1; circa 9.000 scritture a caso, 3,8 milioni di parole confrontate. Restano in sola lettura `mem_wordsize`, e con 2 FPGA anche `decoded_rs1` e `decoded_rs2`; ognuno con il motivo.
- **Provato, `full_case`:** il chip vero lo mostra. Con i `full_case` tenuti tutti, `instr_jal` scritto a 0 dà `alu_out_q` 4 nel chip e 8 nel motore. Il convertitore ne ha bisogno di uno solo su tutti: gli altri si tolgono e la differenza sparisce.
- **Provato, primo confronto a caso:** 3 chip piccoli scritti apposta, uno anche con 2 FPGA: 2.000 cicli, da 1.335 a 1.806 scritture ciascuno, tutti i registri e le memorie letti due volte per ciclo, uguali a Verilator.
- **Provato, lettura in un `always @(posedge clk)` del banco:** sul chip Verilator può dare già il valore nuovo, perché non vede che la funzione C legge il registro. Da un processo (`initial`, `task`, classi UVM) dà quello vecchio. Il guscio dà sempre il vecchio, come dice lo standard.
- **NON verificato (si misura durante il lavoro):** Rocket; un banco UVM intero sul guscio; le asserzioni.

## 1. Accesso ai registri (U3)
1. **`uvm_hdl_fnx.cpp`**: le 6 funzioni `uvm_hdl_*`, solo con `svdpi.h`. Trovano il guscio dal percorso (prefisso più lungo) e il registro nella tabella dei nomi. Un errore è `UVM_ERROR` e ritorno 0; `force` e `release` fermano con `$fatal`. `fnx_uvm.sv` dice al C quanto è lungo `uvm_hdl_data_t`: un registro più lungo dà un messaggio, mai una scrittura oltre la fine (prove a 1024, 1025 e 2048 bit).
2. **Tabella dei nomi** in `guscio_TOP.cpp`, con `genera.py --backdoor` (senza l'opzione niente cambia). I nomi e gli intervalli dei bit, anche quelli della parola di una memoria (`[0:7]`, `[8:1]`), sono quelli che VPI dà sul chip.
3. **Quali registri si scrivono.** Due regole decise dal circuito, senza prove a caso: (a) il valore arriva all'indirizzo di una memoria che il compilatore può leggere un ciclo prima; (b) il valore arriva, subito o dopo dei cicli, al registro che sceglie un `case` di cui il convertitore tiene il `full_case`. Un registro che decide solo quale valore passa (la condizione di un `mux`) non conta: non può creare un valore nuovo. Il registro si trova dal punto esatto nell'albero di Verilator, modulo per modulo e per ogni istanza, non dal solo nome; se la scelta non è fatta di soli registri, non si scrive nessun registro. Poi la prova a caso chip contro motore, che ferma ogni altro registro con valori diversi. Chi non passa si legge e basta, e la scrittura dà il motivo.
4. **Quando.** Fra due fronti si legge e si scrive. Dopo il fronte e prima dell'aggiornamento: si legge il valore vecchio, come sul chip; la scrittura dà un messaggio, sia prima sia dopo l'`always` del guscio. Una scrittura nello stesso istante del fronte ma prima che il clock salga non si riconosce quando arriva: se il fronte viene nello stesso istante, la simulazione si ferma con un messaggio.
5. **Dopo una scrittura** il guscio rimette le uscite a registro e le copie: la logica G3 si ricalcola da sola.

**Una prova di errore per ogni messaggio:** nome sconosciuto, filo, registro tolto, memoria scritta, memoria intera, indice fuori, bit fuori, più di un pezzo, X, Z, troppo largo, scrittura al fronte (prima e dopo l'`always`, e nello stesso istante ma prima che il clock salga), registro in sola lettura per ognuno dei tre motivi, `force`, `release`, `release_and_read`, percorso vuoto, percorso fuori dal chip, `fnx_uvm.sv` mancante.

## 2. Asserzioni (U4)
`list_binds.py` legge l'albero di Verilator di chip più banco e trova:
- ogni `bind` nel chip. Se il modulo legato prende solo porte del chip di cima e dentro non ha riferimenti gerarchici, **resta**; se no va nell'elenco con il motivo, e la copia del banco esce senza quel `bind`;
- ogni altro riferimento gerarchico dal banco dentro il chip: va nell'elenco e **resta un errore** di costruzione, non si toglie niente in silenzio.
Un `bind` che lo strumento non sa togliere (dentro una macro) ferma con un messaggio. Prove: asserzioni sulle porte che passano e che falliscono, stesse righe su chip e guscio; ogni forma di `bind` non ammessa; l'elenco confrontato con quello atteso.

## 3. Prove UVM dei casi di G3 (U5b)
Un test UVM per ognuna delle 53 righe di `cases/g3/cases.txt` e uno per ogni limite scritto in `RISULTATI-g3.md`. Un gruppo per ogni insieme di opzioni di Verilator (nessuna, `--public-flat-rw`, `-fno-dfg`, `--no-assert`, `-Wall`, `--no-timing`); mai due moduli con lo stesso nome nella stessa costruzione (`mix`, `k` e `a` ci sono due volte), e un nome doppio è un errore. Uno script controlla la tabella caso → test → costruzione: una riga senza test è un errore. Se UVM non si costruisce con un'opzione (`--no-timing` toglie i ritardi, che UVM usa), si scrive con la prova. I casi in cui si ferma `genera.py` girano in UVM sul chip, e si controlla il messaggio.

## 4. Confronto a caso
Stesso banco su chip e guscio: registri, nomi, pezzi, valori e momenti a caso; a ogni ciclo si leggono tutti i registri, le parole di memoria e le uscite. PicoRV32 con 1 e 2 FPGA, Rocket piccolo. Il chip gira due volte con la X a 0 e a 1, e si confrontano i bit dove le due corse sono uguali; la percentuale di bit confrontati va nel risultato.

## 5. Guasti messi apposta
Copie non rimesse; uscite non rimesse; lettura del valore nuovo nella finestra; scrittura nella finestra accettata; indice di memoria rovesciato; bit rovesciati; regola (a) tolta, con una memoria che si riempie solo dietro una chiave di 32 bit; regola (b) tolta, e ridotta al solo registro che sceglie; fermata nello stesso istante tolta; intervallo della parola di memoria sbagliato; limite di larghezza tolto; `bind` non elencato. Ognuno deve essere visto.

## 6. Chiusura
P0 e P1; `rifai_g12.sh` a pezzi; gstack `review` intero e revisore esterno sul codice, fino a zero critici e alti.

## Limiti già noti
Solo nel modello C++: su una FPGA vera scrivere un registro da fuori non è previsto. Le memorie non si scrivono (manca la funzione nel modello, file di un altro lavoro). Un registro con una differenza rara può sfuggire alla prova a caso: le regole (a) e (b) coprono le due cause conosciute.

**Uscita letta nello stesso istante della scrittura:** il guscio dà già il valore nuovo, il chip in Verilator ancora quello vecchio fino all'evento dopo (`z` 99 contro 14; un'unità dopo sono uguali). Lo standard dà il nuovo. Non c'è modo di dare un messaggio, perché leggere una porta non chiama nessuna funzione.
