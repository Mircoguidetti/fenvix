module t_x7(input clk, input [3:0] a, b, output logic [7:0] y); wire [3:0] q = a / b; always_comb if (q == q) y = 1; else y = 2; endmodule //SIM a=1,b=0;b=1 -> y
