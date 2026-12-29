module rr(input [3:0] i, output [3:0] o); assign o = i; endmodule
module ss(input [3:0] a, output [3:0] o); assign o[1:0] = a; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
wire [3:0] k; ss u(a, k);
rr u9(k, q);
endmodule
