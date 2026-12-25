module t_c6(input clk, input a, b, output reg y); always @(posedge clk) begin wait (b); y <= a; end endmodule
