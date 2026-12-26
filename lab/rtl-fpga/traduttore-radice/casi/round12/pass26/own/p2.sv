//C clk=2
module p2(input clk, input [94:0] a, input [7:0] b, output logic [63:0] y0, y1, y2, y3, y4);
assign y0 = a[3 -: 6];
assign y1 = a[93 +: 6];
assign y2 = a[98:90];
assign y3 = b[9:4];
assign y4 = b[3 -: 6] + b;
endmodule
