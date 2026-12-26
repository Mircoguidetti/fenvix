module w(input [15:0] a, output [15:0] q); wire [7:0] v = a;
`include "a.svh"
endmodule
module x(input [15:0] a, output [15:0] q); wire [15:0] v = a;
`include "a.svh"
endmodule
module a0(input [15:0] a, output [15:0] o, p); w w(a, o); x x(a, p); endmodule
