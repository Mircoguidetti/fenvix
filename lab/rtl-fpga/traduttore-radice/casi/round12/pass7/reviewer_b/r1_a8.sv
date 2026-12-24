//C clk=2
module a8(input clk, input [7:0] a0, input [63:0] a1, input [7:0] a3, output logic [63:0] y1); wire [31:0] mask = {32{a0 < a3}}; assign y1 = a1 & mask; endmodule
