module t_vb(input clk, input signed [3:0] a, b, input [3:0] c, output reg [3:0] y, z, w, k);
  always_comb begin y = a / b; z = a % b; w = a / c; k = -a / 2; end
endmodule
