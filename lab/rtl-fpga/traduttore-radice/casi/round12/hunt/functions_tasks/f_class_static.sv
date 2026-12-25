module f_class_static(input clk, input [7:0] a, output [7:0] o);
  class C #(int W = 4); static function automatic [7:0] rot(input [7:0] x); return (x << W) | (x >> (8 - W)); endfunction endclass
  assign o = C#(3)::rot(a) ^ C#()::rot(a);
endmodule
