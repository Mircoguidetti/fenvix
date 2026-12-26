// h1 upward name by module name
module sub(output [7:0] o); assign o = t.x + 1; endmodule
module t(input [7:0] a, output [7:0] g, h); wire [7:0] x = a; sub u(g); assign h = a + 1; endmodule
