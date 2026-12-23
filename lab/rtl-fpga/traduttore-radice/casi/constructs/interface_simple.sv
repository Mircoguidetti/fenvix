module interface_simple(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  interface_simple_i ifc(); assign ifc.v = d; always @(posedge clk) q <= ifc.v + 1;
endmodule
interface interface_simple_i; logic [7:0] v; endinterface
