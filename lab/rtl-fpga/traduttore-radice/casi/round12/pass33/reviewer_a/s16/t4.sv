module t(input clk, input [3:0] a, output logic [3:0] y); initial y = 7; always_comb y = a + 1; endmodule
