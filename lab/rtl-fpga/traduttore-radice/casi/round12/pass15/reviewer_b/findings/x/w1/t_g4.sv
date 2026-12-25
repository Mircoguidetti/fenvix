module t_g4(input clk, input [7:0] a, output logic y); always_comb case (a) 8'hzz: y = 1; default: y = 0; endcase endmodule //SIM a=0;a=1 -> y
