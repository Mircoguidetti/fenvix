module w(input [15:0] a, output [15:0] q); wire signed [15:0] v = a;
`include "e.svh"
endmodule
module x(input [15:0] a, output [15:0] q); wire signed [1:0][7:0] v = a;
`include "e.svh"
endmodule
module e1(input [15:0] a, output [15:0] o, p); w w(a, o); x x(a, p); endmodule
