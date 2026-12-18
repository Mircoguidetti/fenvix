# Revisore esterno, giro 2: prova del divisore e regola del reset da registro (18/12/2026)

Oggetto: `docs/rtl-fpga/n5-clock/PROVA-DIVISORE.md` e `lab/rtl-fpga/n5-clock/prova-divisore/` (con `controesempi/`),
ramo `claude/agenti`, ultimo commit `62d11c8`. Nessun file del repository modificato tranne questo rapporto.
Tutto compilato e scritto in `/tmp/x2/` (fuori dal repo). Strumenti: `source /home/claude/strumenti/ambiente.sh`
(Verilator 5.054, CIRCT 1.165 con arcilator).

## Cosa ho verificato

1. **I programmi misurano quello che dice il documento.** `prova.py`: V = `b_next = sale ? a_k : b`, N =
   `b_next = sale ? a_{k+1} : b`, `sale = dv passa da 0 a 1`, `c` legge l'ingresso in tutti e due: uguale al testo.
   `prova_rs.py`: lettura `mux(r2, 5, xq)`, `next = mux(r2, 5, dato)`, `r2` di inizio ciclo: è lo schema S8c-bis di
   `converti.py` (r. 943-948, `reg_asincroni`) e di `docs/rtl-fpga/contratti/FNX-IR.md` r. 116.
   `controesempi/prova_g.py`: stesso schema applicato a due registri in catena.
2. **I numeri escono uguali rifacendo le prove** (dalla cartella `prova-divisore`):
   - `verilator --cc --exe --build -Wno-fatal -O2 --Mdir /tmp/x2/e1 div.v banco.cpp -o banco`;
     `python3 -I prova.py /tmp/x2/e1/banco 10000 {5,11,23}` → V: 9.954 / 9.966 / 9.946 differenze su b, N: 0;
     c e dv/a: 0. Primi 6 cicli del seme 5 uguali a `risultato.txt`.
   - `rs.v` + `banco_rs.cpp`, `prova_rs.py ... 10000` → 10.000 cicli, 492 cambi di arst, 5.267 cicli con r2 alto,
     1 differenza al ciclo 0. Uguale a `risultato_rs.txt`.
   - `controesempi/div_bloccante.v` (serve `--prefix Vdiv`, il file ha un altro nome del modulo) → V 0, N 9.954 /
     9.966 / 9.946. Uguale a `risultato_bloccante.txt`.
   - `controesempi/g.v` + `banco_g.cpp`, `prova_g.py ... 10000 {7,11,23}` → 1.904 / 1.146 / 1.505. Uguale a
     `risultato_g.txt`.
3. **arcilator (RIPORTATO nel documento): giusto.** Ho rifatto io: `circt-verilog div.v -o div.mlir`,
   `arcilator div.mlir --state-file=div.json -o div.ll`, `llc -O2 -filetype=obj -relocation-model=pic`, banco in C
   mio (`/tmp/x2/arc/drv.c`, più quattro funzioni vuote per il runtime che `div_main` chiede). `prova.py` → **V 0,
   N 9.954 / 9.966 / 9.946**; primi cicli `0 1 130 0 130`, `2 1 71 57 14` (b prende la `a` vecchia). Uguale al
   documento.
4. **"Il MLIR è lo stesso per `<=` e `=`": giusto.** `circt-verilog --ir-hw | circt-opt <PASSI_CIRCT_OPT>` su
   `div.v` e `div_bloccante.v`: `diff` vuoto.
5. **Standard (RIPORTATO nel documento): giusto.** Bozza Accellera (sez. 9.3): la regione Active "can be processed
   in any order"; nell'algoritmo `E = any event from region`, e la regione NBA entra nella Active con lo stesso
   meccanismo delle altre. L'articolo arXiv 2502.19348 §5.1.4 ("NB_ORDER") dice che lo pseudocodice sposta gli
   eventi NBA nella regione Active, dove possono andare in qualsiasi ordine. Quindi "è una corsa, lo standard
   permette tutti e due" segue dalle fonti. (Nota senza voto: lo stesso §5.1.4 dice che il testo dello standard dà
   anche delle garanzie sull'ordine delle NBA, che si contraddicono fra loro. Fissano l'ordine fra gli
   aggiornamenti, non quello fra l'aggiornamento di `a` e il processo svegliato da `dv`, quindi la conclusione
   resta.) Il PDF IEEE non l'ho letto.
6. **Messaggi del convertitore**: `div.v` → `clock generato: non supportato in v0`; `rs.v` → `reset asincrono non
   preso direttamente da un ingresso di 1 bit ... (S8c-bis)`. Uguali al documento.
7. **Sincronizzatore classico (RIPORTATO nel documento, 0 differenze): giusto.** Variante mia `cs.v` (r1, r2 con
   reset asincrono a 1 dalla porta `arst`, partono a 0; x col reset da r2), modello S8c-bis composto: 0 differenze
   sui semi 7, 11 e 23 (10.000 cicli). Controprova: lo stesso modello senza il mux in lettura su x dà 225
   differenze, quindi la prova sa trovare un errore.
8. Il commit `bbb60a4` del documento è quello dei sorgenti di Verilator (controllato in `installa.sh` r. 48 e in
   `src-verilator`), non un commit del repo: giusto.

## Cosa NON ho verificato

- Il testo pubblicato di IEEE 1800 (a pagamento).
- Gli orari della sezione "Durata".
- Un simulatore a eventi conforme allo standard (Icarus non è installato).
- Non ho fatto girare il confronto della fase 1 (`lab/rtl-fpga/fase1/banco/confronto.py`) sui miei controesempi:
  vuole un banco scritto per ogni design, e lo dovrei scrivere apposta. Dal docstring si capisce che confronta
  Verilator e FNX-IR ciclo per ciclo e si ferma alla prima differenza. Quindi le differenze del rilievo 1 e
  dell'osservazione verrebbero fuori **se** si fa girare il confronto su quel design con ingressi che arrivano a
  quel punto. La conversione però non si ferma.

Verificato in più: un registro del reset su `negedge clk` (`/tmp/x2/v/rsNeg.v`) oggi il convertitore lo ferma come
`clock generato: non supportato in v0`. Quindi "clock che arriva da fuori" nella regola non fa entrare il fronte
di discesa.

## Rilievi

### Rilievo 1 — ALTO: la "regola da portare nel progetto" accetta un caso che dà un risultato diverso da Verilator

La regola dice: reset asincrono preso da un registro "accettato solo se quel registro sta su un clock che arriva da
fuori, non ha reset asincrono oppure ce l'ha da una porta, e non parte già attivo; ogni altra forma ferma la
conversione". Controesempio che rispetta tutte e tre le condizioni: il registro del reset `r2` sta sul clock `clk`
(porta), non ha reset suo e parte a 0. La sola cosa diversa da `rs.v` è che `r2` è scritto con `=` (bloccante) e il
reset passa da un filo:

```verilog
// /tmp/x2/v/rsC.v
module rs(input clk, input arst, input [7:0] d, output [7:0] x_o, output [7:0] y_o, output r_o);
  reg       r1 = 1'b0, r2 = 1'b0;
  reg [7:0] x  = 8'd0;
  reg [7:0] y  = 8'd0;
  wire      rr = r2;
  always @(posedge clk) r1 <= arst;
  always @(posedge clk) r2 = r1;
  always @(posedge clk or posedge rr)
    if (rr) x <= 8'd5; else x <= x + d;
  always @(posedge clk) y <= x;
  assign x_o = x; assign y_o = y; assign r_o = r2;
endmodule
```

Modello: `prova_rs.py` con due sole righe cambiate, cioè lo stato iniziale `r1, r2 = 0, 0` (come nel Verilog) e il
seme preso dalla riga di comando (`/tmp/x2/v/prova_rs0.py`). Banco: `banco_rs.cpp` del repo.

```
verilator --cc --exe --build -Wno-fatal -O2 --prefix Vrs --Mdir /tmp/x2/rsC rsC.v .../banco_rs.cpp -o banco
python3 -I prova_rs0.py /tmp/x2/rsC/banco 10000 {7,11,23}
```

| Variante | Seme 7 | Seme 11 | Seme 23 |
|---|---|---|---|
| controllo `rsN.v` (uguale ma `r2 <= r1`) | 0 | 0 | 0 |
| `rsC.v` (`r2 = r1`, reset da filo) | **4.973** | **5.578** | **4.913** |

Prima differenza, seme 7, ciclo 12: Verilator `(r2 x y) = (0, 73, 5)`, modello `(0, 5, 5)`. Quando r2 torna a 0,
Verilator fa leggere al blocco di x il valore **nuovo** di r2 e lascia ripartire x un ciclo prima. È la stessa corsa
del caso 1 con `dv = ~dv`.

Perché il convertitore non può vederlo:
- il MLIR dopo `PASSI_CIRCT_OPT` ha gli stessi registri di `rsN.v`
  (`%x = seq.firreg %0 clock %clk reset async %r2, %c5_i8 preset 0 : i8`; `diff` delle righe `firreg` vuoto);
- il controllo Q5 di oggi (`bloccanti_letti_da_altri_blocchi`, `converti.py` r. 307-337) guarda solo i corpi dei
  blocchi con fronte, non i fili (`assign`/`wire`) né la lista di sensibilità. Su `rsC.v` il convertitore di oggi
  si ferma solo per S8c-bis (`reset asincrono non preso direttamente da un ingresso...`). Con la regola nuova
  S8c-bis lo lascerebbe passare.
- Senza il filo (`rsA.v`: `begin r2 = r1; r1 = arst; end`; `rsB.v`: `r2 = r1` in un blocco suo, x legge `r2`) Q5
  ferma la conversione. Anche quelle varianti, però, contro il modello danno 4.973 / 5.578 / 4.913 differenze.

Conseguenza: se N5 implementa la regola com'è scritta, `rsC.v` dà un risultato diverso da Verilator senza che il
convertitore si fermi (contratto FNX-IR §5: "mai un risultato sbagliato in silenzio"). Il documento sa già che `=`
o `<=` cambia il risultato (caso 1) e che dal MLIR non si vede, ma la regola del caso 2 non lo dice. Correzione
possibile (da provare): aggiungere alla regola "il registro del reset è scritto solo con `<=`", controllato
sull'albero di Verilator, oppure allargare Q5 ai fili e alle liste di sensibilità.

## Osservazione fuori dall'oggetto (senza voto sul documento): stesso buco di Q5 nel convertitore di oggi

Riguarda `converti.py`, non il documento. Lo scrivo perché l'ho misurato mentre cercavo il controesempio.
`/tmp/x2/v/q.v`: `r1 <= a`; `r2 = r1` in un blocco suo; `wire rr = r2`; `y <= rr` su `clk`. Il convertitore lo
accetta (exit 0, `next %3 %2`, cioè y prende r2 di inizio ciclo). In Verilator invece y prende il valore nuovo di
r2: su 10.000 cicli (seme 7) ci sono **5.061 differenze** fra il modello FNX-IR del file e Verilator (banco
`/tmp/x2/v/banco_q.cpp`). Non ho verificato se il banco di confronto della fase 1 lo segnala. Da passare a chi
segue il convertitore.

## Esito

**Non pulito**: 1 rilievo ALTO provato (rilievo 1: la regola del reset da registro non basta). Per il resto il
documento dice cose vere. Programmi, numeri (rifatti tutti, uguali), arcilator, MLIR uguale per `<=`/`=`, lettura
dello standard e sincronizzatore classico sono confermati.
