module packed_two_dim(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [1:0][0:3] w; assign w = d; always @(posedge clk) q <= {w[a][i], w[1][2], w[0]};
endmodule

