module t_cc(input clk, input a, b, output reg y); always @(posedge clk) fork y <= a; join endmodule
