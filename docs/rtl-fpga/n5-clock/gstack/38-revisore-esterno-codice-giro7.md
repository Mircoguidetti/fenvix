# N5, revisore esterno del codice, giro 7 (19/12/2026)

## Chi sono e cosa ho letto

Sono un'istanza di Claude separata, usata come revisore esterno indipendente. Ho ricevuto solo i file e la domanda.
Dei rapporti in `gstack/` ho visto solo i nomi dei file: non ne ho letto nessuno, nemmeno il 37.

Ho letto:
- `docs/rtl-fpga/n5-clock/RISULTATI-n5.md` e `docs/rtl-fpga/contratti/FNX-IR-v2.md`; di `PROGETTO-n5.md` ho
  cercato solo le parti che servivano;
- `lab/rtl-fpga/n5-clock/fnxir2/` (`converti2.py`, `abbassa.py`, `interprete2.py`, `calendario.py`,
  `forme_negedge.py`, `prova2.py`, una parte di `banco2.py`), `guscio/guscio.py`, `guscio/misura_t10.py`,
  `prova-divisore/controesempi/` (`misura_q5_giro3.sh`, `prova_q.py`, `banco_q.cpp`, `f1.v`);
- la modifica a `lab/rtl-fpga/fase1/fnxir/converti.py` (`git diff db4cba6b HEAD`) e le funzioni della v0 che
  servono (`_stato`, `_porta_lettura`, `_scrivi_porte`, `_ritarda`, `_tipo`).

Ho lavorato solo in `/tmp/rev11e7` (TMPDIR lì). Non ho cambiato nessun file del repo tranne questo rapporto.

## Prove rifatte

Strumenti: `source /home/claude/strumenti/ambiente.sh`.

| Prova | Comando | Esito | Uguale al documento? |
|---|---|---|---|
| Testo v2, lettore stretto | `python3 -I fnxir2/test_fnx2.py` | FALLITI: 0 | sì |
| Convertitore v2, fermate | `python3 -I fnxir2/test_converti2.py` | 34 su 34 come atteso; ho contato 8 accettati e 26 fermate | sì (§1, §2) |
| Guasti messi apposta | `python3 -I fnxir2/test_guasti.py` | 36 su 36 come atteso | sì, righe finali uguali a `risultato_test_guasti.txt` |
| Costo delle abilitazioni (T7) | `python3 -I fnxir2/misura_t7.py` | uguale a `risultato_misura_t7.txt` (con `diff`) | sì |
| 2×PicoRV32, maschera P1 | il comando di §2 (`prova2.py ... --tick 1000 --maschera-p1`) | 6 corse con 0 differenze; hash 8f5342a8…, 46dec5c6…, fe2fe1c2… | sì, uguale a `risultato_due_pico.txt` |
| PicoRV32 a un clock (T8) | `converti.py verilog picorv32.v --top picorv32`, poi `sha256sum` | 72a19ad2…cbeb | sì |
| Controesempi Q5 dei giri 3-6 | `bash prova-divisore/controesempi/misura_q5_giro3.sh` | 13 su 13 FERMATO (Q5) | sì; con i 14 di `risultato_q5_dopo_D7.txt` fanno 27 |
| 300 casi casuali Q5 | `python3 -I q5/casi_q5.py 300 1 6` | accettato_uguale 19, fermato_q5 281 | sì (riga "oggi" della tabella di §5) |
| Guscio, 25 forme SV + 5 C++ (T10) | `python3 -I guscio/misura_t10.py /tmp/rev11e7/t10` | uguale a `risultato_misura_t10.txt` (con `diff`) | sì; conteggi 13+12 e 2+3 giusti |
| Chip miei a due clock nelle forme supportate (`c1`: variabile temporanea con `=` letta prima di essere scritta e scritta sotto `if`; `c4`: memoria scritta con `=` e letta nello stesso blocco; `c7`: `k += 1'b1` e `j ^= x[0]` su 1 bit; `c8`: scrittura con `=` di un bit con indice variabile) | `prova2.py ... --clock clka=2 --clock clkb=6@1 --tick 300 --semi 1` | 0 differenze nei modi v2 e v0 | — |
| Forme mie che devono fermarsi (`v[0]++` su un bit di un vettore, `r.f++` su un campo di una struct, fronte doppio `posedge clka or negedge clka`, `always @(edge clka)`, sotto-modulo con `.clk(~clka)` e `.rst_n(~rst)`, `@(posedge clk)` nel corpo, variabile statica locale) | `converti2.py` / `converti.py` | tutte fermate con un messaggio | — |
| Guscio, 8 forme mie (ingresso o reset cambiato con `=` sul fronte: in un `initial forever`, sul fronte di clkb, sulla discesa di clkb, dentro il generatore del clock prima o dopo il fronte) | `misura_t10.misura_sv` con le forme aggiunte in memoria | 8 su 8: guscio FERMATO; nessuna differenza senza fermata | — |
| **`<=` e `=` sulla stessa variabile nello stesso blocco con fronte** | vedi il rilievo 1 | **accettato, e il risultato è sbagliato** | il contratto non lo dice |

## Esito

**Non pulito.** CRITICO 0, ALTO 1, MEDIO 0, BASSO 0.

Tutte le misure che ho rifatto danno gli stessi numeri dei file dei risultati. I conteggi nei documenti tornano
con i file. Le parti a più clock (domini, discesa, reset attivo basso con `Rp`, porta di clock, abbassamento,
calendario, guscio) non hanno dato differenze nei miei casi senza fermarsi. Il solo errore provato è un buco di
Q5 nel convertitore (rilievo 1): c'era già prima di N5, ma vale anche per la v1 a più clock.

## Rilievi

### 1. ALTO — `<=` e poi `=` sulla stessa variabile nello stesso blocco con fronte: accettato, risultato sbagliato

Dove: `lab/rtl-fpga/fase1/fnxir/converti.py`, `bloccanti_letti_da_altri_blocchi` (righe 364-439).
Questa regola accetta una variabile scritta con `=` se nessun altro la nomina, e qui la variabile è nominata solo
nel suo blocco. Gli altri controlli (`incrementi_di_un_bit`, `scritture_dentro_espressioni`) non la vedono. Il
contratto (`FNX-IR-v2.md` §4) non elenca questa forma, né tra le fermate né tra i limiti. Lo stesso vale per
RISULTATI §1 e `confronto.py`.

Prova A, a due clock, con `converti2` e `prova2.py` (file `/tmp/rev11e7/c/d2.v`):
```verilog
module d2(input clka, input clkb, input [7:0] x, input [7:0] y, output reg [7:0] r, output reg [7:0] z);
  always @(posedge clkb) begin r <= x; r = r + 1; end
  always @(posedge clka) z <= z + y;
endmodule
```
`python3 -I fnxir2/prova2.py d2.v --top d2 --clock clka=2 --clock clkb=6@1 --tick 300 --semi 1,2,3`:
```
seme 1 modo v2: DIFFERENZA: tick attivo 1 (tick base 1): registro r diverso: interprete 0x1, verilator 0xd8
seme 1 modo v0: DIFFERENZA: tick attivo 1 (tick base 1): registro r diverso: interprete 0x1, verilator 0xd8
seme 2 modo v2/v0: ... interprete 0x1, verilator 0xf2
seme 3 modo v2/v0: ... interprete 0x1, verilator 0x8b
```
Il `.fnx2` scritto da `converti2` ha `next %2 = add(r, 1)`: circt-verilog 1.165 ha perso il `<=`. Per lo standard
(IEEE 1800-2017 §4.9.4 e §10.4.2) l'aggiornamento di un `<=` avviene nella regione NBA, dopo le istruzioni con
`=` dello stesso passo, quindi alla fine r = x. È quello che dà Verilator.

Prova B, nel formato dei controesempi del repo (`banco_q.cpp`, `prova_q.py`, 10.000 cicli, semi 7/11/23):
```verilog
// mx.v
module q(input clk, input a, output y_o, output r_o);
  reg [1:0] r = 2'd0;
  reg y = 1'b0, z = 1'b0;
  always @(posedge clk) begin r <= {r[0], a}; r = r + 2'd1; y <= r[0]; z <= r[1]; end
  assign y_o = y; assign r_o = z;
endmodule
// me.v: uguale, con il blocco  begin if (a) r <= 2'd2; r = r + 2'd1; y <= r[0]; z <= r[1]; end
```
| File | `converti.py` di oggi | `converti.py` di db4cba6b (prima di N5) |
|---|---|---|
| `mx.v` | accettato, 7.510 / 7.512 / 7.496 differenze | accettato, 7.510 / 7.512 / 7.496 |
| `me.v` | accettato, 7.477 / 7.575 / 7.603 differenze | accettato, 7.477 / 7.575 / 7.603 |

Programma usato: `/tmp/rev11e7/q/run.sh CONVERTITORE FILE`. Fa le stesse cose di `misura_q5_giro3.sh`:
conversione, Verilator `--timing` con `banco_q.cpp`, `prova_q.py` sui semi 7, 11 e 23.

Le forme vicine che ho provato si fermano già: `llhd.prb` (J2) con `=` prima del `<=`, con `=` su un pezzo della
variabile, e con un task `inout` dopo il `<=`. Si ferma anche la forma con la variabile nominata fuori dal blocco
(Q5). Resta aperta solo la forma "`<=` (anche sotto `if`) seguito da `=` sulla stessa variabile intera".

Voto ALTO: la forma è accettata in silenzio e il risultato è sbagliato in 3 cicli su 4. È lo stesso tipo di buco
che i giri 5 e 6 hanno votato ALTO anche se c'era già prima di N5.

Correzione proposta: in `bloccanti_letti_da_altri_blocchi` (o in una funzione nuova), fermare ogni variabile che
nello stesso blocco con fronte è bersaglio di un `ASSIGNDLY` e ha anche una scrittura non `<=` (`ASSIGN`, `++`,
`+=`, argomento `output`/`inout`). La forma è rara (Verilator stesso dà l'avviso BLKANDNBLK), quindi la fermata
costa poco. Poi aggiungere `mx.v`, `me.v` e `d2.v` ai controesempi, un caso a due clock in `test_converti2.py` e la
forma nel generatore `casi_q5.py`, e scrivere la fermata nel contratto §4.

## Note (non sono rilievi)

- `casi_q5.py` lanciato dalla cartella `n5-clock` scrive nella prima riga "convertitore ../fase1/fnxir/converti.py".
  Il file del repo dice "../../fase1/...": cambia solo la cartella da cui si lancia, il convertitore è lo stesso.
- Nel repo c'è il file non tracciato `gstack/37-review-codice-giro7.md`: non è mio e non l'ho letto.
