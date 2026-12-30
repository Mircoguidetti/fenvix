// names that a netlist written by a program has: \m[0] beside an array m, dots, dollars, __ and words of C++
module n01_s(input logic clk, input logic [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q <= d + 1; endmodule
module n01(input logic clk, input logic [3:0] d, output logic [3:0] y, z, w, \o[0] , \o[1] , input logic \in.a , output logic [3:0] \class , \int$ , o__DOT__p);
  logic [3:0] m [2]; logic [3:0] \m[0] , \m[1] , \u.q , \m[1]__0 , \m~1 ; n01_s u(.clk, .d(d ^ 4'd3), .q(w));
  always_ff @(posedge clk) begin m[0] <= d; m[1] <= m[0]; \m[0] <= ~d; \m[1] <= \m[0] + m[1]; \u.q <= w; \m[1]__0 <= \u.q ^ d; \m~1 <= \m[1]__0 + 4'(\in.a ); end
  assign y = m[1], z = \m[1] , \o[0] = \u.q , \o[1] = \m[1]__0 , \class = \m~1 , \int$ = m[0], o__DOT__p = \m[0] ;
endmodule
