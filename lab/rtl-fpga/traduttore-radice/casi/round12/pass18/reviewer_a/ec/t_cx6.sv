module t_cx6(input clk, input [3:0] a, b, input signed [3:0] s, u, output reg [15:0] y, z, q, w);
  always_comb begin y = a > s; z = s > u ? s : a; q = s > u ? s : u; w = (s < 0) + (a - b < 0) + (s == a); end
endmodule
