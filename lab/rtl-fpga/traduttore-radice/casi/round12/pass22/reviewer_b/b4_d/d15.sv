module t(input clk, input a,b, output reg y,z); always @(posedge clk) begin y = a; fork z <= y; join end endmodule
