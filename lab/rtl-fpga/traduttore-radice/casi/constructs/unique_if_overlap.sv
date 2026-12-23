module unique_if_overlap(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) unique if (a) q <= d; else if (b) q <= c; else q <= 7;
endmodule
