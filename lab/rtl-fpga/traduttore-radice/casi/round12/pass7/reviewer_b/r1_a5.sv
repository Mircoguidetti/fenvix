//C clk=2
module a5(input clk, input [7:0] a0, input [32:0] a1, input [7:0] a3, output logic [15:0] y1); assign y1 = {32{a0[0]}} | ({32{a0 <= a3}} > a1); endmodule
