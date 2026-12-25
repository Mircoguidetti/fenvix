module t_g7(input clk, input [2:0] s, output logic [3:0] y); always_comb if (s === 3'b10x) y = 1; else y = 2; endmodule //SIM s=4;s=5;s=1 -> y
