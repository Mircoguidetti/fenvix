interface ifc(input logic clk); logic [7:0] d; logic v; modport m(output d, v, input clk); modport s(input d, v, clk); endinterface
module prod(ifc.m i, input [7:0] a); always_ff @(posedge i.clk) begin i.d <= a; i.v <= a[0]; end endmodule
module cons(ifc.s i, output logic [7:0] q); always_ff @(posedge i.clk) if (i.v) q <= i.d; endmodule
module c1(input clk, input [7:0] a, output [7:0] q);
  ifc x(clk); prod p(x, a); cons c(x, q);
endmodule
