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
  (standard IEEE 1800, Verilator la offre con `--public-flat-rw`; non provato qui). Nella fase 1 il PicoRV32 aveva
  126 nomi "solo in Verilator" (`fase1/risultati/picorv32-fine-firmware.txt`): fra loro possono esserci fili (che
  `eval` ricalcola) ma anche registri che FNX-IR non ha (stato che la fotografia non contiene): da contare.
- **NON verificato:** che `vpi_put_value` su tutti i registri e le memorie, seguito da `eval`, dia a Verilator lo
  stesso stato di una corsa da 0 (prova B2 sotto); la dimensione di una fotografia del Rocket grande e di lr10; il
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
   ingressi dell'anello e si scrivono le onde solo per [N − W, N). Confronto con Verilator come A. Si misurano:
   byte di una fotografia (parole a 16 bit dello stato del modello: `Macchina.n_stato`), tempo per fotografia, e
   tempo del rigioco in funzione di N − s. K di partenza: 4.096 (STIMATO: rigioco al più K + W cicli).
2. **B2, rigioco in Verilator dalla nostra fotografia** (`fase2/debug/vl_rigioca.cpp` + una funzione nuova
   `vl_scrivi_stato` nella libreria del banco **della fase 2**: la fase 1 non si tocca; Verilator non si tocca): un
   modello Verilator con `--vpi --public-flat-rw --trace` riceve, prima del ciclo s, tutti i registri e le memorie
   della fotografia via `vpi_put_value` (nomi dalla `Mappa` della fase 1), fa `eval` e poi rigioca s..N con gli
   ingressi registrati, scrivendo la VCD di **tutti** i segnali per [N − W, N).
   - **Controllo:** la VCD del rigioco B2 si confronta con quella di una corsa intera di Verilator da 0 (stesso
     `vl_traccia.cpp` di A) su **tutti** i nomi della VCD, non solo registri e memorie: bit stretti (regola P1, due
     corse da 0 con x-assign 0 e 1), differenze attese 0. È la prova che i fili combinatori ricalcolati da Verilator
     dopo la nostra fotografia sono giusti.
   - **Stato che FNX-IR non ha:** prima del rigioco si elencano i registri e le memorie di Verilator (VPI) che la
     `Mappa` non copre; se fra loro c'è stato vero (non fili), il rigioco B2 può divergere: si scrive quanti sono e
     se il confronto passa lo stesso; se no, catena C.
3. **Chip:** PicoRV32 (N = 12.000) e Rocket piccolo (N = 10.000), W = 1.024, K = 4.096 e K = 1.024.

## 3. Prove (nessuna prova senza un errore che prenderebbe)
1. B1: fotografia presa al ciclo sbagliato (s − 1 dichiarata come s) → controllo delle uscite di A si ferma.
2. B1: anello degli ingressi corto di un ciclo (manca l'ingresso del ciclo s) → si ferma con un errore chiaro.
3. B2: un registro della fotografia non scritto in Verilator (saltato) → il confronto con la corsa da 0 si ferma
   (si sceglie un registro diverso da 0 che conta nella finestra, come la prova 2 di A).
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
B1 (fotografie, anello, rigioco da s, misure): 2 h; B2 (scrittura VPI nella libreria della fase 2, main con traccia,
controllo dei nomi senza fotografia, confronto su tutti i nomi): 3 h; prove dei guasti 1 h; corse 1 h; revisioni
2 h. Circa 9 h, a 0 €.
