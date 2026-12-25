module t_c7(input clk, input a, b, output reg y); initial begin y = 0; @(posedge clk); y = 1; end endmodule
