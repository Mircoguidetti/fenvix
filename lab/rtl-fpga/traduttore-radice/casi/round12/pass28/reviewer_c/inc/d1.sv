module w(input [15:0] a, output [15:0] q); localparam P = 8'd200;
`include "d.svh"
endmodule
module x(input [15:0] a, output [15:0] q); localparam P = 200;
`include "d.svh"
endmodule
module d1(input [15:0] a, output [15:0] o, p); w w(a, o); x x(a, p); endmodule
