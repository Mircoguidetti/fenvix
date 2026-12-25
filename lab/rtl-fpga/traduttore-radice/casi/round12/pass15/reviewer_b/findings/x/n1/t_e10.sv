module t_e10(input clk, input [7:0] a, output logic [7:0] y, z); always @(posedge clk) begin y = a; z = y; y <= y + 1; end endmodule //SIM a=1,clk=0;clk=1;clk=0;clk=1 -> y,z
