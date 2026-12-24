module c1(input clk, input [7:0] d, output reg [7:0] q, output one);
  assign one = 1; initial q = 8'h7;
  always @(posedge clk) q <= q + d;
endmodule
