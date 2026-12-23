module real_rtoi_generate(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : gg always @(posedge clk) q[g*8 +: 8] <= $rtoi(g * 1.7 + 0.9) + d; end endgenerate
endmodule

