//C clk=2
module p3(input clk, input [7:0] b, output logic [63:0] y);
assign y = b[3 -: 6];
endmodule
