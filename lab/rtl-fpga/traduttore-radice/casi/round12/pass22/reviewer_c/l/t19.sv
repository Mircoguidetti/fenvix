module t19(input clk, input [7:0] a, output logic [7:0] y); always_comb {<<3{y}} = a; endmodule
