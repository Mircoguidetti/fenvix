module iw_sext_narrow(input clk, input signed [7:0] a, input [2:0] s, input [60:0] k, output [80:0] q, r);
  assign q = {k, a >>> s, 12'h5}; assign r = {k[40:0], 16'(a) >>> 2, 24'(a)};
endmodule
