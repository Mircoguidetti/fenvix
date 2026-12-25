module t_c9(input clk, input a, b, output reg y); always @(posedge clk) y <= repeat (2) @(posedge clk) a; endmodule
