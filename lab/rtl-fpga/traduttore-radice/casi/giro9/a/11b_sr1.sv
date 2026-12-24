// @ sr1 - clk=2
module sr1(input [31:0] a, input [63:0] i, output [31:0] o); assign o = (a[i -: 19] >>> 1); endmodule
