module z8(input clk, input rst, input [7:0] d, output reg [7:0] q);
  genvar g; generate for (g = 0; g < 8; g = g + 1) begin : l always @(posedge clk or posedge rst) if (rst) q[g] = 0; else q[g] = d[g]; end endgenerate
endmodule
