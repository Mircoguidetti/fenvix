module port_wide_const(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [7:0] w; port_wide_const_c u(.x('1), .y(w)); always @(posedge clk) q <= w + a;
endmodule
module port_wide_const_c(input [5:0] x, output [7:0] y); assign y = x; endmodule
