module for_comb(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [3:0] t; integer k; always @* begin t = 0; for (k = 0; k < 8; k = k + 1) t = t + d[k]; end always @(posedge clk) q <= t;
endmodule

