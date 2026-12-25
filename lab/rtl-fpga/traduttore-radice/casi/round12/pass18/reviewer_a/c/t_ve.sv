module t_ve(input clk, input signed [7:0] a, output reg [15:0] y, z, w, k);
  always_comb begin y = -8'sd128; z = -(a); w = {a, -a}; k = a * a; end
endmodule
