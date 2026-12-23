module tri1_driven(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  tri1 w; assign w = a ? b : 1'bz; always @(posedge clk) q <= w;
endmodule

