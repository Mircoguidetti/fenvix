module t_x1(input clk, input [2:0] s, output logic [3:0] y); always_comb casez (s) 3'b1x0: y = 1; 3'b0?1: y = 2; default: y = 3; endcase endmodule //SIM s=4;s=6;s=1;s=3;s=0 -> y
