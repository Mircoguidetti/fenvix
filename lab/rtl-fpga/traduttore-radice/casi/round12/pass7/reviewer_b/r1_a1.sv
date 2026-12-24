//C clk=2
module a1(input clk, input signed [62:0] a0, input [32:0] a1, input [6:0] a3, output logic [15:0] y1); assign y1 = ({32{1'((a3 << a0[4:0]))}} | ({32{1'((a0 <= a3))}} > (a1 % -3))); endmodule
