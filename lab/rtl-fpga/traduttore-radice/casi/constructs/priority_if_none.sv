module priority_if_none(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) priority if (a) q <= d; else if (b) q <= c;
endmodule
