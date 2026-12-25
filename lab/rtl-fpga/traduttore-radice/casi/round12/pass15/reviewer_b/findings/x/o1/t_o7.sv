module t_o7(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] t, u; always @* begin y = u; u = t; t = a; end endmodule //SIM a=1;a=2;a=3;a=3 -> y
