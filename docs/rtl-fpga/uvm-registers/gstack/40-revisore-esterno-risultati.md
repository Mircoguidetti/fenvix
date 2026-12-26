## Cosa ha verificato / cosa NON ha verificato

Revisore esterno (un'altra istanza di Claude), 25/12/2026, commit `2edad2a8`. Letti: `RISULTATI.md` intero, `PIANO.md`, il codice delle prove, i log in `/tmp/w`, il cambio di `g3/prova_g3_uvm.py`.

**Verificato, numeri contro i log:**
- Prova 1: cicli, scritture, registri, memorie, valori e percentuali sono quelli di `f6.log` (998.556, 1.788.416, 63,14%, 67,32%, 99,87%). Il testo "memorie: alcune parole ogni volta, tutte ogni 64 cicli" è quello che fa `random_backdoor.py`.
- Prova 2: 55 su 55; regole 0 sbagliate. Prova 4: 25 `bind`, 11 tenuti (`pbf.log`, fatto dopo l'ultima modifica di `list_binds.py`).
- Prova 5: 53 righe in `cases.txt` più 7 limiti fanno 60; nel log 59 su 60. I tre casi rifatti (`g3_idle_arbiter`, `g3_idle_arbiter_flat`, `limit_3_one_reader`) li ho giudicati di nuovo con il codice di adesso sui testi salvati in `f6g3b`: 3 su 3.
- Prova 6: l'elenco ha 73 guasti; 69 su 69 nella corsa intera. I 4 aggiunti dopo li ho rifatti io con il codice di adesso: tutti visti ("5 of 5 as expected", compresa la corsa senza guasto).
- Prova 7: 5 gusci. Prova 8: 17 nomi diversi nei tre log, tutti "come atteso: si"; casi 216 su 216 (`g13d/casi.log`).
- Modello dei registri di UVM: 1.200 righe, 0 diverse, con 2017 e 2020.
- Limiti 5, 6 e 7: `mem_wordsize`, `decoded_rs1`, `decoded_rs2`; sul Rocket 602 registri su 637 con l'avviso; 18 senza nome, cioè 3 + 15 di 5 memorie. Limite 10: un chip piccolo con `$readmemh` e `--backdoor` si ferma con uscita 1 e senza guscio.
- Tabella delle revisioni: i conti di `gstack/34`-`38` sono giusti.

**Verificato, il controllo nuovo:** è giusto e non lascia passare un guscio sbagliato in nessuna delle prove fatte. Con i testi veri dà "ok". Ho poi cambiato le righe del guscio in 10 modi: un altro conto al tempo 0, un bit delle uscite al tempo 0, il conto finale solo, un conto al tempo 0 e alla fine insieme, la prima riga, una riga del monitor, una riga persa, l'ultima persa. 10 su 10 danno WRONG. Il motivo: il conto al tempo 0 deve essere uguale a quello del chip con `--public-flat-rw`, la differenza alla fine deve essere la stessa del tempo 0, e tutto il resto deve essere uguale. Anche i testi della corsa vecchia (`f6g3`) passano con il controllo nuovo: è vero che i valori erano giusti e che era sbagliata la riga letta.

**NON verificato:** non ho rifatto le corse lunghe (casi, `vecchio`, PicoRV32, Rocket): lì ho letto i log. Il log "33 su 34" dei guasti dei `bind` non c'è più. I conti dei giri prima di `gstack/34` non li ho confrontati uno per uno. Il limite 11 e la velocità di `genera_fast.py` non li ho provati.

## Rilievi

### 1. BASSO: "è cambiato solo `list_binds.py` con le sue prove" non è più vero
`RISULTATI.md` riga 6. Dopo `ef3cb1ef` è cambiata anche la prova UVM di G3:
```
$ git diff --name-only ef3cb1ef HEAD -- lab/rtl-fpga/g1-g2 lab/rtl-fpga/uvm-registers
lab/rtl-fpga/g1-g2/list_binds.py
lab/rtl-fpga/uvm-registers/g3/prova_g3_uvm.py
lab/rtl-fpga/uvm-registers/prova_binds.py
lab/rtl-fpga/uvm-registers/prova_faults.py
```
Nessuna decisione cambia: la riga 5 della tabella lo dice già, e il codice del prodotto è lo stesso. Basta aggiungere il nome del file.

### 2. BASSO: "I tempi sono all'inizio di ogni script" porta a un tempo sbagliato
`RISULTATI.md`, "Come si rifà". L'inizio di `rifai_g12.sh` dice "circa 28-47 minuti" e "un limite di tempo di almeno un'ora". I log di oggi danno molto di più: solo `vecchio` 5.439 s e solo `casi` 4.154 s. Sommando i passi come li mette in fila lo script (797 + 1.675 + 5.439 + 4.154 + 173 + 418 + 1.609 + 1.083) sono 15.348 s, circa 4 ore e un quarto, con altre prove insieme sulla macchina. Chi mette il limite di un'ora la vede fermarsi a metà. `rifai_uvm.sh` dà un tempo solo per `gen`. Nessun valore sbagliato: si corregge il testo.

## Conteggio
0 CRITICI, 0 ALTI, 0 MEDI, 2 BASSI.

**PULITO**
