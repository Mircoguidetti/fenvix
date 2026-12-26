// n19 upward: instance name vs module name
module leaf(output [7:0] o); assign o = mid.x; endmodule
module mid(input [7:0] a, output [7:0] o); wire [7:0] x = a + 1; leaf l(o); endmodule
module t(input [7:0] a, output logic [7:0] g, h); mid u(a, g); assign h = a + 1; endmodule
