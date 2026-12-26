class word #(parameter int W = 8, parameter type T = logic [W-1:0]);
  static function automatic T add(input T x, input T z); return x + z; endfunction
endclass
module f1b(input clk, input [11:0] a, b, output [11:0] y, right, output bad);
  assign y = word#(12)::add(a, b);                       // T is logic [11:0]
  assign right = word#(12, logic [11:0])::add(a, b);     // the same type, written out
  assign bad = y != right;
endmodule
