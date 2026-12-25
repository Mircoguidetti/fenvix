module sext_bit(input clk, input signed a, output logic signed [31:0] q, output logic signed [7:0] r, output logic signed [63:0] t);
  assign q = a >>> 3; assign r = a >>> 1; assign t = a >>> 5;
endmodule
