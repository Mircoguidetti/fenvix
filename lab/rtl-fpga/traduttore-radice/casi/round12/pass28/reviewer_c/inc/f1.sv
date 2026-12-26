module w(input [15:0] a, output [15:0] q); wire [5:0] v = a;
`include "f.svh"
endmodule
module x(input [15:0] a, output [15:0] q); wire [3:0] v = a;
`include "f.svh"
endmodule
module f1(input [15:0] a, output [15:0] o, p); w w(a, o); x x(a, p); endmodule
