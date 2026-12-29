module rr(input [3:0] i, output [3:0] o); assign o = i; endmodule
module ss(input i, output o); assign o = i; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
wire [3:0] k; ss u[2:0](a[2:0], k[2:0]);
rr u9(k, q);
endmodule
