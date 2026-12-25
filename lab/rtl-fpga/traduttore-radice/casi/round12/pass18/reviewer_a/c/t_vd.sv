module t_vd(input clk, input [3:0] a, output reg [7:0] y, z, w);
  always_comb begin y = 'hfff; z = 'sd300; w = 'b1 << a; end
endmodule
