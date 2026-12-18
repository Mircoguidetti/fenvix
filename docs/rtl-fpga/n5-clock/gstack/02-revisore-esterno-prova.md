# Revisore esterno: prova del divisore e del reset da sincronizzatore (18/12/2026)

Oggetto: `docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md` e i file in `lab/rtl-fpga/n5-clock/prova-divisore/` (ramo
`claude/agenti`, commit `65aa1ab`). Nessun file del repository modificato, tranne questo rapporto. Tutte le
compilazioni e le varianti sono in `/tmp/est1`, `/tmp/est2`, `/tmp/rev`.

## Cosa ho verificato

1. **I programmi misurano quello che dice il documento.**
   - `prova.py`: modello V = `b_next = sale ? a_k : b`, modello N = `b_next = sale ? a_{k+1} : b`, con
     `sale = (dv_k == 0 e dv_{k+1} == 1)`; `c` legge l'ingresso `d` del ciclo in tutti e due. Corrisponde al testo.
   - `prova_rs.py`: lettura `x = mux(r2, 5, xq)`, `next = mux(r2, 5, x_letto + d)`, `y_next = x_letto`, con `r2`
     di inizio ciclo. Corrisponde allo schema S8c-bis scritto in `docs/rtl-fpga/contratti/FNX-IR.md` riga 116.
2. **I numeri escono uguali rifacendo le prove.** Comandi:
   `verilator --cc --exe --build -Wno-fatal -O2 --Mdir /tmp/est1 div.v banco.cpp -o banco`, poi
   `python3 -I prova.py /tmp/est1/banco 10000 {5,11,23}`; `verilator ... --Mdir /tmp/est2 rs.v banco_rs.cpp`, poi
   `python3 -I prova_rs.py /tmp/est2/banco 10000`. Risultato: 9.954 / 9.966 / 9.946 differenze su b per V, 0 per N,
   0 su c; per rs: 10.000 cicli, 492 cambi di arst, 5.267 cicli con r2 alto, 1 differenza al ciclo 0. Tutto uguale a
   `risultato.txt` e `risultato_rs.txt` (confronto con `diff`). Il numero 9.954 è anche quello atteso: V sbaglia
   quando `d_k != 0`, cioè circa 10.000 × 255/256 = 9.961.
3. **Messaggi del convertitore.** `python3 -I lab/rtl-fpga/fase1/fnxir/converti.py verilog div.v --top div` →
   `ERRORE: registro alla riga 16: il clock non è un ingresso del modulo (clock generato: non supportato in v0)`;
   per `rs.v` → `... reset asincrono non preso direttamente da un ingresso di 1 bit ... (S8c-bis)`. Uguali al
   documento.
4. **Spiegazione del ciclo 0.** Banco modificato che stampa prima del fronte: `prima del fronte 0: r2=1 x=0 y=0`,
   dopo il fronte `0 1 5 0`. Quindi in Verilator il valore iniziale `r2 = 1` non fa scattare `posedge r2`; la
   spiegazione del documento è giusta. (Precisazione: la differenza misurata è su `y`, Verilator 0 contro modello 5;
   `x` dopo il fronte è 5 in tutti e due.)
5. **Il risultato di Verilator non dipende dall'ordine nel testo.** Ho scambiato le righe `dv <= ~dv` e
   `a <= a + d`, e poi le ho messe in due blocchi `always` separati: sempre 9.954 differenze per V e 0 per N (seme 5).
6. **Sincronizzatore di reset classico** (asserzione asincrona da porta, rilascio sincrono, `x` col reset da `r2`):
   modello S8c-bis composto (lettura di r2 = `mux(arst, 1, r2q)`, lettura di x = `mux(r2_letto, 5, xq)`) contro
   Verilator, semi 7, 11, 23, 10.000 cicli: **0 differenze**. Questo caso comune funziona.

## Cosa NON ho verificato

- Il testo pubblicato di IEEE 1800-2017 (a pagamento): ho letto una bozza Accellera del comitato SystemVerilog e un
  articolo che riporta l'algoritmo (fonti sotto). Il testo dell'algoritmo (`E = any event from region`) è lo stesso
  che conosco dello standard, ma il PDF IEEE non l'ho aperto.
- Gli orari della sezione "Durata" (i commit sono delle 09:34:13 e 09:34:20 UTC, compatibili, ma gli orari dei
  comandi non li ho).
- Le stime in giorni (2-3 g per la v2, 0,5 g per il reset asincrono).
- Un simulatore a eventi conforme allo standard (Icarus non è installato e non ho scaricato nulla).

## Rilievi

### Rilievo 1 — ALTO: il caso 2 è dichiarato "esatto" ma con un controesempio non lo è

Il documento dice (in grassetto): "un reset asincrono preso direttamente da un registro del chip si traduce in modo
esatto con lo schema di S8c-bis, tranne un limite: il registro del reset non deve partire già attivo". Non è vero
in generale: se il registro che fa da reset ha a sua volta un reset asincrono, dentro lo stesso istante può fare un
impulso 0→1→0. Verilator vede il fronte e resetta; il modello S8c-bis, che legge valori di inizio ciclo, non lo vede.

Controesempio (`/tmp/rev/g.v`; nessun registro parte attivo, tutti i valori iniziali sono 0):

```verilog
reg r1 = 0, r2 = 0; reg x = 0; reg [7:0] w = 0;
always @(posedge clk) begin r1 <= arst; r2 <= r1; end
always @(posedge clk or posedge r2) if (r2) x <= 1'b0; else x <= d[0];
always @(posedge clk or posedge x)  if (x)  w <= 8'd9; else w <= w + d;
```

`w` ha il reset preso direttamente dal registro `x` (1 bit, attivo alto, valore costante). Modello: lo schema
S8c-bis del documento applicato a ogni registro (`/tmp/rev/prova_g.py`). Stesso tipo di ingressi di `prova_rs.py`
(cambio di arst con probabilità 0,05), 10.000 cicli:

| Seme | Differenze su w | Salite di r2 | Salite con impulso su x |
|---|---|---|---|
| 7 | 1.904 | 246 | 76 |
| 11 | 1.146 | 236 | 53 |
| 23 | 1.505 | 272 | 67 |

Prima differenza, seme 7, ciclo 6: prima del fronte r2=0, x=0, w=9; ingresso d=123 (dispari); al fronte r2 sale.
`x` prende prima `d[0]=1` (ramo del clock, r2 ancora 0), poi `posedge r2` lo rimette a 0: impulso 0→1→0, che fa
scattare `posedge x` e resetta `w`. Verilator: w = 9. Modello: w = 9 + 123 = 132. Da lì le due strade restano
diverse.

Controprova che il modello è scritto bene: stessa variante con reset di x a 1 invece che a 0 (impulso impossibile,
`/tmp/rev/g1.v`, `prova_g1.py`): **0 differenze** su tutti e tre i semi. Quindi la causa è proprio l'impulso.

Conseguenza: se il lavoro "reset asincrono" di N5 allarga il supporto a "qualsiasi registro sul reset" basandosi su
questa frase, questo caso darebbe un risultato sbagliato in silenzio (il contratto FNX-IR §5 lo vieta). Correzione
proposta: il limite va scritto come "il registro del reset deve essere un registro semplice sul clock (senza reset
asincrono suo e non su un clock generato) e non deve partire attivo"; oppure il convertitore deve fermarsi su catene
di reset asincroni. Il caso comune (punto 6 sopra) resta esatto.

### Rilievo 2 — MEDIO: lo standard IEEE 1800 non dice quello che il documento gli fa dire; un secondo simulatore dà il risultato opposto

Il documento usa come "secondo modo" (RIPORTATO, §4.4 e §4.5): "il cambio di `dv` sveglia `posedge dv` nello stesso
istante, dopo la regione NBA, quindi `b <= a` legge `a` già aggiornato".

Prova dalla fonte: nell'algoritmo di riferimento dello standard gli eventi della regione NBA vengono **spostati
nella regione Active** ("move events in R to the Active region") e poi eseguiti con "E = any event from region";
un aggiornamento "schedule evaluation event for any process sensitive to the object" nella stessa regione. La regione
Active "can be processed in any order" (bozza Accellera della sezione di scheduling,
https://accellera.org/images/eda/sv-ec/att-3961/Event_Scheduling_20070108.pdf; l'articolo
https://arxiv.org/pdf/2502.19348, sez. 4.1, riporta la stessa scelta non deterministica). Quindi, dopo
l'aggiornamento di `dv` (che in `div.v` viene prima di quello di `a`), lo standard permette di eseguire il processo
`posedge dv` prima dell'aggiornamento di `a`: `b` leggerebbe il valore vecchio (modello V). Lo standard non fissa il
risultato: è una corsa (race). Non è "dopo la regione NBA".

Prova con un programma: lo stesso `div.v` passato in CIRCT 1.165 (già installato) e simulato con arcilator:

```
circt-verilog div.v -o div.mlir ; arcilator div.mlir --state-file=div.json -o div.ll
llc -O2 -filetype=obj -relocation-model=pic div.ll -o div_arc.o ; gcc drv.c div_arc.o -o banco_arc
python3 -I prova.py /tmp/rev/banco_arc 10000 {5,11,23}
```

Risultato: **modello V 0 differenze, modello N 9.954 / 9.966 / 9.946** (esattamente il contrario di Verilator; a e
dv uguali in tutti e due, quindi il banco è corretto). Primi cicli arcilator, seme 5: `0 1 130 0 130`,
`2 1 71 57 14` (b prende il valore di inizio ciclo). Il MLIR di circt-verilog è
`%b = seq.firreg %a clock %2` con `%2 = seq.to_clock %dv`: non dice se `a` è il vecchio o il nuovo.

Cosa resta vero: la misura contro Verilator è giusta, e poiché il riferimento del progetto è Verilator, il modello N
è quello da seguire; la decisione della v1 (fermare i clock generati) è anzi rafforzata. Cosa va corretto: togliere
"è la stessa cosa che misura la prova" riferito allo standard, scrivere che lo standard lascia una corsa e che il
modello N è "uguale a Verilator", non "quello che dice SystemVerilog" (anche la docstring di `prova.py` dice "come
dice SystemVerilog"). Va corretta anche la frase "il secondo modo ... non un secondo simulatore: Icarus non è
installato": un secondo simulatore (arcilator) c'era, e dà l'altro risultato. Voto MEDIO e non ALTO perché nessuna
decisione del documento cambia.

### Rilievo 3 — BASSO: `risultato.txt` non è l'uscita grezza dei tre giri

In `risultato.txt` il blocco "primi 6 cicli Verilator" compare una sola volta, dopo "seme 23", ma i valori
(`0 1 130 130 130` ...) sono quelli del **seme 5**; il seme 23 dà `0 1 148 148 148` ... (rifatto con
`prova.py ... 10000 23`). `prova.py` stampa quel blocco a ogni giro, quindi il file è stato montato a mano. I numeri
delle differenze sono giusti; solo l'etichetta del blocco inganna.

## Risposte alle quattro domande

1. Sì, i programmi misurano quello che dice il documento (punto 1).
2. Sì, i numeri escono uguali (punto 2); unico difetto di forma: rilievo 3.
3. In parte: le conclusioni su Verilator e sul ciclo 0 seguono dai dati; la spiegazione con lo standard IEEE 1800
   no (rilievo 2).
4. Sì: il caso 2 "esatto tranne il ciclo 0" ha un controesempio con numeri (rilievo 1).

## Esito

**Non pulito**: 1 rilievo ALTO provato (rilievo 1), più 1 MEDIO e 1 BASSO.
