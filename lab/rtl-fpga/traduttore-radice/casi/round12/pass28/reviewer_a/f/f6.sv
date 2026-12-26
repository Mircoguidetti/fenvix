//C clk=2
interface ifc; logic v; endinterface
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module f6(input clk, input g, input [7:0] a, output [7:0] y, z);
 ifc i(); ifc j(); always_ff @(posedge clk) i.v <= a[0]; assign j.v = g; sub m1(.clk, .en(i.v), .a, .q(y)); sub m2(.clk, .en(j.v), .a, .q(z));
endmodule
