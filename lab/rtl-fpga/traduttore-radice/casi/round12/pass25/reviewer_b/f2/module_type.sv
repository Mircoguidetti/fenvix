module sat #(parameter int W = 4, parameter type T = logic [W-1:0])(input [15:0] x, output T o); assign o = x > 16'((1 << W) - 1) ? '1 : T'(x); endmodule
module top(input clk, input [15:0] a, output logic [7:0] q);
  logic [7:0] o; sat #(8) u(a, o); always_ff @(posedge clk) q <= o;
endmodule
