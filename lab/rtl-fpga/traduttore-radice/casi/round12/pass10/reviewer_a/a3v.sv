module a3v(input clk, input [15:0] a, input [15:0] b, input [4:0] i, input [7:0] d, input [7:0] e, output reg [31:0] q, output reg [7:0] y);
  always @(posedge clk) q <= (~32'(a < b)) >> i;
  always @(posedge clk) y <= d + e;
endmodule
