module w(input [15:0] a, output [15:0] q); wire [1:0][7:0] v = a;
`include "b.svh"
endmodule
module x(input [15:0] a, output [15:0] q); wire [15:0] v = a;
`include "b.svh"
endmodule
module b0(input [15:0] a, output [15:0] o, p); w w(a, o); x x(a, p); endmodule
