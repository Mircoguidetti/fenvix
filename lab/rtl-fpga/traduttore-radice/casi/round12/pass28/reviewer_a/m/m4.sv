//C clk=2
module m4(input clk, input [99:0] a, input [6:0] i, input [63:0] b, output logic [79:0] y, z, output [31:0] w);
 assign y = a[i +: 80]; assign z = {b, a[31:16]}[79:0]; assign w = b[i[5:0] +: 32];
endmodule
