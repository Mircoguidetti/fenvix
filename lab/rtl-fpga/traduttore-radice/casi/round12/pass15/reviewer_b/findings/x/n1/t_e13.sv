module t_e13(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] t = 5; always @(posedge clk) begin t <= a; y <= t; t <= t + 1; end endmodule //SIM a=1,clk=0;clk=1;clk=0;clk=1 -> y
