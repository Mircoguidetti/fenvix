# Giro 10, revisore esterno del codice N5

Chi scrive: un'istanza di Claude separata, che ha ricevuto solo i file del repo e la domanda (niente conclusioni
di chi ha scritto il codice, niente rapporti in `gstack/`, niente memoria del progetto). Data: 20/12/2026.
Bersaglio: `git diff 01063dc8 67a7938c` su `lab/rtl-fpga/fase1/fnxir/converti.py`, `lab/rtl-fpga/fase1/prova_pico.py`,
`lab/rtl-fpga/n5-clock/` e i documenti `RISULTATI-n5.md`, `PROGETTO-n5.md`, `FNX-IR-v2.md`.

## Cosa ha verificato / cosa NON ha verificato

Verificato:
- Lettura del diff di `converti.py` (`stato_senza_iniziale`, `_scritture`, `_inserisci_iniziali`, `copie_con_zeri`,
  `_albero_dei_file`, `memorie_tolte`, `_elementi_per_nome`, `registri_diversi_da_zero`), di `prova_pico.py`, di
  `fuzz_n5.py` e dei tre documenti.
- MISURATO: `misura_giro10.sh` rifatto: stesse righe di `risultato_giro10.txt` (y_a4, y_b4 0 differenze; 5 memorie e
  2 interface fermate).
- MISURATO: `misura_giro9.sh` rifatto: x_p2, x_n3, x_p9, x_g1, x_p1, x_p5, x_bl, x_p4z, x_p6b con 0 differenze
  (36 righe su 36), x_p7, x_p7b, x_ua fermati. `misura_giro8.sh` rifatto: rc, rci, cz 0 differenze. `k3.v` con
  `prova2.py`: 0 differenze nei 4 modi/semi. Quindi i "12 accettati, 10 fermati" della sezione 5 tornano.
- MISURATO: `test_converti2.py` rifatto: "risultati: 51 su 51 come atteso".
- MISURATO: `prova_pico.py` rifatto: 621.533 cicli uguali, 150 registri, firmware "ok", `.fnx` con sha256
  975ec181…940a (uguale a quello scritto in `q5/risultato_t8_test_fase1.txt`); i nomi mai stretti sono i 5 dichiarati.
  Inserimenti fatti in PicoRV32: 149 registri azzerati, 4 lasciati alla sonda (`dbg_rs*`), nessuno finito in un
  commento.
- MISURATO: 2×PicoRV32 seme 1 (1000 tick, maschera P1): 0 differenze, 300 registri, 2 memorie, stesso hash della
  tabella.
- MISURATO: prova a caso con seme nuovo 46 (`fuzz_n5.py 400 46 1`): 400 casi, 0 accettati diversi, 26 accettati
  uguali, 374 fermati, 0 errori. Nota: solo il 6,5% dei casi arriva al confronto.
- MISURATO: forme scritte a mano accettate e uguali a Verilator (0 differenze, semi 1 e 2, modi v2 e v0): porte non
  ANSI (`output [3:0] o0; reg [3:0] o0;` e `output reg`), reset asincrono alto e basso che tiene se stesso, `negedge`
  con reset basso, costante senza condizione, `integer`, enum, `always_ff`, porta `output reg`, `initial t = 5;`
  separato. Fermate giuste: registro scritto dal corpo di un task o di una funzione, variabile di package,
  dichiarazione fatta da una macro, `initial` con un fronte nel corpo.

NON verificato:
- Le tabelle della prova a caso dei semi 1 e 2 da 2000 casi (non rifatte: rifatto solo un seme nuovo da 400).
- I semi 2 e 3 di 2×PicoRV32 e le misure dei costi FNX-W.
- I blocchi `generate` contro Verilator: il banco di `prova2.py` non trova i nomi `g_0.h` in Verilator anche con il
  convertitore di 01063dc8 e con un registro con valore iniziale (limite del banco H5 già presente), quindi non ho
  potuto confrontare i valori.

## Rilievi

### 1. ALTO: un `;` in un commento dopo il nome del registro fa finire `initial NOME = 0;` dentro il commento: valore sbagliato in silenzio (nuovo: 01063dc8 si fermava)

`_inserisci_iniziali`, modo "initial": cerca il primo `;` dopo il nome sul testo vero del file (commenti compresi) e
mette lì `initial NOME = 0;`. Se fra il nome e la fine della dichiarazione c'è un commento con un `;`, la frase
finisce dentro il commento, circt-verilog non la vede, ma la voce è contata in `azzerati` e tolta dai `candidati`:
nessun controllo sul MLIR. circt-verilog toglie il registro e mette la costante dal tick 0.

Prova 1, porta ANSI (`/tmp/r46/c1.v`):

```verilog
// porta registro con commento che contiene ';'
module q(input clk, input c,
  output reg [3:0] o0,  // uscita; registro
  output [3:0] o1
);
  reg [3:0] k = 4'd0;
  always @(posedge clk) k <= k + 4'd1;
  always @(posedge clk) if (c) o0 <= 4'd4;
  assign o1 = k;
endmodule
```

Comando (dalla radice del repo, come `misura_giro10.sh`): `python3 -I lab/rtl-fpga/n5-clock/fnxir2/prova2.py
/tmp/r46/c1.v --top q --clock clk=2 --tick 200 --semi 1,2`

```
  seme 1 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 1 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 2 modo v2: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
  seme 2 modo v0: DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0
```

Convertitore di 01063dc8 (git archive in `/tmp/r46/vecchio`, stesso banco): `ERRORE del convertitore: ... registro
senza valore iniziale tolto da circt-verilog: q.o0 (e,3:20,3:22) ...` (fermata giusta).

Prova 2, dichiarazione nel corpo su due righe (`/tmp/r46/c6.v`):

```verilog
module q(input clk, input c, input [3:0] d, output [3:0] o0, output [3:0] o1);
  reg [3:0] k = 4'd0;
  reg [3:0] t,   // stato; vale 4 dopo c
            u;
  always @(posedge clk) k <= k + 4'd1;
  always @(posedge clk) begin if (c) t <= 4'd4; u <= d; end
  assign o0 = t; assign o1 = k ^ u;
endmodule
```

Stesso comando: `DIFFERENZA: tick attivo 0 (tick base 0): uscita o0 diversa: interprete 0x4, verilator 0x0` nei 4
casi (semi 1 e 2, modi v2 e v0). Con 01063dc8: fermato (`q.t (e,4:13,4:14)`).

Perché ALTO e non CRITICO: serve un commento con `;` fra il nome e il `;` che chiude la dichiarazione (o l'intestazione
del modulo per una porta ANSI); succede anche con un commento `/* ...; ... */`. I commenti nelle liste di porte sono
comuni. In PicoRV32 non succede (controllato: nessuno dei 149 inserimenti cade in un commento).
Come si sistema (proposta): cercare il `;` sul testo con commenti e stringhe sostituiti da spazi della stessa
lunghezza, oppure controllare dopo la conversione che ogni registro azzerato sparito sia davvero passato da un
valore iniziale (per esempio rimettere nei `candidati` le voci il cui inserimento non è seguito, nel testo senza
commenti, dalla frase).

### 2. BASSO: registro in discesa dichiarato sulla stessa riga dopo un registro azzerato: fermata sbagliata (dichiarata nei documenti come STIMATA; ora MISURATA)

`/tmp/r46/n1.v`:

```verilog
module q(input clk, input c, input [3:0] d, output [3:0] o0, output [3:0] o1);
  reg [3:0] a; reg [3:0] b = 4'd0;
  always @(posedge clk) a <= d;
  always @(negedge clk) if (c) b <= b + 4'd1;
  assign o0 = a; assign o1 = b;
endmodule
```

Convertitore di oggi: `ErroreConversione: registro alla riga 14: clock in discesa non scritto come `negedge porta`
nel sorgente, o registro scritto da più di un blocco always (con fronti diversi): non supportato (D2)`. Lo stesso
design con le due dichiarazioni su righe diverse (`n2.v`) passa con 0 differenze; con 01063dc8 `n1.v` passa con 0
differenze (semi 1 e 2, modi v2 e v0). Causa: `initial a = 0;` sposta la colonna di `b` nella copia e
`forme_negedge` cerca (nome del file, riga, colonna). Non è una differenza silenziosa e i documenti (RISULTATI
sezione 1 "NON verificato", FNX-IR-v2 "Limiti") la dichiarano; il messaggio però è fuorviante ("riga 14" è una riga
del MLIR, e il sorgente è proprio `negedge porta`). Basta che il messaggio lo dica, o che le posizioni di
`forme_negedge` si leggano dalle copie.

### Nota (non contata come rilievo)

Memoria a due dimensioni scritta con dati (`reg [3:0] M [0:1][0:7]`): circt-verilog la tiene come
`%M = seq.firreg ... : !hw.array<2xarray<8xi4>>`, ma l'espressione `:\s*!hw\.array<[^>]*>\s*$` di `memorie_tolte` non
accetta il tipo annidato e il messaggio dice "memoria che circt-verilog non tiene come memoria". La conversione si
ferma comunque anche con 01063dc8 (`registro M di tipo !hw.array<2xarray<8xi4>> non supportato`), quindi non cambia
cosa si accetta; cambia solo il motivo scritto.

## Esito

**NON PULITO**: 0 critici, 1 alto, 0 medi, 1 basso (provati).
- ALTO 1: `;` in un commento dopo il nome → `initial NOME = 0;` dentro il commento → valore sbagliato in silenzio
  (0x4 contro 0x0 al tick 0); nuovo rispetto a 01063dc8, che si fermava.
- BASSO 2: registro in discesa sulla stessa riga dopo un registro azzerato → fermata sbagliata con messaggio
  fuorviante (limite già dichiarato nei documenti come stimato; nuovo rispetto a 01063dc8).
Le misure dei documenti che ho rifatto (controesempi dei giri 8, 9 e 10, `test_converti2` 51/51, PicoRV32 con
`prova_pico.py` e sha256, 2×PicoRV32 seme 1) tornano.
