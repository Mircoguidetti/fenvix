module fb8(input clk, input [7:0] a, output [7:0] y);
 module inner(input [7:0] x, output [7:0] z); assign z = x + 1; endmodule
 inner i0(a, y);
endmodule
