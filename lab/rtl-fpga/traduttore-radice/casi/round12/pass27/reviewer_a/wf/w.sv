module d #(int W = 4)(input [15:0] a, output logic [15:0] y);
  typedef struct packed {logic [W-1:0] h; logic [15-W:0] l;} t; t v;
  always_comb begin v = a; v.l[W +: 2] = 2'b11; end
  assign y = v;
endmodule
module w1(input clk, input [15:0] a, output [15:0] q); d #(8) w(a, q); endmodule
module w2(input clk, input [15:0] a, output [15:0] p, q); d #(4) u(a, p); d #(8) w(a, q); endmodule
module w3(input clk, input [15:0] a, output [15:0] p, q); d #(8) u(a, p); d #(4) w(a, q); endmodule
