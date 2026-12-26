// h3 upward: nearest shadow
module leaf(output [7:0] o); assign o = b.x; endmodule
module sub(input [7:0] a, output [7:0] o); if (1) begin : b wire [7:0] x = a + 2; end leaf l(o); endmodule
module t(input [7:0] a, output [7:0] g, h); if (1) begin : b wire [7:0] x = a; end sub u(a, g); assign h = a + 2; endmodule
