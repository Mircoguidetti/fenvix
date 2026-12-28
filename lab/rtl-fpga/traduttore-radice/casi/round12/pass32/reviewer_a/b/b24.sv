// b24 through an interface
interface ifc; logic [3:0] d = 4'd3; endinterface
module s(input clk, input [3:0] a, output logic [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); ifc i(); s u(clk, a, i.d); assign y = i.d; endmodule
