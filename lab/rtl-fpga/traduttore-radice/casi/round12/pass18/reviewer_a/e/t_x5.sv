module t_x5(input clk, input [3:0] a, b, input signed [3:0] s, u, output reg [15:0] y, z, q, w);
  always @* begin y = s * u; z = s * b; q = (s + u) / 2; w = (s + u) >>> 1; end
endmodule
