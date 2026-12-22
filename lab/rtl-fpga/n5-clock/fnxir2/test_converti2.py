"""Test di converti2 (T2, T5): forme accettate e forme che si fermano con un messaggio (D2, D4, D5, D6).

Ogni caso è un piccolo Verilog scritto qui; per i casi accettati si controlla anche la forma della v2 (domini, areset).
I casi accettati passano poi contro Verilator in test_forme.py (con e senza --public-flat-rw).
Uso: python3 -I test_converti2.py
"""
import os
import sys
import tempfile

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import converti2 as C2  # noqa: E402
import converti as C  # noqa: E402
import fnx2  # noqa: E402
import abbassa as AB  # noqa: E402
import calendario as cal  # noqa: E402

RIS = []

INTESTA = "module t(input clk, input clk2, input rst, input rst_n, input a, input [7:0] x, output [7:0] y);\n"
CASI = {
    # nome: (corpo, clock, atteso: None = accettato, altrimenti parola del messaggio)
    "posedge semplice": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r;", ["clk=2"], None),
    "negedge porta": ("reg [7:0] r; always @(negedge clk) r <= x; assign y = r;", ["clk=2"], None),
    "negedge clock + negedge reset": ("reg [7:0] r; always @(negedge clk or negedge rst_n) if (!rst_n) r <= 1; "
                                      "else r <= x; assign y = r;", ["clk=2"], None),
    "negedge clock + posedge reset": ("reg [7:0] r; always @(negedge clk or posedge rst) if (rst) r <= 1; "
                                      "else r <= x; assign y = r;", ["clk=2"], None),
    "posedge clock + negedge reset": ("reg [7:0] r; always @(posedge clk or negedge rst_n) if (!rst_n) r <= 5; "
                                      "else r <= r + x; assign y = r;", ["clk=2"], None),
    "due clock": ("reg [7:0] r, s; always @(posedge clk) r <= x; always @(posedge clk2) s <= r; "
                  "assign y = s;", ["clk=2", "clk2=4@1"], None),
    "discesa da filo negato": ("wire nclk = ~clk; reg [7:0] r; always @(posedge nclk) r <= x; assign y = r;",
                               ["clk=2"], "logica"),
    "reset basso da filo negato": ("wire r0 = ~rst_n; reg [7:0] r; always @(posedge clk or posedge r0) "
                                   "if (r0) r <= 1; else r <= x; assign y = r;", ["clk=2"], "negedge porta"),
    "reset da logica": ("wire r0 = rst & a; reg [7:0] r; always @(posedge clk or posedge r0) if (r0) r <= 1; "
                        "else r <= x; assign y = r;", ["clk=2"], "porta di 1 bit"),
    "reset basso da logica": ("wire r0 = rst_n | a; reg [7:0] r; always @(posedge clk or negedge r0) "
                              "if (!r0) r <= 1; else r <= x; assign y = r;", ["clk=2"], "porta di 1 bit"),
    "clock generato (divisore)": ("reg dv = 0; reg [7:0] r; always @(posedge clk) dv <= ~dv; "
                                  "always @(posedge dv) r <= x; assign y = r;", ["clk=2"], "generato"),
    "porta di clock a mano (and)": ("wire g = clk & a; reg [7:0] r; always @(posedge g) r <= x; assign y = r;",
                                    ["clk=2"], "logica"),
    "clock non dichiarato": ("reg [7:0] r, s; always @(posedge clk) r <= x; always @(posedge clk2) s <= r; "
                             "assign y = s;", ["clk=2"], "non dichiarato"),
    "--clock su porta non clock": ("reg [7:0] r; always @(posedge clk) r <= x ^ {7'b0, a}; assign y = r;",
                                   ["clk=2", "a=2"], "ingresso di dati"),
    "clock usato come dato": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r ^ {7'b0, clk};",
                              ["clk=2"], "dato"),
    "discesa da filo negato, secondo clock": ("wire nclk = ~clk2; reg [7:0] r, s; always @(posedge clk) s <= x; "
                                              "always @(posedge nclk) r <= s; assign y = r;", ["clk=2", "clk2=4"],
                                              "dati"),
    "clock dichiarato e non usato": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r;",
                                     ["clk=2", "clk2=4"], "non è usata"),
    "periodo dispari": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r;", ["clk=3"], "non pari"),
    "fase troppo grande": ("reg [7:0] r; always @(posedge clk) r <= x; assign y = r;", ["clk=4@2"], "fuori"),
    # revisori del codice, giro 1
    "registri con e senza reset nello stesso always (llhd.process)": (
        "reg [7:0] q, p, s; always @(posedge clk or posedge rst) if (rst) q <= 8'd0; else begin q <= x; p <= q; end "
        "always @(posedge clk2) s <= s + p; assign y = q ^ p ^ s;", ["clk=2", "clk2=6@1"], "llhd.process"),
    "memoria scritta da due clock": ("reg [7:0] m [0:3]; always @(posedge clk) m[x[1:0]] <= x; "
                                     "always @(posedge clk2) m[x[3:2]] <= x; assign y = m[x[5:4]];",
                                     ["clk=2", "clk2=6@1"], "più di un blocco"),
    "memoria scritta da due blocchi con lo stesso clock": ("reg [7:0] m [0:3]; always @(posedge clk) m[x[1:0]] <= x; "
                                                           "always @(posedge clk) m[x[3:2]] <= x; assign y = m[x[5:4]];",
                                                           ["clk=2"], "più di un blocco"),
    "registro scritto da due clock": ("reg [7:0] q; always @(posedge clk) if (a) q <= x; "
                                      "always @(posedge clk2) if (!a) q <= ~x; assign y = q;",
                                      ["clk=2", "clk2=6@1"], "più di un blocco"),
    "registro scritto da posedge e negedge di due clock": ("reg [7:0] q; always @(posedge clk) if (a) q <= x; "
                                                           "always @(negedge clk2) if (!a) q <= ~x; assign y = q;",
                                                           ["clk=2", "clk2=6@1"], "più di un blocco"),
    "variabile temporanea con `=` e reset attivo basso": (
        "reg [7:0] q, p, t; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'd4; "
        "else begin t = x + q; q <= t ^ p; end always @(posedge clk2) p <= p + q; assign y = q ^ p;",
        ["clk=2", "clk2=6@1"], "variabile temporanea"),
    # revisione gstack del codice, giro 5: `++` su 1 bit (circt-verilog toglie la scrittura) e assegnamento usato
    # come espressione con la variabile nell'indice a sinistra
    "`++` su un registro di 1 bit, due clock": ("reg k = 1'b0; reg [7:0] r, s; always @(posedge clk) begin k++; "
                                               "r <= x ^ {7'b0, k}; end always @(posedge clk2) s <= r; assign y = s;",
                                               ["clk=2", "clk2=6@1"], "`++` o `--`"),
    "assegnamento usato come espressione, due clock": ("reg [1:0] m = 2'b0; reg k = 1'b0; reg [7:0] s; "
                                                      "always @(posedge clk) m[k] <= a ^ (k += 1'b1); "
                                                      "always @(posedge clk2) s <= {6'b0, m}; assign y = s;",
                                                      ["clk=2", "clk2=6@1"], "usato come espressione"),
    # giro 6: assegnamento usato come espressione fuori dai blocchi con fronte; funzione che scrive una variabile del
    # modulo
    "assegnamento usato come espressione in always @*, due clock": (
        "reg [7:0] t, w, s; always @* begin t = x; w = t + (t += 8'd1); end always @(posedge clk) s <= w; "
        "reg [7:0] u; always @(posedge clk2) u <= s; assign y = u;", ["clk=2", "clk2=6@1"], "usato come espressione"),
    "funzione che scrive una variabile del modulo, due clock": (
        "reg [1:0] k = 2'd0; reg [3:0] m = 4'd0; reg [7:0] s; function bit g(input b); k = k + 2'd1; g = b; "
        "endfunction always @(posedge clk) m[k] <= g(a); always @(posedge clk2) s <= {4'd0, m}; assign y = s;",
        ["clk=2", "clk2=6@1"], "una variabile non sua"),
    # giro 7: `<=` e poi `=` sulla stessa variabile nello stesso blocco con fronte (circt-verilog perde il `<=`)
    "<= e = sulla stessa variabile, due clock": (
        "reg [7:0] r, z; always @(posedge clk2) begin r <= x; r = r + 8'd1; end always @(posedge clk) z <= z + r; "
        "assign y = z;", ["clk=2", "clk2=6@1"], "anche con `=`"),
    "k++ su un registro di 2 bit, accettato": ("reg [1:0] k = 2'b0; reg [7:0] r; always @(posedge clk) begin k++; "
                                                "r <= x ^ {6'b0, k}; end assign y = r;", ["clk=2"], None),
    "65535 tick attivi, al limite": ("reg [7:0] r, s; always @(posedge clk) r <= x; always @(posedge clk2) s <= r; "
                                    "assign y = s;", ["clk=2", "clk2=131070"], None),
    "65537 tick attivi, oltre il limite": ("reg [7:0] r, s; always @(posedge clk) r <= x; "
                                             "always @(posedge clk2) s <= r; assign y = s;",
                                             ["clk=2", "clk2=131074"], "più di 65536"),
    # revisore esterno del codice, giro 5: il limite del periodo comune non aveva un caso (lo ferma abbassa.py)
    "periodo comune oltre il limite": ("reg [7:0] r, s; always @(posedge clk) r <= x; "
                                       "always @(posedge clk2) s <= r; assign y = s;",
                                       ["clk=4096", "clk2=4098"], "troppo grande"),
    # revisione gstack del codice, giro 8: registro con reset asincrono, senza valore iniziale, che tiene se stesso
    # (circt-verilog lo sostituisce con la costante di reset, Verilator dà X prima del primo reset)
    # giro 10 (decisione di Mirco del 20/12): il convertitore dà 0 ai registri semplici senza valore iniziale, e queste
    # forme, fermate dai giri 8 e 9, accettate con 0 dal giro 10 al giro 14; dal piano C (giro 14) le ferma di nuovo la sonda
    "registro senza valore iniziale che tiene se stesso, reset asincrono, due clock, fermato dalla sonda dal piano C": (
        "reg [3:0] r; reg [7:0] z = 8'd0; always @(negedge clk2 or negedge rst_n) if (!rst_n) r <= 4'd13; "
        "else r <= r; always @(posedge clk) z <= x ^ {4'b0, r}; assign y = z;", ["clk=2", "clk2=6@1"], "registro senza valore iniziale tolto"),
    "lo stesso registro con valore iniziale, accettato": (
        "reg [3:0] r = 4'd7; reg [7:0] z = 8'd0; always @(negedge clk2 or negedge rst_n) if (!rst_n) r <= 4'd13; "
        "else r <= r; always @(posedge clk) z <= x ^ {4'b0, r}; assign y = z;", ["clk=2", "clk2=6@1"], None),
    # prova a caso dopo il giro 8: lo stesso anche senza reset (`if (c) r <= costante`): circt-verilog lo toglie se
    # può valere solo una costante o tenere se stesso; sbagliato solo se la costante non è 0
    "registro senza valore iniziale che vale 4 o tiene se stesso, senza reset, due clock, fermato dalla sonda dal piano C": (
        "reg [3:0] r; reg [7:0] z = 8'd0; always @(posedge clk2) if (x[0]) r <= 4'd4; "
        "always @(posedge clk) z <= x ^ {4'b0, r}; assign y = z;", ["clk=2", "clk2=6@1"], "registro senza valore iniziale tolto"),
    "registro senza valore iniziale che vale 0 o tiene se stesso, accettato": (
        "reg [3:0] r, m; reg [7:0] z = 8'd0; always @(posedge clk2 or posedge rst) if (rst) begin r <= 4'd0; "
        "m <= 4'd1; end else begin if (x[0]) r <= 4'd0; m <= x[3:0]; end "
        "always @(posedge clk) z <= x ^ {4'b0, r}; assign y = z;", ["clk=2", "clk2=6@1"], None),
    # rilettura del giro 8 (gstack/41, gstack/42): tipi packed, variabili di stato scritte con `=`, memorie, enum
    "struct packed senza valore iniziale che vale 5a o tiene se stessa": (
        "typedef struct packed { logic [3:0] p; logic [3:0] q; } s_t; s_t r; reg [7:0] z = 8'd0; "
        "always @(posedge clk2) if (x[0]) r <= 8'h5a; always @(posedge clk) z <= x ^ r; assign y = z;",
        ["clk=2", "clk2=6@1"], "senza valore iniziale tolto"),
    "variabile di stato scritta solo con = che vale 4 o tiene se stessa, fermato dalla sonda dal piano C": (
        "reg [3:0] t; reg [7:0] z = 8'd0; always @(posedge clk) begin if (x[0]) t = 4'd4; z <= x ^ {4'b0, t}; end "
        "assign y = z;", ["clk=2"], "registro senza valore iniziale tolto"),
    "memoria senza valore iniziale scritta solo con costanti": (
        "reg [3:0] m [0:1]; always @(posedge clk) if (a) begin m[0] <= 4'd5; m[1] <= 4'd6; end "
        "assign y = {m[1], m[0]};", ["clk=2"], "non tiene come memoria"),
    "enum senza valore iniziale con reset al valore 0, accettato": (
        "typedef enum logic [1:0] {A = 2'd0, B = 2'd2} e_t; e_t s; reg [7:0] z = 8'd0, w = 8'd0; "
        "always @(posedge clk2 or posedge rst) if (rst) s <= A; else s <= s; always @(posedge clk2) w <= x; "
        "always @(posedge clk) z <= w ^ {6'b0, s}; assign y = z;", ["clk=2", "clk2=6@1"], None),
    # giro 9 (gstack/43, gstack/44): forme nuove; giro 10: le prime due accettate con 0 (dal piano C fermate dalla sonda), le memorie e l'interface
    # fermate dal controllo di classe
    "variabile di stato scritta da una funzione void con argomento output, fermato dalla sonda dal piano C": (
        "reg [3:0] r = 4'd0; reg [3:0] t; function automatic void setv(output logic [3:0] o, input logic [3:0] v); "
        "o = v; endfunction always @(posedge clk) begin r <= t; if (a) setv(t, 4'd4); end assign y = {4'b0, r};",
        ["clk=2"], "registro senza valore iniziale tolto"),
    "registro scritto da always_ff senza valore iniziale, fermato dalla sonda dal piano C": (
        "logic [3:0] r1, r2; reg [7:0] z = 8'd0; always_ff @(posedge clk) begin if (x[0]) r1 <= 4'd4; "
        "r2 <= x[3:0]; end always @(posedge clk) z <= x ^ {r2, r1}; assign y = z;", ["clk=2"], "registro senza valore iniziale tolto"),
    "memoria con un elemento costante e uno con dati": (
        "reg [3:0] m [0:1]; always @(posedge clk) if (a) begin m[0] <= 4'd5; m[1] <= x[3:0]; end "
        "assign y = {m[1], m[0]};", ["clk=2"], "non tiene come memoria"),
    "memoria che tiene se stessa scritta a mano": (
        "reg [3:0] m [0:1]; always @(posedge clk) if (a) begin m[0] <= 4'd5; m[1] <= 4'd6; end else begin "
        "m[0] <= m[0]; m[1] <= m[1]; end assign y = {m[1], m[0]};", ["clk=2"], "non tiene come memoria"),
    "memoria scritta tutta insieme con costanti": (
        "reg [3:0] m [0:1]; always @(posedge clk) if (a) m <= '{4'd5, 4'd6}; "
        "assign y = {m[1], m[0]};", ["clk=2"], "non tiene come memoria"),
    "memoria di un elemento scritta con dati, accettata": (
        "reg [7:0] m [0:0]; always @(posedge clk) if (a) m[0] <= x; assign y = m[0];", ["clk=2"], None),
    "memoria vera scritta con dati, accettata": (
        "reg [7:0] m [0:15]; always @(posedge clk) if (a) m[x[3:0]] <= x; assign y = m[x[7:4]];", ["clk=2"], None),
    # giro 10, prova a caso (seme 1, caso 875): memoria piccola con dati in un sotto-modulo con due parametri; prima
    # si fermava per sbaglio (i registri per elemento si contavano solo nel primo hw.module)
    "memoria piccola con dati in un sotto-modulo usato con due parametri, accettata": (
        "wire [3:0] y0, y1; s #(.K(4'd6)) u0(.clk(clk), .x(x[3:0]), .a(a), .y(y0)); "
        "s #(.K(4'd9)) u1(.clk(clk), .x(x[3:0]), .a(a), .y(y1)); assign y = {y1, y0};\nendmodule\n"
        "module s #(parameter [3:0] K = 4'd0)(input clk, input [3:0] x, input a, output [3:0] y); "
        "reg [3:0] sm [0:1]; always @(posedge clk) if (a) begin sm[0] <= K ? x : 4'd5; sm[1] <= K ? x : 4'd6; end "
        "assign y = sm[x[1]];", ["clk=2"], None),
    # giro 14 (richiesta di Mirco del 22/12, prova U5 fpga_ram_varianti3.v): una memoria in un sotto-modulo usato con
    # 3 insiemi di parametri si fermava per sbaglio (voci contate in ogni variante, `seq.firmem.read_port` contato)
    "memoria vera in un sotto-modulo usato con tre larghezze, accettata": (
        "wire [7:0] y0; wire [5:0] y1; wire [1:0] y2; m #(.W(8)) u0(.clk(clk), .a(x[3:0]), .w(a), .d(x), .q(y0)); "
        "m #(.W(6)) u1(.clk(clk), .a(x[3:0]), .w(a), .d(x[5:0]), .q(y1)); "
        "m #(.W(2)) u2(.clk(clk), .a(x[3:0]), .w(a), .d(x[1:0]), .q(y2)); assign y = y0 ^ {y1, y2};\nendmodule\n"
        "module m #(parameter W = 2)(input clk, input [3:0] a, input w, input [W-1:0] d, output [W-1:0] q); "
        "reg [W-1:0] qr = 0; reg [W-1:0] mem [0:15]; always @(posedge clk) if (w) begin mem[a] <= d; qr <= d; end "
        "else qr <= mem[a]; assign q = qr;",
        ["clk=2"], None),
    "memoria piccola in un sotto-modulo con tre parametri, in uno scritta solo con costanti": (
        "wire [3:0] y0, y1, y2; s3 #(.K(4'd6)) u0(.clk(clk), .x(x[3:0]), .a(a), .y(y0)); "
        "s3 #(.K(4'd9)) u1(.clk(clk), .x(x[3:0]), .a(a), .y(y1)); "
        "s3 #(.K(4'd0)) u2(.clk(clk), .x(x[3:0]), .a(a), .y(y2)); assign y = {y1 ^ y2, y0};\nendmodule\n"
        "module s3 #(parameter [3:0] K = 4'd0)(input clk, input [3:0] x, input a, output [3:0] y); "
        "reg [3:0] sm [0:1]; always @(posedge clk) if (a) begin sm[0] <= K ? x : 4'd5; sm[1] <= K ? x : 4'd6; end "
        "assign y = sm[x[1]];", ["clk=2"], "non tiene come memoria"),
    "memoria vera in un sotto-modulo con tre parametri, in uno scritta solo con costanti, accettata": (
        "wire [3:0] y0, y1, y2; s4 #(.K(4'd6)) u0(.clk(clk), .x(x[3:0]), .a(a), .y(y0)); "
        "s4 #(.K(4'd9)) u1(.clk(clk), .x(x[3:0]), .a(a), .y(y1)); "
        "s4 #(.K(4'd0)) u2(.clk(clk), .x(x[3:0]), .a(a), .y(y2)); assign y = {y1 ^ y2, y0};\nendmodule\n"
        "module s4 #(parameter [3:0] K = 4'd0)(input clk, input [3:0] x, input a, output [3:0] y); "
        "reg [3:0] sm [0:15]; always @(posedge clk) if (a) sm[x] <= K ? x : 4'd5; "
        "assign y = sm[x];", ["clk=2"], None),
    # giro 10 (gstack/45, gstack/46): copie con gli zeri; valori contro Verilator in
    # prova-divisore/controesempi/risultato_giro11.txt
    "registro con commento che contiene un punto e virgola nella dichiarazione, fermato dalla sonda dal piano C": (
        "reg [3:0] t, // stato; vedi sotto\n            p = 4'd0;\n  always @(posedge clk) begin if (a) t <= 4'd4; "
        "p <= p + 4'd1; end assign y = {p, t};", ["clk=2"], "registro senza valore iniziale tolto"),
    "registro con commento a blocco che contiene un punto e virgola, fermato dalla sonda dal piano C": (
        "reg [3:0] t /* stato; 4 bit */; always @(posedge clk) if (a) t <= 4'd4; assign y = {4'b0, t};",
        ["clk=2"], "registro senza valore iniziale tolto"),
    "ifdef dentro la dichiarazione: niente 0, resta la sonda": (
        "reg [3:0] t,\n`ifdef LARGO\n            p;\n`else\n            p2;\n`endif\n"
        "  always @(posedge clk or posedge rst) if (rst) t <= 4'd3; else t <= t; always @(posedge clk) p2 <= x[3:0]; "
        "assign y = {p2, t};", ["clk=2"], "registro senza valore iniziale tolto"),
    "reset da filo negato dopo un registro azzerato sulla stessa riga": (
        "reg [3:0] q1; reg [3:0] b;   reg [3:0] c = 4'd0; wire rn = ~rst_n; always @(posedge clk) q1 <= x[3:0]; "
        "always @(posedge clk or posedge rn) if (rn) b <= 4'd5; else b <= q1; assign y = {b, q1} ^ {4'b0, c};",
        ["clk=2"], "D6"),
    "discesa dopo un registro azzerato sulla stessa riga, accettata": (
        "reg [3:0] q1; reg [3:0] b = 4'd0; always @(posedge clk) q1 <= x[3:0]; "
        "always @(negedge clk) if (a) b <= b + 4'd1; assign y = {b, q1};", ["clk=2"], None),
    # giro 11 (gstack/47, gstack/48): Verilator conta un commento `/* */` come una colonna; valori contro Verilator in
    # prova-divisore/controesempi/risultato_giro12.txt e in test_forme
    # giro 12 (gstack/49, gstack/50): con la colonna di Verilator non usabile lo 0 non si scrive più (decisione di
    # Mirco del 21/12, "Torno al ripiego del giro 11"): decide la sonda
    "commento a blocco prima del nome con il nome dentro: niente 0, la sonda ferma": (
        "/*reg [3:0] t;*/ reg [3:0] t;\n  always @(posedge clk) if (a) t <= 4'd4; assign y = {4'b0, t};",
        ["clk=2"], "registro senza valore iniziale tolto"),
    "commento a blocco su due righe prima del nome: niente 0, la sonda ferma": (
        "/* versione vecchia:\n            t; */ reg [3:0] t;\n  always @(posedge clk) if (a) t <= 4'd4; "
        "assign y = {4'b0, t};", ["clk=2"], "registro senza valore iniziale tolto"),
    "commento a blocco prima del nome e il nome ripetuto sulla riga: niente 0, resta la sonda": (
        "/*reg [3:0] t;*/ reg [3:0] t; always @(posedge clk) if (a) t <= 4'd4; assign y = {4'b0, t};",
        ["clk=2"], "registro senza valore iniziale tolto"),
    "commento a blocco prima del nome e registro scritto solo con 0 accettato dalla sonda": (
        "/*reg [3:0] t;*/ reg [3:0] t;\n  always @(posedge clk) if (a) t <= 4'd0; reg [3:0] p = 4'd0; "
        "always @(posedge clk) p <= p + x[3:0]; assign y = {p, t};",
        ["clk=2"], None),
    "identificatore con escape uguale a un nome in un attributo sulla stessa riga: niente 0, la sonda ferma": (
        "(* u, keep *) reg [3:0] \\u ;\n  always @(posedge clk) if (a) u <= 4'd4; assign y = {4'b0, u};",
        ["clk=2"], "registro senza valore iniziale tolto"),
    "variabile scritta con always_ff in una variante e always nell altra, fermato dalla sonda dal piano C": (
        "wire [3:0] y0, y1; s #(.P(0)) u0(.clk(clk), .x(x[3:0]), .y(y0)); s #(.P(1)) u1(.clk(clk), .x(x[3:0]), "
        ".y(y1)); assign y = {y1, y0};\nendmodule\nmodule s #(parameter P = 0) (input clk, input [3:0] x, "
        "output [3:0] y); logic [3:0] t; if (P) begin : gf always_ff @(posedge clk) if (x[0]) t <= 4'd4; end "
        "else begin : ga always @(posedge clk) if (x[1]) t <= 4'd6; end assign y = t;", ["clk=2"], "registro senza valore iniziale tolto"),
    # giro 13 (gstack/51, gstack/52): posizione di Verilator diversa dal testo che legge circt-verilog; dal giro 14
    # il convertitore controlla nel testo di circt-verilog che lo 0 sia arrivato (zeri_arrivati), se no decide la sonda
    "ifdef VERILATOR con la dichiarazione nei due rami, lo 0 non arriva e la sonda ferma": (
        "`ifdef VERILATOR\n  reg [3:0] t /* verilator public */;\n`else\n  reg [3:0] t;\n`endif\n"
        "  always @(posedge clk) if (a) t <= 4'd4; assign y = {4'b0, t};", ["clk=2"],
        "registro senza valore iniziale tolto"),
    "ifdef VERILATOR con lo stesso registro scritto con dati, la sonda accetta": (
        "`ifdef VERILATOR\n  reg [3:0] t;\n`else\n  reg [3:0] t;\n`endif\n"
        "  reg [3:0] p = 4'd0; always @(posedge clk) begin t <= t + x[3:0]; p <= p ^ t; end assign y = {p, t};",
        ["clk=2"], None),
    "reset da filo negato dopo un commento a blocco sulla stessa riga": (
        "wire rn = ~rst_n; /*xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx*/ reg [3:0] b = 4'd0; "
        "always @(posedge clk or posedge rn) if (rn) b <= 4'd5; else b <= b + x[3:0]; assign y = {4'b0, b};",
        ["clk=2"], "D6"),
}

# strada FIRRTL: clock scelto con un mux (seq.clock_mux)
FIR_CLOCK_MUX = """FIRRTL version 4.0.0
circuit Cm :
  public module Cm :
    input clock : Clock
    input clock2 : Clock
    input sel : UInt<1>
    input x : UInt<8>
    output y : UInt<8>
    node c = mux(sel, clock, clock2)
    reg r : UInt<8>, c
    connect r, tail(add(r, x), 1)
    connect y, r
"""


def prova_caso(nome, corpo, clock, atteso, cartella):
    file_v = os.path.join(cartella, nome.replace(" ", "_").replace("/", "_").replace("(", "").replace(")", "")
                          .replace("+", "p").replace("-", "") + ".v")
    with open(file_v, "w") as f:
        f.write(INTESTA + "  " + corpo + "\nendmodule\n")
    try:
        cl = C2.leggi_clock(clock)
        testo, _i = C.mlir_da_verilog([file_v], "t")
        forme = C2._forme_negedge([file_v], "t", ())
        f2, _r = C2.converti2_testo(testo, "verilog", cl, forme)
        f2.testo()
        fnx2.leggi_testo(f2.testo())
        _g, info = AB.abbassa(f2)
        esito, msg = None, f"accettato: domini {sorted(set(d for d, _p in f2.dom_reg.values()))}, " \
                           f"areset {len(f2.areset)}, {info['tick_attivi']} tick attivi"
    except (C.ErroreConversione, fnx2.ErroreFnx2, cal.ErroreCalendario) as e:
        esito, msg = "fermato", str(e)
    ok = (atteso is None and esito is None) or (atteso is not None and esito == "fermato" and atteso in msg)
    RIS.append(ok)
    print(f"{'OK ' if ok else 'NO '} {nome}: {msg[:200]}")


def main():
    cartella = tempfile.mkdtemp(prefix="n5conv_")
    for nome, (corpo, clock, atteso) in CASI.items():
        prova_caso(nome, corpo, clock, atteso, cartella)
    fir = os.path.join(cartella, "cm.fir")
    with open(fir, "w") as f:
        f.write(FIR_CLOCK_MUX)
    try:
        testo, _i = C.mlir_da_firrtl(fir)
        C2.converti2_testo(testo, "firrtl", C2.leggi_clock(["clock=2", "clock2=4@1"]), None)
        esito, msg = None, "accettato"
    except (C.ErroreConversione, fnx2.ErroreFnx2) as e:
        esito, msg = "fermato", str(e)
    ok = esito == "fermato" and "seq.clock_mux" in msg and "non supportato" in msg
    RIS.append(ok)
    print(f"{'OK ' if ok else 'NO '} clock scelto con un mux (FIRRTL): {msg[:200]}")
    print(f"risultati: {sum(RIS)} su {len(RIS)} come atteso")
    return 0 if all(RIS) else 1


if __name__ == "__main__":
    sys.exit(main())
