module mixed_sign_cmp(input clk, input signed [7:0] a, input signed [3:0] b, input [3:0] u, output [7:0] o);
  assign o[0] = a < b;
  assign o[1] = a < u;
  assign o[2] = a < $signed(u);
  assign o[3] = a < -4'sd8;
  assign o[4] = (a >>> 1) > b;
  assign o[5] = (a + b) > 8'sd100;
  assign o[6] = $signed({a}) < $signed({b, 1'b0});
  assign o[7] = a[7:0] < b;
endmodule
