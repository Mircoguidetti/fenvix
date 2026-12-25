interface ifc; logic [7:0] x, y; modport m(output x, input y); endinterface
module sub(input clk, ifc.m p, input [7:0] a); always_ff @(posedge clk) p.x <= a + p.y; endmodule
module nk(input clk, c, input [7:0] a, b, output [7:0] o); ifc i(); sub s(clk, i, a); assign o = i.x; endmodule
