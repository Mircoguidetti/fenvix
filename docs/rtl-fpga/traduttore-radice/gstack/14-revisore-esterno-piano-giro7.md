# Revisore esterno, giro 7 (23/12/2026): piano "togliere alla radice gli errori silenziosi"

Revisore indipendente: ha ricevuto solo i file e la domanda. Non ha letto gli altri rapporti di questa cartella.

## Cosa ha verificato / cosa NON ha verificato

**Verificato (con prove fatte qui):**
- 563 Verilog piccoli scritti apposta: 130 si fermano con un messaggio, 5 li rifiuta o non li regge Verilator stesso, 428 confrontati con
  Verilator 5.054. Metodo: prima la sola traduzione, poi i file accettati messi insieme come istanze di un solo top (2 semi × 300 tick,
  tutte le uscite, elenco di **tutte** le differenze, non solo la prima). I file dei critici sono poi rifatti uno per uno con il banco del
  progetto (`u.sh FILE radice`). Eccezione: `k_uif_fn_task` è provato solo nel gruppo.
- Il banco, con un errore messo apposta in una copia (`/tmp/rev_g7_b/c/`) e con un file dove il riferimento è instabile.
- I conti del piano, rifatti dai numeri scritti e da `casi/attesi.tsv` e `prova-piccola-oggi.tsv`.
- Quanto le raccolte vedono le forme nuove: ricerca nei 1.651 file già aperti della prova piccola.

**NON verificato:**
- le corse GitHub (rifatti solo i conti dai numeri scritti nel piano);
- i 22 chip e i file di ChiBench mai visti (vietati);
- `casi/attesi.tsv` rifatto per intero: contati gli esiti scritti, non rifatte le 483 corse;
- le correzioni proposte, tranne quella della divisione (provata: 35 file su 35 tornano uguali).

## Rilievi

I Verilog sono in `lab/rtl-fpga/traduttore-radice/casi/giro7/esterno/`. Per ognuno: `bash /tmp/cr/q1/u.sh FILE radice`.

### CRITICO 1. `'1` passato a un parametro da fuori: circuito diverso, nessun messaggio
Il piano (sezione 3, passo 1) dice: "se il valore arriva per altre strade ci si ferma". **Non è vero** quando il parametro decide la forma
del circuito. `normalize.py` riscrive `'1` solo dopo la parola `parameter` o `localparam`; il controllo in `tabella.py` scatta solo se il
parametro compare come valore in un'espressione. In `generate if`, `generate case`, larghezze, ripetizioni e `$bits` non scatta niente.

```
module cc #(parameter EN = 1'b0, ...)(...); generate if (EN == 1'b1) ... y <= x; else ... y <= x + 9; endgenerate endmodule
cc #(.EN('1)) u(clk, d, q);
```

| File | Dove si usa il parametro | Traduttore | Verilator |
| --- | --- | --- | --- |
| `k_en_all` | `if (EN == 1'b1)`, `#(.EN('1))` | 0x67 | 0x5e |
| `i_ovr1_gen_n`, `i_ovr1_defp` | `if (P == 1)`, `#(.P('1))` e `defparam` | 0xc2 | 0x5e |
| `i_ovr1_gt`, `i_ovr1_bits`, `j_ovr1_case` | `P > 1`, `$bits(P)`, `case (P)` | diverso | diverso |
| `i_par1_nokw` | `module cc #(P = '1)`, senza la parola `parameter` | 0xc2 | 0x5e |
| `j_ovr1_str` | passato a un secondo modulo, `#(.K(EN))` | 0x67 | 0x5e |
| `j_ovr1_rng2`, `k_mod_cond` | `reg [P+2:0] r`, `reg [(W ? W : 4)-1:0] r` | 0x2, 0x3 | 0xe, 0x1 |
| `i_ovr1_lpg` | numero di giri di un `generate for` | 0x0 | 0x6 |

È sbagliato anche nel convertitore di oggi (`i_ovr1_gen_n`, stessi valori): la 22ª forma è chiusa solo per metà.
**Correzione:** leggere dall'albero di Verilator, copia per copia, i parametri senza tipo che valgono 1 bit per un `'0` o `'1`, e fermarsi se sono
usati in `generate`, intervalli, ripetizioni o conversioni. Riscrivere alla cieca `#(.P('1))` in `1'b1` è sbagliato: se P ha un tipo
(`[7:0]`) `'1` vuol dire tutti uno.

### CRITICO 2. `x / x`: il filtro che decide quando guardare è troppo stretto
Il piano dice "non si indovina: si legge dal suo ultimo albero se la divisione c'è ancora". Ma l'albero si legge solo se i due operandi sono
**già scritti uguali** al passo delle larghezze (`same_operands`, `tabella.py`). Verilator prima semplifica e poi confronta: se
l'operando diventa uguale dopo, mette 1 e il traduttore dà 0 quando x = 0.

| File | Espressione (8 o 4 bit) | Traduttore | Verilator |
| --- | --- | --- | --- |
| `g_par_scale` | `(x * K) / x` con il parametro `K = 1` | 0 | 1 |
| `g_or0`, `g_four` | `(d \| 8'h0) / d`, `(b & 4'hf) / b` | 0 | 1 |
| `g_terns`, `g_ternc` | `(a ? d : d) / d`, `(P ? d : e) / d` | 0 | 1 |
| `g_cat`, `g_sel` | `{d[7:4], d[3:0]} / d`, `d / d[7:0]` | 0 | 1 |
| `g_divdiv`, `j_divs_and` | `(d / 8'd1) / d`, `(e & -8'sd1) / e` con segno | 0 | 1 |

In una prova di 35 varianti a 4 e 8 bit, 22 sono diverse. Il riferimento qui è stabile: il banco **non** scrive "RIFERIMENTO INSTABILE".
(Le varianti allungate a 16 bit invece sì, e quelle non le conto.) Sbagliato anche oggi (`g_or0`).
**Correzione, provata in una copia:** `if any(s for s, _ in same):` diventa `if same:`, cioè si guarda l'ultimo albero per ogni divisione.
Risultato: 35 file su 35 uguali. Costa una chiamata in più a Verilator solo per i file con una divisione fra variabili.

### CRITICO 3. `unique if` dentro una funzione che calcola un parametro: errore **creato** dalla correzione nuova
Verilator calcola i parametri **prima** del passo che aggiunge il controllo di `unique if`, quindi lì esegue il primo ramo vero. Il testo
riscritto da `unique_if.py` invece non ne esegue nessuno.

```
function integer f(input integer n); f = 0; unique if (n > 4) f = 1; else if (n > 2) f = 2; else f = 3; endfunction
localparam N = f(6);
```
`k_uif_fn_gen`: traduttore N = 0 (0x5e), Verilator N = 1 (0x5f). `i_fn_ohot`: 0x67 contro 0x5f. `k_uif_fn_task`: larghezza di un registro
diversa. Con il convertitore di oggi `i_fn_ohot` **si ferma** ("more than one match found in unique if statement"): è un passaggio
fermato → diverso, vietato dalla sezione 5.2.
**Correzione:** passare a circt-verilog anche il testo con `unique if` intatto e tenere quella sua fermata; oppure non riscrivere nelle funzioni
usate per calcolare costanti.

### CRITICO 4. `shortreal`: 32 bit per circt-verilog, 64 per Verilator
`localparam shortreal K = 0.7; q <= d + int'(K * 5);` dà 3 nel traduttore e 4 in Verilator (`i_sr_param`: 0x61 contro 0x62).
`b_real_sr2` (`16777217.0`): 0x5e contro 0x5f. Con un `generate if` cambia il circuito: `i_sr_gen`, `k_sr_cmp`, 0xc2 contro 0x5e.
Il file già in prova, `constructs/real_shortreal.sv`, usa 0.1 × 25 = 2,5: con quei numeri i due programmi danno 3 tutti e due, quindi
passa per caso. **Correzione:** fermarsi su ogni `shortreal` usato, oppure scrivere `real` al suo posto nel testo unico (è quello che fa
Verilator). La seconda non l'ho provata.

### CRITICO 5. `{<<{…}}` in un parametro che decide un `generate`
`localparam logic [15:0] N = {<<{8'h01}}; generate if (N > 255) …` (`i_par_stream_g`): 0x5e contro 0xc2. circt mette i bit a sinistra (come
lo standard), Verilator nei parametri no. Se N è usato come valore ci si ferma (`i_par_stream`), se decide la forma no.

**La causa comune di 1, 3, 4 e 5.** Le costanti che decidono la forma del circuito le calcola circt-verilog da solo, e il traduttore le
confronta con Verilator **solo per le cifre X** (`constant_x.py`). Chiudere i cinque casi uno per uno lascia aperta la porta.
**Correzione di radice proposta:** confrontare, copia per copia del modulo, il valore e la larghezza di **ogni** parametro e quali rami di
`generate` esistono nei due programmi; se uno è diverso, ci si ferma. Per farlo basta un testo di servizio in cui ogni modulo ha un filo
in più per parametro (`wire [...] p1 = P;`): circt ne stampa il valore, l'albero di Verilator ha già il suo. NON provato.

### ALTO 6. Un riferimento instabile nasconde un errore vero nello stesso file
`mask1.sv` ha due registri: `u` è instabile in Verilator, `r` è sbagliato nel traduttore ed è stabile (critico 2). Il banco scrive:
"RIFERIMENTO INSTABILE, con -fno-expand: DIFFERENZA … registro **r** diverso". Quindi `r` è diverso con tutti e due i modi di compilare,
ma `rifai.py` e `pilota.py` cercano per prima la parola "INSTABILE" e contano il file **a parte**, non fra i diversi (`corri.py` invece lo conta diverso). Succede perché il
banco si ferma alla prima differenza e giudica il file intero. La regola della sezione 5.4 ("il confronto vale fino al tick prima") ha
lo stesso buco: un errore che arriva dopo non si vede. Così un lotto di esame può risultare "0 diversi" con un errore dentro.
La stessa logica vale per "RIFERIMENTO INDEFINITO" (letto nel codice, non provato con un file).
**Correzione:** dopo la prima differenza continuare, raccogliere tutti i registri e le uscite diversi, e scusare solo quelli che cambiano fra i
due modelli di Verilator. Un solo nome diverso in tutti e due i modelli = *diverso*.

### MEDIO 7. Le corse già fatte non confrontano i registri scritti a pezzi, e non lo dicono
Errore messo apposta in una copia (valore iniziale sbagliato di un bit): con `pezzi.sv` il banco dice "0 differenze (4 corse)"; con lo stesso
errore su un registro intero lo vede al tick 0 (`0x8` contro `0x9`). In `pezzi.sv` il registro `n` non è confrontato e il messaggio non ne parla.
Succede nei casi a caso: in 1 degli 11 file di `gen_structure` riguardati (seme 400004) il registro `r0` non è confrontato; lì
l'errore si vede solo se arriva a un'uscita. Il piano promette già di ricomporli (sezione 3, "Il banco"), ma i numeri della tabella 5.1 e i "342 passano"
sono stati presi **senza**. **Correzione:** scriverlo accanto a quei numeri, stampare in ogni riga quanti registri di Verilator non sono
confrontati, e contare per il criterio solo corse fatte con il banco finito.

### MEDIO 8. I criteri 5.1 e 5.4 non possono vedere questi errori
Nei generatori di `casi/a-caso/` le parole `unique if` e `shortreal` compaiono 0 volte, e `'1` non è mai passato a un'istanza. Nei 1.651
file delle raccolte già aperti: 0 passano `'0` o `'1` a un'istanza, 1 usa `shortreal`, 1 usa `unique if`, e solo 79 (4,8%) hanno
un'istanza con parametri. 4.000 casi a caso e un lotto di esame possono dare 0 e questi errori restano tutti. **Correzione:** aggiungere a `gen_structure.py`
parametri passati con `'0`, `'1`, valori con larghezza e segno diversi, usati in `generate`, larghezze e ripetizioni; funzioni che calcolano
parametri con ogni costrutto; divisioni con lo stesso operando scritto in due modi. Scrivere in 5.4 che i moduli presi uno per file provano
poco i parametri passati da fuori: quella parte la misurano 5.1 e 5.3 A.

### MEDIO 9. `$rtoi` di un numero fuori dai 32 bit
`h_rtoi_wide`, `$rtoi(3.0e9)`: 0x5e5e contro 0x5e, senza messaggio. Voto medio e non critico perché il valore di Verilator viene da una
conversione che in C++ non è definita (`V3Number.cpp:2668`). **Correzione:** fermarsi se il risultato non sta in 32 bit con segno.

### BASSO 10. Un guasto con i numeri con la virgola
`h_real_cplx`, `int'((-8.0) ** 0.5)`: il programma muore ("must be real number, not complex"). Non è silenzioso, ma per il piano un guasto
vale come errore. **Correzione:** in `real_values.py` trattare un risultato complesso come "non è una costante", cioè fermata.

### BASSO 11. Le stime della 5.4 usano i costi del convertitore di oggi
Il piano conta 12,5 s per confrontato e 0,9 s per fermato. Ma la sua stessa misura con la strada nuova (17-24 min per 250 casi, 4 insieme) fa
16-23 s a caso. La sola traduzione di un file minimo costa 1,46 s di processore (misurato). Rifatto il conto: esame circa 27 minuti invece
di 18, lotto di lavoro circa 30 invece di 15, i 17 guasti almeno 19 minuti invece di 12 (STIMATO). La scelta di GitHub resta giusta.

## I punti, divisi

**Confermati**
- Conti giusti: 483 file = 342 passano + 140 fermati + 1 instabile; ogni corsa GitHub somma a 4.000; 1.651 file = 791 + 529 + 325 + 6; tabella
  della prova piccola (433, 424, 8, 879); 38 ore; circa 8.800 moduli per 3.000 confrontati; meno di 1 su 1.000 (regola del 3); 1,23 su 1.000 al secondo lotto.
- 23ª forma (`case` con voci ripetute): 13 varianti (funzioni, copie di `generate`, moduli, parametri), 0 diverse.
- 17ª forma (`always @*` senza letture): 19 varianti, 0 diverse. Indici, memorie, segno di `$countones`, `genvar`, `enum`: 0 diverse.
- `unique if` fuori dalle funzioni per parametri: 0 diverse. `{<<{}}` come valore: 0 diverse.
- I controlli vecchi (ordine di `=`, funzioni con effetti, clock e reset generati) fermano tutto quello che ho provato.
- La scelta di dove gira il lavoro.

**Da correggere:** i rilievi da 1 a 11.

**Aperti, con la prova che li decide**
- Altre costanti calcolate diversamente dai due programmi: le decide il confronto di tutti i parametri proposto sopra, passato sui 1.651 file.
- Quanti dei 1.651 file "instabili" o "indefiniti" nascondono un errore: si rifanno con il banco che elenca tutti i registri diversi.
- Quanti dei 342 "passa" hanno registri non confrontati: si stampa l'elenco per ogni file.

## Risposte alle quattro domande
1. **Sì, esistono**: 5 cause provate, tutte nel codice nuovo o nelle forme date per chiuse.
2. **Sì, può**: registri a pezzi non confrontati (medio 7) e differenza vera nascosta da un riferimento instabile (alto 6).
3. **No, non bastano** per dire "zero": i generatori e le raccolte non scrivono queste forme (medio 8). I numeri scritti sono giusti.
4. La scelta torna; i tempi della 5.4 sono bassi (basso 11).

## Esito
**NON pulito: 5 critici, 1 alto, 3 medi, 2 bassi.** Nessuno chiude la strada: per la divisione la correzione è una riga già provata; gli
altri quattro critici si possono trasformare in fermate con un solo controllo sui parametri.
