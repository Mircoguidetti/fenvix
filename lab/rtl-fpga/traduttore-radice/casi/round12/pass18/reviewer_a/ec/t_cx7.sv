module t_cx7(input clk, input [3:0] a, b, input signed [3:0] s, u, output reg [15:0] y, z, q, w);
  always_comb begin y = ~a & 16'hffff; z = !a; q = -a; w = ~^a + ~|b; end
endmodule
