module s(input clk); always @(posedge clk) t.c <= t.c + 1; endmodule
module t(input clk, output [3:0] y); reg [3:0] c = 5; s u(clk); assign y = c; endmodule
