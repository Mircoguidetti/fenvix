//C clk=2
module p1(input clk, input [94:0] a, input [7:0] b, output logic [63:0] y, z);
assign y = a[3 -: 33];
assign z = b ? (a[3 -: 33] + b) : 64'h1;
endmodule
