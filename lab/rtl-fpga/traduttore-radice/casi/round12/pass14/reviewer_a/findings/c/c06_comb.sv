module t(input clk, input [7:0] d, input [2:0] a, output logic [7:0] o); always_comb begin o = 0; o[a+1] = d[0]; end endmodule
