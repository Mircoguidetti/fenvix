module x_constants(input clk, output reg [4:0] a, output reg b, output reg c, output reg d, output reg [7:0] e);
  localparam [5:0] Z = 0; localparam signed [4:0] ZS = 0; localparam [3:0] N = 9;
  always @(posedge clk) begin a <= (((-3'sd3)/ZS)!=(4'd10)); b <= (((2'd2)%Z)==(^(4'd0))); c <= (~&(^((^(N>=Z))/Z))); d <= (|(N>Z))<((Z/Z)+(-N)); e <= ~(N/Z) ^ (Z % Z); end
endmodule
