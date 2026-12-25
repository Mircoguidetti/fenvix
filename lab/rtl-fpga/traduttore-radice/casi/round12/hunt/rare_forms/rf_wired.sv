module rf_wired(input clk, input [7:0] a, b, output [7:0] q, r);
  wand [7:0] w; wor [7:0] v; assign w = a; assign w = b; assign w[3:0] = 4'h9; assign v = a; assign v = b; assign v[1] = a[7]; assign q = w; assign r = v;
endmodule
