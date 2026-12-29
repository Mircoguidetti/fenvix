interface ck_if(input clk, input rst_n); logic [3:0] v; endinterface
module w(ck_if i, input [3:0] a); always_ff @(posedge i.clk or negedge i.rst_n) if (!i.rst_n) i.v <= 0; else i.v <= i.v + a; endmodule
module t(input clk, input rst_n, input [3:0] a, output [3:0] y); ck_if x(clk, rst_n); w u(x, a); assign y = x.v; endmodule
