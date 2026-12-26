module t(input clk, input [2:0] a, input [7:0] d, output reg [7:0] q);
always_comb begin q = d; for (int i = 0; i < 3; i++) if (i < a / a) q = q + 1; end
endmodule
