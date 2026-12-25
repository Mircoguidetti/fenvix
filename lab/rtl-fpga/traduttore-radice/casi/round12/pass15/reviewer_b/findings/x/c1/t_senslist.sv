module t_senslist(input clk, input [7:0] a, b, output logic [7:0] y); always @(a) y = a + b; endmodule
