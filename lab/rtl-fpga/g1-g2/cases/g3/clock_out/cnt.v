module cnt(input clk, input [2:0] left, output reg [7:0] q, output [7:0] y);
  initial q = 9;
  always @(posedge clk) q <= q + 3;
  assign y = q ^ {5'd0, left};
endmodule
