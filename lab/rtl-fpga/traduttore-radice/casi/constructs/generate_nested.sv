module generate_nested(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  genvar g, h; wire [7:0] w; generate for (g = 0; g < 2; g = g + 1) begin : gg for (h = 0; h < 4; h = h + 1) begin : hh assign w[g*4+h] = d[(g*4+h+1) % 8]; end end endgenerate always @(posedge clk) q <= w;
endmodule

