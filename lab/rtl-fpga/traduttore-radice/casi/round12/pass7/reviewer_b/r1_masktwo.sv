//C clk=2
module masktwo(input clk, input [2:0] op, input [63:0] d, input [31:0] e, output logic [63:0] y); assign y = d ^ ({32{op == 3'd1}} | {32{op == 3'd3}}); endmodule
