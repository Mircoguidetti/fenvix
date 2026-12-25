module t_v2(input clk, input signed [3:0] a, input [3:0] b, output reg [7:0] y, z, w, k);
  always_comb begin y = a >>> 1; z = b + (a >>> 1); w = (a >>> 1) ^ 8'd0; k = a[0] ? a : b; end
endmodule
