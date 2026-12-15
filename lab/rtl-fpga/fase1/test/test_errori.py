"""Test S9 (errori attesi): ogni forma fuori dal supporto v0 deve fermare la conversione con un messaggio chiaro,
mai dare un FNX-IR sbagliato in silenzio (J2, G4, H1, L1, Q1, Q2, Q2e, Q2f, Q4, S8c-bis, S8d).

Ogni caso: sorgente, strada, pezzo di testo atteso nel messaggio d'errore. Il test passa se la conversione si ferma
con ErroreConversione e il messaggio contiene il pezzo atteso.
Uso: python3 -I test/test_errori.py
"""
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "fnxir"))
import converti  # noqa: E402

CASI = [
    ("porta_ansi_con_valore", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] r = 8'h5a);\n"
     "  always @(posedge clk) r <= r + a;\nendmodule\n", "valore iniziale su una porta"),
    ("porta_non_ansi_con_valore", "verilog",
     "module T(clk, a, r);\n  input clk; input [7:0] a;\n  output reg [7:0] r = 8'h5a;\n"
     "  always @(posedge clk) r <= r + a;\nendmodule\n", "valore iniziale su una porta"),
    ("porta_con_valore_in_file_incluso", "verilog",
     "module T(input clk, input [7:0] a,\n`include \"porte.vh\"\n);\n  always @(posedge clk) q <= q + a;\nendmodule\n",
     "valore iniziale su una porta"),
    ("include_dopo_commento_strano", "verilog",
     "// vedi /* nota\nmodule T(input clk, input [7:0] a,\n`include \"porte.vh\"\n);\n  // fine nota */\n"
     "  always @(posedge clk) q <= q + a;\nendmodule\n", "valore iniziale su una porta"),
    ("include_con_macro", "verilog",
     "`define INC \"porte.vh\"\nmodule T(input clk, input [7:0] a,\n`include `INC\n);\n"
     "  always @(posedge clk) q <= q + a;\nendmodule\n", "valore iniziale su una porta"),
    ("valore_spezzato_in_file_incluso", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] q\n`include \"valore.vh\"\n);\n"
     "  always @(posedge clk) q <= q + a;\nendmodule\n", "valore iniziale su una porta"),
    ("identificatore_escaped_con_virgolette", "verilog",
     "module T(clk, a, q);\n  input clk; input [7:0] a;\n  wire \\x\" = 1'b0;\n  output reg [7:0] q = 8'd33;\n"
     "  wire \\y\" = 1'b1;\n  always @(posedge clk) q <= q + a;\nendmodule\n", "valore iniziale su una porta"),
    ("valore_iniziale_in_interface", "verilog",
     "interface IF; logic [7:0] v = 8'd99; endinterface\nmodule T(input clk, input [7:0] a, output [7:0] o);\n"
     "  IF i();\n  always @(posedge clk) i.v <= i.v + a;\n  assign o = i.v;\nendmodule\n",
     "variabile di interface"),
    ("valore_iniziale_array_unpacked", "verilog",
     "module T(input clk, input [7:0] a, output [7:0] o);\n  reg [7:0] m [0:1] = '{8'd3, 8'd4};\n"
     "  always @(posedge clk) m[a[0]] <= m[a[0]] + a;\n  assign o = m[0];\nendmodule\n", "UNPACKARRAYDTYPE"),
    ("valore_iniziale_nel_ramo_non_verilator", "verilog",
     "module T(input clk, input [7:0] a,\n`ifdef VERILATOR\n output reg [7:0] q\n`else\n"
     " output reg [7:0] q = 8'd33\n`endif\n);\n  always @(posedge clk) q <= q + a;\nendmodule\n",
     "valore iniziale su una porta"),
    ("statica_locale_con_valore_in_always", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] o);\n"
     "  always @(posedge clk) begin static logic [7:0] s = 8'd55; s = s + a; o <= s; end\nendmodule\n",
     "valore iniziale su una variabile statica locale"),
    ("statica_locale_con_valore_in_funzione", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] o);\n  function [7:0] acc(input [7:0] x);\n"
     "    static logic [7:0] s = 8'd55; s = s + x; return s;\n  endfunction\n"
     "  always @(posedge clk) o <= acc(a);\nendmodule\n", "valore iniziale su una variabile statica locale"),
    ("statica_locale_letta_prima", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] o);\n"
     "  always @(posedge clk) begin : b logic [7:0] s; s = s + a; o <= s; end\nendmodule\n",
     "può portare un valore"),
    ("statica_locale_scritta_in_un_ramo", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] o);\n"
     "  always @(posedge clk) begin : b logic [7:0] s; if (a[0]) s = a; o <= s; end\nendmodule\n",
     "può portare un valore"),
    ("statica_locale_scritta_a_pezzi_in_funzione", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] o);\n  function [7:0] f(input [7:0] x);\n"
     "    reg [7:0] t; t[3:0] = x[3:0]; f = t;\n  endfunction\n"
     "  always @(posedge clk) o <= f(a);\nendmodule\n", "può portare un valore"),
    ("statica_locale_letta_con_nome_gerarchico", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] o);\n  always @(posedge clk) begin : blk\n"
     "    reg [7:0] u;\n    o <= blk.u;\n    u = a;\n  end\nendmodule\n", "può portare un valore"),
    ("valore_iniziale_nel_ramo_macro_verilator_minuscola", "verilog",
     "module T(input clk, input [7:0] a,\n`ifdef verilator\n output reg [7:0] q\n`else\n"
     " output reg [7:0] q = 8'd33\n`endif\n);\n  always @(posedge clk) q <= q + a;\nendmodule\n",
     "valore iniziale su una porta"),
    ("valore_iniziale_nel_ramo_senza_systemverilog", "verilog",
     "module T(input clk, input a, output [7:0] o);\n`ifndef SYSTEMVERILOG\n  reg [7:0] t [0:1] = '{8'h5A, 8'h11};\n"
     "`else\n  reg [7:0] t [0:1];\n`endif\n  always @(posedge clk) if (a) t[0] <= t[0] + 1;\n"
     "  assign o = t[0];\nendmodule\n", "valore iniziale su un tipo"),
    # Q2g: operando con segno esteso in un'espressione senza segno (circt-verilog lo estende con il segno)
    ("segno_somma_con_senza_segno", "verilog",
     "module T(input clk, input [3:0] a, input [7:0] b, output reg [7:0] q);\n"
     "  always @(posedge clk) q <= $signed(a) + b;\nendmodule\n", "riga 2 colonna 30: circt-verilog estende con il segno"),
    ("segno_mux_con_senza_segno", "verilog",
     "module T(input clk, input c, input [3:0] a, input [7:0] b, output reg [7:0] q);\n"
     "  wire signed [3:0] sa = a;\n  always @(posedge clk) q <= c ? sa : b;\nendmodule\n", "(Q2g)"),
    # Q2g: la stessa estensione giusta (o7) e sbagliata (o6): cse le fonderebbe, il controllo legge il testo prima
    ("segno_confronto_dopo_estensione_giusta", "verilog",
     "module T(input clk, input [3:0] a, input [7:0] b, output reg o6, output reg [7:0] o7);\n"
     "  wire signed [3:0] sa = a;\n  always @(posedge clk) begin o7 <= sa; o6 <= sa < b; end\nendmodule\n",
     "Verilator con zeri"),
    # Q2g sulle porte (revisore esterno giro 22): uscita con segno di un sottomodulo su un filo più largo (l'ingresso
    # più largo collegato a un valore con segno circt-verilog lo fa giusto: caso V_SEGNO_PORTA in test_memorie)
    ("segno_uscita_di_sottomodulo_piu_larga", "verilog",
     "module S(input [3:0] x, output signed [3:0] y); assign y = x; endmodule\n"
     "module T(input clk, input [3:0] a, output reg [7:0] o);\n  wire [7:0] w;\n  S u(.x(a), .y(w));\n"
     "  always @(posedge clk) o <= w;\nendmodule\n", "porta y"),
    # Q2g, regola generale (revisore esterno giro 23): costanti con segno in un contesto senza segno
    ("segno_localparam_in_somma", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] q);\n  localparam signed [3:0] P = -3;\n"
     "  always @(posedge clk) q <= a + P;\nendmodule\n", "esteso con zeri da Verilator"),
    ("segno_letterale_in_somma", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] q);\n  always @(posedge clk) q <= a + 4'shD;\n"
     "endmodule\n", "esteso con zeri da Verilator"),
    ("segno_parametro_di_istanza", "verilog",
     "module S #(parameter signed [3:0] P = 0)(input [7:0] x, output [7:0] y); assign y = x + P; endmodule\n"
     "module T(input clk, input [7:0] a, output reg [7:0] q);\n  wire [7:0] y;\n  S #(.P(-3)) u(.x(a), .y(y));\n"
     "  always @(posedge clk) q <= y;\nendmodule\n", "esteso con zeri da Verilator"),
    # revisore esterno giro 24: valore di ritorno di una funzione statica non scritto su ogni strada (Q2e-ter);
    # scrittura con indice variabile fuori misura (H6-bis); '=' in un blocco con fronte letto da un altro (Q5)
    ("funzione_statica_ritorno_non_sempre_scritto", "verilog",
     "module T(input clk, input [7:0] b, output reg [7:0] q);\n"
     "  function [7:0] f(input [7:0] x); begin if (x[0]) f = x; end endfunction\n"
     "  wire [7:0] y = f(b);\n  always @(posedge clk) q <= y;\nendmodule\n", "(Q2e-ter)"),
    ("scrittura_di_un_bit_fuori_misura", "verilog",
     "module T(input clk, input [3:0] c, input [7:0] b, output reg [7:0] q);\n  initial q = 0;\n"
     "  always @(posedge clk) if (c >= 4'd8) q[c] <= b[0];\nendmodule\n", "H6-bis"),
    ("bloccante_letto_da_un_altro_blocco_con_fronte", "verilog",
     "module T(input clk, input [7:0] b, output reg [7:0] q);\n  reg [7:0] t;\n"
     "  always @(posedge clk) t = b;\n  always @(posedge clk) q <= t;\nendmodule\n", "(Q5)"),
    # revisore esterno giro 25: argomento di uscita di una funzione (Q2e-quater)
    ("funzione_con_argomento_di_uscita", "verilog",
     "module T(input clk, input [7:0] a, input c, output reg [7:0] q);\n"
     "  function [7:0] f(input [7:0] v, input en, output [7:0] o);\n    if (en) o = v;\n    f = v;\n  endfunction\n"
     "  reg [7:0] tmp, dummy;\n  always @(posedge clk) begin tmp = 8'hAA; dummy = f(a, c, tmp); q <= tmp; end\n"
     "endmodule\n", "(Q2e-quater)"),
    ("statica_locale_letta_da_un_altro_blocco", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] o);\n  always @(posedge clk) begin : blk\n"
     "    reg [7:0] u;\n    u = a;\n  end\n  always @(posedge clk) o <= blk.u;\nendmodule\n",
     "fuori dal suo blocco"),
    ("ciclo_while_in_always_clock", "verilog",
     "module T(input clk, input [7:0] a, output reg [3:0] o);\n  reg [3:0] c; integer i;\n"
     "  always @(posedge clk) begin\n    c = 0; i = 0;\n    while (i < 8) begin c = c + a[i]; i = i + 1; end\n"
     "    o <= c;\n  end\nendmodule\n", "ciclo (for/while) in un processo"),
    ("ciclo_repeat_in_always_clock", "verilog",
     "module T(input clk, input [7:0] a, output reg [7:0] o);\n  reg [7:0] c;\n"
     "  always @(posedge clk) begin\n    c = a;\n    repeat (3) c = c + 8'd5;\n    o <= c;\n  end\nendmodule\n",
     "ciclo (for/while) in un processo"),
    ("begin_keywords_su_una_parte_del_file", "verilog",
     "module A(input clk, output [3:0] q);\n  assign q = 4'd1;\nendmodule\n`begin_keywords \"1364-2005\"\n"
     "module T(input clk, output [3:0] q);\n  reg [3:0] logic;\n  always @(posedge clk) logic <= logic + 1;\n"
     "  assign q = logic;\nendmodule\n`end_keywords\n", "solo su una parte"),
    ("memoria_dichiarata_da_una_macro", "verilog",
     "`define MEM(n) reg [7:0] n [0:3]\nmodule T(input clk, input [1:0] a, input [7:0] d, output [7:0] o);\n"
     "  `MEM(zz);\n  always @(posedge clk) zz[a] <= d;\n  assign o = zz[a];\nendmodule\n", "nome nel sorgente"),
    ("memoria_in_un_blocco_generate", "verilog",
     "module T(input clk, input [1:0] a, input [3:0] d, output [3:0] o, output [3:0] p);\n"
     "  for (genvar i = 0; i < 2; i++) begin : g\n    reg [3:0] m [0:3];\n"
     "    always @(posedge clk) m[a] <= d + i;\n  end\n  assign o = g[0].m[a];\n  assign p = g[1].m[a];\n"
     "endmodule\n", "punto nel nome"),
    ("memoria_in_un_istanza_dentro_un_generate", "verilog",
     "module S(input clk, input [1:0] a, input [3:0] d, output [3:0] o);\n  reg [3:0] m [0:3];\n"
     "  always @(posedge clk) m[a] <= d;\n  assign o = m[a];\nendmodule\n"
     "module T(input clk, input [1:0] a, input [3:0] d, output [3:0] o);\n"
     "  for (genvar i = 0; i < 1; i++) begin : g\n    S u(.clk(clk), .a(a), .d(d), .o(o));\n  end\nendmodule\n",
     "punto nel nome"),
    ("ciclo_for_in_always_clock", "verilog",
     "module T(input clk, input [7:0] a, output reg [3:0] o);\n  reg [3:0] c; integer i;\n"
     "  always @(posedge clk) begin\n    c = 0;\n    for (i = 0; i < 8; i = i + 1) c = c + a[i];\n"
     "    o <= c;\n  end\nendmodule\n", "ciclo (for/while) in un processo"),
    ("ciclo_con_parentesi_in_un_nome", "verilog",  # una } nel nome dentro il processo (revisore giro 7)
     "module T(input clk, input [7:0] a, output reg [3:0] o);\n  always @(posedge clk) begin\n"
     "    automatic logic [3:0] \\c} [0:1];\n    \\c} [0] = 0;\n"
     "    for (int i = 0; i < 8; i++) \\c} [0] = \\c} [0] + a[i];\n    o <= \\c} [a[0]];\n  end\nendmodule\n",
     "ciclo (for/while) in un processo"),
    ("ciclo_for_in_funzione_chiamata_da_always", "verilog",
     "module T(input clk, input [7:0] a, output reg [3:0] o);\n  function automatic [3:0] pop(input [7:0] x);\n"
     "    logic [3:0] c = 0;\n    for (int i = 0; i < 8; i++) c = c + x[i];\n    return c;\n  endfunction\n"
     "  always @(posedge clk) o <= pop(a);\nendmodule\n", "ciclo (for/while) in un processo"),
    ("due_clock", "verilog",
     "module T(input c1, input c2, input a, output reg q1, output reg q2);\n"
     "  always @(posedge c1) q1 <= a;\n  always @(posedge c2) q2 <= a;\nendmodule\n", "due domini di clock"),
    ("anello_combinatorio", "verilog",
     "module T(input a, input b, output o);\n  wire x, y;\n  assign x = y ^ a;\n  assign y = x & b;\n"
     "  assign o = y;\nendmodule\n", "anello combinatorio"),
    ("uguaglianza_con_x", "verilog",
     "module T(input [3:0] a, input [3:0] b, output o);\n  assign o = a ==? b;\nendmodule\n",
     "predicato di comb.icmp"),
    ("latch", "verilog",
     "module T(input en, input d, output reg q);\n  always @* if (en) q = d;\nendmodule\n",
     "operazione sconosciuta llhd.prb"),
    ("rete_elemento_senza_valore", "verilog",
     "module T(input [7:0] a, input [1:0] i, output [7:0] o);\n  wire [7:0] x [0:3];\n"
     "  assign x[0] = a; assign x[1] = a; assign x[2] = ~a;\n  assign o = x[i];\nendmodule\n",
     "senza assegnamento"),
    ("firrtl_latenza_scrittura_2", "firrtl",
     "FIRRTL version 4.0.0\ncircuit T :\n  public module T :\n    input clock : Clock\n"
     "    input a : UInt<3>\n    input d : UInt<8>\n    output o : UInt<8>\n    mem m :\n"
     "      data-type => UInt<8>\n      depth => 8\n      read-latency => 1\n      write-latency => 2\n"
     "      reader => r\n      writer => w\n      read-under-write => undefined\n"
     "    connect m.r.clk, clock\n    connect m.r.en, UInt<1>(1)\n    connect m.r.addr, a\n"
     "    connect o, m.r.data\n    connect m.w.clk, clock\n    connect m.w.en, UInt<1>(1)\n"
     "    connect m.w.addr, a\n    connect m.w.data, d\n    connect m.w.mask, UInt<1>(1)\n", "latenza di scrittura"),
    # S8i-bis (revisore giro 12): porte che scrivono con clock diversi nel modulo (uguali solo dopo l'appiattimento)
    ("firrtl_scrittori_con_clock_diversi", "firrtl",
     'FIRRTL version 4.0.0\ncircuit V :\n  module Sub :\n    input ca : Clock\n    input cb : Clock\n    input a0 : UInt<2>\n    input d0 : UInt<8>\n    input a1 : UInt<2>\n    input d1 : UInt<8>\n    input a2 : UInt<2>\n    input d2 : UInt<8>\n    input ra : UInt<2>\n    output q : UInt<8>\n    mem mm :\n      data-type => UInt<8>\n      depth => 4\n      read-latency => 0\n      write-latency => 1\n      reader => r\n      writer => w0\n      writer => w1\n      writer => w2\n      read-under-write => undefined\n    connect mm.r.addr, ra\n    connect mm.r.en, UInt<1>(1)\n    connect mm.r.clk, ca\n    connect q, mm.r.data\n    connect mm.w0.addr, a0\n    connect mm.w0.en, UInt<1>(1)\n    connect mm.w0.clk, ca\n    connect mm.w0.data, d0\n    connect mm.w0.mask, UInt<1>(1)\n    connect mm.w1.addr, a1\n    connect mm.w1.en, UInt<1>(1)\n    connect mm.w1.clk, cb\n    connect mm.w1.data, d1\n    connect mm.w1.mask, UInt<1>(1)\n    connect mm.w2.addr, a2\n    connect mm.w2.en, UInt<1>(1)\n    connect mm.w2.clk, ca\n    connect mm.w2.data, d2\n    connect mm.w2.mask, UInt<1>(1)\n  public module V :\n    input clock : Clock\n    input a0 : UInt<2>\n    input d0 : UInt<8>\n    input a1 : UInt<2>\n    input d1 : UInt<8>\n    input a2 : UInt<2>\n    input d2 : UInt<8>\n    input ra : UInt<2>\n    output q : UInt<8>\n    inst s of Sub\n    connect s.ca, clock\n    connect s.cb, clock\n    connect s.a0, a0\n    connect s.d0, d0\n    connect s.a1, a1\n    connect s.d1, d1\n    connect s.a2, a2\n    connect s.d2, d2\n    connect s.ra, ra\n    connect q, s.q\n',
     "valori di clock diversi"),
    # review 20 (S8i-bis): una read_write_port ha i suoi blocchi always nel modulo _ext di firtool, quindi con altre
    # porte che scrivono l'ordine non è definito: la conversione si ferma
    ("firrtl_rw_e_w", "firrtl",
     'FIRRTL version 4.0.0\ncircuit F_RW_E_W :\n  public module F_RW_E_W :\n    input clock : Clock\n    input a : UInt<2>\n    input b : UInt<2>\n    input d : UInt<8>\n    input e : UInt<8>\n    input en : UInt<1>\n    input wm : UInt<1>\n    input k : UInt<2>\n    input ra : UInt<3>\n    output o : UInt<8>\n    output q : UInt<8>\n    mem m :\n      data-type => UInt<4>[2]\n      depth => 8\n      read-latency => 1\n      write-latency => 1\n      reader => r\n      writer => w\n      readwriter => rw\n      read-under-write => undefined\n    connect m.r.addr, ra\n    connect m.r.en, UInt<1>(1)\n    connect m.r.clk, clock\n    connect q, cat(m.r.data[1], m.r.data[0])\n    connect m.rw.addr, cat(UInt<1>(0), a)\n    connect m.rw.en, en\n    connect m.rw.clk, clock\n    connect m.rw.wmode, wm\n    connect m.rw.wdata[0], bits(d, 3, 0)\n    connect m.rw.wdata[1], bits(d, 7, 4)\n    connect m.rw.wmask[0], bits(k, 0, 0)\n    connect m.rw.wmask[1], bits(k, 1, 1)\n    connect o, cat(m.rw.rdata[1], m.rw.rdata[0])\n    connect m.w.addr, cat(UInt<1>(1), b)\n    connect m.w.en, UInt<1>(1)\n    connect m.w.clk, clock\n    connect m.w.data[0], bits(e, 3, 0)\n    connect m.w.data[1], bits(e, 7, 4)\n    connect m.w.mask[0], UInt<1>(1)\n    connect m.w.mask[1], bits(k, 0, 0)\n',
     "porta lettura-scrittura insieme"),
    ("firrtl_rw_e_rw", "firrtl",
     'FIRRTL version 4.0.0\ncircuit F_RW_RW :\n  public module F_RW_RW :\n    input clock : Clock\n    input a : UInt<2>\n    input b : UInt<2>\n    input d : UInt<8>\n    input e : UInt<8>\n    input en : UInt<1>\n    input wm : UInt<1>\n    input k : UInt<2>\n    input ra : UInt<3>\n    output o : UInt<8>\n    output q : UInt<8>\n    mem m :\n      data-type => UInt<4>[2]\n      depth => 8\n      read-latency => 1\n      write-latency => 1\n      reader => r\n      readwriter => rx\n      readwriter => rw\n      read-under-write => undefined\n    connect m.r.addr, ra\n    connect m.r.en, UInt<1>(1)\n    connect m.r.clk, clock\n    connect q, cat(m.r.data[1], m.r.data[0])\n    connect m.rw.addr, cat(UInt<1>(0), a)\n    connect m.rw.en, en\n    connect m.rw.clk, clock\n    connect m.rw.wmode, wm\n    connect m.rw.wdata[0], bits(d, 3, 0)\n    connect m.rw.wdata[1], bits(d, 7, 4)\n    connect m.rw.wmask[0], bits(k, 0, 0)\n    connect m.rw.wmask[1], bits(k, 1, 1)\n    connect o, cat(m.rw.rdata[1], m.rw.rdata[0])\n    connect m.rx.addr, cat(UInt<1>(1), b)\n    connect m.rx.en, UInt<1>(1)\n    connect m.rx.clk, clock\n    connect m.rx.wmode, UInt<1>(1)\n    connect m.rx.wdata[0], bits(e, 3, 0)\n    connect m.rx.wdata[1], bits(e, 7, 4)\n    connect m.rx.wmask[0], UInt<1>(1)\n    connect m.rx.wmask[1], bits(k, 0, 0)\n',
     "porta lettura-scrittura insieme"),
    ("firrtl_memoria_con_file_iniziale", "firrtl",
     "FIRRTL version 4.0.0\ncircuit T :%[[{\"class\":\"firrtl.annotations.MemoryFileInlineAnnotation\","
     "\"target\":\"~T|T>m\",\"filename\":\"/tmp/test_errori/m.hex\",\"hexOrBinary\":\"h\"}]]\n"
     "  public module T :\n    input clock : Clock\n    input a : UInt<2>\n    output o : UInt<8>\n    mem m :\n"
     "      data-type => UInt<8>\n      depth => 4\n      read-latency => 0\n      write-latency => 1\n"
     "      reader => r\n      read-under-write => undefined\n"
     "    connect m.r.clk, clock\n    connect m.r.en, UInt<1>(1)\n    connect m.r.addr, a\n"
     "    connect o, m.r.data\n", "contenuto iniziale da file"),
    # S8c-bis: reset asincrono solo da una porta di ingresso, attivo alto, con valore costante
    ("reset_asincrono_valore_non_costante", "verilog",
     "module T(input clk, input rst, input [7:0] a, b, output reg [7:0] r);\n"
     "  always @(posedge clk or posedge rst) if (rst) r <= b; else r <= a;\nendmodule\n",
     "valore di reset asincrono non costante"),
    ("reset_asincrono_da_registro", "verilog",
     "module T(input clk, input x, input [7:0] a, output reg [7:0] r);\n  reg rr;\n"
     "  always @(posedge clk) rr <= x;\n"
     "  always @(posedge clk or posedge rr) if (rr) r <= 8'd1; else r <= a;\nendmodule\n",
     "reset asincrono non preso direttamente da un ingresso"),
    ("reset_asincrono_attivo_basso", "verilog",
     "module T(input clk, input rst_n, input [7:0] a, output reg [7:0] r);\n"
     "  always @(posedge clk or negedge rst_n) if (!rst_n) r <= 8'd1; else r <= a;\nendmodule\n",
     "reset asincrono non preso direttamente da un ingresso"),
    ("reset_asincrono_da_logica", "verilog",
     "module T(input clk, input x, y, input [7:0] a, output reg [7:0] r);\n  wire rr = x | y;\n"
     "  always @(posedge clk or posedge rr) if (rr) r <= 8'd1; else r <= a;\nendmodule\n",
     "reset asincrono non preso direttamente da un ingresso"),
    ("reset_asincrono_su_array", "verilog",
     "module T(input clk, input rst, input [7:0] a, input i, output [7:0] o);\n  reg [7:0] m [0:1];\n"
     "  always @(posedge clk or posedge rst) if (rst) begin m[0] <= 0; m[1] <= 0; end else m[i] <= a;\n"
     "  assign o = m[0];\nendmodule\n", "registro-array"),
    ("firrtl_reset_asincrono_non_costante", "firrtl",
     "FIRRTL version 4.0.0\ncircuit T :\n  public module T :\n    input clock : Clock\n"
     "    input reset : AsyncReset\n    input a : UInt<8>\n    input b : UInt<8>\n    output o : UInt<8>\n"
     "    regreset r : UInt<8>, clock, reset, b\n    connect r, a\n    connect o, r\n",
     "not driven with a constant value"),  # lo ferma firtool prima del convertitore; il controllo nostro è provato
                                           # sulla strada FIRRTL più sotto (MLIR cambiato a mano)
]

# S8i-bis: due write_port sulla stessa memoria con lo stesso clock
FIR_DUE_SCRITTORI = 'FIRRTL version 4.0.0\ncircuit T :\n  public module T :\n    input clock : Clock\n    input a0 : UInt<2>\n    input d0 : UInt<8>\n    input a1 : UInt<2>\n    input d1 : UInt<8>\n    input ra : UInt<2>\n    output q : UInt<8>\n    mem mm :\n      data-type => UInt<8>\n      depth => 4\n      read-latency => 0\n      write-latency => 1\n      reader => r\n      writer => w0\n      writer => w1\n      read-under-write => undefined\n    connect mm.r.addr, ra\n    connect mm.r.en, UInt<1>(1)\n    connect mm.r.clk, clock\n    connect q, mm.r.data\n    connect mm.w0.addr, a0\n    connect mm.w0.en, UInt<1>(1)\n    connect mm.w0.clk, clock\n    connect mm.w0.data, d0\n    connect mm.w0.mask, UInt<1>(1)\n    connect mm.w1.addr, a1\n    connect mm.w1.en, UInt<1>(1)\n    connect mm.w1.clk, clock\n    connect mm.w1.data, d1\n    connect mm.w1.mask, UInt<1>(1)\n'

# S8d: FIRRTL con un'annotazione che firtool non conosce
FIR_ANNO = ("FIRRTL version 4.0.0\ncircuit T :\n  public module T :\n    input clock : Clock\n"
            "    input a : UInt<8>\n    output o : UInt<8>\n    reg r : UInt<8>, clock\n    connect r, a\n"
            "    connect o, r\n")
ANNO_SCONOSCIUTA = [{"class": "chisel3.experimental.EnumAnnotations$EnumDefAnnotation", "typeName": "X",
                     "definition": {"A": 0}}]


def main():
    lavoro = "/tmp/test_errori"
    os.makedirs(lavoro, exist_ok=True)
    open(os.path.join(lavoro, "m.hex"), "w").write("aa\nbb\ncc\ndd\n")
    open(os.path.join(lavoro, "porte.vh"), "w").write("output reg [7:0] q = 8'd33\n")
    open(os.path.join(lavoro, "valore.vh"), "w").write(" = 8'd33\n")
    open(os.path.join(lavoro, "vuoto.vh"), "w").write("// niente\n")
    esito, falliti = [], 0
    for nome, strada, testo, atteso in CASI:
        f = os.path.join(lavoro, nome + (".v" if strada == "verilog" else ".fir"))
        open(f, "w").write(testo)
        try:
            if strada == "verilog":
                mlir, _ = converti.mlir_da_verilog([f], "T")
            else:
                mlir, _ = converti.mlir_da_firrtl(f)
            converti.converti_testo(mlir, strada)
            esito.append(f"FALLITO  {nome}: la conversione è riuscita, doveva fermarsi")
            falliti += 1
        except converti.ErroreConversione as e:
            primo = str(e).strip().split("\n")[0]
            if atteso and atteso not in str(e):
                esito.append(f"FALLITO  {nome}: errore diverso da quello atteso ({atteso!r}): {primo}")
                falliti += 1
            else:
                esito.append(f"ok       {nome}: {primo[:150]}")
        print(esito[-1], flush=True)
    # Verilog valido che deve passare (niente falsi errori dei controlli Q2, Q2e, Q4)
    validi = {"reset_asincrono_da_porta": "module T(input clk, input rst, input a, output reg q);\n"
                                         "  always @(posedge clk or posedge rst) if (rst) q <= 0; else q <= a;\n"
                                         "endmodule\n",  # S8c-bis: ora accettato (prima errore G4)
              "stringa_con_include": "module T(input clk, input [7:0] a, output reg [7:0] q);\n"
                                     "  localparam [8*20-1:0] S = \"usa `include <x.vh>\";\n"
                                     "  always @(posedge clk) q <= q + a;\nendmodule\n",
              "argomento_predefinito_di_funzione": "module T(input clk, input [7:0] a, output reg [7:0] q);\n"
                                                   "  function automatic [7:0] inc(input [7:0] x, "
                                                   "input [7:0] d = 8'd1);\n    inc = x + d;\n  endfunction\n"
                                                   "  always @(posedge clk) q <= inc(a);\nendmodule\n",
              "locale_statica_scritta_subito": "module T(input clk, input [7:0] a, output reg [7:0] o, "
                                               "output reg [7:0] p);\n  function [7:0] f1(input [7:0] x);\n"
                                               "    reg [7:0] t; t = x + 1; f1 = t;\n  endfunction\n"
                                               "  function automatic [7:0] f2(input [7:0] x);\n"
                                               "    logic [7:0] t = x; t = t + 2; return t;\n  endfunction\n"
                                               "  always @(posedge clk) begin : blk logic [7:0] u; u = a ^ 8'h5;"
                                               " o <= f1(u); p <= f2(u); end\nendmodule\n",
              "ciclo_in_initial_spento": "module T(input clk, input [7:0] a, output reg [7:0] q);\n"
                                         "  reg [7:0] m [0:3]; integer i;\n  initial begin\n    if (0) begin\n"
                                         "      for (i = 0; i < 4; i = i + 1) m[i] = 0;\n    end\n  end\n"
                                         "  always @(posedge clk) q <= q + a;\nendmodule\n",
              "funzione_verilog_2001_con_begin": "module T(input clk, input [7:0] a, output reg [7:0] q);\n"
                                                 "  function [7:0] f(input [7:0] x);\n    reg [7:0] t;\n"
                                                 "    begin\n      t = x + 8'd1;\n      f = t ^ 8'h3c;\n"
                                                 "    end\n  endfunction\n"
                                                 "  always @(posedge clk) q <= f(a);\nendmodule\n",
              "catena_lunga_di_else_if": "module T(input clk, input [9:0] a, output reg [9:0] q);\n"
                                         "  always @(posedge clk) begin\n    if (a == 10'd0) q <= 10'd1;\n"
                                         + "".join(f"    else if (a == 10'd{k}) q <= 10'd{(k * 7) % 1024};\n"
                                                   for k in range(1, 1000))
                                         + "    else q <= a;\n  end\nendmodule\n",
              "begin_keywords_verilog_2005": "`begin_keywords \"1364-2005\"\nmodule T(input clk, "
                                             "output [3:0] q);\n  reg [3:0] logic;\n  reg [3:0] r = 4'd3;\n"
                                             "  always @(posedge clk) begin logic <= r; r <= r + 1; end\n"
                                             "  assign q = logic;\nendmodule\n`end_keywords\n",
              "begin_keywords_solo_in_un_commento": "// esempio: `begin_keywords \"1364-1995\"\n"
                                                    "module T(input clk, input [7:0] a, output logic [7:0] q);\n"
                                                    "  always_ff @(posedge clk) q <= q + a;\nendmodule\n",
              "include_con_parentesi_angolari": "`include <vuoto.vh>\nmodule T(input clk, input [7:0] a, "
                                                "output reg [7:0] q);\n  always @(posedge clk) q <= q + a;\n"
                                                "endmodule\n"}
    for nome, testo in validi.items():
        f = os.path.join(lavoro, nome + ".v")
        open(f, "w").write(testo)
        try:
            converti.converti_testo(converti.mlir_da_verilog([f], "T")[0], "verilog")
            esito.append(f"ok       {nome}: accettato")
        except converti.ErroreConversione as e:
            esito.append(f"FALLITO  {nome}: errore su Verilog valido: {str(e)[:120]}")
            falliti += 1
        print(esito[-1])
    # Q2f: due cartelle con un file incluso con lo stesso nome; il controllo deve leggere lo stesso file di
    # circt-verilog (la cartella del file che include), che qui ha il valore iniziale perso
    for c, testo_vh in (("d1", "reg [7:0] t [0:1];\n"), ("d2", "reg [7:0] t [0:1] = '{8'h5A, 8'h11};\n")):
        os.makedirs(os.path.join(lavoro, c), exist_ok=True)
        open(os.path.join(lavoro, c, "x.vh"), "w").write(testo_vh)
    open(os.path.join(lavoro, "d1", "A.v"), "w").write(
        "module A(input clk, input a, output [7:0] o);\n`include \"x.vh\"\n"
        "  always @(posedge clk) if (a) t[0] <= t[0] + 1;\n  assign o = t[0];\nendmodule\n")
    open(os.path.join(lavoro, "d2", "T.v"), "w").write(
        "module T(input clk, input a, output [7:0] o);\n`include \"x.vh\"\n"
        "  always @(posedge clk) if (a) t[0] <= t[0] + 1;\n  assign o = t[0];\nendmodule\n")
    try:
        converti.converti_testo(converti.mlir_da_verilog(
            [os.path.join(lavoro, "d1", "A.v"), os.path.join(lavoro, "d2", "T.v")], "T")[0], "verilog")
        esito.append("FALLITO  include_con_lo_stesso_nome_in_due_cartelle: la conversione è riuscita")
        falliti += 1
    except converti.ErroreConversione as e:
        if "valore iniziale su un tipo" in str(e):
            esito.append(f"ok       include_con_lo_stesso_nome_in_due_cartelle: {str(e).splitlines()[0][:150]}")
        else:
            esito.append(f"FALLITO  include_con_lo_stesso_nome_in_due_cartelle: errore diverso: {str(e)[:150]}")
            falliti += 1
    print(esito[-1])
    # avvisi attesi (la conversione riesce, ma deve dire che c'è un rischio): lettura con indice più largo (H6)
    f = os.path.join(lavoro, "indice_largo.v")
    open(f, "w").write("module T(input clk, input [4:0] a, input [3:0] wa, input [7:0] d, input we, output [7:0] o);\n"
                       "  reg [7:0] m [0:15];\n  always @(posedge clk) if (we) m[wa] <= d;\n  assign o = m[a];\n"
                       "endmodule\n")
    _fnx, rapporto = converti.converti_testo(converti.mlir_da_verilog([f], "T")[0], "verilog")
    if any("ristretto da CIRCT" in a for a in rapporto["avvisi"]):
        esito.append("ok       indice_largo: avviso H6 presente")
    else:
        esito.append(f"FALLITO  indice_largo: manca l'avviso H6 ({rapporto['avvisi']})")
        falliti += 1
    print(esito[-1])
    # S8d: senza l'opzione la conversione si ferma; con l'opzione riesce e il rapporto conta le classi
    import json
    f_fir, f_anno = os.path.join(lavoro, "anno.fir"), os.path.join(lavoro, "anno.json")
    open(f_fir, "w").write(FIR_ANNO)
    json.dump(ANNO_SCONOSCIUTA, open(f_anno, "w"))
    try:
        converti.mlir_da_firrtl(f_fir, f_anno)
        esito.append("FALLITO  annotazione_sconosciuta_senza_opzione: firtool doveva fermarsi")
        falliti += 1
    except converti.ErroreConversione as e:
        if "Unhandled annotation" in str(e):
            esito.append("ok       annotazione_sconosciuta_senza_opzione: firtool si ferma")
        else:
            esito.append(f"FALLITO  annotazione_sconosciuta_senza_opzione: errore diverso: {str(e)[:150]}")
            falliti += 1
    print(esito[-1])
    try:
        mlir, info = converti.mlir_da_firrtl(f_fir, f_anno, ignora_sconosciute=True)
        converti.converti_testo(mlir, "firrtl")
        if info.get("annotazioni_per_classe") == {"chisel3.experimental.EnumAnnotations$EnumDefAnnotation": 1}:
            esito.append("ok       annotazione_sconosciuta_con_opzione: convertito, classi nel rapporto")
        else:
            esito.append(f"FALLITO  annotazione_sconosciuta_con_opzione: rapporto {info}")
            falliti += 1
    except converti.ErroreConversione as e:
        esito.append(f"FALLITO  annotazione_sconosciuta_con_opzione: {str(e)[:150]}")
        falliti += 1
    print(esito[-1])
    # S8e: tabelle costanti di forma non prevista (MLIR della tabella da 3 bit cambiato a mano: firtool non le produce)
    tab = ("FIRRTL version 4.0.0\ncircuit T :\n  public module T :\n    input clock : Clock\n    input a : UInt<2>\n"
           "    output o : UInt<3>\n    wire t : UInt<3>[4]\n    connect t[0], UInt<3>(1)\n    connect t[1], UInt<3>(2)\n"
           "    connect t[2], UInt<3>(4)\n    connect t[3], UInt<3>(7)\n    connect o, t[a]\n")
    f_tab = os.path.join(lavoro, "tabella.fir")
    open(f_tab, "w").write(tab)
    mlir_tab, _ = converti.mlir_da_firrtl(f_tab)
    campi = "[-1 : i3, -4 : i3, 2 : i3, 1 : i3]"
    tabelle_sbagliate = {"tabella_campi_mancanti": (campi, "[-1 : i3, -4 : i3, 2 : i3]", "3 campi per 4 elementi"),
                         "tabella_annidata": (campi, "[[1 : i3], -4 : i3, 2 : i3, 1 : i3]", "non previsti"),
                         "tabella_campo_strano": (campi, "[-1 : i3, -4 : i3, 2 : i3, 1.5 : f32]", "non previsto")}
    for nome, (prima, dopo, atteso) in tabelle_sbagliate.items():
        if mlir_tab.count(prima) != 1:
            esito.append(f"FALLITO  {nome}: forma della tabella nel MLIR cambiata, prova da rifare")
            falliti += 1
            print(esito[-1])
            continue
        try:
            converti.converti_testo(mlir_tab.replace(prima, dopo), "firrtl")
            esito.append(f"FALLITO  {nome}: la conversione è riuscita, doveva fermarsi")
            falliti += 1
        except converti.ErroreConversione as e:
            if atteso in str(e) and "S8e" in str(e):
                esito.append(f"ok       {nome}: {str(e)[:150]}")
            else:
                esito.append(f"FALLITO  {nome}: errore diverso: {str(e)[:150]}")
                falliti += 1
        print(esito[-1])
    # S8c-bis sulla strada FIRRTL: MLIR di firtool con il reset asincrono cambiato a mano (firtool non lo produce)
    f_as = os.path.join(lavoro, "asincrono.fir")
    open(f_as, "w").write("FIRRTL version 4.0.0\ncircuit T :\n  public module T :\n    input clock : Clock\n"
                          "    input reset : AsyncReset\n    input a : UInt<8>\n    input b : UInt<8>\n"
                          "    output o : UInt<8>\n    regreset r : UInt<8>, clock, reset, UInt<8>(5)\n"
                          "    connect r, a\n    connect o, r\n")
    mlir_as, _ = converti.mlir_da_firrtl(f_as)
    converti.converti_testo(mlir_as, "firrtl")  # la forma giusta passa
    operandi = '"seq.firreg"(%arg3, %arg1, %arg2, %0)'
    asincroni_sbagliati = {"firrtl_mlir_valore_non_costante": ('"seq.firreg"(%arg3, %arg1, %arg2, %arg4)',
                                                              "valore di reset asincrono non costante"),
                           "firrtl_mlir_reset_non_porta": ('"seq.firreg"(%arg3, %arg1, %0, %0)',
                                                          "non preso direttamente da un ingresso")}
    for nome, (dopo, atteso) in asincroni_sbagliati.items():
        if mlir_as.count(operandi) != 1:
            esito.append(f"FALLITO  {nome}: forma del registro nel MLIR cambiata, prova da rifare")
            falliti += 1
            print(esito[-1])
            continue
        try:
            converti.converti_testo(mlir_as.replace(operandi, dopo), "firrtl")
            esito.append(f"FALLITO  {nome}: la conversione è riuscita, doveva fermarsi")
            falliti += 1
        except converti.ErroreConversione as e:
            if atteso in str(e) and "S8c-bis" in str(e):
                esito.append(f"ok       {nome}: {str(e)[:150]}")
            else:
                esito.append(f"FALLITO  {nome}: errore diverso: {str(e)[:150]}")
                falliti += 1
        print(esito[-1])
    # S8i-bis: più porte che scrivono con writeUnderWrite diverso da port_order (firtool 1.165 non lo produce)
    f_w2 = os.path.join(lavoro, "due_scrittori.fir")
    open(f_w2, "w").write(FIR_DUE_SCRITTORI)
    mlir_w2, _ = converti.mlir_da_firrtl(f_w2)
    converti.converti_testo(mlir_w2, "firrtl")  # con port_order passa
    nome = "firrtl_mlir_scrittori_senza_port_order"
    if mlir_w2.count("wuw = 1 : i32") != 1:
        esito.append(f"FALLITO  {nome}: forma della memoria nel MLIR cambiata, prova da rifare")
        falliti += 1
    else:
        try:
            converti.converti_testo(mlir_w2.replace("wuw = 1 : i32", "wuw = 0 : i32"), "firrtl")
            esito.append(f"FALLITO  {nome}: la conversione è riuscita, doveva fermarsi")
            falliti += 1
        except converti.ErroreConversione as e:
            if "senza port_order" in str(e):
                esito.append(f"ok       {nome}: {str(e)[:150]}")
            else:
                esito.append(f"FALLITO  {nome}: errore diverso: {str(e)[:150]}")
                falliti += 1
    print(esito[-1])
    # revisore giro 14: più porte che scrivono sulla strada mlir (senza il testo di firtool per i clock) si ferma
    nome = "mlir_scrittori_fuori_da_firrtl"
    try:
        converti.converti_testo(mlir_w2, "mlir")
        esito.append(f"FALLITO  {nome}: la conversione è riuscita, doveva fermarsi")
        falliti += 1
    except converti.ErroreConversione as e:
        if "fuori dalla strada firrtl" in str(e):
            esito.append(f"ok       {nome}: {str(e)[:150]}")
        else:
            esito.append(f"FALLITO  {nome}: errore diverso: {str(e)[:150]}")
            falliti += 1
    print(esito[-1])
    # S8l: un simbolo interno usato anche fuori da hw.hierpath (qui da un sv.verbatim) non si toglie: errore
    nome = "simbolo_interno_usato_fuori_da_hierpath"
    hw_due = converti._esegui(converti.comando_firtool(f_w2, None, False, "--ir-hw"))  # nessun simbolo: passa
    if converti.togli_simboli_interni(hw_due)[1:] != (0, 0):
        esito.append(f"FALLITO  {nome}: simboli tolti in un testo che non ne ha")
        falliti += 1
    else:
        finto = ('  hw.hierpath private @nla [@T::@sym, @Sub]\n  hw.module @T() {\n'
                 '    %w = hw.wire %c sym @sym : i8\n'
                 '    sv.verbatim "// {{0}}" {symbols = [#hw.innerNameRef<@T::@sym>]}\n  }')
        finto_nla = ('  hw.hierpath private @nla [@T::@s, @Sub]\n  hw.module @T() {\n'
                     '    %w = hw.wire %c sym @s {circt.nonlocal = @nla} : i8\n  }')
        try:
            converti.togli_simboli_interni(finto_nla)
            esito.append(f"FALLITO  {nome}: percorso hw.hierpath ancora usato, ma la pulizia è riuscita")
            falliti += 1
            print(esito[-1])
        except converti.ErroreConversione as e:
            if "nla" not in str(e):
                esito.append(f"FALLITO  {nome}: errore senza il nome del percorso: {str(e)[:150]}")
                falliti += 1
                print(esito[-1])
        try:
            converti.togli_simboli_interni(finto)
            esito.append(f"FALLITO  {nome}: la pulizia è riuscita, doveva fermarsi")
            falliti += 1
        except converti.ErroreConversione as e:
            if "ancora usati" in str(e) and "S8l" in str(e):
                esito.append(f"ok       {nome}: {str(e)[:150]}")
            else:
                esito.append(f"FALLITO  {nome}: errore diverso: {str(e)[:150]}")
                falliti += 1
    print(esito[-1])
    # ogni prova scrive una riga in esito: il totale si conta, non si scrive a mano
    esito.append(f"{len(esito) - falliti} su {len(esito)} casi con l'esito atteso")
    print(esito[-1])
    open(os.path.join(lavoro, "risultato.txt"), "w").write("\n".join(esito) + "\n")
    return 1 if falliti else 0


if __name__ == "__main__":
    sys.exit(main())
