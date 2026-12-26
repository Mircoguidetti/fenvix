//C clk=2
module x2(input clk, input [7:0] v1, output logic [63:0] o0);
wire [2:0] a = 3;
assign o0 = v1[a -: 8];
endmodule
