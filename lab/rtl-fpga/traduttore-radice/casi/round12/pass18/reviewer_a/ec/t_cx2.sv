module t_cx2(input clk, input [3:0] a, b, input signed [3:0] s, output reg [7:0] y, z, q, w);
  always_comb begin y = (a+b) ? 1 : 2; if (a+b) z = 1; else z = 0; q = {!(a+b), (a+b) && 1, &(a+b), ^(a+b), |(a+b), $signed(a+b) < 0}; w = 2 ** (a[1:0]+b[1:0]); end
endmodule
