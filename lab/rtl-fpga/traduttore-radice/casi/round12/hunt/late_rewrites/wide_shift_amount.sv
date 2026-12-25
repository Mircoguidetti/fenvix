module wide_shift_amount(input clk, input signed [4:0] a, input [69:0] s, input k, output logic signed [4:0] q, output logic signed [15:0] r, output logic signed [40:0] t);
  wire [69:0] n = k ? s : 70'(s[5:0]);
  assign q = a >>> n; assign r = a >>> n; assign t = a >>> n;
endmodule
