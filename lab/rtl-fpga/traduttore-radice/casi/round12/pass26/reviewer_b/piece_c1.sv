module c1(input clk, input [15:0] a, output [15:0] y); assign y = C#(4)::f(a); endmodule
virtual class C #(int W = 4, type T = logic [W-1:0]); static function automatic logic [15:0] f(input logic [15:0] x); T t; t = T'(x); return 16'(t); endfunction endclass
