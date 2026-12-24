module S3(input clk, input [3:0] a, input s, output [5:0] o);
  logic [5:0] t; logic q;
  always @* begin t[3] = a[0]; q = t[4]; t[4] = a[2]; t[5] = a[1]; end
  assign o = {t[5:3],q};
endmodule
