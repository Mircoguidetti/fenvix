module t(input clk, input [3:0] a, b, output logic [3:0] y); always @(a) y = a & b; endmodule
