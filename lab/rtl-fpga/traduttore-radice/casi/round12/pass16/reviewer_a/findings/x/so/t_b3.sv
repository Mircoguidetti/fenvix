module t_b3(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; o[a[2:0]] = 1; end endmodule
