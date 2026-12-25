package pk; class cl #(int W=8); static function logic [W-1:0] rev(logic [W-1:0] x); for (int i=0;i<W;i++) rev[i] = x[W-1-i]; endfunction endclass endpackage
class cp #(int W=8);
 static function logic [W-1:0] inc(logic [W-1:0] x);
 for (int i=0;i<W;i++) inc[i] = x[i];
 endfunction endclass
module rv #(parameter W=8)(input [W-1:0] a, output logic [W-1:0] y); always_comb for (int i=0;i<W;i++) y[i] = a[W-1-i]; endmodule
module t_r1(input clk, input [7:0] d, output logic [7:0] y); assign y = pk::cl#(8)::rev(d); endmodule
module t_r2(input clk, input [7:0] d, output logic [2:0] y); assign y = pk::cl#(3)::rev(d[2:0]); endmodule
module t_r3(input clk, input [7:0] d, output logic [10:0] y); rv #(8) u(d, y[7:0]); rv #(3) v(d[2:0], y[10:8]); endmodule
module t_r4(input clk, input [7:0] d, output logic [10:0] y); assign y = {cp#(3)::inc(d[2:0]), cp#(8)::inc(d)}; endmodule
module t_r5(input clk, input [7:0] d, output logic [7:0] y); assign y = cp#(8)::inc(d); endmodule
