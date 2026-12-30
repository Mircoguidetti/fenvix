// elaboration styles: string params, real maths, class static functions, bind, let, generate case, $display, final, unique0 if, priority case
class util #(parameter int W = 8); typedef logic [W-1:0] t; static function automatic t rev(t x); for (int i = 0; i < W; i++) rev[i] = x[W-1-i]; endfunction static function automatic logic [$clog2(W+1)-1:0] ones(t x); ones = 0; foreach (x[i]) ones += x[i]; endfunction endclass
module chk #(parameter W = 8) (input logic clk, v, input logic [W-1:0] d); logic [7:0] n = 0; always_ff @(posedge clk) begin if (v) n <= n + 1; if (v && d === '1) $display("full %0d", n); end a: assert property (@(posedge clk) v |-> !$isunknown(d)); c: cover property (@(posedge clk) v ##1 v); endmodule
module g01 #(parameter string MODE = "SYM", parameter ALG = "FAST", parameter real FR = 2.5, parameter int NB = 20) (input logic clk, rst_n, v, input logic signed [15:0] x, input logic [3:0] pr, output logic signed [7:0] y, output logic [4:0] on, output logic [15:0] rv, output logic [2:0] w, output logic [7:0] tt);
  localparam int DEP = $rtoi($ceil(real'(NB) / FR)); localparam int SC = int'(1.0 / 0.007); localparam logic signed [15:0] LIM = MODE == "SYM" ? -127 : -128; localparam int unsigned AWX = DEP > 1 ? $clog2(DEP) : 1;
  let mx(a, b) = (a > b) ? a : b; logic [AWX-1:0] p; logic [7:0] fb [DEP];
  function automatic logic [7:0] tw(int i); return 8'($rtoi(127.0 * $sin(6.283185307 * i / DEP))); endfunction
  logic [7:0] tab [DEP]; for (genvar i = 0; i < DEP; i++) begin localparam logic [7:0] C = tw(i); assign tab[i] = C; end
  generate case (ALG) "FAST": begin : f wire signed [31:0] m = x * SC; always_ff @(posedge clk) if (v) y <= mx((m >>> 14) > 127 ? 127 : (m >>> 14), LIM); end default: begin : s always_ff @(posedge clk) y <= x[15:8]; end endcase endgenerate
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= '0; else if (v) begin p <= p == AWX'(DEP-1) ? '0 : p + 1'b1; fb[p] <= x[7:0]; end
  assign on = util#(16)::ones(x), rv = util#(16)::rev(x), tt = tab[p] ^ fb[p];
  always_comb priority casez (pr) 4'b???1: w = 0; 4'b??1?: w = 1; 4'b?1??: w = 2; 4'b1???: w = 3; default: w = 7; endcase
  final $display("done %0d", p);
endmodule
bind g01 chk #(.W(16)) u_chk (.clk(clk), .v(v), .d(x));
