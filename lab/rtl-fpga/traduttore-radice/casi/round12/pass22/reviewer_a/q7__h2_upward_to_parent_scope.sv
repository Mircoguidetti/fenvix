// h2 upward to parent scope
module sub(output [7:0] o); assign o = b.x + 1; endmodule
module t(input [7:0] a, output [7:0] g, h); if (1) begin : b wire [7:0] x = a; end sub u(g); assign h = a + 1; endmodule
