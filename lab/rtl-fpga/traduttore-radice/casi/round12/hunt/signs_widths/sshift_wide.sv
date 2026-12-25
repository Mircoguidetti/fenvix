module sshift_wide(input clk, input signed [39:0] a, input signed [69:0] c, input [7:0] n, output signed [39:0] p, output signed [69:0] q, output signed [79:0] r, output [31:0] s);
  assign p = a >>> n;
  assign q = c >>> n[5:0];
  assign r = a >>> n[5:0];
  assign s = $signed(a[31:0]) >>> n;
endmodule
