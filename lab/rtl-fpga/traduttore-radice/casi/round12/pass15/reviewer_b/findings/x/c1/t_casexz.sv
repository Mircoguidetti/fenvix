module t_casexz(input clk, input [3:0] s, output logic [2:0] y); always_comb casex (s) 4'b1xx0: y = 1; 4'bz1x1: y = 2; 4'b00??: y = 3; default: y = 4; endcase endmodule
