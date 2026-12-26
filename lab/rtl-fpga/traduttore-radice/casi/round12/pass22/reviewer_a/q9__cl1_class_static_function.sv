// cl1 class static function
class C #(parameter W = 4); static function automatic logic [W-1:0] f(input logic [W-1:0] x); return x + 1; endfunction endclass
module t(input [7:0] a, output [7:0] g, h); assign g = C#(6)::f(a[5:0]); assign h = 6'(a[5:0] + 1); endmodule
