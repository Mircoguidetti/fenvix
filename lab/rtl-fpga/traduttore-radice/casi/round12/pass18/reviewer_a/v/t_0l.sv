module t_0l(input clk, input [7:0] a, output logic [15:0] o); wire [15:0] load = 0, cap = 0; always_comb o = {8'd0, a} + load / cap; endmodule
