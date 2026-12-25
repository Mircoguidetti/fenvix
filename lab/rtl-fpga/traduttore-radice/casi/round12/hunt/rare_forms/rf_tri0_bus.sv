module rf_tri0_bus(input clk, input [7:0] a, b, input [1:0] e, output [7:0] q);
  tri0 [7:0] t; assign t = e == 1 ? a : 8'hzz; assign t = e == 2 ? b : 8'hzz; assign q = t;
endmodule
