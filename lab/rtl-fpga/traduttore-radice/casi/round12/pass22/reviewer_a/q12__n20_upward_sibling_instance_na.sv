// n20 upward: sibling instance named as module
module leaf(output [7:0] o); assign o = other.x; endmodule
module other(input [7:0] a); wire [7:0] x = a + 3; endmodule
module mid(input [7:0] a, output [7:0] o); wire [7:0] x = a + 1; other other(a); leaf l(o); endmodule
module t(input [7:0] a, output logic [7:0] g, h); mid u(a, g); assign h = a + 3; endmodule
