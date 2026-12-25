module t_c5(input clk, input a, b, output reg y); always begin @(posedge clk); y <= a; end endmodule
