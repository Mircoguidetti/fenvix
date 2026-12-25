module sext_two(input clk, input [3:0] a, output logic signed [31:0] q, output logic signed [63:0] r);
  wire signed [1:0] s = a[2:1];
  assign q = s >>> 1; assign r = s * 3;
endmodule
