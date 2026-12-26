//C clk=2
module m3(input clk, input [99:0] a, input [6:0] i, output logic [7:0] y, z, w);
 assign y = a[i +: 8]; assign z = a[i -: 8]; assign w = i <= 92 ? a[i +: 8] : 8'h11;
endmodule
