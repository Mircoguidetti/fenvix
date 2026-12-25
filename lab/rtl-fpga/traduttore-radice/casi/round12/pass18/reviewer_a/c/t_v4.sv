module t_v4(input clk, input signed [3:0] a, input [3:0] b, output reg [7:0] y, z, w, k);
  typedef logic signed [5:0] T; typedef logic [5:0] U;
  always_comb begin y = T'(b); z = T'(a); w = U'(a); k = T'(a + b); end
endmodule
