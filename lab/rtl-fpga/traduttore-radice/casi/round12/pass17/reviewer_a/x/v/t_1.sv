module t_1(input clk, input [7:0] a, output logic [7:0] o); wire k = 1; always @(k or a[0]) o = a; endmodule
