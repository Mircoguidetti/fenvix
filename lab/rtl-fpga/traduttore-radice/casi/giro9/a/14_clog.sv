// @ clog - clk=2
module clog(input [7:0] a, input [31:0] b, input [39:0] c, output [31:0] o, output [31:0] p, output [7:0] q); assign o = $clog2(a); assign p = $clog2(b); assign q = $clog2(c) + 1; endmodule
