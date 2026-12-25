module rf_power(input clk, input [3:0] a, input signed [3:0] b, input [1:0] e, output [15:0] q, output signed [15:0] r, output [7:0] s);
  assign q = a ** e; assign r = b ** e; assign s = 8'(3 ** e);
endmodule
