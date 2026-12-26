// LRM 13.8: a class with parameters, whose static functions are used in the circuit
class word #(parameter int W = 8, parameter type T = logic [W-1:0]);
  static function automatic T rev(input T x);
    for (int k = 0; k < W; k++) rev[k] = x[W-1-k];
  endfunction
  static function automatic int size(); return $bits(T); endfunction
endclass
module f1(input clk, input [15:0] a, output logic [15:0] y, output [7:0] n);
  always_ff @(posedge clk) y <= word#(16)::rev(a);
  assign n = word#(16)::size();
endmodule
