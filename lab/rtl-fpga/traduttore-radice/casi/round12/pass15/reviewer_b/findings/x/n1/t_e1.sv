module t_e1(input clk, input a, output logic [3:0] q); initial q = 0; always @(a or q) if (q < 10) q = q + 1; endmodule //SIM a=0;a=1;a=0;a=0;a=1 -> q
