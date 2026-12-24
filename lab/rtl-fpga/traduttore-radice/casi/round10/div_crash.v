// an array of registers read at a position made with a division: the translator dies (ValueError)
module div_crash(input clk, input we, input [1:0] wa, input [7:0] d, input [7:0] a, input [7:0] b, output reg [7:0] q);
  reg [7:0] t [0:3]; initial t[1] = 5;
  always @(posedge clk) if (we) t[wa] <= d;
  always @(posedge clk) q <= t[a / b];
endmodule
