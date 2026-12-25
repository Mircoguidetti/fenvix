module t(input clk, input [31:0] a, output logic [31:0] y); always_comb y = {<<8{a}}; endmodule
