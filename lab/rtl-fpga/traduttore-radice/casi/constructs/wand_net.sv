module wand_net(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wand [3:0] w; assign w = c; assign w = d[3:0]; always @(posedge clk) q <= w;
endmodule

