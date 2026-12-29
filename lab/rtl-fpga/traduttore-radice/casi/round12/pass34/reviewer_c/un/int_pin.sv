module rr(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
int n;
rr u9(n[3:0], q);
endmodule
