module t_sh(input clk, input [2:0] i, input d, output logic [3:0] o); always_comb begin o = 0; if (d) o[i] = 1; end endmodule
