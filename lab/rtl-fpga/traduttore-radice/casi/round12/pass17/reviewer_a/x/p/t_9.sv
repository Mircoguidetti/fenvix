module t_9(input clk, input [7:0] a, output logic [7:0] o); logic [2:0] i; always_comb begin o = 0; i = 0; repeat (8) begin o[i + 1] = a[i]; i = i + 1; end end endmodule
