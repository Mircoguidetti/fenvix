module t_e12(input clk, input a, b, output logic [3:0] n); initial n = 0; wire x = a ^ b; always @(x) n = n + 1; endmodule //SIM a=0,b=0;a=1;b=1;a=0,b=0;a=1 -> n
