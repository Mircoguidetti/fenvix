module t_w5(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin o = 0; for (int i = 0; i < 8; i++) if (t[i]) o = i; t = ~a; end endmodule
