module z7(input clk, input [31:0] d, input [3:0] we, output reg [31:0] q);
  genvar g; generate for (g = 0; g < 4; g = g + 1) begin : l always @(posedge clk) if (we[g]) q[8*g +: 8] = d[8*g +: 8]; end endgenerate
endmodule
