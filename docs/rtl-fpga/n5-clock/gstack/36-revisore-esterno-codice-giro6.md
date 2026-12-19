# N5, codice: revisore esterno, giro 6 (19/12/2026)

## Chi sono e cosa ho letto

Sono un'istanza di Claude separata, lanciata come revisore esterno indipendente. Ho ricevuto solo i file e la
domanda. Dei rapporti in `docs/rtl-fpga/n5-clock/gstack/` ho guardato solo i nomi. Non ho aperto cartelle di altri
in `/tmp`. Ho lavorato solo in `/tmp/rev11e6` (TMPDIR lì). Nel repo non ho cambiato niente tranne questo file.

Ho letto:
- `docs/rtl-fpga/n5-clock/RISULTATI-n5.md`, `docs/rtl-fpga/contratti/FNX-IR-v2.md` e le righe MISURATO di
  `PROGETTO-n5.md`;
- `lab/rtl-fpga/n5-clock/fnxir2/` (converti2, fnx2, calendario, abbassa, interprete2, banco2, prova2,
  forme_negedge e i test), `guscio/` (guscio.py, misura_t10.py), `q5/casi_q5.py`, `prova-divisore/controesempi/`
  (script e risultati);
- `git diff db4cba6b HEAD -- lab/rtl-fpga/fase1/fnxir/converti.py`, più le parti di `converti.py` che usa
  (`_stato`, porte delle memorie, `valori_iniziali_non_supportati`).

Domanda: il codice fa quello che dicono RISULTATI e contratto? Ci sono casi accettati e sbagliati in silenzio
rispetto a Verilator? Le misure MISURATO sono vere? I conteggi corrispondono ai file?

## Prove rifatte (programmi del repo)

Tutte con `source /home/claude/strumenti/ambiente.sh` e TMPDIR in `/tmp/rev11e6`. Uscite salvate in
`/tmp/rev11e6/run/`.

| # | Comando | Esito | Uguale al file del repo? |
|---|---|---|---|
| 1 | `python3 -I fnxir2/test_fnx2.py` | uscita 0, `FALLITI: 0`; nel test ho contato 24 testi sbagliati e 3 modelli sbagliati | sì, `diff` vuoto con `risultato_test_fnx2.txt` |
| 2 | `python3 -I fnxir2/test_converti2.py` | 32 su 32 come atteso (8 accettati, 24 fermati) | sì, `diff` vuoto |
| 3 | `python3 -I fnxir2/test_guasti.py` | 36 su 36 (17 righe DIFFERENZA, 19 righe con 0 differenze) | sì, `diff` vuoto |
| 4 | `python3 -I fnxir2/test_cella.py` (scarica EICG_wrapper.v, sha256 controllato) | 9 su 9 | sì, cambia solo il percorso temporaneo in una riga |
| 5 | `python3 -I fnxir2/test_forme.py` | 256 corse da 400 tick attivi, 0 fermate | sì, `diff` vuoto |
| 6 | `python3 -I fnxir2/test_t6.py` | 9 righe × 12 corse = 108, 0 fermate, 322-952 stati diversi | sì, `diff` vuoto |
| 7 | `prova2.py fnxir2/chip/due_pico.v …picorv32.v --top due_pico --clock clka=2 --clock clkb=6@1 --reset a_resetn --reset b_resetn --tick 1000 --maschera-p1` | 3 semi × 2 modi, 0 differenze, 284 registri, 2 memorie, 286 nomi mascherati, 2.479.579 / 2.530.960 / 2.515.635 bit-tick liberi | sì, `diff` vuoto |
| 8 | `python3 -I fnxir2/misura_t7.py` | stessa tabella di RISULTATI §3 | sì, `diff` vuoto |
| 9 | `python3 -I guscio/misura_t10.py` | SV: 13 forme con 0 differenze e 12 fermate; C++: 2 con 0 differenze e 3 con differenze | sì, cambiano solo i percorsi; conteggi uguali a RISULTATI §6 |
| 10 | `python3 -I q5/casi_q5.py 300 1 2` | `accettato_uguale 24, fermato_q5 276` | sì, `diff` vuoto (senza la prima riga) |
| 11 | `misura_q5.sh` e `misura_q5_giro3.sh` | 14 su 14 e 9 su 9 fermati con "(Q5)": 23 su 23 come scritto | sì |
| 12 | `CONV=<converti.py del commit 8f1a7ef1> misura_q5_giro3.sh` | g3 5000/5000/5000, f10 4938/4907/4993, g8 4961/5046/4956 | sì, uguale a `risultato_q5_giro5_prima.txt` |
| 13 | `converti.py verilog picorv32.v --top picorv32`, poi `sha256sum` | `72a19ad2…cbeb` | sì, uguale a RISULTATI §4 |

Tutte le misure MISURATO che ho rifatto tornano uguali ai file. Anche i conteggi dei documenti tornano: 32 casi
(24 fermati e 8 accettati), 17+19=36, 256, 108, 13+12 e 2+3, 23 su 23, le righe della tabella Q5 (lette nei 7 file
dei risultati), i numeri di T7.

## Prove mie (casi nuovi, scritti da me)

| Gruppo | Casi | Esito |
|---|---|---|
| Q5, scritture di 1 bit con `+=`, `^=`, `-=`, `\|=`, `<<=`, `k = k - 1` (banco `prova_q.py`, 3 semi × 10.000 cicli) | 7 | accettati, 0 differenze |
| Q5, `++`/`--` su 1 bit in forme diverse: `++k`, `--k`, `k[0]++`, `k[2]--`, `k[1:1]++`, campo di una struct, `bit`, `logic [0:0]`, dentro un task, in un `always @*`, in un if/else | 12 | tutti fermati: 11 con "(Q5)", 1 da Q2d |
| Q5, variabili con `=` usate solo nel blocco con fronte (registro letto prima di essere scritto, scrittura con condizione, `case`, selezioni di bit, contatore con azzeramento) | 12 | 0 differenze o fermati (Q4, H6-bis, Q5) |
| Più clock, Verilog (`prova2.py`, clk=2 e clk2=6@1, 2 semi × 2 modi × 400 tick attivi): reset con polarità strana, reset parziale, due reset, `iff`, `edge`, un registro su due clock, reset attivo basso su più domini, la stessa porta usata come reset attivo basso e attivo alto, variabili temporanee con reset, memoria scritta in discesa e letta da altri domini (anche con clk2=4@1), clock negati passati a sotto-moduli | 22 chip | accettati con 0 differenze: 8 (C, E, G, P, T3, T4, K1, M1; M1 con due rapporti); fermati con un messaggio: 14 |
| Più clock, FIRRTL: reset asincrono, porta di clock con abilitazione presa da un registro dell'altro dominio, memoria con lettura a latenza 1 sull'altro clock (F1); porta lettura-scrittura con maschera su clock2 e lettura a latenza 2 (F2). Due calendari per chip (2/6@1, e 4@1/6 o 4@1/6@2) | 2 chip × 2 calendari × 3 semi × 2 modi × 600 tick attivi | 0 differenze |
| Guscio (`misura_sv` con forme nuove): `x` cambiato in una coroutine sul fronte, reset cambiati con `=` sul fronte di clka, sulla salita e sulla discesa di clkb, reset in una coroutine, reset e `x` cambiati con `#0` dopo il fronte, clkb fatto in una coroutine con `=` | 8 forme × 3 semi | 5 fermate (corsa); 3 con 0 differenze; **nessuna differenza senza una fermata** |
| Assegnamenti usati come espressione (e `++` negli indici) **fuori** da un blocco con fronte | 16 | 14 con 0 differenze; **2 accettati con 10.000 differenze su 10.000** (rilievo 1) |

Nota, non contata come rilievo: un design con `` `ifdef VERILATOR `` che cambia la logica viene accettato e dà
10.000 differenze su 10.000 (`v1.v`, mio). È già scritto come limite in `lab/rtl-fpga/fase1/banco/confronto.py:11`
("un design con `ifdef VERILATOR` si ferma con una Differenza") e c'era già prima di N5.

## Esito

**Non pulito.** CRITICI 0, ALTI 1, MEDI 0, BASSI 0.

## Rilievi

### 1. ALTO: un assegnamento usato come espressione fuori da un blocco con fronte è accettato, e il modello è diverso da Verilator senza fermarsi

Dove: `lab/rtl-fpga/fase1/fnxir/converti.py:419-426`. Il controllo EXPRSTMT guarda solo la regione di un blocco con
fronte (`con_fronte`, riga 373, più le funzioni chiamate da lì). Un `always @*` o una funzione chiamata da un `assign`
non passano dal controllo.

Prova (file miei; banco e confronto di `prova-divisore/controesempi/`, `banco_q.cpp` e `prova_q.py`, Verilator
`--timing`, 3 semi × 10.000 cicli):

```verilog
// e2.v
module q(input clk, input a, output y_o, output r_o);
  reg y = 1'b0, z = 1'b0;
  reg [1:0] c = 2'd0;
  reg [1:0] w, t;
  always @* begin t = c; w = t + (t += 2'd1); end
  always @(posedge clk) begin c <= c + {1'b0, a}; y <= w[0]; z <= w[1]; end
  assign y_o = y; assign r_o = z;
endmodule
```

- `converti.py verilog e2.v --top q`: **accettato**. Poi interprete contro Verilator: **10000/10000/10000**
  differenze (semi 7/11/23).
- `e1.v`: la stessa espressione dentro `function automatic [1:0] f(...)`, chiamata da `wire [1:0] w = f(c);`:
  **accettato**, 10000/10000/10000 differenze.
- Strada a più clock (`converti2`): `U1.v` (lo stesso `always @*`, `c` su clk e un registro su clk2), con
  `prova2.py --clock clk=2 --clock clk2=6@1`, si ferma al **tick attivo 1** nei due modi: "registro s diverso:
  interprete 0x3, verilator 0x0" (seme 1). Con c = 1: il modello calcola 1 + 2 = 3 (operando sinistro prima),
  Verilator (1+1) + (1+1) = 4, cioè 0 su 2 bit.
- La stessa riga dentro un blocco con fronte (`e2f.v`) si **ferma** con "(Q5) assegnamento usato come espressione":
  la stessa forma passa o si ferma a seconda del tipo di blocco.
- C'era già prima di N5: `converti.py` del commit db4cba6b accetta `e1.v` ed `e2.v`.
- `verilator --lint-only -Wall e2.v` non avvisa (solo DECLFILENAME e PROCASSINIT): chi scrive il chip non viene
  avvisato.

Cosa attenua il rilievo (lo scrivo perché il voto si possa rivedere): lo standard lascia libero l'ordine di
valutazione quando la stessa variabile è letta e scritta nella stessa espressione (IEEE 1800-2017 §11.4.2,
esempio `j = i++ + (i = i - 1)`). Quindi nessuno dei due risultati è "sbagliato" per lo standard. È una forma
rara: le forme con un ordine definito che ho provato (`w = (t += 1) ^ 2`, `if ((t += 1) == 2)`, `w = t++`,
`m[k++] = 1`, `setv(m[k++], 1)`, `{v[i++], v[i++]}`, in un `always @*` o in una funzione) danno 0 differenze. Il voto
ALTO segue la regola che il progetto ha usato finora: la forma con lo stesso ordine libero dentro un blocco con
fronte (`g8.v`, `f10.v`) ha avuto ALTO al giro 5, e la regola D7 dice "meglio fermarsi che sbagliare in silenzio".

Cosa dicono i documenti: il contratto §4 e RISULTATI §1 e §5 limitano la fermata a "in un blocco con fronte". Il
codice fa quello che c'è scritto, ma da nessuna parte si dice che fuori da un blocco con fronte questa forma passa e
può essere diversa da Verilator.

Correzione proposta (una delle due):
1. fermare ogni EXPRSTMT in tutto il design, anche negli `always @*` e nelle funzioni chiamate da fuori. Si fermano
   anche forme giuste, come già succede nei blocchi con fronte (scelta prudente di D7). Aggiungere `e1.v`, `e2.v` ai
   controesempi e una forma comb al generatore `casi_q5.py`;
2. oppure fermare solo un EXPRSTMT la cui variabile scritta è nominata anche in un'altra parte della stessa
   espressione o istruzione (è il caso con ordine libero). Questa strada è più stretta, quindi va misurata con gli
   stessi casi.

In tutti e due i casi va aggiornata la frase del contratto §4 e di RISULTATI §1.

## Cosa non ho trovato

- Nel convertitore a più clock (domini, discesa solo come `negedge porta`, reset attivo basso con `Rp`, porte di
  clock della cella EICG, memorie FIRRTL con porte su clock diversi) nessun caso accettato con differenze: 10 chip
  accettati e provati (8 Verilog e 2 FIRRTL), tutti con 0 differenze. Tutte le forme non supportate che ho provato si
  fermano con un messaggio.
- Nel guscio nessuna forma di banco con differenze senza una fermata (8 forme nuove).
- `abbassa.py` e `interprete2.py` seguono il contratto §1 e §3 (larghezza di `fnx_tick`, `eq`/OR, E = R per il reset
  attivo alto, `mux(E, V, mux(en, mux(R, V, d), q))`, limiti 65.536 e 4.194.304): l'ho controllato leggendo il codice
  e con i modi v2 e v0 sempre uguali in tutte le corse.
