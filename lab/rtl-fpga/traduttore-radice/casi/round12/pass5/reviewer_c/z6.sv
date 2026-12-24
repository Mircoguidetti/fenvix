module reg1(input clk, input d, output reg q); always @(posedge clk) q = d; endmodule
module z6(input clk, input [3:0] d, output [3:0] o);
  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : l reg1 r(clk, d[g], o[g]); end endgenerate
endmodule
