module modport_interface(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  modport_interface_i bus(); modport_interface_c u(bus, d); always @(posedge clk) q <= bus.v;
endmodule
interface modport_interface_i; logic [7:0] v; modport m(output v); endinterface
module modport_interface_c(modport_interface_i.m p, input [7:0] x); assign p.v = x ^ 8'h55; endmodule
