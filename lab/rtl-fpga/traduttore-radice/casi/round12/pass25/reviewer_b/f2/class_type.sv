// the way that the standard (13.8) gives for functions with parameters: a virtual class
virtual class Sat #(parameter int W = 4, parameter type T = logic [W-1:0]);
  static function automatic T up(input logic [15:0] x); return x > 16'((1 << W) - 1) ? '1 : T'(x); endfunction
endclass
module top(input clk, input [15:0] a, output logic [7:0] q);
  always_ff @(posedge clk) q <= Sat#(8)::up(a);
endmodule
