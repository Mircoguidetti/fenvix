module cv_div_min32_pick(input clk, input m, n, input signed [31:0] a, output logic signed [31:0] q, r, output logic z);
  wire signed [31:0] x = m ? 32'sh8000_0000 : a, y = n ? -32'sd1 : 32'sd3;
  assign q = x / y; assign r = x % y; assign z = x / y == x;
endmodule
