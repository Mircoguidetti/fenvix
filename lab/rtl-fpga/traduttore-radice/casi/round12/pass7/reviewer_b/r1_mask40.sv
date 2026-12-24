//C clk=2
module mask40(input clk, input [2:0] op, input [39:0] base, input [31:0] off, output logic [39:0] y); assign y = base + ({32{op < 3'd5}} & off); endmodule
