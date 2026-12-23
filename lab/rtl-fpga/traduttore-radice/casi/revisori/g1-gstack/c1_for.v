module q(input clk, input rst, input [7:0] x, output [7:0] o0);
  reg [7:0] k; integer i;
  always @(posedge clk) for (i = 0; i < 8; i = i + 1) k[i] <= x[7-i];
  assign o0 = k;
endmodule
