module t_9(input clk, input a, input [1:0] w, output logic [4:1] o); always_comb begin o = 0; for (int i = 0; i < 4; i++) if (i == w) o[i] = a; end endmodule
