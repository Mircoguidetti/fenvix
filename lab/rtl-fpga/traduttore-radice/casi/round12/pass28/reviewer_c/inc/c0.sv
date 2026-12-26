module w(input [15:0] a, output [15:0] q); wire signed [3:0] v = a;
`include "c.svh"
endmodule
module x(input [15:0] a, output [15:0] q); wire [3:0] v = a;
`include "c.svh"
endmodule
module c0(input [15:0] a, output [15:0] o, p); w w(a, o); x x(a, p); endmodule
