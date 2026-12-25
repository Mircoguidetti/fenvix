module t_4(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i = 0; i < 8; i = i + 2) o[i+2 -: 2] = a[i +: 2]; end endmodule
