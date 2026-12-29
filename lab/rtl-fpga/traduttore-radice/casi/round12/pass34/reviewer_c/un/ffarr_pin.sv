module rr(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
logic [3:0] n [0:3]; always @(posedge clk) n[a[0]] <= a;
rr u9(n[2], q);
endmodule
