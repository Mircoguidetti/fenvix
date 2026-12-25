module t_w7(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin o <= t; t <= a; end endmodule
