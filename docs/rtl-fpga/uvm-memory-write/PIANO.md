# Scrivere una memoria per nome, e il reset già acceso: piano, versione 2 (26/12/2026)

Incarico: `docs/rtl-fpga/lavori-lanciabili/CONTROLLO-26-12-sera-uvm.md`, paragrafo 3 (file permessi, trappole, 9 prove). Le regole di quel paragrafo valgono tutte; qui c'è solo come.

## Cosa ha verificato / cosa NON ha verificato
- **Letto:** `motore.cpp` (fase 2), `nomi.cpp`, `guscio_comune.cpp`, `genera.py` (il guscio), `cone.py`, `deposit_check.py/.cpp`, `multi_clock.py`, `anticipa.py`, `derived.py`, `compila_fpga.py`, `abbassa.py`, `converti2.py`, le prove di `uvm-registers/`, `multi-clock-wrapper/`, `memory-images/proofs/uvm.py`.
- **Controllato:** nessun ramo aperto del repository cambia `fase2/modello/`, `g1-g2/`, `multi-clock-wrapper/`, `uvm-registers/` o `n5-clock/` (26/12, 13:05 UTC).
- **NON verificato:** tutto quello che segue è da provare; gli esiti staranno in `RISULTATI.md`.

## A. La memoria per nome
1. **Motore** (`fase2/modello/motore.cpp`): una funzione nuova, `fnxm_scrivi_m(m, memoria, voce, parole)`. Usa `Memoria::dove`, quindi vale anche per le memorie divise. Rifiuta indice, voce e bit sopra la larghezza. Nient'altro cambia.
2. **Nomi** (`nomi.cpp`): `fnxn_scrivi` resta com'è e rifiuta sempre le memorie. Nuove:
   - `fnxn_scrivi_parola(n, m, i, voce, parole)`: rifiuta una memoria riempita da file, e ogni memoria di un programma versione 101 con letture anticipate;
   - `fnxn_early(n, testo)`: dà i coni degli indirizzi delle letture anticipate. Se il programma ha registri `anticipa/...` e i coni non ci sono o non li coprono tutti, la scrittura è rifiutata.
3. **Letture anticipate.** Il registro `anticipa/N` vale sempre M[A], con A calcolato dai registri di adesso. Dopo la scrittura si ricalcolano **tutti**, nell'ordine del circuito (una lettura può stare nell'indirizzo di un'altra), e si scrivono nel motore con le loro copie. **Prima** di scrivere si ricalcolano con la memoria di adesso e si confrontano con quelli del motore: se sono diversi la scrittura si ferma con un messaggio. Così un errore del calcolo non resta in silenzio.
   - I coni li fa `derived.cones` sul circuito che `anticipa.py` ha ricevuto (dopo `catene_mux`), in un file nuovo `g1-g2/early_reads.py`. Prova che è lo stesso circuito: `anticipa` rifatta con le stesse letture deve dare, carattere per carattere, il circuito compilato (`info['fnx']`). Se no `genera.py` si ferma.
   - Il calcolo in C++ copre tutte le operazioni di `ops.py` a ogni larghezza; si confronta con `ops.py` su casi a caso.
   - I registri con reset asincrono non possono stare in quei coni: si leggono solo come `mux(E, V, q)`, ed E dipende da un ingresso.
   - La regola sui registri che danno l'indirizzo (oggi non si scrivono) non cambia.
4. **Copia della memoria nel guscio** (`cone.py`: una memoria letta dalla logica delle uscite ha una copia in SystemVerilog). Il guscio esporta una funzione che scrive quella parola nella copia; si chiama solo se la memoria ha una copia. Poi `refresh`, come per i registri.
5. **Quali memorie si scrivono** (`deposit_check`): come per i registri. No se il suo contenuto può arrivare alla scelta di un `case` con `full_case` tenuto (`_behind` già passa dalle memorie: ora le elenca). Avviso se può arrivare a un indice che esce. In più la prova a caso scrive anche le memorie: voce a caso o l'ultima usata, nel chip due volte e nel motore, poi confronto di tutto. La tabella non chiude una memoria riempita da file: la rifiuta la scrittura, con il messaggio (`memory-images/proofs/uvm.py` conta le righe chiuse).
6. **Momento:** le stesse regole dei registri. Fra il fronte e le `<=`: messaggio. Nello stesso istante di un fronte dopo: la simulazione si ferma. Memoria intera, indice fuori, X e Z: messaggio, come oggi.

## B. Il reset già acceso
La forma a un orologio legge un registro con reset asincrono come `mux(E, V, q)`: E dice "il reset è arrivato".
- **Attivo basso che scende prima del primo fronte** (`falls_early`, `n1`). Oggi E è 0 al primo passo e il motore leggerebbe il valore iniziale; il chip è già a V. Si scrive V nel motore, nei registri di quel reset, subito prima del primo passo (`fnxg_reset`, che oggi c'è solo con `--backdoor`).
- **Attivo alto a 1 dalla dichiarazione** (`declared_1`, `l`). Il chip non vede un fronte: legge il valore iniziale finché il clock non arriva. Il motore ha E = `rst` e leggerebbe V. Per questi reset E diventa come quello dell'attivo basso: `rst` e non `rst` al passo prima, con "prima" che parte da 1. Se il fronte c'è stato prima del primo passo, si scrive V come sopra. Dal secondo passo in poi le due forme di E danno gli stessi valori: se `rst` era già 1 al passo prima e non è cambiato, il registro contiene già V, o il valore iniziale se il suo clock non è ancora arrivato, che è quello del chip; se è cambiato due volte, il guscio si ferma già oggi.
- **Solo dove serve:** il cambio di E si fa per un reset attivo alto con almeno un registro con V diverso dal valore iniziale. Gli altri programmi restano identici. Per quelli cambia il programma del motore (un registro da 1 bit e due operazioni per reset): costo misurato e scritto.
- **Restano fermate:** reset dato e tolto prima del primo fronte (tutti e due i versi), reset che sale insieme al fronte, impulsi, e tutte le altre. La memoria azzerata da un reset asincrono resta una fermata di `genera.py`.
- Scartata: tenere il programma com'è e calcolare i primi passi fuori dal motore. Sarebbe un secondo simulatore da provare, per lo stesso risultato.

## C. Prove
Cartella `lab/rtl-fpga/uvm-memory-write/`. Il numero è quello del foglio.
1. `random_memory.py`: stesso banco a caso su chip e guscio, scritture di parole, bit e fette di memorie, mescolate con quelle dei registri; dopo ogni scrittura tutte le memorie rilette. PicoRV32 con 1 e 2 FPGA, Rocket piccolo, `dev`.
2. `load_program/`: PicoRV32 con la sua memoria dentro; un test UVM carica per nome un programma, toglie il reset, lo fa girare e controlla il risultato. Stesse righe sul chip e sul guscio, con 1 e 2 FPGA; poi un secondo programma caricato a metà.
3. Prove dirette sulla parola che il chip legge o scrive in quel ciclo, prima e dopo il fronte, e nei momenti vietati.
4. `by_name.v` (memoria divisa) e chip con letture anticipate, anche in catena, con memorie piccole, così l'indirizzo cade spesso sulla parola scritta.
5. Chip a caso con più orologi, reset asincrono e memorie scritte per nome.
6. `prova_forms.py` con le quattro righe cambiate, `prova_orders.py`, `fuzz_multi.py` con i reset che partono accesi.
7. Tutti i chip di `prova_same.py` senza `--backdoor` e poi con; più i chip con reset asincrono, prima e dopo: l'elenco delle righe diverse.
8. Guasti messi apposta in ogni pezzo nuovo; `rifai_g12.sh`, `rifai_uvm.sh`, le prove di `multi-clock-wrapper/`, e le tre degli altri lavori, non cambiate. `opening.py --scan` prima e dopo.
9. gstack `review` completa e revisore esterno nuovo a ogni giro.

## Ordine
Motore e nomi, poi `early_reads.py`, il guscio, `deposit_check`, le due forme di reset, le prove brevi, la revisione, e solo sul codice fermo le prove lunghe a gruppi.

## Versione 2, dopo la revisione del piano (gstack/01 e 02: 0 critici, 0 alti)
- **Forme di reset:** quelle che cambiano in `prova_forms.py` sono 7, non 4: anche `n4`, `o1`, `o3`, per la stessa causa (deciso da Claude, da rivedere).
- **E cambia sul FNX-IR v2, prima di `abbassa.py`**: solo lì `R al fronte del clock dà V` resta nel valore successivo quando E non è R.
- **Eccezione alla prova 7:** i chip con un reset attivo alto con un registro che non parte da V hanno un programma del motore diverso. Si elencano a parte, con i passi prima e dopo.
- **`not_safe`** conta anche le memorie, pure quando vieta tutto. **Riga `BADMEM`** in `deposit_check.cpp`: chiude una memoria con il motivo; le memorie che il motore rifiuta (`fnxn_no_word`) si saltano.
- **Prove 1, 2 e 4** contano le letture anticipate e le scritture che ne cambiano una.
- **Una fotografia dello stato per scrittura**, non una per parola.
- **Memorie che il chip non scrive mai:** il traduttore le rifiuta già oggi, quindi non arrivano qui (limite, non un errore silenzioso).
