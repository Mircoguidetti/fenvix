module t17(input clk, input [7:0] a, output logic [7:0] y); always_comb {<<2{y}} = a; endmodule
