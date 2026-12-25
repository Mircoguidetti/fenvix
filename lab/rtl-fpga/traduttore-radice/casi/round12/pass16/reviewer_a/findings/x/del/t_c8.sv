module t_c8(input clk, input a, b, output reg y); always @(posedge clk) begin #1; y <= a; end endmodule
