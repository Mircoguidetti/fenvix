module t_x5(input clk, input [2:0] s, input [7:0] a, output logic [7:0] y); always_comb y = s[0] ? 8'hxx : a; endmodule //SIM s=1,a=5;s=0 -> y
